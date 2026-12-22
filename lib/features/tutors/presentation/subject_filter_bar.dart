import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tutor_finder/features/tutors/presentation/remote_subjects_view.dart';
import 'package:tutor_finder/features/tutors/presentation/tutors_provider.dart';

/// Subject and grade filters for Find Tutors, built from the REST subject
/// list.
class SubjectFilterBar extends ConsumerWidget {
  const SubjectFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(tutorFilterProvider);
    final notifier = ref.read(tutorFilterProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    return RemoteSubjectsView(
      builder: (subjects) {
        final grades =
            subjects.map((subject) => subject.gradeLevel).toSet().toList()
              ..sort();
        final selectedSubjectId =
            subjects.any((subject) => subject.id == filter.selectedSubjectId)
            ? filter.selectedSubjectId
            : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Filter by subject', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: selectedSubjectId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Subject',
                border: OutlineInputBorder(),
              ),
              hint: const Text('All subjects'),
              items: subjects.map((subject) {
                return DropdownMenuItem(
                  value: subject.id,
                  child: Text(subject.name),
                );
              }).toList(),
              onChanged: notifier.setSubject,
            ),
            const SizedBox(height: 16),

            Text('Grade level', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All grades'),
                  selected: filter.selectedGrade == null,
                  onSelected: (_) => notifier.setGrade(null),
                ),
                for (final grade in grades)
                  ChoiceChip(
                    label: Text(grade),
                    selected: filter.selectedGrade == grade,
                    onSelected: (selected) =>
                        notifier.setGrade(selected ? grade : null),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
