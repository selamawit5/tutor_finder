import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_finder/core/errors/app_exception.dart';

void main() {
  group('AppException', () {
    test('NetworkException preserves message, statusCode, and cause', () {
      final cause = Exception('timeout');
      final error = NetworkException(
        'Could not reach subject server',
        statusCode: 503,
        cause: cause,
      );

      expect(error, isA<AppException>());
      expect(error, isA<Exception>());
      expect(error.message, 'Could not reach subject server');
      expect(error.statusCode, 503);
      expect(error.cause, same(cause));
      expect(
        error.toString(),
        'NetworkException: Could not reach subject server',
      );
    });

    test('AuthFailure preserves message, code, and optional cause', () {
      const error = AuthFailure('Wrong password', code: 'wrong-password');

      expect(error, isA<AppException>());
      expect(error.message, 'Wrong password');
      expect(error.code, 'wrong-password');
      expect(error.cause, isNull);
      expect(error.toString(), 'AuthFailure: Wrong password');
    });

    test('StorageException preserves message and cause', () {
      final cause = StateError('db closed');
      final error = StorageException('Local cache unavailable', cause: cause);

      expect(error, isA<AppException>());
      expect(error.message, 'Local cache unavailable');
      expect(error.cause, same(cause));
      expect(error.toString(), 'StorageException: Local cache unavailable');
    });

    test('sealed AppException supports exhaustive switch', () {
      const AppException error = NetworkException('Offline', statusCode: 0);

      final label = switch (error) {
        NetworkException(:final statusCode) => 'network:$statusCode',
        AuthFailure(:final code) => 'auth:$code',
        StorageException(:final message) => 'storage:$message',
      };

      expect(label, 'network:0');
    });
  });
}
