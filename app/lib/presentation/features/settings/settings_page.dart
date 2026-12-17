import 'dart:io';

import 'package:app/application/backup_database_use_case.dart';
import 'package:app/domain/dtos/song_naming_context.dart';
import 'package:app/domain/entities/app_settings.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/services/rename_template_engine.dart';
import 'package:app/presentation/core/failure_mapper.dart';
import 'package:app/presentation/core/ui_message.dart';
import 'package:app/presentation/providers/settings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// Settings UI — mutates state through [SettingsNotifier] with validation.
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

class _SettingsForm extends ConsumerStatefulWidget {
  const _SettingsForm({required this.settings});

  final AppSettings settings;

  @override
  ConsumerState<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends ConsumerState<_SettingsForm> {
  late final TextEditingController _libraryPathController;
  late final TextEditingController _fileNameTemplateController;
  late final TextEditingController _renameOnlyTemplateController;
  late final TextEditingController _acoustIdKeyController;

  bool _isObscured = true;
  bool _isSaving = false;
  String? _pathError;
  String? _templateError;
  String? _templatePreview;

  static const _sampleContext = SongNamingContext(
    song: Song(
      id: 'sample',
      filePath: '/music/sample.mp3',
      title: 'Bohemian Rhapsody',
      artistName: 'Queen',
      albumTitle: 'A Night at the Opera',
      trackNumber: 1,
      year: 1975,
    ),
    extension: '.mp3',
  );

  static const _templateEngine = RenameTemplateEngine();

  @override
  void initState() {
    super.initState();
    _libraryPathController = TextEditingController(
      text: widget.settings.libraryPath,
    );
    _fileNameTemplateController = TextEditingController(
      text: widget.settings.defaultFileNameTemplate,
    );
    _renameOnlyTemplateController = TextEditingController(
      text: widget.settings.defaultRenameOnlyTemplate,
    );
    _acoustIdKeyController = TextEditingController(
      text: widget.settings.acoustIdApiKey,
    );

    _updateTemplatePreview(_fileNameTemplateController.text);
  }

  @override
  void didUpdateWidget(covariant _SettingsForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.settings != widget.settings) {
      if (_libraryPathController.text != widget.settings.libraryPath) {
        _libraryPathController.text = widget.settings.libraryPath;
      }
      if (_fileNameTemplateController.text !=
          widget.settings.defaultFileNameTemplate) {
        _fileNameTemplateController.text =
            widget.settings.defaultFileNameTemplate;
        _updateTemplatePreview(_fileNameTemplateController.text);
      }
      if (_renameOnlyTemplateController.text !=
          widget.settings.defaultRenameOnlyTemplate) {
        _renameOnlyTemplateController.text =
            widget.settings.defaultRenameOnlyTemplate;
      }
      if (_acoustIdKeyController.text != widget.settings.acoustIdApiKey) {
        _acoustIdKeyController.text = widget.settings.acoustIdApiKey;
      }
    }
  }

  @override
  void dispose() {
    _libraryPathController.dispose();
    _fileNameTemplateController.dispose();
    _renameOnlyTemplateController.dispose();
    _acoustIdKeyController.dispose();
    super.dispose();
  }

  void _updateTemplatePreview(String template) {
    final result = _templateEngine.render(
      template: template,
      context: _sampleContext,
    );
    result.match(
      (failure) {
        setState(() {
          _templateError = FailureMapper.toUserMessage(failure);
          _templatePreview = null;
        });
      },
      (rendered) {
        setState(() {
          _templateError = null;
          _templatePreview = rendered;
        });
      },
    );
  }

  void _validatePath(String path) {
    final trimmed = path.trim();
    if (trimmed.isNotEmpty && !Directory(trimmed).existsSync()) {
      setState(() {
        _pathError = 'Directory does not exist: $trimmed';
      });
    } else {
      setState(() {
        _pathError = null;
      });
    }
  }

  bool get _hasChanges {
    return _libraryPathController.text.trim() != widget.settings.libraryPath ||
        _fileNameTemplateController.text.trim() !=
            widget.settings.defaultFileNameTemplate ||
        _renameOnlyTemplateController.text.trim() !=
            widget.settings.defaultRenameOnlyTemplate ||
        _acoustIdKeyController.text.trim() != widget.settings.acoustIdApiKey;
  }

