# Vesperium: The Library That Remembers You

## Game Design Document, Chapter One: The Appointment

Status: Phase 0 draft for approval. Version 0.1.

> **Spoilers.** This file contains every solution and ending.

**Contents:** 1 Game overview · 2 World rules · 3 Characters · 4 Chapter narrative and rooms · 5 Puzzles · 6 Clues · 7 Dependency map · 8 Decisions and endings · 9 Presentation, sound and accessibility

---

## 1. Game overview

**Tagline:** Every book has a story. One of them is yours.

**Premise.** An unsigned letter invites you to become keeper of a library above the harbour town of Carrow. When you arrive, your name is already in the register, in an entry seventeen years old. The keeper before you has vanished, and nobody can tell you his name, because nobody can remember it.

**What the player is really doing.** Working out what happened to a man the world has forgotten, and discovering that he was forgotten because he saved them.

| Item | Decision |
|---|---|
| Genre | Point-and-click mystery with logic puzzles |
| Platform | Android phones first, tablets supported; landscape |
| Length | 60–90 minutes. Current estimate: about 85 for a careful first play (59 puzzles, 26 exploration and reading) |
| Business model | Free. No ads, purchases, accounts, analytics or network use |
| Content | 6 rooms, 14 puzzles, 34 clues (33 obtainable in one playthrough), 3 characters, 2 decisions, 3 endings with 2 epilogues each |
| Tone | Melancholy, courteous, uncanny. Dread comes from absence; there is no gore, no chase and no death on screen |

### Core loop

Explore → Inspect → Discover → Collect → Investigate → Solve → Unlock → Progress.

In practice: enter a room, examine 6–9 objects, record clues in the journal, notice that two clues disagree or complete each other, use that insight on a puzzle, and gain a room, an item or a changed book.

### Design rules

1. **Everything interactive earns its place.** Every object gives a clue, an item, a puzzle, or an exit. Nothing is clickable just for flavour.
2. **Nothing can be missed permanently**, except the one clue that Decision 1 swaps for another.
3. **Items are never consumed in a way that blocks progress.** Progress only ever adds. This is what makes dead ends impossible.
4. **Colour and sound never carry information alone.**
5. **No timers, no fail states.** A wrong answer costs a retry.

### How the signature mechanics are used

| Mechanic | Where it appears |
|---|---|
| Living books | P04: a page rewrites itself after P03. The Keeper's book blanks as you read it (C33) |
| Memory fragments | P08 (the cut leaf), P10 (the ferry crossing), P14 (the lost name) |
| Detective journal | Holds all clues and hosts P11, where evidence is matched to statements |
| Impossible architecture | P12: the seventh floor is reached by going *down* from the first |
| Contradictory records | Lisle and Nerys each lie, for sympathetic reasons. P11 proves it |
| Environmental storytelling | The coat still on its hook, two teacups, a portrait of someone you have just met |
| Narrative consequences | Decision 1 changes a clue, both finale confrontations and all epilogues |

---

## 2. World rules

The story depends on these staying consistent. Every scene must obey them.

1. **What the world lets go, the house keeps.** When a person or event is wholly forgotten, Vesperium receives it as a book.
2. **The house writes in unpressed ink.** Its writing leaves no dent in the paper and reacts to nothing. Human ink dents, stains and fades. So a record can be *tested*: the house does not lie, but people do.
3. **The house does not take its own Keeper.** Whoever is named in the register cannot be made into a book.
4. **The register holds one name at a time.** When a new name goes in, the old Keeper loses protection and is slowly forgotten.
5. **The house takes a name, but not the wear a name leaves.** Written names fade. A stamped tool, a cracked plate or a worn plaque keeps its shape.
6. **A book is lost only when nobody reads it.** A book that is read stays legible.

### What actually happened (author's truth)

**Seventeen years ago, Year 197.** The night ferry *Evenmere* left Carrow with seven aboard. By morning, no one in the town remembered that there had ever been a ferry. Six books arrived at the library. A seventh was still writing itself: a child's. The Keeper, **Matthias Brandreth**, could not bear to shelve a child. Knowing rule 3, he wrote the child's name in the register as his successor and closed the book. The child woke on Carrow quay with no memory, and grew up elsewhere. That child is the player.

**The cost.** Under rule 4 Matthias was no longer protected. For seventeen years the world forgot him by inches.

**Nine nights before the game, Year 214.** Matthias made his evening lamp-round and signed the card with a signature that was losing letters. At 9:10 he reached his study and could not sign at all. He took tea with **Nerys Tamblyn**, the binder. She went to say his name and had none to say. She was the last person who knew it. He had already written to the player, unsigned because he no longer had a name to sign with. Nerys sent the letter, then went back and found the study empty. She locked the seventh floor so that nobody could shelve him, not understanding that he was already there.

