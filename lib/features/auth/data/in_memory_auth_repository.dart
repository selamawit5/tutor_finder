import 'dart:async';

import 'package:tutor_finder/core/data/fake_seed_data.dart';
import 'package:tutor_finder/features/auth/domain/app_user.dart';
import 'package:tutor_finder/features/auth/domain/auth_repository.dart';

class InMemoryAuthRepository implements AuthRepository {
  final List<AppUser> _users = List<AppUser>.from(seedUsers);
  final StreamController<AppUser?> _authController =
      StreamController<AppUser?>.broadcast();

  AppUser? _currentUser = seedUsers.first;

  @override
  Stream<AppUser?> watchAuthState() => Stream.multi((controller) {
    controller.add(_currentUser);
    final sub = _authController.stream.listen(
      controller.add,
      onError: controller.addError,
      onDone: controller.close,
    );
    controller.onCancel = sub.cancel;
  });

  @override
  AppUser? getCurrentUser() => _currentUser;

  @override
  Future<AppUser> signIn({
    required String email,
    String password = '',
    UserRole? role,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (normalizedEmail.isEmpty) {
      throw const AuthException('Enter your email address.');
    }

    final matchingUsers = _users.where(
      (user) =>
          user.email.toLowerCase() == normalizedEmail &&
          (role == null || user.role == role),
    );

    if (matchingUsers.isEmpty) {
      throw const AuthException(
        'No account found for this email and selected role.',
      );
    }

    _currentUser = matchingUsers.first;
    if (!_authController.isClosed) {
      _authController.add(_currentUser);
    }
    return _currentUser!;
  }

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    String password = '',
    required UserRole role,
  }) async {
    final normalizedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();

    if (normalizedName.isEmpty) {
      throw const AuthException('Enter your name.');
    }

    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      throw const AuthException('Enter a valid email address.');
    }

    final emailAlreadyExists = _users.any(
      (user) => user.email.toLowerCase() == normalizedEmail,
    );

    if (emailAlreadyExists) {
      throw const AuthException('An account with this email already exists.');
    }

    final newUser = AppUser(
      id: 'user-${DateTime.now().microsecondsSinceEpoch}',
      name: normalizedName,
      email: normalizedEmail,
      role: role,
    );

    _users.add(newUser);
    _currentUser = newUser;
    if (!_authController.isClosed) {
      _authController.add(_currentUser);
    }

    return newUser;
  }

  @override
  Future<AppUser> updatePhotoUrl(String photoUrl) async {
    if (_currentUser == null) {
      throw const AuthException('No user is currently signed in.');
    }

    final updatedUser = _currentUser!.copyWith(photoUrl: photoUrl);

    final index = _users.indexWhere((user) => user.id == updatedUser.id);

    if (index != -1) {
      _users[index] = updatedUser;
    }

    _currentUser = updatedUser;

    if (!_authController.isClosed) {
      _authController.add(updatedUser);
    }

    return updatedUser;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    if (!_authController.isClosed) {
      _authController.add(null);
    }
  }

  Future<void> dispose() => _authController.close();
}
