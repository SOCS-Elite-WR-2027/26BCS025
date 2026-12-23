# CampusPlace — Implementation Plan

## 1. Goal & Problem Statement

**App name:** CampusPlace  
**Package / working directory:** `Source-Code/` (`com.example.campus_place`)  

**Statement:** Help final-year students discover campus placement drives, transparently check their eligibility, track multi-round applications with deadline/round reminders, and prepare using interview experiences and preparation notes shared by seniors—all offline-first on Android.

**Outcome:** Opening CampusPlace shows a Material 3 dashboard summarizing upcoming drives, approaching deadlines, pending applications, and scheduled interview rounds (with clear empty states for new users). Students can configure an optional academic profile, search and filter a labelled drive catalogue, run deterministic eligibility checks (`Eligible`, `Not Eligible`, or `Needs Verification` with reasons), track self-reported application statuses and round timelines, schedule local reminders, read/bookmark/annotate senior interview experiences and preparation notes, view a placement readiness summary computed from real stored records, and manage privacy/data deletion settings.

### Official vs. Student / Demo Data Distinction
- **Official / Coordinator-Approved Announcements:** Badged distinctly as coordinator-verified when supplied by a placement office feed; live announcement sync requires an authorized coordinator data source (not available in this standalone offline prototype).
- **Demo / Fictional Catalogue Records:** Preloaded sample drives, senior experiences, and prep notes are explicitly badged as **Sample / Fictional Demo Data** and never presented as live placement office announcements.
- **Self-Reported Student Tracking:** Application statuses, round logs, and private notes are explicitly badged as **Self-Reported / Local Only**.
- **Local Senior Submissions (Prompt 21):** Because no authorized moderation backend is configured, senior experience submissions operate in a clearly labelled **Local Demo Mode** and are never represented as shared across devices.

---

## 2. Navigation & Screens

### Bottom Navigation Destinations (4 tabs, state & scroll preserved via `IndexedStack` + `PageStorageKey`)
1. **Home** (`HomeDashboardScreen`) — Displays upcoming drives, approaching deadlines, pending self-reported applications, scheduled interview rounds, quick actions, and clear empty states.
2. **Drives** (`DrivesListScreen`) — Searchable, filterable catalogue of placement drives (department, eligibility, upcoming dates, archive toggle, nearest-deadline/drive-date sorting).
3. **Applications** (`ApplicationsScreen`) — Tracked/saved applications, status summary, and quick access to recruitment timelines and readiness metrics.
4. **Preparation** (`PreparationScreen`) — Tabbed library of Senior Interview Experiences and Preparation Notes with search, filters, bookmarks, private annotations, and reading progress.

### Secondary / Detail & Utility Screens
- **Drive Detail** (`DriveDetailScreen`) — Full company/role info, source badge, eligibility breakdown with reasons, validated external application URL launcher, bookmark/track actions, and scheduled rounds overview.
- **Application & Rounds Timeline** (`ApplicationTimelineScreen`) — Self-reported status selector (`not_applied`, `applied`, `shortlisted`, `interviewing`, `offered`, `rejected`, `withdrawn`) with immutable status history, configurable rounds (aptitude, coding, GD, technical, HR), rescheduling without losing history, and reminder controls.
- **Experience Reader & Submission Form** (`ExperienceDetailScreen`, `ExperienceFormScreen`) — Structured reader and local demo submission form with optional author attribution + consent toggle and validation blocking confidential interview leaks or personal contact details (emails/phones).
- **Prep Note Reader** (`PrepNoteDetailScreen`) — Markdown/structured note reader with bookmarking, reading-progress tracking, and private student notes.
- **Placement Readiness Dashboard** (`ReadinessDashboardScreen`, reachable from Home/Applications) — Accessible charts and text summaries of application counts by status, upcoming rounds, and prep progress computed strictly from real SQLite records (no hiring predictions or placement guarantees).
- **Student Profile** (`ProfileScreen`, accessible from top app bar) — Optional fields for degree, department, graduation year, CGPA **or** percentage (kept separate—never equated), and backlog count.
- **Settings & Privacy** (`SettingsScreen`, accessible from top app bar) — Notification preferences & permission status/guidance, source verification & stale-drive flagging rules, and one-tap local data reset/deletion.

---

## 3. Data Model & Local Persistence (Offline-First SQLite)

All persistence runs locally in SQLite (`sqflite` + `path`) with explicit schema versioning (`onCreate`, `onUpgrade` migrations), stable string IDs, foreign-key integrity, and duplicate prevention.

