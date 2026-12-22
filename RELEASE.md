# Tutor Finder — Release Checklist

This checklist will be used by our group at Addis Ababa University before submitting Tutor Finder.

> **Milestone 2 First Pass:** Core backend (Firebase Auth, Cloud Firestore, REST `shelf` service), local persistence (`drift` + `shared_preferences`), loading/error+retry/empty states, and data/flow tests pass on Flutter `3.47.7`. Flavours, camera permissions, live AI consent, integration test, TalkBack/200% scaling audit, `USER_TEST.md`, and signed release APK are scheduled for Final Submission.

## 1. App Identity

- [ ] Confirm the final application ID (currently `com.example.tutor_finder`; confirm before final production release).
- [x] Confirm the app version and build number in `pubspec.yaml`.
- [x] Verify the Tutor Finder app name.
- [ ] Add and verify the final app icon (scheduled for Final Submission).
- [ ] Verify the launch screen and splash screen (scheduled for Final Submission).
- [x] Confirm the app launches successfully on a clean installation.

## 2. Configuration

- [ ] Separate development and production configurations (`development` / `production` flavours scheduled for Final Submission).
- [ ] Configure production service endpoints, if applicable (scheduled for Final Submission).
- [ ] Remove unnecessary debug output before release (scheduled for Final Submission).
- [x] Verify Firebase and database configuration, if implemented (`tutor-finder-52975`, `firebase_options.dart`, `google-services.json`, `drift` `AppDatabase`).
- [x] Check that no API keys, passwords, or private secrets are included in the app.
- [x] Verify production security rules, if applicable (`firestore.rules` updated for `users`, `tutorProfiles`, `bookings`, `reviews` with rules tests).

## 3. Quality and Testing

- [x] Run `flutter analyze` and resolve all issues (`flutter analyze --fatal-infos` passes with 0 issues).
- [x] Run `flutter test` and confirm all tests pass.
- [x] Test sign-in and account-related features.
- [x] Test tutor browsing, searching, and filtering.
- [x] Test tutor profile viewing and editing.
- [x] Test booking and review features.
- [x] Verify loading, error, retry, and empty states.
- [x] Test offline behavior and recovery after reconnecting.
- [ ] Test behavior when permissions are refused, where applicable (camera feature scheduled for Final Submission).
- [ ] Perform TalkBack accessibility testing (scheduled for Final Submission; first pass logged in `ACCESSIBILITY.md`).
- [ ] Test larger text sizes, including 200% scaling (scheduled for Final Submission).
- [ ] Check text contrast, labels, focus order, and touch targets (first pass logged in `ACCESSIBILITY.md`; full fix for Final Submission).
- [ ] Test light and dark themes, if both are supported.
- [ ] Check all supported languages.

## 4. Build and Signing

- [ ] Build a release APK or App Bundle (scheduled for Final Submission).
- [ ] Verify the release build installs and launches (scheduled for Final Submission).
- [ ] Configure release signing (scheduled for Final Submission).
- [ ] Back up the signing keystore securely, if used (scheduled for Final Submission).
- [ ] Enable release obfuscation where appropriate (scheduled for Final Submission).
- [ ] Keep the obfuscation symbol files (scheduled for Final Submission).
- [ ] Check the final application size (scheduled for Final Submission).

## 5. Privacy and Security

- [x] Review `PRIVACY.md`.
- [x] Confirm the privacy policy matches the actual implementation.
- [x] Verify the data-safety table against the code.
- [x] Verify Android permissions and document their purposes.
- [x] Confirm data storage and deletion behavior.
- [x] Update documentation when Firebase, Drift, SharedPreferences, or external services become connected to the active app.

## 6. Distribution

- [ ] Decide whether the app will be submitted through a store testing track or shared as a signed APK (signed APK attached to `final` tag).
- [ ] Prepare the final release build (scheduled for Final Submission).
- [ ] Share installation instructions with testers (scheduled for Final Submission).
- [ ] Explain how testers can install the APK if direct sharing is used (scheduled for Final Submission).
- [ ] Test installation on a separate device (scheduled for Final Submission).

## 7. After Release

- [ ] Collect feedback from testers (`USER_TEST.md` scheduled for Final Submission).
- [ ] Record and review reported bugs (scheduled for Final Submission).
- [ ] Review crash reports, if crash reporting is configured.
- [ ] Fix critical issues before final submission.
- [x] Update the project documentation (`README.md`, `MILESTONE.md`, `AI_USAGE.md`, and Week 14 checklist first passes).
- [ ] Tag the final submission commit with the required M2 release tag (`git tag m2` after docs PR merges).
- [x] Confirm the final project is pushed to the team repository.