import 'package:app/presentation/features/integrity/corrupted_files_page.dart';
import 'package:app/presentation/features/integrity/duplicates_page.dart';
import 'package:app/presentation/features/integrity/unknown_songs_page.dart';
import 'package:app/presentation/providers/integrity_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Integrity hub: Duplicates / Corrupted / Unknown (logic stays in notifiers).
class IntegrityHubPage extends ConsumerStatefulWidget {
  const IntegrityHubPage({super.key});

  @override
  ConsumerState<IntegrityHubPage> createState() => _IntegrityHubPageState();
}

class _IntegrityHubPageState extends ConsumerState<IntegrityHubPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(integrityUiProvider.notifier).refresh();
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(integrityUiProvider);

    return Column(
      children: [
        Material(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: TabBar(
            controller: _tabs,
            tabs: [
              Tab(text: 'Duplicates (${state.groups.length})'),
              Tab(text: 'Corrupted (${state.corrupted.length})'),
              Tab(
                text:
                    'Unknown (${state.unknownPreview?.changes.length ?? 0})',
              ),
            ],
          ),
        ),
        if (state.isLoading) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: const [
              DuplicatesPage(),
              CorruptedFilesPage(),
              UnknownSongsPage(),
            ],
          ),
        ),
      ],
    );
  }
}