**The other pressure.** **Aurel Lisle**, the Registrar, was himself Keeper long ago. He was replaced, forgotten, and became a book, and he walks the house because he never accepted being closed. He believes the order that swallowed him must be just, or he suffered for nothing. One book is missing from the seventh floor, its neighbours are failing, and he wants the gap filled with the player.

**Left open on purpose.** Why the *Evenmere* was forgotten at all. The chapter resolves who you are, what happened to the Keeper and who is Keeper now. It ends with the ferry's bell sounding somewhere beneath the library.

---

## 3. Characters

### The player: the new Keeper

- **Name:** typed at the start ("To whom is this letter addressed?"), up to 20 characters, stored only on the device. If left blank: *Rowan Vale*.
- **Always "you".** No gender, age or appearance is stated. Roughly 24; seven at the time of the crossing.
- **Wants:** a reason for having no memory before the age of seven.
- **Arc:** from applicant, to evidence, to someone who decides what remembering costs.

### Matthias Brandreth: the Keeper before you

- **About 70.** Precise, dry, tender in practical ways. Copies out the same page every evening to check whether the house has changed it.
- **Present only through traces** until the finale: handwriting, a coat, a tea habit, drafts of a letter.
- **Wants:** the child never to learn the price; then, when his mind began to go, to be known by one person before the end.
- **His name is blank everywhere** and is never spoken by anyone until P14. The interface shows a gap in the text, never "???".
- **Voice:** short declaratives, small corrections. *"I will not shelve a child. I have looked for a rule that says I must, and I have looked carefully."*

### Nerys Tamblyn: the Binder

- **63.** Broad-handed, blunt, funny when cornered. Her hands have begun to shake, and she hides it badly.
- **Public story:** she did not see the Keeper after his round reached her door at 8:55.
- **The lie:** she had tea with him at 9:10, forgot his name to his face, and locked the seventh floor.
- **Why she lies:** shame. In her own mind she is the one who finished him.
- **Attitude to you:** resentful. You are what he was spent on. This softens once you do the stitching her hands cannot.
- **Voice:** trade talk used as armour. *"Thirty years I sharpened his pens. Ask me what I called him. Go on. Ask me."*

### Aurel Lisle: the Registrar

- **Appears about 50, impeccably dressed, and casts no shadow** (visible from his first scene; never remarked on).
- **Public story:** the Keeper deserted before the evening round, and the house itself chose you.
- **The lie:** both claims. He knows a human hand wrote your name, which makes the entry an error he may correct.
- **Truth:** Keeper from Year 88 to Year 121. His portrait hangs in the Vestibule, visible from the first minute of the game.
- **Why he matters:** he is not a villain. The gap does harm the other books. His argument is one the player should find hard to answer.
- **Voice:** courteous, exact, slightly too long between sentences. *"I do not dislike you. I should like that recorded."*

---

## 4. Chapter narrative and rooms

### Structure

| Act | Rooms | Question driving the player | Puzzles |
|---|---|---|---|
| Beginning: *The Name in the Register* | Vestibule, Great Reading Room | Why is my name already here? | P01–P04 |
| Middle: *The Cut Leaf* | Catalogue Room, Bindery | Who wrote it, and what did it cost? | P05–P09 |
| End: *The Last Evening* | Keeper's Study, Seventh Floor | Where is he, and what do I owe him? | P10–P14 |

### Opening text (sample of final tone)

> *You have been appointed.*
> *Please come before the lamps go out. Bring nothing you would mind forgetting.*
> *I regret that I am unable to sign this.*

### Room 1: The Vestibule

A tall, cold hall of dark wood. Rain on the fanlight. A long-case clock stopped at 8:00. A row of Keepers' portraits runs the length of the stair wall.

| Object | Purpose |
|---|---|
| Your invitation | C01; used in P01 |
| The register | C02 (your name, Year 197) and the **blotting sheet** item, needed for P07 |
| Desk lamp | Lit with matches; tool for P01 |
| Coat on the stand | **Matches** item and C04 (label *M. B.*) |
| Lamp-round card | C03, data for P02 |
| Last portrait, worn plaque | C05 |
| Earlier portrait, *A. Lisle, Keeper* | C06 (optional) |
| Long-case clock | P02 |

**Beats.** You arrive. The register already holds your name, and the current year is 214. The heated letter shows a second message. The clock starts, and the inner doors open. The painted stair behind you shows six landings and no seventh.

### Room 2: The Great Reading Room

Seven desks with green-glass lamps, all dark. Galleries rising out of sight. A man at the far desk who was perhaps there when you came in.

