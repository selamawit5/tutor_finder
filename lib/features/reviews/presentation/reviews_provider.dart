import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tutor_finder/core/data/fake_seed_data.dart';
import 'package:tutor_finder/core/errors/app_exception.dart';
import 'package:tutor_finder/features/bookings/domain/booking.dart';
import 'package:tutor_finder/features/bookings/presentation/bookings_provider.dart';
import 'package:tutor_finder/features/reviews/data/firestore_review_repository.dart';
import 'package:tutor_finder/features/reviews/data/in_memory_review_repository.dart';
import 'package:tutor_finder/features/reviews/domain/review.dart';
import 'package:tutor_finder/features/reviews/domain/review_repository.dart';
import 'package:tutor_finder/features/tutors/presentation/tutors_provider.dart';

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  if (Firebase.apps.isNotEmpty) {
    return FirestoreReviewRepository();
  }
  final repo = InMemoryReviewRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

/// Reviews for one tutor, newest first: `ref.watch(reviewsProvider(tutorId))`.
class ReviewsNotifier extends AsyncNotifier<List<Review>> {
  ReviewsNotifier(this.tutorId);

  final String tutorId;

  @override
  Future<List<Review>> build() {
    final repo = ref.watch(reviewRepositoryProvider);
    if (repo is InMemoryReviewRepository) {
      return repo.getReviewsForTutor(tutorId);
    }

    final completer = Completer<List<Review>>();
    final subscription = repo
        .watchReviewsForTutor(tutorId)
        .listen(
          (reviews) {
            if (!completer.isCompleted) {
              completer.complete(reviews);
            } else if (ref.mounted) {
              state = AsyncData(reviews);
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
}

final reviewsProvider =
    AsyncNotifierProvider.family<ReviewsNotifier, List<Review>, String>(
      ReviewsNotifier.new,
    );

/// Reads the booking being reviewed from [bookingsProvider] first, with
/// [seedBookings] fallback when opened directly in isolated tests.
final reviewBookingProvider = Provider.family<Booking?, String>((ref, id) {
  final liveBookings = ref.watch(bookingsProvider).value ?? const <Booking>[];
  for (final booking in liveBookings) {
    if (booking.id == id) {
      return booking;
    }
  }
  for (final booking in seedBookings) {
    if (booking.id == id) {
      return booking;
    }
  }
  return null;
});

// ---------------------------------------------------------------------------
// Leave a Review form
// ---------------------------------------------------------------------------

const reviewCommentMaxLength = 300;

@immutable
class ReviewFormState {
  const ReviewFormState({
    this.rating = 0,
    this.isSubmitting = false,
    this.ratingError,
    this.commentError,
    this.submitError,
    this.savedReview,
  });

  /// 0 means no star chosen yet; otherwise 1–5.
  final int rating;
  final bool isSubmitting;
  final String? ratingError;
  final String? commentError;
  final String? submitError;

  /// Set when the review is stored but the tutor rating update failed.
  final Review? savedReview;

  bool get needsRatingRetry => savedReview != null;
}

class ReviewFormNotifier extends Notifier<ReviewFormState> {
  ReviewFormNotifier(this.bookingId);

  final String bookingId;

  Review? _pendingReview;

  @override
  ReviewFormState build() {
    final repository = ref.read(reviewRepositoryProvider);
    ref.onDispose(() {
      final pending = _pendingReview;
      if (pending != null) {
        repository.deleteReview(pending.id);
      }
    });
    return const ReviewFormState();
  }

  void setRating(int rating) {
    if (state.needsRatingRetry) {
      return;
    }
    state = ReviewFormState(
      rating: rating.clamp(1, 5),
      commentError: state.commentError,
    );
  }

  void clearCommentError() {
    if (state.commentError != null) {
      state = ReviewFormState(
        rating: state.rating,
        ratingError: state.ratingError,
      );
    }
  }

  Future<bool> submit({
    required Booking booking,
    required String comment,
  }) async {
    final repository = ref.read(reviewRepositoryProvider);
    final review = _pendingReview ?? await _saveReview(booking, comment);
    if (review == null || !ref.mounted) {
      return false;
    }

    // FirestoreReviewRepository updates tutor ratings atomically inside
    // addReview's transaction; just refresh providers here.
    if (repository is FirestoreReviewRepository) {
      _pendingReview = null;
      ref.invalidate(tutorsProvider);
      ref.invalidate(reviewsProvider(review.tutorId));
      state = ReviewFormState(rating: review.rating);
      return true;
    }

    state = ReviewFormState(
      rating: review.rating,
      isSubmitting: true,
      savedReview: review,
    );

    try {
      await ref
          .read(tutorsProvider.notifier)
          .recordRating(review.tutorId, review.rating);
    } catch (_) {
      if (ref.mounted) {
        state = ReviewFormState(
          rating: review.rating,
          savedReview: review,
          submitError:
              "Your review was saved, but the tutor's rating could not be "
              'updated. Tap Retry to finish.',
        );
      }
      return false;
    }

    _pendingReview = null;
    if (ref.mounted) {
      ref.invalidate(reviewsProvider(review.tutorId));
      state = ReviewFormState(rating: review.rating);
    }
    return true;
  }

  Future<Review?> _saveReview(Booking booking, String comment) async {
    final text = comment.trim();
    final ratingError = state.rating == 0
        ? 'Please choose a star rating.'
        : null;
    final commentError = text.isEmpty ? 'Please write a short review.' : null;
    if (ratingError != null || commentError != null) {
      state = ReviewFormState(
        rating: state.rating,
        ratingError: ratingError,
        commentError: commentError,
      );
      return null;
    }

    final rating = state.rating;
    final review = Review(
      id: 'r${DateTime.now().microsecondsSinceEpoch}',
      bookingId: booking.id,
      reviewerId: booking.requestedById,
      reviewerName: booking.studentName,
      tutorId: booking.tutorId,
      rating: rating,
      comment: text,
      createdAt: DateTime.now(),
    );
    final repository = ref.read(reviewRepositoryProvider);
    state = ReviewFormState(rating: rating, isSubmitting: true);

    String? submitError;
    try {
      await repository.addReview(review);
    } on DuplicateReviewException {
      submitError = 'You have already reviewed this session.';
    } on AppException catch (e) {
      submitError = e.message;
    } catch (_) {
      submitError = 'Could not save your review. Please try again.';
    }

    if (!ref.mounted) {
      if (submitError == null) {
        await repository.deleteReview(review.id);
      }
      return null;
    }
    if (submitError != null) {
      state = ReviewFormState(rating: rating, submitError: submitError);
      return null;
    }
    _pendingReview = review;
    return review;
  }
}

final reviewFormProvider = NotifierProvider.autoDispose
    .family<ReviewFormNotifier, ReviewFormState, String>(
      ReviewFormNotifier.new,
    );
