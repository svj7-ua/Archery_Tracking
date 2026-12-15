import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

/// Formato de fechas y números según el idioma activo. Usar siempre esto en
/// la UI en vez de `toStringAsFixed` o fechas montadas a mano.
class Fmt {
  Fmt(this.locale);
  factory Fmt.of(BuildContext context) => Fmt(context.localeTag);

  final String locale;

  /// Fecha corta numérica: 15/12/2026 · 12/15/2026.
  String date(DateTime d) => DateFormat.yMd(locale).format(d);

  /// Fecha media: 15 dic 2026 · Dec 15, 2026.
  String dateMedium(DateTime d) => DateFormat.yMMMd(locale).format(d);

  /// Día y mes abreviado (ejes de gráficas): 15 dic · Dec 15.
  String dayMonth(DateTime d) => DateFormat.MMMd(locale).format(d);

  /// Número con [digits] decimales fijos y separadores del idioma.
  String number(num v, [int digits = 0]) {
    final f = NumberFormat.decimalPattern(locale)
      ..minimumFractionDigits = digits
      ..maximumFractionDigits = digits;
    return f.format(v);
  }

  /// Hasta [digits] decimales, sin ceros sobrantes (28 · 28,5).
  String compact(num v, [int digits = 1]) {
    final f = NumberFormat.decimalPattern(locale)
      ..minimumFractionDigits = 0
      ..maximumFractionDigits = digits;
    return f.format(v);
  }

  /// Porcentaje con [digits] decimales (12,5 % · 12.5%).
  String percent(num ratio, [int digits = 0]) {
    final f = NumberFormat.percentPattern(locale)
      ..minimumFractionDigits = digits
      ..maximumFractionDigits = digits;
    return f.format(ratio);
  }
}

extension FmtX on BuildContext {
  Fmt get fmt => Fmt.of(this);
}
