import 'package:material_ui/material_ui.dart';

import '../../domain/keypad.dart';
import '../../domain/match/cumulative_match.dart';
import '../../domain/match/match_common.dart';
import '../../domain/match/opponent.dart';
import '../../domain/match/set_match.dart';
import '../../domain/scoring.dart';
import '../../domain/target_faces.dart';
import '../../l10n/l10n.dart';
import '../../ui/app_icons.dart';
import '../../ui/arrow_widgets.dart';
import '../../ui/format.dart';
import '../../ui/theme/tokens.dart';

/// Entrenamiento de eliminatoria contra un rival simulado. No se guarda nada.
class EliminationScreen extends StatefulWidget {
  const EliminationScreen({super.key});

  @override
  State<EliminationScreen> createState() => _EliminationScreenState();
}

class _EliminationScreenState extends State<EliminationScreen> {
  MatchStyle _style = MatchStyle.sets;
  OpponentLevel _level = OpponentLevel.intermediate;
  bool _started = false;

  Opponent? _opp;
  SetMatch? _sets;
  CumulativeMatch? _cum;

  final List<Arrow> _current = [];
  final List<(List<Arrow>, List<Arrow>)> _rows = [];

  Arrow? _userShootOff;
  Arrow? _oppShootOff;
  bool _askCloser = false;

  /// Compuesto (acumulada) se tira en la 80 cm de 6 anillos; sets en la 122 cm.
  TargetFace get _face => _style == MatchStyle.cumulative ? wa80Reduced : wa122;

  bool get _needsShootOff =>
      _sets?.needsShootOff ?? _cum?.needsShootOff ?? false;
  bool get _finished => _sets?.isFinished ?? _cum?.isFinished ?? false;
  Side? get _winner => _sets?.winner ?? _cum?.winner;

  int get _userScore => _sets?.userPoints ?? _cum?.userTotal ?? 0;
  int get _oppScore => _sets?.opponentPoints ?? _cum?.opponentTotal ?? 0;

  void _start() {
    setState(() {
      _started = true;
      _opp = Opponent(_level, _style, face: _face);
      _sets = _style == MatchStyle.sets ? SetMatch() : null;
      _cum = _style == MatchStyle.cumulative ? CumulativeMatch() : null;
      _current.clear();
      _rows.clear();
      _userShootOff = null;
      _oppShootOff = null;
      _askCloser = false;
    });
  }

  void _pick(Arrow a) {
    if (_finished || _askCloser) return;
    if (_needsShootOff) {
      _playShootOff(a);
      return;
    }
    setState(() {
      _current.add(a);
      if (_current.length == 3) {
        final user = [..._current]
          ..sort((x, y) => y.sortKey.compareTo(x.sortKey));
        final opp = _opp!.shootEnd();
        if (_sets != null) {
          _sets!.playSet(user, opp);
        } else {
          _cum!.playEnd(user, opp);
        }
        _rows.add((user, opp));
        _current.clear();
      }
    });
  }

  void _playShootOff(Arrow userArrow, {bool? userCloser}) {
    final opp = _oppShootOff ?? _opp!.shootOffArrow();
    final ShootOffOutcome outcome;
    if (_sets != null) {
      outcome = _sets!.playShootOff(
        userValue: userArrow.value,
        opponentValue: opp.value,
        userIsX: userArrow.isX,
        opponentIsX: opp.isX,
        userDistCm: userArrow.distanceCm,
        opponentDistCm: opp.distanceCm,
        userCloser: userCloser,
      );
    } else {
      outcome = _cum!.playShootOff(
        userValue: userArrow.value,
        opponentValue: opp.value,
        userIsX: userArrow.isX,
        opponentIsX: opp.isX,
        userDistCm: userArrow.distanceCm,
        opponentDistCm: opp.distanceCm,
        userCloser: userCloser,
      );
    }
    setState(() {
      _userShootOff = userArrow;
      _oppShootOff = opp;
      _askCloser = outcome == ShootOffOutcome.undecided;
    });
  }

