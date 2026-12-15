import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/analysis/arrow_ranking.dart';
import '../../domain/analysis/geometry.dart';
import '../../l10n/l10n.dart';
import '../../ui/app_icons.dart';
import '../../ui/format.dart';
import '../../ui/theme/tokens.dart';
import '../../widgets/target_painter.dart';

/// Color de una flecha numerada. Se dibuja sobre la diana, así que usa la
/// paleta fija de marcas (independiente del tema y distinta de los anillos).
/// El número se muestra siempre junto al color (nunca solo color).
Color arrowColorFor(BuildContext context, int number) =>
    targetMarkerColors[number % targetMarkerColors.length];

String _cm(BuildContext context, double mrad, int distanceM) => context.l10n
    .commonCentimeters(context.fmt.number(mradToCm(mrad, distanceM), 1));

/// Texto del aviso del ranking en el idioma de [l] (público para los tests).
String rankingWarningText(AppLocalizations l, ArrowRanking r) {
  return switch (r.warningCode!) {
    RankingWarning.noImpacts => l.rankingWarnNoImpacts,
    RankingWarning.insufficientData => l.rankingWarnInsufficient(
      rankMinShots,
      r.eligible.length,
    ),
    RankingWarning.insufficientTop6 => l.rankingWarnTop6(
      rankMinShots,
      r.eligible.length,
    ),
    RankingWarning.provisional => l.rankingWarnProvisional,
  };
}

/// Ranking de flechas: Top 6 / Top 3, tabla con la métrica y cuántos datos
/// hay detrás de cada flecha, y la agrupación individual sobre la diana.
class ArrowRankingView extends StatefulWidget {
  const ArrowRankingView({super.key, required this.ranking});
  final ArrowRanking ranking;

  @override
  State<ArrowRankingView> createState() => _ArrowRankingViewState();
}

class _ArrowRankingViewState extends State<ArrowRankingView> {
  Set<int>? _shown;

  Set<int> get _selected =>
      _shown ?? {for (final e in widget.ranking.top3) e.number};

  void _toggle(int n) => setState(() {
    final s = {..._selected};
    s.contains(n) ? s.remove(n) : s.add(n);
    _shown = s;
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final r = widget.ranking;
    final t = context.text;
    final cs = context.colors;
    final hasWarning = r.warningCode != null;
    String nums(List<ArrowRank> list) => list.isEmpty
        ? context.l10n.commonDash
        : list.map((e) => context.fmt.number(e.number)).join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(l.rankingTitle, style: t.titleMedium)),
            IconButton(
              tooltip: l.rankingHowTooltip,
              icon: const Icon(AppIcons.info),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => const _MethodDialog(),
              ),
            ),
          ],
        ),
        if (hasWarning)
          Card(
            color: cs.tertiaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(Gap.md),
              child: Row(
                children: [
                  Icon(AppIcons.warning, color: cs.onTertiaryContainer),
                  const SizedBox(width: Gap.sm),
                  Expanded(
                    child: Text(
                      rankingWarningText(context.l10n, r),
                      style: TextStyle(color: cs.onTertiaryContainer),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (r.eligible.isNotEmpty) ...[
          const SizedBox(height: Gap.sm),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Gap.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.rankingTop6, style: t.labelLarge),
                  Text(nums(r.top6), style: t.headlineSmall),
                  const SizedBox(height: Gap.sm),
                  Text(l.rankingTop3, style: t.labelLarge),
                  Text(nums(r.top3), style: t.headlineSmall),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: Gap.sm),
        if (r.face != null) _GroupMap(ranking: r, shown: _selected),
        const SizedBox(height: Gap.sm),
        Text(
          l.rankingGroupHint(l.commonMeters('${r.refDistanceM}')),
          style: t.bodySmall,
        ),
        for (final e in r.entries)
          _Row(
            entry: e,
            distanceM: r.refDistanceM,
            checked: _selected.contains(e.number),
            onToggle: () => _toggle(e.number),
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.entry,
    required this.distanceM,
    required this.checked,
    required this.onToggle,
  });

  final ArrowRank entry;
  final int distanceM;
  final bool checked;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final e = entry;
    final status = !e.eligible
        ? l.rankingInsufficient(e.shots, rankMinShots)
        : e.reliable
        ? l.rankingSigmaRadius(
            _cm(context, e.shrunkMrad!, distanceM),
            _cm(context, e.meanRadiusMrad, distanceM),
          )
        : l.rankingProvisional(_cm(context, e.shrunkMrad!, distanceM));
    final color = arrowColorFor(context, e.number);
    final onColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black87;
    return ListTile(
      dense: true,
      leading: CircleAvatar(
        radius: 16,
        backgroundColor: color,
        child: Text(
          '${e.number}',
          style: context.text.labelLarge?.copyWith(color: onColor),
        ),
      ),
      title: Text(
        e.rank == null
            ? l.rankingArrowName(e.number)
            : l.rankingArrowRanked(e.rank!, e.number),
      ),
      subtitle: Text(
        '$status\n${[l.commonImpacts(e.shots), l.commonSessions(e.sessions), if (e.eligible) l.rankingOffset(_cm(context, e.offsetMrad, distanceM))].join(' · ')}',
      ),
      isThreeLine: true,
      trailing: Checkbox(value: checked, onChanged: (_) => onToggle()),
      onTap: onToggle,
    );
  }
}

class _GroupMap extends StatelessWidget {
  const _GroupMap({required this.ranking, required this.shown});
  final ArrowRanking ranking;
  final Set<int> shown;

  @override
  Widget build(BuildContext context) {
    final face = ranking.face!;
    final marks = <ImpactMark>[];
    var maxR = 3.0;
    for (final e in ranking.entries) {
      if (!shown.contains(e.number)) continue;
      for (final p in e.points) {
        marks.add(ImpactMark(p.x, p.y, arrowColorFor(context, e.number)));
        maxR = math.max(maxR, math.sqrt(p.x * p.x + p.y * p.y));
      }
    }
    // Se ajusta el zoom a los impactos (la diana completa los dejaría
    // minúsculos), sin pasar de la diana entera.
    final viewR = math.min(maxR * 1.25, face.scoringRadiusCm * 1.1);
    const size = 300.0;
    return Center(
      child: Semantics(
        label: context.l10n.rankingGroupMapSemantics,
        child: SizedBox(
          width: size,
          height: size,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Radii.sm),
            child: CustomPaint(
              painter: TargetPainter(
                face: face,
                pxPerCm: (size / 2) / viewR,
                marks: marks,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MethodDialog extends StatelessWidget {
  const _MethodDialog();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.rankingMethodTitle),
      content: SingleChildScrollView(
        child: Text(l.rankingMethodBody(rankMinShots)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.rankingMethodOk),
        ),
      ],
    );
  }
}
