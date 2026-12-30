import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tutor_finder/features/tutors/data/shared_prefs_filter_repository.dart';
import 'package:tutor_finder/app.dart';
import 'package:tutor_finder/core/database/app_database.dart';
import 'package:tutor_finder/features/auth/data/firebase_auth_repository.dart';
import 'package:tutor_finder/features/auth/presentation/auth_provider.dart';
import 'package:tutor_finder/features/bookings/data/firestore_booking_repository.dart';
import 'package:tutor_finder/features/bookings/presentation/bookings_provider.dart';
import 'package:tutor_finder/features/reviews/data/firestore_review_repository.dart';
import 'package:tutor_finder/features/reviews/presentation/reviews_provider.dart';
import 'package:tutor_finder/features/tutors/data/cached_tutor_repository.dart';
import 'package:tutor_finder/features/tutors/data/firestore_tutor_repository.dart';
import 'package:tutor_finder/features/tutors/data/shared_prefs_ai_consent_repository.dart';
import 'package:tutor_finder/features/tutors/presentation/tutors_provider.dart';
import 'package:tutor_finder/firebase_options.dart';

String get firebaseEmulatorHost {
  const configuredHost = String.fromEnvironment('FIREBASE_EMULATOR_HOST');

  if (configuredHost.isNotEmpty) return configuredHost;

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return '10.0.2.2';
  }

  return '127.0.0.1';
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final filterPreferencesRepository = SharedPrefsFilterRepository(preferences);
  final aiConsentRepository = SharedPrefsAiConsentRepository(preferences);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  const useEmulators = bool.fromEnvironment(
    'USE_FIREBASE_EMULATORS',
    defaultValue: false,
  );

  final auth = firebase.FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;

  if (useEmulators) {
    final host = firebaseEmulatorHost;

    await auth.useAuthEmulator(host, 9099);
    firestore.useFirestoreEmulator(host, 8080);

    debugPrint('Firebase Auth emulator: $host:9099');
    debugPrint('Firestore emulator: $host:8080');
  }

  final authRepository = FirebaseAuthRepository(
    auth: auth,
    firestore: firestore,
  );

  final database = AppDatabase();

  final firestoreRepository = FirestoreTutorRepository(firestore: firestore);

  final tutorRepository = CachedTutorRepository(
    remoteRepository: firestoreRepository,
    cache: database.cachedTutorsDao,
  );

  final bookingRepository = FirestoreBookingRepository(firestore: firestore);

  final reviewRepository = FirestoreReviewRepository(firestore: firestore);

  runApp(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWith((ref) => authRepository),
        aiConsentRepositoryProvider.overrideWith((ref) => aiConsentRepository),
        tutorRepositoryProvider.overrideWith((ref) => tutorRepository),
        filterPreferencesRepositoryProvider.overrideWith(
          (ref) => filterPreferencesRepository,
        ),
        isFirebaseModeProvider.overrideWith((ref) => true),
        bookingRepositoryProvider.overrideWith((ref) => bookingRepository),
        reviewRepositoryProvider.overrideWith((ref) => reviewRepository),
      ],
      child: const TutorFinderApp(),
    ),
  );
}
