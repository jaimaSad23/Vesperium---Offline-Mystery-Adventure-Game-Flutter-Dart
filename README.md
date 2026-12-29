<div align="center">

<img src="vesperium/store/graphics/feature_graphic_1024x500.png" alt="Vesperium: a candlelit library at night, with a door of violet light standing ajar" width="100%">

# Vesperium

**The Library That Remembers You**

An original, fully offline mystery adventure for Android, built with Flutter.

[Visit the website and download the game](https://jaimasad23.github.io/Vesperium---Offline-Mystery-Adventure-Game-Flutter-Dart/)

![Flutter 3.50+](https://img.shields.io/badge/Flutter-3.50%2B-1B2540?logo=flutter&logoColor=white)
![Dart 3.14](https://img.shields.io/badge/Dart-3.14-1B2540?logo=dart&logoColor=white)
![Android 7.0+](https://img.shields.io/badge/Android-7.0%2B-1B2540?logo=android&logoColor=white)
![Offline](https://img.shields.io/badge/network-none-6E5A8A)
![Status](https://img.shields.io/badge/status-release_candidate-C9A45C)

[The game](#the-game) · [Screens](#screens) · [Engineering](#engineering) · [Download](#download) · [Run it](#run-it) · [Tests](#tests) · [Documents](#documents)

</div>

---

> *You have been appointed. Please come before the lamps go out.*

An unsigned letter makes you keeper of a library above a harbour town. Your name is already in the register, in an entry seventeen years old. The keeper before you has vanished, and nobody can tell you his name, because nobody can remember it.

## The game

| | |
|---|---|
| **Explore** | Six rooms, painted entirely in code |
| **Investigate** | 34 clues in a detective journal. Join two that belong together and watch your theories change |
| **Solve** | 14 different puzzles, each with three free hints. No timers, no way to fail |
| **Decide** | Two decisions and three endings |
| **Listen** | Original music, one soundscape for each room, and 16 effects |

No advertisements, purchases, accounts, analytics or tracking. The published app does not ask for internet access.

## Screens

| | |
|:---:|:---:|
| ![The main menu](vesperium/docs/screenshots/01_menu.png)<br>**Main menu** | ![The Vestibule](vesperium/docs/screenshots/02_vestibule.png)<br>**The Vestibule** |
| ![The Great Reading Room](vesperium/docs/screenshots/03_reading_room.png)<br>**The Great Reading Room** | ![A conversation with Mr. Lisle](vesperium/docs/screenshots/04_conversation.png)<br>**A conversation** |
| ![The detective journal](vesperium/docs/screenshots/05_journal.png)<br>**The detective journal** | ![The Stopped Clock puzzle](vesperium/docs/screenshots/06_puzzle.png)<br>**A puzzle: The Stopped Clock** |
| ![The Bindery](vesperium/docs/screenshots/07_bindery.png)<br>**The Bindery** | ![The Keeper's Study](vesperium/docs/screenshots/08_study.png)<br>**The Keeper's Study** |

<!-- Remove the next line once these files are replaced with screenshots from a phone. -->
<sub>Previews rendered from the game's own drawing code. Some buttons are left out, and details may differ on a phone.</sub>

## Engineering

The project favours small, checkable parts over packages. The only packages outside the Flutter SDK are `material_ui` and `shared_preferences`.

```mermaid
flowchart LR
  P["presentation<br/>screens, painters, animation"] -->|actions| A["application<br/>controllers"]
  A -->|new state| P
  A --> D["domain<br/>rules and story engine<br/>plain Dart"]
  A --> T["data<br/>content, saves, sound"]
  T --> D
```

- **One way to change the game.** The interface sends an action; a pure function returns a new immutable state. The whole chapter can be played in a unit test, without a screen.
- **Story as data.** Rooms, clues, conversations, hints and puzzle data are JSON. Everything is checked at launch, so a broken reference is found by a test and not by a player.
- **Puzzles proved by search.** Tests check that the answers are unique and that no puzzle has a dead end, including 5,040 seatings and 128 lamp patterns.
- **Saves that survive.** Each save is written beside the old one, read back, and only then put in its place, with a checksum and a backup. Tests stop the write at every step.
- **No image files for the rooms.** Rooms, characters and items are drawn with `CustomPainter`, painted once into cached pictures, with only light, dust and rain redrawn.
- **Sound made from arithmetic.** All music and effects are synthesised by [`tool/make_sounds.py`](vesperium/tool/make_sounds.py) and played by one small Kotlin class.
- **Layers enforced by a test.** A forbidden import fails the test run.

The reasons, and the alternatives that were rejected, are in the [decision log](vesperium/docs/ARCHITECTURE.md#12-decision-log).

### Accessibility

Large text up to double size, high contrast, reduced motion, marks on everything that can be touched, speech shown at once, and full play without sound. Rooms can be used with a keyboard or game controller. Menus, journal and conversations are labelled for screen readers; some puzzles rely on sight.

### Project structure

```text
lib/
  domain/          rules, puzzles, story engine
  application/     controllers for the game, settings and sound
  data/            content loading, save files, settings, audio
  presentation/    screens, painters, theme, animation
assets/            story content, fonts, sound
test/              unit, content and widget tests
integration_test/  the whole chapter on a real phone
tool/              sound synthesis, release and screenshot scripts
site/              the website, published with GitHub Pages
store/             Google Play texts, graphics and declarations
docs/              design, architecture, test plan, release checklist
```

## Website

[Visit the website and download the game](https://jaimasad23.github.io/Vesperium---Offline-Mystery-Adventure-Game-Flutter-Dart/)

## Download

The newest signed app is `vesperium.apk` under Releases, and the website in [`site/`](vesperium/site/index.html) links to it. It needs Android 7.0 or later.

## Run it

You need Flutter 3.50 or later, the Android SDK, JDK 17 or later, and a phone or emulator with Android 7.0 or later.

```bash
cd vesperium
flutter pub get
flutter run
```

## Tests

```bash
flutter analyze
flutter test
flutter test integration_test   # needs a phone; removes the app and its save afterwards
```

The tests cover every puzzle, every scene and ending, damaged and interrupted saves, small phones and tablets with large text, 200 games played in random order, and the complete chapter through the real screens. Results are recorded in the [test plan](vesperium/docs/TEST_PLAN.md).

## Documents

| Document | Contents |
|---|---|
| [Architecture](vesperium/docs/ARCHITECTURE.md) | Structure, saving, dependencies, decision log |
| [Game design](vesperium/docs/GAME_DESIGN.md) | Story, puzzles and endings. **Contains every solution** |
| [Test plan](vesperium/docs/TEST_PLAN.md) | What is tested, how, and the results |
| [Release checklist](vesperium/docs/RELEASE_CHECKLIST.md) | From this repository to Google Play |
| [Changelog](vesperium/CHANGELOG.md) | Changes by version |
| [Privacy policy](vesperium/docs/PRIVACY_POLICY.md) | In short: nothing is collected |

## Licence and credits

No licence has been chosen yet, so all rights are reserved: please ask before you reuse code, story, art or sound.

The typefaces are Cormorant Garamond and Literata, under the SIL Open Font License. Every asset and its source is listed in [asset licences](vesperium/docs/ASSET_LICENCES.md).

This project was developed with the help of an AI assistant (Claude), which wrote code, art, sound and documentation under the direction of the project owner, who ran and tested it.
