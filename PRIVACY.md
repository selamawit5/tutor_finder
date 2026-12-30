# Privacy Policy & Data Safety — Tutor Finder

Last updated: December 30, 2026

## Data Safety Summary

| Data Category | Storage / Service | Purpose | Sharing / Third Parties | Retention & Controls |
| :--- | :--- | :--- | :--- | :--- |
| Account & Auth Identifiers | Firebase Authentication | User sign-in, session management, and access control | Google Firebase (Auth) | Managed via Firebase Auth; sign out / account deletion per project config |
| User Profiles & Roles | Cloud Firestore (`users/{uid}`) | Store basic account profile and role metadata | Google Firebase (Firestore) | Governed by `firestore.rules` (owner/authorized access) |
| Tutor Profiles & Media | Cloud Firestore (`tutorProfiles/{uid}`), Camera (`CAMERA` permission) | Display tutor listings and capture/attach profile photos | Google Firebase (Firestore) | Photo capture requires explicit runtime permission; user-editable profile |
| Bookings | Cloud Firestore (`bookings/{id}`) | Create, accept, refuse, and track tutoring sessions | Google Firebase (Firestore) | Governed by `firestore.rules` for participating parties |
| Reviews & Ratings | Cloud Firestore (`reviews/{bookingId}`) | Publish post-session feedback tied to bookings | Google Firebase (Firestore) | Governed by `firestore.rules` |
| Cached Tutors & Offline Data | Drift (local SQLite) | Offline reading and faster repeat loads | None (local device only) | Cleared/refreshed on sync or app data clear |
| Search & Filter Preferences | `SharedPreferences` (`SharedPrefsFilterRepository`) | Persist subject/filter selections across restarts | None (local device only) | Updated on filter change; cleared on app data clear |
| AI Suggestions | `AiSuggestionService` (consent-gated) | Optional tutor/subject recommendations | Only if user explicitly consents (per `AI_FEATURE.md`) | Explicit consent dialog/toggle; offline/declined fallback without sending prompts |

## Verification Notes
- Confirm that no production provider still references in-memory bookings/reviews stores (resolving the M2 `PRIVACY.md` mismatch).
- Confirm `android/app/src/main/AndroidManifest.xml` (including flavour manifests, if present) matches the camera and network permissions listed above.
- Confirm AI prompt payloads, consent state, and disclosure badges match `AI_FEATURE.md`.
