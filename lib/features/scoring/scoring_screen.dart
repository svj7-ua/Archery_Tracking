import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../domain/analysis/dispersion_stats.dart';
import '../../domain/analysis/samples.dart';
import '../../domain/keypad.dart';
import '../../domain/scoring.dart';
import '../../domain/session_models.dart';
import '../../domain/stats.dart';
import '../../providers.dart';
import '../../l10n/l10n.dart';
import '../../ui/app_icons.dart';
import '../../ui/arrow_colors.dart';
import '../../ui/format.dart';
import '../../ui/theme/tokens.dart';
import '../../ui/widgets.dart';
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
  int? _arrowNumber;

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

  /// Entrada de impactos sin puntuación (Entrenamiento y Selección de
  /// flechas): siempre por posición; en selección de flechas se elige antes
  /// el número de la flecha, y tras confirmar pasa a la siguiente.
  Widget _unscoredControls(ArcherySession s, int ri, BoxConstraints box) {
    final profile = s.arrowProfile;
    final picking = s.mode == ShootingMode.arrowSelection && profile != null;
    final counts = <int, int>{};
    for (final a in s.arrows) {
      if (a.n != null) counts[a.n!] = (counts[a.n!] ?? 0) + 1;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (picking)
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                for (final n in profile.numbers)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: ChoiceChip(
                      label: Text(
                        counts[n] == null ? '$n' : '$n · ${counts[n]}',
                      ),
                      selected: _arrowNumber == n,
                      onSelected: (_) => setState(() => _arrowNumber = n),
                    ),
                  ),
              ],
            ),
          ),
        PositionEntry(
          session: s,
          round: s.rounds[ri],
          unscored: true,
          arrowNumber: picking ? _arrowNumber : null,
          requireNumber: picking,
          onConfirmed: !picking
              ? null
              : () => setState(() {
                  final n = _arrowNumber;
                  if (n != null) _arrowNumber = n % profile.count + 1;
                }),
          maxSide:
              (box.maxHeight -
                      90 -
                      (picking ? 52 : 0) -
                      (s.rounds[ri].spec.face.spots > 1 ? 48 : 0) -
                      100 -
                      110)
                  .clamp(120.0, 300.0),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(saveErrorProvider, (_, failed) {
      if (!failed) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.saveArrowFailed)));
      ref.read(saveErrorProvider.notifier).clear();
    });
    ref.listen(activeSessionProvider, (prev, next) {
      if ((prev?.arrowCount ?? 0) < (next?.arrowCount ?? 0)) {
        _followCurrentEnd();
      }
    });

    final s = ref.watch(activeSessionProvider);
    if (!_loaded) {
      return const Scaffold(body: LoadingView());
    }
    if (s == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text(
            _loadError != null
                ? context.l10n.scoringLoadFailed
                : context.l10n.scoringNotFound,
          ),
        ),
      );
    }
    final ri = s.currentRoundIndex;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          s.name ??
              (s.mode.scored
                  ? context.l10n.homeUntitledScored
                  : context.l10n.mode(s.mode)),
        ),
        actions: [
          IconButton(
            tooltip: context.l10n.scoringUndoTooltip,
            // En una sesión terminada no se deshace sin querer.
            onPressed: s.arrowCount == 0 || s.isComplete
                ? null
                : () => ref.read(activeSessionProvider.notifier).undo(),
            icon: const Icon(AppIcons.undo),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, box) => Column(
          children: [
            if (s.mode.scored)
              _TotalsBar(session: s)
            else
              _UnscoredBar(session: s),
            Expanded(
              child: _EndsList(
                session: s,
                currentRound: ri,
                controller: _scroll,
              ),
            ),
            if (ri != null && !s.mode.scored)
              _unscoredControls(s, ri, box)
            else if (ri != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: false,
                      icon: const Icon(AppIcons.keypad),
                      label: Text(context.l10n.scoringEntryKeypad),
                    ),
                    ButtonSegment(
                      value: true,
                      icon: const Icon(AppIcons.tapTarget),
                      label: Text(context.l10n.scoringEntryPosition),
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
                  context.l10n.scoringTotalsSub(
                    session.maxScore,
                    session.arrowCount,
                    session.plannedArrows,
                  ),
                  style: TextStyle(color: cs.onPrimaryContainer),
                ),
                if (session.compoundInnerTen)
                  Text(
                    context.l10n.scoringCompoundIndoorNote,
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
                context.fmt.number(avg, 2),
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: cs.onPrimaryContainer),
              ),
              Text(
                context.l10n.scoringAverage,
                style: TextStyle(color: cs.onPrimaryContainer),
              ),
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
                  context.l10n.scoringRoundHeader(
                    ri + 1,
                    context.l10n.commonMeters('${r.spec.distanceM}'),
                    context.l10n.face(r.spec.face),
                  ),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              if (session.mode.scored)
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
            : ((isOpen || !session.mode.scored) ? end.arrows : end.sorted);
        if (end != null) running += end.total;
        items.add(
          _EndRow(
            number: ei + 1,
            arrows: arrows,
            slots: r.spec.arrowsPerEnd,
            endTotal: session.mode.scored ? end?.total : null,
            running: (end == null || !session.mode.scored) ? null : running,
            highlight: isOpen,
            scored: session.mode.scored,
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
    required this.scored,
  });

  final bool scored;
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
                      ? _ArrowChip(arrow: arrows[i], scored: scored)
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
  const _ArrowChip({required this.arrow, this.scored = true});
  final Arrow arrow;
  final bool scored;

  @override
  Widget build(BuildContext context) {
    final c = scored
        ? arrowColor(arrow)
        : context.colors.surfaceContainerHighest;
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        border: Border.all(color: context.appColors.chipBorder),
      ),
      child: FittedBox(
        child: Text(
          scored ? arrow.label : (arrow.n?.toString() ?? "·"),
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

String _semanticLabel(BuildContext context, Arrow k, bool innerTen) {
  if (k.isMiss) return context.l10n.keypadMiss;
  if (k.isX) return innerTen ? context.l10n.keypadInnerTen : 'X';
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
                label: _semanticLabel(context, k, innerTen),
                excludeSemantics: true,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: arrowColor(k),
                    foregroundColor: onColor(arrowColor(k)),
                    side: BorderSide(color: context.appColors.chipBorder),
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
              session.mode.scored
                  ? context.l10n.scoringCompletedScored(
                      session.total,
                      session.maxScore,
                    )
                  : context.l10n.scoringCompletedUnscored(session.arrowCount),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => context.go(detailPath(session.id)),
              icon: const Icon(AppIcons.histogram),
              label: Text(
                session.mode == ShootingMode.arrowSelection
                    ? context.l10n.scoringViewRanking
                    : context.l10n.scoringViewSummary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Barra superior de las sesiones sin puntuación: impactos registrados y,
/// si ya hay suficientes, dispersión media del grupo (cm) y atípicos.
class _UnscoredBar extends StatelessWidget {
  const _UnscoredBar({required this.session});
  final ArcherySession session;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final style = TextStyle(color: cs.onPrimaryContainer);
    final samples = samplesOf([session]);
    var excluded = 0;
    double? radius;
    for (final x in samples) {
      final a = SampleAnalysis.of(x);
      excluded += a.excluded;
    }
    final g = computeGroup(session.arrows);
    if (g != null && g.n >= 2) radius = g.meanRadiusCm;
    final profile = [
      if (session.bowProfile != null) session.bowProfile!.name,
      if (session.arrowProfile != null) session.arrowProfile!.name,
    ].join(' · ');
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
                  context.l10n.scoringImpactsProgress(
                    session.arrowCount,
                    session.plannedArrows,
                  ),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: cs.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  profile.isEmpty
                      ? context.l10n.scoringModeUnscored(
                          context.l10n.mode(session.mode),
                        )
                      : context.l10n.scoringModeWithProfile(
                          context.l10n.mode(session.mode),
                          profile,
                        ),
                  style: style,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                radius == null
                    ? context.l10n.commonDash
                    : context.l10n.commonCentimeters(
                        context.fmt.number(radius, 1),
                      ),
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: cs.onPrimaryContainer),
              ),
              Text(
                session.mode == ShootingMode.training && excluded > 0
                    ? context.l10n.scoringMeanRadiusOutliers(excluded)
                    : context.l10n.scoringMeanRadius,
                style: style,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
