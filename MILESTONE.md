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
```

# Final Submission — Tutor Finder

## 1. What Is Done and What Is Not

### Done
- All "must" and "should" stories: sign up / sign in by role, search and filter tutors, tutor profiles, booking with accept / refuse / complete, reviews.
- Data: Firebase Auth and Cloud Firestore, a `shelf` REST backend (subjects and AI), drift cache and shared_preferences (filters and AI consent survive a restart), each behind a repository interface.
- Device feature: camera profile photo with messages for denied access, no camera and upload failure.
- AI feature: tutor suggestions with a consent dialog, Live AI or local matching, and a disclosure on every result (`AI_FEATURE.md`).
- Testing: unit and widget tests, a failure-path test for every repository, 5 integration tests, Firestore rules tests, GitHub Actions CI with coverage floors.
- Release: `development` and `production` flavours, app icon, splash screen, version number, signed production APK.
- Documents: README with screenshots and architecture diagram, `DECISIONS.md`, `PRIVACY.md`, `AI_USAGE.md`, `ACCESSIBILITY.md`, `RELEASE.md`.


## 2. Who Did What (Final Phase Pull Requests)

| Member | Authored | Reviewed |
|---|---|---|
| Selamawit Amare | #37 theme and responsive layouts, #40 flavours / icon / splash, #42 release and accessibility checklists | #33, #35, #39 |
| Rediet Assefa | #35 filter persistence, #36 camera profile photo, #38 repository failure-path tests | #32, #37, #41 |
| Melkamu Philipose | #34 Firestore rules tests, #39 AI with consent, #45 privacy and decisions | #40 |
| Tsegaye Shewamare | #32 analyzer fix, #33 CI, #41 and #43 integration tests, #46 final merge and docs | #34, #38, #45 |

## 3. Group Self-Score

| Area | Points | Score | Evidence |
|---|---|---|---|
| Functionality | 20 | 20 / 20 | Every must and should story works end to end (sign up, search and filter, profile, booking accept/refuse/complete, review), and empty lists, no network and invalid input each show a message. |
| Architecture and code quality | 15 | 15 / 15 | Feature-first folders, state in Riverpod providers, immutable freezed models, every data source behind a repository interface, and `flutter analyze --fatal-infos` is clean in CI. |
| Data and backend | 15 | 15 / 15 | Firebase Auth and Firestore, the shelf REST backend and drift/shared_preferences are each behind an interface, filters and AI consent survive a restart, screens show loading, error and empty states, and 38 Firestore rules tests pass. |
| Testing | 15 | 15 / 15 | Every repository has a failure-path test (#38), five integration tests cover the main stories, CI enforces at least 60 % app coverage and 80 % backend coverage, and CI is green. |
| Device feature | 5 | 5 / 5 | The camera profile photo shows a distinct message for denied access, no camera and upload failure, and the photo service is injected through a provider and tested with fakes. |
| AI feature | 5 | 5 / 5 | AI suggestions ask for consent, disclose Live AI or Local on every result, fall back to local matching when the backend fails, never act without the user tapping a tutor, and are tested with a fake service. |
| User experience and accessibility | 10 | 10 / 10 | A consistent Material 3 light and dark theme, no overflow at 360 px and 900 px, semantics labels on icon-only buttons, and contrast checked in `ACCESSIBILITY.md` and accessibility tests. |
| Documentation | 5 | 5 / 5 | README has screenshots, TA setup steps and an architecture diagram, `DECISIONS.md` has three or more decisions with reasons, and `AI_USAGE.md` lists generated files, changes, errors found and AI-use levels. |
| Process | 5 | 5 / 5 | Every member authored merged pull requests and reviewed another member's pull request in each milestone, merges keep each member's commits, and `m1`, `m2` and `final` are tagged. |
| Release | 5 | 5 / 5 | `development` and `production` flavours with separate application ids, app icon, splash screen and version number, `PRIVACY.md` with the data-safety table, and the signed production APK attached to the `final` release. |

**Total: 100 / 100**

## 4. Analyzer and Test Output (Run on Tagged Commit)

Output from the GitHub Actions run on commit `4876c31` (Flutter 3.47.7, Dart 3.13.5):
https://github.com/selamawit5/tutor_finder/actions/runs/52863030196

The `final` tag is on the next commit, which only adds this output to `MILESTONE.md`.

```text
$ flutter --version
Flutter 3.47.7 • channel stable • https://github.com/flutter/flutter.git
Tools • Dart 3.13.5 • DevTools 2.60.0

$ flutter pub get
Resolving dependencies...
Downloading packages...
  cross_file 0.3.5+5 (0.4.1 available)
  cupertino_icons 1.0.9 (2.0.0 available)
  material_color_utilities 0.13.0 (0.13.1 available)
  more 4.9.0 (4.10.0 available)
  sqlite3 3.9.3 (3.9.5 available)
  sync_http 0.3.1 (0.3.2 available)
  test_api 0.7.12 (0.7.16 available)
Got dependencies!

$ flutter analyze --fatal-infos
Analyzing tutor_finder...
No issues found! (ran in 14.7s)

$ flutter test --coverage
154 tests passed.
Line coverage: 75.9%
```
