import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_finder/features/auth/data/in_memory_auth_repository.dart';
import 'package:tutor_finder/features/auth/domain/app_user.dart';
import 'package:tutor_finder/features/bookings/data/in_memory_booking_repository.dart';
import 'package:tutor_finder/features/bookings/domain/booking.dart';
import 'package:tutor_finder/features/reviews/data/in_memory_review_repository.dart';
import 'package:tutor_finder/features/reviews/domain/review.dart';
import 'package:tutor_finder/features/tutors/data/in_memory_tutor_repository.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_profile.dart';

void main() {
  group('InMemoryAuthRepository.watchAuthState', () {
    test(
      'emits initial user, null on signOut, and user on signUp/signIn',
      () async {
        final repo = InMemoryAuthRepository();
        addTearDown(repo.dispose);

        final initialUser = repo.getCurrentUser();
        expect(initialUser, isNotNull);

        final expectations = expectLater(
          repo.watchAuthState(),
          emitsInOrder([
            initialUser,
            isNull,
            predicate<AppUser?>((u) => u?.email == 'new.student@example.com'),
            isNull,
            predicate<AppUser?>((u) => u?.email == 'new.student@example.com'),
          ]),
        );

        await repo.signOut();
        await repo.signUp(
          name: 'New Student',
          email: 'new.student@example.com',
          role: UserRole.student,
        );
        await repo.signOut();
        await repo.signIn(email: 'new.student@example.com');

        await expectations;
      },
    );
  });

  group('InMemoryTutorRepository.upsertTutorProfile & watchTutors', () {
    TutorProfile makeTutor(String id, {double price = 200}) {
      return TutorProfile(
        userId: id,
        name: 'Tutor $id',
        bio: 'Experienced tutor',
        educationStatus: EducationStatus.graduated,
        school: 'AAU',
        fieldOfStudy: 'Physics',
        subjectIds: const ['s1'],
        pricePerHour: price,
        availability: const ['Mon 16:00'],
        ratingAverage: 4.8,
        ratingCount: 5,
      );
    }

    test(
      'upsertTutorProfile inserts when missing and updates when existing',
      () async {
        final existing = makeTutor('t1', price: 200);
        final repo = InMemoryTutorRepository(
          tutors: [existing],
          subjects: const [],
        );
        addTearDown(repo.dispose);

        final inserted = makeTutor('t2', price: 300);
        final updated = existing.copyWith(pricePerHour: 250);

        final expectations = expectLater(
          repo.watchTutors(),
          emitsInOrder([
            [existing],
            [existing, inserted],
            [updated, inserted],
          ]),
        );

        await repo.upsertTutorProfile(inserted);
        await repo.upsertTutorProfile(updated);

        await expectations;
      },
    );
  });

  group('InMemoryBookingRepository.watchBookingsForUser', () {
    test(
      'filters by role and emits on createBooking and updateStatus',
      () async {
        final repo = InMemoryBookingRepository();
        addTearDown(repo.dispose);

        final studentExpectation = expectLater(
          repo.watchBookingsForUser(
            userId: 'stream-student-1',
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

        final created = await repo.createBooking(
          requestedById: 'stream-student-1',
          studentName: 'Semhal Dawit',
          tutorId: 'stream-tutor-1',
          subjectId: 'subj-1',
          start: DateTime(2026, 12, 24, 15, 0),
          durationMinutes: 60,
        );
        await repo.updateStatus(
          bookingId: created.id,
          status: BookingStatus.accepted,
        );

        await studentExpectation;
      },
    );
  });

  group('InMemoryReviewRepository.watchReviewsForTutor', () {
    test(
      'emits initial reviews, updates on addReview and deleteReview',
      () async {
        final r1 = Review(
          id: 'r1',
          bookingId: 'b1',
          reviewerId: 'u1',
          reviewerName: 'Student 1',
          tutorId: 't1',
          rating: 5,
          comment: 'Great!',
          createdAt: DateTime(2026, 12, 20),
        );
        final r2 = Review(
          id: 'r2',
          bookingId: 'b2',
          reviewerId: 'u2',
          reviewerName: 'Student 2',
          tutorId: 't1',
          rating: 4,
          comment: 'Helpful',
          createdAt: DateTime(2026, 12, 21),
        );

        final repo = InMemoryReviewRepository(reviews: [r1]);
        addTearDown(repo.dispose);

        final expectations = expectLater(
          repo.watchReviewsForTutor('t1'),
          emitsInOrder([
            [r1],
            [r2, r1],
            [r2],
          ]),
        );

        await repo.addReview(r2);
        await repo.deleteReview('r1');

        await expectations;
      },
    );
  });
}
