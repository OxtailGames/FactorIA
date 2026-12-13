Part of [TEXT.md](../TEXT.md): the character effects of rich text, the tags and how the renderer draws them.

# Text: character effects

Each tag is closed by `[/name]`, may nest inside others (different effects combine on the same characters; the same
effect nested uses the inner tag's parameters) and takes optional comma-separated numbers after a colon, like `[c:...]`:
`[wave:0.2,0.1,1.5]`. Leave a number off from the end to use its default (`[wave:0.3]`). The renderer draws the animation from
the engine clock, so it follows the game's time (a paused game freezes it) and the tags take no room in the text. Lengths
are fractions of the font size (1 = one em), speeds are cycles per second.

| Tag | Parameters (default, range) | Effect |
|---|---|---|
| `[wave]` | `amplitude` (0.15, 0 to 2), `frequency` (0.12, 0 to 2: cycles along the span per character), `speed` (1, 0 to 20) | glyphs rise and fall in a travelling wave along the tag's characters |
| `[shake]` | `amplitude` (0.05, 0 to 1), `speed` (20, 0 to 120: jitter steps per second) | glyphs jitter around their place |
| `[pulse]` | `scale` (1.25, 0.1 to 4: the peak size factor), `speed` (2, 0 to 20) | glyphs grow and shrink together |
| `[rainbow]` | `speed` (0.5, 0 to 20: hue cycles per second), `spread` (0.08, 0 to 1: hue cycles per character) | glyphs cycle through the hues, shifted along the span |
| `[fade]` | `min` (0.2, 0 to 1: the lowest alpha), `speed` (1, 0 to 20) | glyphs breathe between full and the lowest alpha |

Every mistake in a tag is reported the same way, with its position and what to do: `factoria validate` lists it as a warning
of the entity's file and the run-time log says it once per text. The tag still works as the message says: a number out of its
range is clamped, and a value that is not a number, an empty one, or more numbers than the tag takes leaves the defaults. An
unknown tag is shown as written with a "did you mean" over every tag. `ui.measureText`, `entity.bounds()` and
`markup_plain_text` ignore the effects: they measure and read the text as if it had none.

How it is drawn. The effects change where and how each glyph is drawn, never the layout: the box, the wrapping and the size
`ui.measureText` answers are those of the text without effects, and a text with effects is still one draw item.

- `[wave]` moves each glyph up and down by `amplitude` x the font size, along `sin(2 pi (frequency x position - speed x time))`
  where `position` is the character's number inside the tag (the first character is 0); neighbours are a phase apart.
- `[shake]` moves each glyph by a random offset up to `amplitude` x the font size in x and y. The offset is a fixed function
  of the glyph and of `floor(time x speed)`, so it jumps `speed` times a second and is the same on every run and machine.
- `[pulse]` scales each glyph about its own centre between its size and `scale` times it, as a cosine of `speed` cycles per
  second (the glyph starts at its size).
- `[rainbow]` multiplies the glyph's colour by a fully saturated hue, `speed x time + spread x position` turns round the
  colour wheel (hue 0 is red). A run colour (`[c:...]`) is multiplied too, so a rainbow over a coloured run only lets that
  colour's own light through; the alpha is untouched.
- `[fade]` multiplies the glyph's alpha by a value between `min` and 1 that follows a cosine of `speed` cycles per second (the
  glyph starts at full alpha).
- A combining mark, an emoji sequence or any other cluster of several code points counts as one character: the glyphs of a
  cluster move, pulse, change hue and fade together, never on a phase of their own. An `[icon:...]` is one character too:
  it moves, pulses and fades with the tag and keeps its own colours (a rainbow does not recolour it).
- The time is the engine clock (`World::time()`), so a paused game freezes the animation, and the same text at the same
  time gives the same vertices on every run.

