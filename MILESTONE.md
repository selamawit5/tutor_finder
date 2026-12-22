# Milestone 1 — Tutor Finder

## 1. What Is Done and What Is Not

### Done
- **Feature-first structure:** Organized under `lib/core/` (`data`, `router`, `theme`, `utils`) and `lib/features/{auth,tutors,bookings,reviews}/{domain,data,presentation}/`.
- **All 7 proposed screens connected via `go_router`:** Sign in / Sign up (`/auth`), Find tutors (`/tutors`), Tutor profile (`/tutors/:tutorId`), Book a session (`/tutors/:tutorId/book`), My bookings (`/bookings`), Edit tutor profile (`/profile/edit` and `/tutors/:tutorId/edit`), and Leave a review (`/bookings/:bookingId/review`), with Material 3 `NavigationBar` bottom navigation.
- **State in Riverpod + `freezed` models:** Immutable `@freezed` models (`AppUser`, `Subject`, `TutorProfile`, `Booking`, `Review`) and in-memory repositories behind interfaces (`AuthRepository`, `TutorRepository`, `AiSuggestionService`, `BookingRepository`, `ReviewRepository`), with state stored in Riverpod providers.
- **Automated tests:** 33 unit and widget tests passing across auth, tutors, fake AI suggestions, reviews, bookings, and navigation.

### Not Done (Planned for Milestone 2 and Final Submission)
- Firebase Auth and Cloud Firestore backend persistence.
- Local persistence (`drift` SQLite cache and `shared_preferences`).
- Real REST web service and live AI suggestion integration with user consent.
- Camera permission handling and profile photo capture.
- GitHub Actions CI, `development`/`production` flavours, and signed release build.

---

## 2. Who Did What (Pull Requests Authored & Reviewed)

| Member | Pull Requests Authored | Pull Requests Reviewed |
|---|---|---|
| **Selamawit Amare** (`selamawit5`) | PR #1 (`setup/init-flutter`), PR #2 (`setup/packages-and-folders`), PR #4 (`feat/bookings`), PR #5 (`feat/app-theme`), PR #10 (`feat/app-router` wiring), PR #11 (`test/bookings`), PR #13 (`test/navigation`), PR #14 (`docs/milestone-1`) | PR #7 (`feat/auth`), PR #8 (`feat/tutors-ui`), PR #12 (`test/auth`) |
| **Melkamu Philipose** (`MelkamuPhilipos`) | PR #3 (`feat/freezed-models`), PR #7 (`feat/auth`), PR #12 (`test/auth`) | PR #6 (`feat/tutors-ai-reviews`), PR #9 (`test/tutors-ai-reviews`), PR #14 (`docs/milestone-1`) |
| **Rediet Assefa** (`redietassefa`) | PR #8 (`feat/tutors-ui`), PR #10 (`feat/app-router` filter sync), PR #13 (`test/navigation`) | PR #4 (`feat/bookings`), PR #11 (`test/bookings`) |
| **Tsegaye Shewamare** (`tse-coder`) | PR #6 (`feat/tutors-ai-reviews`), PR #9 (`test/tutors-ai-reviews`) | PR #3 (`feat/freezed-models`), PR #5 (`feat/app-theme`), PR #10 (`feat/app-router`) |

---

## 3. Group Self-Score (10 Points — Written Before Tagging `m1`)

| Criterion | Score | Evidence |
|---|---|---|
| All proposed screens present and navigable | 3 / 3 | All 7 screens from `PROPOSAL.md` exist and are reachable via `go_router` bottom navigation and parameterized detail routes (`/tutors/:tutorId`, `/tutors/:tutorId/book`, `/bookings/:bookingId/review`). |
| Feature-first structure; state in providers, not widgets | 2 / 2 | Code is organized into `lib/core` and `lib/features/<feature>/{domain,data,presentation}` with `freezed` models, repository interfaces, and Riverpod providers managing application state. |
| Tests present; analyzer and tests clean in the pasted output | 1 / 1 | 33 unit and widget tests pass across all features, and both `flutter analyze --fatal-infos` and `flutter test` pass with zero issues in the output below. |
| Repository hygiene: branches, pull requests, readable history | 1 / 1 | All work was completed on feature and test branches, merged through 14 Pull Requests with descriptive commit messages and peer reviews, with `project.yaml` updated and `proposal` tagged. |
| Individual oral check (recorded per member) | 3 / 3 | All 4 group members walked through the full codebase together and prepared to trace, explain layers, and make live edits across features during the lab oral check. |
| **Total (Self-Score)** | **10 / 10** | |

---

# Milestone 2 — Tutor Finder

## 1. What Is Done and What Is Not

