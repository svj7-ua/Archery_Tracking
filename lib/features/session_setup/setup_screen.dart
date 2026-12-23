import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../domain/equipment.dart';
import '../../domain/round_templates.dart';
import '../../domain/session_models.dart';
import '../../domain/target_faces.dart';
import '../../providers.dart';
import '../equipment/equipment_screen.dart';
import '../../l10n/l10n.dart';
import '../../ui/app_icons.dart';
import '../../ui/equipment_text.dart';
import '../../ui/theme/tokens.dart';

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
  ShootingMode _mode = ShootingMode.competition;
  String? _bowId;
  String? _arrowId;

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
  String? _indoorProblem(AppLocalizations l) {
    if (_indoor && _rounds.any((r) => r.distanceM > 25)) {
      return l.setupErrIndoorTooFar;
    }
    if (!_indoor &&
        _bow == BowType.compound &&
        _rounds.every((r) => r.distanceM <= 25) &&
        _rounds.any((r) => r.face.spots > 1)) {
      return l.setupErrCompoundTriple;
    }
    return null;
  }

  Future<void> _start() async {
    if (_starting) return;
    final l = context.l10n;
    final problem =
        _indoorProblem(l) ??
        (_mode == ShootingMode.arrowSelection && _arrowId == null
            ? l.setupErrPickArrows
            : null);
    if (problem != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(problem)));
      return;
    }
    setState(() => _starting = true);
    try {
      final bow = _find(ref.read(bowProfilesProvider).value, _bowId);
      final arrow = _find(ref.read(arrowProfilesProvider).value, _arrowId);
      if (_mode == ShootingMode.arrowSelection && arrow == null) {
        throw StateError('arrow profile missing');
      }
      final session = ArcherySession(
        id: newSessionId(),
        date: DateTime.now(),
        bow: _bow,
        name: _name.text.trim().isEmpty ? null : _name.text.trim(),
        indoor: _indoor,
        mode: _mode,
        bowProfile: bow,
        arrowProfile: arrow,
        rounds: [for (final r in _rounds) SessionRound(r)],
      );
      await ref.read(repositoryProvider).save(session);
      if (mounted) context.go(sessionPath(session.id));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.setupErrCreateFailed)));
      }
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final totalArrows = _rounds.fold(0, (s, r) => s + r.totalArrows);
    final bows = ref.watch(bowProfilesProvider).value ?? const <BowProfile>[];
    final arrows =
        ref.watch(arrowProfilesProvider).value ?? const <ArrowProfile>[];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _mode.scored ? l.setupTitleScored : l.setupTitleMode(l.mode(_mode)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(Gap.lg),
        children: [
          DropdownButtonFormField<RoundTemplate?>(
            initialValue: _template,
            decoration: InputDecoration(
              labelText: l.setupTemplateLabel,
              border: const OutlineInputBorder(),
            ),
            items: [
              DropdownMenuItem(value: null, child: Text(l.setupTemplateCustom)),
              for (final t in roundTemplates)
                DropdownMenuItem(value: t, child: Text(l.template(t))),
            ],
            onChanged: _applyTemplate,
          ),
          const SizedBox(height: Gap.lg),
          TextField(
            controller: _name,
            decoration: InputDecoration(
              labelText: l.setupNameLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: Gap.lg),
          Text(l.setupModeLabel),
          const SizedBox(height: Gap.sm),
          SegmentedButton<ShootingMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ShootingMode.competition,
                label: _ModeLabel(
                  icon: AppIcons.mode(ShootingMode.competition),
                  text: l.setupModeShortCompetition,
                ),
              ),
              ButtonSegment(
                value: ShootingMode.training,
                label: _ModeLabel(
                  icon: AppIcons.mode(ShootingMode.training),
                  text: l.setupModeShortTraining,
                ),
              ),
              ButtonSegment(
                value: ShootingMode.arrowSelection,
                label: _ModeLabel(
                  icon: AppIcons.mode(ShootingMode.arrowSelection),
                  text: l.setupModeShortArrowSelection,
                ),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (s) => setState(() {
              _mode = s.first;
              if (_mode == ShootingMode.arrowSelection) {
                _template = null;
                _rounds = [
                  const RoundSpec(
                    face: wa40,
                    distanceM: 18,
                    ends: 4,
                    arrowsPerEnd: 6,
                  ),
                ];
                _indoor = true;
              }
            }),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(switch (_mode) {
              ShootingMode.competition => l.setupModeHintCompetition,
              ShootingMode.training => l.setupModeHintTraining,
              ShootingMode.arrowSelection => l.setupModeHintArrowSelection,
            }, style: Theme.of(context).textTheme.bodySmall),
          ),
          const SizedBox(height: Gap.lg),
          DropdownButtonFormField<String?>(
            initialValue: bows.any((b) => b.id == _bowId) ? _bowId : null,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l.setupBowProfileOptional,
              border: const OutlineInputBorder(),
            ),
            items: [
              DropdownMenuItem(value: null, child: Text(l.setupNoProfile)),
              for (final b in bows)
                DropdownMenuItem(
                  value: b.id,
                  child: Text(
                    context.bowLabel(b),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (v) => setState(() => _bowId = v),
          ),
          const SizedBox(height: Gap.lg),
          DropdownButtonFormField<String?>(
            initialValue: arrows.any((a) => a.id == _arrowId) ? _arrowId : null,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: _mode == ShootingMode.arrowSelection
                  ? l.setupArrowProfileRequired
                  : l.setupArrowProfileOptional,
              border: const OutlineInputBorder(),
            ),
            items: [
              if (_mode != ShootingMode.arrowSelection)
                DropdownMenuItem(value: null, child: Text(l.setupNoProfile)),
              for (final a in arrows)
                DropdownMenuItem(
                  value: a.id,
                  child: Text(
                    context.arrowLabel(a),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (v) => setState(() => _arrowId = v),
          ),
          if (bows.isEmpty || arrows.isEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                // Encima del formulario: al volver se conserva lo rellenado y los
                // perfiles nuevos aparecen en los desplegables.
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const EquipmentScreen(),
                  ),
                ),
                child: Text(l.setupCreateProfiles),
              ),
            ),
          const SizedBox(height: Gap.lg),
          Text(l.setupBowTypeLabel),
          const SizedBox(height: Gap.sm),
          SegmentedButton<BowType>(
            segments: [
              for (final b in BowType.values)
                ButtonSegment(value: b, label: Text(l.bowType(b))),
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
            title: Text(l.setupIndoorTitle),
            subtitle: Text(
              _bow == BowType.compound
                  ? l.setupIndoorHintCompound
                  : l.setupIndoorHintDefault,
            ),
            value: _indoor,
            onChanged: (v) => setState(() => _indoor = v),
          ),
          const Divider(),
          Row(
            children: [
              Expanded(
                child: Text(
                  l.setupRoundsSummary(
                    _rounds.length,
                    l.commonArrows(totalArrows),
                  ),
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
                icon: const Icon(AppIcons.add),
                label: Text(l.setupAddRound),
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
          const SizedBox(height: Gap.lg),
          FilledButton.icon(
            onPressed: _starting ? null : _start,
            icon: const Icon(Icons.play_arrow),
            label: Text(l.setupStart),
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
    final l = context.l10n;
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
                    l.setupRoundTitle(index + 1),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                if (canRemove)
                  IconButton(
                    tooltip: l.setupRemoveRound,
                    onPressed: onRemove,
                    icon: const Icon(AppIcons.delete),
                  ),
              ],
            ),
            DropdownButtonFormField<TargetFace>(
              initialValue: spec.face,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.setupFaceLabel),
              items: [
                for (final f in allFaces)
                  DropdownMenuItem(value: f, child: Text(l.face(f))),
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
              decoration: InputDecoration(labelText: l.setupDistanceLabel),
              items: [
                for (final d in standardDistances)
                  DropdownMenuItem(
                    value: d,
                    child: Text(
                      spec.face.officialDistances.contains(d)
                          ? l.setupDistanceOfficial(l.commonMeters('$d'))
                          : l.commonMeters('$d'),
                    ),
                  ),
              ],
              onChanged: (d) =>
                  d == null ? null : onChanged(_copy(distanceM: d)),
            ),
            const SizedBox(height: Gap.sm),
            Row(
              children: [
                Expanded(
                  child: _Stepper(
                    label: l.setupEndsLabel,
                    value: spec.ends,
                    min: 1,
                    max: 60,
                    onChanged: (v) => onChanged(_copy(ends: v)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Stepper(
                    label: l.setupArrowsPerEndLabel,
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
              tooltip: context.l10n.setupDecrease,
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
              tooltip: context.l10n.setupIncrease,
              icon: const Icon(AppIcons.add),
            ),
          ],
        ),
      ],
    );
  }
}

T? _find<T extends Object>(List<T>? list, String? id) {
  if (list == null || id == null) return null;
  for (final p in list) {
    final pid = p is BowProfile ? p.id : (p as ArrowProfile).id;
    if (pid == id) return p;
  }
  return null;
}

/// Icono sobre el texto: en un móvil cada segmento es demasiado estrecho para
/// ponerlos en fila sin partir la palabra. Con letra muy grande, se encoge.
class _ModeLabel extends StatelessWidget {
  const _ModeLabel({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Gap.sm),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18),
        const SizedBox(height: Gap.xs),
        FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1)),
      ],
    ),
  );
}
