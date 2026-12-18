import 'package:app/presentation/localization/app_localizations.dart';
import 'package:app/presentation/providers/app_providers.dart';
import 'package:app/presentation/providers/settings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Virtualized library foundation with lazy page loading and folder scan UI.
class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  bool _recheckAll = false;
  final _controller = ScrollController();
  final _pathController = TextEditingController();
  final _queryController = TextEditingController();
  final _yearController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(librarySearchProvider.notifier).loadInitial();
    });
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onScroll)
      ..dispose();
    _pathController.dispose();
    _queryController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients) {
      return;
    }
    final position = _controller.position;
    if (position.pixels >= position.maxScrollExtent - 480) {
      ref.read(librarySearchProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = ref.watch(librarySearchProvider);
    final scanState = ref.watch(scanNotifierProvider);
    final asyncSettings = ref.watch(settingsProvider);
    final songs = page.songs;

    asyncSettings.whenData((settings) {
      if (_pathController.text.isEmpty && settings.libraryPath.isNotEmpty) {
        _pathController.text = settings.libraryPath;
      }
    });

    return Column(
      children: [
        Card(
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('scanPathTextField'),
                        controller: _pathController,
                        enabled:
                            !scanState.isScanning && !scanState.isCancelling,
                        decoration: const InputDecoration(
                          labelText: 'Music Directory Path',
                          hintText: 'Enter folder path to scan...',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      key: const Key('startScanButton'),
                      onPressed: scanState.isScanning || scanState.isCancelling
                          ? null
                          : () {
                              ref
                                  .read(scanNotifierProvider.notifier)
                                  .startScan(_pathController.text, force: _recheckAll);
                            },
                      icon: const Icon(Icons.search),
                      label: const Text('Scan'),
                    ),
                    if (scanState.isScanning) ...[
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        key: const Key('stopScanButton'),
                        onPressed: scanState.isCancelling
                            ? null
                            : () {
                                ref
                                    .read(scanNotifierProvider.notifier)
                                    .cancelScan();
                              },
                        icon: const Icon(Icons.stop),
                        label: Text(
                          scanState.isCancelling ? 'Stopping…' : 'Stop',
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
                SwitchListTile(
                  key: const Key('recheckAllFilesSwitch'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(AppLocalizations.of(context).isPersian
                      ? 'بررسی دوباره همه فایل‌ها'
                      : 'Recheck all files'),
                  subtitle: Text(AppLocalizations.of(context).isPersian
                      ? 'فراداده همه فایل‌ها دوباره خوانده می‌شود.'
                      : 'Read metadata again for every file.'),
                  value: _recheckAll,
                  onChanged: scanState.isScanning || scanState.isCancelling
                      ? null
                      : (value) => setState(() => _recheckAll = value),
                ),
                if (scanState.isScanning || scanState.enqueuedCount > 0) ...[
                  const SizedBox(height: 8),
                  if (scanState.isScanning) const LinearProgressIndicator(),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Text('Enqueued: ${scanState.enqueuedCount}'),
                      Text('Pending: ${scanState.pendingJobs}'),
                      Text('Running: ${scanState.runningJobs}'),
                      Text('Completed: ${scanState.completedJobs}'),
                      Text('Failed: ${scanState.failedJobs}'),
                    ],
                  ),
                ],
                if (scanState.missingReport case final report? when report.count > 0)
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: Text(AppLocalizations.of(context).missingFiles(report.count)),
                    subtitle: Text(AppLocalizations.of(context).recordsRetained),
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 240),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: report.paths.length,
                          itemBuilder: (context, index) => ListTile(
                            title: SelectableText('\u2068${report.paths[index]}\u2069'),
                          ),
                        ),
                      ),
                      if (report.count > report.paths.length)
                        Text(AppLocalizations.of(context).firstPathsOnly),
                    ],
                  ),
                if (scanState.errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    scanState.errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Expanded(child: _buildLibraryContent(page, songs)),
      ],
    );
  }

  Widget _buildLibraryContent(LibraryPageState page, List<dynamic> songs) {
    final controller = ref.read(librarySearchProvider.notifier);
    final genres =
        songs
            .map((song) => song.genre as String?)
            .whereType<String>()
            .where((genre) => genre.isNotEmpty)
            .toSet()
            .toList()
          ..sort();

    // Keep filters beside the virtualized list so the search always goes
    // through the repository's paged query instead of filtering loaded rows.
    final filters = Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 280,
            child: TextField(
              key: const Key('librarySearchField'),
              controller: _queryController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) =>
                  controller.search(query: _queryController.text),
              decoration: const InputDecoration(
                labelText: 'Search title, artist, album, or path',
                prefixIcon: Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(),
              ),
            ),
          ),
          SizedBox(
            width: 110,
            child: TextField(
              key: const Key('libraryYearField'),
              controller: _yearController,
              keyboardType: TextInputType.number,
              onSubmitted: (_) => controller.search(
                query: _queryController.text,
                year: int.tryParse(_yearController.text),
                clearYear: _yearController.text.isEmpty,
              ),
              decoration: const InputDecoration(
                labelText: 'Year',
                isDense: true,
                border: OutlineInputBorder(),
              ),
            ),
          ),
          if (genres.isNotEmpty)
            DropdownButton<String>(
              value: page.genre,
              hint: const Text('Genre'),
              items: genres
                  .map(
                    (genre) =>
                        DropdownMenuItem(value: genre, child: Text(genre)),
                  )
                  .toList(),
              onChanged: (genre) => controller.search(
                query: _queryController.text,
                genre: genre,
                year: int.tryParse(_yearController.text),
                clearYear: _yearController.text.isEmpty,
              ),
            ),
          TextButton.icon(
            onPressed: () {
              _queryController.clear();
              _yearController.clear();
              controller.search(clear: true);
            },
            icon: const Icon(Icons.clear),
            label: const Text('Clear'),
          ),
        ],
      ),
    );

    if (songs.isEmpty && page.isLoading) {
      return Column(
        children: [
          filters,
          const Expanded(child: Center(child: CircularProgressIndicator())),
        ],
      );
    }

    if (songs.isEmpty) {
      return Column(
        children: [
          filters,
          Expanded(
            child: Center(
              child: Text(
                page.errorMessage ??
                    'Library is empty. Completed audio parse jobs will appear here.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        filters,
        Expanded(
          child: ListView.builder(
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
          ),
        ),
      ],
    );
  }
}
