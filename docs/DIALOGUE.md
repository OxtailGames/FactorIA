# Dialogue: conversations written like a script

A dialogue is a plain text file, `*.dialogue`, that reads like the script of a scene: who says what, what the player
can answer, what changes because of it. It is made for writers and for AIs: no JSON, no node graph to draw, and a
change of one line is one line in the diff. A `DialogueRunner` component plays it in the game; the same file can be
checked, translated and voiced without running anything.

This page is the format and the reference. The data model is `engine/scene/include/fa/scene/dialogue.h`. Data in tables
(items, enemies, prices) is [DATA_TABLES.md](DATA_TABLES.md); both share the expression language of section 4.

Parts of this page are marked **Not available yet**: they describe what a later part of the dialogue feature fills in
(the checks as commands, the authoring commands, the editor panel). The format (sections 1 to 7 and 9) and the runner
(section 8) are in the engine.

## 1. A first dialogue

`assets/dialogue/elder.dialogue` (dialogues live anywhere under `assets/`; `assets/dialogue/` by convention):

```dialogue
// The village elder. Written by hand; the #id tags are written by the tools.
@start greeting
@speakers elder, player
@var gold = 10
@var met_elder = false

== greeting #mood:calm
elder: Welcome, traveler. You carry {gold} coins. #id:a1f3c9
: A cold wind blows through the square. #id:5be210
* [if not $met_elder] Who are you? #id:c0de42
    -> who
* [enable $gold >= 5 else "You need 5 coins."] Buy a map (5 coins) #id:77aa10
    set $gold -= 5
    call give_item("map", 1)
    elder: A fine choice. #id:19cd03
* [once] Ask about the well #id:e8e8e8
    -> well
* Goodbye #id:0d0d0d
    -> end
-> greeting

== who
elder: I am the elder. #id:b1b1b1
set $met_elder = true
if visits("who") > 1
    elder: You asked me that already. #id:b2b2b2
-> greeting

== well
elder: Nobody drinks from it anymore. #id:f00f00
end
```

The example is a whole file, and the tests parse and check it (a code block marked `dialogue` on this page must have no
error and no warning). Every line of the file is one of the statements of section 2. Nothing else is allowed, so a typo is an error with the
line and column, never a line that is silently read as text.

## 2. The syntax

### The file

- UTF-8, LF or CRLF line ends, a leading byte-order mark is ignored. Up to 2 MiB.
- **Indent with spaces.** A tab is an error. A block (the body of a choice or of an `if`) is indented by more spaces
  than its header; the lines of one block are indented by the same amount. The printer writes 4.
- A blank line means nothing. A line that starts with `//` (after the indentation) is a comment. There are no comments
  at the end of a line, so `//` inside a text (a web address) stays text. The comment lines right above a `== node`
  header belong to that node and survive the tools that rewrite the file.
- `@` directives and `==` node headers start at column 1. Directives come before the first node.

### Directives

| Directive | Meaning |
|---|---|
| `@start node` | The node a conversation begins at. Without it: a node called `start`, else the first node. |
| `@speakers a, b, c` | The names a line may use. With it, another name is an error ("did you mean"); without it any name is accepted. |
| `@var name = value` | A variable of this conversation with its first value: a number (`10`, `-2.5`), a text (`"calm"`) or `true` / `false`. |

Variables hold a number, a text or a bool and keep that kind: `set $gold = "many"` for a number is an error. A name is
letters, digits, `_` and dots (`quest.stage`), starting with a letter or `_`; `and`, `or`, `not`, `true` and `false` are not
names.

### Nodes

```
== node_name #tag #tag:value
```

A node is a stretch of the conversation with a name (letters, digits and `_`; unique in the file; not `end`). It runs
from its header to the next header. When the flow reaches the end of a node without `->` or `end`, the conversation
ends (the checker warns: write `end` to say it is on purpose). A node does not fall into the next one. The conversation starts by entering its start node, which counts as a visit
(section 3).

### Lines

