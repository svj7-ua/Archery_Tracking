import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'features/elimination/elimination_screen.dart';
import 'features/equipment/equipment_screen.dart';
import 'features/history/progress_screen.dart';
import 'features/history/session_detail_screen.dart';
import 'features/home/home_screen.dart';
import 'features/scoring/scoring_screen.dart';
import 'features/session_setup/setup_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/shell/app_shell.dart';
import 'l10n/l10n.dart';
import 'settings/preferences.dart';
import 'ui/app_icons.dart';
import 'ui/theme/app_theme.dart';
import 'ui/widgets.dart';

/// Ruta de una sesión en curso o terminada. El id se codifica por si acaso.
String sessionPath(String id) => '/session/${Uri.encodeComponent(id)}';
String detailPath(String id) => '/detail/${Uri.encodeComponent(id)}';

/// Detalle abierto desde Estadísticas: cuelga de esa sección, así atrás vuelve
/// a Estadísticas y la barra no salta a Inicio.
String statsDetailPath(String id) =>
    '/progress/detail/${Uri.encodeComponent(id)}';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Rutas: un armazón con cuatro secciones (Inicio, Estadísticas, Equipo,
/// Ajustes) y, por encima, las pantallas de trabajo a pantalla completa.
/// Estas cuelgan de '/', así `go('/session/x')` deja la pila
/// [Inicio, Anotación] y el botón atrás (también el del sistema) vuelve al
/// inicio en vez de cerrar la app.
GoRouter buildRouter() => GoRouter(
  navigatorKey: _rootKey,
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.commonNotFound)),
    body: EmptyState(
      icon: const Icon(AppIcons.warning),
      title: context.l10n.commonNotFound,
      action: FilledButton(
        onPressed: () => context.go('/'),
        child: Text(context.l10n.commonGoHome),
      ),
    ),
  ),
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => AppShell(navigationShell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const HomeScreen(),
              routes: [
                GoRoute(
                  path: 'new',
                  parentNavigatorKey: _rootKey,
                  builder: (_, _) => const SetupScreen(),
                ),
                GoRoute(
                  path: 'elimination',
                  parentNavigatorKey: _rootKey,
                  builder: (_, _) => const EliminationScreen(),
                ),
                GoRoute(
                  path: 'session/:id',
                  parentNavigatorKey: _rootKey,
                  builder: (_, state) =>
                      ScoringScreen(sessionId: state.pathParameters['id']!),
                ),
                GoRoute(
                  path: 'detail/:id',
                  parentNavigatorKey: _rootKey,
                  builder: (_, state) => SessionDetailScreen(
                    sessionId: state.pathParameters['id']!,
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/progress',
              builder: (_, _) => const ProgressScreen(),
              routes: [
                GoRoute(
                  path: 'detail/:id',
                  parentNavigatorKey: _rootKey,
                  builder: (_, state) => SessionDetailScreen(
                    sessionId: state.pathParameters['id']!,
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/equipment',
              builder: (_, _) => const EquipmentScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (_, _) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);

class ArcheryApp extends ConsumerStatefulWidget {
  const ArcheryApp({super.key});

  @override
  ConsumerState<ArcheryApp> createState() => _ArcheryAppState();
}

class _ArcheryAppState extends ConsumerState<ArcheryApp> {
  late final GoRouter _router = buildRouter();
  static final _light = buildAppTheme(Brightness.light);
  static final _dark = buildAppTheme(Brightness.dark);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(preferencesProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: _light,
      darkTheme: _dark,
      themeMode: prefs.themeMode,
      locale: prefs.locale,
      supportedLocales: supportedLocales,
      localizationsDelegates: localizationsDelegates,
      routerConfig: _router,
    );
  }
}
