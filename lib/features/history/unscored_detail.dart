import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/analysis/arrow_ranking.dart';
import '../../domain/analysis/dispersion_stats.dart';
import '../../domain/analysis/geometry.dart';
import '../../domain/analysis/samples.dart';
import '../../domain/session_models.dart';
import '../../providers.dart';
import '../../ui/profile_chips.dart';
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
    final s = widget.session;
    final t = Theme.of(context).textTheme;
    final isTraining = s.mode == ShootingMode.training;
    final samples = samplesOf([s]);
    final summary = summarizeDispersion(samples);
    final all = ref.watch(sessionsProvider).value ?? [s];
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/')),
        title: Text(s.name ?? s.mode.label),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ProfileChips(session: s),
          const SizedBox(height: 12),
          Text('${s.arrowCount} impactos registrados', style: t.titleMedium),
          if (isTraining) ...[
            const SizedBox(height: 8),
            _RawVsAdjusted(summary: summary),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Marcar atípicos'),
              subtitle: const Text(
                'Los atípicos se dibujan huecos y no cuentan en las cifras '
                'ajustadas. Nunca se borran.',
              ),
              value: _markOutliers,
              onChanged: (v) => setState(() => _markOutliers = v),
            ),
          ] else
            Text('Dispersión σ: ${_sig(summary.raw)} (todos los impactos)'),
          for (final x in samples) ...[
            const SizedBox(height: 16),
            _RoundMap(sample: x, markOutliers: isTraining && _markOutliers),
          ],
          if (s.mode == ShootingMode.arrowSelection &&
              s.arrowProfile != null) ...[
            const SizedBox(height: 24),
            ArrowRankingView(
              ranking: rankArrows(samplesOf(all), s.arrowProfile!.key),
            ),
          ],
          if (!s.isComplete)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: FilledButton(
                onPressed: () => context.go('/session/${s.id}'),
                child: const Text('Retomar sesión'),
              ),
            ),
        ],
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
    final a = SampleAnalysis.of(sample);
    final arrows = sample.positioned;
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
              Colors.red.shade700,
              hollow: true,
            ),
    ];
    final g = markOutliers ? a.adjusted : a.raw;
    final r = sample.round;
    final small = Theme.of(context).textTheme.bodySmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tanda ${sample.index + 1} · ${r.spec.distanceM} m · '
          '${r.spec.face.name}',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Center(
          child: ImpactMap(face: r.spec.face, arrows: kept, marks: marks),
        ),
        if (g != null && g.n > 1)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Radio medio ${g.meanRadius.toStringAsFixed(1)} cm · σ '
              '${g.sigma!.toStringAsFixed(1)} cm · centro a '
              '${g.centroid.distanceTo(const Pt(0, 0)).toStringAsFixed(1)} cm '
              'de la diana',
            ),
          ),
        if (markOutliers && a.outliers != null && !a.outliers!.applied)
          Text(a.outliers!.note, style: small)
        else if (markOutliers && a.excluded > 0)
          Text(
            '${a.excluded} atípico${a.excluded == 1 ? '' : 's'} excluido'
            '${a.excluded == 1 ? '' : 's'} de las cifras ajustadas',
            style: small,
          ),
      ],
    );
  }
}

String _sig(PooledDispersion p) =>
    p.sigma == null ? '—' : '${p.sigma!.toStringAsFixed(2)} mrad';

class _RawVsAdjusted extends StatelessWidget {
  const _RawVsAdjusted({required this.summary});
  final DispersionSummary summary;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dispersión σ (1 mrad = 1 cm a 10 m)',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 4),
          Text('Bruta (todos los impactos): ${_sig(summary.raw)}'),
          Text('Ajustada (sin atípicos): ${_sig(summary.adjusted)}'),
          Text(
            'Excluidos: ${summary.excluded} de ${summary.trainingShots} '
            '(${summary.excludedPct.toStringAsFixed(0)} %)',
          ),
        ],
      ),
    ),
  );
}
