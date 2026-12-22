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

## Planned features

- Sign up and sign in as a student, parent or tutor
- Search tutors by subject or skill, and filter by grade level
- Tutor profiles: graduated or still learning, school, subjects, free
  times, price and rating
- Book a session at a time the tutor is free
- Tutors accept or refuse requests
- Ratings and reviews after a finished session
- Last tutor list saved on the phone for slow internet
- Camera for the tutor profile photo
- AI tutor suggestions from a short description of the problem

## Status

Milestone 1 is complete: all 7 screens from the proposal are implemented and
navigable via `go_router`, application state is managed in Riverpod providers
with `freezed` models and in-memory repositories behind interfaces, and all
unit and widget tests pass cleanly.

## Setup, architecture and screenshots

### Architecture
The project uses a feature-first layout:
- `lib/core/` — shared seed data (`fake_seed_data.dart`), `go_router` setup (`app_router.dart`), Material 3 theme (`app_theme.dart`), and helpers.
- `lib/features/{auth,tutors,bookings,reviews}/{domain,data,presentation}/` — `freezed` models and repository interfaces (`domain`), in-memory implementations (`data`), and Riverpod providers + screens (`presentation`).
- `backend/` — the Dart `shelf` REST service that serves the subject list.

### Run locally

Requirements: Flutter 3.47.7 and an Android emulator or phone.

1. Get the app's packages and generate code:
   ```bash
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   ```
2. Start the REST service in a second terminal (it serves the subject list):
   ```bash
   cd backend
   dart pub get
   dart run bin/server.dart          # http://localhost:8080
   curl http://localhost:8080/health # {"status":"ok"}
   ```
3. Run the app:
   ```bash
   flutter run
   ```
   On the Android emulator the app reaches the server at `http://10.0.2.2:8080`
   (the default). On a phone on the same Wi-Fi, pass your computer's address:
   ```bash
   flutter run --dart-define=REST_BASE_URL=http://192.168.1.20:8080
   ```
   If the server is not running, the subject filters show an error with a
   Retry button; the rest of the app still works.

The Firebase configuration (`android/app/google-services.json` and
`lib/firebase_options.dart`, project on the free Spark plan) is in the
repository, so no Firebase setup is needed.

### Tests and checks

```bash
flutter analyze --fatal-infos
flutter test --coverage

cd backend
dart analyze --fatal-infos
dart test
```

### REST service

| Method | Path | Returns |
|---|---|---|
| GET | `/health` | `{"status": "ok"}` |
| GET | `/subjects` | All subjects; filter with `?type=school\|skill` and `?gradeLevel=...` |

The subject list is in `backend/data/subjects.json`. Set `PORT` to use a port
other than 8080.

## Course

Mobile Application Development, Flutter 3.47.7.
