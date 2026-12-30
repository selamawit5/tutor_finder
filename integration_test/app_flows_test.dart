import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tutor_finder/app.dart';
import 'package:tutor_finder/core/data/fake_seed_data.dart';
import 'package:tutor_finder/features/auth/data/in_memory_auth_repository.dart';
import 'package:tutor_finder/features/auth/data/profile_photo_service.dart';
import 'package:tutor_finder/features/auth/domain/app_user.dart';
import 'package:tutor_finder/features/auth/presentation/auth_provider.dart';
import 'package:tutor_finder/features/tutors/data/shared_prefs_ai_consent_repository.dart';
import 'package:tutor_finder/features/tutors/data/shared_prefs_filter_repository.dart';
import 'package:tutor_finder/features/tutors/domain/ai_suggestion_service.dart';
import 'package:tutor_finder/features/tutors/domain/subject.dart';
import 'package:tutor_finder/features/tutors/domain/subject_repository.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_profile.dart';
import 'package:tutor_finder/features/tutors/presentation/ai_suggestion_box.dart';
import 'package:tutor_finder/features/tutors/presentation/subject_providers.dart';
import 'package:tutor_finder/features/tutors/presentation/tutors_provider.dart';

class _FakeSubjectRepository implements SubjectRepository {
  @override
  Future<List<Subject>> getSubjects({
    SubjectType? type,
    String? gradeLevel,
  }) async => seedSubjects;
}

/// Stands in for the camera; [error] is thrown when a photo is requested.
class _FakePhotoService implements ProfilePhotoService {
  Object? error;

  @override
  Future<XFile?> capturePhoto() async {
    if (error != null) throw error!;
    return null;
  }

  @override
  Future<String> uploadPhoto({
    required XFile photo,
    required String userId,
  }) async => 'https://example.com/$userId.jpg';
}

/// Stands in for the live AI backend and records every problem it receives.
class _FakeLiveAiService implements AiSuggestionService {
  final problems = <String>[];

  @override
  Future<AiSuggestionResult> suggest(
    String problem, {
    required List<TutorProfile> tutors,
    required List<Subject> subjects,
  }) async {
    problems.add(problem);
    return AiSuggestionResult(
      subjectName: 'Physics',
      suggestedTutors: tutors.take(1).toList(),
      reason: 'Live match for your problem.',
      source: AiSuggestionSource.live,
    );
  }
}

