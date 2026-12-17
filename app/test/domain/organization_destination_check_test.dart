import 'dart:io';

import 'package:app/application/organization_destination_check.dart';
import 'package:app/core/errors/app_failure.dart';
import 'package:app/domain/dtos/preview_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test('refuses existing and duplicate preview destinations', () async {
    final directory = await Directory.systemTemp.createTemp(
      'ahangban-collision-test-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final destination = p.join(directory.path, 'آهنگ.mp3');
    final first = FileChangePreview(
      songId: '1',
      currentPath: p.join(directory.path, 'first.mp3'),
      proposedPath: destination,
    );
    final second = FileChangePreview(
      songId: '2',
      currentPath: p.join(directory.path, 'second.mp3'),
      proposedPath: p.join(directory.path, '.', 'آهنگ.mp3'),
    );

    expect(checkOrganizationDestinations([first]), isNull);
    expect(
      checkOrganizationDestinations([first, second]),
      isA<ConflictFailure>(),
    );

    await File(destination).writeAsString('original');
    expect(checkOrganizationDestinations([first]), isA<ConflictFailure>());
    expect(await File(destination).readAsString(), 'original');
  });
}
