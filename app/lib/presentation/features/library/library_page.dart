import 'package:app/presentation/providers/app_providers.dart';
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

    if (songs.isEmpty && page.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (songs.isEmpty) {
      return Center(
        child: Text(
          page.errorMessage ??
              'Library is empty. Completed audio parse jobs will appear here.',
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      controller: _controller,
      itemCount: songs.length + (page.hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= songs.length) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final song = songs[index];
        return ListTile(
          leading: const Icon(Icons.audiotrack),
          title: Text(song.title),
          subtitle: Text(song.filePath),
          dense: true,
        );
      },
    );
  }
}
