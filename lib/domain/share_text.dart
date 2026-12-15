import '../l10n/l10n.dart';
import '../ui/format.dart';
import 'session_models.dart';
import 'stats.dart';

/// Texto con las estadísticas de una sesión, listo para pegar en WhatsApp o
/// Discord. La negrita es `*texto*` en WhatsApp y `**texto**` en Discord
/// (donde un solo asterisco es cursiva).
///
/// La agrupación se calcula por tanda: mezclar centímetros de dianas y
/// distancias distintas no tendría significado. Los textos vienen de [l] y
/// las cifras y fechas se formatean con [locale].
String buildShareText(
  ArcherySession s,
  AppLocalizations l,
  String locale, {
  bool discord = false,
}) {
  final f = Fmt(locale);
  final bold = discord ? '**' : '*';
  String b(String t) => '$bold$t$bold';

  final all = computeStats(s.arrows);
  final title = s.name?.trim().isNotEmpty == true
      ? s.name!.trim()
      : l.homeUntitledScored;
  final out = StringBuffer()
    ..writeln('🏹 ${b(title)}')
    ..writeln(
      '📅 ${f.date(s.date)} · ${l.bowType(s.bow)}'
      '${s.indoor ? ' · ${l.commonIndoor}' : ''}',
    )
    ..writeln()
    ..writeln('🎯 ${b(l.shareTotal(all.total, s.maxScore))}')
    ..writeln(
      '📊 ${l.shareAverage(f.number(all.average, 2), l.commonArrows(all.count))}',
    )
    ..writeln(
      '🔟 ${l.shareTensMisses(all.tenCount, all.xCount, all.missCount)}',
    );

  if (s.rounds.length > 1) {
    out
      ..writeln()
      ..writeln(b(l.shareByRound));
    for (var i = 0; i < s.rounds.length; i++) {
      final r = s.rounds[i];
      final st = computeStats(r.arrows);
      out.writeln(
        l.shareRoundLine(
          i + 1,
          l.commonMeters('${r.spec.distanceM}'),
          l.face(r.spec.face),
          st.total,
          r.spec.maxScore,
          f.number(st.average, 2),
        ),
      );
    }
  } else if (s.rounds.length == 1) {
    final r = s.rounds.first;
    out.writeln(
      '📍 ${l.commonMeters('${r.spec.distanceM}')} · ${l.face(r.spec.face)}',
    );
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
      ..writeln(l.shareBestWorst(totals.last, totals.first));
  }

  final groups = <String>[];
  for (var i = 0; i < s.rounds.length; i++) {
    final g = computeGroup(s.rounds[i].arrows);
    if (g == null) continue;
    final prefix = s.rounds.length > 1 ? l.shareGroupRound(i + 1) : '';
    groups.add(
      '$prefix${l.shareGroupLine(g.n, f.number(g.meanRadiusCm, 1), _describeBias(g, l, f))}',
    );
  }
  if (groups.isNotEmpty) {
    out
      ..writeln()
      ..writeln(b(l.shareGrouping));
    groups.forEach(out.writeln);
  }
  return out.toString().trimRight();
}

String _describeBias(GroupStats g, AppLocalizations l, Fmt f) {
  if (g.biasCm < 0.5) return l.shareCentered;
  final h = g.centerXCm.abs() < 0.5
      ? ''
      : (g.centerXCm > 0 ? l.shareDirRight : l.shareDirLeft);
  final v = g.centerYCm.abs() < 0.5
      ? ''
      : (g.centerYCm > 0 ? l.shareDirUp : l.shareDirDown);
  final dir = [v, h].where((e) => e.isNotEmpty).join('-');
  return l.shareOffCenter(f.number(g.biasCm, 1), dir);
}
