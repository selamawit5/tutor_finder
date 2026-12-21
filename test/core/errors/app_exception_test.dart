import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_finder/core/errors/app_exception.dart';

void main() {
  group('AppException', () {
    test('NetworkException preserves message, statusCode, and cause', () {
      final cause = Exception('timeout');
      final err = NetworkException(
        'Could not reach subject server',
        statusCode: 503,
        cause: cause,
      );

      expect(err, isA<AppException>());
      expect(err.message, 'Could not reach subject server');
      expect(err.statusCode, 503);
      expect(err.cause, same(cause));
      expect(err.toString(), contains('NetworkException'));
    });

    test('AuthFailure preserves message and code', () {
      const err = AuthFailure('Wrong password', code: 'wrong-password');

      expect(err, isA<AppException>());
      expect(err.message, 'Wrong password');
      expect(err.code, 'wrong-password');
    });

    test('StorageException preserves message', () {
      const err = StorageException('Local cache unavailable');

      expect(err, isA<AppException>());
      expect(err.message, 'Local cache unavailable');
    });
  });
}
