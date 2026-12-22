import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_profile.dart';

/// Reads and updates tutors and subjects.
///
/// Milestone 1 uses an in-memory implementation; Milestone 2 adds Firestore
/// and Drift implementations behind this interface.
abstract interface class TutorRepository {
  Stream<List<TutorProfile>> watchTutors();

  Future<List<TutorProfile>> getTutors();

  List<Subject> getSubjects();

  Future<TutorProfile?> getTutorById(String tutorId);

  /// Replaces the stored profile with the same `userId` and returns it.
  /// Throws a [StateError] if no such tutor exists.
  Future<TutorProfile> updateTutorProfile(TutorProfile profile);

  /// Creates or updates a tutor profile.
  Future<TutorProfile> upsertTutorProfile(TutorProfile profile);
}
