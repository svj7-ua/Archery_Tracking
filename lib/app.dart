import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'features/elimination/elimination_screen.dart';
import 'features/equipment/equipment_screen.dart';
import 'features/history/progress_screen.dart';
import 'features/history/session_detail_screen.dart';
import 'features/home/home_screen.dart';
import 'features/scoring/scoring_screen.dart';
import 'features/session_setup/setup_screen.dart';

/// Ruta de una sesión en curso o terminada. El id se codifica por si acaso.
String sessionPath(String id) => '/session/${Uri.encodeComponent(id)}';
String detailPath(String id) => '/detail/${Uri.encodeComponent(id)}';

class ArcheryApp extends StatefulWidget {
  const ArcheryApp({super.key});

  @override
  State<ArcheryApp> createState() => _ArcheryAppState();
}

class _ArcheryAppState extends State<ArcheryApp> {
  // Las rutas cuelgan de '/', así `go('/session/x')` deja la pila
  // [Inicio, Anotación] y el botón atrás (también el del sistema) vuelve al
  // inicio en vez de cerrar la app.
  late final GoRouter _router = GoRouter(
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('No encontrado')),
      body: Center(
        child: FilledButton(
          onPressed: () => context.go('/'),
          child: const Text('Ir al inicio'),
        ),
      ),
    ),
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const HomeScreen(),
        routes: [
          GoRoute(path: 'new', builder: (_, _) => const SetupScreen()),
          GoRoute(
            path: 'equipment',
            builder: (_, _) => const EquipmentScreen(),
          ),
          GoRoute(path: 'progress', builder: (_, _) => const ProgressScreen()),
          GoRoute(
            path: 'elimination',
            builder: (_, _) => const EliminationScreen(),
          ),
          GoRoute(
            path: 'session/:id',
            builder: (_, state) =>
                ScoringScreen(sessionId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'detail/:id',
            builder: (_, state) =>
                SessionDetailScreen(sessionId: state.pathParameters['id']!),
          ),
        ],
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Archery Tracking',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.green,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}