```
elder: Welcome, traveler. #id:a1f3c9 #voice:elder_welcome
: A cold wind blows.
```

`name: text` is a line spoken by `name` (letters, digits and `_`, directly followed by the colon; any such word is a name,
also `end` or `if`: a word directly followed by a colon is always a spoken line). `: text`, with no name, is narration. The text is the rest of the line. The runner stops on every line until the game advances it.

- **Tags.** `#name` or `#name:value` after the text, each preceded by a space. A name is letters, digits, `_`, `-` and `.`.
  An unquoted value is everything up to the next space; a value with spaces is quoted: `#mood:"very happy"` (inside the
  quotes `\"` is a quote and `\\` a backslash). A `#` with no space before it, or a tag that is followed by text, is an error. Tags are free for the game to use (the runner passes them in its events: an emotion, a camera,
  a portrait); only `id` (section 5) and `voice` (section 7) mean something to the engine. A `#` that is part of the
  text is written `\#`.
- **Escapes.** `\n` is a line break, `\\` a backslash, `\#` a hash, `\[` a bracket (needed only at the start of a choice text, section "Choices"). Any other
  backslash sequence is an error. Braces follow the localization rules:
  `{name}` is a placeholder, `{{` and `}}` are literal braces.
- **Placeholders.** `{gold}` is replaced by the value of the variable `gold` when the line is shown (numbers without a
  trailing `.0`); `{gold:number:1}` and the other formats of [LOCALIZATION.md](LOCALIZATION.md), section 5b, work too,
  because a line is translated and filled in by the same code as any other text. A placeholder that names no variable
  is an error.
- A text is at most 4000 bytes.

### Choices

```
* [if $met_elder] [enable $gold >= 5 else "You need 5 coins."] [once] Buy a map #id:77aa10
    set $gold -= 5
    elder: A fine choice.
* Goodbye
    -> end
```

Consecutive `*` lines at the same indentation are one list (up to 16 options). The runner shows the list and waits for
the game to choose. After the body of the chosen option, the conversation goes on with the first statement after the
list (the next line at the indentation of the `*`), unless the body jumped away or ended.

Between the `*` and the text come the **conditions** in square brackets, in any order, each at most once. Every `[` right
after the `*` (and after other conditions) opens a condition, so a choice text that itself starts with a bracket writes
`\[` (`* \[b]Bold[/b] words`). The closing `]` is the first one outside a quoted text, so `[if $a == "]"]` works:

- `[if CONDITION]`: the option is listed only when the condition is true; false hides it.
- `[enable CONDITION else "reason"]`: the option is always listed, but only chosen when the condition is true; false
  lists it greyed out, with the reason as its text to show (`else "..."` is optional; the reason is translated too).
  Inside the quotes the escapes are `\"`, `\'`, `\\` and `\n`; any other backslash is a `bad-escape` error. The word `else` that
  starts the reason is the keyword only outside quotes and when it is not written `$else` (that is a variable called `else`).
- `[once]`: after the option was chosen once, it is not listed again (the runner records it; section 8).

A list in which no option can be listed is a runtime warning and the flow goes on after the list; the checker warns when
it can see that every option has the same impossible condition.

### if, elif, else

```
if $gold >= 10
    elder: You look well off.
elif $gold > 0
    elder: Not much, but something.
else
    elder: Empty pockets, I see.
```

The condition is an expression of section 4 that gives a bool. The body is the indented block. `elif` and `else` follow
the `if` at the same indentation.

### set

```
set $gold = 10
set $gold += 5
set $mood = "angry"
set $met = true
```

The other compound forms are `-=`, `*=` and `/=`.

Changes a variable declared with `@var`. The right side is an expression; the kinds must match (`+=` also joins texts).
A variable that is not declared is an error with "did you mean". The game can also set variables from outside
(`dialogue.set`).

### Jumps and the end

```
-> who
-> end
end
```

`-> who` continues at the node `who`. `-> end` and `end` both end the conversation (the parser reads them the same).

