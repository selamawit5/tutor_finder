# Tutor Finder — Release Checklist

This checklist is maintained by our group at Addis Ababa University for the Final Submission of Tutor Finder.

> **Final Submission Status:** Core backend (Firebase Auth, Cloud Firestore, Dart Shelf REST + Option B AI backend), Drift + SharedPreferences persistence, Material 3 light/dark theme, 360 px / 900 px responsive UI, `development` / `production` Android flavours, adaptive icon, splash screen, GitHub Actions CI, and signed `production` release APK are configured and verified.

## 1. App Identity

- [x] Confirm the final application ID (`com.aau.tutor_finder` for `production`, `com.aau.tutor_finder.dev` for `development`).
- [x] Confirm the app version and build number in `pubspec.yaml` (`1.1.0+2`).
- [x] Verify the Tutor Finder app name (`Tutor Finder` for production, `Tutor Finder Dev` for development).
- [x] Add and verify the final adaptive app icon (`mipmap-anydpi-v26/ic_launcher*.xml` + `drawable/ic_launcher_foreground.xml`).
- [x] Verify the launch screen and splash screen (`drawable/launch_background.xml`, `drawable-v21/launch_background.xml`, `values/colors.xml`).
- [x] Confirm the app launches successfully on a clean installation.

## 2. Configuration

- [x] Separate development and production configurations (`AppConfig` + Android `productFlavors` `development` and `production`).
- [x] Configure production service endpoints (`AppConfig.restBaseUrl` with `REST_BASE_URL` / `PROD_REST_BASE_URL` overrides and real Firebase `tutor-finder-52975` in production).
- [x] Remove unnecessary debug output and unsafe seed-data fallbacks in Firebase mode.
- [x] Verify Firebase and database configuration (`tutor-finder-52975`, `firebase_options.dart`, flavour `google-services.json`, `drift` `AppDatabase`).
- [x] Check that no API keys, passwords, keystores, or `key.properties` are committed to git (`.gitignore` excludes `key.properties`, `*.jks`, `*.keystore`; `GEMINI_API_KEY` stays in server environment variables).
- [x] Verify production security rules (`firestore.rules` tested against Firebase Emulator Suite).

## 3. Quality and Testing

- [x] Run `flutter analyze --fatal-infos` and resolve all issues (0 issues).
- [x] Run `flutter test` and confirm all tests pass.
- [x] Test sign-in and account-related features.
- [x] Test tutor browsing, searching, and filtering (including restart persistence via `SharedPrefsFilterRepository`).
- [x] Test tutor profile viewing and editing.
- [x] Test booking and review features.
- [x] Verify loading, error, retry, and empty states.
- [x] Test offline behavior and recovery after reconnecting.
- [ ] Test behavior when permissions are refused, where applicable *(tracked in Camera PR #36)*.
- [ ] Perform TalkBack accessibility testing *(manual screen-reader pass open; automated labels & `1.3x` scaling verified in `ACCESSIBILITY.md`)*.
- [x] Test larger text sizes and responsive widths (`1.3x` scaling at `360x800` and `900x800` verified in `responsive_and_a11y_test.dart`).
- [x] Check text contrast, labels, and `48x48 dp` touch targets (`ACCESSIBILITY.md`).
- [x] Test light and dark themes (`AppTheme.lightTheme` and `AppTheme.darkTheme`).
- [ ] Check all supported languages *(English only in v1.1.0)*.

## 4. Build and Signing

- [x] Build a release APK (`flutter build apk --release --flavor production`).
- [x] Verify the release build installs and launches on a device/emulator.
- [x] Configure release signing (`signingConfigs.release` reading gitignored `android/key.properties`).
- [x] Back up the signing keystore securely outside the repository (`C:\Users\hp\tutor-finder-final.jks`).
- [ ] Enable release obfuscation where appropriate *(standard R8/ProGuard defaults)*.
- [ ] Keep the obfuscation symbol files *(not needed without custom split obfuscation)*.
- [x] Check the final application APK output (`build/app/outputs/flutter-apk/app-production-release.apk`).

## 5. Privacy and Security

- [x] Review `PRIVACY.md` and `AI_FEATURE.md`.
- [x] Confirm the privacy policy and data-safety claims match the active repositories.
- [x] Verify Android permissions (`android.permission.INTERNET` added to `main/AndroidManifest.xml` for release builds).
- [x] Confirm data storage and deletion behavior.

## 6. Distribution

- [x] Share as a signed production APK attached to the GitHub Release for tag `final`.
- [x] Prepare the final release build (`app-production-release.apk`).
- [x] Document installation and run instructions in `README.md`.
- [x] Test installation on an emulator/device.

## 7. After Release

- [x] Update the project documentation and checklists (`RELEASE.md`, `ACCESSIBILITY.md`, `MILESTONE.md`).
- [ ] Tag the final submission commit (`git tag final && git push origin final`) and attach the signed APK to the GitHub Release.
- [ ] Confirm the final project, green CI workflow, tag `final`, and release asset are all visible on GitHub.