/// Starts the whole app signed out, with in-memory repositories (demo mode).
///
/// Saved preferences are wiped unless [restart] is true, which keeps them
/// as an app restart would.
Future<ProviderContainer> _startApp(
  WidgetTester tester, {
  bool restart = false,
  AiSuggestionService? liveAi,
  ProfilePhotoService? photoService,
}) async {
  final authRepository = InMemoryAuthRepository();
  await authRepository.signOut();
  if (restart) {
    // Unmount the previous app so nothing carries over except preferences.
    await tester.pumpWidget(const SizedBox());
  } else {
    SharedPreferences.setMockInitialValues({});
  }
  final preferences = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWith((ref) => authRepository),
      isFirebaseModeProvider.overrideWith((ref) => false),
      subjectRepositoryProvider.overrideWith((ref) => _FakeSubjectRepository()),
      filterPreferencesRepositoryProvider.overrideWithValue(
        SharedPrefsFilterRepository(preferences),
      ),
      aiConsentRepositoryProvider.overrideWithValue(
        SharedPrefsAiConsentRepository(preferences),
      ),
      profilePhotoServiceProvider.overrideWithValue(
        photoService ?? _FakePhotoService(),
      ),
      liveAiSuggestionServiceProvider.overrideWithValue(
        liveAi ?? _FakeLiveAiService(),
      ),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const TutorFinderApp(),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

AppUser _seedUser(String id) => seedUsers.firstWhere((user) => user.id == id);

/// The button labelled [label] inside the booking card of [studentName].
Finder _bookingButton(String studentName, String label) => find.descendant(
  of: find.ancestor(
    of: find.text('Student: $studentName'),
    matching: find.byType(Card),
  ),
  matching: find.widgetWithText(FilledButton, label),
);

/// Scrolls the current screen until [finder] is visible.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

/// Scrolls the current screen until [finder] is visible, then taps it.
Future<void> _scrollAndTap(WidgetTester tester, Finder finder) async {
  await _scrollTo(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Scrolls [label]'s field into view and types [text] into it.
Future<void> _fillField(WidgetTester tester, String label, String text) async {
  final field = find.widgetWithText(TextFormField, label);
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

/// The bottom navigation tab labelled [label].
Finder _tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Future<void> _signInAs(
  WidgetTester tester,
  ProviderContainer container,
  String userId,
) async {
  await container.read(authProvider.notifier).switchDemoUser(_seedUser(userId));
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('search filters are restored after the app restarts', (
    tester,
  ) async {
    final container = await _startApp(tester);
    await _signInAs(tester, container, 'u2');

    await tester.enterText(find.byType(TextField).first, 'Yonas');
    await _scrollAndTap(tester, find.widgetWithText(FilterChip, 'Skills'));

    final restarted = await _startApp(tester, restart: true);
    await _signInAs(tester, restarted, 'u2');

    expect(find.widgetWithText(TextField, 'Yonas'), findsOneWidget);
    await _scrollTo(tester, find.widgetWithText(FilterChip, 'Skills'));
    final skills = tester.widget<FilterChip>(
      find.widgetWithText(FilterChip, 'Skills'),
    );
    expect(skills.selected, isTrue);
  });

  testWidgets('AI suggestions respect the Live AI consent choice', (
    tester,
  ) async {
    final liveAi = _FakeLiveAiService();
    final container = await _startApp(tester, liveAi: liveAi);
    await _signInAs(tester, container, 'u2');

    const problem = "Newton's laws in physics";
    final suggestButton = find.text('Get AI Suggestion');

    final problemField = find.descendant(
      of: find.byType(AiSuggestionBox),
      matching: find.byType(TextField),
    );

    // First request: the consent dialog appears and the student declines.
    await _scrollTo(tester, problemField);
    await tester.enterText(problemField, problem);
    await tester.pumpAndSettle();
    await _scrollAndTap(tester, suggestButton);
    expect(find.text('Choose how AI suggestions work'), findsOneWidget);
    await tester.tap(find.text('Use Local'));
    await tester.pumpAndSettle();

    expect(liveAi.problems, isEmpty);
    expect(
      find.textContaining('your problem was not sent to the AI backend'),
      findsWidgets,
    );

    // The student turns Live AI on and asks again.
    await _scrollAndTap(
      tester,
      find.widgetWithText(SwitchListTile, 'Use Live AI'),
    );
    await _scrollAndTap(tester, suggestButton);

    expect(find.text('Choose how AI suggestions work'), findsNothing);
    expect(liveAi.problems, [problem]);
    expect(find.textContaining('Generated by Live AI'), findsOneWidget);
  });

  testWidgets('a tutor edits their profile', (tester) async {
    final camera = _FakePhotoService();
    final container = await _startApp(tester, photoService: camera);
    await _signInAs(tester, container, 't1');

    await tester.tap(_tab('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Tutor Profile'), findsOneWidget);

    await _scrollTo(
      tester,
      find.widgetWithText(TextFormField, 'Hourly price (ETB)'),
    );
    await _fillField(tester, 'Hourly price (ETB)', '450');
    await _scrollAndTap(tester, find.text('Save Changes'));

    expect(find.text('Tutor profile saved successfully!'), findsOneWidget);
    final tutors = container.read(tutorsProvider).value!;
    final saved = tutors.firstWhere((tutor) => tutor.userId == 't1');
    expect(saved.pricePerHour, 450);
  });

  testWidgets('a new student signs up and lands on Find Tutors', (
    tester,
  ) async {
    await _startApp(tester);

    expect(find.text('Select your role'), findsOneWidget);

    await tester.tap(find.text('New to Tutor Finder? Create Account'));
    await tester.pumpAndSettle();

    await _fillField(tester, 'Full name', 'Liya Alemu');
    await _fillField(tester, 'Email address', 'liya@example.com');
    await _fillField(tester, 'Password', 'secret123');
    await _scrollAndTap(
      tester,
      find.widgetWithText(FilledButton, 'Create Account'),
    );

    expect(find.text('Select your role'), findsNothing);
    expect(find.text('Find the right tutor for you'), findsOneWidget);
  });

  testWidgets('a student books a tutor, the tutor completes it, the student '
      'leaves a review', (tester) async {
    final container = await _startApp(tester);

    // Dawit (no earlier bookings) books Abebe Kebede.
    await _signInAs(tester, container, 'u2');
    await _scrollAndTap(tester, find.text('Abebe Kebede'));
    await _scrollAndTap(tester, find.text('Book this tutor'));
    await _scrollAndTap(tester, find.text('Send Booking Request'));
    expect(find.textContaining('Request sent to Abebe Kebede'), findsOneWidget);

    // Tutor accepts and completes the request.
    await _signInAs(tester, container, 't1');
    await tester.tap(_tab('My Bookings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tutor Requests'));
    await tester.pumpAndSettle();
    await tester.tap(_bookingButton('Dawit Tesfaye', 'Accept'));
    await tester.pumpAndSettle();
    await tester.tap(_bookingButton('Dawit Tesfaye', 'Mark Completed'));
    await tester.pumpAndSettle();

    // Dawit reviews the completed session.
    await _signInAs(tester, container, 'u2');
    await tester.tap(_tab('My Bookings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Student / Parent'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave a Review'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('5 stars'));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextField, 'Write a short review'),
      'Clear explanations and very patient.',
    );
    await tester.tap(find.text('Submit Review'));
    await tester.pumpAndSettle();

    expect(find.text('Thanks! Your review was saved.'), findsOneWidget);
  });
}
