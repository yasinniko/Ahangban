import 'package:app/core/errors/app_failure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

void main() {
  test('AppResult left carries InfrastructureFailure', () {
    const failure = InfrastructureFailure('db offline');
    final AppResult<int> result = const Left(failure);

    expect(result.isLeft(), isTrue);
    result.match(
      (f) => expect(f.message, 'db offline'),
      (_) => fail('expected Left'),
    );
  });

  test('AppResult right carries value', () {
    final AppResult<int> result = const Right(42);

    expect(result.isRight(), isTrue);
    result.match(
      (_) => fail('expected Right'),
      (value) => expect(value, 42),
    );
  });
}
