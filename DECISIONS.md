# Architectural & Engineering Decisions

## ADR-001: Repository Interfaces Over Direct Data-Source Calls in UI
- **Status:** Accepted
- **Context:** Features span Firebase Auth, Cloud Firestore, Drift local caching, `SharedPreferences`, REST subjects, camera permissions, and AI suggestions.
- **Decision:** Keep UI/presentation layers dependent on domain repository/service interfaces and Riverpod providers rather than concrete data implementations.
- **Consequences:** Simplifies failure-path unit testing, avoids leaking backend/SDK exceptions into widgets, and allows swapping implementations safely.

## ADR-002: Split Local Persistence Between Drift and `SharedPreferences`
- **Status:** Accepted
- **Context:** The app needs relational/structured caching for tutor data alongside lightweight key-value filter state that survives restarts.
- **Decision:** Use Drift for cached tutor records and `SharedPrefsFilterRepository` (wired at startup) for search/filter preferences.
- **Consequences:** Filter state restores reliably on launch without overcomplicating simple preference writes; requires keeping cache invalidation aligned with Firestore updates.

## ADR-003: Consent-Gated AI Suggestions with Deterministic Fallback
- **Status:** Accepted
- **Context:** AI-assisted recommendations can fail offline or raise privacy concerns if triggered implicitly.
- **Decision:** Gate `AiSuggestionService` behind explicit user consent and UI disclosure, falling back to non-AI/offline behavior when declined or unavailable.
- **Consequences:** Preserves core discovery flows offline and documents clear user control in `PRIVACY.md` and `AI_FEATURE.md`.

## ADR-004: Environment Separation via Flavours & Security Rules
- **Status:** Accepted
- **Context:** Development requires emulators and local REST testing, while production requires real endpoints and strict document ownership.
- **Decision:** Separate `development` and `production` Android flavours/configs and enforce per-collection access in `firestore.rules` (`users`, `tutorProfiles`, `bookings`, `reviews`).
- **Consequences:** Reduces accidental prod writes during QA and makes emulator rule tests a repeatable CI/verification gate.