A jump goes to a node of the same file (a conversation does not jump between files; a game starts the next one with
`dialogue.start`). The target must exist (error with "did you mean"). A jump to a node enters it and counts a visit.

### call

```
call give_item("map", 1)
```

Tells the game something happened: the runner raises the game event `dialogue.call` with the name and the evaluated
arguments (numbers, texts, bools; at most 8) and goes on at once, without waiting for an answer. The game's script
reacts to it (`fa.dialogue.onCall("give_item", ...)`). A call cannot return a value into the dialogue: a script that has
to change the conversation sets a variable (`dialogue.set`). A dialogue works the same with no script listening.

## 3. Visit counts

`visits("node")` is an expression function: how many times the runner entered that node in this conversation (0 before
the first). The runner counts an entry before the first statement of the node runs, and starting the conversation enters its
start node, so `visits("greeting")` is 1 inside `greeting` the first time through. It is the only thing besides variables a condition can read, so a file can be checked and its flow followed
without a game. The node name must exist (checked). Counts are saved with the runner.

## 4. Expressions

Conditions and `set` values (and, in [DATA_TABLES.md](DATA_TABLES.md), computed columns and filters) are written in one
small expression language. It is not a script language: no statements, no loops, nothing it can call that the host did
not declare, and no clock or random numbers. Header of the implementation: `engine/scene/include/fa/scene/expr.h`.

- **Values:** numbers (`12`, `3.5`, `1e3`; write `0.5`, not `.5`; up to 15 digits), text in `"double"` or `'single'`
  quotes (escapes `\"` `\'` `\\` `\n` `\t`), `true`, `false`.
- **Variables:** in dialogue `$gold` (the dollar tells a variable from a node name; dotted names such as `$quest.stage`
  are allowed). In tables the bare column name.
- **Operators**, loosest first: `or` (`||`), `and` (`&&`), `not` (`!`), comparison `== != < <= > >=`, `+ -`,
  `* / %`, unary `-`. Parentheses group. Comparisons do not chain: write `a < b and b < c`.
- **Types are strict.** `1 + "a"`, `"a" == 1` and `not 3` are errors; `+` joins two texts; `and`, `or`, `not` and every
  condition need a bool, so write `$gold > 0`, not `$gold`. `str(x)` turns a number or bool into text. `and` and `or`
  do not evaluate their right side when the left decides, so `$n != 0 and 10 / $n > 2` is safe.
- **Text** compares by bytes (UTF-8), so it orders the same on every machine.
- **Functions:** `abs(n)`, `ceil(n)`, `clamp(n, lo, hi)`, `contains(text, part)`, `floor(n)`, `len(text)` (characters),
  `lower(text)`, `max(a, b, ...)`, `min(a, b, ...)`, `round(n)` (halves away from zero), `sign(n)`, `sqrt(n)`,
  `str(x)`, `upper(text)` (`lower` and `upper` change ASCII letters only). Dialogue adds `visits("node")`.
- **Notes.** `%` follows the sign of the dividend (`-7 % 3` is `-1`, like `fmod`). Parentheses nest at most 64 levels.
  `and`, `or`, `not`, `true` and `false` are words of the language and cannot be variable names.
- **Failures** are errors, never silent: a division by zero, the square root of a negative number, a result that is not
  a finite number. Every error has the column and length of what is wrong, how to fix it, and a "did you mean" for
  function and variable names (`flor(2)`: unknown function flor(). Did you mean 'floor'?). The checker prints them with
  the file, the line of the statement and the column inside the line.
- **Limits:** 4000 bytes of source, 1000 nodes and 64 levels of nesting per expression.

## 5. Line ids

Every spoken line, every choice (and the reason of a disabled choice) has an **id**, written in the file as the tag
`#id:...` (letters, digits, `_` and `-`). The id is what ties a line to its translations, its voice recording and the
statistics of what players saw, so it must not change when the text is edited or when lines move.

Ways to make an id, and why the file uses the first:

