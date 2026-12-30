import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tutor_finder/core/errors/app_exception.dart';
import 'package:tutor_finder/features/auth/domain/app_user.dart';
import 'package:tutor_finder/features/bookings/data/firestore_booking_repository.dart';
import 'package:tutor_finder/features/bookings/domain/booking.dart';

class _MockFirestore extends Mock implements FirebaseFirestore {}

// ignore: subtype_of_sealed_class
class _MockDocumentReference extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class _MockCollectionRef extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreBookingRepository repository;
  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
  });
  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = FirestoreBookingRepository(firestore: firestore);
  });

  group('FirestoreBookingRepository', () {
    test('createBooking stores pending booking and getBookings returns newest first', () async {
      final first = await repository.createBooking(
        requestedById: 'student-1',
        studentName: 'Semhal Dawit',
        tutorId: 'tutor-1',
        subjectId: 'subj-physics',
        start: DateTime(2026, 12, 24, 15, 0),
        durationMinutes: 60,
      );
      await Future<void>.delayed(const Duration(milliseconds: 2));
      final second = await repository.createBooking(
        requestedById: 'student-2',
        studentName: 'Abel Tesfaye',
        tutorId: 'tutor-2',
        subjectId: 'subj-math',
        start: DateTime(2026, 12, 25, 10, 0),
        durationMinutes: 90,
      );

      expect(first.status, BookingStatus.pending);
      final stored = await repository.getBookings();
      expect(stored.map((b) => b.id).toList(), [second.id, first.id]);
    });

    test(
      'updateStatus updates status and throws StateError when missing',
      () async {
        final created = await repository.createBooking(
          requestedById: 'student-1',
          studentName: 'Semhal Dawit',
          tutorId: 'tutor-1',
          subjectId: 'subj-physics',
          start: DateTime(2026, 12, 24, 15, 0),
          durationMinutes: 60,
        );

        final accepted = await repository.updateStatus(
          bookingId: created.id,
          status: BookingStatus.accepted,
        );
        expect(accepted.status, BookingStatus.accepted);

        await expectLater(
          repository.updateStatus(
            bookingId: 'missing-id',
            status: BookingStatus.declined,
          ),
          throwsStateError,
        );
      },
    );

    test(
      'watchBookingsForUser filters by role and emits live updates',
      () async {
        final studentExpectation = expectLater(
          repository.watchBookingsForUser(
            userId: 'student-1',
            role: UserRole.student,
          ),
          emitsInOrder([
            isEmpty,
            predicate<List<Booking>>(
              (list) =>
                  list.length == 1 &&
                  list.first.status == BookingStatus.pending,
            ),
            predicate<List<Booking>>(
              (list) =>
                  list.length == 1 &&
                  list.first.status == BookingStatus.accepted,
            ),
          ]),
        );

        final created = await repository.createBooking(
          requestedById: 'student-1',
          studentName: 'Semhal Dawit',
          tutorId: 'tutor-1',
          subjectId: 'subj-physics',
          start: DateTime(2026, 12, 24, 15, 0),
          durationMinutes: 60,
        );
        await repository.updateStatus(
          bookingId: created.id,
          status: BookingStatus.accepted,
        );

        await studentExpectation;

        final parentBookings = await repository
            .watchBookingsForUser(userId: 'student-1', role: UserRole.parent)
            .first;
        final tutorBookings = await repository
            .watchBookingsForUser(userId: 'tutor-1', role: UserRole.tutor)
            .first;

        expect(parentBookings, hasLength(1));
        expect(tutorBookings, hasLength(1));
      },
    );

    test('decodes legacy ISO date strings and unknown status safely', () async {
      await firestore.collection('bookings').doc('legacy-1').set({
        'requestedById': 'student-1',
        'studentName': 'Legacy Student',
        'tutorId': 'tutor-1',
        'subjectId': 'subj-1',
        'start': '2026-12-26T14:30:00.000',
        'durationMinutes': 45,
        'status': 'unknown-status',
        'createdAt': '2026-12-20T09:00:00.000',
      });

      final all = await repository.getBookings();
      expect(all, hasLength(1));
      expect(all.first.id, 'legacy-1');
      expect(all.first.status, BookingStatus.pending);
      expect(all.first.start, DateTime(2026, 12, 26, 14, 30));
    });

    test('maps FirebaseException into StorageException', () async {
      final mockFirestore = _MockFirestore();
      final mockCollection = _MockCollectionRef();
      when(() => mockFirestore.collection('bookings'))
          .thenReturn(mockCollection);
      when(() => mockCollection.get()).thenThrow(
        FirebaseException(
          plugin: 'cloud_firestore',
          message: 'permission-denied',
        ),
      );

      final failingRepo = FirestoreBookingRepository(firestore: mockFirestore);
      await expectLater(
        failingRepo.getBookings(),
        throwsA(isA<StorageException>()),
      );
    });
    test(
      'maps FirebaseException when creating a booking into StorageException',
      () async {
        final mockFirestore = _MockFirestore();
        final mockCollection = _MockCollectionRef();
        final mockDocument = _MockDocumentReference();

        when(() => mockFirestore.collection('bookings'))
            .thenReturn(mockCollection);
        when(() => mockCollection.doc()).thenReturn(mockDocument);
        when(() => mockDocument.id).thenReturn('booking-1');

        when(() => mockDocument.set(any<Map<String, dynamic>>())).thenThrow(
          FirebaseException(
            plugin: 'cloud_firestore',
            message: 'permission-denied',
          ),
        );

        final failingRepo = FirestoreBookingRepository(
          firestore: mockFirestore,
        );

        await expectLater(
          failingRepo.createBooking(
            requestedById: 'student-1',
            studentName: 'Test Student',
            tutorId: 'tutor-1',
            subjectId: 'subject-1',
            start: DateTime(2026, 12, 30, 10),
            durationMinutes: 60,
          ),
          throwsA(isA<StorageException>()),
        );
      },
    );
  });
}
