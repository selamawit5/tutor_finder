# Accessibility Audit — Tutor Finder

**Target toolchain:** Flutter 3.47.7 / Dart 3.13.5  
**Target widths to test:** 360 px (mobile) and 900 px (tablet/wide)  
**Screens in scope:** Sign In / Sign Up, Find Tutors, Tutor Profile, Book Session, My Bookings, Edit Tutor Profile, Leave Review, Account Overview (`_AccountOverviewScreen`), and `_AppShell` navigation  
**Review criteria:** Icon-only button labels, semantic labels, focus order, colour contrast, touch targets (>= 48x48 dp), text scaling, and zero overflow at 360 px / 900 px.

## Checklist Status (`PASS` / `NOT YET`)

| # | Screen / Scope | Check | Status | Finding & Plan | Who Is Affected |
|---|---|---|---|---|---|
| 1 | All screens & `_AppShell` | Icon-only button labels | **NOT YET** | Audit every `IconButton` and icon-only clickable control (plus upcoming T2.2/T2.3 UI) to ensure a `tooltip` or `Semantics(label: ...)` is set. | Screen-reader users |
| 2 | Find Tutors | Labels & semantics | **NOT YET** | Search field, subject/type/grade filters, AI suggestion box, and tutor cards need semantic label verification. | Screen-reader users |
| 3 | Find Tutors | Focus order | **NOT YET** | Verify logical reading/tab order across search, filters, AI box, tutor cards, and actions. | Screen-reader and keyboard users |
| 4 | Tutor Profile | Labels & actions | **NOT YET** | Verify profile details, ratings, availability slots, and "Book this tutor" action are announced clearly. | Screen-reader users |
| 5 | All screens | Colour and contrast | **NOT YET** | Verify Material 3 theme contrast and ensure status (booking status, ratings, errors) uses text/icons in addition to colour. | Users with colour-vision differences |
| 6 | All screens | Touch targets | **NOT YET** | Verify interactive chips, buttons, and icon controls meet minimum 48x48 dp touch targets. | Users with motor difficulties |
| 7 | All screens | Text scaling (no clipping) | **NOT YET** | Test layouts at larger text scale factors (e.g., 1.3x–1.5x) to ensure no clipped or hidden text. | Users needing larger text |
| 8 | All screens & `_AppShell` | Zero overflow at 360 px & 900 px | **NOT YET** | Verify responsive layouts and add automated widget tests at `Size(360, 800)` and `Size(900, 800)`. | Mobile & tablet users |
| 9 | Sign In, Book Session, My Bookings, Edit Profile, Leave Review, Account Overview | Full-screen audit | **NOT YET** | Expand first-pass audit to all app screens after final theme and feature updates. | All users |

## Automated Accessibility Tests

- **Status:** **NOT YET** (Scheduled for T2.1 widget tests: icon-button tooltip checks and 360 px / 900 px overflow checks).

## Next Actions Before Final Submission

1. Complete Theme, responsive (`360 px` / `900 px`), and icon-button label fixes across all screens and `_AppShell`.
2. Run automated accessibility and overflow widget tests.
3. Re-verify every row above and update `NOT YET` to `PASS` with test evidence before tagging `final`.

---

## M1 UI State Audit (Archived from `c1aea74`)

The following M1 screens and supporting providers were inspected for loading, error, empty, success, validation, and action-feedback states.

### Authentication

- Sign-in and sign-up provide submitting feedback and error SnackBars.
- Basic name and email validation is handled by the in-memory repository.
- Demo login does not have its own loading state or repeated-tap protection.

### Bookings

- My Bookings provides loading, error, empty, and signed-out states.
- Booking creation and booking status actions lack clear progress and error feedback.
- Booking screen does not clearly handle missing tutors or empty subject/availability data.

### Reviews

- Review submission provides validation, loading, error, success, duplicate-review, and retry feedback.
- Review booking lookup currently uses `seedBookings`; integration with the active bookings provider needs attention (`reviewBookingProvider` now reads `bookingsProvider` first with `seedBookings` fallback for isolated tests).

### Tutors

- Find Tutors provides loading, error, empty, and successful results states.
- Edit Tutor Profile provides validation, saving, success, error, and tutor-not-found states.
- Tutor Profile provides tutor-not-found and review loading, error, and empty states.
- AI Suggestion Box provides loading, error, retry, success, and no-matching-tutor states.
- `tutorByIdProvider` returns `null` while tutor data is loading as well as when a tutor is not found. This can cause a temporary misleading not-found message.
- Tutor Profile has no retry action for review-loading errors.
- Booking actions do not show a submission progress state.

### Follow-up Recommendations

1. Distinguish loading from not-found states in tutor profile lookup.
2. Add progress and error feedback to booking creation and status actions.
3. Connect review booking lookup to the active bookings provider.
4. Add retry functionality for review-loading errors.
5. Add appropriate feedback for missing subjects, availability, and tutor data.
6. Review all findings with the team before implementing changes.

**Audit status:** Code inspection completed. Findings documented for team review; fixes are being addressed across M2/Final PRs.