# Architectural & Engineering Decisions

## ADR-001: Repository Interfaces and Riverpod Providers

- **Status:** Accepted

- **Context:** The application uses multiple data sources, including
  Firebase Authentication, Cloud Firestore, Drift, SharedPreferences,
  and REST services.

- **Decision:** Keep presentation layers dependent on repository and
  service interfaces exposed through Riverpod providers rather than
  directly accessing concrete data sources.

- **Rationale:** This separates UI behavior from data implementation,
  supports isolated testing, and allows implementations to be replaced
  without unnecessarily changing presentation code.

## ADR-002: Separate Local Persistence Responsibilities

- **Status:** Accepted

- **Context:** Tutor profiles need structured local caching, while
  search preferences and AI consent require lightweight local storage.

- **Decision:** Use Drift for cached tutor profiles and SharedPreferences
  for search/filter preferences and AI consent.

- **Rationale:** Drift supports structured tutor caching and retrieval.
  SharedPreferences is suitable for small key-value settings that
  must persist across application restarts.

## ADR-003: Explicit Consent for Live AI Suggestions

- **Status:** Accepted

- **Context:** Live AI suggestions send a student's problem description
  and available subject names to the configured backend and AI service.

- **Decision:** Require explicit user consent before using Live AI.
  When consent is declined, use local keyword-based suggestions.
  When a network failure occurs, fall back to local suggestions.

- **Rationale:** This gives users control over optional AI data sharing
  while preserving local suggestions when Live AI is declined or a
  network failure prevents the request.

## ADR-004: Opt-in Firebase Emulator Configuration

- **Status:** Accepted

- **Context:** Development and testing may require Firebase emulators,
  while ordinary application runs should use the Firebase project
  configured for the application.

- **Decision:** Control emulator usage through the
  `USE_FIREBASE_EMULATORS` Dart environment setting. Emulator usage
  defaults to disabled and can be enabled explicitly for development.

- **Rationale:** This prevents ordinary application runs from
  unintentionally depending on locally running emulators and makes
  emulator testing an explicit configuration choice.

## ADR-005: Firestore Security Rules for Cloud Data Access

- **Status:** Accepted

- **Context:** Account profiles, tutor profiles, bookings, and reviews
  are stored in Cloud Firestore and require different access policies.

- **Decision:** Enforce collection-specific validation and access
  restrictions through `firestore.rules`.

- **Rationale:** The rules restrict account profile access, control
  tutor profile writes, limit booking access to participants, and
  restrict review creation and deletion according to the associated
  booking and reviewer.

## ADR-006: Remote Tutor Repository with Local Cache Fallback

- **Status:** Accepted

- **Context:** Tutor profiles are stored remotely in Firestore, but
  users may need previously cached tutor information when remote
  access is unavailable.

- **Decision:** Use the Firestore tutor repository through a cached
  repository that stores tutor profiles locally with Drift and can
  retrieve cached profiles when remote requests fail.

- **Rationale:** This improves repeat access to tutor information and
  provides a limited fallback when the remote service is unavailable.
  The local cache is not treated as a replacement for the remote
  source of truth.
