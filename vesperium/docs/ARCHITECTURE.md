# Vesperium: Architecture

Status: in use from Phase 1. Version 0.2. Signatures below show intent until their phase is built.

**Contents:** 1 Principles · 2 Layers · 3 Game engine · 4 Content · 5 Presentation · 6 Saving · 7 Settings and audio · 8 Navigation · 9 Directory structure · 10 Dependencies · 11 Testing · 12 Decision log

---

## 1. Principles

1. **The rules of the game are plain Dart.** The game can be played from start to finish in a unit test, without Flutter, a screen or a file system.
2. **One way to change state.** The interface sends an action; the engine returns a new state. No widget edits game state.
3. **Story lives in data.** Rooms, clues, dialogue, hints and puzzle data are JSON. Puzzle *rules* are Dart.
4. **Check content before players do.** Broken references, unreachable clues and unsolvable puzzles fail the test run, not the game.
5. **No abstraction without a second use.** No game engine, code generation, dependency-injection package or state-management package.

## 2. Layers

```mermaid
flowchart LR
  UI[presentation<br/>widgets, painters] -->|GameAction| C[application<br/>GameController]
  C -->|apply| E[domain<br/>GameEngine, puzzle rules]
  C -->|GameState| UI
  C --> S[data<br/>SaveRepository, SettingsRepository]
  L[data<br/>ContentLoader] --> E
  C --> A[data<br/>AudioService]
```

| Layer | Contains | May import |
|---|---|---|
| `domain` | Models, engine, conditions, puzzle rules | Dart only |
| `application` | Controllers (`ChangeNotifier`) | `domain`, interfaces from `data`, `flutter/foundation` |
| `data` | JSON loading, saves, settings, audio | `domain`, plugins |
| `presentation` | Screens, painters, widgets, theme | `application`, `domain` |

A test scans imports and fails if `domain` imports Flutter.

## 3. Game engine

### State

`GameState` is immutable and holds only what cannot be recalculated:

```dart
final class GameState {
  final String playerName;
  final RoomId currentRoom;
  final Set<ClueId> clues;
  final Set<ClueId> unreadClues;
  final Set<ItemId> items;
  final Set<RoomId> unlockedRooms;
  final Map<PuzzleId, PuzzleProgress> puzzles; // working state, hints used, solved
  final Map<DecisionId, String> decisions;
  final Set<String> seenScenes;
  final EndingId? ending;
}
```

Theories, available hints and the choice of ending C are *derived* from this, so they can never disagree with it.

### Actions and results

```dart
sealed class GameAction {}   // EnterRoom, Inspect, UseItem, PuzzleMove, ResetPuzzle,
                             // RequestHint, AdvanceDialogue, Decide, MarkRead

final class Transition {
  final GameState state;
  final List<GameEvent> events; // ClueFound, PuzzleSolved, RoomUnlocked, SaveCheckpoint...
}

Transition apply(GameState state, GameAction action);
```

`apply` never throws for an impossible action; it returns the same state and an `ActionRejected` event. Events drive sound, animation and saving, so none of those leak into the rules.

### Conditions and effects

A small closed vocabulary, used everywhere in content:

- **Conditions:** `clue`, `item`, `puzzle`, `decision`, `scene`, `all`, `any`, `not`.
- **Effects:** `addClue`, `addItem`, `unlockRoom`, `playScene`, `openPuzzle`, `checkpoint`.

Each is a Dart `sealed class`, so the compiler reports any case left unhandled.

### Puzzles

```dart
abstract interface class PuzzleRules<S, M> {
  S initial();
  S move(S state, M move);     // illegal moves return the same state
  bool isSolved(S state);
  Map<String, Object?> encode(S state);
  S decode(Map<String, Object?> json);
}

abstract interface class SolvablePuzzle<S, M> implements PuzzleRules<S, M> {
  Iterable<List<M>> solutions({int limit = 2});
}
```

**As built in Phase 6.** The generic types above became one simpler interface, `PuzzleRules`. Every board is a short list of whole numbers and every move is `PuzzleMove(target, value)`. Saving, comparing, resetting, hints and solving are therefore written once. `play(board, move)` returns the next board and, sometimes, the key of a reply.

