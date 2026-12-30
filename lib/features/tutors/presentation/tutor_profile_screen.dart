import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tutor_finder/core/errors/app_exception.dart';
import 'package:tutor_finder/core/theme/app_theme.dart';
import 'package:tutor_finder/core/theme/responsive_body.dart';
import 'package:tutor_finder/core/utils/initials.dart';
import 'package:tutor_finder/features/reviews/presentation/reviews_provider.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_profile.dart';
import 'package:tutor_finder/features/tutors/presentation/subject_providers.dart';
import 'package:tutor_finder/features/tutors/presentation/tutors_provider.dart';

class TutorProfileScreen extends ConsumerWidget {
  const TutorProfileScreen({super.key, required this.tutorId});

  final String tutorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tutorsAsync = ref.watch(tutorsProvider);
    final tutor = ref.watch(tutorByIdProvider(tutorId));
    final reviewsAsync = ref.watch(reviewsProvider(tutorId));
    final remoteSubjects = ref.watch(remoteSubjectsProvider).value;
    final subjects = (remoteSubjects != null && remoteSubjects.isNotEmpty)
        ? remoteSubjects
        : ref.watch(subjectsProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final starColor =
        theme.extension<AppStatusColors>()?.ratingStar ?? colors.primary;

    if (tutor == null && tutorsAsync.isLoading && !tutorsAsync.hasValue) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tutor Profile')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (tutor == null && tutorsAsync.hasError && !tutorsAsync.hasValue) {
      final err = tutorsAsync.error;
      return Scaffold(
        appBar: AppBar(title: const Text('Tutor Profile')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, size: 48, color: colors.error),
                const SizedBox(height: 12),
                Text(
                  err is AppException
                      ? err.message
                      : 'Could not load tutor profile.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => ref.invalidate(tutorsProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (tutor == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tutor Profile')),
        body: const Center(child: Text('Tutor not found.')),
      );
    }

    final tutorSubjects = subjects
        .where((subject) => tutor.subjectIds.contains(subject.id))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Tutor Profile')),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: CircleAvatar(
                radius: 48,
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.onPrimaryContainer,
                backgroundImage: tutor.photoUrl != null
                    ? NetworkImage(tutor.photoUrl!)
                    : null,
                child: tutor.photoUrl == null
                    ? Text(
                        initialsOf(tutor.name),
                        style: theme.textTheme.headlineSmall,
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 16),

            Center(
              child: Text(
                tutor.name,
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 6),

            Center(
              child: Text(
                tutor.fieldOfStudy,
                style: TextStyle(color: colors.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: _InfoItem(
                        icon: Icons.star,
                        iconColor: starColor,
                        title: tutor.ratingAverage.toStringAsFixed(1),
                        subtitle: '${tutor.ratingCount} reviews',
                      ),
                    ),
                    Expanded(
                      child: _InfoItem(
                        icon: Icons.school,
                        iconColor: colors.primary,
                        title:
                            tutor.educationStatus == EducationStatus.graduated
                            ? 'Graduated'
                            : 'Learning',
                        subtitle: 'Education',
                      ),
                    ),
                    Expanded(
                      child: _InfoItem(
                        icon: Icons.payments,
                        iconColor: colors.primary,
                        title: 'ETB ${tutor.pricePerHour.toStringAsFixed(0)}',
                        subtitle: 'Per hour',
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            Text('About the tutor', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(tutor.bio),

            const SizedBox(height: 20),
            Text('Education', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('School: ${tutor.school}'),
            Text('Field of study: ${tutor.fieldOfStudy}'),

            const SizedBox(height: 20),
            Text('Subjects taught', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            if (tutorSubjects.isEmpty)
              const Text('No subjects listed.')
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: tutorSubjects
                    .map((subject) => Chip(label: Text(subject.name)))
                    .toList(),
              ),

            const SizedBox(height: 20),
            Text('Availability', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            if (tutor.availability.isEmpty)
              const Text('Availability not provided.')
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: tutor.availability
                    .map((day) => Chip(label: Text(day)))
                    .toList(),
              ),

            const SizedBox(height: 24),
            Text('Student Reviews', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),

            reviewsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Row(
                children: [
                  Icon(Icons.error_outline, color: colors.error),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      error is AppException
                          ? error.message
                          : 'Could not load reviews.',
                    ),
                  ),
                  TextButton(
                    onPressed: () => ref.invalidate(reviewsProvider(tutorId)),
                    child: const Text('Retry'),
                  ),
                ],
              ),
              data: (reviews) {
                if (reviews.isEmpty) {
                  return const Text('No reviews yet.');
                }

                return Column(
                  children: reviews.map((review) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: colors.secondaryContainer,
                          foregroundColor: colors.onSecondaryContainer,
                          child: Text(initialsOf(review.reviewerName)),
                        ),
                        title: Text(review.reviewerName),
                        subtitle: Text(review.comment),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.star, color: starColor, size: 18),
                            const SizedBox(width: 4),
                            Text(review.rating.toString()),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                context.push('/tutors/$tutorId/book');
              },
              icon: const Icon(Icons.calendar_month),
              label: const Text('Book this tutor'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, color: iconColor),
        const SizedBox(height: 6),
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
