import 'session_models.dart';
import 'stats.dart';

String _two(int n) => n.toString().padLeft(2, '0');

String _fmtDate(DateTime d) => '${_two(d.day)}/${_two(d.month)}/${d.year}';

String _fmt1(double v) => v.toStringAsFixed(1).replaceAll('.', ',');
String _fmt2(double v) => v.toStringAsFixed(2).replaceAll('.', ',');

/// Texto con las estadísticas de una sesión, listo para pegar en WhatsApp o
/// Discord (usa *negrita*, que ambos interpretan).
String buildShareText(ArcherySession s) {
  final all = computeStats(s.arrows);
  final b = StringBuffer()
    ..writeln('🏹 *${s.name?.trim().isNotEmpty == true ? s.name!.trim() : 'Tiro conteado'}*')
    ..writeln('📅 ${_fmtDate(s.date)} · ${s.bow.label}${s.indoor ? ' · Sala' : ''}')
    ..writeln()
    ..writeln('🎯 *Total: ${all.total}/${s.maxScore}*')
    ..writeln('📊 Media por flecha: ${_fmt2(all.average)} (${all.count} flechas)')
    ..writeln('🔟 10+X: ${all.tenCount} · X: ${all.xCount} · Fallos: ${all.missCount}');

  if (s.rounds.length > 1) {
    b
      ..writeln()
      ..writeln('*Por tanda*');
    for (var i = 0; i < s.rounds.length; i++) {
      final r = s.rounds[i];
      final st = computeStats(r.arrows);
      b.writeln(
        '${i + 1}. ${r.spec.distanceM} m · ${r.spec.face.name}: '
        '${st.total}/${r.spec.maxScore} (media ${_fmt2(st.average)})',
      );
    }
  } else if (s.rounds.length == 1) {
    final r = s.rounds.first;
    b.writeln('📍 ${r.spec.distanceM} m · ${r.spec.face.name}');
  }

  // Mejor y peor tirada.
  final ends = [for (final r in s.rounds) ...r.ends.where((e) => e.arrows.isNotEmpty)];
  if (ends.length > 1) {
    final totals = ends.map((e) => e.total).toList()..sort();
    b
      ..writeln()
      ..writeln('⬆️ Mejor tirada: ${totals.last} · ⬇️ Peor: ${totals.first}');
  }

  final g = computeGroup(s.arrows);
  if (g != null) {
    b
      ..writeln()
      ..writeln('*Agrupación* (${g.n} flechas con posición)')
      ..writeln('Dispersión media: ${_fmt1(g.meanRadiusCm)} cm')
      ..writeln('Centro del grupo: ${_describeBias(g)}');
  }
  return b.toString().trimRight();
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
