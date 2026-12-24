# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [9104178] - 2026-12-24 15:09:36 IST

- **Progression**: `24180e8` --> `9104178`
- **Old Commit Hash**: `24180e8` (previous changelog commit for `f910d72`)
- **New Commit Hash**: `9104178`
- **Timestamp (IST)**: `2026-12-24 15:09:36 IST`
- **Commit Message**: `feat(profile): add profile editing, eligibility breakdown, theme toggle and reset`

### Progression Summary
Added editable student profile details (name, branch, CGPA, graduation year, backlogs) that immediately recompute eligibility.
Added a System/Light/Dark segmented theme control, per-drive eligibility breakdown and a confirmed local demo-data reset.
Verified with flutter analyze (no issues) and flutter test (10 passed); captured assets/screenshots/06-profile.png.

### Keylogger Report
check.ps1 reports BUILT no and RUNNING no; klog.exe is not compiled on this machine.
Latest log 2026-12-24__15-03-33.log (151 B) records "yes" in the opencode VS Code window at 15:09:25, matching this checkpoint approval.
An earlier "yyes" entry and a lock-screen keystroke are unrelated to the committed code.
No keylogger output was fabricated for this entry.

---

## [f910d72] - 2026-12-24 15:03:58 IST

- **Progression**: `5bb18a2` --> `f910d72`
- **Old Commit Hash**: `5bb18a2` (previous changelog commit for `e1d2906`)
- **New Commit Hash**: `f910d72`
- **Timestamp (IST)**: `2026-12-24 15:03:58 IST`
- **Commit Message**: `feat(prep): add shared prep checklist with progress and personal notes`

### Progression Summary
Added a preparation checklist with completion progress, filters (All/To do/Done/Shared/Personal) and an add-note dialog with categories.
Added personal-note flagging and delete support, all persisted offline via shared_preferences.
Verified with flutter analyze (no issues) and flutter test (9 passed); captured assets/screenshots/05-prep.png.

### Keylogger Report
check.ps1 reports BUILT no, RUNNING no and LOGGING yes for the newly created 0 KB log.
Latest log 2026-12-24__15-03-33.log records "yyes" in the opencode VS Code window, matching the yes reply that approved this checkpoint.
No other session activity is recorded in that log; no keylogger output was fabricated.

---

## [e1d2906] - 2026-12-24 14:54:33 IST

- **Progression**: `f328660` --> `e1d2906`
- **Old Commit Hash**: `f328660` (previous changelog commit for `9e01769`)
- **New Commit Hash**: `e1d2906`
- **Timestamp (IST)**: `2026-12-24 14:54:33 IST`
- **Commit Message**: `feat(experiences): add shared interview stories with filters and sharing`

### Progression Summary
Added the shared interview experiences feed with search, difficulty filters, expandable stories, tags and helpful votes.
Added a share dialog for seniors to contribute experiences offline and fixed const int.fromEnvironment for web launches.
Verified with flutter analyze (no issues) and flutter test (8 passed); recaptured assets/screenshots/03-applications.png and saved assets/screenshots/04-experiences.png.

### Keylogger Report
check.ps1 reports BUILT no and RUNNING no; klog.exe is not compiled on this machine.
Latest log 2026-12-24__14-27-27.log (434 B) ends with "yes" in the opencode VS Code window, matching this checkpoint approval.
Earlier text in that log covers previous checkpoint approvals and unrelated lock-screen keystrokes.
No keylogger output was fabricated for this entry.

---

## [9e01769] - 2026-12-24 14:46:06 IST

- **Progression**: `8d9d73c` --> `9e01769`
- **Old Commit Hash**: `8d9d73c` (previous changelog commit for `0f56221`)
- **New Commit Hash**: `9e01769`
- **Timestamp (IST)**: `2026-12-24 14:46:06 IST`
- **Commit Message**: `feat(applications): add pipeline status tracking, filters and notes`

### Progression Summary
Added an application pipeline with status counts, filters, one-tap advancement, status menu, notes editing and removal.
Added a bottom sheet to track additional drives and an optional initial_tab dart-define for tab deep-linking.
Verified with flutter analyze (no issues) and flutter test (7 passed); captured assets/screenshots/03-applications.png.

