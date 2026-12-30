import 'package:tutor_finder/features/auth/domain/app_user.dart';

abstract interface class AuthRepository {
  Stream<AppUser?> watchAuthState();

  AppUser? getCurrentUser();

  Future<AppUser> signIn({
    required String email,
    String password = '',
    UserRole? role,
  });

  Future<AppUser> signUp({
    required String name,
    required String email,
    String password = '',
    required UserRole role,
  });

  Future<AppUser> updatePhotoUrl(String photoUrl);

  Future<void> signOut();
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
