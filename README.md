# Trayzero

A free, private, **local-first** task manager that follows David Allen's
**Getting Things Done (GTD)** method end to end — Capture → Clarify → Organize →
Reflect → Engage. Your tasks, notes, and attachments are stored on your device.
Trayzero has no ads and requires no Trayzero account.

## Install

- [Download for iPhone and iPad on the App Store](https://apps.apple.com/app/id6771756447)
- [Download for Android on Google Play](https://play.google.com/store/apps/details?id=app.cleartray)
- [Download for Android on F-Droid](https://f-droid.org/packages/app.cleartray/)

[Video tutorials on YouTube](https://www.youtube.com/@trayzeroapp) · [Website](https://trayzero.app) · [Privacy policy](https://trayzero.app/privacy)

## Features

- **Capture** — floating capture button on every screen, share-sheet intake from
  any app, voice-to-text, and home-screen widgets for quick capture and Inbox
  access.
  **Add & continue** saves one Item, clears its title and notes, and returns
  focus to the next capture. **Add to inbox** saves and closes the sheet.
  A saved-item count confirms additions; closing the sheet keeps saved Items.
- **Clarify** — a card-stack *Process Inbox* flow that walks each item through
  the full GTD decision tree (actionable? two-minute rule? delegate? project?).
- **Organize** — the canonical lists (Inbox, Next Actions, Projects, Waiting For,
  Someday/Maybe, Calendar, Reference), real Projects with status + next-action
  warnings, extensible `@`-contexts, and Areas of Responsibility. Use project
  sections to group steps. In a sequential project, each section has its own
  current step.
- **Reflect** — an interactive, resumable Weekly Review with live lists, Inbox
  processing, Item editing/completion, and stalled-Project repair.
- **Engage** — filter next actions by context, energy, and time available. Enable Today
  in workflow settings to plan your day.
- **Reminders** — local notifications with action buttons (Done / Snooze / Move
  to Next Actions) that survive reboots; opt-in two-way system-calendar sync.
- **Attachments** — photos and voice memos on any item.
- **Privacy** — tasks, notes, and attachments are stored locally. Store builds
  verify optional purchases on your device. See the
  [privacy policy](https://trayzero.app/privacy) for crash reporting and optional
  integrations. Portable JSON backups include attachments and Review history.
  Older JSON backups remain supported.
  Restore validates before writing, merges by id, and refreshes reminders.
  Appearance preferences and native calendar associations stay on the device.
- **Import from other apps** — Settings → Data → Import from another app.
  Todoist CSV/ZIP, TickTick CSV, Nirvana CSV/JSON, OmniFocus TaskPaper,
  Google Tasks Takeout JSON, [Things 3 exports](docs/things-import.md),
  Mindwtr JSON/CSV, and plain text are supported. On iOS, Apple Reminders imports
  selected lists directly from the device with preview and Undo. This copies open reminders;
  the source stays unchanged. Apple tags, flags, attachments and subtask
  structure are not copied. See [the mapping and limits](docs/adr/0011-apple-reminders-import.md).
- **Automatic backups** — opt in to save portable JSON snapshots to a selected
  folder after changes, keeping the latest ten backups from this device. Shows
  the last successful save and supports Back up now. A separate folder-sync tool
  can replicate the files; importing on another device remains manual. Mobile
  termination can interrupt a save, so startup/resume retries missed changes.

## Import from Microsoft To Do

Settings → Data → Import from another app → Microsoft To Do offers a one-time,
read-only import with preview and Undo. Lists, open tasks, checklist steps,
notes, categories and dates are mapped into the existing GTD lists. Completed
work is skipped; recurrence is retained in notes. Repeating an import can
create duplicate tasks. Microsoft credentials/tokens are not stored.

The Trayzero Microsoft Entra public client ID is included in normal builds.
Override it with `--dart-define=MICROSOFT_TODO_CLIENT_ID=<public-client-id>`;
an explicitly empty value disables this importer. See
[setup and mapping](docs/adr/0012-microsoft-todo-import.md).

## Tech stack

- **Flutter 3.44.9** (bundles Dart 3.12.2)
- **Riverpod** for state management + DI
- **Drift** over SQLite for local persistence
- **go_router** for navigation
- **flutter_local_notifications**, **device_calendar**, **speech_to_text**,
  **home_widget**, **StoreKit 2** on iOS, and **Google Play Billing** on Android

## Build from source

Install [Flutter 3.44.9](https://docs.flutter.dev/install/archive) and run these
commands from the directory containing `pubspec.yaml`.

```bash
flutter pub get --enforce-lockfile

# Generate Drift and Riverpod code before the first run and after changing its inputs.
dart run build_runner build --delete-conflicting-outputs

# Run on a connected device or simulator.
flutter run
```

Voluntary tips and Supporter subscriptions use StoreKit 2 on iOS and Google
Play Billing on Android. Use a Play internal test build of `app.cleartray`
for Android purchase testing. F-Droid builds disable store billing.

### Platform builds

- Android debug APK — `flutter build apk --debug`.
- iOS simulator build — `flutter build ios --simulator --debug`. Device
  builds require your own signing team and an App Group for the extensions.
  See [iOS extensions](ios/EXTENSIONS.md).
- FOSS Android APK — `bash tool/build_foss_apk.sh`. This build omits the
  Google Play Billing and in-app review SDKs.

If Xcode 27.2 reports a Flutter framework architecture error on Apple silicon,
build for arm64 after generating the simulator configuration and installing pods:

```bash
flutter build ios --simulator --debug --config-only
(cd ios && pod install)
xcodebuild -workspace ios/Runner.xcworkspace -scheme Runner -configuration Debug \
  -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
  ARCHS=arm64 CODE_SIGNING_ALLOWED=NO
```

### Linux preview

On Ubuntu 24.04 x86-64, run the Flutter setup above, then run
`flutter build linux --release` and `bash tool/package_linux_desktop.sh`
to create a Debian package in `build/desktop/`.

Ubuntu builds need a JDK, binutils,
Clang, CMake, Ninja, pkg-config, `libgtk-3-dev`, `libgstreamer1.0-dev`,
`libgstreamer-plugins-base1.0-dev`, `libsqlite3-dev`, `libcurl4-openssl-dev`, `libsecret-1-dev`, and Python 3.
On Ubuntu, Open and Save use the desktop portal and require a D-Bus session.
Encrypted sync on Linux needs an unlocked Secret Service keyring. In
Settings → Sync devices, choose a folder that a separate sync service
replicates to your phone. On the phone, expand Use a shared folder.
Linux does not offer nearby pairing.

Linux packaging also emits a versioned filesystem archive for
[experimental Arch packaging](packaging/arch/README.md) and
`SHA256SUMS-linux.txt`. To check the installed Ubuntu package in an isolated
Docker container, run `bash tool/check_linux_container.sh` from the Flutter
project root. Screenshots go to `build/linux-screenshots/`.

## Testing

The [import fixtures](test/fixtures/import/README.md) document the sample data.

```bash
flutter test --concurrency=1  # unit + widget tests
flutter analyze         # static analysis + custom lints
```

Tests mirror the layer they cover (`test/domain`, `test/data`,
`test/application`, `test/widget`, `test/integration`).

Device-level checks live in `integration_test/`. For example, run
`flutter test integration_test/folder_backup_native_test.dart -d <device-id>`
on Android or iOS. To test Android reminders with R8 enabled, run
`bash tool/ci_android_native.sh emulator-5554` with only a disposable Android
emulator connected. On macOS, `bash tool/ci_ios_native.sh` creates an isolated
simulator for the iOS native checks.

## Project structure

Strict layered architecture — dependencies point inward only
(`features`/`app` → `application` → `data` → `domain`; platform code sits behind
`core` ports implemented in `infrastructure`). The domain layer is pure Dart with
no Flutter imports.

See [`CONTEXT.md`](CONTEXT.md) for the domain language, layer rules, and
conventions — read it before contributing.

## Contributing

### Translations

1. Open [Trayzero on Hosted Weblate](https://hosted.weblate.org/projects/trayzero/app/)
   and choose your language.
2. Search for the wording you saw in the app.
3. Enter your proposed wording and click **Suggest**. Keep placeholders and
   plural forms intact. If a string needs context, comment with the screen
   where it appears.

If your language or string is missing, [open a GitHub issue](https://github.com/roman10/trayzero/issues/new)
with your language, Trayzero version, and the screen where you saw the wording.

### Code contributions

UI labels live in the ARB files for all ten supported languages. Recurrence
summaries, item-card metadata, and dates use the shared presentation formatters
in `features/common/`; domain recurrence rules retain their pure Dart date math.
Use complete ICU phrases for plural counts and word order, and format dates in
the app's selected language. After editing translations, run `flutter gen-l10n`
and commit its generated files. The localization tests exercise recurrence
controls and populated item cards on a compact phone at 3x text.

Issues and pull requests are welcome. Before opening a PR:

- Read [`CONTEXT.md`](CONTEXT.md) and keep the layer rules intact.
- Run `flutter analyze` and `flutter test` — both must pass.
- Match the surrounding code style; keep changes focused.

## License

Copyright © 2026 Liu Feipeng.

Trayzero is free software licensed under the **GNU General Public License v3.0**
(GPLv3) — see the [`LICENSE`](LICENSE) file. In short: you may use, study, share,
and modify the code, but any distributed derivative must also be released under
the GPLv3.

Outside contributions are accepted under the Developer Certificate of Origin
(sign commits with `git commit -s`).

## Trademark / attribution

Trayzero is an independent app inspired by the *Getting Things Done* methodology.
It is **not** affiliated with, endorsed by, or sponsored by the David Allen
Company. "Getting Things Done" and "GTD" are trademarks of the David Allen
Company.
