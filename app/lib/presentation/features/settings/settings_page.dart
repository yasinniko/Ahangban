import 'dart:io';

import 'package:app/application/backup_database_use_case.dart';
import 'package:app/domain/entities/app_settings.dart';
import 'package:app/presentation/core/failure_mapper.dart';
import 'package:app/presentation/core/ui_message.dart';
import 'package:app/presentation/providers/settings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// Settings UI — mutates state only through [SettingsNotifier].
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSettings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: asyncSettings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (settings) => _SettingsForm(settings: settings),
      ),
    );
  }
}

class _SettingsForm extends ConsumerWidget {
  const _SettingsForm({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Appearance', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'system', label: Text('System')),
            ButtonSegment(value: 'light', label: Text('Light')),
            ButtonSegment(value: 'dark', label: Text('Dark')),
          ],
          selected: {settings.themeMode},
          onSelectionChanged: (selected) {
            notifier.setThemeMode(selected.first);
          },
        ),
        const SizedBox(height: 24),
        Text('Job workers', style: theme.textTheme.titleMedium),
        Text(
          'Parallel jobs processed at once (1–8). Applies immediately.',
          style: theme.textTheme.bodySmall,
        ),
        Slider(
          value: settings.clampedParallelWorkers.toDouble(),
          min: 1,
          max: 8,
          divisions: 7,
          label: '${settings.clampedParallelWorkers}',
          onChanged: (value) {
            notifier.setParallelWorkers(value.round());
          },
        ),
        const SizedBox(height: 16),
        Text('Network API rate limits', style: theme.textTheme.titleMedium),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('MusicBrainz interval (ms)'),
          subtitle: Text('${settings.musicBrainzMinIntervalMs}'),
          trailing: SizedBox(
            width: 120,
            child: TextFormField(
              initialValue: '${settings.musicBrainzMinIntervalMs}',
              keyboardType: TextInputType.number,
              onFieldSubmitted: (value) {
                final parsed = int.tryParse(value);
                if (parsed != null) {
                  notifier.setMusicBrainzIntervalMs(parsed);
                }
              },
            ),
          ),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('AcoustID interval (ms)'),
          subtitle: Text('${settings.acoustIdMinIntervalMs}'),
          trailing: SizedBox(
            width: 120,
            child: TextFormField(
              initialValue: '${settings.acoustIdMinIntervalMs}',
              keyboardType: TextInputType.number,
              onFieldSubmitted: (value) {
                final parsed = int.tryParse(value);
                if (parsed != null) {
                  notifier.setAcoustIdIntervalMs(parsed);
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: settings.acoustIdApiKey,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'AcoustID API Key (Kept local & secure)',
            border: OutlineInputBorder(),
          ),
          onFieldSubmitted: notifier.setAcoustIdApiKey,
        ),
        const SizedBox(height: 16),
        Text('Default tag templates', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: settings.defaultFileNameTemplate,
          decoration: const InputDecoration(
            labelText: 'Organize file name template',
            border: OutlineInputBorder(),
          ),
          onFieldSubmitted: notifier.setDefaultFileNameTemplate,
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: settings.defaultRenameOnlyTemplate,
          decoration: const InputDecoration(
            labelText: 'Rename-only template',
            border: OutlineInputBorder(),
          ),
          onFieldSubmitted: notifier.setDefaultRenameOnlyTemplate,
        ),
        const SizedBox(height: 32),
        Text('Database', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          onPressed: () => _backup(context, ref),
          icon: const Icon(Icons.backup_outlined),
          label: const Text('Backup database'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _restore(context, ref),
          icon: const Icon(Icons.restore_outlined),
          label: const Text('Restore database'),
        ),
      ],
    );
  }

  Future<void> _backup(BuildContext context, WidgetRef ref) async {
    final messages = ref.read(uiMessageProvider.notifier);
    final directory = await getApplicationDocumentsDirectory();
    final suggested = BackupDatabaseUseCase.suggestPath(directory.path);
    if (!context.mounted) {
      return;
    }

    final path = await _promptPath(
      context,
      title: 'Backup database',
      initialPath: suggested,
      confirmLabel: 'Backup',
    );
    if (path == null || path.isEmpty) {
      return;
    }

    final result = await ref
        .read(backupDatabaseUseCaseProvider)
        .call(destinationPath: path)
        .run();
    result.match(
      (failure) => messages.show(
        FailureMapper.toUserMessage(failure),
        isError: true,
      ),
      (saved) => messages.show('Backup saved: $saved'),
    );
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final messages = ref.read(uiMessageProvider.notifier);
    final directory = await getApplicationDocumentsDirectory();
    if (!context.mounted) {
      return;
    }

    final path = await _promptPath(
      context,
      title: 'Restore database',
      initialPath: directory.path,
      confirmLabel: 'Continue',
      hint: 'Full path to a .sqlite backup file',
    );
    if (path == null || path.isEmpty || !context.mounted) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore database?'),
        content: const Text(
          'The app will replace the live database and must be restarted '
          'after restore completes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }

    final result = await ref
        .read(restoreDatabaseUseCaseProvider)
        .call(backupPath: path)
        .run();
    if (!context.mounted) {
      return;
    }
    result.match(
      (failure) => messages.show(
        FailureMapper.toUserMessage(failure),
        isError: true,
      ),
      (_) {
        messages.show('Database restored. Please restart MuseSync.');
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Text('Restart required'),
            content: const Text(
              'Close and reopen MuseSync to load the restored database.',
            ),
            actions: [
              FilledButton(
                onPressed: () => exit(0),
                child: const Text('Exit now'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<String?> _promptPath(
    BuildContext context, {
    required String title,
    required String initialPath,
    required String confirmLabel,
    String? hint,
  }) async {
    final controller = TextEditingController(text: initialPath);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: 'File path',
            hintText: hint,
            border: const OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }
}
