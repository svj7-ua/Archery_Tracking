import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/scoring.dart';
import '../../domain/session_models.dart';
import '../../providers.dart';
import '../../ui/arrow_colors.dart';

class ScoringScreen extends ConsumerStatefulWidget {
  const ScoringScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<ScoringScreen> createState() => _ScoringScreenState();
}

class _ScoringScreenState extends ConsumerState<ScoringScreen> {
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(activeSessionProvider.notifier).load(widget.sessionId);
      if (mounted) setState(() => _loaded = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(activeSessionProvider);
    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (s == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Sesión no encontrada')),
      );
    }
    final ri = s.currentRoundIndex;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/')),
        title: Text(s.name ?? 'Tiro conteado'),
        actions: [
          IconButton(
            tooltip: 'Deshacer última flecha',
            onPressed: s.arrowCount == 0
                ? null
                : () => ref.read(activeSessionProvider.notifier).undo(),
            icon: const Icon(Icons.undo),
          ),
        ],
      ),
      body: Column(
        children: [
          _TotalsBar(session: s),
          Expanded(child: _EndsList(session: s, currentRound: ri)),
          if (ri != null)
            _Keypad(session: s, round: s.rounds[ri])
          else
            _FinishedBar(session: s),
        ],
      ),
    );
  }
}

class _TotalsBar extends StatelessWidget {
  const _TotalsBar({required this.session});
  final ArcherySession session;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final avg = session.arrowCount == 0
        ? 0.0
        : session.total / session.arrowCount;
    return Container(
      width: double.infinity,
      color: cs.primaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${session.total}',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: cs.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'de ${session.maxScore} · ${session.arrowCount}/${session.plannedArrows} flechas',
                  style: TextStyle(color: cs.onPrimaryContainer),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                avg.toStringAsFixed(2),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: cs.onPrimaryContainer,
                ),
              ),
              Text('media', style: TextStyle(color: cs.onPrimaryContainer)),
            ],
          ),
        ],
      ),
    );
  }
}

class _EndsList extends StatelessWidget {
  const _EndsList({required this.session, required this.currentRound});

  final ArcherySession session;
  final int? currentRound;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var ri = 0; ri < session.rounds.length; ri++) {
      final r = session.rounds[ri];
      final isCurrent = ri == currentRound;
      if (r.ends.isEmpty && !isCurrent) continue;
      items.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Tanda ${ri + 1} · ${r.spec.distanceM} m · ${r.spec.face.name}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Text(
                '${r.total}/${r.spec.maxScore}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
        ),
      );
      var running = 0;
      for (var ei = 0; ei < r.spec.ends; ei++) {
        final hasEnd = ei < r.ends.length;
        if (!hasEnd && !(isCurrent && ei == r.ends.length)) break;
        final arrows = hasEnd ? r.ends[ei].sorted : const <Arrow>[];
        if (hasEnd) running += r.ends[ei].total;
        final active = isCurrent && ei == r.ends.length - 1 &&
            arrows.length < r.spec.arrowsPerEnd ||
            (isCurrent && !hasEnd);
        items.add(
          _EndRow(
            number: ei + 1,
            arrows: arrows,
            slots: r.spec.arrowsPerEnd,
            endTotal: hasEnd ? r.ends[ei].total : null,
            running: hasEnd ? running : null,
            highlight: active,
          ),
        );
      }
    }
    return ListView(reverse: false, children: items);
  }
}

class _EndRow extends StatelessWidget {
  const _EndRow({
    required this.number,
    required this.arrows,
    required this.slots,
    required this.endTotal,
    required this.running,
    required this.highlight,
  });

  final int number;
  final List<Arrow> arrows;
  final int slots;
  final int? endTotal;
  final int? running;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      color: highlight ? cs.secondaryContainer.withValues(alpha: 0.5) : null,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 28, child: Text('$number')),
          Expanded(
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (var i = 0; i < slots; i++)
                  i < arrows.length
                      ? _ArrowChip(arrow: arrows[i])
                      : const _EmptyChip(),
              ],
            ),
          ),
          SizedBox(
            width: 44,
            child: Text(
              endTotal?.toString() ?? '',
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(
            width: 52,
            child: Text(
              running?.toString() ?? '',
              textAlign: TextAlign.end,
              style: TextStyle(color: cs.outline),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArrowChip extends StatelessWidget {
  const _ArrowChip({required this.arrow});
  final Arrow arrow;

  @override
  Widget build(BuildContext context) {
    final c = arrowColor(arrow);
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black26),
      ),
      child: Text(
        arrow.label,
        style: TextStyle(
          color: onColor(c),
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _EmptyChip extends StatelessWidget {
  const _EmptyChip();

  @override
  Widget build(BuildContext context) => Container(
    width: 30,
    height: 30,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
    ),
  );
}

/// Teclado de puntuación numérica: X, 10 ... valor mínimo de la diana, M.
class _Keypad extends ConsumerWidget {
  const _Keypad({required this.session, required this.round});

  final ArcherySession session;
  final SessionRound round;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final face = round.spec.face;
    final innerTen = session.compoundInnerTen;
    final keys = <Arrow>[
      const Arrow(10, isX: true),
      // Con el 10 interior (compuesto en sala) no existe un "10" aparte.
      if (!innerTen) const Arrow(10),
      for (var v = 9; v >= face.minValue; v--) Arrow(v),
      const Arrow.miss(),
    ];
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.9,
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          children: [
            for (final k in keys)
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: arrowColor(k),
                  foregroundColor: onColor(arrowColor(k)),
                  side: const BorderSide(color: Colors.black26),
                  padding: EdgeInsets.zero,
                ),
                onPressed: () =>
                    ref.read(activeSessionProvider.notifier).addArrow(k),
                child: Text(
                  k.label,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FinishedBar extends StatelessWidget {
  const _FinishedBar({required this.session});
  final ArcherySession session;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Sesión completada: ${session.total}/${session.maxScore}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => context.go('/'),
              icon: const Icon(Icons.check),
              label: const Text('Terminar'),
            ),
          ],
        ),
      ),
    );
  }
}
