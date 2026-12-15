import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../ui/app_icons.dart';
import '../../ui/logo.dart';

/// Ancho a partir del cual la navegación pasa a un riel lateral.
const railBreakpoint = 840.0;

/// Armazón de las cuatro secciones: barra inferior en móvil, riel lateral en
/// tableta horizontal y escritorio.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _go(int index) => navigationShell.goBranch(
    index,
    // Pulsar otra vez la sección activa vuelve a su pantalla inicial.
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) => PopScope(
    // Atrás (Android) en Estadísticas, Equipo o Ajustes vuelve a Inicio en
    // vez de cerrar la app; en Inicio sí sale.
    canPop: navigationShell.currentIndex == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) navigationShell.goBranch(0);
    },
    child: _layout(context),
  );

  Widget _layout(BuildContext context) {
    final l = context.l10n;
    final destinations = [
      (l.navHome, const Icon(AppIcons.home), const Icon(AppIcons.homeSelected)),
      (
        l.navStats,
        const Icon(AppIcons.stats),
        const Icon(AppIcons.statsSelected),
      ),
      (l.navEquipment, const BowGlyph(), const BowGlyph()),
      (
        l.navSettings,
        const Icon(AppIcons.settings),
        const Icon(AppIcons.settingsSelected),
      ),
    ];
    final wide = MediaQuery.sizeOf(context).width >= railBreakpoint;
    final index = navigationShell.currentIndex;

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: index,
              onDestinationSelected: _go,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Tooltip(message: l.appName, child: const AppLogo()),
              ),
              groupAlignment: -0.85,
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: d.$2,
                    selectedIcon: d.$3,
                    label: Text(d.$1),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: _go,
        destinations: [
          for (final d in destinations)
            NavigationDestination(icon: d.$2, selectedIcon: d.$3, label: d.$1),
        ],
      ),
    );
  }
}
