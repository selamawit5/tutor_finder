# Accessibility Audit — Tutor Finder

**Target toolchain:** Flutter 3.47.7 / Dart 3.13.5  
**Target widths tested:** 360 px (mobile) and 900 px (tablet/wide)  
**Screens in scope:** Sign In / Sign Up, Find Tutors, Tutor Profile, Book Session, My Bookings, Edit Tutor Profile, Leave Review  
**Review criteria:** Icon-only button labels, semantic labels, focus order, colour contrast, touch targets (>= 48x48 dp), text scaling, and zero overflow at 360 px / 900 px.

## Checklist Status (`PASS` / `NOT YET`)

| # | Screen / Scope | Check | Status | Finding & Plan | Who Is Affected |
|---|---|---|---|---|---|
| 1 | All 7 screens | Icon-only button labels | **NOT YET** | Audit every `IconButton` and icon-only clickable control to ensure a `tooltip` or `Semantics(label: ...)` is set. | Screen-reader users |
| 2 | Find Tutors | Labels & semantics | **NOT YET** | Search field, subject/type/grade filters, AI suggestion box, and tutor cards need semantic label verification. | Screen-reader users |
| 3 | Find Tutors | Focus order | **NOT YET** | Verify logical reading/tab order across search, filters, AI box, tutor cards, and actions. | Screen-reader and keyboard users |
| 4 | Tutor Profile | Labels & actions | **NOT YET** | Verify profile details, ratings, availability slots, and "Book Session" action are announced clearly. | Screen-reader users |
| 5 | All 7 screens | Colour and contrast | **NOT YET** | Verify Material 3 theme contrast and ensure status (booking status, ratings, errors) uses text/icons in addition to colour. | Users with colour-vision differences |
| 6 | All 7 screens | Touch targets | **NOT YET** | Verify interactive chips, buttons, and icon controls meet minimum 48x48 dp touch targets. | Users with motor difficulties |
| 7 | All 7 screens | Text scaling (no clipping) | **NOT YET** | Test layouts at larger system text scale factors (e.g., 1.3x–1.5x) to ensure no clipped or hidden text. | Users needing larger text |
| 8 | All 7 screens | Zero overflow at 360 px & 900 px | **NOT YET** | Verify responsive layouts and add automated widget tests at `Size(360, 800)` and `Size(900, 800)`. | Mobile & tablet users |
| 9 | Sign In, Book Session, My Bookings, Edit Profile, Leave Review | Full-screen audit | **NOT YET** | Expand first-pass audit from 2 screens to all 7 app screens after final theme and feature updates. | All users |

## Automated Accessibility Tests

- **Status:** **NOT YET** (Scheduled for Phase 2 / Phase 3 widget tests: icon-button label check, contrast/semantics guideline checks, and 360 px / 900 px overflow checks).

## Next Actions Before Final Submission

1. Complete Theme, responsive (`360 px` / `900 px`), and icon-button label fixes across all 7 screens.
2. Run automated accessibility and overflow widget tests.
