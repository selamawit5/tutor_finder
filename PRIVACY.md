# Privacy Policy and Data Safety — Tutor Finder

## 1. Who We Are

Tutor Finder is an academic tutoring marketplace prototype developed as a
student project by our group at Addis Ababa University.

For questions about this policy or the handling of project information, contact:

**Email:** redinaagt@gmail.com

This application is an academic prototype, not a fully audited production
banking, payment, or identity-verification service.

## 2. Information the App Handles

Depending on the feature being used, Tutor Finder handles:

- **Name and email address:** Used for account registration and sign-in.
- **User role:** Identifies whether an account is a student, parent, or tutor.
- **Tutor profile information:** Includes biography, education status, school,
  field of study, subjects, hourly price, availability, and profile photo.
- **Booking information:** Includes booking details and booking status.
- **Review information:** Includes ratings and written comments.
- **Search and filter information:** Used to find tutors and filter results.

Users should not submit passwords belonging to other services, financial
account details, government identification numbers, or other highly sensitive
information.

## 3. Why We Use This Information

Information is used to demonstrate and support the application's features:

- Account information supports registration, sign-in, and user-role management.
- Tutor profile information supports tutor discovery and profile management.
- Booking information supports demonstration booking workflows.
- Reviews support tutor ratings and feedback.
- Search and filter information helps users find suitable tutors.

## 4. Storage, Authentication, and Third-Party Services

The Firebase-enabled application initializes Firebase Authentication and
Cloud Firestore.

Firebase Authentication handles account registration and sign-in. Account
profile information is stored in the Firestore `users` collection.

Tutor profile information is stored in the Firestore `tutorProfiles`
collection.

Firebase services therefore process account and tutor-profile information
when the Firebase-enabled application is running. Firebase Authentication
credentials are handled by Firebase Authentication and are not stored as
ordinary profile fields in the application's Firestore user document.

Other application features may use in-memory repositories and sample data.
Booking, review, and search/filter information should not be assumed to be
persistently stored in Firebase unless their active repositories are changed
to use a remote service.

The project also contains local Drift and SharedPreferences components.
Their presence in the project does not by itself mean that all application
information is stored through those components.

Firebase data handling is also subject to the applicable Google and Firebase
privacy terms.

## 5. What Leaves the Device

Account registration and sign-in communicate with Firebase Authentication.
User and tutor profile operations communicate with Cloud Firestore.

The current AI tutor suggestion feature uses local keyword matching. No
external AI service receiving user search text has been identified in the
implementation described by this policy.

The Android debug and profile manifests request Internet access. This
permission allows network access; it does not by itself mean that personal
information is collected or transmitted.

## 6. Data-Safety Summary

| Data | Handling | Purpose | Service or storage |
|---|---|---|---|
| Name and email address | Transmitted for authentication; profile information stored remotely | Account registration and sign-in | Firebase Authentication and Firestore `users` |
| Password | Handled by authentication service | Account authentication | Firebase Authentication |
| User role | Stored in account profile | Identify account type | Firestore `users` |
| Tutor profile information | Stored remotely | Tutor discovery and profile management | Firestore `tutorProfiles` |
| Booking information | Managed by the application's booking feature | Demonstration bookings | In-memory repository |
| Review information | Managed by the application's review feature | Ratings and feedback | In-memory repository |
| Search and filter information | Used by the application | Find suitable tutors | Application state / local handling |

Information handled by Firebase is subject to the security rules and
configuration of the Firebase project. Information held only in memory may
be cleared when the application process ends.

## 7. Permissions

| Permission | Purpose |
|---|---|
| `android.permission.INTERNET` in debug and profile manifests | Allows network access for development, profiling, and Firebase communication. |

The permission itself does not provide personal information. The merged
release manifest should be checked separately before making claims about
release-build permissions.

## 8. Data Removal and Questions

The application may not provide a dedicated deletion interface for every
category of information.

Information held only in memory may be cleared when the application process
ends. Firebase-backed account and profile information requires appropriate
Firebase account and database deletion handling.

For questions about project data or this policy, contact the project team
using the email address above.

## 9. Security and Limitations

This is an academic prototype and has not been represented as a fully audited
production service. Users should avoid entering sensitive personal information.

The application should access only information permitted by its authentication
and Firestore security rules.

## 10. Changes to This Policy

This policy should be updated when the application's features, data collection,
storage mechanisms, or third-party services change.