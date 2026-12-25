# Daytwine

Shared daily routines: keep your own day, and help someone keep theirs. Offline-first Flutter app for Android.

## Where it stands

The whole app of `docs/blueprint.md` is written. What is left needs its owner: `docs/release.md`.

## Start here

1. Double-click `prototype/index.html` and tap through the whole app.
2. Open this folder in Claude Code. It reads `CLAUDE.md` by itself.
3. Paste the first prompt from "First prompts, in order" in `docs/blueprint.md`.

## What is inside

| Path | What it is |
| --- | --- |
| `prototype/index.html` | The complete app to tap: 68 screens, 18 sheets, English and Urdu, light and dark |
| `docs/blueprint.md` | Requirements, design rules, technical spec, build plan |
| `docs/screens.md`, `docs/screens/` | Every screen with its ID and links, and pictures of them |
| `docs/legal/` | Draft legal texts. Have them checked, then fill in `lib/app/app_facts.dart` |
| `docs/release.md`, `docs/store/` | How to publish, store texts, answers for the Google Play forms |
| `lib/`, `test/`, `android/`, `packages/phone_widget/` | The app, its tests, and its Android parts |
| `firebase/site/`, `tool/build_site.py` | The web pages: invites, account deletion, legal |
| `design/tokens.json` | Colours, sizes, motion |
| `l10n/` | English and Urdu text. A native speaker should review the Urdu |
| `database/schema.sql` | 20 local tables |
| `firebase/` | Security rules, indexes and 67 checks |

Run the rule checks: `cd firebase`, `npm install`, `npm test`. Needs Node.js and Java 21. They use a demo project, so nothing touches a real one.

The prototype loads its font from Google Fonts. Without internet it falls back to a system font.

## Build and check the app

Needs Flutter 3.50.4 and Android SDK platform 37.

```
flutter pub get
dart format .
flutter analyze
flutter test
```

`flutter test --update-goldens` renews the test images. Make them on Windows, and look at each one before you commit it.
