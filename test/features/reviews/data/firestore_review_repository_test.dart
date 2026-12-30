import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tutor_finder/core/errors/app_exception.dart';
import 'package:tutor_finder/features/reviews/data/firestore_review_repository.dart';
import 'package:tutor_finder/features/reviews/domain/review.dart';
import 'package:tutor_finder/features/reviews/domain/review_repository.dart';

class _MockFirestore extends Mock implements FirebaseFirestore {}

// ignore: subtype_of_sealed_class
class _MockCollectionRef extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class _MockQuery extends Mock implements Query<Map<String, dynamic>> {}

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreReviewRepository repository;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    repository = FirestoreReviewRepository(firestore: firestore);

    await firestore.collection('tutorProfiles').doc('tutor-1').set({
      'userId': 'tutor-1',
      'name': 'Abebe Kebede',
      'ratingAverage': 4.0,
      'ratingCount': 1,
    });
  });

  Review makeReview({
    String id = 'rev-1',
    String bookingId = 'booking-1',
    String tutorId = 'tutor-1',
    int rating = 5,
    DateTime? createdAt,
  }) {
    return Review(
      id: id,
      bookingId: bookingId,
      reviewerId: 'student-1',
      reviewerName: 'Semhal Dawit',
      tutorId: tutorId,
      rating: rating,
      comment: 'Very clear explanation!',
      createdAt: createdAt ?? DateTime(2026, 12, 22, 12, 0),
    );
  }

  group('FirestoreReviewRepository', () {
    test('addReview stores review and updates tutor rating across multiple reviews', () async {
      await repository.addReview(
        makeReview(id: 'r1', bookingId: 'b1', rating: 5),
      );
      await repository.addReview(
        makeReview(id: 'r2', bookingId: 'b2', rating: 3),
      );

      final tutorDoc = await firestore
          .collection('tutorProfiles')
          .doc('tutor-1')
          .get();
      expect(tutorDoc.data()?['ratingCount'], 3);
      expect(tutorDoc.data()?['ratingAverage'], 4.0);

      final reviews = await repository.getReviewsForTutor('tutor-1');
      expect(reviews, hasLength(2));
    });

    test(
      'addReview succeeds even when tutorProfile doc does not exist yet',
      () async {
        await repository.addReview(
          makeReview(
            id: 'r1',
            bookingId: 'b-new',
            tutorId: 'tutor-missing',
            rating: 4,
          ),
        );

        final reviews = await repository.getReviewsForTutor('tutor-missing');
        expect(reviews, hasLength(1));
        expect(reviews.first.rating, 4);
      },
    );

    test(
      'addReview throws DuplicateReviewException for same bookingId',
      () async {
        await repository.addReview(makeReview(bookingId: 'booking-1'));

        await expectLater(
          repository.addReview(makeReview(id: 'rev-2', bookingId: 'booking-1')),
          throwsA(isA<DuplicateReviewException>()),
        );
      },
    );

    test('addReview throws ArgumentError when rating is out of 1..5', () async {
      await expectLater(
        repository.addReview(makeReview(rating: 0)),
        throwsArgumentError,
      );
      await expectLater(
        repository.addReview(makeReview(rating: 6)),
        throwsArgumentError,
      );
    });

    test('watchReviewsForTutor emits live updates and deleteReview reverts tutor rating', () async {
      final expectations = expectLater(
        repository.watchReviewsForTutor('tutor-1'),
        emitsInOrder([
          isEmpty,
          predicate<List<Review>>(
            (list) => list.map((r) => r.id).join(',') == 'rev-old',
          ),
          predicate<List<Review>>(
            (list) => list.map((r) => r.id).join(',') == 'rev-new,rev-old',
          ),
          predicate<List<Review>>(
            (list) => list.map((r) => r.id).join(',') == 'rev-new',
          ),
        ]),
      );

      await repository.addReview(
        makeReview(
          id: 'rev-old',
          bookingId: 'booking-1',
          rating: 5,
          createdAt: DateTime(2026, 12, 20),
        ),
      );
      await repository.addReview(
        makeReview(
          id: 'rev-new',
          bookingId: 'booking-2',
          rating: 3,
          createdAt: DateTime(2026, 12, 22),
        ),
      );
      await repository.deleteReview('rev-old');

      await expectations;

      // Tutor started at (4.0, count 1); after adding 5 & 3 then removing 5 -> (3.5, count 2).
      final tutorDoc = await firestore
          .collection('tutorProfiles')
          .doc('tutor-1')
          .get();
      expect(tutorDoc.data()?['ratingCount'], 2);
      expect(tutorDoc.data()?['ratingAverage'], 3.5);
    });

    test('deleteReview is a no-op when review does not exist', () async {
      await repository.deleteReview('does-not-exist');
      final tutorDoc = await firestore
          .collection('tutorProfiles')
          .doc('tutor-1')
          .get();
      expect(tutorDoc.data()?['ratingCount'], 1);
    });

    test('maps FirebaseException into StorageException', () async {
      final mockFirestore = _MockFirestore();
      final mockCollection = _MockCollectionRef();
      when(() => mockFirestore.collection('reviews'))
          .thenReturn(mockCollection);
      when(() => mockCollection.where('tutorId', isEqualTo: 't1')).thenThrow(
        FirebaseException(plugin: 'cloud_firestore', message: 'unavailable'),
      );

      final failingRepo = FirestoreReviewRepository(firestore: mockFirestore);
      await expectLater(
        failingRepo.getReviewsForTutor('t1'),
        throwsA(isA<StorageException>()),
      );
    });

    test('watchReviewsForTutor maps stream FirebaseException into StorageException', () async {
      final mockFirestore = _MockFirestore();
      final mockCollection = _MockCollectionRef();
      final mockQuery = _MockQuery();

      final controller =
          StreamController<QuerySnapshot<Map<String, dynamic>>>();

      when(() => mockFirestore.collection('reviews'))
          .thenReturn(mockCollection);

      when(() => mockCollection.where('tutorId', isEqualTo: 't1'))
          .thenReturn(mockQuery);
      when(() => mockQuery.snapshots()).thenAnswer((_) => controller.stream);

      final failingRepo = FirestoreReviewRepository(firestore: mockFirestore);

      final expectation = expectLater(
        failingRepo.watchReviewsForTutor('t1'),
        emitsError(isA<StorageException>()),
      );

      controller.addError(
        FirebaseException(plugin: 'cloud_firestore', message: 'unavailable'),
      );

      await expectation;
      await controller.close();
    });
  });
}
