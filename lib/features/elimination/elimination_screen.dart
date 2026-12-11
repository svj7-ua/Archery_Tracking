import 'package:material_ui/material_ui.dart';

import '../../domain/keypad.dart';
import '../../domain/match/cumulative_match.dart';
import '../../domain/match/match_common.dart';
import '../../domain/match/opponent.dart';
import '../../domain/match/set_match.dart';
import '../../domain/scoring.dart';
import '../../domain/target_faces.dart';
import '../../ui/arrow_widgets.dart';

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
    if (_finished || (_rows.isEmpty && _current.isEmpty)) {
      setState(() => _started = false);
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Abandonar la eliminatoria?'),
        content: const Text('Se perderá el marcador actual.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Seguir'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Abandonar'),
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Eliminatoria'),
        actions: [
          if (_started)
            IconButton(
              tooltip: 'Reiniciar',
              icon: const Icon(Icons.refresh),
              onPressed: _confirmReset,
            ),
        ],
      ),
      body: _started ? _buildMatch(context) : _buildSetup(context),
    );
  }

  Widget _buildSetup(BuildContext context) {
    final (lo, hi) = _level.range(_style);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Practica eliminatorias contra un rival simulado. '
          'No se guarda ningún registro.',
        ),
        const SizedBox(height: 16),
        const Text('Formato'),
        const SizedBox(height: 8),
        SegmentedButton<MatchStyle>(
          segments: const [
            ButtonSegment(
              value: MatchStyle.sets,
              label: Text('Sets'),
              icon: Icon(Icons.looks_6_outlined),
            ),
            ButtonSegment(
              value: MatchStyle.cumulative,
              label: Text('Acumulada'),
              icon: Icon(Icons.add_chart),
            ),
          ],
          selected: {_style},
          onSelectionChanged: (s) => setState(() => _style = s.first),
        ),
        const SizedBox(height: 8),
        Text(
          _style == MatchStyle.sets
              ? 'Recurvo / desnudo: sets de 3 flechas. Set ganado = 2 puntos, '
                    'empate = 1. Gana quien llega antes a 6. 5-5: flecha de desempate.'
              : 'Compuesto: 5 tiradas de 3 flechas (máx. 150). Gana el mayor '
                    'total. Empate: flecha de desempate.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 24),
        const Text('Nivel del rival'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final l in OpponentLevel.values)
              ChoiceChip(
                label: Text(l.label),
                selected: l == _level,
                onSelected: (_) => setState(() => _level = l),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Puntuación del rival por tirada de 3 flechas: $lo – $hi',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _start,
          icon: const Icon(Icons.play_arrow),
          label: const Text('Empezar'),
        ),
      ],
    );
  }

  Widget _buildMatch(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final winner = _winner;
    final label = _style == MatchStyle.sets ? 'puntos' : 'total';
    final keys = keypadArrows(_face);
    return Column(
      children: [
        Container(
          width: double.infinity,
          color: cs.primaryContainer,
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _Score(
                    name: 'Tú',
                    value: _userScore,
                    color: cs.onPrimaryContainer,
                  ),
                  Text(
                    '$label${_style == MatchStyle.sets ? ' (a 6)' : ''}',
                    style: TextStyle(color: cs.onPrimaryContainer),
                  ),
                  _Score(
                    name: 'Rival · ${_level.label}',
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
            padding: const EdgeInsets.all(12),
            children: [
              for (var i = 0; i < _rows.length; i++)
                _EndRow(
                  title: _style == MatchStyle.sets
                      ? 'Set ${i + 1}'
                      : 'Tirada ${i + 1}',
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
                  color: winner == Side.user
                      ? Colors.green.shade100
                      : Colors.red.shade100,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          winner == Side.user
                              ? '¡Has ganado!'
                              : 'Ha ganado el rival',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(color: Colors.black87),
                        ),
                        Text(
                          '$_userScore - $_oppScore',
                          style: const TextStyle(color: Colors.black87),
                        ),
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          onPressed: _start,
                          icon: const Icon(Icons.replay),
                          label: const Text('Revancha'),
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
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_needsShootOff)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 6),
                      child: Text('Desempate: anota tu flecha'),
                    ),
                  ArrowKeypad(arrows: keys, onPick: _pick),
                  if (!_needsShootOff)
                    TextButton.icon(
                      onPressed: _current.isEmpty ? null : _undo,
                      icon: const Icon(Icons.undo),
                      label: const Text('Deshacer'),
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
        style: Theme.of(context).textTheme.headlineLarge
            ?.copyWith(color: color, fontWeight: FontWeight.bold),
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
    final u = totalOf(user), o = totalOf(opp);
    final result = !sets
        ? ''
        : (u > o ? '+2 para ti' : (u < o ? '+2 rival' : '1 - 1'));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Text(result),
              ],
            ),
            const SizedBox(height: 6),
            _Line(who: 'Tú', arrows: user, total: u),
            const SizedBox(height: 4),
            _Line(who: 'Rival', arrows: opp, total: o),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.who, required this.arrows, required this.total});
  final String who;
  final List<Arrow> arrows;
  final int total;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(width: 48, child: Text(who)),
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
    color: Theme.of(context).colorScheme.secondaryContainer,
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          const SizedBox(width: 48, child: Text('Tú')),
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
    final oppDist = opp?.distanceCm;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Flecha de desempate',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            if (user != null && opp != null) ...[
              _Line(who: 'Tú', arrows: [user], total: user.value),
              const SizedBox(height: 4),
              _Line(who: 'Rival', arrows: [opp], total: opp.value),
            ] else
              const Text(
                'Gana la flecha de mayor valor; si empatan, la más cercana al centro.',
              ),
            if (widget.askCloser) ...[
              const SizedBox(height: 8),
              Text(
                'Empate en valor. La flecha del rival está a '
                '${oppDist?.toStringAsFixed(1) ?? '?'} cm del centro.',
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
                      decoration: const InputDecoration(
                        labelText: 'La tuya está a (cm)',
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
                    child: const Text('Comparar'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text('o indica directamente cuál está más cerca:'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => widget.onCloser(true),
                      child: const Text('La mía'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => widget.onCloser(false),
                      child: const Text('La del rival'),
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
