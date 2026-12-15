import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'app_icons.dart';
import 'theme/tokens.dart';

/// Estado vacío: icono, título, texto y una acción opcional.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  /// Normalmente un [Icon] o un glifo de [AppIcons].
  final Widget icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Gap.xxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(Gap.lg),
                decoration: BoxDecoration(
                  color: cs.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: IconTheme(
                  data: IconThemeData(size: 36, color: cs.onSecondaryContainer),
                  child: icon,
                ),
              ),
              const SizedBox(height: Gap.lg),
              Text(
                title,
                style: context.text.titleMedium,
                textAlign: TextAlign.center,
              ),
              if (message != null) ...[
                const SizedBox(height: Gap.sm),
                Text(
                  message!,
                  style: context.text.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[const SizedBox(height: Gap.xl), action!],
            ],
          ),
        ),
      ),
    );
  }
}

/// Error de carga, sin volcar la excepción al usuario.
class LoadErrorView extends StatelessWidget {
  const LoadErrorView({super.key, this.onRetry});
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: const Icon(AppIcons.error),
    title: context.l10n.commonLoadError,
    action: onRetry == null
        ? null
        : OutlinedButton(
            onPressed: onRetry,
            child: Text(context.l10n.commonRetry),
          ),
  );
}

/// Indicador de carga centrado.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

/// Tarjeta de sección con título (y opcionalmente icono y acción a la
/// derecha). El título lleva siempre su propio margen; [padding] es el del
/// contenido (cero en horizontal para listas que llegan al borde).
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    this.title,
    this.icon,
    this.trailing,
    required this.child,
    this.padding,
  });

  final String? title;
  final Widget? icon;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final hasTitle = title != null;
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasTitle)
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.lg, Gap.lg, 0),
              child: Row(
                children: [
                  if (icon != null) ...[
                    IconTheme(
                      data: IconThemeData(
                        size: IconSizes.md,
                        color: context.colors.primary,
                      ),
                      child: icon!,
                    ),
                    const SizedBox(width: Gap.sm),
                  ],
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(title!, style: context.text.titleMedium),
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          Padding(
            padding:
                padding ??
                (hasTitle
                    ? const EdgeInsets.fromLTRB(Gap.lg, Gap.md, Gap.lg, Gap.lg)
                    : const EdgeInsets.all(Gap.lg)),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// Cifra destacada con su etiqueta (resúmenes y panel de inicio).
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.caption,
  });

  final String label;
  final String value;
  final IconData? icon;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    return Semantics(
      container: true,
      label: '$label: $value${caption == null ? '' : ', $caption'}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(Gap.md),
        decoration: BoxDecoration(
          color: cs.surfaceContainer,
          borderRadius: BorderRadius.circular(Radii.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: IconSizes.sm, color: cs.primary),
                  const SizedBox(width: Gap.xs),
                ],
                Expanded(
                  child: Text(
                    label,
                    style: context.text.labelMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gap.xs),
            Text(
              value,
              style: AppText.numeric(
                context.text.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (caption != null)
              Text(
                caption!,
                style: context.text.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Encabezado de sección dentro de una lista.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Gap.page, Gap.lg, Gap.page, Gap.sm),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              text,
              style: context.text.titleSmall?.copyWith(
                color: context.colors.primary,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Centra el contenido y limita su ancho en pantallas anchas.
class ContentWidth extends StatelessWidget {
  const ContentWidth({
    super.key,
    required this.child,
    this.maxWidth = Gap.maxContentWidth,
  });
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}
