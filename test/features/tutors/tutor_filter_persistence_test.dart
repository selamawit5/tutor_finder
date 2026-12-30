import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_finder/features/tutors/data/shared_prefs_filter_repository.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_filter.dart';
import 'package:tutor_finder/features/tutors/presentation/tutors_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late SharedPrefsFilterRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    repository = SharedPrefsFilterRepository(preferences);
  });

  test('restores saved filters when a new container is created', () async {
    const savedFilter = TutorFilter(
      searchQuery: 'Physics',
      selectedSubjectId: 'subject-1',
      selectedType: SubjectType.schoolSubject,
      selectedGrade: 'Grade 11-12',
    );

    final firstContainer = ProviderContainer(
      overrides: [
        filterPreferencesRepositoryProvider.overrideWithValue(repository),
      ],
    );

    firstContainer
        .read(tutorFilterProvider.notifier)
        .setSearchQuery(savedFilter.searchQuery);
    firstContainer
        .read(tutorFilterProvider.notifier)
        .setSubject(savedFilter.selectedSubjectId);
    firstContainer
        .read(tutorFilterProvider.notifier)
        .setType(savedFilter.selectedType);
    firstContainer
        .read(tutorFilterProvider.notifier)
        .setGrade(savedFilter.selectedGrade);

    await Future<void>.delayed(Duration.zero);

    expect(await repository.getLastFilter(), savedFilter);

    firstContainer.dispose();
    final secondContainer = ProviderContainer(
      overrides: [
        filterPreferencesRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(secondContainer.dispose);

    secondContainer.read(tutorFilterProvider);

    await Future<void>.delayed(Duration.zero);

    expect(secondContainer.read(tutorFilterProvider), savedFilter);
  });

  test('clearing filters removes the saved preferences', () async {
    const savedFilter = TutorFilter(searchQuery: 'Physics');
    await repository.saveLastFilter(savedFilter);

    final container = ProviderContainer(
      overrides: [
        filterPreferencesRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    container.read(tutorFilterProvider.notifier).clear();
    await Future<void>.delayed(Duration.zero);

    expect(await repository.getLastFilter(), const TutorFilter());
  });
}
