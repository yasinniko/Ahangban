import 'package:app/presentation/providers/app_providers.dart';
import 'package:app/presentation/providers/library_import_providers.dart';
import 'package:app/presentation/features/library/import_panel.dart';
import 'package:app/domain/entities/import_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Virtualized library foundation with lazy page loading.
class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(libraryPagingProvider.notifier).loadInitial();
    });
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients) {
      return;
    }
    final position = _controller.position;
    if (position.pixels >= position.maxScrollExtent - 480) {
      ref.read(libraryPagingProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = ref.watch(libraryPagingProvider);
    final songs = page.songs;

    // Requery the visible library after an import reaches a terminal state.
    ref.listen(importSessionsProvider, (previous, next) {
      final old = previous?.asData?.value ?? const <ImportSession>[];
      final now = next.asData?.value ?? const <ImportSession>[];
      if (now.any(
        (session) =>
            !session.canCancel &&
            old.any((before) => before.id == session.id && before.canCancel),
      )) {
        ref.read(libraryPagingProvider.notifier).loadInitial();
      }
    });

    return CustomScrollView(
      controller: _controller,
      slivers: [
        const SliverToBoxAdapter(child: ImportPanel()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text('Library tracks (${songs.length} loaded)'),
                ),
                IconButton(
                  tooltip: 'Refresh library',
                  onPressed: page.isLoading
                      ? null
                      : () => ref
                            .read(libraryPagingProvider.notifier)
                            .loadInitial(),
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
        ),
        if (songs.isEmpty)
          SliverToBoxAdapter(
            child: Center(
              child: page.isLoading
                  ? const CircularProgressIndicator()
                  : Text(
                      page.errorMessage ??
                          'Library is empty. Choose a folder to import audio.',
                    ),
            ),
          ),
        SliverList.builder(
          itemCount: songs.length,
          itemBuilder: (context, index) {
            final song = songs[index];
            return ListTile(
              leading: const Icon(Icons.audiotrack),
              title: Text(song.title),
              subtitle: Text(song.filePath),
              dense: true,
            );
          },
        ),
        if (page.isLoading && songs.isNotEmpty)
          const SliverToBoxAdapter(
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}
