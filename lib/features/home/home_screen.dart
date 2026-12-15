import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../domain/session_models.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../ui/app_icons.dart';
import '../../ui/format.dart';
import '../../ui/logo.dart';
import '../../ui/theme/tokens.dart';
import '../../ui/widgets.dart';

/// Inicio: resumen de actividad, accesos rápidos, sesiones en curso y
/// historial.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final sessions = ref.watch(sessionsProvider);
    final hasSessions = sessions.value?.isNotEmpty ?? false;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: Gap.page,
        title: Row(
          children: [
            const AppLogo(size: 32),
            const SizedBox(width: Gap.md),
            Flexible(child: Text(l.appName, overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
      floatingActionButton: hasSessions
          ? FloatingActionButton.extended(
              onPressed: () => context.go('/new'),
              icon: const Icon(AppIcons.add),
              label: Text(l.homeNewSession),
            )
          : null,
      body: sessions.when(
        loading: () => const LoadingView(),
        error: (_, _) =>
            LoadErrorView(onRetry: () => ref.invalidate(sessionsProvider)),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: const Icon(AppIcons.target),
              title: l.homeEmptyTitle,
              message: l.homeEmptyBody,
              action: Wrap(
                alignment: WrapAlignment.center,
                spacing: Gap.sm,
                runSpacing: Gap.sm,
                children: [
                  FilledButton.icon(
                    onPressed: () => context.go('/new'),
                    icon: const Icon(AppIcons.add),
                    label: Text(l.homeNewSession),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => context.go('/elimination'),
                    icon: const Icon(AppIcons.elimination),
                    label: Text(l.homeQuickElimination),
                  ),
                ],
              ),
            );
          }
          final inProgress = list.where((s) => !s.isComplete).toList();
          final done = list.where((s) => s.isComplete).toList();
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Overview(sessions: list),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Gap.page),
                      child: Card(
                        child: ListTile(
                          leading: const Icon(AppIcons.elimination),
                          title: Text(l.homeQuickElimination),
                          subtitle: Text(l.homeQuickEliminationHint),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.go('/elimination'),
                        ),
                      ),
                    ),
                    if (inProgress.isNotEmpty) ...[
                      SectionHeader(l.homeInProgress),
                      for (final s in inProgress)
                        _SessionTile(session: s, resume: true),
                    ],
                    if (done.isNotEmpty) ...[
                      SectionHeader(l.homeRecent),
                      for (final s in done) _SessionTile(session: s),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Tres cifras de actividad. Solo cuentan para la media las sesiones de
/// competición (las de entrenamiento no se puntúan).
class _Overview extends StatelessWidget {
  const _Overview({required this.sessions});
  final List<ArcherySession> sessions;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final since = DateTime.now().subtract(const Duration(days: 30));
    final recent = sessions.where((s) => !s.date.isBefore(since));
    final arrows30 = recent.fold<int>(0, (n, s) => n + s.arrowCount);
    var points = 0;
    var scoredArrows = 0;
    for (final s in recent.where((s) => s.mode.scored)) {
      points += s.total;
      scoredArrows += s.arrowCount;
    }
    final tiles = [
      StatTile(
        label: l.homeStatSessions,
        value: f.number(sessions.length),
        icon: AppIcons.calendar,
      ),
      StatTile(
        label: l.homeStatArrows30,
        value: f.number(arrows30),
        caption: l.homeStatLast30,
        icon: AppIcons.target,
      ),
      StatTile(
        label: l.homeStatAvg30,
        value: scoredArrows == 0
            ? l.commonDash
            : f.number(points / scoredArrows, 2),
        caption: l.homeStatLast30,
        icon: AppIcons.competition,
      ),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, Gap.md),
      // Tres tarjetas de la misma altura aunque una etiqueta ocupe dos líneas.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < tiles.length; i++) ...[
              if (i > 0) const SizedBox(width: Gap.sm),
              Expanded(child: tiles[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class _SessionTile extends ConsumerWidget {
  const _SessionTile({required this.session, this.resume = false});

  final ArcherySession session;
  final bool resume;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(AppIcons.delete),
        title: Text(l.homeDeleteSessionTitle),
        content: Text(l.commonDeleteIrreversible),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.commonDelete),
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
    final l = context.l10n;
    final cs = context.colors;
    final s = session;
    final dist = l.distances(s);
    final details = [
      context.fmt.date(s.date),
      l.mode(s.mode),
      // Sin nombre, el título ya dice arco y distancia.
      if (s.name != null) ...[l.bowType(s.bow), dist],
      ?s.bowProfile?.name,
      ?s.arrowProfile?.name,
      if (resume) l.homeSessionProgress(s.arrowCount, s.plannedArrows),
    ];
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: resume ? cs.primaryContainer : cs.surfaceContainerHigh,
        foregroundColor: resume ? cs.onPrimaryContainer : cs.onSurfaceVariant,
        child: Icon(resume ? AppIcons.resume : AppIcons.mode(s.mode)),
      ),
      title: Text(
        s.name ?? '${l.bowType(s.bow)} · $dist',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(details.join(' · ')),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            s.mode.scored
                ? '${s.total}/${s.maxScore}'
                : l.commonImpacts(s.arrowCount),
            style: AppText.numeric(context.text.titleSmall),
          ),
          IconButton(
            tooltip: l.homeDeleteSessionTooltip,
            icon: const Icon(AppIcons.delete),
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      onTap: () => context.go(resume ? sessionPath(s.id) : detailPath(s.id)),
      onLongPress: () => _confirmDelete(context, ref),
    );
  }
}