- `Puzzle` joins the rules to the text, hints and effects from `puzzles.json`. `PuzzleProgress` holds the board, hints read and whether it is solved.
- Actions: `PlayMove`, `ResetPuzzle`, `AskHint`. Effects: `openPuzzle`, `solvePuzzle` (for puzzles played with items). Condition: `puzzle`, true once solved. Doors take an `opens` condition and a `closed` text.
- `PuzzleMap`, a test helper, tries every move on every reachable board. It proves that each puzzle has one answer and no dead ends.
- **Complete in milestone 08.** All 14 puzzles use this interface. `Puzzle.details` holds the names and statements written on a board. New boards are built from the shared parts in `board_parts.dart`. `test/helpers/solutions.dart` holds one solution for each puzzle; boards that are too many to try one by one have their own exhaustive test.
- **To add a puzzle:** write its rules class, add a `kind` in `ContentLoader`, an entry in `puzzles.json` with its text, and a board widget in `PuzzlePanel`.

| Rules class | Puzzle | Solver used in tests |
|---|---|---|
| `CombinationRules` | P01 | none (direct test) |
| `ClockRules` | P02 | none (direct test) |
| `LinkedLampsRules` | P03 | All 128 touch sets |
| `PageDiffRules` | P04 | Computes the difference |
| `DialCodeRules` | P05 | Computes the code from the word |
| `TubeRoutingRules` | P06 | All 32 settings |
| `InkTestRules` | P07 | All 24 labellings |
| `StripOrderRules` | P08 | All 720 placements |
| `StitchPathRules` | P09 | Depth-first path search |
| `SeatingRules` | P10 | All 5,040 seatings |
| `TestimonyRules` | P11 | All pairings |
| `StairRouteRules` | P12 | Depth-first route search |
| `ShelfBalanceRules` | P13 | All 20 arrangements |
| `NameFragmentRules` | P14 | Coverage check |

### Story

**As built in milestone 07.** `story.json` holds the characters, the scenes and the endings.

- A `Scene` is made of parts. A part has lines, then choices, another part, or the end. Lines and choices can have conditions; a choice can be offered once only. Every scene checks itself: all parts are reached, all lead to an end, and the player always has an answer.
- `GameState.scene` is the place in the scene being played. It is saved, so a game closed in mid-sentence opens at the same line. While it is set, only `AdvanceScene` and `ChooseAnswer` are allowed.
- Effects: `playScene`, `decide`. Conditions: `scene` (played to its end), `decided` (with or without `as`). Rooms can have `arrivals`, tried on walking in. A door's `closed` is a list of interactions, so a locked door can explain itself or open a puzzle. Solving a puzzle can begin a scene, which waits until the puzzle's last word is closed.
- A decision is settled once. The endings are the options of the decision `name`, and each `Ending` states what must be understood before it is offered. `ChooseAgain` takes back that one decision; `seenEndings` remembers all endings seen.

## 4. Content

```json
{
  "id": "vestibule",
  "title": "The Vestibule",
  "objects": [
    {
      "id": "coat",
      "label": "A coat on the stand",
      "hitArea": { "x": 212, "y": 380, "w": 130, "h": 300 },
      "interactions": [
        {
          "when": { "not": { "clue": "C04" } },
          "text": "vestibule.coat.first",
          "effects": [{ "addClue": "C04" }, { "addItem": "matches" }]
        },
        { "text": "vestibule.coat.again" }
      ]
    }
  ]
}
```

