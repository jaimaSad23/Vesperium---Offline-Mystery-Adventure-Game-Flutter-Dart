# Test plan

## Automatic tests

| Command | What it proves | Count |
|---|---|---|
| `flutter analyze` | No errors, warnings or notes | |
| `flutter test` | Rules, content, saving, screens, sound, store files | 374 expected |
| `flutter test integration_test` | The whole chapter on a real phone, with real files, pictures and sound | 2 |

`flutter test integration_test` removes the app from the phone afterwards, and the player's save with it.

| Area | Where |
|---|---|
| Every puzzle has one answer and no dead ends | `test/domain/puzzles/` |
| Every scene ends, every ending can be reached | `test/domain/story/chapter_story_test.dart` |
| No order of play gets stuck: 200 random games | `test/domain/story/any_order_test.dart` |
| The whole chapter through the screens, twice | `test/presentation/full_chapter_test.dart` |
| 300 random touches never lose the way | `test/presentation/full_chapter_test.dart` |
| Damaged, interrupted and newer saves | `test/data/save/`, `test/application/saving_test.dart` |
| Large text, small phones and tablets, screen readers | `test/presentation/` |

## Results

| Date | Version | Result | Reported by |
|---|---|---|---|
| 28 Dec 2026 | 0.10.1 | 362 of 363 passed; the failure was a mistake in the test, since corrected | Project owner |
| | 1.0.0 (13) | Not run yet | |

Checked separately on 28 December 2026, with a copy of the rules written in Python: 4,000 random games all reached an ending. This does not replace a run of the tests above.

## By hand, on a phone, with the release build

| # | Do this | Expected | Result |
|---|---|---|---|
| 1 | Install, open, read the menu | Music fades in, nothing stutters | |
| 2 | Play from the letter to an ending. Note the time | 60 to 90 minutes, never stuck | |
| 3 | Close the app in the middle of a puzzle, a scene and a walk | Opens at the same place | |
| 4 | Take a call, lock the phone, switch apps | Sound stops and returns | |
| 5 | Aeroplane mode | No difference | |
| 6 | Largest text in the phone and in the game | Everything can be read and reached | |
| 7 | Mute, and reduced motion | The chapter can still be finished | |
| 8 | TalkBack: menu, one room, journal, one conversation | Everything is named | |
| 9 | Begin again, and Keep my place | Only the first forgets | |
| 10 | Your own music playing first | It goes on | |
| 11 | A second phone, if possible an older or slower one | As above | |

## Players

Five people who have not seen the game. Do not help them. Write down where they stop for more than five minutes, and every hint they read. A puzzle whose third hint most of them needed should be made clearer.
