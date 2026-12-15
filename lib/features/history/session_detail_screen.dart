import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app.dart';
import '../../domain/scoring.dart';
import '../../domain/session_models.dart';
import '../../domain/share_text.dart';
import '../../domain/stats.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../ui/app_icons.dart';
import '../../ui/arrow_colors.dart';
import '../../ui/format.dart';
import '../../ui/profile_chips.dart';
import '../../ui/theme/tokens.dart';
import '../../ui/widgets.dart';
import 'unscored_detail.dart';
import '../../widgets/target_painter.dart';

/// Detalle de una sesión: totales, histograma, mapa de impactos con la
/// agrupación y botón para compartir el resultado como texto.
class SessionDetailScreen extends ConsumerWidget {
  const SessionDetailScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsProvider);
    return sessions.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: LoadErrorView(onRetry: () => ref.invalidate(sessionsProvider)),
      ),
      data: (list) {
        final matches = list.where((s) => s.id == sessionId);
        if (matches.isEmpty) {
          return Scaffold(
            appBar: AppBar(),
            body: EmptyState(
              icon: const Icon(AppIcons.error),
              title: context.l10n.detailNotFound,
            ),
          );
        }
        return _Detail(session: matches.first);
      },
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.session});
  final ArcherySession session;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = session;
    if (!s.mode.scored) return UnscoredDetail(session: s);
    final st = computeStats(s.arrows);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/')),
        title: Text(s.name ?? l.detailTitle),
        actions: [
          PopupMenuButton<String>(
            tooltip: l.shareMenuTooltip,
            icon: const Icon(AppIcons.share),
            onSelected: (v) => _act(context, v, s),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'share_wa', child: Text(l.shareWhatsapp)),
              PopupMenuItem(value: 'share_dc', child: Text(l.shareDiscord)),
              PopupMenuItem(value: 'copy_wa', child: Text(l.shareCopyWhatsapp)),
              PopupMenuItem(value: 'copy_dc', child: Text(l.shareCopyDiscord)),
            ],
          ),
        ],
      ),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.all(Gap.lg),
          children: [
            if (s.bowProfile != null || s.arrowProfile != null) ...[
              ProfileChips(session: s),
              const SizedBox(height: Gap.md),
            ],
            _Summary(session: s, stats: st),
            const SizedBox(height: Gap.lg),
            Text(l.detailDistribution, style: context.text.titleMedium),
            const SizedBox(height: Gap.sm),
            _Histogram(stats: st),
            for (var i = 0; i < s.rounds.length; i++) ...[
              const SizedBox(height: Gap.xl),
              _RoundSection(index: i, round: s.rounds[i]),
            ],
            const SizedBox(height: Gap.xl),
            Row(
              children: [
                Expanded(
                  child: Builder(
                    builder: (ctx) => OutlinedButton.icon(
                      onPressed: () => _act(ctx, 'share_wa', s),
                      icon: const Icon(AppIcons.share),
                      label: const Text('WhatsApp'),
                    ),
                  ),
                ),
                const SizedBox(width: Gap.sm),
                Expanded(
                  child: Builder(
                    builder: (ctx) => OutlinedButton.icon(
                      onPressed: () => _act(ctx, 'share_dc', s),
                      icon: const Icon(AppIcons.share),
                      label: const Text('Discord'),
                    ),
                  ),
                ),
              ],
            ),
            if (!s.isComplete)
              Padding(
                padding: const EdgeInsets.only(top: Gap.sm),
                child: FilledButton(
                  onPressed: () => context.go(sessionPath(s.id)),
                  child: Text(l.detailResume),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.session, required this.stats});
  final ArcherySession session;
  final ArrowStats stats;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final cs = context.colors;
    Widget cell(String label, String value) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: AppText.numeric(
              context.text.titleLarge?.copyWith(
                color: cs.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            label,
            style: context.text.bodyMedium?.copyWith(
              color: cs.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
    return Card(
      color: cs.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(Gap.lg),
        child: Column(
          children: [
            Text(
              '${stats.total} / ${session.maxScore}',
              style: AppText.numeric(
                context.text.displaySmall?.copyWith(
                  color: cs.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(
              [
                l.bowType(session.bow),
                if (session.indoor) l.commonIndoor,
                l.commonArrows(stats.count),
              ].join(' · '),
              style: context.text.bodyMedium?.copyWith(
                color: cs.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: Gap.md),
            Row(
              children: [
                cell(l.detailAverage, fmt.number(stats.average, 2)),
                cell('10+X', fmt.number(stats.tenCount)),
                cell('X', fmt.number(stats.xCount)),
                cell(l.detailMisses, fmt.number(stats.missCount)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Histogram extends StatelessWidget {
  const _Histogram({required this.stats});
  final ArrowStats stats;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final max = stats.histogram.values.fold(0, (m, v) => v > m ? v : m);
    return Column(
      children: [
        for (final l in histogramLabels)
          if (stats.histogram[l]! > 0 || l == 'X' || l == 'M')
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  SizedBox(width: 28, child: Text(l)),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, c) {
                        final n = stats.histogram[l]!;
                        final w = max == 0 ? 0.0 : c.maxWidth * n / max;
                        final color = arrowColor(Arrow.fromLabel(l));
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: w,
                            height: 16,
                            decoration: BoxDecoration(
                              color: color,
                              border: Border.all(
                                color: context.appColors.chipBorder,
                              ),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(
                    width: 32,
                    child: Text(
                      fmt.number(stats.histogram[l]!),
                      textAlign: TextAlign.end,
                      style: AppText.numeric(context.text.bodyMedium),
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

class _RoundSection extends StatelessWidget {
  const _RoundSection({required this.index, required this.round});
  final int index;
  final SessionRound round;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final spec = round.spec;
    final st = computeStats(round.arrows);
    final group = computeGroup(round.arrows);
    final ends = round.ends.where((e) => e.arrows.isNotEmpty).toList();
    final best = ends.isEmpty
        ? null
        : ends.map((e) => e.total).reduce((a, b) => a > b ? a : b);
    final worst = ends.length < 2
        ? null
        : ends.map((e) => e.total).reduce((a, b) => a < b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.detailRoundTitle(
            index + 1,
            l.commonMeters('${spec.distanceM}'),
            l.face(spec.face),
          ),
          style: context.text.titleMedium,
        ),
        Text(
          [
            l.detailRoundSummary(
              st.total,
              spec.maxScore,
              fmt.number(st.average, 2),
            ),
            if (best != null) l.detailBestEnd(best),
            if (worst != null) l.detailWorstEnd(worst),
          ].join(' · '),
        ),
        if (group != null) ...[
          const SizedBox(height: Gap.md),
          Center(
            child: ImpactMap(face: spec.face, arrows: round.arrows.toList()),
          ),
          const SizedBox(height: Gap.sm),
          Text(
            l.detailGroupSummary(
              group.n,
              fmt.number(group.meanRadiusCm, 1),
              fmt.number(group.biasCm, 1),
            ),
            style: context.text.bodySmall,
          ),
        ],
      ],
    );
  }
}

/// Comparte o copia el resultado. En iPad hace falta el origen del popover y
/// cualquier fallo del sistema se avisa en vez de quedar sin gestionar.
Future<void> _act(BuildContext context, String action, ArcherySession s) async {
  final l = context.l10n;
  final discord = action.endsWith('_dc');
  final text = buildShareText(s, l, context.localeTag, discord: discord);
  final messenger = ScaffoldMessenger.of(context);
  try {
    if (action.startsWith('copy')) {
      await Clipboard.setData(ClipboardData(text: text));
      messenger.showSnackBar(
        SnackBar(
          content: Text(discord ? l.shareCopiedDiscord : l.shareCopiedWhatsapp),
        ),
      );
      return;
    }
    final box = context.findRenderObject() as RenderBox?;
    final origin = box != null && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    await SharePlus.instance.share(
      ShareParams(text: text, sharePositionOrigin: origin),
    );
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l.shareFailed)));
  }
}
