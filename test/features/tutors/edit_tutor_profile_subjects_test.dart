import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/domain/subject_repository.dart';
import 'package:tutor_finder/features/tutors/presentation/edit_tutor_profile_screen.dart';
import 'package:tutor_finder/features/tutors/presentation/subject_providers.dart';
import 'package:tutor_finder/features/tutors/presentation/tutors_provider.dart';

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

class _FakeSubjectRepository implements SubjectRepository {
  @override
  Future<List<Subject>> getSubjects({
    SubjectType? type,
    String? gradeLevel,
  }) async => _subjects;
}

void main() {
  testWidgets('saves the subjects picked from the REST list', (tester) async {
    tester.view.physicalSize = const Size(430, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: [
        subjectRepositoryProvider.overrideWithValue(_FakeSubjectRepository()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(tutorsProvider.future);
    final before = container.read(tutorByIdProvider('t1'))!.subjectIds;
    expect(before, contains('s1'));
    expect(before, isNot(contains('s5')));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const EditTutorProfileScreen(tutorId: 't1'),
                ),
              ),
              child: const Text('Edit'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterChip, 'Physics'));
    await tester.tap(find.widgetWithText(FilterChip, 'Python Programming'));
    await tester.pump();
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    final after = container.read(tutorByIdProvider('t1'))!.subjectIds;
    expect(after, isNot(contains('s1')));
    expect(after, contains('s5'));
  });
}
