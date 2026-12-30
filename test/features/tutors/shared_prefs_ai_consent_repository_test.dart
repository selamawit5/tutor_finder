import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tutor_finder/features/tutors/data/shared_prefs_ai_consent_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late SharedPrefsAiConsentRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    repository = SharedPrefsAiConsentRepository(preferences);
  });

  test('returns null when the student has not made a choice', () async {
    expect(await repository.getConsent(), isNull);
  });

  test('stores and retrieves accepted consent', () async {
    await repository.setConsent(true);

    expect(await repository.getConsent(), isTrue);
  });

  test('stores and retrieves declined consent', () async {
    await repository.setConsent(false);

    expect(await repository.getConsent(), isFalse);
  });

  test('allows the student to change their consent choice', () async {
    await repository.setConsent(false);
    await repository.setConsent(true);

    expect(await repository.getConsent(), isTrue);
  });

  test('keeps the consent value in shared preferences', () async {
    await repository.setConsent(true);

    final secondRepository = SharedPrefsAiConsentRepository(preferences);

    expect(await secondRepository.getConsent(), isTrue);
  });
}