- **Written in the file (chosen).** Stable under reordering and typo fixes, and a person can see it. The cost is a
  `#id:` on every line, and a copied line carries its id along (the checker reports `duplicate-id`; the tool that fixes
  ids gives the copy a new one).
- A number by position (`greeting_3`) breaks the moment a line is inserted before it: every later translation and
  recording would point at the wrong line.
- A hash of the text is stable under reordering but a typo fix changes the id and orphans the translation and the
  recording, which is exactly when you want to keep them.

So: **nobody writes ids by hand.** A writer (or an AI) writes the line without an id; the tools write the id the first time
(`dialogue.fix_ids`, and saving from the editor panel), and from then on it never changes, even when the text does.
The id is the first six (most significant) lower-case hex digits of the 64-bit FNV-1a hash (offset basis
14695981039346656037, prime 1099511628211, over the bytes) of `stem NUL node NUL speaker NUL text`. The text is the resolved
one (escapes applied, tags and `#id` left out, `{placeholders}` as written) and the speaker is empty for narration and
for choices. When the file already has that id, the hash is taken again over the same input plus `NUL 2`, then `NUL 3`
(the number as decimal text), and so on. The same file always gets the
same ids, on every machine.

Until then a line without an id works in a game: the parser gives it the provisional id `<node>_<n>` (the position
among the spoken lines and choice texts of the node, from 1, in file order, counting those inside choice bodies and `if`
blocks; the reason of a disabled choice does not count). Those ids shift when lines are inserted, so a translation or recording must never
depend on one: the checker warns (`missing-id`) for every text that has none, and the localization checks of the project
ignore provisional ids. The id of the reason of a disabled choice is the id of the choice plus `_why`; it is never
written in the file.

A text has one id; two texts with the same written id in one file are an error (`duplicate-id`). A provisional id is
never compared with a written one, so a written `greeting_1` next to a text that has no id is no error: the tool that
writes the ids never gives a hash that is taken. The file's name (its **stem**, without
folders and without `.dialogue`) names the file in keys and voice paths, so two dialogues with the same stem in different
folders would share them: the project check reports it (the comparison ignores case, because Windows and macOS do), and a
stem is letters, digits, `_` and `-`. A file called `a.b.dialogue` has the stem `a.b`: the check reports `bad-stem` and says to
rename it.

## 6. Localization

The text written in the file is the text of the project's default language. A translation lives in the string tables of
[LOCALIZATION.md](LOCALIZATION.md), under the key

```
dialogue.<stem>.<id>          e.g. dialogue.elder.a1f3c9
```

so `locales/es.json` holds `{"dialogue": {"elder": {"a1f3c9": "Bienvenido, viajero. Llevas {gold} monedas."}}}`. A
translation keeps the placeholders of the original (`{gold}`); a plural or gender entry works like any other. The name
of a speaker is looked up as `speaker.<name>` (`speaker.elder`) and shown as the name itself when no table has it. A
missing translation falls back along the language chain of LOCALIZATION.md, section 2, ending at the file's own text.
The reason of a disabled choice uses `dialogue.<stem>.<id>_why`.

`dialogue.check` and `project.validate` list, per language of `localization.languages` other than the default one, the ids
a table lacks (`missing-translation`, a warning, at the line of the text) and, in every table, the keys
`dialogue.<stem>.<id>` that no longer have a line (`unused-translation`, a warning, at the table). Only ids written in the
file count, never the provisional ones. **Not available yet:** the commands that write the missing keys into the tables.

## 7. Voice

A voice recording of a line is found by its id, not by a name someone typed:

```
assets/voice/<language>/<stem>/<id>.ogg           e.g. assets/voice/es/elder/a1f3c9.ogg
```

`<language>` is a tag of the project's `localization.languages` (the default language too). The runner looks for the file of
the current language, then of the default language, and puts the path in the `voice` field of the `dialogue.line` event
(empty when there is no file), or the game plays it itself. `.ogg`, `.wav`, `.mp3` and `.qoa` are accepted in that
order. A line can name another file with the tag `#voice:assets/other/clip.ogg` (the same path for every language).
Moving a line between nodes or files keeps its recording as long as its id and its file's stem are the same.

