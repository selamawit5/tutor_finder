/// Stores whether the student has consented to live AI suggestions.
///
/// A null value means the student has not made a choice yet.
abstract interface class AiConsentRepository {
  Future<bool?> getConsent();

  Future<void> setConsent(bool consent);
}
