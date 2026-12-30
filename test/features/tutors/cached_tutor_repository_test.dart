import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_finder/core/database/app_database.dart';
import 'package:tutor_finder/core/data/fake_seed_data.dart';
import 'package:tutor_finder/features/tutors/data/cached_tutor_repository.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_profile.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_repository.dart';

class _FakeTutorRepository implements TutorRepository {
  List<TutorProfile> tutors = [];
  Object? getTutorsFailure;
  Object? watchTutorsFailure;
  Object? getTutorByIdFailure;

  @override
  Future<List<TutorProfile>> getTutors() async {
    if (getTutorsFailure != null) throw getTutorsFailure!;
    return tutors;
  }

  @override
  Stream<List<TutorProfile>> watchTutors() {
    if (watchTutorsFailure != null) {
      return Stream<List<TutorProfile>>.error(watchTutorsFailure!);
    }
    return Stream.value(tutors);
  }

  @override
  List<Subject> getSubjects() => seedSubjects;

  @override
  Future<TutorProfile?> getTutorById(String tutorId) async {
    if (getTutorByIdFailure != null) throw getTutorByIdFailure!;
    try {
      return tutors.firstWhere((tutor) => tutor.userId == tutorId);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<TutorProfile> updateTutorProfile(TutorProfile profile) async {
    return profile;
  }

  @override
  Future<TutorProfile> upsertTutorProfile(TutorProfile profile) async {
    return profile;
  }
}

void main() {
  late AppDatabase database;
  late CachedTutorsDao dao;
  late _FakeTutorRepository remote;
  late CachedTutorRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    dao = database.cachedTutorsDao;
    remote = _FakeTutorRepository();

    repository = CachedTutorRepository(remoteRepository: remote, cache: dao);
  });

  tearDown(() async {
    await database.close();
  });

  test('getTutors returns cached tutors when remote request fails', () async {
    final tutor = seedTutors.first;
    await dao.cacheTutorProfile(tutor);
    remote.getTutorsFailure = StateError('Remote unavailable');

    final result = await repository.getTutors();

    expect(result, [tutor]);
  });

  test(
    'getTutors rethrows failure when remote and cache are unavailable',
    () async {
      remote.getTutorsFailure = StateError('Remote unavailable');

      expect(() => repository.getTutors(), throwsA(isA<StateError>()));
    },
  );

  test('getTutors caches successfully retrieved remote tutors', () async {
    final tutor = seedTutors.first;
    remote.tutors = [tutor];

    final result = await repository.getTutors();
    final cached = await dao.getTutorProfileById(tutor.userId);

    expect(result, [tutor]);
    expect(cached, equals(tutor));
  });

  test('getTutorById returns cached tutor when remote request fails', () async {
    final tutor = seedTutors.first;
    await dao.cacheTutorProfile(tutor);
    remote.getTutorByIdFailure = StateError('Remote unavailable');

    final result = await repository.getTutorById(tutor.userId);

    expect(result, equals(tutor));
  });

  test(
    'getTutorById returns null when remote fails and tutor is not cached',
    () async {
      remote.getTutorByIdFailure = StateError('Remote unavailable');

      final result = await repository.getTutorById('missing-tutor');

      expect(result, isNull);
    },
  );

  test(
    'watchTutors completes after remote failure when cache has tutors',
    () async {
      final tutor = seedTutors.first;
      await dao.cacheTutorProfile(tutor);
      remote.watchTutorsFailure = StateError('Remote unavailable');

      final result = await repository.watchTutors().toList();

      expect(result, [
        [tutor],
      ]);
    },
  );

  test('watchTutors propagates remote failure when cache is empty', () async {
    remote.watchTutorsFailure = StateError('Remote unavailable');

    await expectLater(repository.watchTutors(), emitsError(isA<StateError>()));
  });
}