## 8. Playing a conversation

A `DialogueRunner` component on an entity plays one document. It moves only when the game calls it (a command or the
script API): it reads no clock and no random numbers, so the same choices give the same lines and the same events on
every machine. The player (not only the editor) has the commands below.

- `dialogue.start {entity?, path?, node?, variables?}` begins from scratch: the variables go back to their `@var` first
  values (those in `variables` replace them), the visit counts and the record of chosen `[once]` options are emptied,
  then the start node is entered (`node`, else `DialogueRunner.startNode`, else `@start`, else the node `start`, else the
  first) and the conversation runs to its first line or choice list. The file is read when it starts: an error is the
  first problem of the file as `file:line:column: what, and how to fix it`. A start the call refuses (a file, node or
  variable that does not check out) changes nothing: the runner keeps its file, state and variables, and a runner made
  for the call is removed. Started over a conversation that is running, it first ends that one with `dialogue.ended`
  `{reason: "stopped"}`, so a script that chains conversations on `dialogue.ended` filters by `reason`. An error that
  comes up once the new one has started (a jump loop, a `set` that fails) is not a refusal: the conversation ends with
  `{reason: "error"}`, the runner keeps the file and the (ended) state of that run, and the command returns the state with
  the same message in `error`.
  Without `entity`, the only `DialogueRunner` of the scene (or the one with `path`) is used.
- `dialogue.advance` moves on from the line shown. `dialogue.choose {index}` or `{id}` takes an option: `index` counts
  the options of the list as shown (the hidden ones are not in it, the disabled ones are), `id` is the line id of the
  option's text. An index out of range, an unknown id and a disabled option are errors that give the valid ones (a
  disabled option gives its `else "reason"`). `dialogue.stop` ends it ("stopped").
- `dialogue.state` returns `{id, file, state, node, lineId, variables, visits, chosen}` plus `line` while a line is shown
  and `choices` while a list is; every command above returns this too. The list is evaluated again against the current
  variables, so `dialogue.set {name, value}` (a declared variable, of its kind) changes what is listed. It is read-only:
  it changes nothing in the runner (no visit count, no entry in the record of what was shown, no field).
- `dialogue.snapshot` returns `{id, state}`; `dialogue.resume {state}` puts it back after checking it against the file (a
  node, position or variable the file no longer has is an error and nothing changes). A variable the file declares now
  and the state does not have (the file gained an `@var` since) starts at its `@var` value.
- The state lives in the reflected fields of the component (`state`, `node`, `lineId`, `cursor`, `variables`, `visits`,
  `chosen`), so `scene.save` keeps a conversation on its line. A scene loaded in the middle of a conversation shows the
  same line or list again with `resumed: true` in the event. The `cursor` is opaque and only fits the version of the
  file it was written with; a position the file no longer has (a node that was removed, a cursor past the end of its node)
  ends the conversation with `dialogue.ended` `{reason: "error"}` the next time it is advanced or updated. `autostart` begins
  the conversation the first time the scene runs. Changing `file` while it runs ends it ("stopped").
- A statement runs at once (`set`, `if`, `call`, `->`); a line or a list that lists at least one option stops the
  runner. A list with nothing to show is logged and skipped. The end of a node without `->`, `end` and `-> end` finish
  the conversation. More than 10000 statements without a line or a list (a loop of jumps) end it with an error: a
  count, never a time.
