import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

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
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'export') _export(context, ref);
              if (v == 'import') _import(context, ref);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'export', child: Text('Exportar copia (JSON)')),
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
    final json = await ref.read(repositoryProvider).exportJson();
    await Clipboard.setData(ClipboardData(text: json));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copia copiada al portapapeles')),
    );
    await SharePlus.instance.share(
      ShareParams(text: json, subject: 'Copia de Archery Tracking'),
    );
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Importar copia'),
        content: TextField(
          controller: controller,
          maxLines: 8,
          decoration: const InputDecoration(
            hintText: 'Pega aquí el JSON exportado',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Importar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (text == null || text.trim().isEmpty || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final r = await ref.read(repositoryProvider).importJson(text);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Importadas ${r.imported} sesiones'
            '${r.skipped > 0 ? ' (${r.skipped} omitidas)' : ''}',
          ),
        ),
      );
    } on FormatException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = session;
    final dist = s.rounds.map((r) => '${r.spec.distanceM} m').toSet().join(' / ');
    return ListTile(
      leading: Icon(resume ? Icons.play_circle_outline : Icons.sports_score),
      title: Text(s.name ?? '${s.bow.label} · $dist'),
      subtitle: Text(
        '${_fmtDate(s.date)} · ${s.bow.label} · $dist'
        '${resume ? ' · ${s.arrowCount}/${s.plannedArrows} flechas' : ''}',
      ),
      trailing: Text(
        '${s.total}/${s.maxScore}',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      onTap: () => context.go('/session/${s.id}'),
      onLongPress: () async {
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
        if (ok == true) await ref.read(repositoryProvider).delete(s.id);
      },
    );
  }
}
