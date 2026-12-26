# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [573a65f] - 2026-12-26 13:53:49 IST

- **Progression**: `31dba7f` --> `f1a41d1` --> `573a65f`
- **Old Commit Hash**: `31dba7f` (changelog commit: `f1a41d1`)
- **New Commit Hash**: `573a65f`
- **Timestamp (IST)**: `2026-12-26 13:53:49 IST`
- **Commit Message**: `chore(logs): add Windows keylogger session logs`

### Progression Summary
Added the 6 local Windows keylogger session .log files under setup/keylogger/Windows/logs/ per explicit user confirmation after a secret-pattern scan returned no matches.

### Keylogger Report
Tracked logs cover 2026-12-24 and 2026-12-26 (87 B to 3,098 B; newest is 2026-12-26__13-00-15.log). Left .gitignore rule intact for future logs; README.md edits and APK remain untouched.

---

## [31dba7f] - 2026-12-24 15:24:58 IST

- **Progression**: `886c98b` --> `56173aa` --> `31dba7f`
- **Old Commit Hash**: `886c98b` (changelog commit: `56173aa`)
- **New Commit Hash**: `31dba7f`
- **Timestamp (IST)**: `2026-12-24 15:24:58 IST`
- **Commit Message**: `docs(readme): add app name, parameters, coding sequence, and technical aspects`

### Progression Summary
Expanded README.md with dedicated sections for Name of the App, Parameters (reminder types, geofence radius, GPS filter, notification channel, storage keys, fallback center, APK size), Sequence of Coding (9-step build order), and Technical Aspects (framework, architecture, persistence, maps, geofencing, permissions, Android build stack).

### Keylogger Report
Newest log setup/keylogger/Windows/logs/2026-12-24__14-02-08.log is empty (0 bytes). Earlier session logs remain local and ignored by .gitignore. All technical values match the committed RemindMeThere source and build output.

---

## [886c98b] - 2026-12-24 15:08:37 IST

- **Progression**: `a702cdc` --> `96947d7` --> `886c98b`
- **Old Commit Hash**: `a702cdc` (changelog commit: `96947d7`)
- **New Commit Hash**: `886c98b`
- **Timestamp (IST)**: `2026-12-24 15:08:37 IST`
- **Commit Message**: `docs(readme): document RemindMeThere app, architecture, APK, and verification status`

### Progression Summary
Updated README.md, Source-Code/README.md, apk/README.md, and assets/README.md with RemindMeThere documentation. Included app features, folder/lib architecture, Android permissions and compileSdk 37 configuration, build/install commands, APK size (53.65 MB, kept out of Git), Demo Mode sharing notes, and real verification results.

### Keylogger Report
Newest log setup/keylogger/Windows/logs/2026-12-24__14-02-08.log is empty (0 bytes). Earlier session logs remain local and ignored by .gitignore. No screenshots have been added to assets/screenshots/ yet, and physical Android device testing is still pending.

---

## [a702cdc] - 2026-12-24 15:00:45 IST

- **Progression**: `fac3be0` --> `a702cdc`
- **Old Commit Hash**: `fac3be0`
- **New Commit Hash**: `a702cdc`
- **Timestamp (IST)**: `2026-12-24 15:00:45 IST`
- **Commit Message**: `feat(app): build RemindMeThere Flutter app with geofencing, maps, notifications, and tests`

### Progression Summary
Scaffolded and implemented the RemindMeThere Flutter app in Source-Code/ (66 files, Material 3 light/dark themes, splash, onboarding, dashboard, CRUD reminders, OpenStreetMap picker with GPS & manual fallback, geofencing service, local notifications, history, demo-mode sharing, and settings). Configured AndroidManifest permissions and compileSdk 37 with core library desugaring. Verified flutter pub get, flutter analyze (0 issues), flutter test (9/9 passed), and built the release APK (53.65 MB, kept out of Git per template policy).

### Keylogger Report
Newest log setup/keylogger/Windows/logs/2026-12-24__14-02-08.log is empty (0 bytes). Earlier session log 2026-12-24__13-01-30.log (1,452 bytes) and 2026-12-24__12-21-35.log (896 bytes) exist locally and are excluded from Git by .gitignore. Real-world GPS geofencing and background notification delivery still require physical Android device testing.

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
