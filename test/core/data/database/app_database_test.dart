import 'package:tutor_finder/features/tutors/domain/tutor_profile.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_finder/core/database/app_database.dart';

TutorProfile createTestTutor({
  String userId = 'tutor-1',
  String name = 'Sara',
}) {
  return TutorProfile(
    userId: userId,
    name: name,
    bio: 'Experienced mathematics tutor',
    educationStatus: EducationStatus.graduated,
    school: 'Addis Ababa University',
    fieldOfStudy: 'Computer Science',
    subjectIds: ['math', 'physics'],
    pricePerHour: 250.0,
    availability: ['Monday', 'Wednesday'],
    ratingAverage: 4.5,
    ratingCount: 10,
    photoUrl: 'https://example.com/sara.jpg',
  );
}

void main() {
  late AppDatabase database;
  late CachedTutorsDao dao;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    dao = database.cachedTutorsDao;
  });

  tearDown(() async {
    await database.close();
  });

  test('inserts and retrieves a cached tutor', () async {
    await dao.insertOrUpdateTutor(
      CachedTutorsCompanion.insert(
        tutorId: 'tutor-1',
        profileJson: '{"userId":"tutor-1","name":"Test Tutor"}',
      ),
    );

    final result = await dao.getTutorById('tutor-1');

    expect(result, isNotNull);
    expect(result!.tutorId, 'tutor-1');
    expect(result.profileJson, contains('Test Tutor'));
  });
  test('caches and retrieves a complete tutor profile', () async {
    final tutor = createTestTutor();

    await dao.cacheTutorProfile(tutor);

    final result = await dao.getTutorProfileById('tutor-1');

    expect(result, isNotNull);
    expect(result, equals(tutor));
  });
  test('updates an existing cached tutor', () async {
    await dao.insertOrUpdateTutor(
      CachedTutorsCompanion.insert(
        tutorId: 'tutor-1',
        profileJson: '{"name":"Old Name"}',
      ),
    );

    await dao.insertOrUpdateTutor(
      CachedTutorsCompanion.insert(
        tutorId: 'tutor-1',
        profileJson: '{"name":"New Name"}',
      ),
    );

    final result = await dao.getTutorById('tutor-1');

    expect(result!.profileJson, contains('New Name'));
  });

  test('deletes all cached tutors', () async {
    await dao.insertOrUpdateTutor(
      CachedTutorsCompanion.insert(
        tutorId: 'tutor-1',
        profileJson: '{"name":"Test Tutor"}',
      ),
    );

    await dao.deleteAllCachedTutors();

    final result = await dao.getAllCachedTutors();

    expect(result, isEmpty);
  });
}