  Future<void> _confirmReset() async {
    final l = context.l10n;
    if (_finished || (_rows.isEmpty && _current.isEmpty)) {
      setState(() => _started = false);
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.elimAbandonTitle),
        content: Text(l.elimAbandonBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.elimKeepPlaying),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.elimAbandon),
          ),
        ],
      ),
    );
    if (ok == true && mounted) setState(() => _started = false);
  }

  void _undo() {
    if (_current.isNotEmpty && !_finished) {
      setState(() => _current.removeLast());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.elimTitle),
        actions: [
          if (_started)
            IconButton(
              tooltip: l.elimRestartTooltip,
              icon: const Icon(AppIcons.reset),
              onPressed: _confirmReset,
            ),
        ],
      ),
      body: _started ? _buildMatch(context) : _buildSetup(context),
    );
  }

  Widget _buildSetup(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final (lo, hi) = _level.range(_style);
    return ListView(
      padding: const EdgeInsets.all(Gap.lg),
      children: [
        Text(l.elimSetupIntro),
        const SizedBox(height: Gap.lg),
        Text(l.elimFormat),
        const SizedBox(height: Gap.sm),
        SegmentedButton<MatchStyle>(
          segments: [
            ButtonSegment(
              value: MatchStyle.sets,
              label: Text(l.matchStyle(MatchStyle.sets)),
              icon: const Icon(Icons.looks_6_outlined),
            ),
            ButtonSegment(
              value: MatchStyle.cumulative,
              label: Text(l.matchStyle(MatchStyle.cumulative)),
              icon: const Icon(Icons.add_chart),
            ),
          ],
          selected: {_style},
          onSelectionChanged: (s) => setState(() => _style = s.first),
        ),
        const SizedBox(height: Gap.sm),
        Text(
          _style == MatchStyle.sets ? l.elimRulesSets : l.elimRulesCumulative,
          style: context.text.bodySmall,
        ),
        const SizedBox(height: Gap.xl),
        Text(l.elimOpponentLevel),
        const SizedBox(height: Gap.sm),
        Wrap(
          spacing: Gap.sm,
          children: [
            for (final lv in OpponentLevel.values)
              ChoiceChip(
                label: Text(l.opponent(lv)),
                selected: lv == _level,
                onSelected: (_) => setState(() => _level = lv),
              ),
          ],
        ),
        const SizedBox(height: Gap.sm),
        Text(
          l.elimOpponentRange(f.number(lo), f.number(hi)),
          style: context.text.bodySmall,
        ),
        const SizedBox(height: Gap.xl),
        FilledButton.icon(
          onPressed: _start,
          icon: const Icon(Icons.play_arrow),
          label: Text(l.commonStart),
        ),
      ],
    );
  }

  Widget _buildMatch(BuildContext context) {
    final l = context.l10n;
    final cs = context.colors;
    final ac = context.appColors;
    final winner = _winner;
    final userWon = winner == Side.user;
    final label = _style == MatchStyle.sets
        ? l.elimScoreUnitSets
        : l.elimScoreUnitCumulative;
    final keys = keypadArrows(_face);
    return Column(
      children: [
        Container(
          width: double.infinity,
          color: cs.primaryContainer,
          padding: const EdgeInsets.all(Gap.md),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _Score(
                    name: l.elimYou,
                    value: _userScore,
                    color: cs.onPrimaryContainer,
                  ),
                  Text(label, style: TextStyle(color: cs.onPrimaryContainer)),
                  _Score(
                    name: l.elimOpponentWithLevel(l.opponent(_level)),
                    value: _oppScore,
                    color: cs.onPrimaryContainer,
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(Gap.md),
            children: [
              for (var i = 0; i < _rows.length; i++)
                _EndRow(
                  title: _style == MatchStyle.sets
                      ? l.elimSetN(i + 1)
                      : l.elimEndN(i + 1),
                  user: _rows[i].$1,
                  opp: _rows[i].$2,
                  sets: _style == MatchStyle.sets,
                ),
              if (!_finished && !_needsShootOff) _CurrentRow(arrows: _current),
              if (_needsShootOff || (_userShootOff != null))
                _ShootOffCard(
                  user: _userShootOff,
                  opp: _oppShootOff,
                  askCloser: _askCloser,
                  onCloser: (userCloser) =>
                      _playShootOff(_userShootOff!, userCloser: userCloser),
                  onDistance: (cm) => _playShootOff(
                    Arrow(
                      _userShootOff!.value,
                      isX: _userShootOff!.isX,
                      xCm: cm,
                      yCm: 0,
                    ),
                  ),
                ),
              if (winner != null)
                Card(
                  color: userWon ? ac.successContainer : ac.dangerContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(Gap.lg),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              userWon
                                  ? AppIcons.competition
                                  : Icons.sentiment_dissatisfied_outlined,
                              color: userWon
                                  ? ac.onSuccessContainer
                                  : ac.onDangerContainer,
                            ),
                            const SizedBox(width: Gap.sm),
                            Flexible(
                              child: Text(
                                userWon ? l.elimWon : l.elimLost,
                                style: context.text.headlineSmall?.copyWith(
                                  color: userWon
                                      ? ac.onSuccessContainer
                                      : ac.onDangerContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '$_userScore - $_oppScore',
                          style: AppText.numeric(
                            TextStyle(
                              color: userWon
                                  ? ac.onSuccessContainer
                                  : ac.onDangerContainer,
                            ),
                          ),
                        ),
                        const SizedBox(height: Gap.sm),
                        FilledButton.icon(
                          onPressed: _start,
                          icon: const Icon(AppIcons.reset),
                          label: Text(l.elimRematch),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (!_finished && !_askCloser)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(Gap.sm),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_needsShootOff)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(l.elimShootOffPrompt),
                    ),
                  ArrowKeypad(arrows: keys, onPick: _pick),
                  if (!_needsShootOff)
                    TextButton.icon(
                      onPressed: _current.isEmpty ? null : _undo,
                      icon: const Icon(AppIcons.undo),
                      label: Text(l.commonUndo),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Score extends StatelessWidget {
  const _Score({required this.name, required this.value, required this.color});
  final String name;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        '$value',
        style: context.text.headlineLarge?.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
      Text(name, style: TextStyle(color: color)),
    ],
  );
}

class _EndRow extends StatelessWidget {
  const _EndRow({
    required this.title,
    required this.user,
    required this.opp,
    required this.sets,
  });

  final String title;
  final List<Arrow> user;
  final List<Arrow> opp;
  final bool sets;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final u = totalOf(user), o = totalOf(opp);
    final result = !sets
        ? ''
        : (u > o ? l.elimSetUser : (u < o ? l.elimSetOpponent : l.elimSetDraw));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: context.text.titleSmall)),
                Text(result),
              ],
            ),
            const SizedBox(height: 6),
            _Line(who: l.elimYou, arrows: user, total: u),
            const SizedBox(height: Gap.xs),
            _Line(who: l.elimOpponent, arrows: opp, total: o),
          ],
        ),
      ),
    );
  }
}

