import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:tutor_finder/features/auth/domain/app_user.dart';
import 'package:tutor_finder/features/auth/domain/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    required firebase.FirebaseAuth auth,
    required FirebaseFirestore firestore,
  }) : this._(auth, firestore);

  FirebaseAuthRepository._(this._auth, this._firestore);

  final firebase.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AppUser? _currentUser;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  AppUser? getCurrentUser() => _currentUser;

  @override
  Stream<AppUser?> watchAuthState() {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) {
        _currentUser = null;
        return null;
      }

      _currentUser = null;

      try {
        final appUser = await _loadUserProfile(firebaseUser);
        _currentUser = appUser;
        return appUser;
      } on AuthException {
        await _clearFailedSignIn();
        return null;
      }
    });
  }

  @override
  Future<AppUser> signIn({
    required String email,
    String password = '',
    UserRole? role,
  }) async {
    if (email.trim().isEmpty) {
      throw const AuthException('Enter your email address.');
    }

    if (password.isEmpty) {
      throw const AuthException('Enter your password.');
    }

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final firebaseUser = credential.user;

      if (firebaseUser == null) {
        throw const AuthException(
          'Sign-in failed. No authenticated user was returned.',
        );
      }

      try {
        final appUser = await _loadUserProfile(firebaseUser);

        if (role != null && appUser.role != role) {
          throw const AuthException(
            'This account does not match the selected role.',
          );
        }

        _currentUser = appUser;
        return appUser;
      } catch (_) {
        await _clearFailedSignIn();
        rethrow;
      }
    } on AuthException {
      rethrow;
    } on firebase.FirebaseAuthException catch (error) {
      throw AuthException(_authErrorMessage(error.code));
    } on FirebaseException catch (error) {
      throw AuthException(
        'Unable to load your account information: '
        '${error.message ?? error.code}',
      );
    }
  }

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    String password = '',
    required UserRole role,
  }) async {
    if (name.trim().isEmpty) {
      throw const AuthException('Enter your name.');
    }

    if (email.trim().isEmpty) {
      throw const AuthException('Enter your email address.');
    }

    if (password.isEmpty) {
      throw const AuthException('Enter your password.');
    }

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final firebaseUser = credential.user;

      if (firebaseUser == null) {
        throw const AuthException(
          'Registration failed. No authenticated user was returned.',
        );
      }

      final appUser = AppUser(
        id: firebaseUser.uid,
        name: name.trim(),
        email: firebaseUser.email ?? email.trim(),
        role: role,
        photoUrl: firebaseUser.photoURL,
      );

      try {
        await _users.doc(firebaseUser.uid).set({
          'id': appUser.id,
          'name': appUser.name,
          'email': appUser.email,
          'role': appUser.role.name,
          'photoUrl': appUser.photoUrl,
        });
      } catch (_) {
        await _removeIncompleteAccount(firebaseUser);
        rethrow;
      }

      _currentUser = appUser;
      return appUser;
    } on AuthException {
      rethrow;
    } on firebase.FirebaseAuthException catch (error) {
      throw AuthException(_authErrorMessage(error.code));
    } on FirebaseException catch (error) {
      throw AuthException(
        'Unable to save your account information: '
        '${error.message ?? error.code}',
      );
    }
  }

  @override
  Future<AppUser> updatePhotoUrl(String photoUrl) async {
    final firebaseUser = _auth.currentUser;

    if (firebaseUser == null || _currentUser == null) {
      throw const AuthException('No user is currently signed in.');
    }

    if (photoUrl.trim().isEmpty) {
      throw const AuthException('Photo URL cannot be empty.');
    }

    try {
      await firebaseUser.updatePhotoURL(photoUrl);

      await _users.doc(firebaseUser.uid).update({'photoUrl': photoUrl});

      final updatedUser = _currentUser!.copyWith(photoUrl: photoUrl);
      _currentUser = updatedUser;

      return updatedUser;
    } on firebase.FirebaseAuthException catch (error) {
      throw AuthException(_authErrorMessage(error.code));
    } on FirebaseException catch (error) {
      throw AuthException(
        'Unable to update your profile photo: '
        '${error.message ?? error.code}',
      );
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      _currentUser = null;
    } on firebase.FirebaseAuthException catch (error) {
      throw AuthException(_authErrorMessage(error.code));
    }
  }

  Future<void> _clearFailedSignIn() async {
    _currentUser = null;

    try {
      await _auth.signOut();
    } catch (_) {
      // Preserve the original sign-in/profile-loading error.
    }
  }

  Future<void> _removeIncompleteAccount(firebase.User firebaseUser) async {
    _currentUser = null;

    try {
      await firebaseUser.delete();
    } catch (_) {
      // If deletion fails, at least clear the active authentication session.
      try {
        await _auth.signOut();
      } catch (_) {
        // Preserve the original Firestore profile-creation error.
      }
    }
  }

  Future<AppUser> _loadUserProfile(firebase.User firebaseUser) async {
    final snapshot = await _users.doc(firebaseUser.uid).get();

    if (!snapshot.exists || snapshot.data() == null) {
      throw const AuthException('Your user profile could not be found.');
    }

    final data = snapshot.data()!;

    final roleName = data['role'];
    final name = data['name'];
    final email = data['email'];
    final photoUrl = data['photoUrl'];

    if (roleName is! String ||
        name is! String ||
        email is! String ||
        (photoUrl != null && photoUrl is! String)) {
      throw const AuthException(
        'Your account profile contains invalid information.',
      );
    }

    final matchingRoles = UserRole.values.where(
      (userRole) => userRole.name == roleName,
    );

    if (matchingRoles.isEmpty) {
      throw const AuthException('Your account has an invalid user role.');
    }

    return AppUser(
      id: firebaseUser.uid,
      name: name,
      email: email,
      role: matchingRoles.first,
      photoUrl: photoUrl as String? ?? firebaseUser.photoURL,
    );
  }

  String _authErrorMessage(String code) {
    switch (code) {
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'invalid-credential':
      case 'wrong-password':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Choose a stronger password.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}
