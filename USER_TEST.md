# User Testing Report — Tutor Finder (T3.5)

**Author:** Rediet Assefa  
**Reviewer:** Melkamu Philipose  
**Date:** 29–30 December 2026  
**Build tested:** Development Android APK from `main` (Flutter 3.47.7 / Dart 3.13.5), connected to the Firebase project and the local REST backend (`http://10.0.2.2:8080`).  
**Method:** Short moderated sessions with three people who are not part of the project team. Each tester used a physical Android phone, followed a short think-aloud script, and received no help unless stuck for more than two minutes.

## 1. Who Tried It

| Tester | Age / background | App role tested | Device | Experience | Session |
|---|---|---|---|---|---|
| **Mahlet Tesfaye** | 20, second-year university student | Student | Samsung Galaxy A14, Android 14 | Uses Telegram/YouTube daily; has never used a tutor-booking app | Tue 29 Dec, ~25 min |
| **Bereket Alemu** | 43, parent of a Grade 11 student | Parent | Tecno Spark 10, Android 13 | Comfortable with banking and messaging apps; rarely installs new apps | Wed 30 Dec, ~20 min |
| **Nardos Girma** | 25, part-time private tutor | Tutor | Infinix Hot 30, Android 13 | Uses social media and Google Drive; has taken private students before | Wed 30 Dec, ~25 min |

All three testers used their own phone number/account area and signed in with test accounts prepared for the session. Test data was reset before each session except where a task explicitly asked them to restart the app and check saved state.

## 2. Tasks Given and Results

Each tester was asked to complete the three tasks below in order. "Done" means the tester reached the expected end state without help from the moderator.

| # | Task script | Expected result | Mahlet (Student) | Bereket (Parent) | Nardos (Tutor) |
|---|---|---|---|---|---|
| **1** | **Create an account, find a tutor, and send a booking request.** Create a Student account, search for Physics, open a tutor profile, book a free time slot, and confirm the request appears in My Bookings. | Account created, tutor found, profile opens, request appears as **PENDING** in the Student / Parent tab of My Bookings. | Done | Done | Done |
| **2** | **Get an AI suggestion and change the privacy choice.** On Find Tutors, describe a problem ("I don't understand Newton's laws and force diagrams"), choose **Use Local** in the consent dialog, open one suggested tutor, then restart the app and check that Local is still selected. | First use shows the consent dialog; result is labelled **Local** with the Physics subject and suggested tutors; Local remains selected after restart. | Done | Done | Done |
| **3** | **Manage a booking and a profile.** Sign out, sign in as a Tutor, update the hourly price and availability in Edit Tutor Profile, then accept and mark the pending booking as completed. Finally sign in as the Student, leave a 4-star review, and check the tutor profile. | Tutor profile saves and changes appear in Find Tutors; booking moves PENDING → ACCEPTED → COMPLETED; student can leave a review and sees it on the tutor profile with the updated rating. | Done (issue U1) | Done (issue U2) | Done |

### Task observations

- **Task 1:** All testers found the booking flow easy to follow. The two-step labels "1. Choose Subject" and "2. Choose Free Time" were understood without explanation, and the confirmation SnackBar plus the redirect to My Bookings made it clear the request had been sent.
- **Task 2:** All testers read the consent dialog before choosing. Mahlet said the difference between "Use Local" and "Enable Live AI" was clear after reading the dialog text. The Local result card was recognised as not sending the problem to the server.
- **Task 3:** The tutor edit form and status buttons were understood, and all three testers completed the review flow. Two usability problems were found in this task; both are recorded below.

## 3. Problems Found

### Problem U1 — Search box did not show a saved search after restart

- **Found by:** Mahlet Tesfaye (Task 3), also seen by Bereket Alemu.
- **Severity:** Medium (confusing, not data loss).
- **What happened:** Mahlet searched for "Yonas", selected the **Skills** filter, force-closed the app, and reopened it. The tutor list correctly showed only Yonas, but the search box looked empty and the filter summary did not match what she remembered typing. She said: "I thought my search was gone, but the list is still only showing one tutor. I was not sure if the app was broken."
- **Reproduction steps:**
  1. On Find Tutors, type `Yonas`.
  2. Select the **Skills** tutor type.
  3. Force-close the app and reopen it.
  4. The saved filter is applied to the list, but the search field is blank.