| Object | Purpose |
|---|---|
| Aurel Lisle | C10; Decision 1 later |
| Framed Rules of the House | C08: world rules 1–3, and *"The seventh floor is not to be visited."* Rule 4 is held back until P08 |
| Painting, *The Reading Room at Evening* | C09, target pattern for P03 |
| Seven desk lamps | P03 |
| Lectern, *An Account of Vesperium* | P04, with C11 in its drawer |
| Glazed case | Opens on P03: C12, the six books of the *Evenmere* |
| Panel door | Opens on P03 → Catalogue Room |
| Gallery door | Study; opened by the Study key |

**Beats.** Lisle welcomes you warmly and gives a tidy account. Lighting the right lamps reveals six books about people who vanished on a ferry nobody remembers. The book on the lectern has rewritten itself.

### Room 3: The Catalogue Room

A brass-and-oak canyon of card drawers. Pneumatic tubes overhead. Everything here is still being filed, though there is no one filing.

| Object | Purpose |
|---|---|
| Filing plate and three sample cards | C14, the rule for P05 |
| Registrar's tally | C15 (seven entered, six shelved) |
| Card cabinet with three dials | P05 → C16 and the **request capsule** |
| Tube valve board | P06 |
| Tube log | C17 (optional), readable once the board has power after P06 |

**Beats.** You find the card for *Nobody*. It describes a Keeper, marked OVERDUE, name removed. You send a request to the one other person in the building.

### Room 4: The Bindery

Warm, cluttered, smelling of glue and tea. The only room that feels lived in. Six hooks for blue cups; four cups.

| Object | Purpose |
|---|---|
| Nerys Tamblyn | C18; the cut strips; the sewn book |
| Chart of inks | C19, the rule for P07 |
| Four unlabelled bottles and test tray | P07 |
| Rack of finishing tools | C20 (custom stamp ending in *DRETH*) |
| Folded sheet pinned to the wall | C21 (optional): one sheet makes two leaves |
| Sorting table | P08 |
| Book in the sewing frame | P09 → C24 and the **Study key** |

**Beats.** Nerys does not want you here. The ink test proves that a person, not the house, wrote your name. She gives up the leaf she cut from the register, one strip short. You unpick a binding her hands can no longer manage, and find the Study key.

**→ Decision 1** happens in the Reading Room as you carry the leaf to the Study.

### Room 5: The Keeper's Study

Small, orderly, abandoned in the middle of an evening. A model ferry under glass. Two cups on the table.

| Object | Purpose |
|---|---|
| Door plate, snapped in half | C27 (*BRAN*) |
| Two blue cups | C28 |
| Five drafts of your invitation | C29 (optional). Each is signed with fewer letters than the last |
| Model of the *Evenmere* | P10 → C31 |
| Sketch of the stair | C30, for P12 |
| Landing door | P12, once you carry the lantern |
| Evidence board | P11 → C32 and the **landing lantern** |

**Beats.** Seating the passengers leaves one place empty, and a child's ticket is hidden in it. The name on the ticket is yours. You set the testimony against the evidence, and Nerys, at the door, tells you the truth.

### Room 6: The Seventh Floor

Reached by going down from the first landing. A low, quiet room with one shelf. The dust falls upward.

| Object | Purpose |
|---|---|
| The Keeper's book, blanking | C33 |
| Your book, tied shut with ribbon | C34 |
| The leaning shelf | P13 → the **Keeper's pen** |
| The register, open | P14, then Decision 2 |

**Beats.** He is here: a book losing its words. You steady the shelf, rebuild his name, and Lisle and Nerys both arrive to tell you what to do with it. You decide.

---

## 5. Puzzles

The puzzle data below was checked by script: exhaustive search for P03, P06, P08, P09, P10, P12 and P13, and direct computation for P04, P05 and P14. P01, P02, P07 and P11 are deductions checked by hand. The same checks will be rewritten in Dart as the validation tool in Phase 6.

Every puzzle has a Reset button, keeps its state if you leave, gives a visible and written success response, and offers three hints: **nudge → method → near-solution**. Hints are free and never affect endings.

### Summary

