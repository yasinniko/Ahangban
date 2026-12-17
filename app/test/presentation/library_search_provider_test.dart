import 'dart:async';

import 'package:app/core/errors/app_failure.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/repositories/i_music_library_repository.dart';
import 'package:app/presentation/providers/app_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _DelayedLibrary extends Fake implements IMusicLibraryRepository {
  final requests = <Completer<Either<AppFailure, List<Song>>>>[];

  @override
  AppTask<List<Song>> searchSongs({
    String query = '',
    String? genre,
    int? year,
    int limit = 100,
    int offset = 0,
  }) {
    final request = Completer<Either<AppFailure, List<Song>>>();
    requests.add(request);
    return TaskEither(() => request.future);
  }
}

void main() {
  test(
    'repeated initial load and newer searches preserve latest result',
    () async {
      final library = _DelayedLibrary();
      final container = ProviderContainer(
        overrides: [musicLibraryRepositoryProvider.overrideWithValue(library)],
      );
      addTearDown(container.dispose);
      final controller = container.read(librarySearchProvider.notifier);
      final initial = controller.loadInitial();
      await controller.loadInitial();
      expect(library.requests, hasLength(1));
      final newer = controller.search(query: 'new', genre: 'Jazz', year: 2020);
      const song = Song(id: 'new', title: 'New', filePath: '/new');
      library.requests[1].complete(right([song]));
      await newer;
      library.requests[0].complete(right([]));
      await initial;
      expect(container.read(librarySearchProvider).songs, [song]);
      final clearYear = controller.search(clearYear: true);
      expect(container.read(librarySearchProvider).genre, 'Jazz');
      expect(container.read(librarySearchProvider).year, isNull);
      expect(container.read(librarySearchProvider).query, 'new');
      library.requests[2].complete(right([]));
      await clearYear;
      final clearGenre = controller.search(clearGenre: true);
      expect(container.read(librarySearchProvider).genre, isNull);
      expect(container.read(librarySearchProvider).query, 'new');
      library.requests[3].complete(right([]));
      await clearGenre;
    },
  );
}
