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
