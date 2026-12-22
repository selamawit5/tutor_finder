# Tutor Finder — Release Checklist

This checklist will be used by our group at Addis Ababa University before submitting Tutor Finder.

## 1. App Identity

- [ ] Confirm the final application ID.
- [ ] Confirm the app version and build number in `pubspec.yaml`.
- [ ] Verify the Tutor Finder app name.
- [ ] Add and verify the final app icon.
- [ ] Verify the launch screen and splash screen.
- [ ] Confirm the app launches successfully on a clean installation.

## 2. Configuration

- [ ] Separate development and production configurations.
- [ ] Configure production service endpoints, if applicable.
- [ ] Remove unnecessary debug output before release.
- [ ] Verify Firebase and database configuration, if implemented.
- [ ] Check that no API keys, passwords, or private secrets are included in the app.
- [ ] Verify production security rules, if applicable.

## 3. Quality and Testing

- [ ] Run `flutter analyze` and resolve all issues.
- [ ] Run `flutter test` and confirm all tests pass.
- [ ] Test sign-in and account-related features.
- [ ] Test tutor browsing, searching, and filtering.
- [ ] Test tutor profile viewing and editing.
- [ ] Test booking and review features.
- [ ] Verify loading, error, retry, and empty states.
- [ ] Test offline behavior and recovery after reconnecting.
- [ ] Test behavior when permissions are refused, where applicable.
- [ ] Perform TalkBack accessibility testing.
- [ ] Test larger text sizes, including 200% scaling.
- [ ] Check text contrast, labels, focus order, and touch targets.
- [ ] Test light and dark themes, if both are supported.
- [ ] Check all supported languages.

## 4. Build and Signing

- [ ] Build a release APK or App Bundle.
- [ ] Verify the release build installs and launches.
- [ ] Configure release signing.
- [ ] Back up the signing keystore securely, if used.
- [ ] Enable release obfuscation where appropriate.
- [ ] Keep the obfuscation symbol files.
- [ ] Check the final application size.

## 5. Privacy and Security

- [ ] Review `PRIVACY.md`.
- [ ] Confirm the privacy policy matches the actual implementation.
- [ ] Verify the data-safety table against the code.
- [ ] Verify Android permissions and document their purposes.
- [ ] Confirm data storage and deletion behavior.
- [ ] Update documentation when Firebase, Drift, SharedPreferences, or external services become connected to the active app.
## 6. Distribution

- [ ] Decide whether the app will be submitted through a store testing track or shared as a signed APK.
- [ ] Prepare the final release build.
- [ ] Share installation instructions with testers.
- [ ] Explain how testers can install the APK if direct sharing is used.
- [ ] Test installation on a separate device.

## 7. After Release

- [ ] Collect feedback from testers.
- [ ] Record and review reported bugs.
- [ ] Review crash reports, if crash reporting is configured.
- [ ] Fix critical issues before final submission.
- [ ] Update the project documentation.
- [ ] Tag the final submission commit with the required M2 release tag.
- [ ] Confirm the final project is pushed to the team repository.