- **As built in Phase 4**, objects have `interactions` and items have `looks`; the last one must always apply. Item uses are in `items.json`. Conditions so far: `item`, `clue`, `flag`, `not`, `all`, `any`. Effects so far: `addItem`, `addClue`, `setFlag`. A *flag* is a lasting change to the world, such as a lit lamp.
- **Added in Phase 5:** `journal.json` holds clues, connections, theories and people. The condition `link` is true once a connection has been made. A theory shows its last stage whose condition is met. `JournalContent` is checked at launch: pictures, clue IDs and connections must all exist, and every connection must join two different clues.
- Text keys follow from IDs: `vestibule.title`, `vestibule.coat.label`, `vestibule.coat.text`. A missing key fails the content test.
- The first interaction whose `when` is true applies.
- All player-visible text sits in `strings_en.json` by key, so translation later needs no code change.
- The player's name is inserted at display time through `{player}`. It is typed on the invitation, cut to 20 characters, and *Rowan Vale* if left empty. The field asks the keyboard not to learn from it.
- IDs match GAME_DESIGN.md exactly: `C04`, `P03`, `D1`.
- `ContentLoader` parses to typed objects at launch and reports the file and key of any error.

**Content validator** (a Dart test, run in CI) checks that every reference exists, every clue and room is reachable, every puzzle has one intended solution where required, each has three hints, and the chapter can be completed for both options of Decision 1 with and without optional clues.

## 5. Presentation

### Scene scaling

- Scenes are drawn on a fixed canvas of **2000 × 900** (20:9). All essential objects sit within the central **1600 × 900** (16:9).
- Phones from 16:9 to 20:9 fill the height and show more or less of the sides. Wider phones get extended dark edges.
- Tablets and foldables fit the central area and place a decorative frame above and below.
- One `SceneTransform` class converts between canvas and screen, and is unit-tested at several sizes.
- Hit areas are enlarged at runtime to at least 48 dp. If two overlap, the nearest centre wins. Hit areas may not overlap in the content itself.
- Objects glint when a room opens and whenever empty space is touched, so nobody has to hunt for them. A setting keeps the marks on.

### Scene layers

1. Background: static, painted once and cached.
2. Furniture and props: SVG; redrawn only when room state changes.
3. Light and shadow: `CustomPainter`, driven by lamp state.
4. Dust and flicker: `CustomPainter` with its own `RepaintBoundary` and one `Ticker`.
5. Interface.

The ticker stops when the app is hidden, a panel covers the room, or reduced motion is on.

### State delivery

`GameController extends ChangeNotifier`, exposed by one `InheritedNotifier`. Widgets that need a small part of the state use a selector widget so that a journal change does not repaint the room.

### Design system

Colours, text styles, spacing and durations live in one `ThemeExtension`. Widgets never contain raw colour values. Phase 2 includes a hidden debug-only gallery screen showing each component.

## 6. Saving

### Format

```json
{
  "schemaVersion": 6,
  "checksum": "a1b2c3d4",
  "state": { }
}
```

The checksum is CRC-32 over the encoded state. It detects damage, not tampering, which is all an offline single-player game needs. It takes about fifteen lines of Dart, so no package is added.

**As built:** version 2 added `links` (connections made) and `readClues`; version 3 adds `puzzles`, each with its board and hints read; version 4 adds the story: scenes seen, decisions, endings seen and the place in a scene; version 5 adds the player's name. Whether a puzzle is solved is worked out from its board on loading. Version 6 adds the checksum. Older saves are upgraded when read.

### Files

In the app's private support directory:

| File | Purpose |
|---|---|
| `save.json` | Current progress |
| `save.bak.json` | The previous good save |
| `save.tmp` | Written first, never read |
| `*.damaged`, `*.newer` | Saves that could not be used, put aside |

### Writing

1. Encode and write to `save.tmp`, flushing to disk.
2. Read it back and verify the checksum.
3. Rename `save.json` to `save.bak.json`.
4. Rename `save.tmp` to `save.json`.

Writes are queued so two can never overlap. If the app is killed between steps 3 and 4, the backup still loads.

**When:** after every change, and once more when the app is put away. One save is written at a time; changes made meanwhile are saved together afterwards.

### Loading

1. Try `save.json`: parse, check version, verify checksum, check that every ID exists.
2. If it is damaged, put it aside, use `save.bak.json`, and tell the player that they are one step back. If it is only missing, the app was stopped between two steps of writing, and the backup is used without a word.
3. If neither can be used, put both aside, say so plainly, and offer a new game. Nothing is deleted.
4. If the storage cannot be read at all, the game can be played but nothing is written, so that a good save is never written over. The player is told.

