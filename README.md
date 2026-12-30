# Tutor Finder: Tutoring Marketplace

An app that helps students to find and book trusted tutors for their
courses so that they get affordable help.

Group project for the Mobile Application Development course (Flutter).

## Team

| Name | Student ID | GitHub |
|---|---|---|
| Selamawit Amare | UGR/0193/16 | [selamawit5](https://github.com/selamawit5) |
| Rediet Assefa | UGR/0072/16 | [redietassefa](https://github.com/redietassefa) |
| Melkamu Philipose | UGR/1557/16 | [MelkamuPhilipos](https://github.com/MelkamuPhilipos) |
| Tsegaye Shewamare | UGR/2048/16 | [tse-coder](https://github.com/tse-coder) |

## Problem

Students who struggle with a course often do not know who can help them,
and good tutors have no easy way to reach students. Tutor Finder connects
the two in one place.

## Features

- Sign up and sign in as a student, parent or tutor (Firebase Auth)
- Search tutors by name, subject or skill, and filter by type and grade
  level; the last filter is restored after a restart
- Tutor profiles: graduated or still learning, school, subjects, free
  times, price and rating
- Book a session at a time the tutor is free; tutors accept, refuse and
  mark sessions completed
- Ratings and reviews after a completed session
- Offline: the last tutor list is cached on the phone (drift)
- Camera: tutors take a profile photo; denied or missing camera access
  shows a clear message
- AI tutor suggestions from a short problem description, with a consent
  choice between Live AI (backend) and local keyword matching
- Light and dark theme, layouts for 360 px phones and 900 px tablets

## Status

Final submission. Everything above works on Android. See `MILESTONE.md`
for what is done, `DECISIONS.md` for design decisions and `PRIVACY.md`
for the data-safety table.

## Screenshots

Taken on an Android emulator with the development flavour.

| Sign in | Create account | Find tutors and AI box |
|---|---|---|
| <img src="docs/screenshots/01_sign_in.png" width="220" alt="Sign in"> | <img src="docs/screenshots/02_sign_up.png" width="220" alt="Create account"> | <img src="docs/screenshots/03_find_tutors.png" width="220" alt="Find tutors and AI box"> |
| Tutor list | Tutor profile | Book a session |
| <img src="docs/screenshots/04_tutor_list.png" width="220" alt="Tutor list"> | <img src="docs/screenshots/05_tutor_profile.png" width="220" alt="Tutor profile"> | <img src="docs/screenshots/06_book_session.png" width="220" alt="Book a session"> |
| Booking sent | AI consent | Local AI suggestion |
| <img src="docs/screenshots/07_my_bookings.png" width="220" alt="Booking sent"> | <img src="docs/screenshots/08_ai_consent.png" width="220" alt="AI consent"> | <img src="docs/screenshots/09_ai_suggestion.png" width="220" alt="Local AI suggestion"> |

## Architecture

Feature-first layout: `lib/core/` holds shared config, router, theme and
the drift database; each feature in `lib/features/{auth,tutors,bookings,reviews}/`
has `domain` (freezed models and repository interfaces), `data`
(implementations) and `presentation` (Riverpod providers and screens).
Screens only talk to providers, and providers only talk to repository
interfaces, so every data source can be replaced by a fake in tests.

```mermaid
flowchart LR
  UI[Screens] --> P[Riverpod providers]
  P --> AR[AuthRepository] --> FA[(Firebase Auth)]
  P --> TR[TutorRepository] --> C[CachedTutorRepository]
  C --> FS[(Cloud Firestore)]
  C --> D[(drift cache)]
  P --> BR[Booking / Review repositories] --> FS
  P --> SR[SubjectRepository] --> REST[shelf REST backend]
  P --> AI[AiSuggestionService] -->|consent: Live AI| REST
  REST --> G[(Gemini API)]
  AI -->|consent: Local| K[Local keyword matcher]
  P --> SP[(shared_preferences: filters, AI consent)]
  P --> CAM[ProfilePhotoService] --> ST[(Firebase Storage)]
```

## Setup (for a TA)

Requirements: Flutter 3.47.7, an Android emulator or phone, and for the
development flavour Node.js and Java 17+ (Firebase emulators).

```bash
flutter pub get
```

### Flavours

| Flavour | App id | Firebase | REST backend |
|---|---|---|---|
| `development` | `com.aau.tutor_finder.dev` | Local emulators | `http://10.0.2.2:8080` (or `DEV_REST_BASE_URL`) |
| `production` | `com.aau.tutor_finder` | Real project `tutor-finder-52975` | `PROD_REST_BASE_URL` |

### Run the production flavour (simplest)

```bash
cd backend && dart pub get && dart run bin/server.dart   # terminal 1
flutter run --flavor production                          # terminal 2
```

The Firebase configuration is in the repository, so no Firebase setup is
needed. On a phone, pass your computer's address:
`--dart-define=PROD_REST_BASE_URL=http://192.168.1.20:8080`.

### Run the development flavour (Firebase emulators)

The Firestore emulator and the REST backend both default to port 8080,
so start the backend on 8081:

```bash
npx firebase-tools emulators:start --project tutor-finder-52975  # terminal 1
cd backend && PORT=8081 dart run bin/server.dart                  # terminal 2
flutter run --flavor development \
  --dart-define=DEV_REST_BASE_URL=http://10.0.2.2:8081            # terminal 3
```

### Live AI (optional)

Live AI needs a Gemini key on the server:
`GEMINI_API_KEY=... dart run bin/server.dart`. Without it, the server
reports "Live AI: not configured" and the app falls back to local
suggestions.

If the REST server is not running, the subject filters show an error with
a Retry button and the rest of the app still works.

## Tests and checks

```bash
flutter analyze --fatal-infos
flutter test --coverage
flutter test integration_test          # on an emulator, or -d flutter-tester

cd backend && dart analyze --fatal-infos && dart test

# Firestore security rules (needs Java 17+)
npx firebase-tools emulators:exec --project demo-tutor-finder \
  --only firestore "cd firestore-rules-tests && npm install && npm test"
```

GitHub Actions (`.github/workflows/ci.yml`) runs analyze, format, tests and
coverage (app ≥ 60 %, backend ≥ 80 %) on every push and pull request.

The integration tests cover sign-up, search filters restored after a
restart, AI suggestions with consent, booking through to a review, and
editing a tutor profile.

## Release build

Signing reads `android/key.properties`, which is not committed (see
`RELEASE.md`):

```bash
flutter build apk --release --flavor production
```

## REST service

| Method | Path | Returns |
|---|---|---|
| GET | `/health` | `{"status": "ok"}` |
| GET | `/subjects` | All subjects; filter with `?type=school\|skill` and `?gradeLevel=...` |
| POST | `/ai/suggest` | A subject suggestion for a problem description (Gemini) |

The subject list is in `backend/data/subjects.json`. Set `PORT` to use a
port other than 8080.

## Course

Mobile Application Development, Flutter 3.47.7.
