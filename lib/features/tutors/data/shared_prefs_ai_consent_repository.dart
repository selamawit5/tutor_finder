import 'package:shared_preferences/shared_preferences.dart';
import 'package:tutor_finder/features/tutors/domain/ai_consent_repository.dart';

/// Persists the student's AI suggestion consent on the current device.
class SharedPrefsAiConsentRepository implements AiConsentRepository {
  SharedPrefsAiConsentRepository(this._preferences);

  final SharedPreferences _preferences;

  static const String _consentKey = 'ai_suggestion_consent_v1';

  @override
  Future<bool?> getConsent() async {
    return _preferences.getBool(_consentKey);
  }

  @override
  Future<void> setConsent(bool consent) async {
    await _preferences.setBool(_consentKey, consent);
  }
}