| ID | Puzzle | Room | Type | Needs | Gives | Min |
|---|---|---|---|---|---|---|
| P01 | Warm Writing | Vestibule | Item combination | C01, C04 | C07 | 2 |
| P02 | The Stopped Clock | Vestibule | Sequence deduction | C03, C07 | Reading Room | 3 |
| P03 | The Shared Lamps | Reading Room | Linked switches | C09 | C12, Catalogue Room | 5 |
| P04 | The Page That Changed | Reading Room | Comparison | C11, P03 | C13 | 4 |
| P05 | A Drawer for Nobody | Catalogue Room | Rule inference | C13, C14 | C16 | 4 |
| P06 | The Bindery Post | Catalogue Room | Routing | C16 | C17, Bindery | 4 |
| P07 | Four Inks | Bindery | Elimination | C02, C18, C19 | C22 | 5 |
| P08 | The Cut Leaf | Bindery | Reconstruction | C22 | C23 | 3 |
| P09 | The Sewn Key | Bindery | One-stroke path | C23 | C24 | 4 |
| P10 | The Seating of the *Evenmere* | Study | Constraint logic | C12, C23 | C31 | 6 |
| P11 | Three Untruths | Study | Contradiction | C03, C10, C18, C22, C24, C28, C31 | C32 | 5 |
| P12 | The Wandering Stair | Study | Route finding | C30, C32 | Seventh Floor | 5 |
| P13 | The Leaning Shelf | Seventh Floor | Balance | C12, C31, C33 | Keeper's pen | 5 |
| P14 | The Keeper's Name | Seventh Floor | Reconstruction | C03, C04, C05, C20, C27, P13 | Decision 2 | 4 |

### P01 Warm Writing

- **Objective:** find what else the invitation says.
- **Play:** matches + desk lamp lights the lamp; invitation + lit lamp reveals brown writing.
- **Result:** *"Set the clock to the minute I stopped being certain of my name. I had just come to my study door. The card has the rest of my round."*
- **Teaches:** inspecting, collecting, combining.
- **Hints:** (1) The paper smells faintly of lemon. (2) Some inks only show when warmed. Something in the coat may help. (3) Use the matches on the lamp, then the invitation on the lamp.

### P02 The Stopped Clock

- **Objective:** set the clock to the minute the Keeper reached his study.
- **Data (C03):** Vestibule 8:10, Reading Room 8:25, Catalogue 8:40, Bindery 8:55, Study *(blank)*.
- **Solution: 9:10.** The stops are fifteen minutes apart.
- **Validation:** hour 9, minute 10; hands move in 5-minute steps.
- **Hints:** (1) He was a man of habit. (2) Compare the gaps between the times on the card. (3) Every stop is fifteen minutes after the last. The Study follows 8:55.

### P03 The Shared Lamps

- **Objective:** light the desks as they are lit in the painting.
- **Rule:** the lamps share a gas line. Touching a lamp switches it *and* its immediate neighbours. All seven start dark.
- **Target (C09):** desks 1, 2, 4, 6 and 7 lit; 3 and 5 dark. The painting also shows this by who is seated.
- **Solution: touch 2, 4 and 6, in any order.** For seven lamps, all 128 patterns are reachable, each by exactly one set of touches, so no player can become stuck.
- **Hints:** (1) The painting shows an evening worth repeating. (2) Lamps at the ends affect only one neighbour. Work inward. (3) You need only three lamps, and none are next to each other.

### P04 The Page That Changed

- **Objective:** find what the book is trying to say.
- **Play:** the Keeper's handwritten copy (C11) sits beside the printed page. Tap each printed word that differs.

| Yesterday's copy | The page now |
|---|---|
| The great doors **close** at dusk, and the lamps are lit by hand. | The great doors **open** at dusk, and the lamps are lit by hand. |
| Every visitor signs **a** book before climbing the stair. | Every visitor signs **the** book before climbing the stair. |
| Each volume has its own **shelf**, and each room its own silence. | Each volume has its own **drawer**, and each room its own silence. |
| No reader is turned away, and none is **forgotten** here. | No reader is turned away, and none is **named** here. |
| The seventh floor is closed to **everybody**. | The seventh floor is closed to **nobody**. |

- **Solution:** the five changed words, read in order: **OPEN THE DRAWER NAMED NOBODY.**
- **Fairness:** the copy means nothing is missed by a player who did not read the page earlier.
- **Hints:** (1) He copied this page every night. Why would he need to? (2) Compare the two versions word by word. (3) Five words changed, one in each sentence. Read them in order.

### P05 A Drawer for Nobody

- **Objective:** work out the drawer code for NOBODY.
- **Data (C14):** *"We file a name by its length, its variety, and its greatest repetition."* Samples: VESPERIUM 9-8-2, EVENMERE 8-5-4, LISLE 5-4-2.
- **Solution: 6-5-2.** Six letters; five different letters; the commonest letter appears twice.
- **Detail:** CARROW also files at 6-5-2, so its card shares the drawer. It reads *"Harbour town. One ferry, withdrawn."*
- **Hints:** (1) The three samples follow one rule. (2) First count the letters, then count the *different* letters. (3) The last figure is how often the commonest letter appears. In NOBODY that is O.

### P06 The Bindery Post

