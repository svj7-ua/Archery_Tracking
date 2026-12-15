import 'package:archery_tracking/domain/progress.dart';
import 'package:archery_tracking/domain/scoring.dart';
import 'package:archery_tracking/domain/session_models.dart';
import 'package:archery_tracking/domain/target_faces.dart';
import 'package:flutter_test/flutter_test.dart';

ArcherySession session(
  String id,
  DateTime date,
  List<(int, List<int>)> rounds, {
  BowType bow = BowType.recurve,
}) => ArcherySession(
  id: id,
  date: date,
  bow: bow,
  rounds: [
    for (final (dist, values) in rounds)
      SessionRound(
        RoundSpec(
          face: wa122,
          distanceM: dist,
          ends: 1,
          arrowsPerEnd: values.length,
        ),
        [
          End([for (final v in values) Arrow(v)]),
        ],
      ),
  ],
);

void main() {
  final a = session('a', DateTime(2026, 3, 1), [
    (70, [10, 10, 8]),
    (50, [6, 6, 6]),
  ]);
  final b = session('b', DateTime(2026, 1, 1), [
    (70, [5, 5, 5]),
  ]);
  final c = session('c', DateTime(2026, 2, 1), [
    (30, [9, 9, 9]),
  ], bow: BowType.compound);

  test('las distancias presentes salen de mayor a menor', () {
    expect(distancesIn([a, b, c]), [70, 50, 30]);
  });

  test('la serie sale ordenada por fecha ascendente', () {
    final s = progressSeries([a, b, c]);
    expect(s.map((p) => p.sessionId), ['b', 'c', 'a']);
  });

  test('el filtro de distancia solo cuenta las flechas de esas tandas', () {
    final s = progressSeries([a, b, c], distanceM: 70);
    expect(s.map((p) => p.sessionId), ['b', 'a']);
    expect(s.last.arrowCount, 3);
    expect(s.last.average, closeTo(28 / 3, 1e-9));
  });

  test('el filtro de arco omite las demás sesiones', () {
    final s = progressSeries([a, b, c], bow: BowType.compound);
    expect(s.map((p) => p.sessionId), ['c']);
  });

  test('sesiones sin flechas que cumplan el filtro se omiten', () {
    expect(progressSeries([c], distanceM: 70), isEmpty);
    expect(progressSeries(const []), isEmpty);
  });

  group('filtros de diana y sesiones completas', () {
    ArcherySession withFace(
      String id,
      TargetFace face,
      int dist,
      List<int> v, {
      int ends = 1,
    }) => ArcherySession(
      id: id,
      date: DateTime(2026, 4, int.parse(id.substring(1))),
      bow: BowType.recurve,
      rounds: [
        SessionRound(
          RoundSpec(
            face: face,
            distanceM: dist,
            ends: ends,
            arrowsPerEnd: v.length,
          ),
          [
            End([for (final x in v) Arrow(x)]),
          ],
        ),
      ],
    );

    final big = withFace('s1', wa122, 50, [9, 9, 9]);
    final small = withFace('s2', wa80, 50, [5, 5, 5]);
    final partial = withFace('s3', wa122, 50, [1, 1, 1], ends: 2);

    test('facesIn lista las dianas presentes', () {
      expect(facesIn([big, small]).map((f) => f.id), ['wa122', 'wa80']);
    });
    test('el filtro de diana separa 122 y 80 a la misma distancia', () {
      final s = progressSeries([big, small], distanceM: 50, faceId: 'wa122');
      expect(s.map((p) => p.sessionId), ['s1']);
    });
    test('solo completas omite las sesiones a medias', () {
      expect(progressSeries([big, partial]).length, 2);
      final s = progressSeries([big, partial], onlyComplete: true);
      expect(s.map((p) => p.sessionId), ['s1']);
    });
  });
}
