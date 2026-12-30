import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tutor_finder/features/tutors/data/shared_prefs_filter_repository.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_filter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late SharedPrefsFilterRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    repository = SharedPrefsFilterRepository(preferences);
  });

  test('returns default filter when nothing is saved', () async {
    final filter = await repository.getLastFilter();

    expect(filter, equals(const TutorFilter()));
  });

  test('saves and retrieves all filter fields', () async {
    const expectedFilter = TutorFilter(
      searchQuery: 'Physics',
      selectedSubjectId: 'subject-1',
      selectedType: SubjectType.schoolSubject,
      selectedGrade: 'Grade 11-12',
    );

    await repository.saveLastFilter(expectedFilter);

    final result = await repository.getLastFilter();

    expect(result, equals(expectedFilter));
  });

  test('clears saved filter', () async {
    const filter = TutorFilter(searchQuery: 'Math');

    await repository.saveLastFilter(filter);
    await repository.clearFilter();

    final result = await repository.getLastFilter();

    expect(result, equals(const TutorFilter()));
  });

  test('returns default filter when saved JSON is invalid', () async {
    await preferences.setString('last_tutor_filter', 'invalid json');

    final result = await repository.getLastFilter();

    expect(result, equals(const TutorFilter()));
  });

  test('returns default filter when saved enum value is unknown', () async {
    await preferences.setString(
      'last_tutor_filter',
      '{"searchQuery":"Physics","selectedType":"unknown"}',
    );

    final result = await repository.getLastFilter();

    expect(result, equals(const TutorFilter()));
  });
  test('returns default filter when saved field has invalid type', () async {
    await preferences.setString('last_tutor_filter', '{"searchQuery":123}');

    final result = await repository.getLastFilter();

    expect(result, equals(const TutorFilter()));
  });
}
