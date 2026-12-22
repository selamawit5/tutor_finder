import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_filter.dart';

void main() {
  group('TutorFilter equality & copyWith', () {
    test('two filters with identical values are equal', () {
      const a = TutorFilter(
        searchQuery: 'Physics',
        selectedSubjectId: 'subj-1',
        selectedType: SubjectType.schoolSubject,
        selectedGrade: 'Grade 11',
      );
      const b = TutorFilter(
        searchQuery: 'Physics',
        selectedSubjectId: 'subj-1',
        selectedType: SubjectType.schoolSubject,
        selectedGrade: 'Grade 11',
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('copyWith clears nullable filters properly', () {
      const initial = TutorFilter(
        searchQuery: 'Physics',
        selectedSubjectId: 'subj-1',
        selectedType: SubjectType.schoolSubject,
        selectedGrade: 'Grade 11',
      );

      final cleared = initial.copyWith(
        searchQuery: '',
        clearSubjectId: true,
        clearType: true,
        clearGrade: true,
      );

      expect(cleared, equals(const TutorFilter()));
      expect(cleared.hasFilters, isFalse);
    });
  });
}
