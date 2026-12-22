import 'dart:async';

import 'package:tutor_finder/core/data/fake_seed_data.dart';
import 'package:tutor_finder/features/auth/domain/app_user.dart';
import 'package:tutor_finder/features/bookings/domain/booking.dart';
import 'package:tutor_finder/features/bookings/domain/booking_repository.dart';

class InMemoryBookingRepository implements BookingRepository {
  final List<Booking> _bookings = List<Booking>.from(seedBookings);
  final StreamController<void> _changes = StreamController<void>.broadcast();

  List<Booking> _filterForUser(String userId, UserRole role) {
    final filtered = _bookings.where((booking) {
      if (role == UserRole.tutor) {
        return booking.tutorId == userId;
      }
      return booking.requestedById == userId;
    }).toList();
    return List<Booking>.unmodifiable(filtered);
  }

  @override
  Stream<List<Booking>> watchBookingsForUser({
    required String userId,
    required UserRole role,
  }) => Stream.multi((controller) {
    controller.add(_filterForUser(userId, role));
    final sub = _changes.stream.listen(
      (_) => controller.add(_filterForUser(userId, role)),
      onError: controller.addError,
      onDone: controller.close,
    );
    controller.onCancel = sub.cancel;
  });

  @override
  Future<List<Booking>> getBookings() async {
    return List<Booking>.unmodifiable(_bookings);
  }

  @override
  Future<Booking> createBooking({
    required String requestedById,
    required String studentName,
    required String tutorId,
    required String subjectId,
    required DateTime start,
    required int durationMinutes,
  }) async {
    final newBooking = Booking(
      id: 'b${_bookings.length + 1}',
      requestedById: requestedById,
      studentName: studentName,
      tutorId: tutorId,
      subjectId: subjectId,
      start: start,
      durationMinutes: durationMinutes,
      status: BookingStatus.pending,
      createdAt: DateTime.now(),
    );
    _bookings.insert(0, newBooking);
    _notifyChanges();
    return newBooking;
  }

  @override
  Future<Booking> updateStatus({
    required String bookingId,
    required BookingStatus status,
  }) async {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index == -1) {
      throw StateError('Booking not found: $bookingId');
    }
    final updated = _bookings[index].copyWith(status: status);
    _bookings[index] = updated;
    _notifyChanges();
    return updated;
  }

  void _notifyChanges() {
    if (!_changes.isClosed) {
      _changes.add(null);
    }
  }

  Future<void> dispose() => _changes.close();
}
