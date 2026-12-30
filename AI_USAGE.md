# AI Usage — Tutor Finder (Milestone 1)

## Group
- **Selamawit Amare** (`selamawit5`)
- **Rediet Assefa** (`redietassefa`)
- **Melkamu Philipose** (`MelkamuPhilipos`)
- **Tsegaye Shewamare** (`tse-coder`)

## AI Tools Used
- **AI coding and study assistant:** Used as a learning, boilerplate, testing, and code-review aid during Milestone 1.

## What AI Was Used For
1. **Understanding frameworks and architecture:**
   - Explaining feature-first folder structure (`lib/core` and `lib/features/<feature>/{domain,data,presentation}`).
   - Understanding Riverpod 3 (`NotifierProvider`, `AsyncNotifierProvider`), `freezed` 4 (`abstract class` models), and `go_router` (`StatefulShellRoute.indexedStack` and parameterized routes).
2. **Boilerplate and UI drafting:**
   - Drafting initial templates for the `@freezed` domain models, `fake_seed_data.dart`, shared Material 3 `AppTheme`, `BookingRepository` / `InMemoryBookingRepository`, booking screens (`BookSessionScreen`, `MyBookingsScreen`), and `app_router.dart`.
3. **Writing and debugging tests:**

4. **Code review and documentation:**


## How We Verified and Controlled All AI-Assisted Code
- Every group member read, edited, ran, and understood all code before committing or merging.
- Ran `dart run build_runner build --delete-conflicting-outputs`, `dart format lib test`, `flutter analyze --fatal-infos` (0 issues), and `flutter test` (33 passing tests) locally.
- Every change was submitted on feature/test branches and reviewed through GitHub Pull Requests before merging into `main`.

## Milestone 2 — AI Usage

AI assistance was used to explain technical concepts and clarify development
topics that the team needed to understand.

| Files | Member | AI-use level | Verified by |
|---|---|---|---|
| `backend/`, `subject_dto.dart`, `rest_subject_repository.dart`, subject filter and profile subject UI, tests (PRs #15, #18, #20) | Tsegaye | 3 Draft and verify | `flutter analyze`, `flutter test`, `dart test`, running against the live backend |

**Problems found in AI output:** a Riverpod auto-retry that made a widget test
hang (disabled for the subject list), and a test draft that did not compile.

The team is responsible for understanding and verifying its implementation.

## Final Submission — AI Usage

AI assistance was used to write the code for this milestone. Each member
reviewed, verified, and merged their own changes through pull requests and
code reviews.

| Files | Member | AI-use level | Verified by |
|---|---|---|---|
| backend, AI consent-aware suggestions, privacy and decisions docs | Melkamu | 3 Draft and verify | `flutter analyze`, `flutter test`, `dart test` |
| release, flavours, icon and splash, accessibility and release docs, repository tests | Selamawit | 3 Draft and verify | `flutter analyze`, `flutter test`, integration tests |
| repository failure-path tests, camera profile photo upload | Rediet | 3 Draft and verify | `flutter analyze`, `flutter test` |
| CI, cached tutor repository, filters, integration tests, camera permissions, README | Tsegaye | 3 Draft and verify | CI on GitHub, `flutter analyze --fatal-infos`, `flutter test` |

**Problems found in AI output:** integration test drafts assumed the app
starts signed out and tapped widgets off screen; a newer local Flutter
regenerated platform files (removed to stay on 3.47.7); and the README check
found the Firestore emulator and REST backend both defaulted to port 8080
(backend now uses 8081).

The team is responsible for understanding and verifying its implementation.