- Game events, all with the `entity` of the runner and the `file`, in order, sent when the call finishes (scripts hear
  them in the next step), each with the data it carries:
  - `dialogue.started`: `node`.
  - `dialogue.node`: `node`, `visits`, `tags`.
  - `dialogue.line`: `id`, `key`, `speaker` (translated), `speakerId`, `text` (already translated and with the
    `{variables}` filled in), `tags` (an object; the `id` and `voice` tags are not in it), `node`, `voice` (the path of
    the clip when the file exists, else empty).
  - `dialogue.tag`: `name`, `value`, `lineId`; one per tag of the line.
  - `dialogue.choices`: `node`, `choices` (each with `index`, `id`, `key`, `text`, `enabled`, `reason`, `tags`).
  - `dialogue.chosen`: `index`, `id`, `text`.
  - `dialogue.call`: `name`, `args`; the event of a `call` statement, the game reacts to it and the runner does not wait
    for an answer.
  - `dialogue.ended`: `reason` (`end`, `stopped` or `error`), `message` (for `error`).

  When a conversation fails while it runs, only the event `dialogue.ended` with the reason `error` is sent.
  `dialogue.advance` and `dialogue.choose` then return the error; `dialogue.start` returns the state with the error as
  its `error` field. A `dialogue.ended` with `reason` `stopped` also arrives when a conversation is started over a
  running one.
- A variable placed in a line (`{gold}`, `{quest.stage}`) is filled from the conversation's variables after the
  translation is chosen.
