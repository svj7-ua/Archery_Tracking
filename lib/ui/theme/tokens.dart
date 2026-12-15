import 'package:material_ui/material_ui.dart';

/// Espaciado del sistema de diseño (múltiplos de 4).
abstract final class Gap {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Margen horizontal de las pantallas.
  static const double page = 16;

  /// Ancho máximo del contenido en pantallas anchas (legibilidad).
  static const double maxContentWidth = 960;
}

/// Radios de esquina.
abstract final class Radii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 999;
}

/// Tamaños de icono.
abstract final class IconSizes {
  static const double sm = 16;
  static const double md = 20;
  static const double lg = 24;
  static const double xl = 48;
}

/// Estilos de texto auxiliares.
abstract final class AppText {
  /// Cifras de ancho fijo: las columnas de números no "bailan".
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static TextStyle? numeric(TextStyle? base) =>
      base?.copyWith(fontFeatures: tabular);
}

/// Colores semánticos y de datos que no están en [ColorScheme]. Cambian con
/// el tema; los colores de los anillos de la diana (WA) no, porque son datos.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.dangerContainer,
    required this.onDangerContainer,
    required this.outlier,
    required this.groupCenter,
    required this.pendingMarker,
    required this.targetBackdrop,
    required this.chipBorder,
    required this.chart,
  });

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color dangerContainer;
  final Color onDangerContainer;

  /// Impactos excluidos (atípicos). Naranja vivo: se dibuja sobre la diana
  /// (con halo oscuro) y debe verse sobre cualquier anillo.
  final Color outlier;

  /// Centro y dispersión media del grupo sobre la diana.
  final Color groupCenter;

  /// Flecha en preparación (antes de confirmar).
  final Color pendingMarker;

  /// Fondo alrededor de la diana.
  final Color targetBackdrop;

  /// Borde fino de fichas de puntuación y teclas.
  final Color chipBorder;

  /// Paleta categórica de gráficas (series, flechas del ranking...).
  final List<Color> chart;

  Color series(int i) => chart[i % chart.length];

  static const light = AppColors(
    success: Color(0xFF1B7F4B),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFCDEFD9),
    onSuccessContainer: Color(0xFF0B3A22),
    warning: Color(0xFFA15C00),
    warningContainer: Color(0xFFFFE2BF),
    onWarningContainer: Color(0xFF3A2100),
    dangerContainer: Color(0xFFFFDAD6),
    onDangerContainer: Color(0xFF410002),
    outlier: Color(0xFFFF6D00),
    groupCenter: Color(0xFFC026D3),
    pendingMarker: Color(0xFF00A86B),
    targetBackdrop: Color(0xFFE7ECEE),
    chipBorder: Color(0x42000000),
    chart: [
      Color(0xFF0E7490), // teal
      Color(0xFFD97706), // ámbar
      Color(0xFF7C3AED), // violeta
      Color(0xFFDB2777), // rosa
      Color(0xFF16A34A), // verde
      Color(0xFF2563EB), // azul
      Color(0xFF9A3412), // óxido
      Color(0xFF475569), // pizarra
    ],
  );

  static const dark = AppColors(
    success: Color(0xFF6BD69A),
    onSuccess: Color(0xFF00391D),
    successContainer: Color(0xFF14512F),
    onSuccessContainer: Color(0xFFC7F2D6),
    warning: Color(0xFFFFB866),
    warningContainer: Color(0xFF5A3500),
    onWarningContainer: Color(0xFFFFDDB8),
    dangerContainer: Color(0xFF7A1F1A),
    onDangerContainer: Color(0xFFFFDAD6),
    outlier: Color(0xFFFF8A3D),
    groupCenter: Color(0xFFE879F9),
    pendingMarker: Color(0xFF34D399),
    targetBackdrop: Color(0xFF26313A),
    chipBorder: Color(0x61FFFFFF),
    chart: [
      Color(0xFF22D3EE),
      Color(0xFFFBBF24),
      Color(0xFFA78BFA),
      Color(0xFFF472B6),
      Color(0xFF4ADE80),
      Color(0xFF60A5FA),
      Color(0xFFFB923C),
      Color(0xFFCBD5E1),
    ],
  );

  @override
  AppColors copyWith({List<Color>? chart}) => AppColors(
    success: success,
    onSuccess: onSuccess,
    successContainer: successContainer,
    onSuccessContainer: onSuccessContainer,
    warning: warning,
    warningContainer: warningContainer,
    onWarningContainer: onWarningContainer,
    dangerContainer: dangerContainer,
    onDangerContainer: onDangerContainer,
    outlier: outlier,
    groupCenter: groupCenter,
    pendingMarker: pendingMarker,
    targetBackdrop: targetBackdrop,
    chipBorder: chipBorder,
    chart: chart ?? this.chart,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      success: l(success, other.success),
      onSuccess: l(onSuccess, other.onSuccess),
      successContainer: l(successContainer, other.successContainer),
      onSuccessContainer: l(onSuccessContainer, other.onSuccessContainer),
      warning: l(warning, other.warning),
      warningContainer: l(warningContainer, other.warningContainer),
      onWarningContainer: l(onWarningContainer, other.onWarningContainer),
      dangerContainer: l(dangerContainer, other.dangerContainer),
      onDangerContainer: l(onDangerContainer, other.onDangerContainer),
      outlier: l(outlier, other.outlier),
      groupCenter: l(groupCenter, other.groupCenter),
      pendingMarker: l(pendingMarker, other.pendingMarker),
      targetBackdrop: l(targetBackdrop, other.targetBackdrop),
      chipBorder: l(chipBorder, other.chipBorder),
      chart: [
        for (var i = 0; i < chart.length; i++)
          l(chart[i], other.chart[i % other.chart.length]),
      ],
    );
  }
}

extension ThemeTokensX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;

  /// Colores semánticos del tema actual (con respaldo claro si un test monta
  /// un MaterialApp sin el tema de la app).
  AppColors get appColors =>
      Theme.of(this).extension<AppColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppColors.dark
          : AppColors.light);
}
