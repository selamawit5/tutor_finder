# Tutor Finder — Final Presentation

12 minutes + 5 minutes questions · 8 slides · every member speaks

---

## 1. Problem and users

- Students who struggle with a course don't know who can help them
- Good tutors (graduates and current students) have no easy way to reach them
- Parents want trusted tutors with clear prices and free times
- **Tutor Finder:** search, book, and review tutors in one app

*Speaker: TODO*

---

## 2. Live demo

1. Sign up as a student → Find Tutors
2. Search + filter (Skills) → restart → filters come back
3. Ask AI → consent dialog → Local vs Live AI
4. Book a tutor → tutor accepts → completes → student reviews
5. Tutor edits profile + takes a photo
6. **Error case:** turn off the network / stop the REST server → error + Retry

Backup: screen recording if the demo fails

*Speaker: TODO*

---

## 3. Architecture

- Feature-first: `lib/features/{auth,tutors,bookings,reviews}/{domain,data,presentation}`
- Screens → Riverpod providers → repository interfaces → data sources
- Data sources: Firebase Auth, Cloud Firestore, drift cache, shared_preferences,
  shelf REST backend (subjects + AI), Firebase Storage (photos)
- Diagram: see `README.md` → Architecture

*Speaker: TODO*

---

## 4. Code we are proud of / would change

- **Proud:** `CachedTutorRepository` — Firestore first, drift cache when offline,
  behind the same `TutorRepository` interface
- **Would change:** TODO (e.g. move photo upload behind a repository interface;
  better permission recovery that opens settings)

*Speaker: TODO*

---

## 5. Device feature and AI feature

- **Camera:** tutor profile photo; cancelling changes nothing, and denied access,
  no camera and upload failure
  each show a clear message
- **AI:** problem description → subject + tutors
  - Consent dialog on first use; choice saved and changeable
  - Local keyword matching when Live AI is off or the backend fails
  - Disclosure on every result: Live AI or Local

*Speaker: TODO*

---

## 6. Testing and process

- Unit + widget tests for providers, repositories (including failure paths) and screens
- 5 integration tests: sign-up, filter restore after restart, AI consent,
  booking → review, edit profile
- Firestore security rules tested on the emulator
- GitHub Actions: analyze, format, tests, coverage (app ≥ 60 %, backend ≥ 80 %)
- Every change through a pull request reviewed by another member

*Speaker: TODO*

---

## 7. Release

- Two flavours: `development` (emulators, local REST) and `production`
- App icon, splash screen, version number
- Signed production APK attached to the `final` release
- `PRIVACY.md` data-safety table, `ACCESSIBILITY.md` check

*Speaker: TODO*

---

## 8. Reflection

- What we learned: TODO
- What we would do differently: TODO (e.g. start CI and integration tests earlier)
- AI use: drafts for code, tests and docs; we ran, reviewed and fixed every
  change (see `AI_USAGE.md`, including errors we found)

*Speaker: TODO*
