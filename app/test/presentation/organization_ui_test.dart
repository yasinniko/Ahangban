import 'package:app/application/preview_organization_use_case.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/services/rename_template_engine.dart';
import 'package:app/presentation/providers/app_providers.dart';
import 'package:app/presentation/providers/organization_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OrganizationUiController', () {
    test('insertToken appends supported tokens at cursor', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(organizationUiProvider.notifier);
      notifier.setFileNameTemplate('%title%');
      notifier.insertToken('%artist%', cursor: 0, renameOnly: false);

      final state = container.read(organizationUiProvider);
      expect(state.fileNameTemplate, '%artist%%title%');
      expect(state.phase, OrganizationReviewPhase.editing);
      expect(state.preview, isNull);
    });

    test('insertToken ignores unknown tokens', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(organizationUiProvider.notifier);
      notifier.setFileNameTemplate('%title%');
      notifier.insertToken('%bogus%', cursor: 0, renameOnly: false);
      expect(
        container.read(organizationUiProvider).fileNameTemplate,
        '%title%',
      );
    });

    test('generatePreview moves to pendingReview with dry-run payload',
        () async {
      final container = ProviderContainer(
        overrides: [
          previewOrganizationUseCaseProvider.overrideWithValue(
            PreviewOrganizationUseCase(),
          ),
          libraryPagingProvider.overrideWith(_SeededLibrary.new),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(organizationUiProvider.notifier);
      notifier.setLibraryRoot(r'H:\Music');
      final ok = await notifier.generatePreview();

      expect(ok, isTrue);
      final state = container.read(organizationUiProvider);
      expect(state.phase, OrganizationReviewPhase.pendingReview);
      expect(state.preview, isNotNull);
      expect(state.preview!.isDryRun, isTrue);
      expect(state.preview!.changes, isNotEmpty);
      expect(state.changeCount, greaterThan(0));
    });

    test('supported tokens match RenameTemplateEngine', () {
      expect(
        RenameTemplateEngine.supportedTokens,
        containsAll([
          '%artist%',
          '%album%',
          '%title%',
          '%track%',
          '%year%',
          '%genre%',
        ]),
      );
    });
  });

  group('OrganizationReviewPhase banner states', () {
    test('distinct phases exist for UI banners', () {
      expect(
        OrganizationReviewPhase.values,
        containsAll([
          OrganizationReviewPhase.editing,
          OrganizationReviewPhase.pendingReview,
          OrganizationReviewPhase.applying,
          OrganizationReviewPhase.completed,
        ]),
      );
    });
  });
}

class _SeededLibrary extends LibraryPagingController {
  @override
  LibraryPageState build() {
    return const LibraryPageState(
      songs: [
        Song(
          id: 's1',
          filePath: r'C:\lib\a.mp3',
          title: 'Hello',
          artistName: 'Artist',
          albumTitle: 'Album',
          trackNumber: 1,
        ),
      ],
      hasMore: false,
    );
  }

  @override
  Future<void> loadInitial() async {}
}
