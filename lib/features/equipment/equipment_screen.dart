import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/equipment.dart';
import '../../providers.dart';
import '../session_setup/setup_screen.dart' show newSessionId;

/// Gestión de perfiles de arco y de flechas: crear, editar, duplicar y
/// borrar. Editar parámetros técnicos crea una revisión nueva; las sesiones
/// anteriores conservan la configuración que usaron.
class EquipmentScreen extends ConsumerWidget {
  const EquipmentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => context.go('/')),
          title: const Text('Equipo'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Arcos'),
              Tab(text: 'Flechas'),
            ],
          ),
        ),
        body: const TabBarView(children: [_BowList(), _ArrowList()]),
      ),
    );
  }
}

String? _num(
  String text,
  String label,
  double min,
  double max,
  void Function(double?) set,
) {
  final t = text.trim().replaceAll(',', '.');
  if (t.isEmpty) {
    set(null);
    return null;
  }
  final v = double.tryParse(t);
  if (v == null || !v.isFinite || v < min || v > max) {
    return '$label: valor entre $min y $max';
  }
  set(v);
  return null;
}

Future<bool> _confirmDelete(BuildContext context, String name) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text('¿Borrar «$name»?'),
      content: const Text(
        'Las sesiones ya guardadas conservan la configuración que usaron.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Borrar'),
        ),
      ],
    ),
  );
  return ok ?? false;
}

class _BowList extends ConsumerWidget {
  const _BowList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(repositoryProvider);
    final bows = ref.watch(bowProfilesProvider);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'addBow',
        onPressed: () => _editBow(context, ref, null),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo arco'),
      ),
      body: bows.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) => list.isEmpty
            ? const _Empty(
                'Crea perfiles de arco (fuerza, fistmele…) para comparar qué '
                'configuración agrupa mejor.',
              )
            : ListView(
                padding: const EdgeInsets.only(bottom: 88),
                children: [
                  for (final p in list)
                    ListTile(
                      leading: const Icon(Icons.architecture),
                      title: Text(p.name),
                      subtitle: Text(
                        [
                          p.summary,
                          if (p.rev > 1) 'revisión ${p.rev}',
                        ].where((s) => s.isNotEmpty).join(' · '),
                      ),
                      onTap: () => _editBow(context, ref, p),
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) async {
                          if (v == 'edit') _editBow(context, ref, p);
                          if (v == 'dup') {
                            await repo.saveBow(
                              p.duplicate(newSessionId(), '${p.name} (copia)'),
                            );
                          }
                          if (v == 'del' &&
                              context.mounted &&
                              await _confirmDelete(context, p.name)) {
                            await repo.deleteBow(p.id);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('Editar')),
                          PopupMenuItem(value: 'dup', child: Text('Duplicar')),
                          PopupMenuItem(value: 'del', child: Text('Borrar')),
                        ],
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Future<void> _editBow(
    BuildContext context,
    WidgetRef ref,
    BowProfile? p,
  ) async {
    final repo = ref.read(repositoryProvider);
    final result = await showDialog<BowProfile>(
      context: context,
      builder: (_) => _BowDialog(existing: p),
    );
    if (result != null) await repo.saveBow(result);
  }
}

class _BowDialog extends StatefulWidget {
  const _BowDialog({this.existing});
  final BowProfile? existing;

  @override
  State<_BowDialog> createState() => _BowDialogState();
}

class _BowDialogState extends State<_BowDialog> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _lbs = TextEditingController(
    text: _fmt(widget.existing?.drawWeightLbs),
  );
  late final _brace = TextEditingController(
    text: _fmt(widget.existing?.braceHeightCm),
  );
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _lbs.dispose();
    _brace.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    double? lbs, brace;
    final err =
        (name.isEmpty
            ? 'Pon un nombre'
            : name.length > 100
            ? 'Nombre demasiado largo'
            : null) ??
        _num(_lbs.text, 'Fuerza (lb)', 5, 120, (v) => lbs = v) ??
        _num(_brace.text, 'Fistmele (cm)', 10, 40, (v) => brace = v);
    if (err != null) return setState(() => _error = err);
    final old = widget.existing;
    final BowProfile p;
    if (old == null) {
      p = BowProfile(
        id: newSessionId(),
        name: name,
        drawWeightLbs: lbs,
        braceHeightCm: brace,
      );
    } else {
      final changed = BowProfile(
        id: old.id,
        name: name,
        drawWeightLbs: lbs,
        braceHeightCm: brace,
        extra: old.extra,
      );
      p = old.sameSpecAs(changed)
          ? old.renamed(name)
          : old.revised(name: name, drawWeightLbs: lbs, braceHeightCm: brace);
    }
    Navigator.pop(context, p);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Nuevo arco' : 'Editar arco'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.existing != null)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  'Cambiar la fuerza o el fistmele crea una revisión nueva; '
                  'las sesiones anteriores conservan los valores antiguos.',
                ),
              ),
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            TextField(
              controller: _lbs,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Fuerza de las palas (lb)',
              ),
            ),
            TextField(
              controller: _brace,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Fistmele (cm)'),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _save, child: const Text('Guardar')),
      ],
    );
  }
}

