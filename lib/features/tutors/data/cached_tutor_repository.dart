import 'package:tutor_finder/core/database/app_database.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_profile.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_repository.dart';

class CachedTutorRepository implements TutorRepository {
  CachedTutorRepository({
    required TutorRepository remoteRepository,
    required CachedTutorsDao cache,
  }) : _remoteRepository = remoteRepository,
       _cache = cache;

  final TutorRepository _remoteRepository;
  final CachedTutorsDao _cache;

  @override
  Future<List<TutorProfile>> getTutors() async {
    try {
      final tutors = await _remoteRepository.getTutors();

      for (final tutor in tutors) {
        await _cache.cacheTutorProfile(tutor);
      }

      return tutors;
    } catch (_) {
      final cachedTutors = await _cache.getAllTutorProfiles();
      if (cachedTutors.isEmpty) rethrow;
      return cachedTutors;
    }
  }

  @override
  Stream<List<TutorProfile>> watchTutors() async* {
    final cachedTutors = await _cache.getAllTutorProfiles();

    if (cachedTutors.isNotEmpty) {
      yield cachedTutors;
    }

    try {
      await for (final tutors in _remoteRepository.watchTutors()) {
        for (final tutor in tutors) {
          await _cache.cacheTutorProfile(tutor);
        }
        yield tutors;
      }
    } catch (_) {
      if (cachedTutors.isEmpty) rethrow;
    }
  }

  @override
  List<Subject> getSubjects() => _remoteRepository.getSubjects();

  @override
  Future<TutorProfile?> getTutorById(String tutorId) async {
    try {
      final tutor = await _remoteRepository.getTutorById(tutorId);

      if (tutor != null) {
        await _cache.cacheTutorProfile(tutor);
      }

      return tutor;
    } catch (_) {
      return _cache.getTutorProfileById(tutorId);
    }
  }

  @override
  Future<TutorProfile> updateTutorProfile(TutorProfile profile) async {
    final saved = await _remoteRepository.updateTutorProfile(profile);
    await _cache.cacheTutorProfile(saved);
    return saved;
  }

  @override
  Future<TutorProfile> upsertTutorProfile(TutorProfile profile) async {
    final saved = await _remoteRepository.upsertTutorProfile(profile);
    await _cache.cacheTutorProfile(saved);
    return saved;
  }
}
