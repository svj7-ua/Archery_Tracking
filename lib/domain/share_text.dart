import 'session_models.dart';
import 'stats.dart';

String _two(int n) => n.toString().padLeft(2, '0');

String _fmtDate(DateTime d) => '${_two(d.day)}/${_two(d.month)}/${d.year}';

String _fmt1(double v) => v.toStringAsFixed(1).replaceAll('.', ',');
String _fmt2(double v) => v.toStringAsFixed(2).replaceAll('.', ',');

/// Texto con las estadísticas de una sesión, listo para pegar en WhatsApp o
/// Discord. La negrita es `*texto*` en WhatsApp y `**texto**` en Discord
/// (donde un solo asterisco es cursiva).
///
/// La agrupación se calcula por tanda: mezclar centímetros de dianas y
/// distancias distintas no tendría significado.
String buildShareText(ArcherySession s, {bool discord = false}) {
  final bold = discord ? '**' : '*';
  String b(String t) => '$bold$t$bold';

  final all = computeStats(s.arrows);
  final out = StringBuffer()
    ..writeln(
      '🏹 ${b(s.name?.trim().isNotEmpty == true ? s.name!.trim() : 'Tiro conteado')}',
    )
    ..writeln(
      '📅 ${_fmtDate(s.date)} · ${s.bow.label}${s.indoor ? ' · Sala' : ''}',
    )
    ..writeln()
    ..writeln('🎯 ${b('Total: ${all.total}/${s.maxScore}')}')
    ..writeln(
      '📊 Media por flecha: ${_fmt2(all.average)} (${all.count} flechas)',
    )
    ..writeln(
      '🔟 10+X: ${all.tenCount} · X: ${all.xCount} · Fallos: ${all.missCount}',
    );

  if (s.rounds.length > 1) {
    out
      ..writeln()
      ..writeln(b('Por tanda'));
    for (var i = 0; i < s.rounds.length; i++) {
      final r = s.rounds[i];
      final st = computeStats(r.arrows);
      out.writeln(
        '${i + 1}. ${r.spec.distanceM} m · ${r.spec.face.name}: '
        '${st.total}/${r.spec.maxScore} (media ${_fmt2(st.average)})',
      );
    }
  } else if (s.rounds.length == 1) {
    final r = s.rounds.first;
    out.writeln('📍 ${r.spec.distanceM} m · ${r.spec.face.name}');
  }

  // Mejor y peor tirada (solo tiradas completas).
  final ends = [
    for (final r in s.rounds)
      ...r.ends.where((e) => e.arrows.length == r.spec.arrowsPerEnd),
  ];
  if (ends.length > 1) {
    final totals = ends.map((e) => e.total).toList()..sort();
    out
      ..writeln()
      ..writeln('⬆️ Mejor tirada: ${totals.last} · ⬇️ Peor: ${totals.first}');
  }

  final groups = <String>[];
  for (var i = 0; i < s.rounds.length; i++) {
    final g = computeGroup(s.rounds[i].arrows);
    if (g == null) continue;
    final prefix = s.rounds.length > 1 ? 'Tanda ${i + 1}: ' : '';
    groups.add(
      '$prefix${g.n} flechas · dispersión media ${_fmt1(g.meanRadiusCm)} cm · '
      'centro ${_describeBias(g)}',
    );
  }
  if (groups.isNotEmpty) {
    out
      ..writeln()
      ..writeln(b('Agrupación'));
    groups.forEach(out.writeln);
  }
  return out.toString().trimRight();
}

String _describeBias(GroupStats g) {
  if (g.biasCm < 0.5) return 'centrado';
  final h = g.centerXCm.abs() < 0.5
      ? ''
      : (g.centerXCm > 0 ? 'derecha' : 'izquierda');
  final v = g.centerYCm.abs() < 0.5
      ? ''
      : (g.centerYCm > 0 ? 'arriba' : 'abajo');
  final dir = [v, h].where((e) => e.isNotEmpty).join('-');
  return '${_fmt1(g.biasCm)} cm hacia $dir';
}
