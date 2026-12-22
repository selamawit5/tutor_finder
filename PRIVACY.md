# Privacy Policy and Data Safety — Tutor Finder

## Privacy Policy

### 1. Who We Are

Tutor Finder is a student project developed by our group at Addis Ababa University.

If you have questions about this Privacy Policy or how Tutor Finder handles information, contact us at:

**Email:** redinaagt@gmail.com

### 2. What the App Collects

Tutor Finder currently uses sample data and in-memory repositories.

The app handles the following information while it is running:

- **Name and email address:** Used for user account and sign-in demonstrations.
- **User role:** Identifies whether the user is using the app as a student, parent, or tutor.
- **Tutor profile information:** Includes tutor name, education status, school, field of study, subjects, hourly price, and availability.
- **Booking information:** Includes booking details and booking status.
- **Review information:** Includes ratings and written comments.
- **Search and filter information:** Used to find tutors and filter available results.

The current implementation does not show these details being uploaded to a server or stored permanently.

### 3. Why We Use This Information

We use this information to demonstrate the app's main features:

- Account information supports the sign-in and user-role demonstrations.
- Tutor profile information helps users browse tutors.
- Booking information demonstrates tutor-session booking.
- Reviews help demonstrate tutor ratings and feedback.
- Search and filter information helps users find suitable tutors.

### 4. Where Information Is Stored and Who Can See It

The current app providers use in-memory repositories and sample data.

The project also contains a Drift database for cached tutor profiles and a SharedPreferences repository for tutor filters. These components have been implemented and tested, but they are not yet connected to the active app providers.

Therefore, the current app does not use these components to persist the information described in this policy. We have not identified an implemented cloud database or external service receiving this information in the code inspected so far.
### 5. What Leaves the Phone Without Being Stored

The current AI suggestion feature uses local keyword matching to suggest subjects and tutors. We have not identified an external AI service receiving user search text.

The Android debug and profile manifests request Internet access. This permission allows network access, but it does not by itself mean personal information is collected or transmitted.

### 6. How to Delete Information

The current implementation does not provide a separate permanent-data deletion feature because we have not identified persistent user-data storage.

Information held in memory may be cleared when the app process ends. Sample data is loaded again when the app starts.

For privacy questions, contact us using the email address above.

### 7. Changes to This Policy

We may update this Privacy Policy when the app's features or data handling change. The latest version will be included with the project documentation.

---

## Data-Safety Table

The following table reflects the code inspected for the current project version. "Collected" means information leaves the device.

| Data | Collected? | Why | Shared with a third party? | Optional for the user? | Encrypted in transit? | Can the user delete it? | Where in the code |
|---|---|---|---|---|---|---|---|
| Name and email address | No | Account demonstration | No identified sharing | Used for account demonstration | N/A — no transmission identified | Cleared with in-memory session | `features/auth/data/in_memory_auth_repository.dart` |
| User role | No | Identify user type | No identified sharing | Used for account demonstration | N/A — no transmission identified | Cleared with in-memory session | `features/auth/data/in_memory_auth_repository.dart` |
| Tutor profile information | No | Display tutor profiles | No identified sharing | Sample/demo data | N/A — no transmission identified | Changes are in memory | `features/tutors/data/in_memory_tutor_repository.dart` |
| Booking information | No | Manage demonstration bookings | No identified sharing | Used when booking a session | N/A — no transmission identified | Changes are in memory | `features/bookings/data/in_memory_booking_repository.dart` |
| Review information | No | Display tutor reviews | No identified sharing | Used when submitting a review | N/A — no transmission identified | Changes are in memory | `features/reviews/data/in_memory_review_repository.dart` |
| Search and filter information | No | Find suitable tutors | No identified sharing | Optional search/filter actions | N/A — no transmission identified | Cleared with in-memory session | `features/tutors/presentation/tutors_provider.dart` |

**Stays on the phone (not collected):**

- Sample user and tutor information.
- Tutor subjects and availability.
- Booking records.
- Review records.
- Search and filter state.
- Changes held in the in-memory repositories during the app session.

**Permissions and why each is needed:**

| Permission (from AndroidManifest.xml) | Used for | Data it gives the app |
|---|---|---|
| `android.permission.INTERNET` (debug and profile manifests) | Allows Internet access during development and profiling, including Flutter development tooling. | Allows network access; it does not itself provide personal information. |

The main Android manifest does not declare an explicit permission. The debug and profile manifests declare Internet permission. The merged release manifest has not yet been verified.

---

**Important note:** This policy describes the current implementation. The Drift database and SharedPreferences repository have been implemented and tested but are not yet connected to the active app providers. Update this policy and its data-safety table when these components or any external services become active.