**Versions.** `migrate(json, from: n)` steps up one version at a time, and each version keeps a sample file in the tests. A save from a *newer* app version is left untouched, with a message to update; it is put aside only if the player chooses to begin again.

**New game** requires confirmation when progress exists.

## 7. Settings and audio

**Settings** use `SharedPreferencesWithCache`: ambience volume, effects volume, mute, text size, high contrast, speech at once, reduced motion, show-objects markers, vibration. Reduced motion and high contrast also follow the phone through `MediaQuery`.

**Audio, as built in milestone 10.**

- `Ambience` and `SoundEffect` in `domain/sound` name every sound. `SoundController` decides what is heard from the place and the settings. `AudioService` is the interface to the device, `DeviceAudioService` its only implementation, and tests use a fake.
- `GameAudio.kt` plays ambience with `MediaPlayer`, fading from one round to the next, and effects with `SoundPool`. It asks for audio focus, falls silent for a call, and leaves the player's own music alone if it was on before the game.
- Each round of ambience is quietest where it begins again, so a gap on a slow phone falls into silence.
- A failure is logged and ignored. If sound cannot start, the game stays silent.
- All files are made by `tool/make_sounds.py`. No recording is used.

## 8. Navigation

- **Screens** (`Navigator`): loading, main menu, name entry, game, settings, credits, chapter ending.
- **Panels inside the game:** room, dialogue, document, inventory, journal, puzzle and pause form one explicit stack in `GameUiController`, which makes Back predictable and testable.

| Back pressed in | Result |
|---|---|
| Document, inventory, journal, puzzle | Closes it; puzzle state is kept |
| Dialogue, and the end of the chapter | Opens Pause. Nothing is decided |
| Room | Opens Pause |
| Pause | Returns to the game |
| Main menu | Leaves the app |

Implemented with `PopScope`, not `WillPopScope`. Apps targeting Android 16 no longer receive the old back callback.

## 9. Directory structure

```text
vesperium/
├── .github/
│   ├── workflows/ci.yml
│   └── ISSUE_TEMPLATE/
├── android/
├── assets/
│   ├── audio/{ambience,effects}/
│   ├── content/chapter_01/
│   │   ├── rooms/              one JSON file per room
│   │   ├── clues.json
│   │   ├── items.json
│   │   ├── dialogue.json
│   │   ├── puzzles.json
│   │   ├── theories.json
│   │   ├── endings.json
│   │   └── strings_en.json
│   ├── fonts/
│   └── images/{rooms,props,portraits,ui}/
├── docs/
│   ├── GAME_DESIGN.md
│   ├── ARCHITECTURE.md
│   ├── PROJECT_PLAN.md
│   ├── TEST_PLAN.md
│   ├── RELEASE_CHECKLIST.md
│   ├── PRIVACY_POLICY.md
│   ├── ASSET_LICENCES.md
│   └── screenshots/
├── integration_test/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── domain/
│   │   ├── engine/             game_engine, game_state, actions, events
│   │   ├── content/            room, clue, item, dialogue, condition, effect
│   │   ├── puzzles/            one file per rules class
│   │   └── journal/            theories
│   ├── application/            game_controller, game_ui_controller, settings_controller
│   ├── data/
│   │   ├── content/            content_loader
│   │   ├── save/               save_repository, save_codec, migrations, crc32
│   │   ├── settings/
│   │   └── audio/
│   └── presentation/
│       ├── theme/
│       ├── common/
│       ├── menu/
│       ├── room/               scene_view, scene_transform, painters/
│       ├── dialogue/
│       ├── inventory/
│       ├── journal/
│       ├── puzzles/            one folder per puzzle
│       ├── settings/
│       └── ending/
├── test/                       mirrors lib/, plus content/ and fixtures/saves/
├── analysis_options.yaml
├── CHANGELOG.md
├── LICENSE
├── pubspec.yaml
└── README.md
```

Folders are created when the phase that needs them begins, not all at once.

## 10. Dependencies

Versions were read from pub.dev on 27 and 28 December 2026.