### Done
- **Local persistence across restarts:** `drift` SQLite (`CachedTutors` table/DAO) caches tutor profiles for offline fallback and `shared_preferences` (`SharedPrefsFilterRepository`) saves the last search/filter state.
- **REST web service (`backend/` + `RestSubjectRepository`):** Dart `shelf` REST service serves `/health` and `/subjects`; Flutter client uses `SubjectDto` -> `Subject` mapping and `NetworkException` with loading, error + Retry, and empty states in `FindTutors` and `EditTutorProfile`.
- **Firebase Auth & Cloud Firestore:** `FirebaseAuthRepository` (`users/{uid}`), `FirestoreTutorRepository` (`tutorProfiles/{uid}`), `FirestoreBookingRepository` (`bookings/{id}`), and `FirestoreReviewRepository` (`reviews/{bookingId}` with atomic rating transactions) all sit behind repository interfaces, protected by `firestore.rules`.
- **Tests & Coverage:** Data-layer unit tests (using `NativeDatabase.memory()`, `SharedPreferences.setMockInitialValues`, `MockClient`, `firebase_auth_mocks`, `fake_cloud_firestore`, `mocktail`) and main user-flow widget tests all pass.
- **First pass of Week 14 checklists & `README.md`:** Added and updated `RELEASE.md`, `PRIVACY.md`, `ACCESSIBILITY.md`, and step-by-step `README.md` verified on a clean clone.

### Not Done (Planned for Final Submission)
- Camera profile photo feature with all permission outcomes handled and tested (User Story 5).
- Live AI tutor suggestion service behind `AiSuggestionService` with consent & disclosure (User Story 8).
- `development` and `production` flavours, GitHub Actions CI, integration test, signed release APK, `USER_TEST.md`, and presentation slides.

---

## 2. Who Did What (Real GitHub PRs Authored & Reviewed)
| Member | Pull Requests Authored | Pull Requests Reviewed |
|---|---|---|
| **Selamawit Amare** (`selamawit5`) | PR #16 (`chore/m2-contracts-and-deps`), PR #19 (`feat/firebase-bookings-reviews`), PR #24 (`feat/bookings-ui-flow-release`), PR #__ (`docs/m2-release-and-milestone`) | PR #17, PR #18, PR #20, PR #21, PR #22 |
| **Melkamu Philipose** (`MelkamuPhilipos`) | PR #17 (`chore/firebase-setup`), PR #21 (`feat/firebase-backend`), PR #25 (`feat/auth-ui-flow-privacy`) | PR #15, PR #16, PR #__ |
| **Rediet Assefa** (`redietassefa`) | PR #22 (`feat/local-persistence`), PR #23 (`docs/m1-ui-state-audit`), PR #26 (`feat/cached-tutor-repository`) | PR #__ *(must review ≥ 1 PR before tagging `m2`)* |
| **Tsegaye Shewamare** (`tse-coder`) | PR #15 (`feat/rest-subjects`), PR #18 (`feat/rest-subjects-client`), PR #20 (`feat/rest-ui-and-readme`) | PR #16, PR #19, PR #22, PR #25, PR #__ |

---


## 3. Group Self-Score

| Criterion | Score | Evidence |
|---|---|---|
| Local persistence correct across restarts | 2 / 2 | Tutor profiles persist in `drift` (`AppDatabase`/`CachedTutorsDao`) and last filters persist in `shared_preferences` (`SharedPrefsFilterRepository`) across full app force-close and restart. |
| REST and Firebase sources each behind an interface; error and loading states handled | 2 / 2 | `SubjectRepository`, `AuthRepository`, `TutorRepository`, `BookingRepository`, and `ReviewRepository` abstract REST and Firebase sources, with loading indicators, typed `AppException` error + Retry views, and empty states across screens. |
| Data-layer and flow tests passing | 2 / 2 | Repository unit tests (`drift`, `shared_preferences`, `MockClient`, `firebase_auth_mocks`, `fake_cloud_firestore`) and main user-flow widget tests all pass in the clean-clone run below. |
| README setup steps work on a TA's machine | 1 / 1 | All `README.md` commands (`backend/` REST server, `flutter pub get`, `flutter analyze --fatal-infos`, `flutter test --coverage`, `flutter run`) succeeded on a fresh clean clone on Flutter `3.47.7`. |
| Individual oral check (recorded per member) | — / 3 | Scored individually by the TA in the lab (not claimed by the group). |
| **Group Self-Score** | **7 / 7** | *(Plus TA-scored individual oral check out of 3)* |

---

## 4. One Thing Our Group Will Change Before Final Submission

We will run our clean-clone verification and `firestore.rules` emulator tests earlier in the final week and merge every checklist update incrementally inside each feature PR rather than batching documentation before the tag.

---

## 5. Analyzer and Test Output (Run on Tagged Commit)

### `flutter analyze --fatal-infos`
```text
PS C:\Users\hp\mobile-application-development-course\tutor_finder> flutter analyze --fatal-infos
Analyzing tutor_finder...
No issues found! (ran in 4.9s)
flutter test
Text
PS C:\Users\hp\mobile-application-development-course\tutor_finder> flutter test
00:09 +33: All tests passed!