### Core Models (`lib/models/`)
- `Company`: `id`, `name`, `industry`, `website`, `isSample`
- `PlacementDrive`: `id`, `companyId`, `companyName`, `role`, `location`, `packageSummary`, `applicationUrl`, `deadlineAt`, `driveAt`, `venue`, `sourceType` (`official` | `demo`), `verifiedAt`, `isArchived`, `eligibilityRule`
- `EligibilityRule`: `allowedDegrees`, `allowedDepartments`, `graduationYears`, `minCgpa`, `minPercentage`, `maxBacklogs`
- `EligibilityResult`: `status` (`eligible` | `notEligible` | `needsVerification`), `reasons` (`List<String>`) — never converts or assumes equivalence between CGPA and percentage
- `StudentProfile`: `id`, `degree`, `department`, `graduationYear`, `cgpa`, `percentage`, `backlogs`, `updatedAt`
- `ApplicationRecord`: `id`, `driveId` (unique), `status`, `isSaved`, `isSelfReported`, `updatedAt`, `history` (`List<StatusHistoryEntry>`)
- `RecruitmentRound`: `id`, `applicationId`, `roundType` (`aptitude` | `coding` | `gd` | `technical` | `hr` | `other`), `title`, `scheduledAt`, `venueOrLink`, `isCompleted`, `result` (`pending` | `cleared` | `notCleared`), `rescheduleHistory`
- `ReminderConfig`: `id`, `targetType` (`deadline` | `drive` | `round`), `targetId`, `scheduledAt`, `leadMinutes`, `isEnabled`, `notificationId`
- `SeniorExperience`: `id`, `companyName`, `role`, `year`, `roundType`, `summary`, `tips`, `authorName`, `authorConsent`, `sourceType` (`sample` | `local_demo`), `createdAt`
- `PrepNote`: `id`, `companyName`, `category`, `title`, `content`, `sourceType` (`sample` | `unverified`), `isBookmarked`, `isRead`, `privateNote`, `updatedAt`

### Selected Dependencies (Zero Paid APIs, Minimal Permissions)
- `sqflite` & `path` — local SQLite storage & migrations
- `flutter_local_notifications` & `timezone` — local deadline, drive, and round reminders (gracefully handles denied permissions and explains OEM/battery delivery limits in UI)
- `url_launcher` — opens validated `http`/`https` external application links
- Standard Flutter Material 3 widgets + custom accessible `CustomPaint`/bar summaries for readiness charts (avoids heavy third-party chart/network dependencies)

---

## 4. Theme & `Source-Code/lib/` Structure

### Theme (`lib/theme/app_theme.dart`)
- **Material 3** (`useMaterial3: true`) with both **Light** and **Dark** `ColorScheme`s.
- Accessible WCAG contrast, readable typography scale, minimum `48dp` touch targets, and reusable status chips/badges that always pair **icon + text label** (never color alone).

### Folder-by-Folder `lib/` Architecture
```text
Source-Code/lib/
├── main.dart
├── app.dart
├── theme/
│   └── app_theme.dart
├── models/
│   ├── company.dart
│   ├── placement_drive.dart
│   ├── eligibility_rule.dart
│   ├── student_profile.dart
│   ├── application_record.dart
│   ├── recruitment_round.dart
│   ├── reminder_config.dart
│   ├── senior_experience.dart
│   └── prep_note.dart
├── repositories/
│   ├── database_helper.dart          # SQLite init, migrations, transactions, data deletion
│   ├── drive_repository.dart
│   ├── profile_repository.dart
│   ├── application_repository.dart
│   ├── round_repository.dart
│   ├── reminder_repository.dart
│   └── resource_repository.dart
├── services/
│   ├── eligibility_engine.dart       # Pure deterministic eligibility evaluation
│   ├── notification_service.dart     # Local notification scheduling, cancel/update, denial handling
│   ├── url_validator.dart            # Safe http/https URL validation & launch
│   ├── content_guard.dart            # Blocks PII/contact details & confidential leak keywords
│   └── seed_data_service.dart        # Clearly labelled fictional/sample records
├── state/
│   └── campus_place_controller.dart  # ChangeNotifier state preserving filters, tabs, and CRUD
├── widgets/
│   ├── status_badge.dart             # Icon + label badges (eligibility, status, source type)
│   ├── drive_card.dart
│   ├── empty_state_view.dart
│   └── readiness_summary_chart.dart  # Accessible chart + text breakdown
└── screens/
    ├── shell_screen.dart             # Bottom nav (Home, Drives, Applications, Preparation)
    ├── home_dashboard_screen.dart
    ├── drives_list_screen.dart
    ├── drive_detail_screen.dart
    ├── applications_screen.dart
    ├── application_timeline_screen.dart
    ├── preparation_screen.dart
    ├── experience_detail_screen.dart
    ├── experience_form_screen.dart
    ├── prep_note_detail_screen.dart
    ├── readiness_dashboard_screen.dart
    ├── profile_screen.dart
    └── settings_screen.dart
```