| Package | Version seen | Publisher | Why it is needed | Added in |
|---|---|---|---|---|
| `material_ui` | 1.14.0 | flutter.dev | Material widgets. Flutter 3.50 deprecated `package:flutter/material.dart` and moved it here; `flutter create` adds it by default | Phase 1 |
| `flutter_svg` | 2.6.0 | flutter.dev | Flutter has no built-in SVG support | Phase 3 |
| `shared_preferences` | 2.5.6 | flutter.dev | Lightweight settings, as specified. We use the newer cached API, because the original one is due to be deprecated | Phase 2 |

Development only: `flutter_test`, `integration_test` (both from the Flutter SDK) and `flutter_lints`.

**Considered and left out**

| Package | Reason |
|---|---|
| Flame | No physics, sprites or real-time loop to justify an engine |
| provider, riverpod, bloc | `ChangeNotifier` and `InheritedNotifier` cover this scope |
| freezed, json_serializable | Adds a build step for a modest number of models |
| google_fonts | Can download fonts at runtime; the game is offline, so fonts are bundled |
| crypto | Only a small checksum is needed |
| audioplayers 6.8.1, just_audio | Both depend on path_provider, which was left out for the reason below, and audioplayers also on http. The game needs one looping sound and short effects, which Android plays by itself |
| path_provider | Newer versions of its Android part are built on JNI, which can bring a native toolchain into the build. The game needs one path, so `MainActivity.kt` gives it in a dozen lines |

### Platform baseline

| Item | Value |
|---|---|
| Flutter | 3.50.x (3.50.4 is the newest 3.50 release tag). Dart 3.14 |
| Android build tools for 3.50 | AGP at least 9.1.1 (template 9.3.1), Gradle at least 9.3.1, Java 17 or later. AGP 10 is rejected |
| Minimum Android | API 24 (Android 7.0), required by Flutter and these plugins |
| Target Android | API 36, supplied by Flutter 3.50.4 (compile 36, minimum 24). No override needed |
| Orientation | Landscape, both directions |
| Manifest | `android:appCategory="game"`. From API 36, orientation locks are ignored on large screens except for apps marked as games |
| Permissions | None in the release build. Checked against the merged manifest |

## 11. Testing

| Kind | Covers |
|---|---|
| Unit | Engine, conditions, all puzzle rules, save codec, migrations, scene scaling |
| Solver | Each applicable puzzle has exactly the intended solutions |
| Content | References, reachability, hint count, missing text |
| Save recovery | Truncated file, wrong checksum, missing file, unknown ID, newer version, stop between each write step |
| Widget | Menus, journal, inventory, each puzzle's completion, large text, Back in every panel |
| Integration | Full chapter for both options of Decision 1; close and resume; all endings |

The engine being plain Dart lets one unit test play the entire chapter in well under a second, so progression bugs surface on every commit.

Details go in TEST_PLAN.md at Phase 1 and grow with each phase.

## 12. Decision log

