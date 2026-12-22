import 'package:tutor_finder/features/auth/domain/app_user.dart';
import 'package:tutor_finder/features/bookings/domain/booking.dart';

abstract class BookingRepository {
  Stream<List<Booking>> watchBookingsForUser({
    required String userId,
    required UserRole role,
  });

  Future<List<Booking>> getBookings();

  Future<Booking> createBooking({
    required String requestedById,
    required String studentName,
    required String tutorId,
    required String subjectId,
    required DateTime start,
    required int durationMinutes,
  });

  Future<Booking> updateStatus({
    required String bookingId,
    required BookingStatus status,
  });
}
