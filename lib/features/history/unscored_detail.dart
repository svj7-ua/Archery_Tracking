import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/analysis/arrow_ranking.dart';
import '../../domain/analysis/dispersion_stats.dart';
import '../../domain/analysis/geometry.dart';
import '../../domain/analysis/samples.dart';
import '../../domain/session_models.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../ui/format.dart';
import '../../ui/profile_chips.dart';
import '../../ui/theme/tokens.dart';
import '../../ui/widgets.dart';
import '../../widgets/target_painter.dart';
import '../equipment/arrow_ranking_view.dart';

/// Detalle de una sesión sin puntuación (Entrenamiento o Selección de
/// flechas). Los impactos originales nunca se tocan: en Entrenamiento los
/// atípicos se muestran como anillos huecos y las cifras se ofrecen brutas y
/// ajustadas.
class UnscoredDetail extends ConsumerStatefulWidget {
  const UnscoredDetail({super.key, required this.session});
  final ArcherySession session;

  @override
  ConsumerState<UnscoredDetail> createState() => _UnscoredDetailState();
}

class _UnscoredDetailState extends ConsumerState<UnscoredDetail> {
  bool _markOutliers = true;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = widget.session;
    final t = context.text;
    final isTraining = s.mode == ShootingMode.training;
    final samples = samplesOf([s]);
    final summary = summarizeDispersion(samples);
    final all = ref.watch(sessionsProvider).value ?? [s];
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/')),
        title: Text(s.name ?? l.mode(s.mode)),
      ),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.all(Gap.lg),
          children: [
            ProfileChips(session: s),
            const SizedBox(height: Gap.md),
            Text(l.unscoredImpactsRecorded(s.arrowCount), style: t.titleMedium),
            if (isTraining) ...[
              const SizedBox(height: Gap.sm),
              _RawVsAdjusted(summary: summary),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.unscoredMarkOutliers),
                subtitle: Text(l.unscoredMarkOutliersHint),
                value: _markOutliers,
                onChanged: (v) => setState(() => _markOutliers = v),
              ),
            ] else
              Text(l.unscoredSigmaAll(_sig(context, summary.raw))),
            for (final x in samples) ...[
              const SizedBox(height: Gap.lg),
              _RoundMap(sample: x, markOutliers: isTraining && _markOutliers),
            ],
            if (s.mode == ShootingMode.arrowSelection &&
                s.arrowProfile != null) ...[
              const SizedBox(height: Gap.xl),
              ArrowRankingView(
                ranking: rankArrows(samplesOf(all), s.arrowProfile!.key),
              ),
            ],
            if (!s.isComplete)
              Padding(
                padding: const EdgeInsets.only(top: Gap.lg),
                child: FilledButton(
                  onPressed: () => context.go('/session/${s.id}'),
                  child: Text(l.detailResume),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RoundMap extends StatelessWidget {
  const _RoundMap({required this.sample, required this.markOutliers});
  final RoundSample sample;
  final bool markOutliers;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final a = SampleAnalysis.of(sample);
    final arrows = sample.positioned;
    final outlierColor = context.appColors.outlier;
    final kept = [
      for (var i = 0; i < arrows.length; i++)
        if (!markOutliers || !a.flags[i]) arrows[i],
    ];
    final marks = [
      if (markOutliers)
        for (var i = 0; i < arrows.length; i++)
          if (a.flags[i])
            ImpactMark(
              arrows[i].xCm!,
              arrows[i].yCm!,
              outlierColor,
              hollow: true,
            ),
    ];
    final g = markOutliers ? a.adjusted : a.raw;
    final r = sample.round;
    final small = context.text.bodySmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.detailRoundTitle(
            sample.index + 1,
            l.commonMeters('${r.spec.distanceM}'),
            l.face(r.spec.face),
          ),
          style: context.text.titleSmall,
        ),
        const SizedBox(height: Gap.sm),
        Center(
          child: ImpactMap(face: r.spec.face, arrows: kept, marks: marks),
        ),
        if (g != null && g.n > 1)
          Padding(
            padding: const EdgeInsets.only(top: Gap.xs),
            child: Text(
              l.unscoredMapStats(
                fmt.number(g.meanRadius, 1),
                fmt.number(g.sigma!, 1),
                fmt.number(g.centroid.distanceTo(const Pt(0, 0)), 1),
              ),
            ),
          ),
        if (markOutliers && a.outliers != null && !a.outliers!.applied)
          Text(l.unscoredTooFew(outlierMinShots), style: small)
        else if (markOutliers && a.excluded > 0) ...[
          Text(l.unscoredOutliersExcluded(a.excluded), style: small),
          // Leyenda de texto: los atípicos no dependen solo del color.
          Padding(
            padding: const EdgeInsets.only(top: Gap.xs),
            child: Row(
              children: [
                Icon(
                  Icons.circle_outlined,
                  size: IconSizes.sm,
                  color: outlierColor,
                ),
                const SizedBox(width: Gap.xs),
                Expanded(child: Text(l.unscoredLegendOutlier, style: small)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

String _sig(BuildContext context, PooledDispersion p) => p.sigma == null
    ? context.l10n.commonDash
    : '${context.fmt.number(p.sigma!, 2)} mrad';

class _RawVsAdjusted extends StatelessWidget {
  const _RawVsAdjusted({required this.summary});
  final DispersionSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SectionCard(
      padding: const EdgeInsets.all(Gap.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.unscoredSigmaTitle, style: context.text.labelLarge),
          const SizedBox(height: Gap.xs),
          Text(l.unscoredRaw(_sig(context, summary.raw))),
          Text(l.unscoredAdjusted(_sig(context, summary.adjusted))),
          Text(
            l.unscoredExcluded(
              summary.excluded,
              summary.trainingShots,
              context.fmt.percent(summary.excludedPct / 100),
            ),
          ),
        ],
      ),
    );
  }
}
