import 'package:app/domain/services/rename_template_engine.dart';
import 'package:app/presentation/providers/app_providers.dart';
import 'package:app/presentation/providers/organization_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Dumb template builder — chips insert tokens; preview logic lives in the notifier.
class TemplateBuilderPage extends ConsumerStatefulWidget {
  const TemplateBuilderPage({super.key});

  @override
  ConsumerState<TemplateBuilderPage> createState() =>
      _TemplateBuilderPageState();
}

class _TemplateBuilderPageState extends ConsumerState<TemplateBuilderPage> {
  late final TextEditingController _templateController;
  late final TextEditingController _rootController;
  final _templateFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final state = ref.read(organizationUiProvider);
    _templateController = TextEditingController(
      text: state.renameOnly
          ? state.renameOnlyTemplate
          : state.fileNameTemplate,
    );
    _rootController = TextEditingController(text: state.libraryRoot);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(libraryPagingProvider.notifier).loadInitial();
    });
  }

  @override
  void dispose() {
    _templateController.dispose();
    _rootController.dispose();
    _templateFocus.dispose();
    super.dispose();
  }

  void _syncTemplateFromState(OrganizationUiState state) {
    final expected =
        state.renameOnly ? state.renameOnlyTemplate : state.fileNameTemplate;
    if (_templateController.text != expected) {
      _templateController.value = TextEditingValue(
        text: expected,
        selection: TextSelection.collapsed(offset: expected.length),
      );
    }
  }

  Future<void> _onPreview() async {
    final ok =
        await ref.read(organizationUiProvider.notifier).generatePreview();
    if (ok && mounted) {
      context.goNamed('organize-preview');
    }
  }

  @override
  Widget build(BuildContext context) {
    final org = ref.watch(organizationUiProvider);
    final songs = ref.watch(libraryPagingProvider).songs;
    ref.listen(organizationUiProvider, (previous, next) {
      _syncTemplateFromState(next);
    });

    final theme = Theme.of(context);
    final renameOnly = org.renameOnly;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Rename template', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(
          'Insert tokens as chips. Diff calculation stays in the dry-run use case.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Rename only (same folder)'),
          subtitle: const Text(
            'Off = organize into Artist/Album under library root',
          ),
          value: renameOnly,
          onChanged: (value) {
            ref.read(organizationUiProvider.notifier).setRenameOnly(value);
            final next = ref.read(organizationUiProvider);
            _templateController.text = value
                ? next.renameOnlyTemplate
                : next.fileNameTemplate;
          },
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _templateController,
          focusNode: _templateFocus,
          decoration: InputDecoration(
            labelText: renameOnly ? 'Rename template' : 'File name template',
            border: const OutlineInputBorder(),
            helperText: 'Example: %artist% - %title%',
          ),
          onChanged: (value) {
            final notifier = ref.read(organizationUiProvider.notifier);
            if (renameOnly) {
              notifier.setRenameOnlyTemplate(value);
            } else {
              notifier.setFileNameTemplate(value);
            }
          },
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final token in RenameTemplateEngine.supportedTokens)
              ActionChip(
                label: Text(token),
                onPressed: () {
                  final cursor = _templateController.selection.baseOffset;
                  final insertAt = cursor < 0
                      ? _templateController.text.length
                      : cursor;
                  ref.read(organizationUiProvider.notifier).insertToken(
                        token,
                        cursor: insertAt,
                        renameOnly: renameOnly,
                      );
                  _templateFocus.requestFocus();
                },
              ),
          ],
        ),
        if (!renameOnly) ...[
          const SizedBox(height: 24),
          TextField(
            controller: _rootController,
            decoration: const InputDecoration(
              labelText: 'Library root',
              hintText: r'H:\Music',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) =>
                ref.read(organizationUiProvider.notifier).setLibraryRoot(value),
          ),
        ],
        const SizedBox(height: 24),
        Card(
          color: theme.colorScheme.surfaceContainerHighest,
          child: ListTile(
            leading: const Icon(Icons.library_music_outlined),
            title: Text('${songs.length} song(s) loaded for preview'),
            subtitle: const Text(
              'Uses the current library page. Open Library to load more first if needed.',
            ),
          ),
        ),
        if (org.errorMessage != null) ...[
          const SizedBox(height: 12),
          Text(
            org.errorMessage!,
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: org.phase == OrganizationReviewPhase.applying
              ? null
              : _onPreview,
          icon: const Icon(Icons.preview_outlined),
          label: const Text('Smart Preview (dry run)'),
        ),
      ],
    );
  }
}
