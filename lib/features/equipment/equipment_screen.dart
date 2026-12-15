import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/equipment.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../ui/app_icons.dart';
import '../../ui/equipment_text.dart';
import '../../ui/format.dart';
import '../../ui/theme/tokens.dart';
import '../../ui/widgets.dart';
import '../session_setup/setup_screen.dart' show newSessionId;

/// Gestión de perfiles de arco y de flechas: crear, editar, duplicar y
/// borrar. Editar parámetros técnicos crea una revisión nueva; las sesiones
/// anteriores conservan la configuración que usaron.
class EquipmentScreen extends ConsumerWidget {
  const EquipmentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.navEquipment),
          bottom: TabBar(
            tabs: [
              Tab(icon: const BowGlyph(), text: l.equipTabBows),
              Tab(icon: const ArrowGlyph(), text: l.equipTabArrows),
            ],
          ),
        ),
        body: const TabBarView(children: [_BowList(), _ArrowList()]),
      ),
    );
  }
}

String? _num(
  BuildContext context,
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
    final f = context.fmt;
    return context.l10n.equipErrRange(label, f.compact(min), f.compact(max));
  }
  set(v);
  return null;
}

Future<bool> _confirmDelete(BuildContext context, String name) async {
  final l = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.equipDeleteTitle(name)),
      content: Text(l.equipDeleteBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l.commonDelete),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Menú de acciones de una fila: editar, duplicar, borrar.
class _RowMenu extends StatelessWidget {
  const _RowMenu({required this.onSelected});
  final void Function(String) onSelected;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return PopupMenuButton<String>(
      tooltip: l.equipMoreActions,
      onSelected: onSelected,
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'edit',
          child: ListTile(
            leading: const Icon(AppIcons.edit),
            title: Text(l.commonEdit),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: 'dup',
          child: ListTile(
            leading: const Icon(AppIcons.duplicate),
            title: Text(l.commonDuplicate),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: 'del',
          child: ListTile(
            leading: const Icon(AppIcons.delete),
            title: Text(l.commonDelete),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}

class _BowList extends ConsumerWidget {
  const _BowList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final repo = ref.read(repositoryProvider);
    final bows = ref.watch(bowProfilesProvider);
    return Scaffold(
      // Con la lista vacía el botón está en el estado vacío.
      floatingActionButton: (bows.value?.isEmpty ?? true)
          ? null
          : FloatingActionButton.extended(
              heroTag: 'addBow',
              onPressed: () => _editBow(context, ref, null),
              icon: const Icon(AppIcons.add),
              label: Text(l.equipNewBow),
            ),
      body: bows.when(
        loading: () => const LoadingView(),
        error: (e, _) =>
            LoadErrorView(onRetry: () => ref.invalidate(bowProfilesProvider)),
        data: (list) => list.isEmpty
            ? EmptyState(
                icon: const BowGlyph(),
                title: l.equipEmptyBowsTitle,
                message: l.equipEmptyBowsBody,
                action: FilledButton.icon(
                  onPressed: () => _editBow(context, ref, null),
                  icon: const Icon(AppIcons.add),
                  label: Text(l.equipNewBow),
                ),
              )
            : ListView(
                padding: const EdgeInsets.only(bottom: 88),
                children: [
                  for (final p in list)
                    ListTile(
                      leading: const BowGlyph(),
                      title: Text(p.name),
                      subtitle: Text(
                        [
                          context.bowSummary(p),
                          if (p.rev > 1) l.equipRevision(p.rev),
                        ].where((s) => s.isNotEmpty).join(' · '),
                      ),
                      onTap: () => _editBow(context, ref, p),
                      trailing: _RowMenu(
                        onSelected: (v) async {
                          if (v == 'edit') _editBow(context, ref, p);
                          if (v == 'dup') {
                            await repo.saveBow(
                              p.duplicate(
                                newSessionId(),
                                l.equipCopyName(p.name),
                              ),
                            );
                          }
                          if (v == 'del' &&
                              context.mounted &&
                              await _confirmDelete(context, p.name)) {
                            await repo.deleteBow(p.id);
                          }
                        },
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
    final l = context.l10n;
    final name = _name.text.trim();
    double? lbs, brace;
    final err =
        (name.isEmpty
            ? l.equipErrNameRequired
            : name.length > 100
            ? l.equipErrNameTooLong
            : null) ??
        _num(
          context,
          _lbs.text,
          l.equipLabelDrawWeight,
          5,
          120,
          (v) => lbs = v,
        ) ??
        _num(context, _brace.text, l.equipLabelBrace, 10, 40, (v) => brace = v);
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
    final l = context.l10n;
    return AlertDialog(
      title: Text(widget.existing == null ? l.equipNewBow : l.equipEditBow),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.existing != null)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.sm),
                child: Text(l.equipBowRevisionNote),
              ),
            TextField(
              controller: _name,
              decoration: InputDecoration(labelText: l.equipFieldName),
            ),
            TextField(
              controller: _lbs,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l.equipFieldDrawWeight),
            ),
            TextField(
              controller: _brace,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l.equipFieldBrace),
            ),
            if (_error != null) _DialogError(_error!),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.commonCancel),
        ),
        FilledButton(onPressed: _save, child: Text(l.commonSave)),
      ],
    );
  }
}

class _DialogError extends StatelessWidget {
  const _DialogError(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Gap.sm),
    child: Row(
      children: [
        Icon(AppIcons.error, size: IconSizes.sm, color: context.colors.error),
        const SizedBox(width: Gap.xs),
        Expanded(
          child: Text(text, style: TextStyle(color: context.colors.error)),
        ),
      ],
    ),
  );
}