class _ArrowList extends ConsumerWidget {
  const _ArrowList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(repositoryProvider);
    final arrows = ref.watch(arrowProfilesProvider);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'addArrow',
        onPressed: () => _edit(context, ref, null),
        icon: const Icon(Icons.add),
        label: const Text('Nuevas flechas'),
      ),
      body: arrows.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) => list.isEmpty
            ? const _Empty(
                'Crea perfiles de flechas (spine, peso de punta…) para '
                'compararlos y elegir tus mejores flechas.',
              )
            : ListView(
                padding: const EdgeInsets.only(bottom: 88),
                children: [
                  for (final p in list)
                    ListTile(
                      leading: const Icon(Icons.arrow_right_alt),
                      title: Text(p.name),
                      subtitle: Text(
                        [
                          if ((p.maker ?? '').isNotEmpty ||
                              (p.model ?? '').isNotEmpty)
                            '${p.maker ?? ''} ${p.model ?? ''}'.trim(),
                          p.summary,
                          if (p.rev > 1) 'revisión ${p.rev}',
                        ].join(' · '),
                      ),
                      onTap: () => _edit(context, ref, p),
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) async {
                          if (v == 'edit') _edit(context, ref, p);
                          if (v == 'dup') {
                            await repo.saveArrow(
                              p.duplicate(newSessionId(), '${p.name} (copia)'),
                            );
                          }
                          if (v == 'del' &&
                              context.mounted &&
                              await _confirmDelete(context, p.name)) {
                            await repo.deleteArrow(p.id);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('Editar')),
                          PopupMenuItem(value: 'dup', child: Text('Duplicar')),
                          PopupMenuItem(value: 'del', child: Text('Borrar')),
                        ],
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    ArrowProfile? p,
  ) async {
    final repo = ref.read(repositoryProvider);
    final result = await showDialog<ArrowProfile>(
      context: context,
      builder: (_) => _ArrowDialog(existing: p),
    );
    if (result != null) await repo.saveArrow(result);
  }
}

class _ArrowDialog extends StatefulWidget {
  const _ArrowDialog({this.existing});
  final ArrowProfile? existing;

  @override
  State<_ArrowDialog> createState() => _ArrowDialogState();
}

class _ArrowDialogState extends State<_ArrowDialog> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _count = TextEditingController(
    text: '${widget.existing?.count ?? 12}',
  );
  late final _maker = TextEditingController(text: widget.existing?.maker);
  late final _model = TextEditingController(text: widget.existing?.model);
  late final _spine = TextEditingController(text: widget.existing?.spine);
  late final _dia = TextEditingController(
    text: _fmt(widget.existing?.diameterMm),
  );
  late final _shaft = TextEditingController(
    text: _fmt(widget.existing?.shaftWeightGr),
  );
  late final _point = TextEditingController(
    text: _fmt(widget.existing?.pointWeightGr),
  );
  String? _error;

  @override
  void dispose() {
    for (final c in [
      _name,
      _count,
      _maker,
      _model,
      _spine,
      _dia,
      _shaft,
      _point,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _opt(TextEditingController c) {
    final t = c.text.trim();
    return t.isEmpty ? null : t;
  }

  void _save() {
    final name = _name.text.trim();
    final count = int.tryParse(_count.text.trim());
    double? dia, shaft, point;
    final err =
        (name.isEmpty
            ? 'Pon un nombre'
            : name.length > 100
            ? 'Nombre demasiado largo'
            : null) ??
        (count == null || count < 1 || count > 99
            ? 'Nº de flechas: entre 1 y 99'
            : null) ??
        _num(_dia.text, 'Diámetro (mm)', 2, 15, (v) => dia = v) ??
        _num(_shaft.text, 'Peso del asta (gr)', 1, 1000, (v) => shaft = v) ??
        _num(_point.text, 'Punta (gr)', 1, 500, (v) => point = v);
    if (err != null) return setState(() => _error = err);
    final old = widget.existing;
    final spec = ArrowProfile(
      id: old?.id ?? newSessionId(),
      name: name,
      count: count!,
      maker: _opt(_maker),
      model: _opt(_model),
      spine: _opt(_spine),
      diameterMm: dia,
      shaftWeightGr: shaft,
      pointWeightGr: point,
      extra: old?.extra ?? const {},
    );
    final ArrowProfile p;
    if (old == null) {
      p = spec;
    } else if (old.sameSpecAs(spec)) {
      p = old.renamed(name);
    } else {
      p = old.revised(
        name: name,
        count: spec.count,
        maker: spec.maker,
        model: spec.model,
        spine: spec.spine,
        diameterMm: dia,
        shaftWeightGr: shaft,
        pointWeightGr: point,
      );
    }
    Navigator.pop(context, p);
  }

  @override
  Widget build(BuildContext context) {
    Widget field(
      TextEditingController c,
      String label, {
      bool number = false,
    }) => TextField(
      controller: c,
      keyboardType: number
          ? const TextInputType.numberWithOptions(decimal: true)
          : null,
      decoration: InputDecoration(labelText: label),
    );
    return AlertDialog(
      title: Text(
        widget.existing == null ? 'Nuevas flechas' : 'Editar flechas',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.existing != null)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  'Cambiar las especificaciones crea una revisión nueva; las '
                  'sesiones anteriores conservan las antiguas.',
                ),
              ),
            field(_name, 'Nombre'),
            field(_count, 'Nº de flechas (numeradas 1…N)', number: true),
            field(_maker, 'Fabricante (opcional)'),
            field(_model, 'Modelo (opcional)'),
            field(_spine, 'Spine'),
            field(_dia, 'Diámetro (mm)', number: true),
            field(_shaft, 'Peso del asta (gr)', number: true),
            field(_point, 'Peso de la punta (gr)', number: true),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _save, child: const Text('Guardar')),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );
}

String _fmt(double? v) => v == null
    ? ''
    : (v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString());