- **Objective:** route the capsule to the Bindery.
- **Rule card:** *"Bindery post: dried, then stamped. Never through the Reading Room."*
- **Board:** five two-way valves. Exits are drawn on the board.

| Valve | A leads to | B leads to |
|---|---|---|
| 1 | Valve 2 | Valve 3 |
| 2 | Valve 4 | Reading Room bell |
| 3 (the dryer) | Valve 2 | Valve 5 |
| 4 | Valve 5 | Stamp, then valve 5 |
| 5 | Bindery | Cellar return |

- **Solution: 1B, 2A, 3A, 4B, 5A.** The only one of 32 settings that meets the rule.
- **Failure:** the capsule visibly travels its route and returns with a note saying where it went wrong.
- **Hints:** (1) Read the rule card before touching a valve. (2) Work backwards from the Bindery. (3) The capsule must visit valve 3 before valve 2, and the stamp before valve 5.

### P07 Four Inks

- **Objective:** identify each bottle, then the ink used for your name.
- **Chart (C19):**

| Ink | Vinegar | Soda | Damp cloth |
|---|---|---|---|
| Oak-gall | fades | holds | holds |
| Lampblack | holds | holds | smears |
| Logwood | reddens | darkens | smears |
| Unpressed (the house's) | holds | holds | holds |

- **Bottles:** A = logwood, B = unpressed, C = oak-gall, D = lampblack.
- **Your name, from the blotting sheet:** fades / holds / holds = **oak-gall**. A person wrote it.
- **Play:** drag a test onto a sample; results are recorded in words, not only colour. Assign four labels, then label the blotting sheet. Tests are unlimited.
- **Hints:** (1) Test everything before labelling anything. (2) Only one ink fades in vinegar. (3) Bottle A is logwood and D is lampblack. Two remain, and vinegar separates them.

### P08 The Cut Leaf

- **Objective:** put five strips in order and find where the sixth is missing.
- **Text:**
  1. *The Evenmere left Carrow at dusk with seven aboard,*
  2. *and by morning nobody in Carrow could say there had ever been a ferry. Six books*
  3. *stood on my desk, still warm. The seventh was open, and had not finished writing. It belonged*
  4. *to a child. I will not shelve a child. The house cannot take its own Keeper, so I*
  5. **(missing)**
  6. *will cost, I know. The register holds one name at a time, and it no longer holds mine.*
- **Second check:** binder's nicks on touching edges must match (2–2, 3–3, 1–1, 4–4). The nicks on either side of the gap do not match (4 and 5).
- **Solution: 1, 2, 3, 4, gap, 6.** The only valid one of 720 placements.
- **Hints:** (1) Each strip ends in the middle of a sentence. (2) Match the nicks along the cut edges. (3) One join will never match. Leave a space there.

### P09 The Sewn Key

- **Objective:** unpick the thread in one continuous pull.
- **Rule:** start at a knot; follow every stitch exactly once; holes may be revisited.
- **Pattern:** holes A–F. Stitches AB, BC, CD, DE, EF, FA, AC, CE, BE. The knots are at A and B.
- **Solution:** any complete path is accepted. Example: A-B-C-D-E-F-A-C-E-B. There are 44 from each knot and none from any other hole.
- **Feedback:** used stitches loosen visibly. When no stitch is left at the current hole, the thread snags and an Undo is offered.
- **Hints:** (1) A thread has two ends, and there are two knots. (2) Do not finish at the far knot until everything else is loose. (3) From A, go round the outside back to A, then take the inner stitches.

### P10 The Seating of the *Evenmere*

- **Objective:** seat six passengers in seven places along the rail (1 = bow, 7 = stern).
- **Data (C12), one line per book:**
  - **Joss Marrable, retired sailor:** *I had an end seat, with two people between me and the baker.*
  - **Hanne Roe, music teacher:** *I sat nearer the bow than the surveyor.*
  - **Piers Lund, surveyor:** *I was beside the baker the whole way.*
  - **Oona Pike, baker:** *A little one slept against my sleeve, on the stern side.*
  - **Catrin Vey, bride-to-be:** *I gave half my orange to the child on my bow side.*
  - **Eamon Sill, postman:** *I had an end seat, and not beside the music teacher.*
- **Solution:** 1 Marrable, 2 Roe, 3 Lund, 4 Pike, **5 empty**, 6 Vey, 7 Sill. The only valid one of 5,040 seatings.
- **Fairness:** several statements overlap deliberately, so a player who misreads one can still recover.
- **Payoff:** the empty seat lifts. Under it are strip five (*"have written that name in my register, to be Keeper after me, and shut the book. What it"*) and a child's ticket with **your name**.
- **Hints:** (1) Six passengers, seven seats. Who is not named? (2) Three seats must sit together: the baker, the child and the bride. (3) The surveyor, baker, child and bride fill seats 3 to 6 in that order.

### P11 Three Untruths

- **Objective:** find the three false statements and attach evidence that disproves each.

| # | Speaker | Statement | True? | Accepted evidence |
|---|---|---|---|---|
| 1 | Lisle | He left by the front door before the evening round. | **False** | C03 (he signed the round) or C04 (his coat is still here) |
| 2 | Lisle | The house wrote your appointment. | **False** | C22 |
| 3 | Lisle | The seventh floor is one book short. | True | |
| 4 | Nerys | I cut the leaf out of the register. | True | |
| 5 | Nerys | I never saw him after 8:55. | **False** | C28 (two cups) or C17 (tube log, 9:50, initialled *N.T.*) |
| 6 | Nerys | He hid the key where only a binder could reach it. | True | |

- **Feedback:** correct pairs lock in. Wrong pairs get a specific reply, never just "no".
- **Payoff:** Nerys tells you about the tea, the name and the locked floor, and gives you the landing lantern.
- **Hints:** (1) Neither of them is wholly honest. (2) Lisle has two false statements, Nerys one. (3) Look at the lamp-round card, the ink test and the tea table.

### P12 The Wandering Stair

- **Objective:** reach the seventh floor.
- **Rule (C30):** *"Light every landing and tread none twice. End at the first. Then go down."* The lantern lights each landing as you arrive. Returning to a lit landing puts them all out and returns you to the start.
- **Start:** landing 5, the Study's. Flights do not lead where they should:

| Landing | Up leads to | Down leads to |
|---|---|---|
| 1 | 5 | **7, only when all six are lit** |
| 2 | 5 | 4 |
| 3 | 2 | 1 |
| 4 | 6 | 1 |
| 5 | 3 | 2 |
| 6 | 4 | 1 |

- **Solution: Up, Up, Down, Up, Down** (5 → 3 → 2 → 4 → 6 → 1), **then Down.** The only route that works.
- **Play:** flights you have used are drawn on the sketch, so exploring builds the map.
- **Hints:** (1) Mistakes teach you the stair. Watch the sketch fill in. (2) Three different landings lead down to the first. Only one can be last. (3) Begin Up, Up, Down.

### P13 The Leaning Shelf

- **Objective:** stand the six books so the shelf balances around the gap.
- **Rules (on the shelf's brass edge):** *"Three to a side, in the order they sat. A book pulls by its readers, times its places from the gap."*
- **Data (readers still remembered, on each endpaper):** Marrable 7, Roe 6, Lund 9, Pike 4, Vey 2, Sill 5.
- **Order they sat:** from P10, bow to stern, read left to right on each side.
- **Solution:** left **Roe, Pike, Sill**; right **Marrable, Lund, Vey**.
  - Left: 6×3 + 4×2 + 5×1 = 31. Right: 7×1 + 9×2 + 2×3 = 31.
  - The only one of 20 arrangements that balances.
- **Feedback:** the shelf tilts by the actual difference, and both totals are shown as numbers.
- **Hints:** (1) A light book far from the gap can match a heavy one close to it. (2) The two heaviest books, Lund and Marrable, share a side. (3) Marrable, Lund and Vey go on the right.

### P14 The Keeper's Name

- **Objective:** rebuild the name from the wear it left behind.
- **Data:** five fragments, placed over a strip of 8 + 9 letters.

| Clue | First name | Surname |
|---|---|---|
| C04 coat label | M · · · · · · · | B · · · · · · · · |
| C05 worn plaque | M A · · H I · · | |
| C03 lamp-round signature | · · T T · · A S | |
| C27 broken door plate | | B R A N · · · · · |
| C20 finishing tool | | · · · · D R E T H |

- **Solution: MATTHIAS BRANDRETH.** The fragments cover all 17 letters; nothing is guessed. The coat label adds no unique letter, but tells the player which fragments belong to which name.
- **Hints:** (1) The house took his name, but not the marks it left. Your journal has five. (2) Lay each fragment over the strip. The coat tells you how each name begins. (3) First name: plaque and signature. Surname: door plate and binder's tool.

---

## 6. Clues

"Needs" lists what must be done first, besides reaching the room. *Optional* clues are never needed to finish.

| ID | Clue | Room | Needs | Status |
|---|---|---|---|---|
| C01 | The unsigned invitation | Vestibule | start | Required |
| C02 | Your appointment, dated Year 197 | Vestibule | start | Required |
| C03 | The lamp-round card and its failing signature | Vestibule | start | Required |
| C04 | A coat still on its hook, labelled *M. B.* | Vestibule | start | Required |
| C05 | The worn plaque under the last portrait | Vestibule | start | Required |
| C06 | Portrait: *A. Lisle, Keeper, Years 88–121* | Vestibule | start | Optional |
| C07 | The warm writing | Vestibule | P01 | Required |
| C08 | The Rules of the House | Reading Room | start | Required |
| C09 | The painting of seven desks | Reading Room | start | Required |
| C10 | Lisle's account | Reading Room | start | Required |
| C11 | Yesterday's copy of the page | Reading Room | start | Required |
| C12 | Six books of the *Evenmere* | Reading Room | P03 | Required |
| C13 | "Open the drawer named nobody" | Reading Room | P04 | Required |
| C14 | The filing rule | Catalogue Room | start | Required |
| C15 | The Registrar's tally: seven entered, six shelved | Catalogue Room | start | Required |
| C16 | The card for Nobody: *Keeper. Overdue.* | Catalogue Room | P05 | Required |
| C17 | The tube log for the last evening | Catalogue Room | P06 | Optional |
| C18 | Nerys's account | Bindery | start | Required |
| C19 | The chart of inks | Bindery | start | Required |
| C20 | A finishing tool ending in *DRETH* | Bindery | start | Required |
| C21 | One sheet, two leaves | Bindery | start | Optional |
| C22 | A human hand wrote your name | Bindery | P07 | Required |
| C23 | The cut leaf, one strip short | Bindery | P08 | Required |
| C24 | The note in the stitching | Bindery | P09 | Required |
| C25 | Lisle's private tally of failing books | Reading Room | D1-GIVE | Path |
| C26 | Nerys's letter about the leaf | Reading Room | D1-KEEP | Path |
| C27 | Half a door plate: *BRAN* | Study | start | Required |
| C28 | Two cups on the table | Study | start | Required |
| C29 | Five drafts, each signed shorter | Study | start | Optional |
| C30 | The Keeper's sketch of the stair | Study | start | Required |
| C31 | Strip five and a child's ticket | Study | P10 | Required |
| C32 | The last evening, as it happened | Study | P11 | Required |
| C33 | The Keeper's book, losing its words | Seventh Floor | start | Required |
| C34 | Your book, tied shut | Seventh Floor | start | Required |

"Required" also covers three clues (C08, C15, C34) that no puzzle needs but the finale does. They are recorded automatically during unavoidable scenes.

### The journal

Four tabs:

- **Evidence:** all clues, by room, with a drawing and the exact text.
- **People:** what each person has said, in their own words.
- **Theories:** short questions that update as evidence arrives. *"Who wrote my name?"* moves from open, to doubtful, to answered.
- **Hints:** for puzzles you have opened.

New entries carry a marker until read. The journal records facts, never conclusions the player has not reached.

---

## 7. Dependency map

```mermaid
flowchart TD
  subgraph Vestibule
    P01[P01 Warm Writing] --> P02[P02 Stopped Clock]
  end
  P02 --> RR((Reading Room))
  subgraph Reading Room
    RR --> P03[P03 Shared Lamps]
    P03 --> P04[P04 Page That Changed]
  end
  P03 --> CR((Catalogue Room))
  P04 --> P05
  subgraph Catalogue Room
    CR --> P05[P05 Drawer for Nobody]
    P05 --> P06[P06 Bindery Post]
  end
  P06 --> BI((Bindery))
  subgraph Bindery
    BI --> P07[P07 Four Inks]
    P07 --> P08[P08 Cut Leaf]
    P08 --> P09[P09 Sewn Key]
  end
  P09 --> D1{Decision 1}
  D1 --> ST((Study))
  subgraph Study
    ST --> P10[P10 Seating]
    P10 --> P11[P11 Three Untruths]
    P11 --> P12[P12 Wandering Stair]
  end
  P12 --> SF((Seventh Floor))
  subgraph Seventh Floor
    SF --> P13[P13 Leaning Shelf]
    P13 --> P14[P14 Keeper's Name]
  end
  P14 --> D2{Decision 2}
```

**Room unlocks**

| Room | Opened by |
|---|---|
| Vestibule | start |
| Reading Room | P02 |
| Catalogue Room | P03 |
| Bindery | P06 |
| Study | P09 and Decision 1 |
| Seventh Floor | P12 |

All rooms stay open once unlocked, including from the Seventh Floor, so fragments for P14 can always be fetched.

---

## 8. Decisions and endings

### Decision 1: The Leaf

Lisle stops you in the Reading Room. The leaf belongs in the register, he says, and he is not wrong. Nerys has asked you to let no one see it.

| Choice | Immediate effect | Later effect |
|---|---|---|
| **Give it to Lisle** | C25. He shows you which books are failing because of the gap. Nerys goes silent | Lisle brings the leaf to the finale. Nerys helps because she must |
| **Keep it for Nerys** | C26. She admits cutting it, though not yet the rest. Lisle notes your refusal, politely | Nerys brings the leaf to the finale. Lisle argues harder |

Neither choice is marked good or bad. Neither blocks any puzzle.

### Decision 2: The Name

You hold the pen and his name. The register holds one name at a time.

| Ending | Choice | What happens |
|---|---|---|
| **A. The Returned** | Write his name in place of yours | Matthias walks out of the seventh floor asking what time it is. Your book unties itself and begins to write again, and you remember the crossing. You are no longer protected, but he promises to read you every night, and a book that is read is not lost |
| **B. The Appointment** | Leave your name; stamp his on his spine | You are Keeper. He stays a book, but a legible one. As you close it, a line appears in the margin: *"Fifteen minutes between lamps. Do not let Mr. Lisle tell you otherwise."* |
| **C. The Shared Leaf** | Bind both names on one folded sheet | One sheet, two leaves; one entry, two Keepers. The rule is kept to the letter. The house takes a long time to answer. Then every lamp in the building lights |

**Unlocking C.** A and B are always offered. C appears only if you understood how:

- **Leaf kept for Nerys:** needs C21 (one sheet, two leaves). Nerys has the leaf and will sew it.
- **Leaf given to Lisle:** needs C21 *and* C06 (Lisle's portrait). He gives up the leaf only when you ask him who was Keeper in Year 121, and whether anyone offered him the choice.

If C was not available, the summary says only: *"There may have been a third way to write it."*

### Epilogue variations

| | Leaf given to Lisle | Leaf kept for Nerys |
|---|---|---|
| **A** | Lisle corrects the register himself and closes his ledger. Nerys and Matthias take tea; she says his name at the end of every sentence | Nerys sews the entry in. Lisle looks at the gap on the shelf and asks whether anyone reads *his* book |
| **B** | Lisle calls you "Keeper" for the first time and means it. Nerys leaves a cup outside your door | Nerys teaches you to sharpen pens. Lisle files a formal objection, dated a hundred years ahead |
| **C** | Lisle holds the page flat while Nerys sews. It is the first time they have worked at one table | Lisle watches from the stair, then asks, quietly, how many leaves a sheet can hold |

**All endings close the same way.** The shelf still has its gap. Far below, where there is no floor, a ferry's bell rings once. The last line changes with your choice. Then the chapter summary: clues found, theories answered, and your ending's name.

**Replaying.** The game keeps a checkpoint before Decision 2, so other endings can be seen without replaying the chapter.

---

## 9. Presentation, sound and accessibility

### Visual system

| Token | Value | Use |
|---|---|---|
| Midnight | `#0E1424` | Backgrounds |
| Ink blue | `#1B2540` | Panels |
| Muted violet | `#6E5A8A` | The house's presence, unread markers |
| Antique gold | `#C9A45C` | Titles, frames, focus |
| Candlelight | `#F2D9A0` | Highlights, lit objects |
| Dark wood | `#3A261C` | Furniture, frames |
| Parchment | `#EADFC8` | Document backgrounds, body text on dark |

Violet is for decoration only, never for body text on dark backgrounds. Contrast of every text pairing will be measured in Phase 2 against a 4.5:1 minimum.

**Type.** A display serif for titles and a sturdier serif for reading, both under the SIL Open Font License and bundled in the app. Candidates: Cormorant Garamond (titles) and Literata (reading). The house's writing uses the same face, flat and without a shadow; human writing has a slight pressed shadow and a text label, *pressed* or *unpressed*.

**Interface.** Panels look like objects in the library: the journal is a bound book, the inventory a drawer lined with felt, settings a card from the catalogue. The room fills the screen; permanent controls are only journal, inventory and pause.

**Motion.** Dust, lamp flicker and slow parallax. Reduced-motion mode turns these off and replaces transitions with short fades.

### Art approach

Layered 2D scenes: painted background shapes, SVG furniture and props, and Flutter-drawn light, dust and shadow. Lisle and Nerys appear as half-length illustrated portraits with three expressions each. Matthias is never fully shown.

### Sound

One ambience per room, a theme for the menu, a second for the ending, and sixteen effects. Separate sliders for ambience and effects, plus mute. Everything conveyed by sound is also shown.

### Accessibility

- Touch targets at least 48 dp, even where the drawn object is smaller.
- Text size: standard, large, extra large.
- Optional markers that show every interactive object in the room.
- Every drag action also works as tap-to-select, tap-to-place.
- Screen-reader labels for menus, journal, dialogue and documents. Full screen-reader play of the visual puzzles is not promised for this release.
