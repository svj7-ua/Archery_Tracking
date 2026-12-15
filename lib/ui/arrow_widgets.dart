import 'package:material_ui/material_ui.dart';

import '../domain/scoring.dart';
import '../l10n/l10n.dart';
import 'arrow_colors.dart';
import 'theme/tokens.dart';

/// Ficha redonda con el valor de una flecha, coloreada como la diana.
class ArrowChip extends StatelessWidget {
  const ArrowChip({super.key, required this.arrow, this.size = 30});

  final Arrow arrow;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = arrowColor(arrow);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        border: Border.all(color: context.appColors.chipBorder),
      ),
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Text(
            arrow.label,
            style: TextStyle(
              color: onColor(c),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

/// Ficha vacía (flecha aún no tirada).
class EmptyArrowChip extends StatelessWidget {
  const EmptyArrowChip({super.key, this.size = 30});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
    ),
  );
}

/// Teclado de puntuación: una tecla por valor, con los colores de la diana.
class ArrowKeypad extends StatelessWidget {
  const ArrowKeypad({super.key, required this.arrows, required this.onPick});

  final List<Arrow> arrows;
  final ValueChanged<Arrow> onPick;

  @override
  Widget build(BuildContext context) {
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisExtent: 52,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
      ),
      children: [
        for (final k in arrows)
          Semantics(
            button: true,
            label: k.isMiss
                ? context.l10n.keypadMiss
                : (k.isX ? 'X' : '${k.value}'),
            excludeSemantics: true,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: arrowColor(k),
                foregroundColor: onColor(arrowColor(k)),
                side: BorderSide(color: context.appColors.chipBorder),
                padding: EdgeInsets.zero,
              ),
              onPressed: () => onPick(k),
              child: Text(
                k.label,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
