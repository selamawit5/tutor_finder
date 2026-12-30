import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_finder/core/data/fake_seed_data.dart';
import 'package:tutor_finder/core/router/app_router.dart';
import 'package:tutor_finder/core/theme/app_theme.dart';
import 'package:tutor_finder/features/auth/presentation/auth_provider.dart';
import 'package:tutor_finder/features/auth/presentation/sign_in_screen.dart';
import 'package:tutor_finder/features/bookings/presentation/book_session_screen.dart';
import 'package:tutor_finder/features/bookings/presentation/my_bookings_screen.dart';
import 'package:tutor_finder/features/reviews/presentation/leave_review_screen.dart';
import 'package:tutor_finder/features/tutors/domain/filter_preferences_repository.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/domain/subject_repository.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_filter.dart';
import 'package:tutor_finder/features/tutors/presentation/edit_tutor_profile_screen.dart';
import 'package:tutor_finder/features/tutors/presentation/find_tutors_screen.dart';
import 'package:tutor_finder/features/tutors/presentation/subject_providers.dart';
import 'package:tutor_finder/features/tutors/presentation/tutor_profile_screen.dart';
import 'package:tutor_finder/features/tutors/presentation/tutors_provider.dart';

class _StubSubjectRepository implements SubjectRepository {
  @override
  Future<List<Subject>> getSubjects({
    SubjectType? type,
    String? gradeLevel,
  }) async => seedSubjects;
}

class _StubFilterPreferencesRepository implements FilterPreferencesRepository {
  @override
  Future<TutorFilter> getLastFilter() async => const TutorFilter();

  @override
  Future<void> saveLastFilter(TutorFilter filter) async {}

  @override
  Future<void> clearFilter() async {}
}

void main() {
  final screens = <(String, Widget)>[
    ('SignInScreen', const SignInScreen()),
    ('FindTutorsScreen', const FindTutorsScreen()),
    ('TutorProfileScreen', const TutorProfileScreen(tutorId: 't1')),
    ('EditTutorProfileScreen', const EditTutorProfileScreen(tutorId: 't1')),
    ('BookSessionScreen', const BookSessionScreen(tutorId: 't1')),
    ('MyBookingsScreen', const MyBookingsScreen()),
    ('LeaveReviewScreen', const LeaveReviewScreen(bookingId: 'b1')),
    ('AccountOverviewScreen', AccountOverviewScreen(user: seedUsers.first)),
  ];

  for (final size in const [Size(360, 800), Size(900, 800)]) {
    for (final (name, screen) in screens) {
      testWidgets(
        '$name renders without overflow or unlabeled icons at $size',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                isFirebaseModeProvider.overrideWith((ref) => false),
                subjectRepositoryProvider.overrideWithValue(
                  _StubSubjectRepository(),
                ),
                filterPreferencesRepositoryProvider.overrideWithValue(
                  _StubFilterPreferencesRepository(),
                ),
              ],
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                home: MediaQuery(
                  data: MediaQueryData(
                    size: size,
                    textScaler: const TextScaler.linear(1.3),
                  ),
                  child: screen,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);

          for (final button in tester.widgetList<IconButton>(
            find.byType(IconButton),
          )) {
            expect(
              button.tooltip?.trim().isNotEmpty ?? false,
              isTrue,
              reason: 'IconButton on $name at $size must define a tooltip.',
            );
          }
        },
      );
    }
  }

  testWidgets(
    'App shell switches between NavigationBar (360px) and NavigationRail (900px)',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final size in const [Size(360, 800), Size(900, 800)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              isFirebaseModeProvider.overrideWith((ref) => false),
              authStateProvider.overrideWith(
                (ref) => Stream.value(seedUsers.first),
              ),
              subjectRepositoryProvider.overrideWithValue(
                _StubSubjectRepository(),
              ),
              filterPreferencesRepositoryProvider.overrideWithValue(
                _StubFilterPreferencesRepository(),
              ),
            ],
            child: Consumer(
              builder: (context, ref, _) {
                return MaterialApp.router(
                  theme: AppTheme.lightTheme,
                  routerConfig: ref.watch(appRouterProvider),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        if (size.width >= 840) {
          expect(find.byType(NavigationRail), findsOneWidget);
          expect(find.byType(NavigationBar), findsNothing);
        } else {
          expect(find.byType(NavigationBar), findsOneWidget);
          expect(find.byType(NavigationRail), findsNothing);
        }
      }
    },
  );
}
