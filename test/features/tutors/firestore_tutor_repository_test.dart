import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_finder/core/data/fake_seed_data.dart';
import 'package:tutor_finder/features/tutors/data/firestore_tutor_repository.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreTutorRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = FirestoreTutorRepository(firestore: firestore);
  });

  group('FirestoreTutorRepository', () {
    test('getTutors returns an empty list when no tutors exist', () async {
      final tutors = await repository.getTutors();

      expect(tutors, isEmpty);
    });

    test('upsertTutorProfile creates a tutor profile', () async {
      final tutor = seedTutors.first;

      final result = await repository.upsertTutorProfile(tutor);

      expect(result, tutor);
      expect(await repository.getTutorById(tutor.userId), tutor);
    });

    test('getTutors returns stored tutor profiles', () async {
      final tutor = seedTutors.first;

      await repository.upsertTutorProfile(tutor);

      final tutors = await repository.getTutors();

      expect(tutors, contains(tutor));
    });

    test('getTutorById returns null for a missing tutor', () async {
      final result = await repository.getTutorById('missing-tutor');

      expect(result, isNull);
    });
    test(
      'getTutorById throws FormatException for invalid education status',
      () async {
        await firestore.collection('tutorProfiles').doc('tutor-1').set({
          'userId': 'tutor-1',
          'name': 'Test Tutor',
          'bio': 'Test biography',
          'educationStatus': 'unknown_status',
          'school': 'Test University',
          'fieldOfStudy': 'Computer Science',
          'subjectIds': <String>[],
          'pricePerHour': 200,
          'availability': <String>[],
          'ratingAverage': 0.0,
          'ratingCount': 0,
          'photoUrl': null,
        });

        expect(
          () => repository.getTutorById('tutor-1'),
          throwsA(isA<FormatException>()),
        );
      },
    );

    test('updateTutorProfile updates an existing tutor', () async {
      final original = seedTutors.first;

      await repository.upsertTutorProfile(original);

      final updated = original.copyWith(
        bio: 'Updated tutor biography',
        pricePerHour: 250,
      );

      final result = await repository.updateTutorProfile(updated);

      expect(result, updated);
      expect(await repository.getTutorById(original.userId), updated);
    });

    test('updateTutorProfile throws when the tutor does not exist', () async {
      final tutor = seedTutors.first;

      expect(
        () => repository.updateTutorProfile(tutor),
        throwsA(isA<StateError>()),
      );
    });

    test('upsertTutorProfile replaces an existing tutor', () async {
      final original = seedTutors.first;

      await repository.upsertTutorProfile(original);

      final updated = original.copyWith(name: 'Updated Tutor Name');

      await repository.upsertTutorProfile(updated);

      expect(await repository.getTutorById(original.userId), updated);
      expect((await repository.getTutors()).length, 1);
    });

    test('watchTutors emits stored tutor profiles', () async {
      final tutor = seedTutors.first;

      await repository.upsertTutorProfile(tutor);

      final tutors = await repository.watchTutors().first;

      expect(tutors, contains(tutor));
    });

    test('getSubjects returns the seed subjects', () {
      expect(repository.getSubjects(), seedSubjects);
    });

    test('getSubjects returns an unmodifiable list', () {
      expect(() => repository.getSubjects().clear(), throwsUnsupportedError);
    });

    test('supports custom subjects', () {
      final customSubjects = [seedSubjects.first];

      final customRepository = FirestoreTutorRepository(
        firestore: firestore,
        subjects: customSubjects,
      );

      expect(customRepository.getSubjects(), customSubjects);
    });
  });
}
