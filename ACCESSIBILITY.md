# Accessibility Audit — Tutor Finder

**Target toolchain:** Flutter 3.47.7 / Dart 3.13.5  
**Target widths tested:** 360 px (mobile) and 900 px (tablet/wide)  
**Screens in scope:** Sign In / Sign Up, Find Tutors, Tutor Profile, Book Session, My Bookings, Edit Tutor Profile, Leave Review, Account Overview (`AccountOverviewScreen`), and `_AppShell` navigation  
**Review criteria:** Icon-only button labels, semantic labels, focus order, colour contrast, touch targets (>= 48x48 dp), text scaling, and zero overflow at 360 px / 900 px.

## Checklist Status (`PASS` / `NOT YET`)

| # | Screen / Scope | Check | Status | Finding & Evidence | Who Is Affected |
|---|---|---|---|---|---|
| 1 | All screens & `_AppShell` | Icon-only button labels | **PASS** | Automated test in `test/core/data/theme/responsive_and_a11y_test.dart` verifies every `IconButton` defines a non-empty `tooltip`. | Screen-reader users |
| 2 | Find Tutors | Labels & semantics | **PASS** | Search field, subject/type/grade filters, AI suggestion consent toggle/disclosure, and tutor cards expose clear text labels. | Screen-reader users |
| 3 | Find Tutors | Focus order | **NOT YET** | Standard top-to-bottom `ListView` order is used; manual keyboard/TalkBack traversal on a physical screen reader remains to be verified. | Screen-reader and keyboard users |
| 4 | Tutor Profile | Labels & actions | **PASS** | Profile stats, subjects, availability, reviews, and "Book this tutor" button have clear visible text labels. | Screen-reader users |
| 5 | All screens | Colour and contrast | **PASS** | Material 3 light and dark `ColorScheme` (`AppTheme`) and `AppStatusColors` pair booking status colours with icons and uppercase text labels. | Users with colour-vision differences |
| 6 | All screens | Touch targets | **PASS** | `AppTheme` enforces `minimumSize: Size(48, 48)` on `FilledButton`, `OutlinedButton`, `TextButton`, and `IconButton`. | Users with motor difficulties |
| 7 | All screens | Text scaling (no clipping) | **PASS** | All 8 screens passed `responsive_and_a11y_test.dart` under `TextScaler.linear(1.3)` with zero clipping or overflow (`Wrap` used for ratings/chips/actions). | Users needing larger text |
| 8 | All screens & `_AppShell` | Zero overflow at 360 px & 900 px | **PASS** | Automated widget tests pass at both `Size(360, 800)` (`NavigationBar`) and `Size(900, 800)` (`NavigationRail` + `ResponsiveBody`) with zero exceptions. | Mobile & tablet users |
| 9 | Sign In, Book Session, My Bookings, Edit Profile, Leave Review, Account Overview | Full-screen audit | **PASS** | Expanded audit and automated layout/tooltip tests cover all 7 proposed screens plus `AccountOverviewScreen` and `_AppShell`. | All users |

## Automated Accessibility Tests

- **Status:** **PASS** — `test/core/data/theme/responsive_and_a11y_test.dart` verifies zero overflow at `360x800` and `900x800` (`1.3x` text scale), responsive `NavigationBar`/`NavigationRail` switching, and non-empty `tooltip` labels on every `IconButton`.

---

## M1 UI State Audit (Archived from `c1aea74`)

The following M1 screens and supporting providers were inspected for loading, error, empty, success, validation, and action-feedback states.

### Authentication

- Sign-in and sign-up provide submitting feedback and error SnackBars.
- Basic name and email validation is handled by the in-memory repository.
- Demo login now includes `isSubmitting` loading and double-tap protection.

### Bookings

- My Bookings provides loading, error, empty, and signed-out states, plus per-booking loading state on Accept/Decline/Mark Completed.
- Book Session shows loading, error + Retry, missing-tutor, and sign-in-required states in Firebase mode.

### Reviews

- Review submission provides validation, loading, error, success, duplicate-review, and retry feedback.
- `reviewBookingProvider` reads `bookingsProvider` first with `seedBookings` fallback for isolated tests.

### Tutors

- Find Tutors provides loading, error, empty, and successful results states.
- Edit Tutor Profile provides validation, saving, success, error, and tutor-not-found states.
- Tutor Profile distinguishes loading and error + Retry from tutor-not-found, and includes a Retry action for review-loading errors.
- AI Suggestion Box provides loading, error, retry, consent dialog/toggle, Live/Local disclosure, and fallback states.

**Audit status:** Code inspection and final automated responsive/tooltip checks completed.