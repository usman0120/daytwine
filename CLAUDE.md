# Daytwine: instructions for Claude

Daytwine is an offline-first Android app in Flutter. People keep daily routines and,
with consent, help someone else keep theirs.

| Question | Where |
| --- | --- |
| What to build and why | `docs/blueprint.md` |
| How a screen looks, its words, where it leads | `prototype/index.html`, `docs/screens.md` |
| Colours, sizes, motion | `design/tokens.json` |
| English and Urdu text | `l10n/` |
| Local tables, cloud rules | `database/schema.sql`, `firebase/` |

If two disagree: the prototype wins on looks and words, the blueprint wins on behaviour.
Say so and ask.

## Working method
- Do one small task at a time. Plan first, write tests, write code, run it, then report
  what is unfinished.
- Name the requirement IDs (R1, S4, P2) in every plan and commit.
- If the spec is unclear or contradicts itself, ask. Do not invent features.
- New ideas go in `docs/later.md`, not in the code.

## Layers
- `lib/domain`: plain Dart. Never import Flutter, Drift or Firebase.
- `lib/data`: Drift, Firestore, sync. `lib/features`: screens. `lib/platform`: Android work.
- Screens read only from Drift. Only `lib/data` imports Firestore. Only `lib/platform`
  imports notification, widget and permission packages.
- Import `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`.
- Get the current time from the injected `Clock`. Never call `DateTime.now()` elsewhere.

## Data rules that must not break
- A log and its outbox row are saved in one transaction.
- Events are added, never edited or deleted. Undo is a new `void` event.
- "Missed" is calculated from the schedule, never stored as an event.
- Editing a routine creates a dated version. Past days keep their old version.
- Days are the doer's local date as `YYYY-MM-DD`. Moments are UTC plus zone name.
- `day_results` is a cache. It must be possible to rebuild it from events.
- Firestore's own offline persistence stays off.
- One Firestore document per space per day. Do not add a document per log.
- Budget per active person per day: 50 reads, 16 writes. State any increase.

## Privacy and safety
- No secrets in the repository. No routine names, notes or prayer data in logs or crash reports.
- Say "marked done by", never "verified".
- Helpers never log for an adult, accept routines or invite other watchers.
- Skip and excuse reasons never sync to a shared space, except inside a daily update the
  doer chose to send.
- A new shared field or text needs a size limit in the rules.
- Any change to `firebase/firestore.rules` needs a new test. Run `npm test` in `firebase/`.
- Do not add permissions beyond the list in the spec.

## Daily updates
- One card per person per day, and one reply per reader: a stamp and up to 140 characters.
  A new reply replaces the old one. Never build threads, typing states or message lists.
- The card is a snapshot built on the doer's phone from the "Include" choices. Prayers are
  off by default, and the totals must leave them out too.
- Automatic sending is off by default. The phone sends it. Show the real sending time.
- Report and Block stay one tap away on every card from another person.

## Interface
- Before building a screen: open `prototype/index.html?start=ID` in a browser at 390 x 844,
  take a screenshot in light, dark (`&theme=dark`) and Urdu (`&lang=ur`), then build it.
  Compare your screenshot with it before you say it is done.
- The prototype is a visual reference in HTML. Do not copy its code or use a web view.
  Its names, dates and numbers are examples. Never ship them.
- Four tabs: Today, Calendar, People, Settings. The Add button floats at the bottom start
  corner above the tabs on the first three. The owner placed it there: do not move it.
- Three ideas carry the look: the sky (now), the day line (today), the colour calendar (past).
  Do not add card grids, gradients, mascots or confetti. Emoji appear only as mood and stamps.
- Sky scenes are drawn with `CustomPainter`, with no image files. Cache calendar months and
  redraw only the days that changed.
- A missed routine leaves a pale space. Never red, never blaming words.
- Colour is never the only signal: also use a tick, a ring and a label.
- Touch targets are at least 48 dp. Check light, dark, Urdu, 200% text and reduced motion.

## Languages
- English is the source, Urdu ships with it, and more come later. No text in widgets.
- Start from `l10n/app_en.arb` and `l10n/app_ur.arb`. Placeholders are `{v0}`, `{v1}`: give
  them clear names, and add plural forms when you first use a string.
- `l10n/sample_texts_en_ur.json` holds example sentences with names, dates and numbers.
  Turn them into strings with placeholders when you build that screen.
- Use start and end, never left and right. Legal pages stay in English until the Urdu is checked.

## Tracking types
`tick`, `count` (with unit and quick buttons), `timer`, `clock`, `steps`, `rating`.
Never write separate logic for prayer, water or study. They are settings on one engine.

## Do not build
Chat threads, public feed, leaderboards, points, levels, projects, task dependencies, ads, location tracking, AI coach, FCM or
Cloud Functions, billing, medicine doses or advice.

## Before saying a task is done
`dart format .`, `flutter analyze`, `flutter test`, then run the app and check airplane mode.
