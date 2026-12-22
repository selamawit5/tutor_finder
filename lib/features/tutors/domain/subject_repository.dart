import 'package:tutor_finder/features/tutors/domain/subject.dart';

/// Fetches subjects and skills from the REST web service.
abstract interface class SubjectRepository {
  Future<List<Subject>> getSubjects({SubjectType? type, String? gradeLevel});
}
