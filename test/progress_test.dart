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
        RoundSpec(face: wa122, distanceM: dist, ends: 1, arrowsPerEnd: values.length),
        [End([for (final v in values) Arrow(v)])],
      ),
  ],
);

void main() {
  final a = session('a', DateTime(2026, 3, 1), [(70, [10, 10, 8]), (50, [6, 6, 6])]);
  final b = session('b', DateTime(2026, 1, 1), [(70, [5, 5, 5])]);
  final c = session('c', DateTime(2026, 2, 1), [(30, [9, 9, 9])], bow: BowType.compound);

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
}
