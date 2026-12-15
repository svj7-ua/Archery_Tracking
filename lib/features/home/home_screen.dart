import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app.dart';
import '../../domain/session_models.dart';
import '../../providers.dart';

String _fmtDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Archery Tracking'),
        actions: [
          IconButton(
            tooltip: 'Equipo',
            icon: const Icon(Icons.tune),
            onPressed: () => context.go('/equipment'),
          ),
          IconButton(
            tooltip: 'Entrenar eliminatoria',
            icon: const Icon(Icons.emoji_events_outlined),
            onPressed: () => context.go('/elimination'),
          ),
          IconButton(
            tooltip: 'Estadísticas',
            icon: const Icon(Icons.show_chart),
            onPressed: () => context.go('/progress'),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'export') _export(context, ref);
              if (v == 'import') _import(context, ref);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'export',
                child: Text('Exportar copia (JSON)'),
              ),
              PopupMenuItem(value: 'import', child: Text('Importar copia')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/new'),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo tiro'),
      ),
      body: sessions.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error al cargar: $e')),
        data: (list) {
          if (list.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Todavía no hay sesiones.\nPulsa «Nuevo tiro» para empezar.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          final inProgress = list.where((s) => !s.isComplete).toList();
          final done = list.where((s) => s.isComplete).toList();
          return ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              if (inProgress.isNotEmpty) ...[
                const _Header('En curso'),
                for (final s in inProgress)
                  _SessionTile(session: s, resume: true),
              ],
              if (done.isNotEmpty) ...[
                const _Header('Sesiones'),
                for (final s in done) _SessionTile(session: s),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final json = await ref.read(repositoryProvider).exportJson();
      // Como archivo: un texto grande en un Intent de Android puede superar
      // el límite del sistema.
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              utf8.encode(json),
              mimeType: 'application/json',
              name: 'archery_tracking_backup.json',
            ),
          ],
          fileNameOverrides: const ['archery_tracking_backup.json'],
          subject: 'Copia de Archery Tracking',
        ),
      );
      await Clipboard.setData(ClipboardData(text: json));
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Copia compartida y copiada al portapapeles'),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('No se pudo exportar: $e')),
      );
    }
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => const _ImportDialog(),
    );
    if (text == null || text.trim().isEmpty || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final r = await ref.read(repositoryProvider).importJson(text);
      final parts = [
        if (r.imported > 0) '${r.imported} nuevas',
        if (r.updated > 0) '${r.updated} actualizadas',
        if (r.keptLocal > 0)
          '${r.keptLocal} ya existían (se conservan las locales)',
        if (r.skipped > 0) '${r.skipped} inválidas omitidas',
      ];
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            parts.isEmpty ? 'No había sesiones' : parts.join(' · '),
          ),
        ),
      );
    } on FormatException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('No se pudo importar: $e')),
      );
    }
  }
}

/// Diálogo propio para que el controlador viva lo mismo que el campo de texto.
class _ImportDialog extends StatefulWidget {
  const _ImportDialog();

  @override
  State<_ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends State<_ImportDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Importar copia'),
      content: TextField(
        controller: _controller,
        maxLines: 8,
        decoration: const InputDecoration(
          hintText: 'Pega aquí el JSON exportado',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Importar'),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

class _SessionTile extends ConsumerWidget {
  const _SessionTile({required this.session, this.resume = false});

  final ArcherySession session;
  final bool resume;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Borrar sesión?'),
        content: const Text('Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    // Un guardado aún encadenado resucitaría la sesión borrada: se espera a
    // que termine y se suelta la sesión activa si es esta.
    final active = ref.read(activeSessionProvider.notifier);
    await active.flush();
    if (ref.read(activeSessionProvider)?.id == session.id) active.clear();
    await ref.read(repositoryProvider).delete(session.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = session;
    final dist = s.rounds
        .map((r) => '${r.spec.distanceM} m')
        .toSet()
        .join(' / ');
    return ListTile(
      leading: Icon(
        resume
            ? Icons.play_circle_outline
            : (s.mode.scored ? Icons.sports_score : Icons.adjust),
      ),
      title: Text(s.name ?? '${s.bow.label} · $dist'),
      subtitle: Text(
        '${_fmtDate(s.date)} · ${s.mode.label} · ${s.bow.label} · $dist'
        '${s.bowProfile == null ? '' : ' · ${s.bowProfile!.name}'}'
        '${s.arrowProfile == null ? '' : ' · ${s.arrowProfile!.name}'}'
        '${resume ? ' · ${s.arrowCount}/${s.plannedArrows} flechas' : ''}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            s.mode.scored ? '${s.total}/${s.maxScore}' : '${s.arrowCount} imp.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          IconButton(
            tooltip: 'Borrar sesión',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      onTap: () => context.go(resume ? sessionPath(s.id) : detailPath(s.id)),
      onLongPress: () => _confirmDelete(context, ref),
    );
  }
}
