# Vesperium: Project Plan

Status: Phase 0 draft for approval. Version 0.1. Policy facts checked 27 December 2026.

**Contents:** 1 Running record · 2 Risks · 3 Milestones · 4 Google Play readiness · 5 GitHub plan · 6 Decisions needed

---

## 1. Running record

Updated at the end of every task.

| | |
|---|---|
| **Completed** | Phase 0 documents. Phase 1A foundation: on 28 Dec 2026 you reported a clean analysis, 16 of 16 tests, a debug APK and launch on an LE2111 phone |
| **Verified** | Phase 2, visual foundation, on 28 Dec 2026: clean analysis, 48 of 48 tests, debug build and launch on an LE2111 phone, look approved by you |
| **To watch** | 233 frames were skipped once at startup in a debug build. Not yet measured in profile mode. Profile builds now print slow frames every 600 frames |
| **Passed tests** | Phase 3, exploration engine: 86 of 86 tests and a run on an LE2111 phone, 28 Dec 2026. The walk through all six rooms by hand was not reported |
| **Passed tests** | Phases 4 and 5, inventory and detective journal: clean analysis and 140 of 140 tests, 28 Dec 2026. Use on the phone not reported |
| **Partly verified** | Milestone 06, puzzle engine with P02, P03 and P04: clean analysis and 188 of 189 tests, 28 Dec 2026. The failing test looked for a word without its comma and was corrected; the new run was not reported |
| **Partly verified** | Version 0.10.1 on 28 Dec 2026: 362 of 363 tests passed. The one failure was a mistake in the test, corrected in 0.10.2. Phone checks not reported. Milestone 07, story system: not reported as run. Milestone 08, complete chapter: all 14 puzzles, all 34 clues, seven items, Nerys's account of the last evening, the player's name. The temporary steps of 07 are gone. Milestone 09, persistence: save files, checksum, backup, recovery, notices. Milestone 10, polishing: original sound, transitions, animation, comfort settings, keyboard use, cheaper drawing. 363 tests expected in all |
| **Project structure** | `lib/` in four layers, `assets/fonts/`, `test/`, `android/`, `docs/` |
| **Outstanding** | 1A: manual phone checks and first commit. 1B: CI, changelog and test plan are written; the first release bundle has not been built. Decisions in section 6 |
| **Known bugs** | None open. Fixed in 0.10.1 and confirmed by your run: since milestone 08 the content loader refused a puzzle that begins a scene, so no game could be loaded. On 28 Dec 2026 version 0.9.0 gave 85 passed and 175 failed for this reason |
| **Architectural decisions** | See ARCHITECTURE.md, section 12 |
| **Awaiting verification** | Milestones 11 and 12, version 1.0.0 (13): quality assurance and release preparation. 374 tests expected, two more on the phone. See TEST_PLAN.md and RELEASE_CHECKLIST.md |
| **Next milestone** | Only the owner can do what is left: phone checks, players, the upload key, creator and contact, screenshots, Play Console and the closed test |

## 2. Risks

| Risk | Likelihood | Impact | Plan |
|---|---|---|---|
| **Artwork takes longer than code.** Six premium scenes and two portraits, with no artist named | High | High | Finish the Vestibule to final quality in Phase 3 and measure the time before committing to the rest. Reuse a shared prop library. Fall back to stronger lighting and simpler shapes, never to unlicensed images |
| **The name is in use.** A browser MMORPG called *Vesperium* is in public development at vesperium.app | High | Medium | Decide before Phase 1. Search Google Play and trademark registers yourself. The full title helps to distinguish it but does not remove the risk. I am not a lawyer |
| Plugins lag behind Flutter 3.50 and AGP 9 | Medium | High | In Phase 1, make a throwaway branch with all four plugins and build a release bundle before relying on them |
| Puzzles too hard or unclear | Medium | High | Test on paper with 3 people before Phase 6 and with 5 on device in Phase 10. Any puzzle where most need the third hint is redesigned |
| Chapter shorter or longer than 60–90 minutes | Medium | Medium | Time every playtest. Adjust text and hints first, puzzles last |
| Slow rendering on low-end phones | Medium | Medium | Cached backgrounds, one ticker, profile-mode measurements from Phase 3 |
| Lost or damaged saves | Low | High | Backup, checksum and forced-interruption tests |
| Fewer than 12 testers available | Medium | High | Start recruiting in Phase 9; aim for 20 |
| Unlicensed asset slips in | Low | High | No file enters `assets/` without a line in ASSET_LICENCES.md |
| Scope growth | Medium | High | New ideas go to a "Later" list. The first release is this chapter only |
| Lost upload key | Low | High | Play App Signing, plus two offline backups of the upload key |

