import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../domain/keypad.dart';
import '../../domain/scoring.dart';
import '../../domain/session_models.dart';
import '../../providers.dart';
import '../../ui/arrow_colors.dart';
import 'position_entry.dart';

class ScoringScreen extends ConsumerStatefulWidget {
  const ScoringScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<ScoringScreen> createState() => _ScoringScreenState();
}

class _ScoringScreenState extends ConsumerState<ScoringScreen> {
  final _scroll = ScrollController();
  bool _loaded = false;
  Object? _loadError;
  bool _positionMode = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      try {
        await ref.read(activeSessionProvider.notifier).load(widget.sessionId);
      } catch (e) {
        _loadError = e;
      }
      if (mounted) setState(() => _loaded = true);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _followCurrentEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(saveErrorProvider, (_, message) {
      if (message == null) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      ref.read(saveErrorProvider.notifier).clear();
    });
    ref.listen(activeSessionProvider, (prev, next) {
      if ((prev?.arrowCount ?? 0) < (next?.arrowCount ?? 0)) {
        _followCurrentEnd();
      }
    });

    final s = ref.watch(activeSessionProvider);
    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (s == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text(
            _loadError != null
                ? 'No se pudo cargar la sesión'
                : 'Sesión no encontrada',
          ),
        ),
      );
    }
    final ri = s.currentRoundIndex;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.name ?? 'Tiro conteado'),
        actions: [
          IconButton(
            tooltip: 'Deshacer última flecha',
            // En una sesión terminada no se deshace sin querer.
            onPressed: s.arrowCount == 0 || s.isComplete
                ? null
                : () => ref.read(activeSessionProvider.notifier).undo(),
            icon: const Icon(Icons.undo),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, box) => Column(
          children: [
            _TotalsBar(session: s),
            Expanded(
              child: _EndsList(
                session: s,
                currentRound: ri,
                controller: _scroll,
              ),
            ),
            if (ri != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: false,
                      icon: Icon(Icons.dialpad),
                      label: Text('Numérica'),
                    ),
                    ButtonSegment(
                      value: true,
                      icon: Icon(Icons.gps_fixed),
                      label: Text('Posición'),
                    ),
                  ],
                  selected: {_positionMode},
                  onSelectionChanged: (v) =>
                      setState(() => _positionMode = v.first),
                ),
              ),
              if (_positionMode)
                PositionEntry(
                  session: s,
                  round: s.rounds[ri],
                  // Alto disponible menos lo que ocupan totales, selectores,
                  // zona de resultado y un mínimo de la lista de tiradas.
                  maxSide:
                      (box.maxHeight -
                              90 -
                              48 -
                              (s.rounds[ri].spec.face.spots > 1 ? 48 : 0) -
                              100 -
                              110)
                          .clamp(120.0, 300.0),
                )
              else
                _Keypad(session: s, round: s.rounds[ri]),
            ] else
              _FinishedBar(session: s),
          ],
        ),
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
                if (session.compoundInnerTen)
                  Text(
                    'Compuesto en sala: solo puntúa 10 el 10 interior',
                    style: TextStyle(
                      color: cs.onPrimaryContainer,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                avg.toStringAsFixed(2),
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: cs.onPrimaryContainer),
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
  const _EndsList({
    required this.session,
    required this.currentRound,
    required this.controller,
  });

  final ArcherySession session;
  final int? currentRound;
  final ScrollController controller;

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
        final end = hasEnd ? r.ends[ei] : null;
        // La tirada en curso se muestra en orden de entrada (para que
        // «deshacer» quite la última que se ve); las cerradas, ordenadas.
        final isOpen =
            isCurrent && (!hasEnd || end!.arrows.length < r.spec.arrowsPerEnd);
        final arrows = end == null
            ? const <Arrow>[]
            : (isOpen ? end.arrows : end.sorted);
        if (end != null) running += end.total;
        items.add(
          _EndRow(
            number: ei + 1,
            arrows: arrows,
            slots: r.spec.arrowsPerEnd,
            endTotal: end?.total,
            running: end == null ? null : running,
            highlight: isOpen,
          ),
        );
      }
    }
    return ListView(controller: controller, children: items);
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
      child: FittedBox(
        child: Text(
          arrow.label,
          style: TextStyle(
            color: onColor(c),
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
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

String _semanticLabel(Arrow k, bool innerTen) {
  if (k.isMiss) return 'Fallo';
  if (k.isX) return innerTen ? '10 interior' : 'X';
  return '${k.value}';
}

/// Teclado de puntuación numérica: X, 10 ... valor mínimo de la diana, M.
class _Keypad extends ConsumerWidget {
  const _Keypad({required this.session, required this.round});

  final ArcherySession session;
  final SessionRound round;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final innerTen = session.compoundInnerTen;
    final keys = keypadArrows(round.spec.face, compoundInnerTen: innerTen);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisExtent: 52, // objetivo táctil cómodo (≥ 48 dp)
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
          ),
          children: [
            for (final k in keys)
              Semantics(
                button: true,
                label: _semanticLabel(k, innerTen),
                excludeSemantics: true,
                child: FilledButton(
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
              onPressed: () => context.go(detailPath(session.id)),
              icon: const Icon(Icons.bar_chart),
              label: const Text('Ver resumen y compartir'),
            ),
          ],
        ),
      ),
    );
  }
}
