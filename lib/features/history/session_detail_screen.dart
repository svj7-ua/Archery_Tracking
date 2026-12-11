import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/scoring.dart';
import '../../domain/session_models.dart';
import '../../domain/share_text.dart';
import '../../domain/stats.dart';
import '../../providers.dart';
import '../../ui/arrow_colors.dart';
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
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (list) {
        final matches = list.where((s) => s.id == sessionId);
        if (matches.isEmpty) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Sesión no encontrada')),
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
    final s = session;
    final st = computeStats(s.arrows);
    final text = buildShareText(s);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/')),
        title: Text(s.name ?? 'Detalle de sesión'),
        actions: [
          IconButton(
            tooltip: 'Copiar texto',
            icon: const Icon(Icons.copy),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: text));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Resultado copiado')),
                );
              }
            },
          ),
          IconButton(
            tooltip: 'Compartir (WhatsApp, Discord…)',
            icon: const Icon(Icons.share),
            onPressed: () => SharePlus.instance.share(ShareParams(text: text)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Summary(session: s, stats: st),
          const SizedBox(height: 16),
          Text('Distribución', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _Histogram(stats: st),
          for (var i = 0; i < s.rounds.length; i++) ...[
            const SizedBox(height: 24),
            _RoundSection(index: i, round: s.rounds[i]),
          ],
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => SharePlus.instance.share(ShareParams(text: text)),
            icon: const Icon(Icons.share),
            label: const Text('Compartir resultado'),
          ),
          if (!s.isComplete)
            Padding(
              padding: const EdgeInsets.only(top: 8),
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

class _Summary extends StatelessWidget {
  const _Summary({required this.session, required this.stats});
  final ArcherySession session;
  final ArrowStats stats;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget cell(String label, String value) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: cs.onPrimaryContainer,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(label, style: TextStyle(color: cs.onPrimaryContainer)),
        ],
      ),
    );
    return Card(
      color: cs.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              '${stats.total} / ${session.maxScore}',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: cs.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${session.bow.label}${session.indoor ? ' · Sala' : ''} · '
              '${stats.count} flechas',
              style: TextStyle(color: cs.onPrimaryContainer),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                cell('Media', stats.average.toStringAsFixed(2)),
                cell('10+X', '${stats.tenCount}'),
                cell('X', '${stats.xCount}'),
                cell('Fallos', '${stats.missCount}'),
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
                              border: Border.all(color: Colors.black26),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(
                    width: 32,
                    child: Text('${stats.histogram[l]}', textAlign: TextAlign.end),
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
    final spec = round.spec;
    final st = computeStats(round.arrows);
    final group = computeGroup(round.arrows);
    final ends = round.ends.where((e) => e.arrows.isNotEmpty).toList();
    final best = ends.isEmpty ? null : ends.map((e) => e.total).reduce((a, b) => a > b ? a : b);
    final worst = ends.length < 2 ? null : ends.map((e) => e.total).reduce((a, b) => a < b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tanda ${index + 1} · ${spec.distanceM} m · ${spec.face.name}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(
          '${st.total}/${spec.maxScore} · media ${st.average.toStringAsFixed(2)}'
          '${best != null ? ' · mejor tirada $best' : ''}'
          '${worst != null ? ' · peor $worst' : ''}',
        ),
        if (group != null) ...[
          const SizedBox(height: 12),
          Center(child: ImpactMap(face: spec.face, arrows: round.arrows.toList())),
          const SizedBox(height: 8),
          Text(
            'Agrupación (${group.n} flechas con posición): '
            'dispersión media ${group.meanRadiusCm.toStringAsFixed(1)} cm · '
            'centro a ${group.biasCm.toStringAsFixed(1)} cm del centro de la diana.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}
