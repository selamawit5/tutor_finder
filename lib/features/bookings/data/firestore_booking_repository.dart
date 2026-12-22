import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tutor_finder/core/errors/app_exception.dart';
import 'package:tutor_finder/features/auth/domain/app_user.dart';
import 'package:tutor_finder/features/bookings/domain/booking.dart';
import 'package:tutor_finder/features/bookings/domain/booking_repository.dart';

/// Cloud Firestore implementation of [BookingRepository] backed by the
/// `bookings` collection.
///
/// Firestore errors are mapped to [StorageException] so the UI never displays
/// raw platform exceptions.
class FirestoreBookingRepository implements BookingRepository {
  FirestoreBookingRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _firestore.collection('bookings');

  @override
  Stream<List<Booking>> watchBookingsForUser({
    required String userId,
    required UserRole role,
  }) {
    final field = role == UserRole.tutor ? 'tutorId' : 'requestedById';

    return _bookings
        .where(field, isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs.map(_fromDoc).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return List<Booking>.unmodifiable(list);
        })
        .handleError((Object error, StackTrace stackTrace) {
          if (error is FirebaseException) {
            Error.throwWithStackTrace(
              StorageException(
                error.message ?? 'Could not load bookings.',
                cause: error,
              ),
              stackTrace,
            );
          }
          Error.throwWithStackTrace(error, stackTrace);
        });
  }

  @override
  Future<List<Booking>> getBookings() async {
    try {
      final snapshot = await _bookings.get();
      final list = snapshot.docs.map(_fromDoc).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return List<Booking>.unmodifiable(list);
    } on FirebaseException catch (e) {
      throw StorageException(e.message ?? 'Could not load bookings.', cause: e);
    }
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
    try {
      final docRef = _bookings.doc();
      final booking = Booking(
        id: docRef.id,
        requestedById: requestedById,
        studentName: studentName,
        tutorId: tutorId,
        subjectId: subjectId,
        start: start,
        durationMinutes: durationMinutes,
        status: BookingStatus.pending,
        createdAt: DateTime.now(),
      );

      await docRef.set(_toMap(booking));
      return booking;
    } on FirebaseException catch (e) {
      throw StorageException(
        e.message ?? 'Could not create booking request.',
        cause: e,
      );
    }
  }

  @override
  Future<Booking> updateStatus({
    required String bookingId,
    required BookingStatus status,
  }) async {
    try {
      final docRef = _bookings.doc(bookingId);
      final snapshot = await docRef.get();
      if (!snapshot.exists) {
        throw StateError('Booking not found: $bookingId');
      }

      await docRef.update({'status': status.name});
      return _fromDoc(snapshot).copyWith(status: status);
    } on FirebaseException catch (e) {
      throw StorageException(
        e.message ?? 'Could not update booking status.',
        cause: e,
      );
    }
  }

  static Map<String, dynamic> _toMap(Booking booking) {
    return {
      'id': booking.id,
      'requestedById': booking.requestedById,
      'studentName': booking.studentName,
      'tutorId': booking.tutorId,
      'subjectId': booking.subjectId,
      'start': Timestamp.fromDate(booking.start),
      'durationMinutes': booking.durationMinutes,
      'status': booking.status.name,
      'createdAt': Timestamp.fromDate(booking.createdAt),
    };
  }

  static Booking _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return Booking(
      id: (data['id'] as String?) ?? doc.id,
      requestedById: data['requestedById'] as String? ?? '',
      studentName: data['studentName'] as String? ?? '',
      tutorId: data['tutorId'] as String? ?? '',
      subjectId: data['subjectId'] as String? ?? '',
      start: _parseDateTime(data['start']),
      durationMinutes: (data['durationMinutes'] as num?)?.toInt() ?? 60,
      status: _parseStatus(data['status'] as String?),
      createdAt: _parseDateTime(data['createdAt']),
    );
  }

  static DateTime _parseDateTime(Object? raw) {
    if (raw is Timestamp) {
      return raw.toDate();
    }
    if (raw is String) {
      return DateTime.tryParse(raw) ?? DateTime.fromMillisecondsSinceEpoch(0);
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  static BookingStatus _parseStatus(String? raw) {
    return BookingStatus.values.firstWhere(
      (status) => status.name == raw,
      orElse: () => BookingStatus.pending,
    );
  }
}
