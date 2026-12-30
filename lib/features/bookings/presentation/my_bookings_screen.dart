import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tutor_finder/core/data/fake_seed_data.dart';
import 'package:tutor_finder/core/errors/app_exception.dart';
import 'package:tutor_finder/core/theme/app_theme.dart';
import 'package:tutor_finder/core/theme/responsive_body.dart';
import 'package:tutor_finder/features/auth/presentation/auth_provider.dart';
import 'package:tutor_finder/features/bookings/domain/booking.dart';
import 'package:tutor_finder/features/bookings/presentation/bookings_provider.dart';
import 'package:tutor_finder/features/tutors/presentation/subject_providers.dart';
import 'package:tutor_finder/features/tutors/presentation/tutors_provider.dart';

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(authProvider);
    final bookingsAsync = ref.watch(bookingsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Bookings'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Student / Parent'),
              Tab(text: 'Tutor Requests'),
            ],
          ),
        ),
        body: currentUser == null
            ? const Center(child: Text('Please sign in to view your bookings.'))
            : bookingsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => _BookingsErrorView(
                  message: error is AppException
                      ? error.message
                      : 'Could not load your bookings.',
                  onRetry: () => ref.invalidate(bookingsProvider),
                ),
                data: (bookings) {
                  final studentBookings = bookings
                      .where((b) => b.requestedById == currentUser.id)
                      .toList();
                  final tutorBookings = bookings
                      .where((b) => b.tutorId == currentUser.id)
                      .toList();

                  return TabBarView(
                    children: [
                      _BookingList(
                        bookings: studentBookings,
                        isTutorView: false,
                        emptyMessage:
                            'No bookings requested by ${currentUser.name} yet.',
                      ),
                      _BookingList(
                        bookings: tutorBookings,
                        isTutorView: true,
                        emptyMessage:
                            'No booking requests for ${currentUser.name} yet.',
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}

class _BookingsErrorView extends StatelessWidget {
  const _BookingsErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingList extends ConsumerStatefulWidget {
  const _BookingList({
    required this.bookings,
    required this.isTutorView,
    required this.emptyMessage,
  });

  final List<Booking> bookings;
  final bool isTutorView;
  final String emptyMessage;

  @override
  ConsumerState<_BookingList> createState() => _BookingListState();
}

class _BookingListState extends ConsumerState<_BookingList> {
  final Set<String> _updatingIds = <String>{};

  String _tutorName(String tutorId) {
    final live = ref.watch(tutorByIdProvider(tutorId));
    if (live != null) return live.name;
    if (!ref.watch(isFirebaseModeProvider)) {
      final match = seedTutors.where((t) => t.userId == tutorId);
      if (match.isNotEmpty) return match.first.name;
    }
    return tutorId;
  }

  String _subjectName(String subjectId) {
    final remote = ref.watch(remoteSubjectsProvider).value;
    if (remote != null) {
      for (final subject in remote) {
        if (subject.id == subjectId) return subject.name;
      }
    }
    final live = ref.watch(subjectByIdProvider(subjectId));
    if (live != null) return live.name;
    if (!ref.watch(isFirebaseModeProvider)) {
      final match = seedSubjects.where((s) => s.id == subjectId);
      if (match.isNotEmpty) return match.first.name;
    }
    return subjectId;
  }

  String _formatDateTime(DateTime dt) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dayName = days[dt.weekday - 1];
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$dayName $day/$month at $hour:$minute';
  }

  (Color bg, Color fg, IconData icon) _statusStyle(
    BuildContext context,
    BookingStatus status,
  ) {
    final statusColors =
        Theme.of(context).extension<AppStatusColors>() ?? AppStatusColors.light;
    switch (status) {
      case BookingStatus.pending:
        return (
          statusColors.pendingContainer,
          statusColors.onPendingContainer,
          Icons.schedule,
        );
      case BookingStatus.accepted:
        return (
          statusColors.acceptedContainer,
          statusColors.onAcceptedContainer,
          Icons.check_circle_outline,
        );
      case BookingStatus.declined:
      case BookingStatus.cancelled:
        return (
          statusColors.declinedContainer,
          statusColors.onDeclinedContainer,
          Icons.cancel_outlined,
        );
      case BookingStatus.completed:
        return (
          statusColors.completedContainer,
          statusColors.onCompletedContainer,
          Icons.verified_outlined,
        );
    }
  }

  Future<void> _updateStatus(String bookingId, BookingStatus status) async {
    if (_updatingIds.contains(bookingId)) return;
    setState(() => _updatingIds.add(bookingId));
    try {
      await ref
          .read(bookingsProvider.notifier)
          .updateStatus(bookingId: bookingId, status: status);
    } on AppException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update booking status.')),
      );
    } finally {
      if (mounted) {
        setState(() => _updatingIds.remove(bookingId));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (widget.bookings.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(widget.emptyMessage, textAlign: TextAlign.center),
        ),
      );
    }

    return ResponsiveBody(
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: widget.bookings.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final booking = widget.bookings[index];
          final tutorName = _tutorName(booking.tutorId);
          final subjectName = _subjectName(booking.subjectId);
          final isUpdating = _updatingIds.contains(booking.id);
          final (bgColor, fgColor, statusIcon) = _statusStyle(
            context,
            booking.status,
          );

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          widget.isTutorView
                              ? 'Student: ${booking.studentName}'
                              : 'Tutor: $tutorName',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, size: 14, color: fgColor),
                            const SizedBox(width: 4),
                            Text(
                              booking.status.name.toUpperCase(),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: fgColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Subject: $subjectName \u2022 ${booking.durationMinutes} min',
                  ),
                  const SizedBox(height: 2),
                  Text('Time: ${_formatDateTime(booking.start)}'),
                  const SizedBox(height: 10),
                  if (!widget.isTutorView &&
                      booking.status == BookingStatus.completed)
                    OutlinedButton.icon(
                      icon: const Icon(Icons.star_outline),
                      label: const Text('Leave a Review'),
                      onPressed: () {
                        context.push('/bookings/${booking.id}/review');
                      },
                    ),
                  if (widget.isTutorView &&
                      booking.status == BookingStatus.pending)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton(
                          onPressed: isUpdating
                              ? null
                              : () => _updateStatus(
                                  booking.id,
                                  BookingStatus.accepted,
                                ),
                          child: Text(isUpdating ? 'Updating...' : 'Accept'),
                        ),
                        OutlinedButton(
                          onPressed: isUpdating
                              ? null
                              : () => _updateStatus(
                                  booking.id,
                                  BookingStatus.declined,
                                ),
                          child: const Text('Decline'),
                        ),
                      ],
                    ),
                  if (widget.isTutorView &&
                      booking.status == BookingStatus.accepted)
                    FilledButton(
                      onPressed: isUpdating
                          ? null
                          : () => _updateStatus(
                              booking.id,
                              BookingStatus.completed,
                            ),
                      child: Text(
                        isUpdating ? 'Updating...' : 'Mark Completed',
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