- Every line id and choice id shown (and the id of a disabled option's reason) is recorded in the play session as
  `dialogueSeen` in `session.json`: an object `{"assets/dialogue/elder.dialogue": ["a1f3c9", ...]}` with the project path
  (forward slashes) of each document and its ids, sorted and unique (the effective id, the same as the `id` of the
  `dialogue.line` event; the id of a disabled option's reason is its choice's id plus `_why`). The key is left out when
  nothing was shown. It is the data of the coverage check of a play. The voice clip is found
  from the current language, then the default one (section 7); this needs `localization` in `factoria.json`.
- In scripts: `import { dialogue } from "factoria"` (section "In scripts" below).

### In scripts

```js
import { dialogue, world } from "factoria";

dialogue.on("line", (e) => console.log(e.speaker, e.text)); // the game event "dialogue.line"
dialogue.on("ended", (e) => console.log("done:", e.reason));
dialogue.start("elder", { node: "greeting", vars: { gold: 3 } }); // or dialogue.start({ file: "assets/dialogue/elder.dialogue" })
dialogue.advance();                // the only DialogueRunner of the scene when no entity is given
dialogue.choose(1);                // the position in the list shown; dialogue.choose("c00001") takes the option by its line id
dialogue.set("gold", 25);
const saved = dialogue.snapshot(); // plain JSON for a save slot
dialogue.resume(saved);
```

Each call is the command of the same name (`dialogue.start`, `dialogue.advance`, `dialogue.choose`, `dialogue.stop`,
`dialogue.state`, `dialogue.set`, `dialogue.snapshot`, `dialogue.resume`) and returns what `dialogue.state` returns
(`snapshot` returns the `state` object to keep). `entity` is the last argument of each call except `start`, where it is the
first (an Entity or its id); `options.file` of `start` is the command's `path`, and `options.vars` its `variables`. A wrong
argument throws before the command runs, and a command error (a problem in the document, an option that is disabled)
throws with its message. `dialogue.on(name, fn)` is `world.on("dialogue." + name, fn)` and returns the function that
stops listening: the events are the ones of the list above (`started`, `node`, `line`, `tag`, `choices`, `chosen`, `call`,
`ended`) and reach scripts in the step after the call; an unknown name throws and suggests the closest one. A script that
reacts to a `call` statement listens to `dialogue.on("call", ...)`.

### The kit's dialogue box

The `dialogueBox` part of the menu kit (`factoria call project.add_menu_kit '{"parts":["dialogueBox"]}'`, docs/MENUS.md)
is a box for these events: `scripts/ui/dialogue_box.js` on one entity of the scene shows the speaker and the line, typed out
at the player's text speed (all at once when the speed is 0 or the system asks to reduce motion). The Continue button
(Enter, Space, the pad's A, a click or a tap) first completes the line and, pressed again, calls `dialogue.advance`. A
choice list is a button per option, in order, with a disabled option greyed out and its reason under it (a list in which
every option is disabled adds the note `dialogueBox.noChoices`, and a list taller than the screen scrolls); the arrows, the
pad and touch pick one and the box calls `dialogue.choose`. A second click before the runner has answered does nothing. The clip in the `voice` of a line plays with it and stops when the
player moves on; with the read-aloud option on, the line is said with the system's speech. The typewriter runs on the real
frame time (it keeps going while the game is paused or slowed) and, with `markup` on, counts the characters that are drawn,
not the tags. The box closes on `dialogue.ended` of the runner it shows (another runner's end changes nothing); when the
reason is `error` it shows the event's `message` instead, and Continue closes it. The part's `say()` captions (`dialogue` part) are separate and stay.

## 9. Checks

`parse` reads the syntax and lists every problem at once (it never stops at the first). `check` looks at the whole file.
Each issue has the file, line, column, a `code`, what is wrong and how to fix it. Errors: a bad indent or a tab, an
unknown statement, a `->` to a node that does not exist, a variable used but not declared, a `{placeholder}` that is no
variable, a speaker not in `@speakers`, `visits("x")` of a missing node, a duplicate node name or id, a `set` of the wrong
kind, an expression that does not parse. Warnings: a node nothing reaches from the start (`unreachable-node`), a node
that ends without `end` or `->` (`dead-end`), a text with no id (`missing-id`), a choice list nothing can show.

The column of an issue is the token it is about: the `{placeholder}` that is no variable (with the braces, escapes before it
counted), the `$name` of a `set` of a variable that is not declared. Issues are listed in file order (line, then column). After 200 problems in one file the list stops with one last
`too-many-errors` error: fix the ones above and check again.

Two things run these checks and give the same findings. `dialogue.check {path?}` checks one file, or every `.dialogue`
under `assets/`, and returns `{ok, files, errors, warnings}` with `{file, line, column, code, message, hint}` for each
issue. `project.validate` (`factoria validate`) runs them for the whole project; its message starts with `line L, column C:`.
Besides the file's own issues the project check reports:

| Code | Level | What |
|---|---|---|
| `stem-collision` | error | Two files with the same name (ignoring case), in any folders: they would share keys and voice paths. |
| `missing-translation` | warning | A written id has no key `dialogue.<stem>.<id>` in the table of a language that is not the default. |
| `unused-translation` | warning | A key `dialogue.<stem>.<id>` of a table whose file has no such id, or whose dialogue does not exist. |
| `orphan-voice` | warning | A recording `assets/voice/<language>/<stem>/<id>.<ext>` of a line or dialogue that does not exist. The folder and the file name are compared with the stem and the id the way the file system compares names: ignoring case on Windows and macOS, exactly on Linux. The rule is by platform, not by the volume a project sits on (a case-sensitive volume on macOS is still compared without case). |

At most 100 of each kind are listed per table, then one more says how many were left out. A project with no `.dialogue` file
reads no translation table for these checks. `project.graph` shows a dialogue
as using the voice files of its ids (and of its `#voice:` paths, on lines and on choices) and the scripts `scripts/<name>.js` that its `call`s name
when such a file exists.

## 10. Commands and the editor panel

Available now: `dialogue.check` (section 9), `dialogue.fix_ids`, `dialogue.restore`, `dialogue.create`, `dialogue.list`,
`dialogue.set_node`, `dialogue.add_node`, `dialogue.remove_node`, `dialogue.rename_node` and `dialogue.cover`.

Every command that writes edits the TEXT of the file: it replaces, inserts or removes whole lines (a rename changes only
the characters of the name) and leaves the rest byte for byte: comments, blank lines, line ends (LF or CRLF) and a
leading byte-order mark. The edited text is parsed and checked again before it is written; when it has an error the file
did not have (issues are compared by code and message with the line numbers left out, so a file that already has errors can be edited), nothing is written and `errors` (in the error's data) lists the issues with line and column. Every
write is atomic and returns `undo`: a call of `dialogue.restore {path, text}` that puts the whole previous text back, or
deletes the file when `text` is null (the undo of `dialogue.create`); it refuses a path outside the project or one that is not a `.dialogue` file, and an existing file it cannot read (nothing is written then); the result of that call carries the redo.

| Command | What |
|---|---|
| `dialogue.fix_ids {path}` | Appends ` #id:<id>` to every spoken line and choice text without a written id (section 5). The spaces at the end of a patched line stay and the tag follows them (a line with none gets one space); nothing else of the line changes. Refuses a file with errors; does nothing the second time. Result: `assigned`, `ids` (`line`, `id`, `text`), `undo`. |
| `dialogue.create {path, speakers?, start?}` | A new file with `@speakers`, `@start` (when `start` is given) and one node (`start` by default) that ends the conversation. Refuses to overwrite a file, and a speaker that is not a name (ASCII letters, digits and `_`, not starting with a digit), naming it as `/speakers/<n>`. |
| `dialogue.list {path}` | `start`, `speakers`, `variables`, and per node: `name`, `line`..`endLine`, `tags`, `targets` (where its `->` go) and its `texts` (`id`, `key`, `kind`, `line`, `speaker`, `text`, `explicitId`). |
| `dialogue.set_node {path, node, text}` | Replaces the lines `line`..`endLine` of one node. `text` is the whole node (starting with `== node`) or its body, which keeps the header line with its tags (the statements of a node start at column 1). Comments above the header and the rest of the file stay. Refused when the text is not exactly one node or adds an error. |
| `dialogue.add_node {path, node, text?, after?}` | Inserts a new node after the node `after` (default: at the end of the file), with a blank line around it. Default body: `end`. |
| `dialogue.remove_node {path, node, force?}` | Removes the node and the comments right above its header. Refuses while a `->`, a `visits("node")` or `@start` of another node names it, and lists them in `references`; `force` removes it anyway (the `->` then show as errors). |
| `dialogue.rename_node {path, from, to}` | Renames the header and every `-> from`, `visits("from")` and `@start from` of the file. Texts without a written id have provisional ids made of the node name: run `dialogue.fix_ids` first. |
| `dialogue.cover {session?, path?}` | Read-only. Reads `dialogueSeen` of a play session (`{"<dialogue path>": ["<line id>", ...]}`, written by the runner during `play.auto` or Play; default: the newest session that has it) and gives, per dialogue file, the number of texts, how many were `seen`, the `percent`, the `unseen` texts (`id`, `key`, `kind`, `line`, `node`, `text`), the `unseenNodes` (nodes with texts of which none was shown; a node with no text cannot be told apart) and the `staleSeen` ids the file no longer has. The paths of the session are matched after normalizing them (slashes, `./`; ignoring case on Windows and macOS) and `missingFiles` lists those that name no file of the project (deleted or renamed since). A project whose sessions have no `dialogueSeen` gets an error that says to run the game first. |

**The editor.** Panels > Dialogue opens a dialogue as text ([Dialogue panel](editor/EDITOR_PANELS.md#dialogue-panel)): syntax
colours, a zigzag under every error and warning of `dialogue.check` with its message after the line and its fix on hover, the nodes and the issues in a side
column, and Save, which writes the file with `dialogue.restore` and the ids of the texts with `dialogue.fix_ids` (keeping a
byte-order mark and CRLF line ends). It shows the text, a flow graph of the nodes and a preview that plays the buffer from any node (docs/editor/EDITOR_PANELS.md, "Dialogue panel"); the places of the boxes you drag are kept next to the project in `.factoria/`, never in the `.dialogue`. Any other
editor works too: the file is plain text, and the panel reloads it when it changes on disk.

## 11. Limits

2 MiB per file, 2000 nodes, 20000 statements, 16 levels of nesting, 16 options per list, 4000 bytes per text, 500
variables, 8 arguments per `call`. A file over a limit is an error that names the limit; the limits count things, never
time.
