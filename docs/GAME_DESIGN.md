# Game design: principles you can act on and the numbers that check them

For the AI that builds a game with FactorIA, for any genre, art style and team size: a puzzle game, a shooter, a farming sim, a
visual novel. Each principle says what it means, how to do it with FactorIA's tools, the mistake that is made most often and,
where the engine measures something that checks it, which number. Where nothing is measured the page says so: judge it with a
screenshot, a hand play or a review (`ai.review`), and never invent a metric.

Build in stages, each with a check that proves it: the skill `game-design-stages` (`skills_read {"name":"game-design-stages"}`).
`design.review` grades recorded play sessions against the rules named here.

## What the numbers can and cannot tell you

How a run ends: `won` and `lost` (the game said so), `timeout` (it played the whole time with no problem), `stuck` (D02) and
`broken` (D01) are problems or results `design.review` uses. `quit` (the game asked to quit) and `aborted` (the run hit a
wall-clock cap, so it depends on the machine) say nothing about difficulty: the rules ignore them for too easy and too hard
(D10, D11), which count only won runs and lost or timed out runs.

`play.auto` plays the game headless with a bot (seeded, fast) and writes a play session; `play.report` shows it. What a session
holds, and so what a principle below can be checked with:

| Number | Where | What it tells |
|---|---|---|
| `ended`: won, lost, timeout, stuck, broken, quit, aborted | session | how the run ended; `endedWhy` says why in a sentence |
| `durationSec` and `phases` (name, game time) | session | how long the run took and when each scene or `game.phase` stage started |
| `score` | session | the last score the bot reported |
| `marks` with `kind` (stuck, menu, fall, not finite, exception loop, hook) | session | problems the bot hit, each with a step, time and screenshot |
| `scriptErrors`, `logs` | session | what threw or warned |
| `perf` (avg, p95, max frame ms), `spikes` | session | smoothness, and the slowest frames |

Not measured today: deaths and retries, time to the first input, the difficulty of each stage, the economy, whether a person
understands anything. A bot does not get lost, bored or frustrated, so its success never proves that a game is clear, fair or
fun. Use the numbers to find what is broken, stuck, slow or out of proportion; use your eyes and a review for the rest.

## The core loop

What it means: the thing the player does again and again (aim, shoot, collect; match, clear, upgrade; plant, wait, harvest) and
why one more turn is worth it. A game is good when this loop is satisfying alone, before any content.

How: write the loop in one sentence of the form "the player does X to get Y, which lets them do X better or differently".
Build only that in a greybox scene (boxes and text, no final art) and play it. Add a second system only when the first one is
fun on its own.

Mistake: adding content (levels, enemies, items) around a loop nobody tested; or a loop whose reward does not change what the
player does next (a score that nothing uses).

Check: `play.auto` with a hook in `scripts/autoplay.js` that plays the loop: the run must end `won`, `lost` or `timeout` with
no marks. A loop the bot cannot play is often a loop a new player cannot read either. Whether the loop is fun is not
measured: play it by hand.

## The first 30 seconds

What it means: a new player must act, and see their act matter, within half a minute: no wall of text, no menu maze, no
tutorial the player cannot skip.

How: start the first scene in the game, not in a menu (the menu kit, [MENUS.md](MENUS.md), comes after the loop works). Teach
by doing: the first obstacle can only be passed with the first control. Show the control on screen when it is first needed, in
words of the player's language. Put one early reward (a pickup, a hit that lands, a door that opens) inside the first 15 seconds.
Mark the first stage in the bot's hook with `game.phase("first goal")`.

Mistake: a logo, a studio splash, a story crawl and a settings screen before the first input; teaching all the controls at
once; a first level that is also the hardest to build and so the least tested.

Check: in a `play.auto` session the first phase after the start (the scene itself is a phase at time 0) should be a `game.phase` mark, or a scene change, placed at the moment the player achieves something, and it should come within 30 s of game time
(`design.review` rule D05). A run of a minute or more with no `game.phase` mark and no scene change cannot be graded (rule D06). Whether the first screen
makes sense to a person: play it by hand and look at the screenshot; ask the `newcomer` review persona.

## Readable goals and feedback

