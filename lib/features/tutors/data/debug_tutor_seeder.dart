import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tutor_finder/core/data/fake_seed_data.dart';
import 'package:tutor_finder/features/auth/presentation/auth_provider.dart';
import 'package:tutor_finder/features/tutors/presentation/tutors_provider.dart';

/// Seeds sample tutors into the in-memory repository in debug builds only.
///
/// Firebase is deliberately excluded because sample IDs are not real
/// authenticated Firebase user IDs.
Future<int> seedDebugTutors(Ref ref) async {
  if (!kDebugMode) {
    throw StateError('Tutor seeding is available only in debug builds.');
  }

  if (ref.read(isFirebaseModeProvider)) {
    throw StateError(
      'Demo tutors cannot be inserted into the Firebase repository.',
    );
  }

  final repository = ref.read(tutorRepositoryProvider);
  final existing = await repository.getTutors();
  final existingIds = existing.map((tutor) => tutor.userId).toSet();

  var added = 0;

  for (final tutor in seedTutors) {
    if (existingIds.contains(tutor.userId)) continue;

    await repository.upsertTutorProfile(tutor);
    added++;
  }

  return added;
}