  Future<void> _saveAll() async {
    final path = _libraryPathController.text.trim();
    if (path.isNotEmpty && !Directory(path).existsSync()) {
      setState(() {
        _pathError = 'Directory does not exist: $path';
      });
      ref
          .read(uiMessageProvider.notifier)
          .show('Invalid music directory path.', isError: true);
      return;
    }

    if (_templateError != null) {
      ref
          .read(uiMessageProvider.notifier)
          .show('Invalid template format.', isError: true);
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final notifier = ref.read(settingsProvider.notifier);
    await notifier.update(
      (s) => s.copyWith(
        libraryPath: path,
        defaultFileNameTemplate: _fileNameTemplateController.text.trim(),
        defaultRenameOnlyTemplate: _renameOnlyTemplateController.text.trim(),
        acoustIdApiKey: _acoustIdKeyController.text.trim(),
      ),
    );

    if (mounted) {
      setState(() {
        _isSaving = false;
      });
    }
  }

  String _getMaskedKey(String key) {
    if (key.isEmpty) return 'No key saved';
    if (key.length <= 4) return '••••$key';
    return '••••••••${key.substring(key.length - 4)}';
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Appearance', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          key: const Key('languageSelector'),
          initialValue: ref.watch(localeProvider),
          decoration: const InputDecoration(
            labelText: 'Language / زبان',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(
              value: 'system',
              child: Text('System / زبان سیستم'),
            ),
            DropdownMenuItem(value: 'en', child: Text('English / انگلیسی')),
            DropdownMenuItem(value: 'fa', child: Text('Persian / فارسی')),
          ],
          onChanged: (value) {
            if (value != null) notifier.setLocale(value);
          },
        ),
        const SizedBox(height: 16),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'system', label: Text('System')),
            ButtonSegment(value: 'light', label: Text('Light')),
            ButtonSegment(value: 'dark', label: Text('Dark')),
          ],
          selected: {widget.settings.themeMode},
          onSelectionChanged: (selected) {
            notifier.setThemeMode(selected.first);
          },
        ),
        const SizedBox(height: 24),
        Text('Music Library Directory', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        TextField(
          key: const Key('libraryPathField'),
          controller: _libraryPathController,
          decoration: InputDecoration(
            labelText: 'Music Library Folder Path',
            hintText: 'Enter path to your music folder...',
            border: const OutlineInputBorder(),
            errorText: _pathError,
          ),
          onChanged: (val) {
            _validatePath(val);
            setState(() {});
          },
        ),
        const SizedBox(height: 24),
        Text('Job Workers', style: theme.textTheme.titleMedium),
        Text(
          'Parallel jobs processed at once (1–8). Applies immediately.',
          style: theme.textTheme.bodySmall,
        ),
        Slider(
          value: widget.settings.clampedParallelWorkers.toDouble(),
          min: 1,
          max: 8,
          divisions: 7,
          label: '${widget.settings.clampedParallelWorkers}',
          onChanged: (value) {
            notifier.setParallelWorkers(value.round());
          },
        ),
        const SizedBox(height: 16),
        Text('Network API Rate Limits', style: theme.textTheme.titleMedium),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('MusicBrainz interval (ms)'),
          subtitle: Text('${widget.settings.musicBrainzMinIntervalMs}'),
          trailing: SizedBox(
            width: 120,
            child: TextFormField(
              initialValue: '${widget.settings.musicBrainzMinIntervalMs}',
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
          subtitle: Text('${widget.settings.acoustIdMinIntervalMs}'),
          trailing: SizedBox(
            width: 120,
            child: TextFormField(
              initialValue: '${widget.settings.acoustIdMinIntervalMs}',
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
        const SizedBox(height: 16),
        Text('AcoustID Client API Key', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        TextField(
          key: const Key('acoustIdKeyField'),
          controller: _acoustIdKeyController,
          obscureText: _isObscured,
          decoration: InputDecoration(
            labelText: 'AcoustID API Key (Kept local & secure)',
            border: const OutlineInputBorder(),
            helperText:
                'Saved Key: ${_getMaskedKey(widget.settings.acoustIdApiKey)}',
            suffixIcon: IconButton(
              key: const Key('toggleKeyVisibilityButton'),
              icon: Icon(_isObscured ? Icons.visibility_off : Icons.visibility),
              onPressed: () {
                setState(() {
                  _isObscured = !_isObscured;
                });
              },
            ),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 24),
        Text(
          'Default Tag & Naming Templates',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('fileNameTemplateField'),
          controller: _fileNameTemplateController,
          decoration: InputDecoration(
            labelText: 'Organize file name template',
            border: const OutlineInputBorder(),
            errorText: _templateError,
            helperText: _templatePreview != null
                ? 'Sample Preview: $_templatePreview'
                : null,
          ),
          onChanged: (val) {
            _updateTemplatePreview(val);
            setState(() {});
          },
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('renameOnlyTemplateField'),
          controller: _renameOnlyTemplateController,
          decoration: const InputDecoration(
            labelText: 'Rename-only template',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          key: const Key('saveSettingsButton'),
          onPressed: (!_hasChanges || _isSaving) ? null : _saveAll,
          icon: _isSaving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save),
          label: const Text('Save Settings'),
        ),
        const SizedBox(height: 32),
        Text('Database Backup & Restore', style: theme.textTheme.titleMedium),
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
      (failure) =>
          messages.show(FailureMapper.toUserMessage(failure), isError: true),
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
          'The app will validate the backup and replace the live database '
          'when you restart Ahangban.',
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
      (failure) =>
          messages.show(FailureMapper.toUserMessage(failure), isError: true),
      (_) {
        messages.show('Backup verified. Restart Ahangban to restore it.');
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Text('Restart required'),
            content: const Text(
              'Close and reopen Ahangban to apply the verified backup.',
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
