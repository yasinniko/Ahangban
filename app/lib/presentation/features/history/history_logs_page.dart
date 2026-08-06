import 'package:app/application/export_logs_use_case.dart';
import 'package:app/domain/entities/log_entry.dart';
import 'package:app/presentation/core/failure_mapper.dart';
import 'package:app/presentation/core/ui_message.dart';
import 'package:app/presentation/providers/dashboard_providers.dart';
import 'package:app/presentation/providers/settings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// AppLogger buffer + completed job history with zip export.
class HistoryLogsPage extends ConsumerWidget {
  const HistoryLogsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('History & Logs'),
          actions: [
            IconButton(
              tooltip: 'Export logs',
              onPressed: () => _exportLogs(context, ref),
              icon: const Icon(Icons.ios_share_outlined),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Logs'),
              Tab(text: 'Jobs'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _LogsTab(),
            _JobHistoryTab(),
          ],
        ),
      ),
    );
  }

  Future<void> _exportLogs(BuildContext context, WidgetRef ref) async {
    final messages = ref.read(uiMessageProvider.notifier);
    final directory = await getApplicationDocumentsDirectory();
    final suggested = ExportLogsUseCase.suggestPath(directory.path);
    if (!context.mounted) {
      return;
    }

    final controller = TextEditingController(text: suggested);
    final path = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Export logs'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Zip file path',
            border: OutlineInputBorder(),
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
            child: const Text('Export'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (path == null || path.isEmpty) {
      return;
    }
    var dest = path;
    if (!dest.toLowerCase().endsWith('.zip')) {
      dest = '$dest.zip';
    }

    final entries = ref.read(logEntriesProvider).asData?.value;
    final result = await ref
        .read(exportLogsUseCaseProvider)
        .call(destinationZipPath: dest, entries: entries)
        .run();
    result.match(
      (failure) => messages.show(
        FailureMapper.toUserMessage(failure),
        isError: true,
      ),
      (saved) => messages.show('Logs exported: $saved'),
    );
  }
}

class _LogsTab extends ConsumerWidget {
  const _LogsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncLogs = ref.watch(logEntriesProvider);
    return asyncLogs.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('$error')),
      data: (entries) {
        if (entries.isEmpty) {
          return const Center(child: Text('No log entries yet.'));
        }
        return ListView.separated(
          itemCount: entries.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final entry = entries[index];
            return ListTile(
              dense: true,
              leading: Icon(_iconFor(entry.severity), size: 20),
              title: Text(entry.message, maxLines: 3),
              subtitle: Text(
                '${entry.timestamp.toLocal()} · ${entry.severity.name}'
                '${entry.error == null ? '' : '\n${entry.error}'}',
              ),
              isThreeLine: entry.error != null,
            );
          },
        );
      },
    );
  }

  IconData _iconFor(LogSeverity severity) {
    return switch (severity) {
      LogSeverity.debug => Icons.bug_report_outlined,
      LogSeverity.error => Icons.error_outline,
      LogSeverity.performance => Icons.speed_outlined,
    };
  }
}

class _JobHistoryTab extends ConsumerWidget {
  const _JobHistoryTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncHistory = ref.watch(jobHistoryProvider);
    return asyncHistory.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('$error')),
      data: (jobs) {
        if (jobs.isEmpty) {
          return const Center(child: Text('No completed jobs yet.'));
        }
        return ListView.separated(
          itemCount: jobs.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final job = jobs[index];
            return ListTile(
              dense: true,
              title: Text('${job.type.name} · ${job.status.name}'),
              subtitle: Text(
                '${job.id.substring(0, 8)}… · ${job.updatedAt ?? job.createdAt}'
                '${job.errorMessage == null ? '' : '\n${job.errorMessage}'}',
              ),
              isThreeLine: job.errorMessage != null,
            );
          },
        );
      },
    );
  }
}
