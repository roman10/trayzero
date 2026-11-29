# Trayzero store screenshot galleries

Trayzero's headed gallery leads with the task workflow. On phones, the first three
screens show how you clear the inbox, capture what is on your mind and find a next
action. The iPad opens with the side-by-side Inbox workspace. The first card in
each gallery uses a deep amber ground, followed by cream cards. Each card pairs
one large headline with a real capture of the feature it describes.

The Play caption band uses 15.5% of the canvas height. The visible app UI spans
about 82% of each card's width and height, preserving its aspect ratio and keeping
app navigation visible. Each Play locale pairs local-language headlines with app
UI and example tasks in the same language. This follows both stores' advice to
lead with real app UI and the strongest features. Visual review establishes
legibility and fit. An experiment would be needed to measure conversion lift.
[Apple asset best practices](https://developer.apple.com/app-store/asset-best-practices/) · [Google Play preview asset guidance](https://support.google.com/googleplay/android-developer/answer/9866151?hl=en)

## Prepared files

| Store | Locale and placement | Size | Files |
|---|---|---|---|
| Google Play | English (U.S.) phone | 1080 × 1920 | [8 PNGs](../fastlane/metadata/android/en-US/images/phoneScreenshots/) |
| Google Play | German phone | 1080 × 1920 | [8 PNGs](../fastlane/metadata/android/de-DE/images/phoneScreenshots/) |
| Google Play | Portuguese (Brazil) phone | 1080 × 1920 | [8 PNGs](../fastlane/metadata/android/pt-BR/images/phoneScreenshots/) |
| App Store | English (U.S.) iPhone Dynamic Island large | 1320 × 2868 | [8 PNGs](../ios/fastlane/screenshots/en-US/) |
| App Store | English (U.S.) iPhone Dynamic Island medium | 1206 × 2622 | [8 PNGs](../ios/fastlane/screenshots/en-US/iphone-6.3/) |
| App Store | English (U.S.) iPad 13-inch | 2064 × 2752 | [8 PNGs](../ios/fastlane/screenshots/en-US/ipad-13/) |
| App Store | German iPhone Dynamic Island large | 1320 × 2868 | [8 PNGs](../ios/fastlane/screenshots/de-DE/) |
| App Store | German iPhone Dynamic Island medium | 1206 × 2622 | [8 PNGs](../ios/fastlane/screenshots/de-DE/iphone-6.3/) |
| App Store | German iPad 13-inch | 2064 × 2752 | [8 PNGs](../ios/fastlane/screenshots/de-DE/ipad-13/) |

Upload by placement and numeric filename order. The root iOS folder contains the
large iPhone PNGs, with medium iPhone and iPad in separate subfolders. For German
iPhone and iPad placements, capture with the iOS driver and
`--dart-define=TRAYZERO_SCREENSHOT_LOCALE=de`, then render
`mobile/store_captions/ios/de-DE.toml`. The driver saves raw captures under
`docs/app-store-listing/screenshots/<device>/de-DE/`.
Each Play TOML includes localized `alt` text in upload order for the matching
screenshots. [Apple screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/) · [Google Play translation guidance](https://support.google.com/googleplay/android-developer/answer/9844778?hl=en)

## Render and check

The renderer uses the release workspace’s `mobile/` layout and original
captures. Run from that workspace’s root with Python 3.11+, ImageMagick 7 and
the macOS `Avenir-Next-Heavy` font. Set `font` in a TOML file to override the default.

```bash
python3 mobile/tool/caption_screenshots.py
python3 mobile/tool/caption_screenshots.py mobile/store_captions/play/en-US.toml
python3 mobile/tool/caption_screenshots.py --check
```

The TOMLs under `play/` and `ios/` identify each original capture and its export
path. The iPhone TOML shares headlines between its large and medium variants.
Use `\n` for a deliberate line break. The renderer checks the text fits on one
or two lines and requires a capture at the exact canvas dimensions. With the
same font and ImageMagick build, the RGB PNGs are reproducible. The renderer
writes local files and preserves the original capture folders and release packets.

When adding a language, capture the actual localized UI with fictional localized
tasks and write the captions and alt text for that audience. Review the first
three cards at thumbnail size, then open each image at full size to check the UI
and accents. For text-only Fastlane updates use `--skip_upload_screenshots` with
Supply or `skip_screenshots` with Deliver.
