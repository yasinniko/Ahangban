import 'dart:io';

import 'package:app/data/job_queue/file_operation_journal.dart';
import 'package:app/presentation/localization/app_localizations.dart';
import 'package:flutter/material.dart';

/// Read-only review of persisted file operation evidence.
class RecoveryCenterPage extends StatefulWidget {
  const RecoveryCenterPage({super.key, required this.journal});

  final FileOperationJournal journal;

  @override
  State<RecoveryCenterPage> createState() => _RecoveryCenterPageState();
}

class _RecoveryCenterPageState extends State<RecoveryCenterPage> {
  late Future<List<InterruptedFileOperation>> _operations;

  @override
  void initState() {
    super.initState();
    _operations = widget.journal.interruptedOperations();
  }

  void _refresh() {
    setState(() {
      _operations = widget.journal.interruptedOperations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.recoveryCenter),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<InterruptedFileOperation>>(
        future: _operations,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(l10n.recoveryLoadError));
          }
          final operations = snapshot.requireData;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(l10n.recoveryDescription),
              const SizedBox(height: 16),
              if (operations.isEmpty) Text(l10n.recoveryEmpty),
              for (final operation in operations)
                _OperationCard(
                  key: ValueKey(operation.id),
                  operation: operation,
                  journal: widget.journal,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _OperationCard extends StatefulWidget {
  const _OperationCard({
    super.key,
    required this.operation,
    required this.journal,
  });

  final InterruptedFileOperation operation;
  final FileOperationJournal journal;

  @override
  State<_OperationCard> createState() => _OperationCardState();
}

class _OperationCardState extends State<_OperationCard> {
  Future<FileOperationInspection>? _inspection;
  bool _inspecting = false;

  void _inspect() {
    setState(() {
      _inspecting = true;
      _inspection = widget.journal.inspect(widget.operation.id).whenComplete(
        () {
          if (mounted) {
            setState(() {
              _inspecting = false;
            });
          }
        },
      );
    });
  }

  String _kind(FileSystemEntityType kind) {
    if (kind == FileSystemEntityType.file) return 'file';
    if (kind == FileSystemEntityType.directory) return 'directory';
    if (kind == FileSystemEntityType.link) return 'link';
    if (kind == FileSystemEntityType.notFound) return 'notFound';
    return kind.toString();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                '\u2066${widget.operation.id}\u2069',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Text(
              '${l10n.recordedPhase}: ${widget.operation.phase == null ? l10n.unknownPhase : l10n.operationPhase(widget.operation.phase!.name)}',
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _inspecting ? null : _inspect,
              icon: const Icon(Icons.search),
              label: Text(l10n.inspectOperation),
            ),
            if (_inspection case final inspection?)
              FutureBuilder<FileOperationInspection>(
                future: inspection,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const CircularProgressIndicator();
                  }
                  if (snapshot.hasError) return Text(l10n.recoveryInspectError);
                  final paths = snapshot.requireData.paths;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.observedPaths,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      if (paths.isEmpty) Text(l10n.noObservedPaths),
                      for (final path in paths) ...[
                        const SizedBox(height: 8),
                        SelectableText('\u2066${path.path}\u2069'),
                        Text(
                          '${l10n.entityKind}: ${l10n.fileKind(_kind(path.kind))}',
                        ),
                        SelectableText(
                          'SHA-256: \u2066${path.sha256Hex ?? l10n.unavailableDigest}\u2069',
                        ),
                      ],
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
