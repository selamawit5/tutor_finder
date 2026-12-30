import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tutor_finder/core/data/fake_seed_data.dart';
import 'package:tutor_finder/core/errors/app_exception.dart';
import 'package:tutor_finder/core/theme/responsive_body.dart';
import 'package:tutor_finder/features/auth/presentation/auth_provider.dart';
import 'package:tutor_finder/features/bookings/presentation/bookings_provider.dart';
import 'package:tutor_finder/features/tutors/presentation/subject_providers.dart';
import 'package:tutor_finder/features/tutors/presentation/tutors_provider.dart';

class BookSessionScreen extends ConsumerWidget {
  const BookSessionScreen({required this.tutorId, super.key});

  final String tutorId;

  DateTime _parseTimeSlot(String slot) {
    const weekdays = {
      'Mon': DateTime.monday,
      'Tue': DateTime.tuesday,
      'Wed': DateTime.wednesday,
      'Thu': DateTime.thursday,
      'Fri': DateTime.friday,
      'Sat': DateTime.saturday,
      'Sun': DateTime.sunday,
    };

    final parts = slot.trim().split(' ');
    final targetWeekday = parts.isNotEmpty ? weekdays[parts[0]] : null;
    final timeParts = parts.length > 1 ? parts[1].split(':') : <String>[];
    final hour = timeParts.isNotEmpty ? int.tryParse(timeParts[0]) ?? 9 : 9;
    final minute = timeParts.length > 1 ? int.tryParse(timeParts[1]) ?? 0 : 0;

    final now = DateTime.now();
    if (targetWeekday == null) {
      return DateTime(now.year, now.month, now.day + 1, hour, minute);
    }

    var daysUntil = (targetWeekday - now.weekday + 7) % 7;
    if (daysUntil == 0) {
      final todayCandidate = DateTime(
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      if (!todayCandidate.isAfter(now)) {
        daysUntil = 7;
      }
    }
    final targetDate = now.add(Duration(days: daysUntil));
    return DateTime(
      targetDate.year,
      targetDate.month,
      targetDate.day,
      hour,
      minute,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFirebaseMode = ref.watch(isFirebaseModeProvider);
    final tutorsAsync = ref.watch(tutorsProvider);
    final remoteSubjectsAsync = ref.watch(remoteSubjectsProvider);
    final remoteSubjects = remoteSubjectsAsync.value;
    final fallbackSubjects = ref.watch(subjectsProvider);
    final subjects = (remoteSubjects != null && remoteSubjects.isNotEmpty)
        ? remoteSubjects
        : (isFirebaseMode
              ? fallbackSubjects
              : (fallbackSubjects.isNotEmpty
                    ? fallbackSubjects
                    : seedSubjects));
    final currentUser = ref.watch(authProvider);
    final selection = ref.watch(bookSessionSelectionProvider);
    final theme = Theme.of(context);

    if (tutorsAsync.isLoading && !tutorsAsync.hasValue) {
      return Scaffold(
        appBar: AppBar(title: const Text('Book a Session')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (tutorsAsync.hasError && !tutorsAsync.hasValue) {
      final err = tutorsAsync.error;
      return Scaffold(
        appBar: AppBar(title: const Text('Book a Session')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 12),
                Text(
                  err is AppException
                      ? err.message
                      : 'Could not load tutor details.',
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

    final liveTutor = ref.watch(tutorByIdProvider(tutorId));
    final tutor =
        liveTutor ??
        (isFirebaseMode
            ? null
            : seedTutors.firstWhere(
                (t) => t.userId == tutorId,
                orElse: () => seedTutors.first,
              ));

    if (tutor == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Book a Session')),
        body: const Center(child: Text('Tutor not found.')),
      );
    }

    final activeUser = currentUser ?? (isFirebaseMode ? null : seedUsers.first);
    if (activeUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Book a Session')),
        body: const Center(child: Text('Please sign in to book a session.')),
      );
    }

    final tutorSubjects = subjects
        .where((s) => tutor.subjectIds.contains(s.id))
        .toList();

    final selectedSubjectId =
        selection.subjectId ??
        (tutorSubjects.isNotEmpty ? tutorSubjects.first.id : null);
    final selectedTimeSlot =
        selection.timeSlot ??
        (tutor.availability.isNotEmpty ? tutor.availability.first : null);

    return Scaffold(
      appBar: AppBar(title: const Text('Book a Session')),
      body: ResponsiveBody(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(tutor.name),
                  subtitle: Text(
                    '${tutor.school} \u2022 '
                    '${tutor.pricePerHour.toStringAsFixed(0)} ETB/hr',
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('1. Choose Subject', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              if (remoteSubjectsAsync.hasError && tutorSubjects.isEmpty)
                Row(
                  children: [
                    const Expanded(child: Text('Could not load subjects.')),
                    TextButton(
                      onPressed: () => ref.invalidate(remoteSubjectsProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                )
              else if (tutorSubjects.isEmpty)
                const Text('No subjects listed for this tutor yet.')
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: tutorSubjects.map((subject) {
                    final isSelected = selectedSubjectId == subject.id;
                    return ChoiceChip(
                      label: Text('${subject.name} (${subject.gradeLevel})'),
                      selected: isSelected,
                      onSelected: selection.isSubmitting
                          ? null
                          : (_) {
                              ref
                                  .read(bookSessionSelectionProvider.notifier)
                                  .selectSubject(subject.id);
                            },
                    );
                  }).toList(),
                ),
              const SizedBox(height: 20),
              Text('2. Choose Free Time', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              if (tutor.availability.isEmpty)
                const Text('No available time slots listed.')
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: tutor.availability.map((slot) {
                    final isSelected = selectedTimeSlot == slot;
                    return ChoiceChip(
                      label: Text(slot),
                      selected: isSelected,
                      onSelected: selection.isSubmitting
                          ? null
                          : (_) {
                              ref
                                  .read(bookSessionSelectionProvider.notifier)
                                  .selectTimeSlot(slot);
                            },
                    );
                  }).toList(),
                ),
              if (selection.submitError != null) ...[
                const SizedBox(height: 16),
                Text(
                  selection.submitError!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
              const SizedBox(height: 28),
              FilledButton.icon(
                icon: selection.isSubmitting
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
                label: Text(
                  selection.isSubmitting
                      ? 'Sending...'
                      : 'Send Booking Request',
                ),
                onPressed:
                    selection.isSubmitting ||
                        selectedSubjectId == null ||
                        selectedTimeSlot == null
                    ? null
                    : () async {
                        final selectedStart = _parseTimeSlot(selectedTimeSlot);
                        final ok = await ref
                            .read(bookSessionSelectionProvider.notifier)
                            .submitBooking(
                              requestedById: activeUser.id,
                              studentName: activeUser.name,
                              tutorId: tutor.userId,
                              subjectId: selectedSubjectId,
                              start: selectedStart,
                            );
                        if (!ok || !context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Request sent to ${tutor.name} for '
                              '$selectedTimeSlot',
                            ),
                          ),
                        );
                        context.go('/bookings');
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
