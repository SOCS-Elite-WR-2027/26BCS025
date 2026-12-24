# CampusPlace — Implementation Plan

## Goal

**App name:** CampusPlace
**Statement:** A placement drive tracker for final-year students. Lists upcoming company drives, eligibility, rounds and dates, tracks each application's status and keeps interview experiences and preparation notes shared by seniors.
**Outcome:** Final-year students never miss a placement drive and track every application status. Shared interview experiences and preparation notes from seniors improve readiness.

All data is offline-first and persists locally on the device/browser so the app works with no account and no network connection.

## Screens & Bottom Navigation

Bottom navigation (5 items):

| Item | Screen | Purpose |
|---|---|---|
| Drives | `DrivesScreen` | Upcoming drives feed with search, eligibility filter, deadline countdown, and eligibility badge |
| Applications | `ApplicationsScreen` | Personal application pipeline with status counts and one-tap status progression |
| Experiences | `ExperiencesScreen` | Interview experiences shared by seniors, filterable by company/round, with add form |
| Prep | `PrepScreen` | Shared preparation notes and topic checklist with progress, with add form |
| Profile | `ProfileScreen` | Student details used for eligibility matching, theme mode toggle, local data reset |

Secondary screen: `DriveDetailScreen` — eligibility criteria, round-by-round timeline, dates, and "Track application" action.

## Data Model & Local Persistence (Offline-First)

- `Drive`: id, company, role, packageLakh, location, registrationDeadline, driveDate, minCgpa, allowedBranches, eligibleBacklogs, rounds (`List<DriveRound>` with name, date, type), description, isOpen.
- `DriveRound`: name, type (written/technical/HR), dateTime, notes.
- `ApplicationStatus` enum: saved, applied, shortlisted, interview, offer, rejected.
- `Application`: id, driveId, status, appliedOn, notes, updatedAt.
- `Experience`: id, company, role, year, round, difficulty, outcome, body, author, tags, helpfulCount.
- `PrepNote`: id, title, category, body, author, isCompleted, isPersonal.
- `StudentProfile`: name, branch, cgpa, graduationYear, backlogs, darkMode (system/light/dark).
- Persistence: `shared_preferences` storing JSON maps under versioned keys, wrapped in `StorageService`. `AppState` (`ChangeNotifier`) loads on startup, seeds realistic demo data only on first run, and saves after every mutation. No login, no backend.

## Theme

Material 3 (`useMaterial3: true`), indigo/teal seed color with light and dark color schemes, system-following default plus an explicit light/dark/system toggle in Profile. Responsive layout for phone width and centered max-width content on Chrome desktop.

## Folder-by-Folder `lib/` Structure

```
lib/
  main.dart                     # entry point, SharedPreferences init
  app.dart                      # MaterialApp, theme/light/dark, home
  models/
    enums.dart                  # ApplicationStatus, ThemeModeChoice, RoundType
    drive.dart                  # Drive + DriveRound
    application.dart            # Application
    experience.dart             # Experience
    prep_note.dart              # PrepNote
    student_profile.dart        # StudentProfile
  data/
    seed_data.dart              # initial drives, experiences, prep notes, profile
    storage_service.dart        # SharedPreferences JSON read/write
  state/
    app_state.dart              # ChangeNotifier: CRUD, derived stats, eligibility
  screens/
    drives_screen.dart          # feed, search, filter
    drive_detail_screen.dart    # criteria, rounds timeline, track action
    applications_screen.dart    # pipeline, status updates
    experiences_screen.dart     # shared experiences + add sheet
    prep_screen.dart            # notes/checklist + add sheet
    profile_screen.dart         # profile edit, theme toggle, reset
  widgets/
    app_shell.dart              # NavigationBar scaffold
    drive_card.dart             # drive list item
    status_chip.dart            # application status badge
    empty_state.dart            # reusable empty view
    form_fields.dart            # shared dialog/form helpers
  utils/
    date_format.dart            # formatting + days-until helper
    eligibility.dart            # CGPA/branch/backlog eligibility check
```

Tests live in `test/` (`eligibility_test.dart`, `app_state_test.dart`, `widget_test.dart`).

## Milestones M1–M6

| Milestone | Delivers | Screenshot | Verification |
|---|---|---|---|
| M1 | `flutter create` in `Source-Code/`, models, seed data, `StorageService`, `AppState`, Material 3 theme + 5-tab shell | `assets/screenshots/01-scaffold.png` | `flutter analyze`, `flutter test` |
| M2 | Drives feed with search + eligibility filter, `DriveCard`, eligibility badges, `DriveDetailScreen` rounds timeline | `assets/screenshots/02-drives.png` | `flutter analyze`, `flutter test` |
| M3 | Applications pipeline: track a drive, status chips, advance/update status, summary counts, filter | `assets/screenshots/03-applications.png` | `flutter analyze`, `flutter test` |
| M4 | Shared interview experiences: list, company/difficulty filter, detail view, add-experience form | `assets/screenshots/04-experiences.png` | `flutter analyze`, `flutter test` |
| M5 | Prep notes & checklist: shared + personal notes, completion progress, add/edit/delete | `assets/screenshots/05-prep.png` | `flutter analyze`, `flutter test` |
| M6 | Profile editing, eligibility match computation, light/dark/system toggle, data reset, final polish | `assets/screenshots/06-profile.png` | `flutter analyze`, `flutter test` |

Each milestone ends with a Chrome screenshot of the real running app, a changed-files list, and a commit checkpoint (2 commits via the commit-progression-changelog-builder skill).

## Verification at Each Milestone

1. `flutter analyze` -> 0 errors, 0 warnings.
2. `flutter test` -> all tests pass (real output pasted).
3. `flutter run -d chrome --web-port=8080` with maximized, focused Chrome -> capture real full-screen PNG to `assets/screenshots/NN-short-name.png`.

## Risks / Open Questions

- Flutter 3.50.4 stable is being installed locally (not on PATH initially); `flutter` commands will use the installed SDK path or an updated PATH for the session.
- `shared_preferences` needs pub.dev access; if unavailable, fall back to a pure-Dart in-memory + `dart:io`/`localStorage` adapter.
- Android SDK / Java may be missing on this machine, which would block Step 5 APK/AAB builds; will be checked and reported plainly.
- Keylogger status checked via `setup/keylogger/Windows/check.ps1`; no log contents will be fabricated.
- Screenshots capture the whole primary screen, so Chrome must be the only visible foreground app when capturing.
