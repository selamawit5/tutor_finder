import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tutor_finder/core/errors/app_exception.dart';
import 'package:tutor_finder/features/auth/presentation/auth_provider.dart';
import 'package:tutor_finder/features/bookings/data/firestore_booking_repository.dart';
import 'package:tutor_finder/features/bookings/data/in_memory_booking_repository.dart';
import 'package:tutor_finder/features/bookings/domain/booking.dart';
import 'package:tutor_finder/features/bookings/domain/booking_repository.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  if (Firebase.apps.isNotEmpty) {
    return FirestoreBookingRepository();
  }
  final repo = InMemoryBookingRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

class BookingsNotifier extends AsyncNotifier<List<Booking>> {
  @override
  Future<List<Booking>> build() {
    final repo = ref.watch(bookingRepositoryProvider);
    if (repo is InMemoryBookingRepository) {
      return repo.getBookings();
    }

    final user = ref.watch(authProvider);
    if (user == null) {
      return Future.value(const <Booking>[]);
    }

    final completer = Completer<List<Booking>>();
    final subscription = repo
        .watchBookingsForUser(userId: user.id, role: user.role)
        .listen(
          (bookings) {
            if (!completer.isCompleted) {
              completer.complete(bookings);
            } else if (ref.mounted) {
              state = AsyncData(bookings);
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!completer.isCompleted) {
              completer.completeError(error, stackTrace);
            } else if (ref.mounted) {
              state = AsyncError(error, stackTrace);
            }
          },
        );
    ref.onDispose(subscription.cancel);
    return completer.future;
  }

  Future<void> createBooking({
    required String requestedById,
    required String studentName,
    required String tutorId,
    required String subjectId,
    required DateTime start,
    int durationMinutes = 60,
  }) async {
    final repo = ref.read(bookingRepositoryProvider);
    await repo.createBooking(
      requestedById: requestedById,
      studentName: studentName,
      tutorId: tutorId,
      subjectId: subjectId,
      start: start,
      durationMinutes: durationMinutes,
    );
    if (repo is InMemoryBookingRepository && ref.mounted) {
      state = AsyncData(await repo.getBookings());
    }
  }

  Future<void> updateStatus({
    required String bookingId,
    required BookingStatus status,
  }) async {
    final repo = ref.read(bookingRepositoryProvider);
    await repo.updateStatus(bookingId: bookingId, status: status);
    if (repo is InMemoryBookingRepository && ref.mounted) {
      state = AsyncData(await repo.getBookings());
    }
  }
}

final bookingsProvider = AsyncNotifierProvider<BookingsNotifier, List<Booking>>(
  BookingsNotifier.new,
);

@immutable
class BookSessionSelection {
  const BookSessionSelection({
    this.subjectId,
    this.timeSlot,
    this.isSubmitting = false,
    this.submitError,
  });

  final String? subjectId;
  final String? timeSlot;
  final bool isSubmitting;
  final String? submitError;

  BookSessionSelection copyWith({
    String? subjectId,
    String? timeSlot,
    bool? isSubmitting,
    String? submitError,
    bool clearError = false,
  }) {
    return BookSessionSelection(
      subjectId: subjectId ?? this.subjectId,
      timeSlot: timeSlot ?? this.timeSlot,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submitError: clearError ? null : (submitError ?? this.submitError),
    );
  }
}

class BookSessionSelectionNotifier extends Notifier<BookSessionSelection> {
  @override
  BookSessionSelection build() => const BookSessionSelection();

  void selectSubject(String subjectId) {
    state = state.copyWith(subjectId: subjectId, clearError: true);
  }

  void selectTimeSlot(String timeSlot) {
    state = state.copyWith(timeSlot: timeSlot, clearError: true);
  }

  Future<bool> submitBooking({
    required String requestedById,
    required String studentName,
    required String tutorId,
    required String subjectId,
    required DateTime start,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      await ref
          .read(bookingsProvider.notifier)
          .createBooking(
            requestedById: requestedById,
            studentName: studentName,
            tutorId: tutorId,
            subjectId: subjectId,
            start: start,
          );
      if (ref.mounted) {
        state = const BookSessionSelection();
      }
      return true;
    } on AppException catch (e) {
      if (ref.mounted) {
        state = state.copyWith(isSubmitting: false, submitError: e.message);
      }
      return false;
    } catch (_) {
      if (ref.mounted) {
        state = state.copyWith(
          isSubmitting: false,
          submitError: 'Could not send booking request. Please try again.',
        );
      }
      return false;
    }
  }

  void reset() {
    state = const BookSessionSelection();
  }
}

final bookSessionSelectionProvider =
    NotifierProvider<BookSessionSelectionNotifier, BookSessionSelection>(
      BookSessionSelectionNotifier.new,
    );