class _ArrowList extends ConsumerWidget {
  const _ArrowList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final repo = ref.read(repositoryProvider);
    final arrows = ref.watch(arrowProfilesProvider);
    return Scaffold(
      floatingActionButton: (arrows.value?.isEmpty ?? true)
          ? null
          : FloatingActionButton.extended(
              heroTag: 'addArrow',
              onPressed: () => _edit(context, ref, null),
              icon: const Icon(AppIcons.add),
              label: Text(l.equipNewArrows),
            ),
      body: arrows.when(
        loading: () => const LoadingView(),
        error: (e, _) =>
            LoadErrorView(onRetry: () => ref.invalidate(arrowProfilesProvider)),
        data: (list) => list.isEmpty
            ? EmptyState(
                icon: const ArrowGlyph(),
                title: l.equipEmptyArrowsTitle,
                message: l.equipEmptyArrowsBody,
                action: FilledButton.icon(
                  onPressed: () => _edit(context, ref, null),
                  icon: const Icon(AppIcons.add),
                  label: Text(l.equipNewArrows),
                ),
              )
            : ListView(
                padding: const EdgeInsets.only(bottom: 88),
                children: [
                  for (final p in list)
                    ListTile(
                      leading: const ArrowGlyph(),
                      title: Text(p.name),
                      subtitle: Text(
                        [
                          if ((p.maker ?? '').isNotEmpty ||
                              (p.model ?? '').isNotEmpty)
                            '${p.maker ?? ''} ${p.model ?? ''}'.trim(),
                          context.arrowSummary(p),
                          if (p.rev > 1) l.equipRevision(p.rev),
                        ].join(' · '),
                      ),
                      onTap: () => _edit(context, ref, p),
                      trailing: _RowMenu(
                        onSelected: (v) async {
                          if (v == 'edit') _edit(context, ref, p);
                          if (v == 'dup') {
                            await repo.saveArrow(
                              p.duplicate(
                                newSessionId(),
                                l.equipCopyName(p.name),
                              ),
                            );
                          }
                          if (v == 'del' &&
                              context.mounted &&
                              await _confirmDelete(context, p.name)) {
                            await repo.deleteArrow(p.id);
                          }
                        },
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
    final l = context.l10n;
    final name = _name.text.trim();
    final count = int.tryParse(_count.text.trim());
    double? dia, shaft, point;
    final err =
        (name.isEmpty
            ? l.equipErrNameRequired
            : name.length > 100
            ? l.equipErrNameTooLong
            : null) ??
        (count == null || count < 1 || count > 99
            ? l.equipErrArrowCount
            : null) ??
        _num(context, _dia.text, l.equipLabelDiameter, 2, 15, (v) => dia = v) ??
        _num(
          context,
          _shaft.text,
          l.equipLabelShaftWeight,
          1,
          1000,
          (v) => shaft = v,
        ) ??
        _num(
          context,
          _point.text,
          l.equipLabelPointWeight,
          1,
          500,
          (v) => point = v,
        );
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
    final l = context.l10n;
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
        widget.existing == null ? l.equipNewArrows : l.equipEditArrows,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.existing != null)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.sm),
                child: Text(l.equipArrowRevisionNote),
              ),
            field(_name, l.equipFieldName),
            field(_count, l.equipFieldArrowCount, number: true),
            field(_maker, l.equipFieldMaker),
            field(_model, l.equipFieldModel),
            field(_spine, l.equipFieldSpine),
            field(_dia, l.equipFieldDiameter, number: true),
            field(_shaft, l.equipFieldShaftWeight, number: true),
            field(_point, l.equipFieldPointWeight, number: true),
            if (_error != null) _DialogError(_error!),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.commonCancel),
        ),
        FilledButton(onPressed: _save, child: Text(l.commonSave)),
      ],
    );
  }
}

String _fmt(double? v) => v == null
    ? ''
    : (v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString());
