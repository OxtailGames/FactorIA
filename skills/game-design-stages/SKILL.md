---
name: game-design-stages
description: Build a game in stages, each with the command that proves it done: loop, greybox, play.auto + design.review, slice, content, polish. Read before a game.
---

# Build a game in stages

A game made all at once is a pile of content around a loop nobody tested. Go stage by stage; do not start a stage before the
exit check of the one before passes. The principles behind each stage are in `docs_read {"name":"game-design"}`
(docs/GAME_DESIGN.md); the numbers come from `play_auto` and `design_review`. A bot is not a person: a green check means the
build works and is in proportion, not that the game is fun. Say so to the user and ask them to play at the end of stage 2 and 4.

## 1. Pitch and core loop
Write, in `GAME.md` at the project root: the genre, the player, the core loop in one sentence ("the player does X to get Y,
which lets them do X better"), the goal, how a run ends, how long a session lasts, and what the game will NOT have.
Exit check: the sentence exists and has a verb the player does every few seconds; `project_validate` is clean.

## 2. Greybox prototype
Boxes, shapes and text only, no final art or audio. Build only the loop: one scene, the controls, the goal on screen, the
ways to win and lose, a restart in under 3 seconds. Write `scripts/autoplay.js` (`game.autoplay`) so a bot plays it, and
mark the stages with `game.phase`.
Exit check: `play_auto {"seconds":60}` ends `won`, `lost` or `timeout` with no marks and no `scriptErrors`.

## 3. Play and review with numbers
Run the bot with three seeds (`play_auto {"seed":1}`, 2, 3), then `design_review {"last":3}`.
Exit check: `verdict` is `ok`, or every error and warning is fixed or explained; each finding names the section of the guide
and a fix. Too easy (D10) or too hard (D11) means tune the numbers (`play_tune`) and run again. Then play it by hand and
look at the screenshots: what the numbers do not measure is the first 30 seconds, clarity, fairness and fun.

## 4. Vertical slice
One complete, finished-looking stretch: the first level or chapter with final-quality art, sound, menu, feedback and juice
(docs_read game-feel), so you know what "done" looks like before you make the rest.
Exit check: `design_review` on a fresh `play_auto` run is `ok`; `play_check` finds nothing in its screenshots; the user has
played it.

## 5. Content
More levels, enemies, items and stages, made with the pieces of the slice, one new element at a time. After each batch:
`play_auto` with three seeds and `design_review {"last":3}` (a stage far longer than the rest is rule D07).
Exit check: every stage appears in the run's `phases`; the review is `ok`.

## 6. Polish and finish
Menus, options, saves, accessibility, localization, credits, performance (docs_read finishing).
Exit check: the finishing checklist, `project_validate`, `project_test`, a `play_auto` run that is `ok` in `design_review`,
and the p95 frame time under 33 ms (rule D08).

Keep each stage's result in `REVIEW.md` (skill `review-ready`) so that the reviewers know what is finished.