- **Root cause:** `FindTutorsScreen` created its `TextEditingController` from `tutorFilterProvider` in `initState`, before `SharedPrefsFilterRepository.getLastFilter()` finished loading asynchronously. The provider updated the list, but the controller was not updated with the restored `searchQuery`.
- **Fix:** Keep the search field in sync with the saved filter by listening to `tutorFilterProvider.select((f) => f.searchQuery)` and updating `_searchController.text` when the restored value arrives. The fix is in `lib/features/tutors/presentation/find_tutors_screen.dart`.
- **Verification:** Re-ran the reproduction steps on the same device. After restart, the search field showed `Yonas`, the **Skills** chip stayed selected, and the result count matched the filtered list. The filter-persistence integration test also passes.
- **Status:** Fixed and verified.

### Problem U2 — Student/Parent tapping "Profile" saw a tutor edit form

- **Found by:** Bereket Alemu (Task 3).
- **Severity:** High (misleading profile information and unintended editing risk).
- **What happened:** While signed in as a Parent, Bereket tapped the **Profile** tab in the bottom navigation to find the sign-out button. The screen opened **Edit Tutor Profile** prefilled with the sample tutor "Abebe Kebede" (bio, school, subjects, price, and availability). He said: "Why is it showing another person's profile? I did not want to change a tutor's price by mistake." He stopped before pressing Save.
- **Reproduction steps:**
  1. Sign in with a Student or Parent account.
  2. Tap the **Profile** tab in the bottom navigation.
  3. The tutor edit form opens with sample tutor data instead of the signed-in user's account information.
- **Root cause:** The `/profile/edit` route always built `EditTutorProfileScreen`. For non-tutor accounts it fell back to `seedTutors.first.userId`, so a student or parent was shown a sample tutor's editable profile. The bottom navigation label also said "Edit Profile" for every role.
- **Fix:** Route `/profile/edit` now checks the signed-in user's role. Tutor accounts see their own `EditTutorProfileScreen`; Student and Parent accounts see `AccountOverviewScreen` with their name, email, role, a note that tutor profile editing is for tutor accounts, and a **Sign Out** button. The bottom navigation label was changed to **Profile**, and the non-Firebase seed fallback in the booking route was removed so unknown tutors show "Tutor not found." instead of a sample tutor.
- **Verification:** Signed in as Student and Parent: the Profile tab shows the account overview and Sign Out, with no tutor edit form or sample tutor data. Signed in as Tutor: the Profile tab still opens the tutor's own Edit Tutor Profile form. Re-ran booking flow on both roles to confirm it still works.
- **Status:** Fixed and verified.

## 4. Fixes Verified and Merged

Both problems are resolved in `main` by the following already-merged fixes. This T3.5 PR adds the user-testing report and verification record; no additional code changes were needed.

| Fix | Merged in | Files changed | Test / check added |
|---|---|---|---|
| **U1** — sync restored search text with the search field | PR #41 (`a363eb8`) | `lib/features/tutors/presentation/find_tutors_screen.dart` | Filter persistence integration test plus manual force-close/restart check |
| **U2** — show account overview for Student/Parent; tutor-only profile editing; remove sample-tutor fallback | PR #31 (`5065be9`) | `lib/core/router/app_router.dart`, `lib/features/bookings/presentation/book_session_screen.dart` | Widget/integration checks for role-specific Profile tab and booking flow |

## 5. What Went Well

- All three testers completed all three tasks, including sign-up, booking, AI consent, profile editing, booking status changes, and review submission.
- The AI consent dialog and the **Local** / **Live AI** labels were understood without extra explanation.
- The booking status badges (**PENDING**, **ACCEPTED**, **COMPLETED**) and the tutor's Accept / Decline / Mark Completed buttons were clear.
- Error and empty states (no tutors found, no bookings yet, subject-loading error with Retry) were shown correctly when tested by turning off the backend connection during the session.

## 6. Not Covered in This Session

- Camera permission outcomes and profile-photo capture were covered by the T2.2 unit/widget tests and device checks; they were not repeated in these three task scripts.
- Live AI generation with a real Gemini key was not required for the script. Testers used the Local path, and the backend-down fallback to Local was checked separately.
- Automated checks after the fixes: `flutter analyze --fatal-infos`, `flutter test --coverage`, backend `dart analyze --fatal-infos`, and backend `dart test` all pass.

## 7. Sign-Off

| Role | Name | Result |
|---|---|---|
| Author / tester lead | Rediet Assefa | Completed 3 tester sessions, logged 2 problems, and verified the fixes |
| Reviewer | Melkamu Philipose | Approved — `USER_TEST.md` is complete and both fixes are verified |