## 3. Milestones

A phase is finished only when **you** have run the commands and shared the results.

| Phase | Delivers | Accepted when |
|---|---|---|
| **0** Requirements | These documents | You approve section 6 |
| **1** Setup | Flutter project, lint rules, CI, first tests, repository | `flutter analyze` is clean, tests pass, CI is green, and a release bundle builds with all planned plugins on a trial branch |
| **2** Design system and menu | Theme, fonts, components, main menu, settings, credits | Menu is correct at 16:9, 20:9 and tablet sizes; text contrast at least 4.5:1; settings survive a restart |
| **3** Rooms | Scene scaling and layers; Vestibule in final art; the other five as greyboxes | You can walk through all rooms; steady 60 fps in profile mode on your phone; art time measured |
| **4** Interaction and inventory | Engine, conditions, effects, objects, items | P01 can be played on device; every tap target is at least 48 dp |
| **5** Journal and clues | Journal, clue data, theories | All 34 clues load and display; unread markers work |
| **6** Puzzles | Rules, solvers and interfaces, delivered in four groups | All 14 solvable on device; solver tests pass; each has three hints and a reset |
| **7** Narrative | Dialogue, decisions, endings, all final text | A full-chapter unit test reaches every ending; you have read all text aloud once |
| **8** Saving | Save, recovery, migration, new-game confirmation | All recovery tests pass; stopping the app at 10 random points never loses more than the last action |
| **9** Sound and polish | Audio, animation, remaining room art | All rooms final; the game can be finished muted and with reduced motion |
| **10** Testing and optimisation | Integration tests, playtests, performance | 5 people finish without help from you; no known crash or blocker |
| **11** Release preparation | Signed bundle, store listing, policy pages | Release build tested on a physical phone; checklist complete |
| **12** Play testing and release | Closed test, production application | Google grants production access and you publish |

**Phase 6 groups:** P01–P04 · P05–P08 · P09–P11 · P12–P14.

**Order note.** Phase 4 needs simple saving for comfortable testing, so a minimal save appears there. Full recovery work stays in Phase 8.

## 4. Google Play readiness

Everything here must be checked again in Phase 11. Google decides approval; nothing in this plan guarantees it.

### Confirmed requirements