/// Nombre del tirador en una columna fija (alinea las flechas de las dos
/// filas); si no cabe, se encoge en lugar de partirse.
class _Who extends StatelessWidget {
  const _Who(this.name);
  final String name;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 72,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(name, maxLines: 1),
    ),
  );
}

class _Line extends StatelessWidget {
  const _Line({required this.who, required this.arrows, required this.total});
  final String who;
  final List<Arrow> arrows;
  final int total;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _Who(who),
      for (final a in arrows)
        Padding(
          padding: const EdgeInsets.only(right: 4),
          child: ArrowChip(arrow: a),
        ),
      const Spacer(),
      Text('$total', style: const TextStyle(fontWeight: FontWeight.bold)),
    ],
  );
}

class _CurrentRow extends StatelessWidget {
  const _CurrentRow({required this.arrows});
  final List<Arrow> arrows;

  @override
  Widget build(BuildContext context) => Card(
    color: context.colors.secondaryContainer,
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          _Who(context.l10n.elimYou),
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: i < arrows.length
                  ? ArrowChip(arrow: arrows[i])
                  : const EmptyArrowChip(),
            ),
          const Spacer(),
          Text('${totalOf(arrows)}'),
        ],
      ),
    ),
  );
}

class _ShootOffCard extends StatefulWidget {
  const _ShootOffCard({
    required this.user,
    required this.opp,
    required this.askCloser,
    required this.onCloser,
    required this.onDistance,
  });

  final Arrow? user;
  final Arrow? opp;
  final bool askCloser;
  final ValueChanged<bool> onCloser;

  /// El usuario indica a cuántos cm del centro está su flecha.
  final ValueChanged<double> onDistance;

  @override
  State<_ShootOffCard> createState() => _ShootOffCardState();
}

class _ShootOffCardState extends State<_ShootOffCard> {
  final _cm = TextEditingController();

  @override
  void dispose() {
    _cm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final opp = widget.opp;
    final l = context.l10n;
    final oppDist = opp?.distanceCm;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.elimShootOffTitle, style: context.text.titleSmall),
            const SizedBox(height: 6),
            if (user != null && opp != null) ...[
              _Line(who: l.elimYou, arrows: [user], total: user.value),
              const SizedBox(height: Gap.xs),
              _Line(who: l.elimOpponent, arrows: [opp], total: opp.value),
            ] else
              Text(l.elimShootOffRule),
            if (widget.askCloser) ...[
              const SizedBox(height: 8),
              Text(
                l.elimTied(
                  oppDist == null
                      ? '?'
                      : l.commonCentimeters(context.fmt.number(oppDist, 1)),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _cm,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l.elimYourDistance,
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      final v = double.tryParse(_cm.text.replaceAll(',', '.'));
                      if (v != null && v >= 0) widget.onDistance(v);
                    },
                    child: Text(l.elimCompare),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(l.elimOrPickCloser),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => widget.onCloser(true),
                      child: Text(l.elimMine),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => widget.onCloser(false),
                      child: Text(l.elimOpponents),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