---

## 5. Milestones, Acceptance Criteria & Screenshots

| Milestone | Scope (Prompts Covered) | Key Acceptance Criteria | Screenshot | Verification |
| :--- | :--- | :--- | :--- | :--- |
| **M1 — Scaffold, DB & Shell** | Prompts 05, 06, 08, 11, 18 | Flutter project in `Source-Code/`; layered `lib/` skeleton; SQLite schema + migrations + fictional seed catalogue; M3 light/dark theme; 4-tab shell + Profile/Settings preserving state. | `01-home-dashboard.png` | `flutter analyze` (0 errors), `flutter test` (DB init & seed tests pass) |
| **M2 — Profile & Eligibility** | Prompts 12, 13 | Optional student profile persisted in SQLite; `EligibilityEngine` returns `Eligible` / `Not Eligible` / `Needs Verification` with explicit reasons; CGPA and percentage never equated. | `02-profile-eligibility.png` | `flutter analyze`, unit tests for boundaries, missing fields, and CGPA vs. % |
| **M3 — Drive Discovery & Detail** | Prompts 07, 09, 14 | Case-insensitive company/role search; combinable filters (dept, eligibility, upcoming dates, archive toggle); nearest-deadline/drive-date sort; stale-drive flag; Drive Detail + validated URL launcher. | `03-drives-catalogue.png` | `flutter analyze`, unit/widget tests for search, combined filters & expired exclusion |
| **M4 — Applications, Rounds & Reminders** | Prompts 10, 15, 16, 17 | Save drives, self-reported status transitions with immutable history, duplicate prevention, configurable rounds + rescheduling history, local reminder schedule/update/cancel + denial message. | `04-application-timeline.png` | `flutter analyze`, unit/widget tests for status history, rescheduling & reminder lifecycle |
| **M5 — Seniors, Prep, Readiness & Privacy** | Prompts 19, 20, 21, 22, 23 | Senior experience reader/form (consent + PII/confidentiality checks + local demo badge), prep notes with bookmarks/private notes/reading progress, readiness chart from real records, privacy & delete-all-data settings. | `05-preparation-readiness.png` | `flutter analyze`, widget/unit tests for PII guard, bookmarks, readiness totals & data wipe |
| **M6 — Hardening, Audit & Release APK** | Prompts 24–30 | Error handling & recovery states, DB/query optimization, full automated test suite, `flutter analyze`, release build copied to `apk/CampusPlace.apk`, updated `README.md` & `CHANGELOG.md`. | `06-settings-privacy.png` | `flutter analyze`, full `flutter test`, `flutter build apk --release`, real check/device notes |

---

## 6. Risks, Constraints & Open Prerequisites

1. **Missing Local SDKs (Blocking Step 3+):** Environment audit on `2026-12-21` confirmed `flutter`, `dart`, `adb` / Android SDK, `java` / `javac` (JDK), `gradle`, and `python` are not installed or not on `PATH` (`C:\` and `D:\` scans found no SDK folders). Installing Flutter SDK, Android SDK, and JDK is required before scaffolding `Source-Code/` or building `apk/CampusPlace.apk`.
2. **Notification Delivery Limits:** Local notifications depend on Android OS battery optimization / exact-alarm policies and user permission grant; the app must detect denied permissions and display clear in-app fallback guidance.
3. **No Live Backend / Coordinator Feed:** Without an authorized placement-office server, official live announcements and cross-device senior sharing remain scoped to clearly labelled offline/local demonstration mode.
4. **Keylogger / Changelog Script:** `python` is not currently installed (Windows Store stub only) and no MSVC `cl.exe` check has been run yet; `CHANGELOG.md` updates can be maintained cleanly following `SKILL.md` even if `update_changelog.py` cannot execute without Python.
