import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_finder/features/auth/data/firebase_auth_repository.dart';
import 'package:tutor_finder/features/auth/domain/app_user.dart';
import 'package:tutor_finder/features/auth/domain/auth_repository.dart';

void main() {
  late MockFirebaseAuth auth;
  late FakeFirebaseFirestore firestore;
  late FirebaseAuthRepository repository;

  setUp(() {
    auth = MockFirebaseAuth();
    firestore = FakeFirebaseFirestore();
    repository = FirebaseAuthRepository(auth: auth, firestore: firestore);
  });

  group('FirebaseAuthRepository', () {
    test(
      'signUp creates an authentication account and Firestore profile',
      () async {
        final user = await repository.signUp(
          name: 'Test Student',
          email: 'student@example.com',
          password: 'password123',
          role: UserRole.student,
        );

        expect(user.name, 'Test Student');
        expect(user.email, 'student@example.com');
        expect(user.role, UserRole.student);
        expect(user.id, isNotEmpty);

        final profile = await firestore.collection('users').doc(user.id).get();

        expect(profile.exists, isTrue);
        expect(profile.data()?['name'], 'Test Student');
        expect(profile.data()?['email'], 'student@example.com');
        expect(profile.data()?['role'], 'student');
      },
    );

    test('signIn loads the existing Firestore user profile', () async {
      const uid = 'existing-user-123';

      auth.mockUser = MockUser(uid: uid, email: 'parent@example.com');

      await firestore.collection('users').doc(uid).set({
        'id': uid,
        'name': 'Test Parent',
        'email': 'parent@example.com',
        'role': 'parent',
        'photoUrl': null,
      });

      final user = await repository.signIn(
        email: 'parent@example.com',
        password: 'password123',
        role: UserRole.parent,
      );

      expect(user.id, uid);
      expect(user.name, 'Test Parent');
      expect(user.role, UserRole.parent);
      expect(repository.getCurrentUser(), user);
    });

    test('signIn rejects a role that does not match the profile', () async {
      const uid = 'tutor-user-123';

      auth.mockUser = MockUser(uid: uid, email: 'tutor@example.com');

      await firestore.collection('users').doc(uid).set({
        'id': uid,
        'name': 'Test Tutor',
        'email': 'tutor@example.com',
        'role': 'tutor',
      });

      await expectLater(
        repository.signIn(
          email: 'tutor@example.com',
          password: 'password123',
          role: UserRole.student,
        ),
        throwsA(isA<AuthException>()),
      );

      expect(auth.currentUser, isNull);
      expect(repository.getCurrentUser(), isNull);
    });

    test('signIn rejects an account without a Firestore profile', () async {
      auth.mockUser = MockUser(
        uid: 'missing-profile-user',
        email: 'missing@example.com',
      );

      await expectLater(
        repository.signIn(
          email: 'missing@example.com',
          password: 'password123',
        ),
        throwsA(isA<AuthException>()),
      );

      expect(auth.currentUser, isNull);
      expect(repository.getCurrentUser(), isNull);
    });

    test('signIn rejects a profile with invalid field types', () async {
      const uid = 'invalid-profile-user';

      auth.mockUser = MockUser(uid: uid, email: 'invalid@example.com');

      await firestore.collection('users').doc(uid).set({
        'id': uid,
        'name': 123,
        'email': 'invalid@example.com',
        'role': 'student',
        'photoUrl': null,
      });

      await expectLater(
        repository.signIn(
          email: 'invalid@example.com',
          password: 'password123',
        ),
        throwsA(isA<AuthException>()),
      );

      expect(auth.currentUser, isNull);
      expect(repository.getCurrentUser(), isNull);
    });

    test('signIn rejects a profile with an unknown role', () async {
      const uid = 'unknown-role-user';

      auth.mockUser = MockUser(uid: uid, email: 'unknown@example.com');

      await firestore.collection('users').doc(uid).set({
        'id': uid,
        'name': 'Unknown User',
        'email': 'unknown@example.com',
        'role': 'administrator',
        'photoUrl': null,
      });

      await expectLater(
        repository.signIn(
          email: 'unknown@example.com',
          password: 'password123',
        ),
        throwsA(isA<AuthException>()),
      );

      expect(auth.currentUser, isNull);
      expect(repository.getCurrentUser(), isNull);
    });
    test('signOut clears the current user', () async {
      await repository.signUp(
        name: 'Test Student',
        email: 'student@example.com',
        password: 'password123',
        role: UserRole.student,
      );

      expect(repository.getCurrentUser(), isNotNull);

      await repository.signOut();

      expect(repository.getCurrentUser(), isNull);
      expect(auth.currentUser, isNull);
    });

    test('signIn rejects an empty password', () async {
      await expectLater(
        repository.signIn(email: 'student@example.com'),
        throwsA(isA<AuthException>()),
      );
    });

    test('signUp rejects an empty password', () async {
      await expectLater(
        repository.signUp(
          name: 'Test Student',
          email: 'student@example.com',
          role: UserRole.student,
        ),
        throwsA(isA<AuthException>()),
      );
    });

    test('updatePhotoUrl updates the Firestore user profile', () async {
      final user = await repository.signUp(
        name: 'Test Student',
        email: 'student@example.com',
        password: 'password123',
        role: UserRole.student,
      );

      const photoUrl = 'https://example.com/profile.jpg';

      final updatedUser = await repository.updatePhotoUrl(photoUrl);

      expect(updatedUser.photoUrl, photoUrl);
      expect(repository.getCurrentUser()?.photoUrl, photoUrl);

      final profile = await firestore.collection('users').doc(user.id).get();

      expect(profile.data()?['photoUrl'], photoUrl);
    });
  });
}
