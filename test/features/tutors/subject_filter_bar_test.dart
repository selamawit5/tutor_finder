import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tutor_finder/features/tutors/domain/filter_preferences_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_finder/core/errors/app_exception.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_filter.dart';
import 'package:tutor_finder/features/tutors/domain/subject_repository.dart';
import 'package:tutor_finder/features/tutors/presentation/subject_filter_bar.dart';
import 'package:tutor_finder/features/tutors/presentation/subject_providers.dart';
import 'package:tutor_finder/features/tutors/presentation/tutors_provider.dart';

class _FakeFilterPreferencesRepository implements FilterPreferencesRepository {
  @override
  Future<TutorFilter> getLastFilter() async => const TutorFilter();

  @override
  Future<void> saveLastFilter(TutorFilter filter) async {}

  @override
  Future<void> clearFilter() async {}
}

const _subjects = [
  Subject(
    id: 's1',
    name: 'Physics',
    type: SubjectType.schoolSubject,
    gradeLevel: 'Grade 11-12',
  ),
  Subject(
    id: 's5',
    name: 'Python Programming',
    type: SubjectType.skill,
    gradeLevel: 'Beginner',
  ),
];

/// Answers each call with the next result: a list, an error, or a future.
class _FakeSubjectRepository implements SubjectRepository {
  _FakeSubjectRepository(this._results);

  final List<Object> _results;
  int calls = 0;

  @override
  Future<List<Subject>> getSubjects({
    SubjectType? type,
    String? gradeLevel,
  }) async {
    final result = _results[calls++];
    if (result is Future<List<Subject>>) return result;
    if (result is AppException) throw result;
    return result as List<Subject>;
  }
}

Future<ProviderContainer> _pumpBar(
  WidgetTester tester,
  _FakeSubjectRepository repository,
) async {
  final container = ProviderContainer(
    overrides: [
      subjectRepositoryProvider.overrideWithValue(repository),
      filterPreferencesRepositoryProvider.overrideWithValue(
        _FakeFilterPreferencesRepository(),
      ),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: SubjectFilterBar())),
      ),
    ),
  );
  return container;
}

void main() {
  testWidgets('shows a progress bar while subjects load', (tester) async {
    final pending = Completer<List<Subject>>();
    await _pumpBar(tester, _FakeSubjectRepository([pending.future]));
    await tester.pump();

    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    pending.complete(_subjects);
    await tester.pumpAndSettle();
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('shows the error and loads the subjects again on Retry', (
    tester,
  ) async {
    final repository = _FakeSubjectRepository([
      const NetworkException('Could not reach the subject service.'),
      _subjects,
    ]);
    await _pumpBar(tester, repository);
    await tester.pumpAndSettle();

    expect(find.text('Could not reach the subject service.'), findsOneWidget);
    expect(find.text('Filter by subject'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(repository.calls, 2);
    expect(find.text('Filter by subject'), findsOneWidget);
    expect(find.text('Grade 11-12'), findsOneWidget);
    expect(find.text('Beginner'), findsOneWidget);
  });

  testWidgets('shows a message when the service has no subjects', (
    tester,
  ) async {
    await _pumpBar(tester, _FakeSubjectRepository([<Subject>[]]));
    await tester.pumpAndSettle();

    expect(find.text('No subjects available yet.'), findsOneWidget);
  });

  testWidgets('tapping a grade chip updates the tutor filter', (tester) async {
    final container = await _pumpBar(
      tester,
      _FakeSubjectRepository([_subjects]),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Beginner'));
    await tester.pump();

    expect(container.read(tutorFilterProvider).selectedGrade, 'Beginner');
  });
}
