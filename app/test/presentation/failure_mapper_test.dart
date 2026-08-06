import 'package:app/core/errors/app_failure.dart';
import 'package:app/presentation/core/failure_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps ConflictFailure to user-friendly copy', () {
    const failure = ConflictFailure('providers disagree');
    expect(
      FailureMapper.toUserMessage(failure),
      contains('No automatic overwrite'),
    );
  });

  test('maps InfrastructureFailure generically', () {
    const failure = InfrastructureFailure('disk');
    expect(
      FailureMapper.toUserMessage(failure),
      contains('local storage'),
    );
  });
}
