# ADR 0026 — Desktop updates

- Status: Accepted
- Date: 2026-12-10

## Context

Phones update through their stores. The desktop apps are downloaded from
GitHub releases of the public repo `roman10/trayzero`, so without help a
person keeps the version they first installed. The Mac app is sandboxed,
Developer ID-signed and notarized (`mobile/tool/build_macos_release.sh`); it
can run without a window (menu-bar icon, ADR 0024) or be launched in the
background for an AI assistant (ADR 0023).

## Decision

**One feed for every desktop.** A static Sparkle appcast at
`https://trayzero.app/updates/appcast.xml`, served by the website. The
installers and zips themselves live on GitHub releases of `roman10/trayzero`;
the feed only points at them. Each `<item>` describes one release for one OS:

- `sparkle:version` is the build number (`CFBundleVersion`, the `+N` of
  `pubspec.yaml`'s `version`); this is what Sparkle compares.
- `sparkle:shortVersionString` is `x.y.z`, shown to people.
- The enclosure's `sparkle:os` is `macos`, `windows` or `linux`. Sparkle 2
  keeps only items whose `sparkle:os` is missing or `macos`
  (`SUAppcastItem.isMacOsUpdate`, filtered in `SUAppcastDriver`), so Windows
  and Linux items never reach the Mac. Mac items should still say `macos`.
- Mac enclosures carry `sparkle:edSignature` and `length` from Sparkle's
  `sign_update`, which `build_macos_release.sh --notarize` prints for
  `build/desktop/Trayzero-macOS.zip`.

**Mac: Sparkle 2, native.** `macos/Runner/Updater.swift` owns an
`SPUStandardUpdaterController`; Sparkle comes from SwiftPM (upToNextMajor from
2.10.1). Info.plist sets the feed, the EdDSA public key, daily automatic
checks (`SUScheduledCheckInterval` 86400), `SUEnableSystemProfiling` NO and
`SUAutomaticallyUpdate` NO: Sparkle asks before installing, or installs on
quit if the person chose that in its alert. For the sandbox,
`SUEnableInstallerLauncherService` is YES and both entitlements files allow
the `$(PRODUCT_BUNDLE_IDENTIFIER)-spks` / `-spki` mach lookups; the app
already has `network.client`, so Sparkle's Downloader service stays off.

A background launch for an assistant never starts the updater: it starts when
the person opens the window, so no Sparkle window appears while Trayzero has
none. Local builds skip Sparkle. The app menu has "Check for
Updates…" (built in Flutter, as `PlatformMenuBar` replaces MainMenu.xib).
Flutter reaches the updater over `app.trayzero/updates`: `getAutomaticChecks`,
`setAutomaticChecks(bool)`, `checkNow`, `canCheck`, wrapped by
`lib/infrastructure/updates/method_channel_native_updater.dart`.

The production updater requires the Trayzero team (368WCFCZ65), bundle
identifier `app.cleartray.mac` and production feed. A team-signed test app
with a different ID could previously install a production update and appear
empty because macOS opened a different container. Local Flutter builds
use `app.cleartray.mac.dev` even in Release. Signed QA builds use
`app.cleartray.mac.qa`. Both report automatic checks off and open the
public releases page for manual checks. The disposable Sparkle integration
test can only use its loopback feed and temporary signing key.

`build_macos_release.sh` re-signs Sparkle's nested code (Installer and
Downloader XPC services, Autoupdate, Updater.app, the framework) with the
Developer ID, hardened runtime and a secure timestamp, then the app, because
an Xcode build (unlike archive and export) leaves them ad-hoc signed. It
checks each of them for the team signature, the runtime and no
`get-task-allow`.

**Windows and Linux: a notice, not an installer.** The Dart app reads the same
appcast, picks the newest item for its own `sparkle:os`, and offers to open
its download page. Ubuntu opens the .deb. The Arch recipe adds
`.arch-package` next to the executable. That installation shows the release
notes with upgrade instructions and omits the Ubuntu download button.
No self-replacing binary.

**Signing key.** The EdDSA private key is outside the repo, at
`~/private_keys/sparkle_ed25519_private.key` (override with
`SPARKLE_KEY_FILE`); only the public key is in Info.plist. Every installed
Mac app trusts only that key: losing it means existing installs can no longer
accept updates, so it must be backed up.

**Privacy.** One request to trayzero.app a day while checks are on, plus the
download when the person accepts. No system profile is sent. Settings has an
off switch for automatic checks; "Check for Updates…" still works with them
off.

## Consequences

- A Mac release is: build with `--notarize`, upload the zip to the GitHub
  release, add its item (signature, length, build number) to the appcast.
- The Xcode project stays ad-hoc signed so the public repo builds without
  the team certificate. Only the distribution script selects the production
  identity. Install that signed app at `/Applications/Trayzero.app`.
- Changing the bundle id, the team, or the EdDSA key breaks updates for
  everyone already installed.
