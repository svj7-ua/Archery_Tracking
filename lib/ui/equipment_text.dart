import 'package:material_ui/material_ui.dart';

import '../domain/equipment.dart';
import '../l10n/l10n.dart';
import 'format.dart';

/// Resúmenes cortos de perfiles para chips y listas, en el idioma activo.
extension EquipmentText on BuildContext {
  String bowSummary(BowProfile p) {
    final f = fmt;
    return [
      if (p.drawWeightLbs != null) '${f.compact(p.drawWeightLbs!)} lb',
      if (p.braceHeightCm != null)
        l10n.commonCentimeters(f.compact(p.braceHeightCm!)),
    ].join(' · ');
  }

  String arrowSummary(ArrowProfile p) {
    final f = fmt;
    return [
      if (p.spine != null && p.spine!.isNotEmpty) l10n.equipSpine(p.spine!),
      if (p.pointWeightGr != null)
        l10n.equipPointWeight(f.compact(p.pointWeightGr!)),
      l10n.commonArrows(p.count),
    ].join(' · ');
  }

  /// «Nombre · resumen» (o solo el nombre si no hay datos).
  String bowLabel(BowProfile p) {
    final s = bowSummary(p);
    return s.isEmpty ? p.name : '${p.name} · $s';
  }

  String arrowLabel(ArrowProfile p) => '${p.name} · ${arrowSummary(p)}';
}