What it means: at every moment the player can answer "what am I trying to do?", "did what I just did work?" and "how am I
doing?". Feedback is immediate (the same frame), proportional (a big event is a big signal) and in more than one channel
(picture, sound, number, motion).

How: show the current goal as text or an icon in the HUD (`Text`, [UI.md](UI.md)). Every input gets a response within a few
frames: a sound, a flash, a number, a bar that moves. Keep information the player needs for a decision (health, ammo, time) on
screen at a readable size; check text at the smallest supported size with `ui.check_layout`. Use colour plus a shape or a label,
never colour alone ([FINISHING.md](FINISHING.md), accessibility).

Mistake: a goal stated once in a long intro and never again; feedback only in a sound the player may have muted; a HUD number
that changes without a cue.

Check: `ended: stuck` (rule D02) means the bot made no progress; look at the stuck mark's screenshot and ask whether a person
would see what to do. A `menu` mark is a screen the bot could not leave: give it a button the input actions can reach. Whether
the goal is clear: judge it with a screenshot and a hand play, not a number.

## Difficulty curve and pacing

What it means: difficulty rises as the player's skill does, with plateaus to practise and valleys to rest. Intense and calm
stretches alternate; no stage is a long unbroken slog.

How: introduce one new element at a time in a safe place, then use it in a harder way, then combine it with older ones. Keep a
table of the stages in the project (a data table, [DATA_TABLES.md](DATA_TABLES.md)) with each stage's new element and its
enemy or time numbers, so tuning is editing numbers. Mark each stage in the bot's hook with `game.phase(name)`. After a
change, run `play.auto` with several seeds and compare.

Mistake: a spike (a boss with new rules in the second stage); an even slope with no rest; tuning by feel on one run.

Check: `phases` give the game time of each stage: a stage far longer than the others is out of proportion (rule D07: at
least 20 s and over 4 times the median of the other stages). Across at least 3 `play.auto` sessions (different `seed`), every one won with no
problem suggests too easy (D10); at least 3 lost or timed out and none won suggests too hard or a hook that cannot finish (D11; an endless game with no win condition should ignore it). `play.tune` tries values of numbers in
your scenes and reports the win rate and time to win. Whether a stage feels fair to a person: not measured; ask the `design critic` and `newcomer` personas.

## Risk and reward

What it means: a choice that costs something (health, time, a resource, a safe position) must pay back more when it works. If
the safe choice always wins, there is no choice; if the risky one never pays, nobody takes it.

How: list each risky action with its cost and its payoff in a table and make the payoff visibly bigger than the cost; make the
risk readable before the player takes it (a warning cue, a visible enemy, a price). Offer the reward in the same place as the
risk.

Mistake: a reward that arrives with no risk (always collected); a penalty with no warning; payoffs the player cannot see.

Check: not measured. The session's `score` shows what the bot earned, but a bot does not weigh risk. Judge it with a hand play
and the `design critic` persona.

## Player agency and meaningful choices

What it means: the player's decisions change what happens, and at least two options are each best in some situation. A choice
is meaningful when the player can tell the options apart and the result follows from the choice.

How: give each situation two or more tools with different strengths (range against power, speed against safety); make the
results visible soon after the choice; let the player decide the order, the route or the build. In a story game, make a choice
change a line later (flags in `game.state`, [DIALOGUE.md](DIALOGUE.md)).

Mistake: choices that all lead to the same result; one dominant option; a decision hidden behind a menu the player does not
notice; control taken away for long cutscenes.

Check: not measured. Two `play.auto` runs with different seeds that reach the same score and phases say little about the
design: judge it by hand and with the `design critic` persona.

## Failure and retry cost

What it means: failing must teach and be cheap to leave. The time between a failure and the next attempt decides whether the
player tries again or quits.

How: restart in under 3 seconds: reload the scene (`scene.reload`) at the start of the attempt, not the start of the game; keep
checkpoints before hard parts; keep what the player earned. Say why they failed (what hit them) on the retry screen. Keep the
failing screen short and skippable.

Mistake: a long unskippable death animation; losing ten minutes of progress; a restart that goes through the main menu; a death
whose cause the player cannot see.

