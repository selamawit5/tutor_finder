import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tutor_finder/core/errors/app_exception.dart';
import 'package:tutor_finder/features/reviews/domain/review.dart';
import 'package:tutor_finder/features/reviews/domain/review_repository.dart';

/// Cloud Firestore implementation of [ReviewRepository].
///
/// Reviews are stored in `reviews/{bookingId}` so each finished booking can be
/// reviewed at most once, and tutor `ratingAverage` / `ratingCount` on
/// `tutorProfiles/{tutorId}` are updated atomically in the same transaction.
class FirestoreReviewRepository implements ReviewRepository {
  FirestoreReviewRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _reviews =>
      _firestore.collection('reviews');

  CollectionReference<Map<String, dynamic>> get _tutorProfiles =>
      _firestore.collection('tutorProfiles');

  @override
  Stream<List<Review>> watchReviewsForTutor(String tutorId) {
    return _reviews
        .where('tutorId', isEqualTo: tutorId)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs.map(_fromDoc).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return List<Review>.unmodifiable(list);
        })
        .handleError((Object error, StackTrace stackTrace) {
          if (error is FirebaseException) {
            Error.throwWithStackTrace(
              StorageException(
                error.message ?? 'Could not load reviews.',
                cause: error,
              ),
              stackTrace,
            );
          }
          Error.throwWithStackTrace(error, stackTrace);
        });
  }

  @override
  Future<List<Review>> getReviewsForTutor(String tutorId) async {
    try {
      final snapshot = await _reviews
          .where('tutorId', isEqualTo: tutorId)
          .get();
      final list = snapshot.docs.map(_fromDoc).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return List<Review>.unmodifiable(list);
    } on FirebaseException catch (e) {
      throw StorageException(e.message ?? 'Could not load reviews.', cause: e);
    }
  }

  @override
  Future<Review> addReview(Review review) async {
    if (review.rating < 1 || review.rating > 5) {
      throw ArgumentError.value(review.rating, 'rating', 'must be 1 to 5');
    }

    try {
      await _firestore.runTransaction((transaction) async {
        final reviewRef = _reviews.doc(review.bookingId);
        final existingReview = await transaction.get(reviewRef);
        if (existingReview.exists) {
          throw DuplicateReviewException(review.bookingId);
        }

        // Firestore transactions require all reads before any writes.
        final tutorRef = _tutorProfiles.doc(review.tutorId);
        final tutorSnapshot = await transaction.get(tutorRef);

        transaction.set(reviewRef, _toMap(review));

        if (tutorSnapshot.exists) {
          final tutorData = tutorSnapshot.data() ?? <String, dynamic>{};
          final currentCount = (tutorData['ratingCount'] as num?)?.toInt() ?? 0;
          final currentAverage =
              (tutorData['ratingAverage'] as num?)?.toDouble() ?? 0.0;

          final newCount = currentCount + 1;
          final newAverage =
              ((currentAverage * currentCount) + review.rating) / newCount;

          transaction.update(tutorRef, {
            'ratingAverage': newAverage,
            'ratingCount': newCount,
          });
        }
      });

      return review;
    } on FirebaseException catch (e) {
      throw StorageException(
        e.message ?? 'Could not save your review.',
        cause: e,
      );
    }
  }

  @override
  Future<void> deleteReview(String reviewId) async {
    try {
      DocumentReference<Map<String, dynamic>>? targetRef;
      final directDoc = await _reviews.doc(reviewId).get();
      if (directDoc.exists) {
        targetRef = directDoc.reference;
      } else {
        final query = await _reviews
            .where('id', isEqualTo: reviewId)
            .limit(1)
            .get();
        if (query.docs.isNotEmpty) {
          targetRef = query.docs.first.reference;
        }
      }

      if (targetRef == null) {
        return;
      }

      final refToDelete = targetRef;
      await _firestore.runTransaction((transaction) async {
        final reviewSnap = await transaction.get(refToDelete);
        if (!reviewSnap.exists) {
          return;
        }

        final review = _fromDoc(reviewSnap);
        final tutorRef = _tutorProfiles.doc(review.tutorId);
        final tutorSnap = await transaction.get(tutorRef);

        transaction.delete(refToDelete);

        if (tutorSnap.exists) {
          final tutorData = tutorSnap.data() ?? <String, dynamic>{};
          final currentCount = (tutorData['ratingCount'] as num?)?.toInt() ?? 0;
          final currentAverage =
              (tutorData['ratingAverage'] as num?)?.toDouble() ?? 0.0;

          if (currentCount > 0) {
            final newCount = currentCount - 1;
            final newAverage = newCount == 0
                ? 0.0
                : ((currentAverage * currentCount) - review.rating) / newCount;
            transaction.update(tutorRef, {
              'ratingAverage': newAverage,
              'ratingCount': newCount,
            });
          }
        }
      });
    } on FirebaseException catch (e) {
      throw StorageException(e.message ?? 'Could not delete review.', cause: e);
    }
  }

  static Map<String, dynamic> _toMap(Review review) {
    return {
      'id': review.id,
      'bookingId': review.bookingId,
      'reviewerId': review.reviewerId,
      'reviewerName': review.reviewerName,
      'tutorId': review.tutorId,
      'rating': review.rating,
      'comment': review.comment,
      'createdAt': Timestamp.fromDate(review.createdAt),
    };
  }

  static Review _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return Review(
      id: (data['id'] as String?) ?? doc.id,
      bookingId: data['bookingId'] as String? ?? doc.id,
      reviewerId: data['reviewerId'] as String? ?? '',
      reviewerName: data['reviewerName'] as String? ?? '',
      tutorId: data['tutorId'] as String? ?? '',
      rating: (data['rating'] as num?)?.toInt() ?? 5,
      comment: data['comment'] as String? ?? '',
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
}
