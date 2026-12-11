import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../domain/round_templates.dart';
import '../../domain/session_models.dart';
import '../../domain/target_faces.dart';
import '../../providers.dart';

String newSessionId() =>
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}'
    '${math.Random().nextInt(1 << 20).toRadixString(36)}';

class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _name = TextEditingController();
  BowType _bow = BowType.recurve;
  bool _indoor = false;
  RoundTemplate? _template;
  List<RoundSpec> _rounds = [
    const RoundSpec(face: wa122, distanceM: 70, ends: 6, arrowsPerEnd: 6),
  ];
  bool _starting = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _applyTemplate(RoundTemplate? t) {
    setState(() {
      _template = t;
      if (t == null) return;
      _rounds = [...t.rounds];
      _indoor = t.indoor;
      if (!t.bows.contains(_bow)) _bow = t.bows.first;
    });
  }

  void _updateRound(int i, RoundSpec r) => setState(() {
    _rounds = [..._rounds]..[i] = r;
    _template = null; // la configuración ya no coincide con la plantilla
  });

  /// «Sala» solo tiene sentido con distancias de recinto cubierto (≤ 25 m):
  /// con compuesto activa la regla del 10 interior, que al aire libre
  /// puntuaría mal.
  String? get _indoorProblem {
    if (_indoor && _rounds.any((r) => r.distanceM > 25)) {
      return 'Sala solo es válida con distancias de 25 m o menos.';
    }
    if (!_indoor &&
        _bow == BowType.compound &&
        _rounds.every((r) => r.distanceM <= 25) &&
        _rounds.any((r) => r.face.spots > 1)) {
      return 'Con diana triple en compuesto activa «Sala» (10 interior).';
    }
    return null;
  }

  Future<void> _start() async {
    if (_starting) return;
    final problem = _indoorProblem;
    if (problem != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(problem)));
      return;
    }
    setState(() => _starting = true);
    try {
      final session = ArcherySession(
        id: newSessionId(),
        date: DateTime.now(),
        bow: _bow,
        name: _name.text.trim().isEmpty ? null : _name.text.trim(),
        indoor: _indoor,
        rounds: [for (final r in _rounds) SessionRound(r)],
      );
      await ref.read(repositoryProvider).save(session);
      if (mounted) context.go(sessionPath(session.id));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo crear la sesión: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalArrows = _rounds.fold(0, (s, r) => s + r.totalArrows);
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo tiro conteado')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<RoundTemplate?>(
            initialValue: _template,
            decoration: const InputDecoration(
              labelText: 'Plantilla rápida',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('Personalizada')),
              for (final t in roundTemplates)
                DropdownMenuItem(value: t, child: Text(t.name)),
            ],
            onChanged: _applyTemplate,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'Nombre (opcional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Tipo de arco'),
          const SizedBox(height: 8),
          SegmentedButton<BowType>(
            segments: [
              for (final b in BowType.values)
                ButtonSegment(value: b, label: Text(b.label)),
            ],
            selected: {_bow},
            onSelectionChanged: (s) => setState(() {
              _bow = s.first;
              // La plantilla elegida ya no es oficial para este arco.
              if (_template != null && !_template!.bows.contains(_bow)) {
                _template = null;
              }
            }),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Sala'),
            subtitle: Text(
              _bow == BowType.compound
                  ? 'Compuesto en sala: solo puntúa 10 el 10 interior (X)'
                  : 'Tiro en recinto cubierto (18 / 25 m)',
            ),
            value: _indoor,
            onChanged: (v) => setState(() => _indoor = v),
          ),
          const Divider(),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Tandas (${_rounds.length}) · $totalArrows flechas',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton.icon(
                onPressed: _rounds.length >= 8
                    ? null
                    : () => setState(() {
                        _rounds = [..._rounds, _rounds.last];
                        _template = null;
                      }),
                icon: const Icon(Icons.add),
                label: const Text('Añadir tanda'),
              ),
            ],
          ),
          for (var i = 0; i < _rounds.length; i++)
            _RoundEditor(
              index: i,
              spec: _rounds[i],
              canRemove: _rounds.length > 1,
              onChanged: (r) => _updateRound(i, r),
              onRemove: () => setState(() {
                _rounds = [..._rounds]..removeAt(i);
                _template = null;
              }),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _starting ? null : _start,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Empezar'),
          ),
        ],
      ),
    );
  }
}

class _RoundEditor extends StatelessWidget {
  const _RoundEditor({
    required this.index,
    required this.spec,
    required this.canRemove,
    required this.onChanged,
    required this.onRemove,
  });

  final int index;
  final RoundSpec spec;
  final bool canRemove;
  final ValueChanged<RoundSpec> onChanged;
  final VoidCallback onRemove;

  RoundSpec _copy({
    TargetFace? face,
    int? distanceM,
    int? ends,
    int? arrowsPerEnd,
  }) => RoundSpec(
    face: face ?? spec.face,
    distanceM: distanceM ?? spec.distanceM,
    ends: ends ?? spec.ends,
    arrowsPerEnd: arrowsPerEnd ?? spec.arrowsPerEnd,
  );

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Tanda ${index + 1}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                if (canRemove)
                  IconButton(
                    tooltip: 'Quitar tanda',
                    onPressed: onRemove,
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
            DropdownButtonFormField<TargetFace>(
              initialValue: spec.face,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Diana'),
              items: [
                for (final f in allFaces)
                  DropdownMenuItem(value: f, child: Text(f.name)),
              ],
              onChanged: (f) {
                if (f == null) return;
                // Distancia oficial de esa diana si la actual no lo es.
                final d = f.officialDistances.contains(spec.distanceM)
                    ? spec.distanceM
                    : f.officialDistances.first;
                onChanged(_copy(face: f, distanceM: d));
              },
            ),
            DropdownButtonFormField<int>(
              initialValue: spec.distanceM,
              decoration: const InputDecoration(labelText: 'Distancia'),
              items: [
                for (final d in standardDistances)
                  DropdownMenuItem(
                    value: d,
                    child: Text(
                      spec.face.officialDistances.contains(d)
                          ? '$d m  (oficial)'
                          : '$d m',
                    ),
                  ),
              ],
              onChanged: (d) =>
                  d == null ? null : onChanged(_copy(distanceM: d)),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _Stepper(
                    label: 'Tiradas',
                    value: spec.ends,
                    min: 1,
                    max: 60,
                    onChanged: (v) => onChanged(_copy(ends: v)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Stepper(
                    label: 'Flechas/tirada',
                    value: spec.arrowsPerEnd,
                    min: 1,
                    max: 12,
                    onChanged: (v) => onChanged(_copy(arrowsPerEnd: v)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Row(
          children: [
            IconButton.outlined(
              onPressed: value > min ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove),
            ),
            Expanded(
              child: Text(
                '$value',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton.outlined(
              onPressed: value < max ? () => onChanged(value + 1) : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ],
    );
  }
}
