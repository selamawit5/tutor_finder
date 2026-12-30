# Privacy Policy & Data Safety — Tutor Finder

Last updated: December 31, 2026

## Overview

Tutor Finder is an academic tutoring application prototype. It uses
Firebase services for authentication and cloud data, local storage
for selected preferences and cached tutor profiles, and an optional
consent-based AI suggestion feature.

Users should avoid entering passwords belonging to other services,
financial account details, government identification numbers, or
other highly sensitive information.

## Data Safety Summary

| Data Category | Storage / Service | Purpose | Sharing / Third Parties | Retention & Controls |
|---|---|---|---|---|
| Account and Authentication | Firebase Authentication | Registration, sign-in, and session management | Google Firebase Authentication | Authentication credentials and sessions are managed by Firebase Authentication. |
| User Profiles and Roles | Cloud Firestore (`users/{uid}`) | Store basic account profile and role information | Google Firebase Firestore | Firestore rules restrict access and permitted profile updates to the account owner. |
| Tutor Profiles | Cloud Firestore (`tutorProfiles/{uid}`) | Store tutor profile information, subjects, availability, pricing, ratings, and photo URLs | Google Firebase Firestore | Profiles are publicly readable; writes are controlled by Firestore security rules. |
| Bookings | Cloud Firestore (`bookings/{id}`) | Create and manage tutoring requests and booking status | Google Firebase Firestore | Access is restricted to booking participants, with permitted status updates enforced by Firestore rules. |
| Reviews and Ratings | Cloud Firestore (`reviews`) and `tutorProfiles` | Store feedback and maintain tutor rating summaries | Google Firebase Firestore | Reviews are publicly readable; creation and deletion are restricted by Firestore rules. |
| Cached Tutor Profiles | Drift (local SQLite database) | Cache tutor profiles for faster access and fallback when remote access fails | The local cache itself is stored on the device | Stored locally and subject to application data removal. |
| Search and Filter Preferences | SharedPreferences | Persist search and filter selections | None; local device storage | Stored locally and removable by clearing application data. |
| AI Consent Preference | SharedPreferences | Remember whether the user has enabled Live AI suggestions | None; local device storage | Stored locally as an application preference. |
| AI Suggestion Requests | Dart Shelf backend and its configured AI service | Generate optional subject suggestions from a student's learning problem | The problem description and available subject names are sent to the backend only after explicit consent. | Declining consent uses local suggestions. Network failures trigger a local fallback. |
| Camera | No camera implementation or camera permission identified in the inspected application code and Android manifests | No camera capture functionality identified | No camera data transmission identified | The inspected Android manifests do not declare camera permission. |

## AI Suggestions and Data Sharing

Tutor Finder supports local suggestions and optional Live AI suggestions.

When the user does not enable Live AI, the application uses local
keyword-based suggestions.

When the user explicitly enables Live AI, the application sends the
problem description and available subject names to the Dart Shelf
backend through the `/ai/suggest` endpoint. The backend handles the
configured AI service request.

Tutor profiles are not sent as part of the AI suggestion request.

If the user declines consent, Live AI is not used. If a network
failure occurs, the application falls back to local suggestions.

The AI consent preference is stored locally using SharedPreferences.
Users can change their preference through the application's AI
consent controls.

## Local and Cloud Storage

Firebase Authentication manages authentication credentials and
sessions. Cloud Firestore stores account profiles, tutor profiles,
bookings, and reviews.

Drift uses a local SQLite database to cache tutor profiles. The
application can use cached tutor information when remote access
fails and cached information is available.

SharedPreferences stores search/filter preferences and the AI
consent choice on the device.

## Access Controls

Firestore security rules define access to the application's cloud
collections:

- `users`: account owners can read their profiles and make permitted
  profile updates.
- `tutorProfiles`: profiles are publicly readable; writes are restricted
  by the configured rules.
- `bookings`: booking participants can read bookings and make permitted
  status updates.
- `reviews`: reviews are publicly readable; creation is restricted to
  the requester of the associated completed booking, and deletion is
  restricted to the reviewer.

These controls are enforced by the configured Firestore security rules.

## Permissions

The inspected Android debug and profile manifests contain Internet
permission declarations.

No camera permission declaration was identified in the inspected
Android manifests. No camera capture implementation was identified
in the inspected application code.

## Data Removal and Limitations

The application does not currently provide a dedicated deletion
interface for every category of information.

Local preferences and cached data may be removed by clearing the
application's data. Cloud account and database records require
appropriate Firebase-side deletion handling.

Tutor Finder is an academic prototype and has not been represented
as a fully audited production service. Users should avoid submitting
highly sensitive personal information.

## Policy Changes

This document should be updated when application features, data
collection, storage mechanisms, permissions, or third-party services
change.
