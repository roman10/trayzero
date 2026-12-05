# ADR 0018 — Share links: a list carried in the link

- Status: Accepted
- Date: 2026-12-04
- Builds on: ADR 0017 (share a project as a copy). The share sheet adds an
  "Open in Trayzero: <link>" line when the list fits; text shared into the
  app reads the link first (it survives chat apps that strip indentation)
  and drops the link line otherwise. Links and shared text open the same
  `/import/shared` preview.

## Context

People want to send a Project or list to another Trayzero user. Trayzero is
local-first with no accounts and no server, and promises that task data never
leaves the device unless the user sends it. Sharing as plain TaskPaper text
works everywhere but arrives as a wall of text the recipient has to copy into
the importer. A link that opens the list in the app is friendlier, as long as
it keeps the no-server promise.

## Decision

**The link is the list.** `https://trayzero.app/s#v1.<payload>`, where
`payload` is base64url (no padding) of raw DEFLATE of the UTF-8 TaskPaper text
(the same TaskPaper the importer reads, ADR 0008). The app's own form is
`cleartray://share#v1.<payload>`.

- **Fragment only, no server storage.** Everything after `#` stays in the
  browser: it is never sent in the HTTP request, never logged by Vercel, never
  in a `Referer`. The `/s` page is one static shell for every link and decodes
  the list in the browser (`DecompressionStream('deflate-raw')`), rendering it
  as text, never HTML.
- **Irrevocable.** Nothing is stored, so nothing can be deleted or expired.
  Anyone holding the link can read the list, forever; the page says so ("Anyone
  with this link can see this list."). Treat a share link like the text it
  contains.
- **Versioned.** `v1.` prefixes the payload. Readers reject unknown versions
  rather than guess; a future format takes `v2.`.
- **Size limit: 4000 characters for the whole link.** Browsers accept far
  longer URLs, but a share link has to survive messengers, mail clients, SMS
  and notes apps, several of which truncate or stop linkifying past a few
  thousand characters (some cap at 4096). TaskPaper compresses well, so this
  holds roughly a hundred actions. `buildShareLink` returns null above the
  limit; the caller then shares text only.
- **Strict decoding, same on both sides.** Unknown version, invalid base64url,
  corrupt or truncated DEFLATE, bytes after the final block, output over
  256 KB (zip-bomb guard) and non-UTF-8 are all rejected. `dart:io`'s zlib
  silently returns partial output for a truncated stream, which would turn a
  link cut short by a messenger into a silently shortened list, so the app
  decodes with a small strict pure-Dart inflater (`raw_inflate.dart`, after
  zlib's `puff.c`) that matches the browser's behaviour. Encoding uses
  `dart:io` (every app target has it; there is no web build). A golden vector
  is shared by `mobile/test/domain/share/share_link_test.dart` and
  `website/tests/e2e/share.spec.ts`.
- **No analytics on `/s`.** The site's GA4, Vercel Web Analytics and campaign
  attribution are rendered by `SiteAnalytics`, which skips private routes, so
  the `/s` HTML contains none of their scripts. `/s` is `noindex, nofollow`
  (meta + `X-Robots-Tag`), sends `Referrer-Policy: no-referrer`, and is not in
  the sitemap. The e2e test fails if `/s` makes any cross-origin request.
  The link preview (Open Graph) is a generic "Shared list from Trayzero": an
  unfurler never sees the fragment.
- **Custom-scheme fallback.** When the system leaves the HTTPS link in the
  browser, the `/s` page has an "Open in Trayzero" button that opens
  `cleartray://share#v1.…`. The app routes these links at cold and warm start (ADR 0009:
  `LaunchLinkRelay` on iOS, `MainActivity` + home_widget on Android, both keep
  the fragment). `openAppLink` hands share links to `openShareLink`, which
  decodes and calls `openSharedTaskPaper` to preview the list at `/import/shared`.
  Nothing is written until the user confirms, and the import can be undone. A
  broken link opens the Inbox with a snack bar explaining why. This hop works
  for every build, including F-Droid and IzzyOnDroid builds signed with other
  keys, and needs no store or portal changes.

## Direct opening and release order

- **iOS.** The Runner entitlement associates `applinks:trayzero.app`. The
  website serves `/.well-known/apple-app-site-association` for
  `368WCFCZ65.app.cleartray`, matching `/s` with a `v1.*` fragment.
  `LaunchLinkRelay` passes cold and warm browsing activities to Dart.
- **Android.** `MainActivity` declares a verified filter for the exact
  `https://trayzero.app/s` path. It routes the VIEW intent through the widget
  launch channel with the original fragment. The website serves
  `/.well-known/assetlinks.json` with the Play app-signing certificate
  verified from a Play-installed APK and the local upload certificate for
  `app.cleartray`. F-Droid and IzzyOnDroid can use the web fallback and its
  custom-scheme button.
- Trayzero generates apex URLs. The native share handlers also accept
  `www.trayzero.app` URLs. The live `www` host redirects to the apex, so a
  tap on a `www` URL can still use the browser fallback.

Enable Associated Domains on the Apple Developer App ID and regenerate the
development and distribution profiles before signing. Publish both association
files on the apex before releasing the app builds. Confirm that each URL returns
JSON with HTTP 200 directly. Allow for Apple's CDN cache. For a development-signed
device build, `applinks:trayzero.app?mode=developer` and Associated Domains
Development in the device settings let iOS fetch the file directly.

Verify cold and warm taps from Notes or Messages on iOS. On a Play-signed Android
build, confirm `adb shell pm get-app-links app.cleartray` shows the apex as
verified, then tap an HTTPS share link. Verify both platforms open the import
preview and that the web fallback still works without a verified app.

## Consequences

- Sharing needs no account, no server and no storage; there is nothing to
  breach, subpoena or pay for.
- A shared list cannot be updated or revoked; re-share to send a new version.
- Very long lists cannot be links and fall back to text.
- The website now has a page that must stay free of analytics; adding a script
  to the root layout outside `SiteAnalytics` would break that promise (the e2e
  test guards it).
