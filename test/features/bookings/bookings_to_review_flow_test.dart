import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tutor_finder/core/data/fake_seed_data.dart';
import 'package:tutor_finder/core/errors/app_exception.dart';
import 'package:tutor_finder/features/auth/domain/app_user.dart';
import 'package:tutor_finder/features/auth/presentation/auth_provider.dart';
import 'package:tutor_finder/features/bookings/data/firestore_booking_repository.dart';
import 'package:tutor_finder/features/bookings/domain/booking.dart';
import 'package:tutor_finder/features/bookings/domain/booking_repository.dart';
import 'package:tutor_finder/features/bookings/presentation/book_session_screen.dart';
import 'package:tutor_finder/features/bookings/presentation/bookings_provider.dart';
import 'package:tutor_finder/features/bookings/presentation/my_bookings_screen.dart';
import 'package:tutor_finder/features/reviews/data/firestore_review_repository.dart';
import 'package:tutor_finder/features/reviews/presentation/leave_review_screen.dart';
import 'package:tutor_finder/features/reviews/presentation/reviews_provider.dart';
import 'package:tutor_finder/features/tutors/data/firestore_tutor_repository.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/domain/subject_repository.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_profile.dart';
import 'package:tutor_finder/features/tutors/presentation/subject_providers.dart';
import 'package:tutor_finder/features/tutors/presentation/tutors_provider.dart';

class _FakeSubjectRepository implements SubjectRepository {
  @override
  Future<List<Subject>> getSubjects({
    SubjectType? type,
    String? gradeLevel,
  }) async => seedSubjects;
}

class _ErrorBookingRepository implements BookingRepository {
  var _shouldFail = true;

  @override
  Stream<List<Booking>> watchBookingsForUser({
    required String userId,
    required UserRole role,
  }) async* {
    if (_shouldFail) {
      throw const StorageException('Firestore temporarily unavailable.');
    }
    yield const <Booking>[];
  }

  @override
  Future<List<Booking>> getBookings() async => const <Booking>[];

  @override
  Future<Booking> createBooking({
    required String requestedById,
    required String studentName,
    required String tutorId,
    required String subjectId,
    required DateTime start,
    required int durationMinutes,
  }) {
    throw const StorageException('Could not send booking request.');
  }

  @override
  Future<Booking> updateStatus({
    required String bookingId,
    required BookingStatus status,
  }) {
    throw const StorageException('Could not update booking status.');
  }

  void recover() => _shouldFail = false;
}

void main() {
  testWidgets(
    'End-to-end flow: book session -> tutor accept & complete -> leave review',
    (tester) async {
      final firestore = FakeFirebaseFirestore();
      final tutorRepo = FirestoreTutorRepository(firestore: firestore);
      await tutorRepo.upsertTutorProfile(
        const TutorProfile(
          userId: 't1',
          name: 'Abebe Kebede',
          bio: 'Physics & Math tutor',
          educationStatus: EducationStatus.graduated,
          school: 'Addis Ababa University',
          fieldOfStudy: 'Physics',
          subjectIds: ['s1'],
          pricePerHour: 250,
          availability: ['Mon 16:00'],
          ratingAverage: 4.0,
          ratingCount: 1,
        ),
      );

      final bookingRepo = FirestoreBookingRepository(firestore: firestore);
      final reviewRepo = FirestoreReviewRepository(firestore: firestore);

      final router = GoRouter(
        initialLocation: '/tutors/t1/book',
        routes: [
          GoRoute(
            path: '/tutors/:tutorId/book',
            builder: (_, state) =>
                BookSessionScreen(tutorId: state.pathParameters['tutorId']!),
          ),
          GoRoute(
            path: '/bookings',
            builder: (_, _) => const MyBookingsScreen(),
          ),
          GoRoute(
            path: '/bookings/:bookingId/review',
            builder: (_, state) => LeaveReviewScreen(
              bookingId: state.pathParameters['bookingId']!,
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tutorRepositoryProvider.overrideWithValue(tutorRepo),
            subjectRepositoryProvider.overrideWithValue(
              _FakeSubjectRepository(),
            ),
            bookingRepositoryProvider.overrideWithValue(bookingRepo),
            reviewRepositoryProvider.overrideWithValue(reviewRepo),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Student books a session with Abebe Kebede (t1).
      final sendButton = find.text('Send Booking Request');
      await tester.ensureVisible(sendButton);
      await tester.tap(sendButton);
      await tester.pumpAndSettle();

      expect(find.text('My Bookings'), findsOneWidget);
      expect(find.text('Tutor: Abebe Kebede'), findsOneWidget);
      expect(find.text('PENDING'), findsOneWidget);

      // 2. Switch to Tutor (t1), accept, and mark completed.
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MyBookingsScreen)),
      );
      await container.read(authProvider.notifier).switchDemoUser(seedUsers[2]);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tutor Requests'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();
      expect(find.text('ACCEPTED'), findsOneWidget);

      await tester.tap(find.text('Mark Completed'));
      await tester.pumpAndSettle();
      expect(find.text('COMPLETED'), findsOneWidget);

      // 3. Switch back to Student (u1) and leave a 5-star review.
      await container.read(authProvider.notifier).switchDemoUser(seedUsers[0]);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Student / Parent'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Leave a Review'));
      await tester.pumpAndSettle();

      expect(find.text('Leave a Review'), findsOneWidget);
      await tester.tap(find.byTooltip('5 stars'));
      await tester.pump();
      await tester.enterText(
        find.widgetWithText(TextField, 'Write a short review'),
        'Great physics session!',
      );
      await tester.tap(find.text('Submit Review'));
      await tester.pumpAndSettle();

      final savedReviews = await reviewRepo.getReviewsForTutor('t1');
      expect(savedReviews, hasLength(1));
      expect(savedReviews.first.rating, 5);
      expect(savedReviews.first.comment, 'Great physics session!');

      final tutor = await tutorRepo.getTutorById('t1');
      expect(tutor?.ratingCount, 2);
      expect(tutor?.ratingAverage, 4.5);
    },
  );

  testWidgets(
    'MyBookingsScreen shows friendly error + Retry and recovers to empty state',
    (tester) async {
      final failingRepo = _ErrorBookingRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            subjectRepositoryProvider.overrideWithValue(
              _FakeSubjectRepository(),
            ),
            bookingRepositoryProvider.overrideWithValue(failingRepo),
          ],
          child: const MaterialApp(home: MyBookingsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Firestore temporarily unavailable.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      failingRepo.recover();
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(
        find.text('No bookings requested by ${seedUsers.first.name} yet.'),
        findsOneWidget,
      );
    },
  );
}