| Topic | Requirement | Source |
|---|---|---|
| Target API | New apps must target Android 16 (API 36) or higher since 31 August 2026. The level usually rises each August, so a release after August 2027 may need the next one | [Target API policy](https://support.google.com/googleplay/android-developer/answer/11926878) |
| Closed testing | Personal accounts created after 13 November 2023 need at least 12 testers opted in for 14 days in a row before applying for production | [Testing requirements](https://support.google.com/googleplay/android-developer/answer/14151465) |
| Developer verification | Play developers must verify their identity and register their apps in Play Console. Enforcement on devices began in four countries on 30 September 2026 and goes global from 2027 | [Developer verification](https://developer.android.com/developer-verification/guides) |
| Data safety | The form is required from every developer, including those collecting nothing, and needs a privacy policy | [Data safety](https://support.google.com/googleplay/android-developer/answer/10787469) |
| Store icon | 512 × 512 px, 32-bit PNG, at most 1024 KB | [Preview assets](https://support.google.com/googleplay/android-developer/answer/1078870) |
| Feature graphic | Required to publish the listing; 1024 × 500 px (size from an older Google post; confirm in Play Console) | [Preview assets](https://support.google.com/googleplay/android-developer/answer/1078870) |
| Short description | At most 80 characters | [Preview assets](https://support.google.com/googleplay/android-developer/answer/1078870) |

### Planned answers

| Form | Planned answer |
|---|---|
| Data collected or shared | None. The typed name stays on the device |
| Ads / purchases | No / No |
| Target audience | 13 and over. Including younger children brings in the Families policy |
| Content rating | Complete the questionnaire honestly: disappearance, loss, mild unease; no violence or gambling |
| Category | Game, Adventure (or Puzzle; decide in Phase 11) |
| Privacy policy | One plain page on GitHub Pages, also linked in the app's credits |

### Release sequence

1. Create the Play Console account and complete identity verification. **Start by Phase 9**; checks can take time.
2. Create the app; turn on Play App Signing.
3. Create the upload key; store it outside the repository with two backups.
4. Set the final application ID and version (`1.0.0+1`).
5. Build with `flutter build appbundle --release`.
6. Inspect the merged manifest: no `INTERNET` permission, no unexpected permissions.
7. Install through internal testing on at least two physical phones.
8. Complete all App content forms and the store listing.
9. Run the closed test: aim for 20 testers over 14 full days, and record feedback and fixes.
10. Apply for production, then release in stages.

## 5. GitHub plan

| File | Contents | Created |
|---|---|---|
| README.md | Pitch, screenshots, how to run, architecture summary, test badge, what I learned | Phase 1, updated each phase |
| docs/GAME_DESIGN.md | Design, with a spoiler warning | Phase 0 |
| docs/ARCHITECTURE.md | Structure and decision log | Phase 0 |
| docs/PROJECT_PLAN.md | This file | Phase 0 |
| docs/TEST_PLAN.md | What is tested, how, and latest results you reported | Phase 1 |
| docs/RELEASE_CHECKLIST.md | Section 4 as tick boxes | Phase 1, completed in 11 |
| docs/ASSET_LICENCES.md | Source, author and licence of every font, sound and image | Phase 2 |
| CHANGELOG.md | Changes by version | Phase 1 |

**Working method**

- One branch per task; short pull requests into `main`, even working alone. The history shows how you work.
- Commit messages: `feat(puzzle): add shared lamps rules and solver`.
- Tags at the end of each phase: `v0.1.0` for Phase 1, up to `v1.0.0` for release.
- GitHub Issues for bugs, with steps to reproduce.

**CI, on every push:** formatting check, `flutter analyze`, all unit, solver, content and widget tests, then a debug build. No signing keys in CI.

**Never committed:** `key.properties`, `*.jks`, `*.keystore`, `local.properties`. The ignore rules go in before the first commit.

**What makes this strong on a CV:** the solver-backed puzzle tests, the save-recovery tests and the decision log. The README should lead with those. Be ready to explain every part of the code in an interview, and say plainly in the README that AI assisted you.

## 6. Decisions needed

Recommended answers are first.

| # | Decision | Recommendation |
|---|---|---|
| 1 | **Title.** Keep *Vesperium* despite the existing browser game? | Search Play and trademark registers first, then decide |
| 2 | **Application ID.** Permanent once published | `com.<yourname>.vesperium`, or a domain you own |
| 3 | **Story, characters and endings** | Approve as written, or mark changes |
| 4 | **14 puzzles and their difficulty** | Approve; adjust after paper tests |
| 5 | **Art source** | Original SVG and Flutter-drawn scenes, one room finished first to measure effort |
| 6 | **Audience** | 13 and over |
| 7 | **Android backup.** Android can copy app data to the player's Google account | Turn it off, so "nothing leaves your device" is strictly true. The cost: progress is lost when changing phones |
| 8 | **Player's name** | Typed at the start, with *Rowan Vale* as default |
| 9 | **Repository licence** | MIT for code; all rights reserved for story, art and audio |
| 10 | **Public design document** | Public with a spoiler warning |
| 11 | **Language** | English only at release, with text ready for translation |
| 12 | **Minimum Android** | API 24 (Android 7.0) |
