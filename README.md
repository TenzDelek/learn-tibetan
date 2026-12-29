<img src="docs/app-icon.png" width="96" alt="App icon: a smiling kid leaning into the frame">

# Learn Tibetan

An iPhone app that takes a learner from the first Tibetan letter to reading and saying real words. It teaches the script in the order textbooks use, then everyday spoken Lhasa Tibetan.

It works offline, needs no account, and has no ads.

## Status

Early development. The app builds and runs in the simulator, but it is not ready for learners yet:

- The lessons are a **draft** and still need checking by a native speaker.
- There are **no audio recordings** yet. Until they are added, the app shows a written pronunciation for every item and leaves out listening questions.
- There is **no stroke-order data** yet. Until it is added, tracing is free-hand over a grey letter.

## What it does

- **Reading path** in eight units: the 30 consonants, the 4 vowels, suffixes, letters on top, letters underneath, prefixes, reading whole words, and everyday phrases.
- **Syllable breakdown.** Any syllable can be opened to see its parts colour-coded: prefix, letter on top, root letter, letter underneath, vowel and suffixes.
- **Exercises built on recall:** pick the letter for a sound, pick the sound for a letter, build a syllable from tiles, tap the root letter, trace the letter.
- **Review** that brings each item back just before it would be forgotten, using the [FSRS](https://github.com/open-spaced-repetition/swift-fsrs) algorithm.
- **A gentle streak** that can be frozen or repaired, and one optional daily reminder.
- A first-launch question (heritage speaker, complete beginner, or reader of prayers and texts) that only changes a few defaults.

## Requirements

- A Mac with **Xcode 26** or newer
- **iOS 26** or newer (simulator or iPhone)
- [**XcodeGen**](https://github.com/yonaskolb/XcodeGen), because the Xcode project file is generated and not kept in the repo

## Run it

```sh
brew install xcodegen          # once
git clone https://github.com/TenzDelek/learn-tibetan.git
cd learn-tibetan
xcodegen generate
open LearnTibetan.xcodeproj
```

In Xcode, choose the **LearnTibetan** scheme and an iPhone simulator, then press Run (⌘R). The first build downloads one Swift package (`swift-fsrs`), so it needs a network connection.

Run `xcodegen generate` again whenever you add, move or delete a source file, or change `project.yml`.

### From the command line

```sh
xcodebuild -project LearnTibetan.xcodeproj -scheme LearnTibetan \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -derivedDataPath build build

xcrun simctl boot "iPhone 17"
xcrun simctl install booted build/Build/Products/Debug-iphonesimulator/LearnTibetan.app
xcrun simctl launch booted app.learntibetan.LearnTibetan
```

Replace `iPhone 17` with any simulator you have installed (`xcrun simctl list devices`).

### On a real iPhone

The bundle id in `project.yml` (`app.learntibetan.LearnTibetan`) is a placeholder. Change it to one of your own, run `xcodegen generate`, then pick your team under **Signing & Capabilities** in Xcode.

## Project layout

| Path                                     | What it holds                                                                                                                             |
| ---------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- |
| `project.yml`                            | The XcodeGen description of the app target                                                                                                |
| `LearnTibetan/App`                       | App entry point                                                                                                                           |
| `LearnTibetan/Features`                  | Screens: onboarding, home, lessons, exercises, breakdown, tracing, settings                                                               |
| `LearnTibetan/Support`                   | Shared model, audio player, progress storage, Tibetan text view, theme (colours and motion), shared components (buttons, trays, stickers) |
| `LearnTibetan/Content`                   | Lessons, audio and stroke data, shipped inside the app                                                                                    |
| `LearnTibetan/Resources/Fonts`           | The Tibetan fonts the learner can choose between in Settings                                                                              |
| `LearnTibetan/Resources/Assets.xcassets` | App icon and the sticker illustrations                                                                                                    |
| `design/stickers`                        | Source for each sticker (a JSON spec and the SVG built from it), and `sync-assets.sh` to copy the SVGs into the asset catalog             |
| `design/app-icon`                        | The kid drawn for the app icon (a sticker spec and its SVG) and the script that places it on the brand gradient                           |
| `Packages/TibetanCore`                   | The logic with no user interface: syllable parser, course loading, exercise generation, review scheduling, streak rules, stroke matching  |
| `docs/research`                          | Research behind the feature choices, with sources                                                                                         |

## Adding content

All teaching content is plain files, so it can be changed without touching code.

### Lessons

Each file in `LearnTibetan/Content/units/` is one unit. It lists its items (letters, syllables, words, phrases) and the lessons that teach them:

```json
{
  "id": "consonants",
  "title": "The 30 consonants",
  "summary": "Every letter, its sound and how to write it.",
  "lessons": [
    {
      "id": "consonants-1",
      "title": "ཀ ཁ ག ང",
      "items": ["ka", "kha", "ga", "nga"]
    }
  ],
  "items": [
    {
      "id": "ka",
      "kind": "letter",
      "tibetan": "ཀ",
      "phonetic": "ka",
      "wylie": "ka",
      "note": "High tone. Like the k in “skate”, with no puff of air."
    }
  ]
}
```

- `kind` is one of `letter`, `vowel`, `syllable`, `word` or `phrase`.
- `wylie`, `meaning` and `note` are optional. A lesson can also have an `intro`, a list of paragraphs shown before it starts.
- Item ids must be unique across the whole course. A lesson may use items from another unit.
- Exercises are generated from the items, so there is nothing else to write.

### Audio

Put recordings in `LearnTibetan/Content/audio/`, named by item id:

| File           | Use                                                                     |
| -------------- | ----------------------------------------------------------------------- |
| `ka.m4a`       | Normal speed                                                            |
| `ka-slow.m4a`  | Slow version (optional; without it the normal recording is slowed down) |
| `ka-spell.m4a` | The syllable spelled aloud (optional)                                   |

### Stroke order

Run a debug build, open **Settings → Draw stroke order**, pick a letter and draw its strokes in order. The drawing is saved in the app's Documents folder and used straight away. To ship it, copy the saved file into `LearnTibetan/Content/strokes/` as `<item-id>.json`.

### Checking content

In a debug build, **Settings → Content report** lists any problems found in the lesson files and which items still have no recording or stroke data.

## Debug launch arguments

Debug builds can open one screen directly, which is handy when working on it. Set these under **Product → Scheme → Edit Scheme → Arguments**, or pass them to `xcrun simctl launch`:

| Arguments                                       | Opens                                                                                                                                  |
| ----------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------- |
| `-profile beginner`                             | Skips the first-launch question (`heritage`, `beginner` or `reader`)                                                                   |
| `-debugScreen lesson:consonants-1 -debugStep 3` | A lesson, at a given step                                                                                                              |
| `-debugAnswer right`                            | With a lesson step: answers the exercise on arrival (`right` or `wrong`; `pick` places two tiles in a build exercise without checking) |
| `-debugScreen complete`                         | The end-of-session screen                                                                                                              |
| `-debugScreen leave:consonants-1`               | A lesson with the "leave this session?" tray open                                                                                      |
| `-debugScreen onboarding`                       | The welcome screen (`onboarding:question` for the first-launch question)                                                               |
| `-debugScreen breakdown:བསྒྲུབས`                | The breakdown of a syllable or word                                                                                                    |
| `-debugScreen trace:ka`                         | Tracing for one item                                                                                                                   |
| `-debugScreen authoring`                        | The stroke-order drawing screen                                                                                                        |
| `-debugScreen fonts`                            | The list of Tibetan fonts                                                                                                              |
| `-debugScreen profile`                          | The "About you" tray from Settings                                                                                                     |
| `-debugScreen settings`                         | The app opened on a tab other than Home (`draw`, `about` or `settings`)                                                                |
| `-debugTray streak`                             | Home, with the streak tray open                                                                                                        |
| `-debugScroll 300`                              | Home, scrolled down by that many points                                                                                                |
| `-debugDaysAhead 3`                             | Moves the app's clock forward, to see the review queue and streak a few days later                                                     |
| `-tibetanFont monlam`                           | Sets the Tibetan font, by its case name in `TibetanTypeface` (`jomolhari`, `monlam`, `qomolangmaDrutsa`, …)                            |

## Credits and licences

- The code is released under the [MIT licence](LICENSE).
- The Tibetan fonts come from [OpenPecha’s open collection of Tibetan fonts](https://openpecha.github.io/tibetan-fonts/). Each font’s own copyright and licence is listed in [LICENSES.txt](LearnTibetan/Resources/Fonts/LICENSES.txt), next to the font files.
- Review scheduling uses [swift-fsrs](https://github.com/open-spaced-repetition/swift-fsrs) (MIT).
