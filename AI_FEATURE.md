# AI Tutor Suggestions (US8)

## Overview
Tutor Finder suggests subjects and tutors based on a student learning problem.

Two modes are supported:
- **Live AI:** Sends the problem and subject names to the Dart Shelf backend for a Gemini suggestion.
- **Local:** Uses on-device keyword matching without sending the problem to the AI backend.

## Consent and privacy
- First use displays a consent dialog.
- Students choose Enable Live AI or Use Local.
- The choice is saved using SharedPreferences.
- The preference can be changed later.
- Declining consent prevents Live AI requests.
- Only the problem description and subject names are sent to the backend.
- Name, email, and tutor profile information are not included.
- The Gemini API key stays on the backend.

## API contract
Endpoint: `POST /ai/suggest`

Request fields: `problem` and `subjects`.

Response fields: `subjectName` and `reason`.

Flutter matches the returned subject against available subjects and finds tutors locally.

## Backend configuration
Run from the backend directory:
```bash
dart pub get
dart run bin/server.dart
```

- `GEMINI_API_KEY`: required for Live AI.
- `GEMINI_MODEL`: optional model override.
- `PORT`: optional server port; defaults to 8080.

Never commit API keys.

## Flutter configuration
Default Android emulator URL: `http://10.0.2.2:8080`

Override with `--dart-define=REST_BASE_URL=http://<host>:<port>`.

## Fallback behavior
- Declined or disabled Live AI uses local keyword matching.
- Backend network errors fall back to local suggestions.
- Results are labelled Live AI or Local.
- The interface discloses whether the problem was sent to the backend.

## Verification
Tests cover local matching, REST requests and responses, network errors, consent persistence, backend validation, and upstream AI failures.
