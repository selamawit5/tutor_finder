import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tutor_finder/core/errors/app_exception.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/presentation/subject_providers.dart';

/// Shows the loading, error (with Retry) and empty states of the REST subject
/// list, and calls [builder] once subjects are loaded.
class RemoteSubjectsView extends ConsumerWidget {
  const RemoteSubjectsView({super.key, required this.builder});

  final Widget Function(List<Subject> subjects) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjectsAsync = ref.watch(remoteSubjectsProvider);
    final colors = Theme.of(context).colorScheme;

    return subjectsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: LinearProgressIndicator(),
      ),
      error: (error, _) => Row(
        children: [
          Icon(Icons.error_outline, color: colors.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              error is AppException
                  ? error.message
                  : 'Could not load subjects.',
            ),
          ),
          TextButton(
            onPressed: () => ref.invalidate(remoteSubjectsProvider),
            child: const Text('Retry'),
          ),
        ],
      ),
      data: (subjects) => subjects.isEmpty
          ? Text(
              'No subjects available yet.',
              style: TextStyle(color: colors.onSurfaceVariant),
            )
          : builder(subjects),
    );
  }
}
