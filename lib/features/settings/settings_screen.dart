import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/session_repository.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../settings/preferences.dart';
import '../../ui/app_icons.dart';
import '../../ui/logo.dart';
import '../../ui/theme/tokens.dart';
import '../../ui/widgets.dart';

const appVersion = '1.0.0';

/// Nombre de cada idioma en su propio idioma (no se traduce).
const _languageNames = {'en': 'English', 'es': 'Español'};

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final prefs = ref.watch(preferencesProvider);
    final notifier = ref.read(preferencesProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l.navSettings)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Gap.xl),
        children: [
          ContentWidth(
            maxWidth: 720,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.page),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: Gap.sm),
                  SectionCard(
                    title: l.settingsAppearance,
                    icon: const Icon(AppIcons.lightMode),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.settingsTheme, style: context.text.labelLarge),
                        const SizedBox(height: Gap.sm),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<ThemeMode>(
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(
                                value: ThemeMode.system,
                                icon: const Icon(AppIcons.systemMode),
                                label: Text(l.settingsThemeSystem),
                              ),
                              ButtonSegment(
                                value: ThemeMode.light,
                                icon: const Icon(AppIcons.lightMode),
                                label: Text(l.settingsThemeLight),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                icon: const Icon(AppIcons.darkMode),
                                label: Text(l.settingsThemeDark),
                              ),
                            ],
                            selected: {prefs.themeMode},
                            onSelectionChanged: (s) =>
                                notifier.setThemeMode(s.first),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Gap.lg),
                  SectionCard(
                    title: l.settingsLanguage,
                    icon: const Icon(AppIcons.language),
                    padding: const EdgeInsets.fromLTRB(0, Gap.xs, 0, Gap.sm),
                    child: RadioGroup<String>(
                      groupValue: prefs.language ?? 'system',
                      onChanged: (v) =>
                          notifier.setLanguage(v == 'system' ? null : v),
                      child: Column(
                        children: [
                          RadioListTile<String>(
                            value: 'system',
                            title: Text(l.settingsLanguageSystem),
                            subtitle: Text(l.settingsLanguageSystemHint),
                          ),
                          for (final code in AppPreferences.supportedLanguages)
                            RadioListTile<String>(
                              value: code,
                              title: Text(
                                _languageNames[code]!,
                                locale: Locale(code),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: Gap.lg),
                  SectionCard(
                    title: l.settingsData,
                    icon: const Icon(AppIcons.exportData),
                    padding: const EdgeInsets.fromLTRB(0, Gap.xs, 0, Gap.sm),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(AppIcons.exportData),
                          title: Text(l.settingsExport),
                          subtitle: Text(l.settingsExportHint),
                          onTap: () => _export(context, ref),
                        ),
                        ListTile(
                          leading: const Icon(AppIcons.importData),
                          title: Text(l.settingsImport),
                          subtitle: Text(l.settingsImportHint),
                          onTap: () => _import(context, ref),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Gap.lg),
                  SectionCard(
                    title: l.settingsAbout,
                    icon: const Icon(AppIcons.about),
                    child: Row(
                      children: [
                        const AppLogo(size: 48),
                        const SizedBox(width: Gap.lg),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.appName, style: context.text.titleMedium),
                              Text(
                                l.settingsVersion(appVersion),
                                style: context.text.bodyMedium,
                              ),
                              const SizedBox(height: Gap.xs),
                              Text(
                                l.settingsLicense,
                                style: context.text.bodySmall?.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final json = await ref.read(repositoryProvider).exportJson();
      // Como archivo: un texto grande en un Intent de Android puede superar
      // el límite del sistema.
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              utf8.encode(json),
              mimeType: 'application/json',
              name: 'archery_tracker_backup.json',
            ),
          ],
          fileNameOverrides: const ['archery_tracker_backup.json'],
          subject: l.settingsBackupSubject,
        ),
      );
      await Clipboard.setData(ClipboardData(text: json));
      messenger.showSnackBar(SnackBar(content: Text(l.settingsExportDone)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.settingsExportFailed)));
    }
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final text = await showDialog<String>(
      context: context,
      builder: (_) => const _ImportDialog(),
    );
    if (text == null || text.trim().isEmpty || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final r = await ref.read(repositoryProvider).importJson(text);
      final parts = [
        if (r.imported > 0) l.settingsImportNew(r.imported),
        if (r.updated > 0) l.settingsImportUpdated(r.updated),
        if (r.keptLocal > 0) l.settingsImportKept(r.keptLocal),
        if (r.skipped > 0) l.settingsImportSkipped(r.skipped),
      ];
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            parts.isEmpty ? l.settingsImportNothing : parts.join(' · '),
          ),
        ),
      );
    } on BackupFormatException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(backupErrorText(l, e.code))),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.settingsImportFailed)));
    }
  }
}

String backupErrorText(AppLocalizations l, BackupError e) => switch (e) {
  BackupError.tooLarge => l.backupErrTooLarge,
  BackupError.invalidJson => l.backupErrInvalidJson,
  BackupError.notABackup => l.backupErrNotABackup,
  BackupError.newerVersion => l.backupErrNewerVersion,
  BackupError.tooManySessions => l.backupErrTooManySessions,
};

/// Diálogo propio para que el controlador viva lo mismo que el campo de texto.
class _ImportDialog extends StatefulWidget {
  const _ImportDialog();

  @override
  State<_ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends State<_ImportDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      icon: const Icon(AppIcons.importData),
      title: Text(l.settingsImport),
      content: SizedBox(
        width: 480,
        child: TextField(
          controller: _controller,
          maxLines: 8,
          decoration: InputDecoration(
            labelText: l.settingsImportPaste,
            alignLabelWithHint: true,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(l.commonImport),
        ),
      ],
    );
  }
}