Reduce motion. When the player's "reduce motion" is on (`game.accessibility.reduceMotion`, `feel.reduceMotion`; see
[GAME_FEEL.md](../GAME_FEEL.md#accessibility)), `[wave]`, `[shake]` and `[pulse]` stand still: the text is drawn at rest, as if
it had no such tags. `[rainbow]` and `[fade]` keep their colours but run at a quarter of their speed and never faster than
one cycle a second. The setting is read every frame, so it applies to text already on screen.

## Stackable effects on text (SpriteFx)

A `SpriteFx` on a Text entity (world or screen) adds an outline, glow, shadow, flash, gradient, dissolve, wave and the other stackable
effects to its glyphs, with no extra draw call. They combine with the tags above (the tags place and colour each glyph, the component
then draws it). Every glyph is its own picture: a gradient, a shine or a burn runs over each letter, not over the whole line (use a colour
tag for a colour that changes along the line). See "Text and UI" in [SHADERS_SPRITES.md](../shaders/SHADERS_SPRITES.md).

## Revealing text

A `Text` can appear by itself, a character, word or line at a time, with the look of each glyph coming in. Set
`revealSpeed` above 0 and nothing else is needed: the engine advances the reveal, draws it and tells the script when it ends.
`revealSpeed` 0 (the default) has no reveal at all, and a text with it draws exactly as it did before these fields existed.
`Text.visibleCharacters` (a script-driven typewriter, see [TEXT.md](../TEXT.md#typewriter-reveal-textvisiblecharacters)) still
works and caps the reveal: a character shows when both let it.

In the editor, **Preview reveal** under the Text component plays the reveal in the edit view and then shows the whole text again; it
leaves `revealElapsed` as the scene has it ([Previews in the Inspector](../editor/EDITOR_ANIMATION.md#previews-in-the-inspector-uimotion-text-reveal-spritefx)).

| Field | Default | What it does |
|---|---|---|
| `revealSpeed` | 0 | units (see `revealBy`) that appear per second; 0 turns the reveal off |
| `revealBy` | `character` | `character` (a grapheme cluster), `word` or `line` |
| `revealStyle` | `none` | how a glyph comes in: `none` (it is there, no animation), `fade`, `pop`, `slideUp`, `slideDown` |
| `revealGlyphDuration` | 0.15 | seconds one glyph takes to go from its start to rest (not used by `none`) |
| `revealPause` | 0.2 | extra seconds the reveal waits after the end of a sentence |
| `revealPauseChars` | `.,!?;:` and their CJK forms | the marks that end a sentence; `""` turns pauses off |
| `revealCharEvents` | false | send `textRevealChar` as characters appear |
| `revealElapsed` | 0 | seconds into the reveal (saved, see below) |

Units and pauses.

- A character is a grapheme cluster, as in `visibleCharacters`: a letter with its accents, an emoji sequence or an
  `[icon:name]` picture is one; the tags of `markup` are not characters and take no time.
- A word is the run up to the next space, and it appears with the spaces that follow it; each ideograph and each kana is a
  word of its own (the closing marks of CJK text stay with the character before them). A line is the text up to a `\n`; the
  wrapping of a narrow box does not split it.
- The `k`-th unit starts at `k / revealSpeed` seconds plus `revealPause` for every earlier unit that ended a sentence. A unit
  ends a sentence when its last character is one of `revealPauseChars`, with closing quotes and brackets (`" ' ) ] } ` and the
  typographic ones) allowed after it. `"3.5"` does not pause, and `?!` or `...` pause once, after the last mark. A mark that
  is not ASCII (`…`, `。`, `！`) pauses wherever it is.
- The plan is computed from the text alone, never from the layout: the text is still laid out as a whole, so the box, the
  wrapping and the size `ui.measureText` answers do not change while it appears, and no word jumps to the next line.

How a glyph comes in. A glyph that has not started emits nothing (it is not a quad: `RenderStats.textGlyphs` counts the glyphs
drawn). From its start it takes `revealGlyphDuration` seconds with progress `p` from 0 to 1, and is then exactly at rest. The look
is applied after the effect tags above, to the same glyphs, by grapheme cluster:

- `none`: no animation, the glyph is simply there.
- `fade`: alpha `p`.
- `pop`: the glyph grows about its own centre with an overshoot (ease-out-back, up to about 1.1 times its size) and its alpha
  rises to 1 in the first third.
- `slideUp` / `slideDown`: alpha `p`, and the glyph rises from half an em below its place / sinks from half an em above it,
  slowing down as it arrives.

Reduce motion. With the player's "reduce motion" on ([GAME_FEEL.md](../GAME_FEEL.md#accessibility)) the reveal still
progresses and ends at the same time, but `pop`, `slideUp` and `slideDown` become a plain `fade`: no growth, no offset.

Time and state. The reveal advances on the engine clock, never the wall clock. It is the same on every run for a world-space
`Text` (it runs in the fixed step) and, for a screen-space `Text`, for the same sequence of frame times:

- A world-space `Text` (`space: "world"`) advances in the fixed simulation step with the game's time, so a paused game or
  `time.scale` 0 freezes it, and a slow motion slows it.
- A screen-space `Text` (the UI: dialogue boxes, menus) advances with the frame time, which runs when the game is paused or
  `time.scale` is 0, like the typewriter of the dialogue kit ([DIALOGUE.md](../DIALOGUE.md)).
- `revealElapsed` is saved with the scene, so a game saved in the middle of a line goes on from there when it loads (the
  characters announced before the save are not announced again). The rest of the state is not saved: it is rebuilt from
  the text and `revealElapsed` on the first step.
- A text of one character or none ends 0.001 s after it starts (`textReveal.duration` says so), so a saved `revealElapsed`
  above 0 always means "started" and a loaded scene never announces a reveal that had ended.
- Assigning `text` (or changing the language, which assigns it) restarts the reveal from the first character, and never
  shows one frame of the whole new text. Assigning the same text again does not restart it: use `restart()`.
- Setting `revealElapsed` back (for example to 0) replays the reveal, and its events are sent again. A value past the end
  is the end.
- In the editor's edit view (no simulation runs) a `Text` is shown whole, however `revealSpeed` is set. In the game, a
  `Text` no step has touched yet is drawn whole too, but the engine settles every scene load and every new `Text` before
  its first draw, so the reveal starts hidden and never flashes the whole line. Do not save a large `revealElapsed` to see
  the text: a saved `revealElapsed` above 0 is where the game goes on from.

Events. They are game events (`world.events().game`), delivered to scripts with the others:

- `textRevealed` `{ id }`: once, when the last glyph is at rest, and after `skip()`.
- `textRevealChar` `{ id, index, count, char }` when `revealCharEvents` is true: at most one a simulation step for a world-space `Text` and one a frame for a screen-space one. `index` is the
  number (from 0) of the last character that appeared in the step, `count` how many appeared in it and `char` that last one.
  Use it for a typing sound: a step or frame that reveals three characters plays one sound, not three.

From a script, `entity.textReveal` controls the reveal of the entity's Text (it throws if the entity has none):
`skip()` shows the whole text now, `restart()` starts again, `isRevealing`, `progress` (0 to 1), `revealed`, `total`,
`elapsed` and `duration` read it, and `onEnded(fn)` and `onChar(fn)` listen to the events of this entity only (each returns
the function that stops listening). Setting `revealElapsed` to a large number from a script is the same as `skip()`.
There is no script call for the glyph looks themselves: use the effect tags (`[wave]`, `[fade]`, ...) of the text.

A dialogue line that types out, with a short pause after each sentence, a soft pop for each letter, a sound per word, and a
click to show the rest at once:

```js
import { Behaviour, input, audio } from "factoria";

export default class DialogueLine extends Behaviour {
  onStart() {
    // the Text of this entity sits on a Panel; the box has the size of the whole line from the first frame
    const text = this.entity.get("Text");
    text.revealSpeed = 40;            // letters a second
    text.revealStyle = "pop";
    text.revealGlyphDuration = 0.12;
    text.revealPause = 0.25;          // after . , ! ? ; :
    text.revealCharEvents = true;
    this.arrow = this.world.find("dialogue_arrow");
    this.entity.textReveal.onChar((e) => { if (e.char !== " ") audio.play("assets/sfx/type.wav", { volume: 0.4 }); });
    this.entity.textReveal.onEnded(() => { this.arrow.active = true; });
  }

  say(line) {
    this.entity.get("Text").text = line;   // restarts the reveal
    this.arrow.active = false;
  }

  onUpdate(dt) {
    if (!input.pressed("confirm")) return;
    // a press while it types shows the whole line; a press when it is done goes to the next one
    if (this.entity.textReveal.isRevealing) this.entity.textReveal.skip();
    else this.world.emit("dialogue_next", {});
  }
}
```

Slower for a word at a time (`revealBy: "word"`, `revealSpeed: 4`) suits narration, and `"line"` a list of credits or lore.
