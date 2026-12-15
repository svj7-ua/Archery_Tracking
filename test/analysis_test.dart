import 'dart:convert';
import 'dart:math' as math;

import 'package:archery_tracking/data/database.dart';
import 'package:archery_tracking/data/session_repository.dart';
import 'package:archery_tracking/domain/analysis/arrow_ranking.dart';
import 'package:archery_tracking/domain/analysis/competition_stats.dart';
import 'package:archery_tracking/domain/analysis/dispersion_stats.dart';
import 'package:archery_tracking/domain/analysis/geometry.dart';
import 'package:archery_tracking/domain/analysis/samples.dart';
import 'package:archery_tracking/domain/equipment.dart';
import 'package:archery_tracking/domain/scoring.dart';
import 'package:archery_tracking/domain/session_models.dart';
import 'package:archery_tracking/domain/session_validation.dart';
import 'package:archery_tracking/domain/target_faces.dart';
import 'package:archery_tracking/features/equipment/arrow_ranking_view.dart';
import 'package:archery_tracking/l10n/l10n.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;

/// Normal estándar (Box–Muller) con semilla.
double gauss(math.Random r) =>
    math.sqrt(-2 * math.log(1 - r.nextDouble())) *
    math.cos(2 * math.pi * r.nextDouble());

ArcherySession session(
  String id, {
  ShootingMode mode = ShootingMode.training,
  List<(double, double, int?)> shots = const [],
  int distance = 18,
  DateTime? date,
  BowProfile? bow,
  ArrowProfile? arrow,
}) {
  final spec = RoundSpec(
    face: wa40,
    distanceM: distance,
    ends: shots.length,
    arrowsPerEnd: 1,
  );
  return ArcherySession(
    id: id,
    date: date ?? DateTime(2026, 12, 1),
    bow: BowType.recurve,
    mode: mode,
    bowProfile: bow,
    arrowProfile: arrow,
    rounds: [
      SessionRound(spec, [
        for (final s in shots) End([scoreArrow(wa40, s.$1, s.$2, n: s.$3)]),
      ]),
    ],
  );
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  group('geometría', () {
    test('mrad: 1 cm a 10 m = 1 mrad y es reversible', () {
      expect(cmToMrad(1, 10), closeTo(1, 1e-12));
      expect(mradToCm(cmToMrad(3.7, 50), 50), closeTo(3.7, 1e-12));
    });

    test('σ radial de 4 puntos en cuadrado', () {
      final g = GroupMetrics.of(const [
        Pt(1, 1),
        Pt(-1, 1),
        Pt(-1, -1),
        Pt(1, -1),
      ])!;
      // Σd² = 8, n = 4 → sqrt(8 / 6)
      expect(g.sigma, closeTo(math.sqrt(8 / 6), 1e-12));
      expect(g.meanRadius, closeTo(math.sqrt(2), 1e-12));
      expect(GroupMetrics.of(const [Pt(0, 0)])!.sigma, isNull);
    });

    test('σ es aproximadamente insesgada para distintos n', () {
      final r = math.Random(7);
      for (final n in [3, 6, 20]) {
        final pool = PooledDispersion();
        for (var i = 0; i < 4000; i++) {
          pool.add([
            for (var j = 0; j < n; j++) Pt(2 * gauss(r), 2 * gauss(r)),
          ]);
        }
        expect(pool.sigma, closeTo(2, 0.05), reason: 'n=$n');
      }
    });

    test('el intervalo del 80 % contiene la σ verdadera en ~80 % de casos', () {
      final r = math.Random(11);
      var hits = 0;
      const trials = 600;
      for (var t = 0; t < trials; t++) {
        final pool = PooledDispersion();
        for (var g = 0; g < 3; g++) {
          pool.add([
            for (var j = 0; j < 6; j++) Pt(3 * gauss(r), 3 * gauss(r)),
          ]);
        }
        final (lo, hi) = pool.interval80!;
        if (lo <= 3 && 3 <= hi) hits++;
      }
      expect(hits / trials, inInclusiveRange(0.74, 0.86));
    });
  });

  group('atípicos (MAD)', () {
    final cluster = [
      for (var i = 0; i < 12; i++)
        Pt(math.cos(i * 0.9) * (1 + i % 3), math.sin(i * 0.9) * (1 + i % 3)),
    ];

    test('marca un impacto lejano y conserva todos los datos', () {
      final pts = [...cluster, const Pt(30, 25)];
      final before = [...pts];
      final res = detectOutliers(pts);
      expect(res.applied, isTrue);
      expect(res.flags.length, pts.length);
      expect(res.flags.last, isTrue);
      expect(res.excluded, 1);
      expect(pts, before); // la entrada no se toca
    });

    test('con menos de 8 impactos no se excluye nada', () {
      final res = detectOutliers([...cluster.take(6), const Pt(40, 40)]);
      expect(res.applied, isFalse);
      expect(res.excluded, 0);
    });

    test('un grupo uniforme sin extremos no marca nada', () {
      expect(detectOutliers(cluster).excluded, 0);
    });

    test('un impacto muy cercano al centro nunca es atípico', () {
      final res = detectOutliers([...cluster.skip(3), const Pt(0, 0)]);
      expect(res.flags.last, isFalse);
    });

    test('desplazar todo el grupo lejos del centro no excluye nada', () {
      // No se descarta por estar lejos de la diana, sino por ser atípico en
      // su propio grupo.
      final moved = [for (final p in cluster) Pt(p.x + 40, p.y - 30)];
      expect(detectOutliers(moved).excluded, 0);
    });

    test('tasa de falsos positivos baja con dispersión gaussiana', () {
      final r = math.Random(3);
      var flagged = 0, total = 0;
      for (var t = 0; t < 300; t++) {
        final pts = [for (var i = 0; i < 12; i++) Pt(gauss(r), gauss(r))];
        flagged += detectOutliers(pts).excluded;
        total += pts.length;
      }
      expect(flagged / total, lessThan(0.03));
    });
  });

  group('modelo y datos', () {
    test(
      'una sesión antigua (schema 1) se carga como Competición sin perfiles',
      () {
        final old = {
          'schema': 1,
          'id': 'a',
          'date': '2026-12-01T10:00:00.000',
          'bow': 'recurve',
          'indoor': false,
          'rounds': [
            {
              'spec': {'face': 'wa122', 'dist': 70, 'ends': 1, 'ape': 1},
              'ends': [
                [
                  {'v': 9, 'px': 3.0, 'py': 1.0},
                ],
              ],
            },
          ],
        };
        final s = ArcherySession.fromJson(old);
        expect(s.mode, ShootingMode.competition);
        expect(s.bowProfile, isNull);
        expect(s.total, 9);
        validateSession(s);
      },
    );

    test('ida y vuelta JSON con modo, perfiles y número de flecha', () {
      final bow = const BowProfile(
        id: 'b1',
        name: 'A',
        drawWeightLbs: 38,
        braceHeightCm: 21.5,
        extra: {'tiller': 1.5},
      );
      final arrow = const ArrowProfile(
        id: 'f1',
        name: 'X10',
        count: 12,
        spine: '500',
        pointWeightGr: 100,
      );
      final s = session(
        's1',
        mode: ShootingMode.arrowSelection,
        shots: [(1.0, 2.0, 3)],
        bow: bow,
        arrow: arrow,
      );
      final back = ArcherySession.fromJson(
        jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
      );
      expect(back.mode, ShootingMode.arrowSelection);
      expect(back.bowProfile!.extra['tiller'], 1.5);
      expect(back.bowProfile!.braceHeightCm, 21.5);
      expect(back.arrowProfile!.spine, '500');
      expect(back.arrows.single.n, 3);
      validateSession(back);
    });

    test('editar un perfil no altera la instantánea de sesiones previas', () {
      const bow = BowProfile(id: 'b1', name: 'A', braceHeightCm: 21.5);
      final s = session('s1', bow: bow);
      final edited = bow.revised(braceHeightCm: 22.5);
      expect(edited.rev, 2);
      expect(edited.key, isNot(bow.key));
      expect(s.bowProfile!.braceHeightCm, 21.5);
      expect(s.bowProfile!.rev, 1);
    });

    test('selección de flechas exige perfil y número de flecha válidos', () {
      const arrow = ArrowProfile(id: 'f', name: 'F', count: 6);
      expect(
        () => validateSession(
          session('x', mode: ShootingMode.arrowSelection, shots: [(0, 0, 1)]),
        ),
        throwsFormatException,
      );
      expect(
        () => validateSession(
          session(
            'x',
            mode: ShootingMode.arrowSelection,
            arrow: arrow,
            shots: [(0, 0, null)],
          ),
        ),
        throwsFormatException,
      );
      expect(
        () => validateSession(
          session(
            'x',
            mode: ShootingMode.arrowSelection,
            arrow: arrow,
            shots: [(0, 0, 7)],
          ),
        ),
        throwsFormatException,
      );
      validateSession(
        session(
          'x',
          mode: ShootingMode.arrowSelection,
          arrow: arrow,
          shots: [(0, 0, 6)],
        ),
      );
    });

    test('los perfiles persisten, se duplican, editan y borran; el backup los incluye', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = SessionRepository(db);
      const bow = BowProfile(
        id: 'b1',
        name: 'A',
        drawWeightLbs: 38,
        braceHeightCm: 21.5,
      );
      await repo.saveBow(bow);
      await repo.saveBow(bow.duplicate('b2', 'A copia'));
      await repo.saveBow(bow.revised(braceHeightCm: 22));
      await repo.saveArrow(
        const ArrowProfile(id: 'f1', name: 'X10', count: 12),
      );
      var bows = await repo.allBows();
      expect(bows.map((b) => b.name), ['A', 'A copia']);
      expect(bows.first.rev, 2);
      await repo.deleteBow('b2');
      expect((await repo.allBows()).length, 1);

      await repo.save(session('s1', bow: bow, shots: [(1, 1, null)]));
      final backup = await repo.exportJson();

      final db2 = AppDatabase(NativeDatabase.memory());
      addTearDown(db2.close);
      final repo2 = SessionRepository(db2);
      final res = await repo2.importJson(backup);
      expect(res.imported, 1);
      bows = await repo2.allBows();
      expect(bows.single.rev, 2);
      expect((await repo2.allArrows()).single.name, 'X10');
      expect((await repo2.byId('s1'))!.bowProfile!.rev, 1);
    });
  });

  group('regresiones de la revisión', () {
    test('una tanda sin empezar hace incompleta la sesión de competición', () {
      var s = ArcherySession(
        id: 'half',
        date: DateTime(2026, 12, 1),
        bow: BowType.recurve,
        rounds: const [
          SessionRound(
            RoundSpec(face: wa40, distanceM: 18, ends: 1, arrowsPerEnd: 1),
          ),
          SessionRound(
            RoundSpec(face: wa40, distanceM: 18, ends: 1, arrowsPerEnd: 1),
          ),
        ],
      );
      s = s.withArrow(scoreArrow(wa40, 0, 0));
      final sum = summarizeCompetition(samplesOf([s]));
      expect(sum.sessions.single.complete, isFalse);
      expect(sum.bestTotal, isNull);
    });

    test('modo desconocido o esquema futuro se rechaza', () {
      final j = session('x', shots: [(0, 0, null)]).toJson();
      expect(
        () => ArcherySession.fromJson({...j, 'mode': 'otro'}),
        throwsFormatException,
      );
      expect(
        () => ArcherySession.fromJson({...j, 'schema': 3}),
        throwsFormatException,
      );
    });

    test('perfil de flechas con count fuera de rango no valida', () {
      const bad = ArrowProfile(id: 'f', name: 'F', count: 2000000000);
      expect(
        () => validateSession(session('x', arrow: bad, shots: [(0, 0, null)])),
        throwsFormatException,
      );
    });

    test('una tanda de 1 impacto no mejora el ranking de una flecha', () {
      const p = ArrowProfile(id: 'f', name: 'F', count: 8);
      final shots = <(double, double, int?)>[
        for (var i = 0; i < 6; i++)
          (3 * math.cos(i * 2.0), 3 * math.sin(i * 2.0), 1),
      ];
      final a = session(
        'a',
        mode: ShootingMode.arrowSelection,
        arrow: p,
        shots: shots,
      );
      final b = session(
        'b',
        mode: ShootingMode.arrowSelection,
        arrow: p,
        shots: [(5, 5, 1)],
      );
      final base = rankArrows(samplesOf([a]), p.key).entries.single;
      final withOne = rankArrows(samplesOf([a, b]), p.key).entries.single;
      expect(withOne.shots, base.shots);
    });

    test('una sesión de un solo impacto no cuenta como sesión adicional', () {
      const bow = BowProfile(id: 'a', name: 'A');
      final r = math.Random(2);
      final big = session(
        'big',
        bow: bow,
        shots: [for (var i = 0; i < 25; i++) (gauss(r), gauss(r), null)],
      );
      final one = session('one', bow: bow, shots: [(1, 1, null)]);
      final c = compareBows(samplesOf([big, one])).single;
      expect(c.sessions, 1);
      expect(c.sufficient, isFalse);
    });
  });

  group('filtros', () {
    const bowA = BowProfile(id: 'a', name: 'A');
    const bowB = BowProfile(id: 'b', name: 'B');
    final sessions = [
      session(
        't1',
        shots: [(1, 1, null)],
        bow: bowA,
        date: DateTime(2026, 11, 1),
      ),
      session(
        't2',
        shots: [(1, 1, null)],
        bow: bowB,
        date: DateTime(2026, 12, 1),
        distance: 30,
      ),
      session(
        'c1',
        mode: ShootingMode.competition,
        shots: [(1, 1, null)],
        bow: bowA,
        date: DateTime(2026, 12, 10),
      ),
      session(
        'c2',
        mode: ShootingMode.competition,
        shots: [(1, 1, null)],
        date: DateTime(2026, 12, 12),
      ),
    ];
    List<String> ids(StatsFilter f) =>
        f.apply(sessions).map((s) => s.sessionId).toList()..sort();

    test(
      'sin filtros devuelve todo',
      () => expect(ids(StatsFilter.none), ['c1', 'c2', 't1', 't2']),
    );
    test(
      'por modo',
      () => expect(ids(const StatsFilter(modes: {ShootingMode.training})), [
        't1',
        't2',
      ]),
    );
    test('por perfil de arco (multi-selección y «sin perfil»)', () {
      expect(ids(const StatsFilter(bowIds: {'a'})), ['c1', 't1']);
      expect(ids(const StatsFilter(bowIds: {'a', 'b'})), ['c1', 't1', 't2']);
      expect(ids(const StatsFilter(bowIds: {StatsFilter.noProfile})), ['c2']);
    });
    test('por distancia y por fechas (día final inclusivo)', () {
      expect(ids(const StatsFilter(distances: {30})), ['t2']);
      expect(
        ids(
          StatsFilter(from: DateTime(2026, 12, 1), to: DateTime(2026, 12, 10)),
        ),
        ['c1', 't2'],
      );
    });
    test('combinación y sesiones concretas', () {
      expect(
        ids(
          const StatsFilter(modes: {ShootingMode.competition}, bowIds: {'a'}),
        ),
        ['c1'],
      );
      expect(ids(const StatsFilter(sessionIds: {'t1', 'c2'})), ['c2', 't1']);
    });
    test('activeCount y reset', () {
      final f = const StatsFilter(
        modes: {ShootingMode.training},
        distances: {18},
      );
      expect(f.activeCount, 2);
      expect(StatsFilter.none.isActive, isFalse);
    });
  });

  group('estadísticas separadas por modo', () {
    test('el entrenamiento no entra en la puntuación de competición', () {
      final sessions = [
        session('t', shots: [(0, 0, null), (0, 0, null)]),
        session(
          'c',
          mode: ShootingMode.competition,
          shots: [(0, 0, null), (20.0, 0, null)],
        ),
      ];
      final sum = summarizeCompetition(samplesOf(sessions));
      expect(sum.arrowCount, 2);
      expect(sum.sessions.single.sessionId, 'c');
    });

    test('la exclusión de atípicos solo afecta a entrenamiento', () {
      final pts = [
        for (var i = 0; i < 12; i++)
          (math.cos(i) * 1.5, math.sin(i) * 1.5, null as int?),
        (15.0, 12.0, null),
      ];
      final train = SampleAnalysis.of(
        samplesOf([session('t', shots: pts)]).single,
      );
      final comp = SampleAnalysis.of(
        samplesOf([session('c', mode: ShootingMode.competition, shots: pts)])
            .single,
      );
      expect(train.excluded, 1);
      expect(train.points.length, 13); // el dato bruto sigue completo
      expect(comp.excluded, 0);
      final sum = summarizeDispersion(samplesOf([session('t', shots: pts)]));
      expect(sum.excluded, 1);
      expect(sum.adjusted.sigma!, lessThan(sum.raw.sigma!));
    });

    test('comparación de equipos: datos insuficientes y diferencia clara', () {
      final r = math.Random(5);
      List<(double, double, int?)> grp(double s, int n) => [
        for (var i = 0; i < n; i++) (s * gauss(r), s * gauss(r), null),
      ];
      const tight = BowProfile(id: 'a', name: 'Tight');
      const loose = BowProfile(id: 'b', name: 'Loose');
      const few = BowProfile(id: 'c', name: 'Few');
      final sessions = [
        for (var i = 0; i < 4; i++)
          session('a$i', shots: grp(1, 12), bow: tight),
        for (var i = 0; i < 4; i++)
          session('b$i', shots: grp(4, 12), bow: loose),
        session('c0', shots: grp(0.1, 3), bow: few),
      ];
      final res = compareBows(samplesOf(sessions));
      expect(res.first.label, 'Tight');
      expect(res.last.label, 'Few');
      expect(res.last.sufficient, isFalse);
      expect(clearlyDifferent(res[0], res[1]), isTrue);
      expect(clearlyDifferent(res[0], res[2]), isFalse);
    });
  });

  group('ranking de flechas', () {
    const profile = ArrowProfile(id: 'f', name: 'F', count: 8);
    // Flecha k tiene σ = sig[k]; todas 9 impactos por sesión.
    List<ArcherySession> build(Map<int, (double, int)> spec) {
      final r = math.Random(21);
      final out = <ArcherySession>[];
      for (var day = 0; day < 2; day++) {
        final shots = <(double, double, int?)>[];
        final off = (gauss(r) * 2, gauss(r) * 2); // puntería del día
        for (final e in spec.entries) {
          final per = day == 0 ? e.value.$2 : (e.value.$2 > 2 ? e.value.$2 : 0);
          for (var i = 0; i < per; i++) {
            shots.add((
              off.$1 + e.value.$1 * gauss(r),
              off.$2 + e.value.$1 * gauss(r),
              e.key,
            ));
          }
        }
        out.add(
          session(
            's$day',
            mode: ShootingMode.arrowSelection,
            arrow: profile,
            shots: shots,
            date: DateTime(2026, 12, 1 + day),
          ),
        );
      }
      return out;
    }

    test('ordena por agrupación y deja fuera arrows con pocos impactos', () {
      final sessions = build({
        1: (0.5, 9),
        2: (1.0, 9),
        3: (1.5, 9),
        4: (2.0, 9),
        5: (2.5, 9),
        6: (3.0, 9),
        7: (4.0, 9),
        8: (0.01, 2), // 2 impactos clavados: no debe ganar
      });
      final rk = rankArrows(samplesOf(sessions), profile.key);
      expect(rk.top6.map((e) => e.number), [1, 2, 3, 4, 5, 6]);
      expect(rk.top3.map((e) => e.number), [1, 2, 3]);
      final eight = rk.entries.firstWhere((e) => e.number == 8);
      expect(eight.eligible, isFalse);
      expect(eight.rank, isNull);
      expect(rk.warningCode, isNull);
    });

    test('la contracción evita premiar una muestra pequeña con suerte', () {
      // Flecha 1: 6 impactos con σ real 1 pero muy agrupados por azar; flecha
      // 2: 40 impactos con σ 0.9. La de 40 debe quedar por delante.
      final shots = <(double, double, int?)>[
        for (var i = 0; i < 6; i++)
          (0.3 * math.cos(i * 1.7), 0.3 * math.sin(i * 1.7), 1),
        for (var i = 0; i < 40; i++)
          (
            0.9 * math.cos(i * 2.3) * (1 + (i % 3) * 0.3),
            0.9 * math.sin(i * 2.3) * (1 + (i % 4) * 0.2),
            2,
          ),
        for (var i = 0; i < 20; i++)
          (3 * math.cos(i * 1.1), 3 * math.sin(i * 1.1), 3),
      ];
      final s = session(
        's',
        mode: ShootingMode.arrowSelection,
        arrow: profile,
        shots: shots,
      );
      final rk = rankArrows(samplesOf([s]), profile.key);
      final a1 = rk.entries.firstWhere((e) => e.number == 1);
      expect(
        a1.shrunkMrad!,
        greaterThan(a1.sigmaMrad!),
      ); // se contrae hacia el perfil
      expect(rk.entries.first.number, 2);
    });

    test('avisa de datos insuficientes y de provisionalidad', () {
      final few = build({1: (1.0, 9), 2: (1.0, 9)});
      expect(
        rankArrows(samplesOf(few), profile.key).warningCode,
        RankingWarning.insufficientData,
      );
      final oneDay = build({for (var k = 1; k <= 7; k++) k: (1.0 + k * 0.1, 7)})
          .take(1)
          .toList();
      final rk = rankArrows(samplesOf(oneDay), profile.key);
      expect(rk.warningCode, RankingWarning.provisional);
      expect(
        rankArrows(const [], profile.key).warningCode,
        RankingWarning.noImpacts,
      );
    });

    test('el aviso del Top 6 pone cada número en su sitio (EN y ES)', () {
      final four = build({for (var k = 1; k <= 4; k++) k: (1.0, 9)});
      final rk = rankArrows(samplesOf(four), profile.key);
      expect(rk.warningCode, RankingWarning.insufficientTop6);
      final en = rankingWarningText(
        lookupAppLocalizations(const Locale('en')),
        rk,
      );
      expect(en, contains('only 4 arrows have $rankMinShots or more impacts'));
      final es = rankingWarningText(
        lookupAppLocalizations(const Locale('es')),
        rk,
      );
      expect(
        es,
        contains('solo 4 flechas tienen $rankMinShots o más impactos'),
      );
    });

    test('ignora sesiones de otro perfil o de otro modo', () {
      final other = session(
        'o',
        mode: ShootingMode.training,
        shots: [(1, 1, 1)],
      );
      final rk = rankArrows(samplesOf([other]), profile.key);
      expect(rk.entries, isEmpty);
    });
  });
}
