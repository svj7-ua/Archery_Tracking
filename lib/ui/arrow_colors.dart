import 'package:material_ui/material_ui.dart';

import '../domain/scoring.dart';

/// Colores de la diana WA: amarillo 10-9, rojo 8-7, azul 6-5, negro 4-3,
/// blanco 2-1.
Color arrowColor(Arrow a) {
  if (a.isMiss) return const Color(0xFF9E9E9E);
  if (a.value >= 9) return const Color(0xFFFFD500);
  if (a.value >= 7) return const Color(0xFFE53935);
  if (a.value >= 5) return const Color(0xFF1E88E5);
  if (a.value >= 3) return const Color(0xFF212121);
  return const Color(0xFFFFFFFF);
}

Color onColor(Color c) =>
    c.computeLuminance() > 0.5 ? Colors.black : Colors.white;
