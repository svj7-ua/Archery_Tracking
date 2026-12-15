import 'dart:math' as math;

import 'package:archery_tracking/domain/keypad.dart';
import 'package:archery_tracking/domain/match/cumulative_match.dart';
import 'package:archery_tracking/domain/match/match_common.dart';
import 'package:archery_tracking/domain/match/opponent.dart';
import 'package:archery_tracking/domain/match/set_match.dart';
import 'package:archery_tracking/domain/scoring.dart';
import 'package:archery_tracking/domain/session_models.dart';
import 'package:archery_tracking/domain/session_validation.dart';
import 'package:archery_tracking/domain/share_text.dart';
import 'package:archery_tracking/domain/stats.dart';
import 'package:archery_tracking/domain/target_faces.dart';
import 'package:archery_tracking/l10n/gen/app_localizations.dart';
import 'package:flutter/painting.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

List<Arrow> a3(int a, int b, int c) => [Arrow(a), Arrow(b), Arrow(c)];

final _es = lookupAppLocalizations(const Locale('es'));

void main() {
  setUpAll(() => initializeDateFormatting('es'));
  group('geometría de dianas', () {
    test('radios de la diana de 122 cm', () {
      expect(wa122.ringWidthCm, 6.1);
      expect(wa122.ringOuterRadius(10), closeTo(6.1, 1e-9));
      expect(wa122.ringOuterRadius(1), closeTo(61, 1e-9));
      expect(wa122.xRadiusCm, closeTo(3.05, 1e-9));
    });
    test(
      'reducida de 80 cm llega al 5 (24 cm) y triple de 40 al 6 (10 cm)',
      () {
        expect(wa80Reduced.scoringRadiusCm, closeTo(24, 1e-9));
        expect(wa40Triple.scoringRadiusCm, closeTo(10, 1e-9));
      },
    );
  });

  group('scoreArrow', () {
    test('centro es X', () {
      final a = scoreArrow(wa122, 0, 0);
      expect(a.isX, true);
      expect(a.value, 10);
    });
    test('regla de la línea: justo en el borde vale el valor alto', () {
      expect(scoreArrow(wa122, 6.1, 0).value, 10);
      expect(scoreArrow(wa122, 6.11, 0).value, 9);
      expect(scoreArrow(wa122, 3.05, 0).isX, true);
      expect(scoreArrow(wa122, 3.06, 0).isX, false);
    });
    test('fuera de la diana es M', () {
      expect(scoreArrow(wa122, 61.01, 0).isMiss, true);
      expect(scoreArrow(wa80Reduced, 25, 0).isMiss, true);
      expect(scoreArrow(wa80Reduced, 23, 0).value, 5);
    });
    test('triple: 5 es fallo y 6 es el mínimo', () {
      expect(scoreArrow(wa40Triple, 9.9, 0).value, 6);
      expect(scoreArrow(wa40Triple, 10.1, 0).isMiss, true);
    });
    test('compuesto en sala: el 10 exterior cuenta 9, la X cuenta 10', () {
      final outer10 = scoreArrow(wa40, 1.5, 0, compoundInnerTen: true);
      expect(outer10.value, 9);
      final x = scoreArrow(wa40, 0.5, 0, compoundInnerTen: true);
      expect(x.value, 10);
      expect(x.isX, true);
    });
    test('el grosor del asta puede subir la flecha de anillo', () {
      expect(scoreArrow(wa122, 6.4, 0, arrowRadiusCm: 0.4).value, 10);
    });
    test('la posición se conserva', () {
      final a = scoreArrow(wa122, 10, -5);
      expect(a.xCm, 10);
      expect(a.yCm, -5);
      expect(a.distanceCm, closeTo(math.sqrt(125), 1e-9));
    });
  });

  group('Arrow', () {
    test('etiquetas y JSON', () {
      expect(Arrow.fromLabel('X').isX, true);
      expect(Arrow.fromLabel('M').isMiss, true);
      expect(Arrow.fromLabel('7').value, 7);
      const a = Arrow(9, xCm: 1.5, yCm: -2, spot: 1);
      expect(Arrow.fromJson(a.toJson()), a);
      expect(
        const Arrow(10, isX: true).sortKey > const Arrow(10).sortKey,
        true,
      );
    });
  });

  group('sesión', () {
    ArcherySession make() => ArcherySession(
      id: 't',
      date: DateTime(2026, 12, 11),
      bow: BowType.recurve,
      rounds: const [
        SessionRound(
          RoundSpec(face: wa122, distanceM: 70, ends: 2, arrowsPerEnd: 3),
        ),
        SessionRound(
          RoundSpec(face: wa122, distanceM: 50, ends: 1, arrowsPerEnd: 3),
        ),
      ],
    );

    test('las flechas avanzan por tiradas y tandas, y se suma todo', () {
      var s = make();
      expect(s.plannedArrows, 9);
      expect(s.maxScore, 90);
      for (final v in [10, 9, 8, 7, 7, 7, 6, 5, 4]) {
        s = s.withArrow(Arrow(v));
      }
      expect(s.isComplete, true);
      expect(s.rounds[0].ends.length, 2);
      expect(s.rounds[0].total, 48);
      expect(s.rounds[1].total, 15);
      expect(s.total, 63);
      expect(() => s.withArrow(const Arrow(1)), throwsStateError);
    });

    test('deshacer elimina la última flecha, incluso entre tandas', () {
      var s = make();
      for (var i = 0; i < 7; i++) {
        s = s.withArrow(const Arrow(9));
      }
      expect(s.currentRoundIndex, 1);
      s = s.withoutLastArrow().withoutLastArrow();
      expect(s.arrowCount, 5);
      expect(s.currentRoundIndex, 0);
      expect(s.rounds[1].ends, isEmpty);
    });

    test('serialización JSON ida y vuelta', () {
      var s = make();
      s = s.withArrow(scoreArrow(wa122, 1, 1)).withArrow(const Arrow.miss());
      final back = ArcherySession.fromJson(s.toJson());
      expect(back.total, s.total);
      expect(back.rounds[0].spec.face.id, 'wa122');
      expect(back.rounds[0].ends.first.arrows.first.hasPosition, true);
    });
  });

  group('estadísticas', () {
    test('conteos, 10 incluye X y media', () {
      final st = computeStats([
        const Arrow(10, isX: true),
        const Arrow(10),
        const Arrow(8),
        const Arrow.miss(),
      ]);
      expect(st.total, 28);
      expect(st.xCount, 1);
      expect(st.tenCount, 2);
      expect(st.missCount, 1);
      expect(st.average, 7);
      expect(st.histogram['8'], 1);
    });
    test('agrupación: centro, radio medio y sesgo', () {
      final g = computeGroup([
        const Arrow(9, xCm: 2, yCm: 0),
        const Arrow(9, xCm: 4, yCm: 0),
        const Arrow(9), // sin posición: se ignora
      ])!;
      expect(g.n, 2);
      expect(g.centerXCm, 3);
      expect(g.meanRadiusCm, 1);
      expect(g.biasCm, 3);
      expect(computeGroup([const Arrow(5)]), isNull);
    });
  });

  group('eliminatoria por sets', () {
    test('ganar un set da 2, empatar 1 a cada uno', () {
      final m = SetMatch();
      m.playSet(a3(10, 10, 10), a3(9, 9, 9));
      expect((m.userPoints, m.opponentPoints), (2, 0));
      m.playSet(a3(9, 9, 9), a3(9, 9, 9));
      expect((m.userPoints, m.opponentPoints), (3, 1));
    });
    test('gana quien llega a 6 sin jugar los 5 sets', () {
      final m = SetMatch();
      for (var i = 0; i < 3; i++) {
        m.playSet(a3(10, 10, 9), a3(8, 8, 8));
      }
      expect(m.winner, Side.user);
      expect(m.isFinished, true);
      expect(() => m.playSet(a3(1, 1, 1), a3(1, 1, 1)), throwsStateError);
    });
    test('5-5 tras 5 sets lleva a desempate', () {
      final m = SetMatch()
        ..playSet(a3(10, 10, 10), a3(9, 9, 9)) // 2-0
        ..playSet(a3(9, 9, 9), a3(10, 10, 10)) // 2-2
        ..playSet(a3(9, 9, 9), a3(9, 9, 9)) // 3-3
        ..playSet(a3(10, 10, 10), a3(9, 9, 9)) // 5-3
        ..playSet(a3(8, 8, 8), a3(9, 9, 9)); // 5-5
      expect((m.userPoints, m.opponentPoints), (5, 5));
      expect(m.needsShootOff, true);
      expect(m.winner, isNull);
      // Empate en valor sin información -> sigue pendiente.
      expect(
        m.playShootOff(userValue: 9, opponentValue: 9),
        ShootOffOutcome.undecided,
      );
      expect(m.isFinished, false);
      // El usuario indica que la suya está más cerca.
      m.playShootOff(userValue: 9, opponentValue: 9, userCloser: true);
      expect(m.winner, Side.user);
    });
    test('un set perdido 0-2 no se confunde con un empate', () {
      final m = SetMatch()..playSet(a3(1, 1, 1), a3(2, 2, 2));
      expect((m.userPoints, m.opponentPoints), (0, 2));
    });
  });

  group('eliminatoria acumulada (compuesto)', () {
    test('suma 5 tiradas y gana el mayor total', () {
      final m = CumulativeMatch();
      for (var i = 0; i < 5; i++) {
        m.playEnd(a3(10, 10, 9), a3(10, 9, 9));
      }
      expect(m.userTotal, 145);
      expect(m.opponentTotal, 140);
      expect(m.winner, Side.user);
    });
    test('empate de total -> desempate', () {
      final m = CumulativeMatch();
      for (var i = 0; i < 5; i++) {
        m.playEnd(a3(10, 10, 9), a3(10, 10, 9));
      }
      expect(m.needsShootOff, true);
      m.playShootOff(
        userValue: 10,
        opponentValue: 10,
        userDistCm: 1,
        opponentDistCm: 2,
      );
      expect(m.winner, Side.user);
    });
  });

  group('rival simulado', () {
    test('siempre respeta el rango del nivel y 3 flechas válidas', () {
      for (final style in MatchStyle.values) {
        for (final level in OpponentLevel.values) {
          final opp = Opponent(level, style, random: math.Random(42));
          final (lo, hi) = level.range(style);
          for (var i = 0; i < 500; i++) {
            final end = opp.shootEnd();
            expect(end.length, 3);
            final t = totalOf(end);
            expect(t, inInclusiveRange(lo, hi), reason: '$level $style');
            for (final a in end) {
              expect(a.value, inInclusiveRange(0, 10));
            }
          }
        }
      }
    });
    test('a mayor nivel, mayor media y rango más estrecho', () {
      double mean(OpponentLevel l) {
        final opp = Opponent(l, MatchStyle.sets, random: math.Random(7));
        var sum = 0;
        for (var i = 0; i < 2000; i++) {
          sum += totalOf(opp.shootEnd());
        }
        return sum / 2000;
      }

      final means = [for (final l in OpponentLevel.values) mean(l)];
      for (var i = 1; i < means.length; i++) {
        expect(means[i], greaterThan(means[i - 1]));
      }
      var prevWidth = 999;
      for (final l in OpponentLevel.values) {
        final (lo, hi) = l.range(MatchStyle.sets);
        expect(hi - lo, lessThanOrEqualTo(prevWidth));
        prevWidth = hi - lo;
      }
    });
    test('la flecha de desempate es válida y tiene posición', () {
      final opp = Opponent(
        OpponentLevel.olympic,
        MatchStyle.sets,
        random: math.Random(1),
      );
      for (var i = 0; i < 200; i++) {
        final a = opp.shootOffArrow();
        expect(a.hasPosition, true);
        expect(a.value, inInclusiveRange(1, 10));
      }
    });
  });

  group('texto para compartir', () {
    test('incluye total, media y agrupación', () {
      var s = ArcherySession(
        id: 'x',
        date: DateTime(2026, 12, 11),
        bow: BowType.recurve,
        name: 'Entreno',
        rounds: const [
          SessionRound(
            RoundSpec(face: wa122, distanceM: 70, ends: 1, arrowsPerEnd: 3),
          ),
        ],
      );
      s = s
          .withArrow(scoreArrow(wa122, 2, 3))
          .withArrow(scoreArrow(wa122, 8, 1))
          .withArrow(const Arrow(7));
      final t = buildShareText(s, _es, 'es');
      expect(t, contains('Entreno'));
      expect(t, contains('11/12/2026'));
      expect(t, contains('Total: 26/30'));
      expect(t, contains('Agrupación'));
    });
  });
  group('correcciones de la revisión', () {
    test('línea 8/7 en 122 cm (18,3 cm) vale 8 pese al redondeo', () {
      expect(scoreArrow(wa122, 18.3, 0).value, 8);
      expect(scoreArrow(wa122, 18.31, 0).value, 7);
    });
    test('compuesto en sala: bordes del 10 interior y del 10 exterior', () {
      expect(scoreArrow(wa40, 1.0, 0, compoundInnerTen: true).isX, true);
      expect(scoreArrow(wa40, 1.01, 0, compoundInnerTen: true).value, 9);
      expect(scoreArrow(wa40, 2.0, 0, compoundInnerTen: true).value, 9);
      expect(scoreArrow(wa40, 2.01, 0, compoundInnerTen: true).value, 9);
    });
    test('diana desconocida lanza FormatException', () {
      expect(() => faceById('nope'), throwsFormatException);
    });
    test('el rival respeta el mínimo de la diana reducida y de la triple', () {
      for (final face in [wa80Reduced, wa40Triple]) {
        final opp = Opponent(
          OpponentLevel.beginner,
          MatchStyle.cumulative,
          face: face,
          random: math.Random(3),
        );
        for (var i = 0; i < 500; i++) {
          for (final a in opp.shootEnd()) {
            expect(a.value, greaterThanOrEqualTo(face.minValue));
          }
          final so = opp.shootOffArrow();
          expect(so.value, inInclusiveRange(face.minValue, 10));
        }
      }
    });
    test(
      'rival con 10 interior: todo 10 es X y el desempate respeta la regla',
      () {
        final opp = Opponent(
          OpponentLevel.olympic,
          MatchStyle.cumulative,
          face: wa40,
          compoundInnerTen: true,
          random: math.Random(5),
        );
        for (var i = 0; i < 300; i++) {
          for (final a in opp.shootEnd()) {
            if (a.value == 10) expect(a.isX, true);
          }
          final so = opp.shootOffArrow();
          if (so.value == 10) expect(so.isX, true);
        }
      },
    );
    test(
      'el rival olímpico acumulado también saca 30 / 29 en los extremos',
      () {
        final opp = Opponent(
          OpponentLevel.olympic,
          MatchStyle.cumulative,
          random: math.Random(11),
        );
        final seen = {for (var i = 0; i < 2000; i++) opp.sampleEndTotal()};
        expect(seen, {29, 30});
      },
    );
    test('desempate: X gana a un 10 normal sin distancias', () {
      expect(
        resolveShootOff(userValue: 10, opponentValue: 10, userIsX: true),
        ShootOffOutcome.user,
      );
    });
    test('no se puede jugar un set cuando toca desempate ni repetirlo', () {
      final m = SetMatch()
        ..playSet(a3(10, 10, 10), a3(9, 9, 9))
        ..playSet(a3(9, 9, 9), a3(10, 10, 10))
        ..playSet(a3(9, 9, 9), a3(9, 9, 9))
        ..playSet(a3(10, 10, 10), a3(9, 9, 9))
        ..playSet(a3(8, 8, 8), a3(9, 9, 9));
      expect(() => m.playSet(a3(1, 1, 1), a3(1, 1, 1)), throwsStateError);
      m.playShootOff(userValue: 8, opponentValue: 9);
      expect(m.winner, Side.opponent);
      expect(
        () => m.playShootOff(userValue: 9, opponentValue: 8),
        throwsStateError,
      );
    });
    test('acumulada: la sexta tirada lanza error', () {
      final m = CumulativeMatch();
      for (var i = 0; i < 5; i++) {
        m.playEnd(a3(10, 10, 9), a3(10, 9, 9));
      }
      expect(() => m.playEnd(a3(1, 1, 1), a3(1, 1, 1)), throwsStateError);
    });
    test('tanda con una tirada vacía no rompe deshacer', () {
      const r = SessionRound(
        RoundSpec(face: wa122, distanceM: 70, ends: 2, arrowsPerEnd: 3),
        [End([])],
      );
      expect(r.withoutLastArrow().ends, isEmpty);
    });
  });

  group('teclado numérico', () {
    List<String> labels(TargetFace f, {bool inner = false}) =>
        keypadArrows(f, compoundInnerTen: inner).map((a) => a.label).toList();

    test('diana completa: X, 10..1, M', () {
      expect(labels(wa122), [
        'X',
        '10',
        '9',
        '8',
        '7',
        '6',
        '5',
        '4',
        '3',
        '2',
        '1',
        'M',
      ]);
    });
    test('reducida de 80 y triple solo ofrecen valores que existen', () {
      expect(labels(wa80Reduced), ['X', '10', '9', '8', '7', '6', '5', 'M']);
      expect(labels(wa40Triple), ['X', '10', '9', '8', '7', '6', 'M']);
    });
    test('compuesto en sala no ofrece un 10 aparte de la X', () {
      expect(labels(wa40Triple, inner: true), ['X', '9', '8', '7', '6', 'M']);
    });
  });

  group('texto compartido y validación (revisión final)', () {
    ArcherySession two() {
      var s = ArcherySession(
        id: 'two',
        date: DateTime(2026, 12, 11),
        bow: BowType.recurve,
        rounds: const [
          SessionRound(
            RoundSpec(face: wa122, distanceM: 70, ends: 1, arrowsPerEnd: 2),
          ),
          SessionRound(
            RoundSpec(face: wa80, distanceM: 30, ends: 1, arrowsPerEnd: 2),
          ),
        ],
      );
      s = s
          .withArrow(scoreArrow(wa122, 10, 0))
          .withArrow(scoreArrow(wa122, 12, 0))
          .withArrow(scoreArrow(wa80, 1, 0))
          .withArrow(scoreArrow(wa80, 2, 0));
      return s;
    }

    test('la negrita es * en WhatsApp y ** en Discord', () {
      final wa = buildShareText(two(), _es, 'es');
      final dc = buildShareText(two(), _es, 'es', discord: true);
      expect(wa, contains('*Total: '));
      expect(wa, isNot(contains('**')));
      expect(dc, contains('**Total: '));
    });
    test('la agrupación va por tanda, no mezclada', () {
      final t = buildShareText(two(), _es, 'es');
      expect(t, contains('Tanda 1: 2 flechas'));
      expect(t, contains('Tanda 2: 2 flechas'));
    });
    test('validateSession rechaza sala con distancias exteriores', () {
      final s = ArcherySession(
        id: 'ok',
        date: DateTime(2026, 1, 1),
        bow: BowType.recurve,
        indoor: true,
        rounds: const [
          SessionRound(
            RoundSpec(face: wa122, distanceM: 70, ends: 1, arrowsPerEnd: 3),
          ),
        ],
      );
      expect(() => validateSession(s), throwsFormatException);
    });
    test('validateSession rechaza un 10 que no es X con el 10 interior', () {
      final s = ArcherySession(
        id: 'ok',
        date: DateTime(2026, 1, 1),
        bow: BowType.compound,
        indoor: true,
        rounds: const [
          SessionRound(
            RoundSpec(face: wa40, distanceM: 18, ends: 1, arrowsPerEnd: 3),
            [
              End([Arrow(10)]),
            ],
          ),
        ],
      );
      expect(() => validateSession(s), throwsFormatException);
    });
  });
}
