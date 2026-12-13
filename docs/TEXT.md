# Text: fonts, languages and text size

Every piece of text the engine draws goes through one layout: a `Text` component, the label of a `Button`, `Toggle`,
`Slider` or `TextField`, the debug overlay (`debug.text`), and the size `ui.measureText` and `entity.bounds()` report.
What you measure is what is drawn. This page says what that layout does, what a game has to ship for each language, and
what it does not do.

## What a game must ship

The built-in font is DejaVu Sans (`font: ""`): Latin, Greek, Cyrillic, Hebrew and Arabic letters, and common symbols
such as ★ ☆ ✓ ✗ ♥ ♪ ← → (a star rating needs no extra font; colour emoji such as ⭐ are not in it). The small web
player of a playable ad has a Latin-only copy of it (see "Built-in fonts"). `font: "builtin:pixel"`
is Press Start 2P (Latin only, for a retro look). Four more Latin faces come with the engine, listed under
[Built-in fonts](#built-in-fonts). **No other font is built in.** A game that shows Chinese, Japanese,
Korean, Thai, an Indic script or any other script DejaVu Sans lacks must ship a font that has it, as a `.ttf` file in the
project (`assets/fonts/`):

| Language | A free font (SIL Open Font License) |
|---|---|
| Japanese, Korean, Simplified or Traditional Chinese | Noto Sans JP, Noto Sans KR, Noto Sans SC, Noto Sans TC |
| Arabic, Persian, Urdu | Noto Sans Arabic (DejaVu Sans has the basic letters too) |
| Thai, Devanagari, Bengali, ... | the Noto Sans family has one font per script |

Keep the font's license file (`OFL.txt`) next to it: the OFL lets you ship and embed the font, and asks that its license
travels with it. `factoria export` writes the notices of the engine, not of your fonts. CJK fonts are big (a few MB to
10 MB): the player downloads what you ship, so cut the font to the characters the game uses with `assets.subset_font`
(`factoria call assets.subset_font '{"source":"NotoSansJP[wght].ttf","out":"assets/fonts/NotoSansJP-Regular-subset.ttf"}'`; no
Python needed). It keeps the characters of `locales/<language>.json` for the `locales` you name (default: every language of
`localization.languages`) plus ASCII, Latin-1, the full-width forms, the CJK punctuation line breaking needs and the
characters of `keep`, and it keeps the shaping tables (GSUB, GPOS, kerning). A variable font (`NotoSansJP[wght].ttf`) draws its
default weight, which for Noto is Thin: the command pins it to one instance (`wght` 400, or `axes` such as `{"wght": 700}`),
so the result is a static font. Run it again when a string changes; `factoria validate` then confirms every string has a glyph.

Colour emoji are not supported (the engine draws outlines of TrueType fonts only): an emoji draws as nothing, with a
warning. Draw emoji as sprites.

## Built-in fonts

Select them by name in `Text.font` (and in `localization.fallbackFonts`, `text.fonts` and the widgets' `font`). All are
SIL Open Font License files from the google/fonts repository, unmodified, with their `OFL.txt` kept in
`engine/render/assets/fonts/extra/`. The list is also in the `font` field doc of `Text` (`docs.components`) and in the hint
of the error an unknown `builtin:` name gives.

| `font` | Face | Use | Real faces |
|---|---|---|---|
| `""` | DejaVu Sans | default; Latin, Greek, Cyrillic, Hebrew, Arabic, symbols | regular (bold is emboldened by the engine) |
| `"builtin:pixel"` | Press Start 2P | 8-bit retro look | regular |
| `"builtin:serif"` | Crimson Text | book text, storybooks | regular, **bold, italic, bold italic** |
| `"builtin:hand"` | Kalam | handwriting, notes, diaries | regular, **bold** |
| `"builtin:blackletter"` | UnifrakturMaguntia | titles in blackletter (hard to read in long text) | regular |
| `"builtin:display"` | IM Fell English | old-print titles and text | regular, **italic** |

Latin coverage of the four extra faces includes the Spanish, French, German and Portuguese accents, `¿ ¡ ß ñ ç` and typographic
quotes and dashes; none has Greek, Cyrillic, Hebrew or Arabic (Kalam also has Devanagari), so those characters fall back to
DejaVu Sans, as for any font.

**The small web player (playable ads) has a Latin-only DejaVu Sans.** The playable web player, built for size, embeds a copy of
DejaVu Sans cut down to ASCII, Latin-1, Latin Extended-A, the punctuation of running text and a few symbols (arrows, check
marks, stars, math signs; `engine/render/assets/fonts/web/README.txt` lists them). Greek, Cyrillic, Hebrew and Arabic are NOT
drawn there: a character without a glyph draws as nothing and logs one warning per font, as anywhere. A playable ad in one of
those scripts names a font of its own in `Text.font` and `localization.fallbackFonts`. The full web player, the desktop players
and the editor have the whole DejaVu Sans.

**They cost nothing for games that do not use them.** DejaVu Sans and Press Start 2P are inside every player; the other four
are files that live in `factoria` and the editor. `factoria export` copies the files of the families a game names into
`builtin-fonts/` and adds their licenses to `FACTORIA_NOTICES.txt` ([EXPORTING.md](exporting/EXPORTING_CONTENTS.md#license-notices)); the
player reads them from there. The export finds a font by its name written out in full in a scene, prefab, script, data file
or `factoria.json`, so `font: "builtin:" + kind` is not seen: write the whole name somewhere (a comment in a script is enough).
A player that lacks the file (a folder copied by hand) logs one error and falls back to DejaVu Sans. Files are not subset:
the OFL asks a modified font to change its name, and each family weighs 0.1 to 0.9 MB only in the games that use it.

**Bold and italic use the real faces.** `Text.bold` and `[b]` draw `builtin:serif`, `builtin:hand` and the other families'
bold faces where they have one, `[i]` draws the italic face (`builtin:serif`, `builtin:display`), and `[b][i]` together the
bold italic of `builtin:serif`. A family without the face you ask for keeps its regular glyphs: bold is emboldened by the
engine as for any font, italic stays upright (the engine never slants letters). A `text.fonts` entry wins over the built-in
face.

## The font chain

Each character is drawn by the first font of a chain that has a glyph for it:

1. the Text's own `font` (`""` = DejaVu Sans, or a project path, or a [built-in font](#built-in-fonts));
2. the fallback fonts, in the order they were registered (`Renderer::set_fallback_fonts`, a list of project paths or
   built-in fonts; a fallback font is only loaded when some text needs it, and one that cannot be read is skipped with one
   logged error);
3. DejaVu Sans, always last.

So a game can keep `font: ""` on every Text and register `NotoSansJP`, `NotoSansKR` and `NotoSansArabic` as fallbacks: a
string of any language draws, each character from the first font that has it. Changing the list takes effect on the next
frame, for the Text already on screen too. A combining mark or joiner is shaped with its base letter, in the same font
when that font has it. Line height comes from the Text's own font (the first of the chain), whatever fonts the characters
come from; a fallback font with very tall letters can touch the next line, so give a CJK Text a CJK `font`.

### Fonts per language (`factoria.json`)

A localized game lists the fallback fonts in `factoria.json` (the `localization` section of
[LOCALIZATION.md](LOCALIZATION.md)); the engine hands the list to the renderer when the game starts and again at every
language switch:

```json
"localization": {
  "defaultLanguage": "en",
  "languages": ["en", "ja", "ar"],
  "fallbackFonts": ["assets/fonts/NotoSansArabic-Regular.ttf"],
  "languageFonts": { "ja": ["assets/fonts/NotoSansJP-Regular.ttf"] }
}
```

- `languageFonts[tag]` is the list for one language; it comes first while the game runs in `tag`. `fallbackFonts` follows
  for every language (the right place for a font every menu needs, such as one that has the names of all the languages).
- A language you did not list a font for draws with `fallbackFonts` and DejaVu Sans, so a Japanese player never loads
  `NotoSansKR` and a Korean player never loads `NotoSansJP`: a font is only read when some text needs it.
- A game without a `localization` section keeps the old way: give the Text the font it needs through its `font` field, or
  call `Renderer::set_fallback_fonts` from C++.
- The path of a font that is missing or is not a font is an error of `factoria validate`, at its JSON pointer.
  `factoria validate` also checks that these fonts have a glyph for every character of the string tables and of the texts
  written in scenes: [LOCALIZATION.md](LOCALIZATION.md), "Checks".

A character no font of the chain has draws as nothing, and the engine logs one warning per Text font that names the
characters (`U+65E5 '日'`) and what to do. To check text before it is drawn (a translation table, a scene) without a
window or a GPU, C++ tools use `fa::FontCoverage::load(chain)->missing(utf8)` or `fa::missing_glyphs(utf8, chain)` from
`fa/render/fonts.h`: they list the code points no font of the chain has. Spaces, controls, zero-width joiners, direction
marks and variation selectors never count, the Thai SARA AM (U+0E33) and Lao AM (U+0EB3) count as the two parts the shaper
always draws them with (U+0E4D U+0E32, U+0ECD U+0EB2) whether or not the font has the composed character, so a font without
U+0E4D is reported, and a font that is missing or cannot be parsed is an error, not "missing
glyphs".

## Shaping

Text is shaped with HarfBuzz before it is drawn, so the font's own rules apply: kerning (`AV` sits closer than `A` + `V`),
ligatures (`fi` is one glyph in DejaVu Sans), combining accents, Arabic joining (a letter takes its initial, medial or
final form and the dots are marks placed on it), and the reordering and conjuncts of scripts such as Devanagari when the
font has the rules. Glyphs are rasterized from the glyph the shaper chose, so a ligature or a joined form is drawn exactly.
The engine's own tests cover Latin, Japanese, Chinese, Korean and Arabic; other scripts rely on HarfBuzz and the font, so
look at a screenshot (`game.screenshot`) of the first Text you write in a new script.

## Right-to-left text

Text is reordered with the Unicode bidirectional algorithm. The base direction of a text is the direction of its first
strong character: a text that starts with Arabic or Hebrew letters is a right-to-left paragraph, one that starts with Latin
letters or CJK is left-to-right (so is one with no letters at all). The text is wrapped in reading order first, then every
line is put in screen order, so `maxWidth` breaks an Arabic sentence where a reader expects it. Mixed text follows the
algorithm: `abc العربية 123` shows `abc 123 العربية` (the digits after Arabic letters read left to right, and sit where the
Arabic run starts).

**`align` is explicit and does not follow the text direction**: `"left"` is the left edge of the box and `"right"` the
right edge, for Arabic too. For an Arabic or Hebrew label, set `align: "right"` (and `pivot: [1, 1]`, or an `anchor` on the
right side of the screen) when it should hug the right edge. The first line of an unwrapped Text starts at the pivot as
usual.
`align: "start"` and `"end"` are the direction-aware values: start is the left edge in a left-to-right language and the
right edge in a right-to-left one (`i18n.direction`), so one Text serves English and Arabic. Panels mirror their rows with
`direction: "auto"`, and in a right-to-left language the engine mirrors the places of the widgets themselves
(`ui.mirrorRtl`, docs/LOCALIZATION.md, section 6).

**`direction`** (`"auto"`, `"ltr"`, `"rtl"`) sets the base direction of the paragraphs instead of the first strong character.
`auto` with a localization key (`Text.key`, or a widget's `key`) is the language's direction, so a Hebrew or Arabic line that
starts with a key name or a number (`Tab או הכפתורים`, `[F] ...`, `3 פריטים`) is a right-to-left paragraph without a U+200F
mark in the translation; a Text with no key and `auto` is still decided by its first strong character, and one that a script
fills (`text = i18n.t(...)`) takes `direction = i18n.direction`. `"rtl"` also makes `align: "start"` the right edge.

## Line breaking

With `maxWidth` > 0 a line breaks after spaces (U+0020, the en/em/thin spaces U+2000-U+2006 and U+2008-U+200A, U+1680,
U+205F), after U+200B ZERO WIDTH SPACE (no width, never drawn), after a hyphen (`-` or U+2010, but not before a digit:
`-5` stays whole), and between two Japanese or Chinese characters (ideographs and kana), so text written without
spaces wraps. Hangul is not one of them: Korean is written with spaces between words and a line ends at one of them, never
inside a word (see `wordBreak` below). A simple kinsoku rule keeps closing punctuation (`。、」）！？`,
the prolonged sound mark `ー`, small kana, `…`) off the start of a line and opening brackets (`「（`) off the end. A space at
a break (U+200B included) is not drawn, and a wrapped line starts with no spaces. `\n` always starts a new line, and a tab is four spaces.
A word (or an unbreakable run) wider than `maxWidth` stays on its own line and sticks out.

The no-break spaces (U+00A0, U+2007, U+202F) never break. This is not the full Unicode line breaking algorithm (UAX #14):
numbers with units get no break rules. Thai, Khmer, Lao and Burmese are written without spaces and finding their word
boundaries needs a dictionary, which the engine does not have: unmarked text of those scripts does not break inside a run.
Translators mark the boundaries where a line may end with U+200B (a tool such as pythainlp can insert them): the line breaks
there, and the mark takes no width and draws nothing.

### `Text.wordBreak`: Korean keeps its words

Where a line may end inside a run of letters with no space:

| `wordBreak` | Hangul | Chinese, Japanese (ideographs, kana) |
|---|---|---|
| `auto` (default) | at spaces only | between any two characters |
| `normal` | between syllables too | between any two characters |
| `keepAll` | at spaces only | at spaces only |

`auto` is what Korean text needs: no setting, no check of the language. Use `keepAll` for Chinese or Japanese written with
spaces between words (a romanised or mixed line) where a break inside a word reads badly; a run longer than `maxWidth`
then overflows the box, as any unbreakable word does. `normal` is for a column so narrow that a Korean word wider than it
must be cut. Layout, `ui.rectOf` and autoShrink measure with the Text's `wordBreak`; `ui.measureText` has no such option and
measures with `auto`.

## Typewriter reveal: `Text.visibleCharacters`

`visibleCharacters` -1 (default) draws the whole text. `n >= 0` draws only its first `n` characters and nothing else
changes: the text is laid out as a whole (its wrapping, alignment, `autoShrink`, size, `ui.rectOf`, a Panel's fit) and then
clipped, so a dialogue box keeps the size of the full line while the line appears, and no word jumps to the next line
halfway. Set it from a script, a few characters per frame or second:

```js
const label = world.find("dlg_text").get("Text");
label.visibleCharacters = 0;
// each frame: label.visibleCharacters = Math.floor(elapsed * 45);
```

- It counts grapheme clusters, what a reader calls a character: a letter with its accents (`e` + U+0301), a Hangul syllable
  or conjoining jamo sequence, an emoji sequence (a family, a skin tone, a flag) and CR LF are one. Spaces and `\n` count; the
  tags of `markup` do not (they are not characters) and an `[icon:name]` picture is one.
- The order is the order of the text. A right-to-left line therefore appears from its right end, and a line that mixes
  directions appears in reading order.
- A ligature or a letter shaped together with the next one (Arabic joining) appears with its first character.
- Above the length of the text it draws everything; the glyph count of `RenderStats.textGlyphs` is that of the glyphs
  drawn.
- It applies to `Text` only. Widget labels (Button, Toggle, Slider) are not revealed.
- A script that wants the total can count `[...text].length` (code points; grapheme clusters are never more, so
  reaching it means everything shows).

## Rich text: bold, colours and icons

A `Text` with `markup: true` reads tags in its `text`, and so does the label of a `Button`, `Toggle`, `Slider` or
`TouchButton` that sets `markup: true`. One Text can then hold several colours, bold words and pictures, and it is still
one wrapped, aligned, measured text (`maxWidth`, `align`, `autoShrink` and `maxTextScale` work on the whole line, and
`ui.measureText` and `entity.bounds()` measure what is drawn).

| Tag | Effect |
|---|---|
| `[b]...[/b]` | bold |
| `[i]...[/i]` | italic (the font's italic face; see below) |
| `[c:name]...[/c]` | a colour: a name of the project's `text.colors`, a built-in colour name (`red`) or `#rgb` / `#rrggbb` / `#rrggbbaa`. Tags nest: `[/c]` goes back to the outer colour. |
| `[icon:name]` | a picture of the project's `text.icons`, as tall as the line (its width follows the proportions of its region) |
| `[wave]...[/wave]` | character effects, see [Character effects](#character-effects) |
| `[[` | a literal `[` |

```json
"text": {
  "colors": { "good": "#80dc80", "bad": [1, 0.48, 0.42, 1] },
  "icons":  { "fish": { "texture": "assets/atlas.png", "region": [0, 32, 24, 24] } },
  "fonts":  { "assets/fonts/Body-Regular.ttf": { "bold": "assets/fonts/Body-Bold.ttf" } }
}
```

```json
{ "Text": { "text": "Sold [b]3[/b] [icon:fish] for [c:good]120[/c]", "markup": true, "fontSize": 20, "maxWidth": 260 } }
```

- **Character effects.** `[wave]`, `[shake]`, `[pulse]`, `[rainbow]` and `[fade]` animate the glyphs they wrap; see
  [Character effects](#character-effects) below.
- **Colours.** A run colour replaces the red, green and blue of the Text's `color`; the Text's alpha still applies, so
  fading a Text fades its runs. An icon is drawn untinted (only the Text's alpha applies). `region` is `[x, y, w, h]` in
  pixels of the texture, from its top-left corner.
- **Bold.** `[b]` and `Text.bold` (also a field of the widgets above) draw with the bold face of the font: the `bold`
  file next to the font in `text.fonts`. The key is the font as the Text names it (`"font": "assets/fonts/Body-Regular.ttf"`,
  `"builtin:pixel"`, or `""` for DejaVu Sans; `builtin:serif`, `builtin:hand` and the other [built-in fonts](#built-in-fonts)
  bring bold faces of their own and need no entry). A font without a bold face is emboldened by the engine: it thickens the
  regular glyphs and widens each advance a little (about 4% of the font size, between 0.7 and 6 pixels). That is readable but
  never as good as a drawn bold face, so `factoria validate` warns once per font that markup or `bold` uses without a
  `text.fonts` entry. A glyph the bold face lacks (a CJK character, say) is drawn from the regular font chain, emboldened by
  the engine.
- **Italic.** `[i]...[/i]` draws the italic face of the font: the `italic` file of its `text.fonts` entry
  (`{"assets/fonts/Body-Regular.ttf": {"bold": "...-Bold.ttf", "italic": "...-Italic.ttf"}}`) or the built-in family's own
  (`builtin:serif`, `builtin:display`). A font with none stays upright: the engine does not slant. There is no `Text.italic`
  field: a whole italic Text uses an italic font file as its `font`, or wraps its text in `[i]` with `markup: true`.
  `[b][i]` together use the family's bold italic face (`builtin:serif`), else its bold face.
- **Line breaking.** Tags take no room. Wrapping, including between CJK characters, works on the visible characters as for
  plain text; an icon is one unbreakable character that stays with the letters next to it (`9[icon:fish]` moves as one
  word) and may break from a space.
- **Mistakes never hide the sentence.** An unknown tag (`[x]`), a `[` without `]`, a colour or icon the project does not
  define, and a `[b]` or `[c:]` never closed are shown as written (an undefined icon is an empty square, an undefined
  colour keeps the Text's colour), with one warning in the log per text that says where and how to fix it. A stray `[/b]`
  or `[/c]` is dropped. `ui.markupProblems(text)` returns the same problems as a list (empty = clean), so a test can walk
  every string of the game. `factoria validate` checks the markup of every scene text that has `markup: true`, and that the files `text` names exist.
- **What it costs.** All the glyphs of a Text, whatever their colours and weights, are one batch and one draw call (they
  share the glyph atlas). Icons are pictures from a texture, which the glyph atlas cannot hold: each texture that a text
  draws icons from adds one more batch, however many icons it has.
- **Measuring.** `ui.measureText(text, { markup: true, bold: true, ... })` measures with the same layout. A run without
  graphics measures the same: tags are skipped and an icon is as tall as the line and as wide as its picture's shape
  allows (square when the project has no such icon), in every run.
- **Localized text.** The tags travel in the string table: translators keep them and move them around the words. Put
  `markup: true` on the Text that shows the key.

### Character effects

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

A number out of its range is clamped and `factoria validate` (and the run-time log) reports a warning; a value that is not a
number, an empty one, or more numbers than the tag takes is an error at the tag's position, and the defaults are used. An
unknown tag is shown as written with a "did you mean" over every tag. `ui.measureText`, `entity.bounds()` and
`markup_plain_text` ignore the effects: they measure and read the text as if it had none.

## Text in a 3D scene (meters, perspective, `lit`)

A `Text` with `space: "world"` is a flat quad in the world, so under a perspective camera it behaves like an object:
it has a size in meters, it looks smaller far away and it follows the entity's rotation and scale.

- **Size in meters.** `fontSize` is the glyph height in world units, which are meters in a 3D scene, and it may go down to
  `0.001`: a title 7 cm tall is `fontSize: 0.07`. You do not need the old trick of `fontSize: 70` with a Transform scale
  of `0.001`; the two look the same. `maxWidth` and `minFontSize` are in the same unit (`minFontSize` also goes down to
  `0.001`; the default 10 is above a small `fontSize`, and `autoShrink` never goes under `fontSize`, so set `minFontSize` too
  if a small world Text must shrink to fit).
- **Sharp at any distance.** The glyphs are rasterized for the pixel size the text has ON SCREEN (distance from the camera,
  field of view, entity scale and the window's render scale), not for the number in `fontSize`: the layout is always made in
  local units and only the atlas size follows the screen. A 7 cm title seen from 40 cm is as crisp as a 24 px HUD label.
  The raster size is kept between 4 and 400 pixels (Limits, below), and the camera distance used for it is at least 10 cm.
- **Text size option.** `ui.textScale` does not apply to a world Text (it belongs to the world, not to the interface).
- **Lighting.** By default a world Text is unlit: its pixels are `color`, whatever the lights. `lit: true` shades it like a
  lit material: the Text is a flat surface facing its local +Z (the side you read it from; seen from behind, the side that
  faces the camera is lit), and `SceneSettings.ambientLight` plus every `Light` (directional, point, spot, with the same
  fall-off as meshes) multiply its colour. Gold lettering on a lit book cover then darkens with the shading of the cover.
  The sum is made once per Text, at its origin (a long banner is not shaded along its length), without shadows and without
  specular; the result is capped at `color` (a bright light does not make a Text brighter than its colour). It does nothing in
  screen space, and under a Camera with `lighting: "studio"` the Text stays unlit. Lit text in a 2D scene is shaded by the
  3D `Light` entities, not by `Light2D`: put a Sprite or Shape2D with `lit` where `Light2D` must act.

## Measuring

`ui.measureText(text, { fontSize, font, maxWidth, space, maxTextScale, autoShrink, minFontSize, maxHeight, markup, bold })` returns
`{ width, height, fontSize }` of exactly the layout that is drawn (`fontSize` is the size it is laid out at, in pixels), shaped and wrapped, with the fallback fonts. `space` is `"screen"` (the default: a HUD label, a widget label) or
`"world"`; it matters only for the text size option below. It gives the same numbers with and without a
renderer (tests, `factoria call`, `--no-graphics`, `graphics=false`): without a GPU the text is shaped on the CPU with the same fonts and
the same code (`fa::TextMeasurer`, `fa/render/text_measure.h`; the renderer lays out through the same `FontSet`), so a layout, a `Panel` with
`fit` sized from `ui.measureText`, and a simulation hash do not depend on whether a window is open. Only if the built-in font itself cannot
be loaded does it approximate 0.6 × `fontSize` per character and warn once. A wrapped text is as wide as its widest line (at most `maxWidth`, and less for a short label, with a renderer and headless alike) and as tall as its lines. A `Text` with `align` center or right still lays its lines out inside the `maxWidth` box (the pivot is that box's), while its measured size, `ui.rectOf` and `ui.overflowed` use the widest line; widget labels are aligned inside their widest line.

## Text size (`ui.textScale`)

Players ask for bigger text. `ui.textScale` (a number from 0.5 to 3, 1 = normal) multiplies the font size of every
screen-space `Text` (`space: "screen"`) and of the labels of `Button`, `Toggle`, `Slider` and `TextField`; the engine
re-measures them, so `ui.measureText` and a layout `Panel` that fits its content follow it. World-space `Text` is part of
the world and is never scaled, nor is its `entity.bounds()`; debug text is not scaled either.

```js
import { ui, storage, math } from "factoria";
ui.textScale = math.clamp(storage.get("textScale") ?? 1, 0.5, 3);  // at start
// in the options menu:
ui.textScale = 1.5;
storage.set("textScale", ui.textScale);
```

- Setting a number outside 0.5 to 3 (or not a number) throws an error that says so: clamp a value you saved earlier
  (`math.clamp`). Over MCP or `factoria call` the command is `ui.set_text_scale {"scale": 1.5}`, and `ui.state` reports
  `textScale`.
- **The engine does not save it.** The game keeps the option (`storage`) and sets it at start; every test file starts at 1,
  and `project.test` restores the game's value afterwards.
- **Widgets that fit their label.** A `Button`, `Toggle` or `Slider` keeps its `size` unless it has `"autoSize": true`:
  then it is at least that size and grows to its label at the current text size and language (set it once in the scene;
  nothing to call when `ui.textScale` or the language changes). A `Button` label may have `
` (every line is centred),
  `maxWidth` wraps it (the button grows taller instead of wider), and a label that still does not fit is clipped to the
  button. A column `Panel` with `fit` grows with its children; put a `ScrollList` with `"fill": true` in it and the list
  takes the height the other children leave, so the column never ends below the screen. A `fit` Panel that is larger
  than the screen logs one warning naming it, and `factoria validate` reports it for the design size. Check the result
  with `game.screenshot` at `ui.textScale = 3`. A panel can switch to another layout when it would not fit:
  `"layout": "column", "fallbackLayout": "row"` (a row of buttons with `"fallbackLayout": "column"` stacks them); a
  script reads `Panel.usingFallback`. After changing a text, `ui.layout()` applies the sizes at once, so read
  `Button.size` or `ui.rectOf(...)` right away instead of measuring labels and adding margins. Put
  `"uniformSize": true` on the Panel that holds `autoSize` widgets and they all take the size of the largest one.
  Widgets without `autoSize` keep their rectangles and a wrapped Text keeps its `maxWidth`: text at 3× may not fit a
  small button.
- Fonts are rasterized at the scaled size, so scaled text stays sharp.

### Text that fits: `autoShrink`, `maxTextScale`, `ui.overflowed`

A fixed place for a text (a card, a HUD row, a heading, a round touch button) may not have room for 200 % text or for a
longer translation. Three fields say what to do, with no script; layout, `autoSize`, `ui.measureText`, `ui.rectOf` and
the renderers all use the same size, so what a test measures is what is drawn:

- **`autoShrink`** (with `minFontSize`, default 10) on `Text`, `Button`, `Toggle`, `Slider` and `TouchButton`: when the
  laid-out text is wider or taller than its box at the current text size, the font is made smaller until it fits, never
  under `minFontSize` times the player's text size (the floor grows with the option, so the accessibility setting still
  works). The box of a `Text` is `maxWidth` x `maxHeight` (set `maxHeight` to one line to keep a card title on one line;
  0 = that axis is not checked); of a widget label, the room the widget leaves it (a button's rectangle minus its
  margins, the right of a toggle's box, the left 35 % of a slider, a touch button's disc). `autoSize` makes room for the
  full-size label instead, so use `autoShrink` on widgets that keep their size.
- **`maxTextScale`** on `Text`, `Button`, `Toggle`, `Slider`, `TextField` and `TouchButton`: `ui.textScale` stops growing
  that text at this scale (`1.3` = at most 30 % bigger), for a heading or a round button label. It only limits growth:
  at 0.8 the text is drawn at 0.8. `0` (default) = no cap. `autoSize` and layout measure the capped size.
- **`Toggle.maxWidth`, `Slider.maxWidth`** wrap the label at that width like `Button.maxWidth` (an `autoSize` widget
  grows taller instead of wider), and **`Slider.labelAbove`** puts the label above the track on the full width, with the
  track, knob and value in a 28 px row under it. A `Toggle`'s box is one line of its label high (`fontSize` at the
  player's text size, times 1.2, plus 4 px), centred, and never taller than the widget minus 12 px: a wrapped label or
  an `autoSize` toggle that grew taller does not make the box bigger. `Toggle.autoShrink` and `minFontSize` work like
  the Button's and fit the label into the room right of the box. A `Button` with an `icon` (`iconPosition` `left` or
  `top`) gives the icon its side of the button: `autoSize` adds the icon's size and a 6 px gap, and `autoShrink` fits the
  label into what is left. With `iconPosition: "alone"` there is no label and `autoSize` fits the icon.
- **`ui.overflowed(entityOrId)`** is `true` when a text still does not fit its box at the size it is drawn at (after
  the scale, the cap and the shrink did what they could). `ui.state` has `"overflowed": true` on those widgets and Texts.
  A test: `ui.textScale = 2; game.step(1); expect(ui.overflowed("play_button")).toBe(false);`
- **`ui.check_layout`** runs that test for you on every scene, language and text scale (and a pseudo-localized pass), and
  also lists overlapping and off-screen texts (`steps` opens a panel first; a `ScrollList` row is judged by its visible part): see [LOCALIZATION.md](LOCALIZATION.md), section 7.

## Interface size (`ui.scale`)

`ui.textScale` makes the text bigger and leaves the boxes alone. `ui.scale` (a number from 0.5 to 3, 1 = as authored)
makes the whole interface bigger or smaller, as a player with a small screen or poor eyesight asks for: it multiplies
the `size`, `position` offset, `padding`, `spacing`, margins and font size of every screen-space widget (`Panel`,
`Button`, `Toggle`, `Slider`, `TextField`, `ScrollList`, `TouchStick`, `TouchButton`, `Captions`) and of every
screen-space `Text`, `Sprite` and `Shape2D`. `ui.textScale` comes on top of it for text, so at `ui.scale` 1.5 and
`ui.textScale` 2 a font is drawn 3 times as big.

A screen is laid out in **UI units**: a virtual screen of the design size divided by `ui.scale` (1280 x 720 at 1.5 is
853 x 480 UI units), with the safe-area insets divided the same way, and drawn `ui.scale` times as big. So the sizes you
write in scenes stay design pixels at scale 1; and the anchor does not move: a widget anchored to a corner stays in that
corner, a centred panel stays centred, and the children of a `Panel` stay inside it.

```js
import { ui, storage, math } from "factoria";
ui.scale = math.clamp(storage.get("uiScale") ?? ui.scale, 0.5, 3);  // at start; ui.scale is the factoria.json default until then
// in the options menu:
ui.scale = 1.5;
storage.set("uiScale", ui.scale);
```

- **Project default.** `"ui": { "scale": 1.25 }` in `factoria.json` is the size a game starts with (and the value of
  `ui.scale` at the start of every test file). A reload of the project applies it only if the file changed, so it never
  undoes the player's choice. The engine does not save the player's choice: the game keeps it in `storage` and sets it at
  start, as for `ui.textScale`. Setting a number outside 0.5 to 3 throws. Over MCP or `factoria call` the command is
  `ui.set_scale {"scale": 1.5}`; `ui.state` reports `uiScale`.
- **Units.** `Panel.size`, `Button.size`, the results of `ui.layout()` and `ui.measureText` are in UI units. `ui.rectOf`,
  the rectangles of `ui.state` and of the `ui.check_layout` warnings, the hit test, `game.input` clicks and the screenshot
  are on the screen, in design pixels, so they already include the scale: at 1.5 a button of `size` 100 has a `rectOf`
  width of 150. `screen.size` and `screen.safeArea` are the screen's design size and safe area, never divided by the scale
  (a panel of `size` 760 x 636 fits when `760 * ui.scale <= screen.size.x` and `636 * ui.scale <= screen.size.y`).
- **Panel limits.** `Panel.minSize` and `Panel.maxSize` (UI units, 0 = no limit on that axis) bound the size of a
  `Panel` with `fit: true` too: a `fit` Panel never shrinks below `minSize` or grows above `maxSize` (a column `Panel`
  that is "as tall as its rows, at least 300 and at most the screen" is `"minSize": [0, 300]`). When the two cross,
  `minSize` wins. This is what keeps a window of a fixed look when the labels are short or the language changes.
- **Events.** `ui.on("scale", (e) => ...)` and `ui.on("textScale", (e) => ...)` run once per change to another value
  with `{ type, value, previous }`, like `i18n.on("change")`, with the game events of the next frame; use them to redo
  what depends on the size of the interface (a layout your script computes, an `ui.measureText`) instead of keeping a
  list of widgets to resize. They end with the scene. Setting the value it already has sends nothing.
- **Laying out for every size.** The screen shrinks (in UI units) as the scale grows: a 760 x 636 panel fits 1280 x 720 at
  1 and 0.75 but not at 1.25. Give a panel that must fit a `ScrollList` with `fill`, or a `fallbackLayout`, check each
  size you offer with `ui.check_layout {"uiScales": [1, 1.25, 1.5]}` (crossed with `languages` and `textScales`) and look
  at it with `game.screenshot`. The menu kit's Options "Interface size" button offers only the sizes at which its own
  panel still fits.
- **Limits.** Screen-space particle emitters (`ParticleEmitter` with `space: "screen"`) are not scaled. A 9-slice border
  is scaled with the widget, so a themed button's border grows with it. At a scale under 1 a widget that was
  authored as large as the screen no longer covers it (its size is multiplied by the scale), so draw a backdrop with the
  camera clear colour or make it larger than the screen. World-space entities, and `Text` with `space: "world"`, are never scaled.

## Captions

Subtitles for sounds and hints. One `Captions` component (a UI widget: `anchor`, `pivot`, `safeArea`, `size`, `layer`)
draws the lines on the caption list, the newest `maxLines`, at the bottom of its rectangle on a background that hugs
them (`color`, `padding`). Text uses `font`, `fontSize`, `textColor` and, before it, the speaker's name in
`speakerColor`; it follows `ui.textScale`, the localization font chain and right-to-left languages like `Text`.

- `audio.play(path, { caption, captionKey, speaker, captionSeconds })`: the line shows while that sound plays and goes
  when it ends or is stopped (`audio.stop`, `audio.stopAll`). `caption` is plain text, `captionKey` a localization key (the
  line changes language while it shows; `caption` is its fallback). A looping sound needs `captionSeconds`.
- `ui.caption(text, seconds, { key, speaker })` and `ui.clearCaptions()`: lines without a sound, timed by the engine
  clock. Same as the `ui.caption` and `ui.clear_captions` commands.
- Word by word: `ui.caption("", 3, { words: [{ t: 0, text: "Find" }, { t: 0.5, text: "the" }, { t: 1, text: "light" }] })` and
  `audio.play(path, { caption: { words, speaker?, seconds? } })` reveal the line as it is said: each word's `t` is the seconds
  after the line started (when the line was added, or the sound started, on the engine clock), ascending, and the `Captions`
  component receives only the words that have started (a line whose first word is later shows nothing until then);
  `game.captions()` lists the whole line. `text`, when given, must be the words joined with a space. A word list that is not
  ascending, a word at or after the line's end (`seconds`), or `captionKey` together with `words` throws with the fix. A line has at most 400 words and 4000 bytes of text. A
  Timeline card does the same with its own `words` (docs/animation/ANIMATION_TIMELINE.md); the `ui.caption` command has no words.
- With no `Captions` entity the lines are still tracked (`game.captions()` in tests lists them) but not drawn, and the
  log says so once. An inactive `Captions` entity draws nothing: switch it off for a "Subtitles" option
  (docs/MENUS.md, "Captions").

## Typing text

A `TextField` takes the characters in `input.text` at its caret and Enter (`ui.submit`), and edits like any text box
(docs/MENUS.md, "Editing a TextField"). On Windows and Linux: Left / Right move the caret, with Ctrl a word, with Shift they
extend the selection; Home / End; Backspace and Delete (they repeat while held; with Ctrl by word); Ctrl+A, Ctrl+C, Ctrl+X,
Ctrl+V. On macOS the same with Cmd for A, C, X, V and Alt for the word (a web page opened on a Mac too: the page asks the
browser what it runs on). A click places the caret, a drag selects, a double click selects a word. Text an input method
composes shows at the caret, underlined, and is typed when committed; a click in the field, or the focus moving to another
field, commits it at once (the backend then forgets it and delivers nothing more). A password field keeps the input method
off. There is one input method per process: when two UIs run in it (the editor's and a game's), only the `TextField` that
took it first has it; a field of the other UI is typed into as a plain field (no composition, no candidate window) until that
one lets go (or stops updating: after more than 30 updates of the other UI without one of its own, the other takes it).
The editor's own window has no input method wired to the game's Input: a `TextField` in the Play view of the editor takes
typed text and pastes, but does not compose (no IME, no candidate window); a built game does. A turned TextField gives
the input method the axis-aligned bounding box of its caret bar as drawn (the candidate window of a rotated field sits
at that box, not on the tilted bar). Where the characters come from depends on the device, and the game does not change
for any of them:

- **Desktop.** The operating system's text input: what the keyboard types (shift, AltGr) arrives as typed text. What an input
  method composes (IME) arrives as a composition: on **macOS**, **Windows** and **Linux** a focused `TextField`
  composes natively (below).
- **Phones and tablets.** The `TextField` raises the system keyboard when it gets the focus and hides it when it loses it
  (the UI does this by itself: [MOBILE.md](mobile/MOBILE_DEVICE.md#the-on-screen-keyboard)). iOS and Android deliver composed
  text (below); with no field focused Android delivers what each key types in its layout.
- **A gamepad alone.** The kit's on-screen keyboard ([MENUS.md](MENUS.md), "On-screen keyboard (gamepad players)"): the
  d-pad walks the keys, its layout follows the language's script.
- **Web.** The page gets typed text from the browser's **`keypress`** events (`keydown` and `keyup` give the keys: Backspace,
  Enter, arrows), the way sokol_app reads them, so a character reaches the game only when the browser generates a
  `keypress` for it. A real keyboard does; a browser pane's or automation tool's synthetic events may send `keydown`
  only, and then letters do not appear (the key still works as a button). To test typing in a page, send events the
  browser treats as typed (Chrome DevTools `Input.dispatchKeyEvent` with `text`, as `platforms/web/smoke.mjs` does for the
  CI check), or use the page's own keyboard. While a `TextField` has the focus a hidden `<input>` takes the browser's
  focus (on a touch device also for a password field), which is what makes a phone browser show its keyboard and a
  desktop browser's input method compose; what it receives outside a composition (typed text, Backspace) goes to the same
  `input.text` and Backspace, and what a keyboard composes (an IME, predictive words, swipe) is a composition (below).

### What composes where

While a `TextField` has the focus the platform's input method (IME) is on, and what it is still building (Japanese kana
turning into kanji, Chinese pinyin, Korean jamo, a dead key) reaches the game as a composition (`input.composing`,
`input.compositionText`, an `Input::on_composition_*` event in C++), not as typed text. Only its end types: the text of
the commit goes to `input.text` once. With no `TextField` focused the IME is off and the keys are the game's.

| Platform | Composes natively | How |
|---|---|---|
| macOS | yes | the game's view takes marked text (`NSTextInputClient`) while a field has the focus: the candidate window sits under the caret, a dead key shows its pending accent as a composition |
| iOS | yes | the keyboard's marked text in the hidden text field, on-screen and hardware keyboards; the candidate bar follows the field |
| Windows | yes | the input method (IMM32, which the Windows text services also serve) composes into the game's window while a field has the focus: its own composition window stays hidden (the field draws the composition), its candidate list sits under the caret. A dead key types its accented letter once it is finished, as before |
| Linux | yes | XIM (ibus, fcitx and the other input methods `XMODIFIERS` names) on the game's X11 window while a field has the focus: on the spot when the input method offers it (the field draws the composition), else in the input method's own window; its candidate window sits under the caret |
| Web | yes | the browser's input method composes into a hidden `<input>` that sits at the field's caret while the field has the focus: the browser's candidate window follows the caret |
| Android | yes | the keyboard composes into the engine's input connection (a view that is a text editor only while a field has the focus): the pre-edit string shows in the field, underlined, the clause it converts selected; on-screen and hardware keyboards |

On macOS and iOS:

- A key the input method used (it composes, converts or confirms) is not also a game key: Enter that confirms a conversion
  does not submit the field. Known limit: an input method that both commits and inserts a newline on one Enter (some
  Korean setups) has the Enter swallowed, so the field is not submitted; press Enter again. Every other key,
  Backspace, arrows and Enter included, reaches the game as before, and so do all keys while no field has the focus.
  Command and Control chords are never offered to the input method (shortcuts, Cmd+V).
- The clause the input method is converting is the composition's selection (`compositionCaret` .. `+ selectionLength`, in code
  points; the platform counts UTF-16 and the engine converts).
- When the system ends a composition without a commit (the window loses the focus, the input source changes, a click) the
  text built so far is accepted and typed, as `NSTextInputClient` says. A cancel (the focus moving to another field) and a
  marked text the input method emptied (Backspace on the last character) type nothing.
- macOS only: text the system inserts with no key behind it (the emoji picker, dictation) is typed as `input.text` also
  while no field has the focus or the IME is off (a password field); control characters are dropped. On iOS the keyboard's
  text reaches the game as typed characters, as before, whatever the IME does.
- iOS: `input.showKeyboard` (the UI does it with the focus) is still what shows the keyboard; turning the IME on or off
  shows and hides nothing. The IME starts working at the first time the keyboard is shown.
- iOS reads the keyboard's text field after each change; its text starts with a fixed first character that the engine puts
  back after every change. If the keyboard (autocorrect) ever replaces it, the composition is cancelled, the field starts over
  and one log line says so.
- Not attached when the game runs inside the editor: the editor's own windows and its Play mode take their text as before.

On Windows:

- With no `TextField` focused the game's window has no input context: the IME is off for it (its mode indicator shows it
  disabled) and every key is the game's, so WASD stays WASD with a Japanese IME in hiragana mode.
- A key the IME took (Windows reports it as `VK_PROCESSKEY`: a letter it composes, Space that converts, Enter that confirms,
  Backspace or Escape inside a composition) does not reach the game, and neither does its release. Every other key reaches
  it as before; a key whose press reached the game always gets its release (Shift that switches a Chinese IME's mode).
- The clause the IME is converting (the one it marks as the target) is the composition's selection; without one the caret
  is the IME's cursor. Code points, as on macOS.
- The commit types once: the characters Windows could send again for it (`WM_IME_CHAR`, `WM_CHAR`) are not typed.
- A composition the IME ends without a result (Escape, Backspace on its last character) types nothing. When the field
  ends one itself (it types what was built, then cancels the IME's: `ime_cancel`) the IME's composition is dropped
  (`CPS_CANCEL`), and nothing the IME still sends about it is used: no later commit, and no `WM_IME_CHAR` / `WM_CHAR` of
  its text. When the window loses the focus the IME decides: the Microsoft IMEs commit what was built, which types.
- A field that turns the IME off (`ime_set_enabled(false)`: no field focused, a password field) drops the IME's
  composition the same way and takes the window's input context away.
- Not attached inside the editor either.

On Linux:

- X11 only: sokol_app has no Wayland backend, so on a Wayland desktop the game runs through XWayland, where ibus and fcitx
  serve XIM as on X11. The input method is the one `XMODIFIERS` names (`@im=ibus`, `@im=fcitx`); with none, Xlib's own
  (dead keys and the Compose key) is used. One that starts after the game is picked up when it starts (it writes
  `XIM_SERVERS` on the root window). One that stops (an ibus or fcitx restart, a switch to another) is noticed by Xlib
  when its window is destroyed: Xlib ends the composition (`XNDestroyCallback`, which drops the rest of it) and frees the
  input method without a request to the server, and the game opens the one running now, if any, or the next one that
  starts. Xlib's own input method stays open when a server starts: Xlib picks it whenever `XMODIFIERS` names no server
  and the locale has a Compose file, whatever servers run, so it would open again (only a dead key half typed would be
  lost). Every request that waits for the server's answer (a key it filters, the caret's spot on every caret move, the
  reset of `ime_cancel`, opening the input method) stalls the game if the server hangs or dies before it answers, as in
  every Xlib XIM client. No input method, or a locale Xlib does not support (`LANG`), leaves the IME off: one log line,
  keys unchanged. A game that left `LC_CTYPE` at "C" keeps it: the environment's is set only while Xlib opens the input
  method, which keeps it. That `setlocale` is the whole process's, so another thread that reads `LC_CTYPE` right then
  (the C library's multibyte functions) sees the environment's; it happens only when an input method opens.
- With no `TextField` focused the input context does not have the focus and no key goes to the input method: every key is
  the game's.
- A key the input method took (it composes, converts, confirms) does not reach the game, and neither does its release; a
  key whose press reached the game always gets its release. A key the input method sends back twice is used once.
- The clause the input method is converting (the run it draws reversed, else highlighted) is the composition's selection;
  without one the caret is the input method's. Code points, as on macOS.
- The commit types once. A composition the input method ends without one types nothing. When the field ends one itself
  (`ime_cancel`) the input context is reset (`XmbResetIC`, whose text is dropped) and nothing the input method still sends
  about it is used, until the next key or composition. A field that turns the IME off does the same.
- An input method without on-the-spot drawing shows the composition in its own window, and only its commit reaches the
  field.
- Not attached inside the editor either.

On the web:

- The hidden `<input>` has the browser's focus while a field has it, at the field's caret (CSS pixels from the canvas's
  box), so the browser's candidate window shows there; with no field focused the canvas has it back and every key is the
  game's. Keys keep reaching the game through the window, as before: the `<input>` takes no ordinary typing.
- A key the input method took (the browser's `keyCode` 229, or any key while a composition is open) does not reach the
  game, and neither does its release; the browser keeps its default action for it, so the composition goes on.
- `compositionupdate` shows the composition, `compositionend` types its text once. Browsers report no clause: the caret is
  the `<input>`'s caret inside the composition.
- When the field ends a composition itself (`ime_cancel`) the `<input>` loses the focus and gets it back at once, which
  ends the browser's composition; what it still sends about it is dropped. On a touch device the value is reset instead
  (a phone keeps its keyboard only for a focus inside a tap).
- A touch device's keyboard in a password field (IME off): what it composes is not shown, and typed when it ends, as
  before the IME existed. Paste is the page's paste event, never the `<input>`'s; a cut, an undo or a redo of the
  `<input>` itself does nothing. A phone keyboard's replacement (autocorrect, a suggestion) and a yank (Ctrl+Y on macOS)
  type their text: the `<input>` holds none of the field's, so nothing is replaced. A transpose (Ctrl+T) does nothing.
- When the page loses the focus the keys held then are forgotten: their release is the game's, unless the input method
  takes it as any other (a `keyCode` 229, or a key while a composition is open and the IME is on).
- The page (`platforms/web/shell.html`) gives the canvas the focus on a click unless the `<input>` has it.

To check it by hand on Windows 10 or 11 (Settings > Time & language > Language & region: add Japanese, Chinese
(Simplified) and Korean; Win+Space switches), in a game with a `TextField`:

- **Microsoft IME, Japanese** (hiragana mode): type `nihongo`, the kana show in the field with the caret at their end and
  no IME window of their own; Space converts (日本語, the converted clause selected) and Space again opens the candidate
  list under the caret; `kyouhaiitenki` then Space, Left/Right move between clauses; Enter types the text once and does not
  submit the field, a second Enter submits. Escape, or Backspace down to nothing, types nothing.
- **Microsoft Pinyin**: `zhongwen`, a digit or Space picks a candidate (typed once); Shift switches to English and back
  without the game keeping Shift held; full-width punctuation (。) types once.
- **Microsoft IME, Korean** (2-set): `gksrmf` composes 한 then 글, each syllable typed when the next begins; Space after it
  types one space.
- Emoji and CJK Extension B: the emoji panel (Win+.) and a rare kanji such as 𠮟 (U+20B9F, among the candidates of
  `shikaru`) type one character each.
- Mid-composition: click inside the field, and click into another field: what was built is typed once into the first
  field and nothing more of it appears anywhere; Alt+Tab away and back.
- A password field: the IME stays off (letters type as letters).
- No field focused, IME on: WASD and Space play the game and no composition appears.

On Android:

- The engine's Java class `factoria.engine.Ime` (part of every project `factoria export` writes) adds a 1x1 view that draws
  nothing. While a `TextField` has the focus that view is a text editor and the keyboard composes into its input
  connection; with no field focused, or a password field, it is none, so the keyboard sends keys, as without the IME.
- Keys still come from the activity's input queue: a hardware keyboard, and the keys a keyboard sends as key events
  (Backspace on an empty composition, Enter, arrows, digits on some keyboards), reach the field and the game as before,
  in the order they came with what the keyboard composes and commits (a word committed and then a digit sent as a key
  types `word1`).
- What the keyboard asks of the connection turns into the engine's events: the pre-edit string (`setComposingText`) is the
  composition, its highlighted clause the selection; `commitText` types its text once (a line break in it is Enter, a tab
  Tab); `finishComposingText` types the pre-edit string; `deleteSurroundingText` is presses of Backspace (before the
  caret) and Delete (after it), at most 64 each way; the keyboard's action key is Enter (the field decides what it does:
  `ui.submit`). A frame holds either text and composition changes or one press of an editing key, never both: three
  deletes are three frames of Backspace, and a key press that comes after text or a composition update waits for the
  next frame, as does text that comes after a key press (a commit "a\t" is `a` in one frame and Tab in the next). The
  Back button is delivered at once, even when a burst of input has filled the queue.
- The connection holds only the pre-edit string, never what the field already has: a keyboard cannot read back typed text,
  so it cannot recompose a word already typed, and its suggestions start fresh at the caret.
- When the field ends a composition itself (a tap in the field, the focus moving to another field: `ime_cancel`) the
  input restarts with a new connection, and nothing the old one still sends is used. When the app goes to the background
  or another window takes the focus the keyboard decides, as in an `EditText`: Gboard and most keyboards finish the
  composition, which types what was built once; a connection that closes with its composition still open drops it, and
  nothing is typed.
- If the class cannot be loaded (a project with its own manifest and `android:hasCode="false"`) or a call into it fails,
  the IME stays off for the rest of the run, with one log line: the keyboard sends keys, nothing typed is lost.
- The class sets the window's soft input mode to "state unchanged" (so a window that gets the focus back does not open
  the keyboard by itself) and keeps the manifest's `adjust` bits; the manifest's `state` bits (`stateHidden`,
  `stateAlwaysVisible`) are replaced by it. The engine shows and hides the keyboard when a field asks.
- Not attached inside the editor (the editor does not run on Android).

To check it by hand on a phone (Settings > System > Languages & input), in a game with a `TextField`:

- **Gboard, Japanese** (12-key or QWERTY kana): `nihongo` shows にほんご in the field, underlined; a candidate types 日本語
  once; the keyboard's Enter while composing confirms and does not submit, a second Enter submits.
- **Gboard, Chinese (Pinyin)**: `zhongwen`, a candidate types 中文 once; a full-width punctuation mark types once.
- **Gboard, English with suggestions**: a word composes underlined, a suggestion or Space types it once; swipe typing types
  one word per swipe; Backspace removes one character per press, and deletes into the text already typed.
- **Samsung Keyboard** (Korean and English): `gksrmf` on 2-set builds 한글, a syllable at a time; predictive words type once.
- **Cancel by tap**: mid-composition tap inside the field, then tap into another field: what was built is typed once into
  the first field and nothing more of it appears anywhere.
- **A password field**: no composition appears and letters type as letters (keys); moving the focus between a normal
  field and a password field keeps the keyboard up.
- **Hardware keyboard** (Bluetooth or a Chromebook): letters, Backspace, Enter and arrows work in the field; with no field
  focused WASD plays the game.
- **Background**: compose, press Home, come back: what was built is typed once at most (Gboard commits it), never twice,
  and the next composition starts normally.

## Limits

- Outline fonts only: no colour emoji, no bitmap-only fonts, no SDF/MSDF atlases; a variable font draws its default
  instance.
- Horizontal text only: no vertical writing (tategaki) and no text on a path.
- One font size and one font per Text. Colours, bold and icons can change inside a line (`markup`, above); the font size, the
  font cannot (italic: `[i]`, above).
- The glyph size is capped between 4 and 400 pixels.
- All glyphs of all fonts share one atlas (an 8-bit page). It starts at 1024 x 1024 and grows to 2048 and then 4096 when a
  glyph does not fit; at 4096 it clears. Every growth or clear is a log line ("glyph atlas is full ... growing it" / "...
  clearing it"), and every `Text` lays out again on its next draw. A frame that meets one is gathered again, so no text
  of that frame is drawn blank or with the glyphs of another text. What stays in the atlas is every glyph of every size
  drawn since the last clear: a screen with many scripts at many sizes at once (more than a 4096 page holds, in the order
  of a thousand large glyphs) clears every frame, which is slow: use fewer sizes. `RenderStats` (`glyphAtlasSize`,
  `glyphAtlasResets`) shows the page.