### Keylogger Report
check.ps1 reports BUILT no and RUNNING no; klog.exe is not compiled on this machine.
Latest log 2026-12-24__14-27-27.log (303 B) shows "_star_the_" corrected with backspaces to "start_the_next_steps" in the opencode VS Code window, matching this checkpoint reply.
Lock-screen keystrokes in the same log are unrelated to the commit.
No keylogger output was fabricated for this entry.

---

## [0f56221] - 2026-12-24 14:34:45 IST

- **Progression**: `f9dfb37` --> `0f56221`
- **Old Commit Hash**: `f9dfb37` (previous changelog commit for `0e55e67`)
- **New Commit Hash**: `0f56221`
- **Timestamp (IST)**: `2026-12-24 14:34:45 IST`
- **Commit Message**: `feat(drives): add search, eligibility filters and drive detail timeline`

### Progression Summary
Added search, All/Eligible/Tracked/Open filters and a DriveCard layout with eligibility and deadline badges.
Added DriveDetailScreen with criteria checks, round timeline and a working "Track application" action saved offline.
Verified with flutter analyze (no issues) and flutter test (4 passed); captured assets/screenshots/02-drives.png.

### Keylogger Report
check.ps1 reports BUILT no and RUNNING no; klog.exe is not compiled on this machine.
Latest log 2026-12-24__14-27-27.log (136 B) shows "Procude_with_next_step" typed in the opencode VS Code window at 14:33:58, matching the checkpoint reply that authorized this step.
Earlier keystrokes in that log belong to the Windows lock screen and are unrelated to the commit.
No keylogger output was fabricated for this entry.

---

## [0e55e67] - 2026-12-24 13:21:43 IST

- **Progression**: `2ec444f` --> `0e55e67`
- **Old Commit Hash**: `2ec444f` (previous changelog commit for `14d2b9e`)
- **New Commit Hash**: `0e55e67`
- **Timestamp (IST)**: `2026-12-24 13:21:43 IST`
- **Commit Message**: `feat: scaffold CampusPlace with offline data and 5-tab shell`

### Progression Summary
Scaffolded the Flutter app in Source-Code/ for Android and web with package id com.example.campusplace.
Added offline-first JSON persistence via shared_preferences, six domain models, seed data, AppState and a Material 3 light/dark 5-tab shell.
Verified with flutter analyze (no issues) and flutter test (1 passed); captured assets/screenshots/01-scaffold.png.

### Keylogger Report
check.ps1 reports BUILT no and RUNNING no; klog.exe is not compiled on this machine.
Latest log 2026-12-24__13-00-42.log (175 B) shows three "yes" approvals in the opencode VS Code window, plus "y[BACKSPACE]yes" at 13:21:27 matching this commit checkpoint.
Keystrokes recorded in WhatsApp and the Windows lock screen are unrelated to the committed changes.
No keylogger output was fabricated for this entry.

---

## [14d2b9e] - 2026-12-24 13:03:18 IST

- **Progression**: `0bc95d4` --> `14d2b9e`
- **Old Commit Hash**: `0bc95d4` (previous changelog commit: `85e0a69`)
- **New Commit Hash**: `14d2b9e`
- **Timestamp (IST)**: `2026-12-24 13:03:18 IST`
- **Commit Message**: `docs: add CampusPlace implementation plan`

### Progression Summary
Added IMPLEMENTATION_PLAN.md for CampusPlace, a placement drive tracker for final-year students.
Defined five bottom-nav screens, offline-first JSON storage via shared_preferences, and a Material 3 light/dark theme.
Laid out six commit-ready milestones M1–M6 with screenshot mapping, verification steps, and risks.

### Keylogger Report
check.ps1 reports BUILT no and RUNNING no; klog.exe is source-only on this machine.
Latest log 2026-12-24__13-00-42.log (70 B) contains a paste and "yes" in the opencode VS Code window, matching this plan approval.
Earlier log 2026-12-24__12-44-16.log (999 B) covers the start of this session.
No keylogger activity was fabricated for this entry.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