Check: `ended: lost` shows the bot failed; with `play.auto` you can replay the failure by the session's input file
(`replayHow`). The time to retry and the number of retries are not measured today: play a failure by hand and count the
seconds yourself.

## Variety and repetition

What it means: repetition is the loop and the player's mastery; variety keeps it fresh. Too little of either bores or loses the
player.

How: change one thing every few minutes (a new enemy, a rule, a place, a tool) while the loop stays; reuse the loop's pieces
in new combinations; let the player make variety (build orders, routes).

Mistake: one more level of the same; a new mechanic for each stage so that none is mastered; random variation that changes
numbers and nothing else.

Check: the `phases` list of a run shows the stages it passed (a stage missing was never reached); how different they feel is not
measured: review screenshots of each stage.

## Juice

What it means: the small effects that make actions feel good: shake, hit-stop, flash, squash, particles, sound, floating
numbers. Juice does not replace design, it makes a good loop readable and satisfying.

How: see [GAME_FEEL.md](GAME_FEEL.md) for the commands and the accessibility switches ("Accessibility": reduce motion), and
[EFFECTS.md](EFFECTS.md) and [SOUND.md](SOUND.md). Add it after the loop is fun in the greybox. Spend it where the player acts
most, not on everything at once.

Mistake: so much shake and flash that the screen is unreadable; effects that ignore the player's reduce-motion setting; polish
before the loop is tested.

Check: perf only: a juice-heavy scene can show `perf` p95 over 33 ms (rule D08) or a frame spike (D09). Whether it feels good:
look at `play_best_window`'s grid of frames and ask the art critic.

## Session length

What it means: how long one sitting lasts, and how much a player can do in it. A phone game is played in 2 minutes; a console
game in an hour; a visual novel in an evening. Pick the length for the genre and design to it.

How: decide the target (the length of one run or one chapter) and give the bot's `seconds` that length; end a session at a
natural break with a save ([FINISHING.md](FINISHING.md)). Make the first run end somewhere the player can feel they completed
something.

Mistake: no natural stopping point; a first session shorter than the tutorial; an unsaved hour.

Check: the session's `durationSec` and the `ended` state: a run that ends `timeout` at the length you gave it did not finish in
the target time; one that is `won` far sooner than the target is shorter than planned. The bot's time is not a person's time:
a person is slower, so use it as a lower bound.

## Scope

What it means: finish a small game before a large one. Every feature costs design, art, audio, tests and bugs.

How: write the smallest game that contains the core loop, and the list of what it will NOT have. Finish it to the end of
the staged workflow (`game-design-stages`) before adding the next feature; cut a feature that does not serve the loop. Use the
assets the project already has ([ASSETS.md](ASSETS.md)) before making new ones.

Mistake: starting with a menu, a shop, an inventory and ten levels; a feature added because another game has it.

Check: not measured. `project.validate` shows what is wrong, `play.auto` that the thing can be played to its end.

## Broken builds are not design problems

A build that breaks, sticks or throws cannot be judged on its design. Fix these first; `design.review` lists them as errors.

- `ended: broken` (rule D01): a fall out of the world, a non-finite position, a script error every frame, or a hook that
  failed to load. `endedWhy` and the marks say which.
- `scriptErrors` (D03) and the marks of each kind (D04).
- `ended: stuck` (D02): see "Readable goals and feedback".

## Numbers a play session gives

How to read `design.review`'s rules for a build:

- D08 and D09 (frame time): p95 over 33.3 ms, or any frame over 200 ms. These are the headless machine's numbers: compare runs
  on the same machine and read `play.report`'s profile and spikes for the cause ([PERFORMANCE.md](PERFORMANCE.md)).
- D05 to D07 need `game.phase(name)` marks in `scripts/autoplay.js` ([SCRIPTING.md](SCRIPTING.md), "The bot").
- D10 and D11 need at least 3 `play.auto` sessions: `play.auto {"seed": 1}`, `{"seed": 2}`, `{"seed": 3}`, then
  `design.review {"last": 3}`.
- D12 notes a session recorded in the editor, which has no end state.

A clean review (`verdict: ok`) means the build works and its numbers are in proportion. It does not mean the game is good.
