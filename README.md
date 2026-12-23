# CampusPlace (Common-Template)

Offline-first Flutter companion helping final-year students discover placement drives, check eligibility transparently, track multi-round applications with reminders, and prepare using senior-shared experiences and notes.

## Repository Structure

| Folder | Role |
| :--- | :--- |
| `Source-Code/` | Flutter application (`pubspec.yaml`, `lib/`, `test/`). |
| `apk/` | Target directory for `CampusPlace.apk` after `flutter build apk --release`. |
| `assets/screenshots/` | Captured development screenshots. |
| `setup/` | `commit-progression-changelog-builder` skill, `AGENTS.md`, `COMMIT_COMMAND.md`, Windows keylogger source. |
| `IMPLEMENTATION_PLAN.md` | Full architecture, models, and M1–M6 milestone plan. |

## Implemented Features (`Source-Code/`)

- **Material 3 Design System (`lib/theme/app_theme.dart`):** Light and dark themes, minimum `48dp` button touch targets, and icon + text status badges (`StatusBadge`).
- **Home Dashboard & 4-Tab Navigation (`lib/screens/shell_screen.dart`, `home_dashboard_screen.dart`):** Upcoming drives, 7-day approaching deadlines, pending self-reported applications, upcoming rounds, quick actions, and clear empty states with preserved scroll/filter state.
- **Offline Drive Catalogue, Search & Filters (`lib/screens/drives_list_screen.dart`, `drive_detail_screen.dart`):** Clearly labelled sample demo drives (`DriveSourceType`), case-insensitive search by company/role, combinable filters (department, eligibility, date window, archive/expired toggle), nearest-deadline/drive-date sorting, 14-day stale-data flagging, and validated `http`/`https` external link launching (`UrlValidator`).
- **Local Academic Profile & Eligibility Engine (`lib/screens/profile_screen.dart`, `lib/services/eligibility_engine.dart`):** Optional on-device profile evaluating degree, department, graduation year, CGPA, percentage, and backlogs (`Eligible`, `Not Eligible`, `Needs Verification` with explicit reasons; CGPA and percentage are never converted or equated).
- **Application Tracking, Rounds & Local Reminders (`lib/screens/applications_screen.dart`, `application_timeline_screen.dart`, `lib/services/notification_service.dart`):** Self-reported status transitions with immutable history, duplicate-application prevention (`drive_id UNIQUE`), configurable recruitment rounds with rescheduling history, and local reminder scheduling/reschedule sync/denial handling.
- **Preparation Library & Readiness (`lib/screens/preparation_screen.dart`, `experience_form_screen.dart`, `prep_note_detail_screen.dart`, `readiness_dashboard_screen.dart`):** Senior experiences with optional consent-based attribution and `ContentGuard` (blocking emails, phone numbers, and confidential/NDA keywords), prep notes with bookmarks, private notes, reading progress, and real-record readiness totals.
- **SQLite Persistence & Privacy (`lib/repositories/database_helper.dart`, `settings_screen.dart`):** Local SQLite schema v1 with foreign keys, indexes, migration hook, and one-tap local data deletion.

## Demo Data & Sharing Limitations

- Preloaded drives, senior experiences, and prep notes are **fictional sample data** explicitly labelled as `Sample Demo Data` / `Sample Fictional Data` / `Unverified Resource`.
- Application statuses are explicitly marked as **Self-Reported**.
- No authorized backend server is configured; new senior experiences are stored in **Local Demo Mode** on the device only and are **not** shared across devices.

## Environment & Verification Status

As of `2026-12-21`, the following SDKs are **not installed** on this Windows machine (`C:` and `D:` verified):
- `flutter` / `dart` (missing)
- Android SDK / `adb` (missing)
- JDK (`java` / `javac`) / `gradle` (missing)

Because those SDKs are absent, `flutter create`, `flutter pub get`, `flutter analyze`, `flutter test`, and `flutter build apk --release` have **not** been executed yet, and `apk/CampusPlace.apk` has **not** been built.

### Completing Build & Verification Once SDKs Are Installed

```powershell
cd Source-Code
flutter create . --project-name campus_place --org com.example --platforms=android,web
flutter pub get
flutter analyze
flutter test
flutter build apk --release
Copy-Item .\build\app\outputs\flutter-apk\app-release.apk ..\apk\CampusPlace.apk
```