| # | Decision | Reason | Alternative rejected |
|---|---|---|---|
| 1 | Native Flutter, no game engine | Static scenes, UI-heavy play | Flame |
| 2 | Single `apply` function for all state changes | Testable, replayable, one place to debug | Logic spread across controllers |
| 3 | Content in JSON, puzzle rules in Dart | Story edits without code; rules stay typed and tested | Everything in Dart, or a scripting language |
| 4 | Hand-written JSON parsing with validation tests | No code generation; precise error messages | json_serializable |
| 5 | Temp file, verify, rename, backup | Survives the app being killed mid-write | Single overwrite |
| 6 | Fixed canvas with safe central area | One artwork set for all screens | Separate layouts by screen |
| 7 | Progress only ever adds | Makes dead ends impossible by construction | Consumable items |
| 8 | English text keyed from the start | Cheap now, costly later | Inline strings |
| 9 | `material_ui` instead of `package:flutter/material.dart` | The old library is deprecated in Flutter 3.50 | Building on a deprecated import; writing sliders and text fields from scratch |
| 10 | Layer rules enforced by a test | Rules that are not checked get broken | Relying on review |
| 11 | Painted backgrounds are rendered to images once, during loading. The view and the room are separate images, with moving things between them | Only small moving parts are redrawn each frame, and the scene has depth | Repainting hundreds of shapes every frame |
| 11a | Scene art lives in `presentation/art/` as plain drawing functions | It can be tested and previewed without widgets | Drawing code inside widgets |
| 15 | `ArtCache` holds finished pictures: the title scene and the three most recent rooms | Smooth rooms with bounded memory | Keeping all six rooms in memory |
| 16 | `RoomMap` checks itself when created | A broken or unreachable room can never load | Checks scattered through the code |
| 17 | Touches are resolved in one place, and each object is also a labelled button for screen readers | One rule for overlaps, full accessibility | A separate gesture detector per object |
| 18 | Items are never used up | Keeps progress additive, so nothing can be wasted | Consumable items |
| 19 | Until Phase 8 the save is one text value in SharedPreferences, behind `SaveRepository` | Progress survives now, with no extra plugin | Adding file storage early |
| 20 | The journal is worked out from the state each time; only connections and read marks are stored | It can never disagree with the game | A separately stored journal |
| 21 | A wrong pair of clues has no penalty and gives no hint | Invites trying, keeps the game kind | Limited attempts |
| 22 | Clue pictures are cut from the room paintings and tinted like engravings | One source of art, always matching, no extra files | 34 separate drawings |
| 23 | Mysteries, mist, camera drift and title cards are absent with reduced motion | Nothing needed for play depends on movement | A separate setting |
| 24 | Puzzle boards are lists of whole numbers | One save format, one solver, one reset for every puzzle | A separate state class and codec for each puzzle |
| 25 | Hints live in the journal and open from the puzzle | One place to read them, and they stay available | A second hint window |
| 26 | The clock does not say whether a wrong time is too early or too late | Otherwise it could be solved by halving instead of by thinking | Closer and further replies |
| 27 | The place in a scene is part of the saved state | Nothing said is lost when a phone call closes the game | Restarting the scene |
| 28 | The last decision is taken back by removing it, not by a stored checkpoint | It is the only thing the finale changes, so a second copy of the game is not needed | A checkpoint file |
| 29 | Answers are checked in Dart rules, and the clues that lead to them are proved in tests | The game needs only the answer; the test proves that the clues allow no other | Solvers in the app |
| 30 | Boards that need two things use two touches, never only dragging | Works for every hand and with a screen reader | Drag and drop alone |
| 31 | The private folder comes from a small platform channel instead of `path_provider` | One question does not justify a plugin; this replaces the plan in Phase 0 | `path_provider` |
| 32 | When storage cannot be read, nothing is written in that session | A passing fault must not cost a good save | Starting a new game over it |
| 33 | `savedAt`, `appVersion` and `chapter` are left out of the save | Nothing uses them yet, and a version step can add them | Unused fields |
| 34 | Sound is played by one Kotlin class instead of a package | Fewer dependencies, no network code in the app, and control over fading and focus. It has to be written again for another platform | `audioplayers`, `just_audio` |
| 35 | Sounds are made by a script kept in the project | Their origin can be proved, and any of them can be changed | Sound libraries with licences to track |
| 36 | A room's movement stops behind a dark panel | It cannot be seen, and it costs battery | Drawing it anyway |
| 37 | Panels leave through `PanelSlot`, which makes them untouchable at once | A second touch on a closing panel must not reach the game | Removing panels without a transition |
| 38 | Every drawn button and object can be reached with a keyboard or game controller | Switches and controllers are how some people play | Touch and screen readers only |
| 39 | One walk through the chapter serves the widget test and the phone test | The same play is proved in both places | Two scripts that drift apart |
| 40 | Without an upload key a release build uses the debug key, and `tool/build_release.ps1` refuses it | The game can be tried in release mode by anyone, and the wrong bundle cannot be sent | Failing every release build without the key |
| 12 | Phone and game text sizes multiply, up to double size | Respects both choices and keeps layouts usable | Ignoring one of them |
| 13 | Settings failures never stop the game | Defaults are always usable | An error screen for a preference |
| 14 | Kotlin incremental compilation is off | It can fail on Windows when the project and Pub cache are on different drives | Asking every contributor to move folders |
