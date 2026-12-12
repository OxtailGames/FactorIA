# Localization: one game, several languages

A localized game keeps its text in string tables, one file per language, and shows the table of the player's language.
Text and widgets name their string with a `key`; scripts ask for the rest with `i18n.t(key, args)`. A game that does not
declare languages is not localized: nothing here changes how it works.

FactorIA's own tests run the menu kit of [MENUS.md](MENUS.md) in English and Spanish (`tests/i18n.test.js` there switches
the language at run time and checks every Text and widget).

## 1. Declare the languages

`factoria.json`:

```json
"localization": {
  "defaultLanguage": "en",
  "languages": ["en", "es", "pt-BR", "zh-Hans"],
  "fallbackFonts": ["assets/fonts/NotoSans-Regular.ttf"],
  "languageFonts": { "zh-Hans": ["assets/fonts/NotoSansSC-Regular.ttf"] }
}
```

- `languages`: BCP 47 tags written the canonical way (`en`, `pt-BR`, `zh-Hans`: language in lower case, script
  capitalized, region in upper case). Each one needs `locales/<tag>.json`. One language is allowed.
- `defaultLanguage`: one of `languages` (default: the first). It is the language of the text written in scenes, and the
  last place a missing string is looked for.
- `fallbackFonts`, `languageFonts`: project-relative `.ttf` / `.otf` files for glyphs the Text's font lacks (CJK, Arabic,
  ...). `languageFonts[tag]` (the tag must be in `languages`) is tried before `fallbackFonts` when the game runs in that
  language. The engine gives the renderer the list of the current language when the game starts and at every switch
  (section 6; the font chain itself is in [TEXT.md](TEXT.md)).

A mistake is an error with the JSON pointer and the fix (`factoria validate` lists all of them; "did you mean" for a
tag written `pt_br` or a default language that is not in the list). No `"localization"` section = localization off.
Changing the section needs a restart; editing `locales/*.json` does not (hot reload).

## 2. String tables

`locales/<tag>.json`, UTF-8, read through `fa::fs` (so it works packed in an exported game):

```json
{
  "$name": "Español",
  "menu": { "play": "Jugar", "options": "Opciones" },
  "greeting": "¡Hola, {name}!",
  "coins": { "one": "{count} moneda", "other": "{count} monedas" }
}
```

- Nested objects are dotted keys: `menu.play`. Values are strings; any other value is an error that names the file and
  the JSON pointer.
- Keys that start with `$` are metadata. `$name` is the language's own name (`i18n.name(tag)`, for a language menu).
- A **plural entry** is an object whose keys are all of `zero`, `one`, `two`, `few`, `many`, `other` and that has
  `other`. `t("coins", { count: 1 })` picks the form of `count` with the CLDR rules of the table's language (written for
  en, es, pt, fr, de, it, nl, ru, uk, pl, cs, ar, he, ja, zh, ko, tr; others follow English; vi, th, id, ms have one
  form). A number with decimals counts as having them. Without a numeric `count` the `other` form is used and a
  warning says so. An ordinary group whose keys happen to be category names needs a different key name.
- A string can have a **gender** (`{"text": "Ligera", "gender": "f"}`, `f`, `m` or `n`) and a **select entry** (an
  object whose keys are all of `f`, `m`, `n`, `other`, with `other`) picks its form by `args.gender`: section 5c.
- `{name}` is replaced by `args.name` (strings as they are, numbers without a trailing `.0`, `null` as empty). `{{` and
  `}}` are literal braces. A placeholder without an argument stays as written and the log says which. `{v:number:1}` and `{t:duration}` write
  numbers and times for the language (section 5b).

**Lookup.** The current language's table, then its base language's (`pt` for `pt-BR`, when the game has it), then
`defaultLanguage`'s. A key that no table has makes `t()` return the key itself and warn once in the log (category
`i18n`): the screen shows where a string is missing. A language whose file is missing or broken starts with a warning and
answers from the fallbacks. The command `i18n.state` (`fa.call("i18n.state")`, `factoria call i18n.state`) lists, per
language, the keys of the default table it lacks.

## 3. Which language the game starts in

1. `EngineConfig::language` (for programs that embed the engine) or the environment variable `FA_LANGUAGE` (e.g.
   `FA_LANGUAGE=es factoria run`). The config wins. A value that is not one of the game's languages is ignored, with a
   reason in the log and in `engine.info` `startupProblems`.
2. A **headless** run (`factoria run --headless`, `factoria test`, the MCP server) starts in `defaultLanguage`, so that
   results do not depend on the machine. Every test file starts there again.
3. A game with its **own window** (`factoria run` without `--headless`, an exported player) starts in the best match of the player's system
   languages (Windows: `GetUserPreferredUILanguages`; macOS and iOS: `NSLocale`; Android: `Locale.getDefault()`; Linux:
   `LANGUAGE`, `LC_ALL`, `LC_MESSAGES`, `LANG`), else `defaultLanguage`. Matching goes through the system languages in
   order: the same tag, then the same language and script (`zh-CN` is `zh-Hans`, `zh-TW` is `zh-Hant`), then the base
   language, then another variant of it that does not clash (`pt-PT` gets `pt-BR`).
4. The **editor** always runs in `defaultLanguage` and ignores `FA_LANGUAGE`: the scenes it saves hold that language's text.

The language is not saved between runs. A game that lets the player choose keeps the choice with `storage` and calls
`i18n.setLanguage` at start (`scripts/settings.js` in [MENUS.md](MENUS.md) does).

## 4. Text and widgets: the `key` field

`Text`, `Button`, `Toggle`, `Slider`, `TextField` and `TouchButton` have `key`. With a key, the engine writes the
translation into `Text.text`, `Button.text`, `Toggle.label`, `Slider.label`, `TextField.placeholder` or
`TouchButton.text`:

```json
{ "id": "play", "components": { "Button": { "text": "Play", "key": "menu.play" } } }
```

- It runs when a scene loads, when a script spawns an entity, at the end of every frame, and at once when the
  language changes. It writes only when the string differs.
- **The field is overwritten while `key` is set**: a script that assigns `text` sees it replaced in the same frame.
  For text with values (`Score: 12`), keep the key and set `keyArgs` (below); for text a script builds in some other way,
  leave `key` empty and write `i18n.t(...)` yourself, again on `i18n.on("change", ...)`.
- A key that no table has keeps the component's own text (write the default language's text there) and warns once. A
  game without a `"localization"` section does the same for every key.
- Saving a scene of a running game in another language would save the translations: edit and save scenes in the
  default language.

### Values in the text: `keyArgs`

A `Slider` also has `formatKey`: the key's translation is the pattern of its value column (`"slider.percent": "{percent} %"`),
written into `Slider.format`. Keep `{v}`, `{v:N}` and `{percent}` in the translation; the slider fills them in.

`Text`, `Button`, `Toggle`, `Slider`, `TextField` and `TouchButton` also have `keyArgs`, an object of name -> string or
number: the values of the key's `{placeholders}` (and `count`, which picks the form of a plural entry). The engine passes
it to `i18n.t` whenever it localizes the text, so a script sets it once and a language switch keeps it:

```json
{ "id": "score", "components": { "Text": { "text": "Score: 0", "key": "hud.score", "keyArgs": { "score": 0 } } } }
```
```js
world.find("score").get("Text").keyArgs = { score: 12 };   // "Score: 12" / "Puntos: 12" after setLanguage("es")
```

- Change `keyArgs` as a whole (assign a new object, or `entity.set("Text", { keyArgs: { score } })`); the text is
  formatted again at the end of that frame. Nothing is written when the result is the same as the text.
- The values are shown as `i18n.t` shows them (numbers without a trailing `.0`). A number or a time that must follow the
  player's language is written with a format in the key (`{score:number}`, `{time:duration}`, section 5b) and passed as
  a number.
- `factoria validate` checks the placeholders of a key against the entity's `keyArgs` (every language's text counts): a
  warning names the placeholder that has no arg, and another an arg that no translation uses ("did you mean" when it is
  close to a placeholder). A script that sets `keyArgs` later should still write starting values in the scene.

### Store catalog texts

The achievements and products of `factoria.json` `"platform"` (docs/PLATFORM.md) take their texts from the same tables:
`nameKey`, `descriptionKey` (achievements) and `titleKey`, `descriptionKey` (products) name a key instead of writing the
text, and `platform.achievements.list()` and `platform.purchases.products()` answer in the current language. The stores'
own screens are translated in each store's console (see PLATFORM.md, "Translated texts").

## 5. Scripts: the `i18n` object

```js
import { i18n, storage } from "factoria";

i18n.t("menu.play");                    // "Jugar"
i18n.t("greeting", { name: "Ana" });    // "¡Hola, Ana!"
i18n.t("coins", { count: 3 });          // "3 monedas"
i18n.has("menu.play");                  // true: a real string, not the key returned for a missing one
i18n.language; i18n.languages;          // "es"; ["en", "es", "pt-BR", "zh-Hans"]
i18n.defaultLanguage; i18n.systemLanguages;   // "en"; the player's languages (empty without a window)
i18n.name("es");                        // "Español"
i18n.gender("ship.light");              // "f": the gender of a string (section 5c)
i18n.setLanguage("es");                 // everything with a key changes now
const off = i18n.on("change", ({ language, previous }) => { /* write your own texts again */ });
```

- `setLanguage` accepts the tag as in `factoria.json` or close to it (`"pt_br"`, `"es-MX"` -> `"es"`); an unknown language
  throws with a "did you mean" and the game's languages. It is also the `i18n.set_language` command.
- `on("change", fn)` runs after every switch, with the frame; the returned function stops listening and listeners end
  with the scene, like `ui.on`: register in `onStart`. The game event `"i18n.change"` carries the same data.
- `t` never throws for a missing key. `t(5)` or `t("x", 3)` throws (a key is a string, `args` an object).
- Save the player's choice: `storage.set("language", i18n.language)` when it changes, and at start
  `i18n.setLanguage(storage.get("language", i18n.language))`.
- A script that starts when a panel first opens (an inactive entity's script) reads the language of that moment.

## 5b. Numbers and times

A number that goes into a text must follow the player's language: `1,234.5` in English, `1234,5` in Spanish. Put the
format after the name in the placeholder, or call the functions from a script:

```json
"hud": { "distance": "{d:number:1} m", "best": "Best: {t:duration}" }
```
```js
i18n.t("hud.distance", { d: 1234.5 });   // "1,234.5 m" (en)   "1234,5 m" (es)   "1.234,5 m" (de)
i18n.t("hud.best", { t: 83.4 });         // "Best: 1:23.4"     "Mejor: 1:23,4"
i18n.number(1234.5);                     // the same without a key
i18n.number(2, { decimals: 2 });         // "2.00" / "2,00"
i18n.duration(83.4, { decimals: 0 });    // "1:23"
```

- `{name:number}` keeps the digits the number has, `{name:number:N}` writes exactly N decimals (0 to 9, rounded like
  JavaScript's `toFixed`: 0.25 with one decimal is 0.3). `{name:duration}` writes seconds as a time with one decimal, `{name:duration:N}` with N (0 to 3). The
  argument must be a number; a string, an unknown format (`{v:money}`) or a bad count shows the value as it is and logs
  one warning that says what to write. `keyArgs` take numbers for these.
- **Time format.** Minutes and seconds, `m:ss.d`: `83.4` is `1:23.4`, `5` is `0:05.0`; from one hour `h:mm:ss.d`
  (`1:02:03.4`). The value is rounded as a whole (59.96 is `1:00.0`, never `0:60.0`), a negative time has a `-`. The
  colon is the same in every language; the decimal separator and the digits are the language's. It is a stopwatch
  format, for results and leaderboards; a sentence like "1 minute 23 seconds" is a string in your table.
- **Which language.** The text of a key uses the language of the table it came from, so a text translated into Spanish
  shows `1234,5` and one that fell back to English shows `1,234.5`; `i18n.number` and `i18n.duration` use the current
  language. A game without localization is English.

The table is in the engine (`fa/core/number_format.h`, no ICU):

| Language | Group | Decimal | Digits | Example for 12345.5 |
|---|---|---|---|---|
| en, ja, zh, ko, he | `,` | `.` | 0-9 | 12,345.5 |
| es (Spain, South America) | `.` from 5 digits | `,` | 0-9 | 12.345,5 (1234,5) |
| es-MX, es-US, es-419 and other Central American regions | `,` | `.` | 0-9 | 12,345.5 |
| pt (pt-BR) | `.` | `,` | 0-9 | 12.345,5 |
| pt-PT | no-break space, from 5 digits | `,` | 0-9 | 12 345,5 (1234,5) |
| de, nl, tr, id, da, el | `.` | `,` | 0-9 | 12.345,5 |
| de-CH | `’` | `.` | 0-9 | 12’345.5 |
| it | `.` from 5 digits | `,` | 0-9 | 12.345,5 (1234,5) |
| fr | narrow no-break space (U+202F) | `,` | 0-9 | 12 345,5 |
| ru, uk, cs, sk, sv, nb/no, fi | no-break space (U+00A0) | `,` | 0-9 | 12 345,5 |
| pl, bg | no-break space from 5 digits | `,` | 0-9 | 12 345,5 (1234,5) |
| ar | `٬` | `٫` | Arabic-Indic ٠-٩ | ١٢٬٣٤٥٫٥ |
| fa | `٬` | `٫` | Persian ۰-۹ | ۱۲٬۳۴۵٫۵ |

**Any other language** (hi, th, vi, ...) is written like English (`1,234.5`, ASCII digits), the log says nothing: add
a language to `style_for` in `engine/core/src/number_format.cpp` (and a test) when a game needs one. Regions
only matter where the table lists them. Check the font of a language with its own digits (DejaVu Sans, the built-in
font, has the Arabic-Indic and Persian ones).

## 5c. Gender and agreement

Spanish, French, German, Russian and many other languages change the article and the adjective with the gender of the
noun. A sentence built from a name that comes from another table ("the {name} is ready" with a ship called Ligera or
Esquife) needs that gender. Give the name a gender and write the sentence as a **select entry**:

```json
{
  "ship": { "light": { "text": "Ligera", "gender": "f" }, "skiff": { "text": "Esquife", "gender": "m" } },
  "ship_the": { "f": "la {name}", "m": "el {name}", "other": "{name}" },
  "ship_ready": { "f": "{name} está lista", "m": "{name} está listo", "other": "{name} está listo" }
}
```

```js
const noun = "ship.light";
i18n.t("ship_the", { name: i18n.t(noun), gender: i18n.gender(noun) });   // "la Ligera"
i18n.t("ship_ready", { name: i18n.t("ship.skiff"), gender: i18n.gender("ship.skiff") });   // "Esquife está listo"
```

- A **gendered string** is an object with exactly the keys `text` and `gender` (`"f"` feminine, `"m"` masculine, `"n"`
  neuter, as in German or Russian). `i18n.t` returns its `text` like any string; `i18n.gender(key)` returns the gender
  of the first table of the fallback chain that has the key, `""` when it has none. Any other gender is an error with
  the JSON pointer. A group whose only keys are `text` and `gender` needs other key names.
- A **select entry** is an object whose keys are all of `f`, `m`, `n`, `other`; `other` is required and is what a name
  without a known gender (or a gender without a form) shows. `i18n.t` picks the form by `args.gender`; without a string
  `gender` argument it uses `other` and warns once. A select entry may use `{placeholders}` like any string; it is
  not also a plural entry (phrase the count and the gender in separate strings).
- English has no gender, so its table writes plain strings and a select entry with only `other` (`"ship_the": {"other":
  "the {name}"}`). Such an object is read as a plural entry whose only form is `other`; it works the same, and
  `factoria validate` accepts it next to the translations' select entries.
- `factoria validate` warns when a language with grammatical gender (es, fr, pt, it, ca, ar, he and others: `f`, `m`;
  de, ru, pl, cs, uk and others also `n`) has a select entry without a form it uses, and when a name that has a gender in
  the default language has none in such a language. `i18n.export` writes one row per form (`ship_the#f`, `ship_the#m`,
  `ship_the#other`) and a row `ship.light#gender` (cells `f`, `m` or `n`) for each string that has a gender in some
  language; `i18n.import` reads them back (section 8).
- **Case.** The tables do not model grammatical case (German "der/dem/den", Russian and Polish declension). Phrase
  the sentence so the noun stays in the form the table gives it: "Edificio: {name}" instead of "al {name}", a
  label and a colon instead of a preposition, or write a whole sentence per name when the language needs the case. The
  gender forms cover articles and adjectives that agree with a noun in its base form, which is most of what a game says.

## 6. Fonts, right-to-left languages and text size

[TEXT.md](TEXT.md) describes how text is drawn; what a localized game has to do about it:

- **Korean line breaks.** A wrapped Korean Text ends its lines at spaces and keeps each word whole with no setting
  (`Text.wordBreak` `auto`, TEXT.md, "Line breaking"). A reveal letter by letter is `Text.visibleCharacters` (TEXT.md,
  "Typewriter reveal"): the box has the size of the whole translation from the first character, so no script has to wrap
  or pad a line by hand.
- **Fonts per language.** DejaVu Sans, the built-in font, has Latin, Greek, Cyrillic, Hebrew and Arabic letters (the small web player of a playable ad has a Latin-only copy:
  a playable ad in Greek, Cyrillic, Hebrew or Arabic ships a font for them); nothing
  else is built in. For Japanese, Korean, Chinese, Thai or an Indic script, ship a `.ttf` (Noto Sans has one per script)
  and list it in `factoria.json`: `languageFonts` for a font only that language needs, `fallbackFonts` for one every
  language needs (for example the font that draws the `$name` of every language in a language menu). A font is only
  read when some text needs it, and the list follows `i18n.setLanguage` at once, for the text already on screen too.
  A CJK font is 10-17 MB: `assets.subset_font` cuts it to the characters of `locales/` plus Latin and punctuation (a
  few hundred KB) and pins a variable font to one weight; see [TEXT.md](TEXT.md). It keeps the characters as written in the
  tables: for Thai, Khmer or Lao also list in `keep` the letters a composed vowel splits into (the glyph check asks for them,
  section 7).
  `factoria validate` fails when a table string has a character no font of its chain has (section 7).
- **Right-to-left text.** Arabic and Hebrew are ordered with the Unicode bidirectional algorithm and joined by the
  shaper, with nothing to configure. The layout around the text is yours, and it follows the language when you ask:
  - `i18n.direction` is `"rtl"` or `"ltr"` for the current language (Arabic, Hebrew, Persian, Urdu and the other
    right-to-left languages are `"rtl"`; a game without localization is `"ltr"`).
  - `Text.align` takes `"start"` and `"end"` next to `"left"`, `"center"` and `"right"`: start is the left edge in a
    left-to-right language and the right edge in a right-to-left one, end the other. `"left"` and `"right"` stay
    explicit (`"left"` is always the left edge), so a game written before keeps its look. Use `start` for a label or
    a wrapped paragraph that must sit against the side where its language begins.
  - `Panel.direction` is `"ltr"` (default), `"rtl"` or `"auto"` (`rtl` in a right-to-left language). In an `rtl`
    panel a row runs right to left (the first child is at the right edge), a grid fills its columns from the right,
    and the panel's `align` and `justify` values `start` and `end` mean the right and the left edge. A column keeps its
    order from top to bottom. One scene therefore serves both directions: `"direction": "auto"` on the panels,
    `"align": "start"` on the columns and the wrapped Texts.
  - `Text.direction` is `"auto"` (default), `"ltr"` or `"rtl"`: the base direction of the paragraphs. `auto` is the
    direction of the first strong character, except that a Text with a localization key (`Text.key`, and the label of a
    Button, Toggle, Slider or TextField with a `key`) takes the language's direction. So a Hebrew line such as
    `Tab או הכפתורים העליונים` or `[F] פתיחה` starts with Latin letters but is a right-to-left paragraph when it comes from a
    key, without a U+200F mark in the translation. A Text whose `text` a script sets (no key) gets the same with
    `direction = i18n.direction`; `"rtl"` also makes `align: "start"` the right edge. `Text.visibleCharacters` still
    reveals in text order, from the first character.
  - **Mirrored screens** (`ui.mirrorRtl`). In a right-to-left language the screen-space UI is mirrored by the engine, so
    one scene serves both directions: the `anchor.x`, `pivot.x` and `Transform.position.x` of every widget (Panel,
    Button, Toggle, Slider, TextField, ScrollList, Chart, ...) flip, so a Panel anchored to the left sits against the right
    edge at the same distance; a Toggle's box is at the right of its label; a Slider runs from right (min) to left (max)
    in the drawing, a click and the Left and Right keys (Left raises the value); a Button's icon changes side.
    The Text, Sprite and Shape2D below a widget (children of a Panel, a Button's icon) are mirrored with it, a line goes
    between the mirrored end points. `Panel.layout` still lays out the rectangles on screen, so a `direction: "auto"` row
    keeps its first child at the right edge. `ui.rectOf`, `ui.state`, clicks, focus and `entity.bounds` report the mirrored
    places. What is not mirrored: world-space Text and entities, and a screen-space Text, Sprite or Shape2D with no widget
    above it (give it `anchor`, `pivot` and `align: "start"` by hand, as before).
  - A `CameraView` takes its place like any widget (its rectangle flips) but never mirrors its picture: the camera is drawn as it sees, and `u`, `v`, `dx` and `dy` of `ui.viewPointer` count from the picture's own top-left corner and the screen's own directions. A widget that must not mirror at all, not even its place (a map, a minimap, a joystick, a clock face), has `mirror: false`
    (`UiBox.mirror`, on every widget); its children stay with it. The option is on by default; `ui.mirrorRtl`
    (`"ui": { "mirrorRtl": false }` in factoria.json, `ui.mirrorRtl = false` in a script, the `ui.set_mirror_rtl` command)
    turns the mirroring off for a game that places its UI by hand. It does nothing in a left-to-right language. The text
    inside a widget is not reordered by it: a label is laid out by its direction as above.

  The menus fixture (`tools/cli/tests/fixtures/menus`, [MENUS.md](MENUS.md)) is mirrored this way: its options panel has
  `direction: "auto"` and `align: "start"`, and `locales/ar.json` is its Arabic table. Check a layout with
  `game.screenshot` after `FA_LANGUAGE=ar factoria run`.
- **Text size.** `ui.textScale` (0.5 to 3) makes every text bigger for players who ask: translations are longer than
  English, so give buttons, toggles and sliders `"autoSize": true`: they stay at their design size and grow to their
  label at the current language and text size (docs/TEXT.md, "Text size"). `ui.scale` makes the whole interface bigger
  or smaller (docs/TEXT.md, "Interface size"); `ui.check_layout` checks each size you offer.

## 7. Checks: `factoria validate`

`factoria validate` (and `project.validate`) reads the section, every table, every `key` of every scene and prefab, and
the fonts. A line names the file, the JSON pointer inside it, what is wrong and how to fix it, with "did you mean" for
a key that is one letter off. Errors fail the validation; warnings do not.

| Finding | Level |
|---|---|
| A mistake in the `localization` section (a bad tag, a default language that is not in `languages`, a font for a language the game lacks) | error |
| `locales/<tag>.json` missing, not JSON, or a value that is not a string (file and pointer) | error |
| The default language has keys another language lacks: one line per language with the count and the first names | warning |
| A key a table has and the default table lacks (a typo or a removed string), with the closest key | warning |
| `{placeholders}` that differ from the default language's text, a key that is plain text in one table and plural in the other, or has gender forms in the default language and none here | warning |
| A select entry without a gender form the language uses (`m` in Spanish: the line says those names show `other`), or a name with a gender in the default language and none in a language with grammatical gender | warning |
| A plural entry without a form the language uses (`few` and `many` in Russian: the line says which counts show `other` instead), or with a form no count picks (`zero` in Japanese) | warning |
| A `key` of a Text or widget that the default table lacks (the game would show the scene's text and log a warning) | error |
| A `nameKey`, `descriptionKey` or `titleKey` of the platform catalog that the default table lacks (file `factoria.json`, pointer, closest key) | error |
| A `key` of a plural entry or of a text with `{placeholders}`: a component has no count or arguments | warning |
| `factoria.json` without a section but with `key` fields in scenes, or a `locales/` folder | warning |
| A character that no font of the chain has a glyph for | error |
| A font in `fallbackFonts`, `languageFonts` or a Text's `font` that is missing or is not a font file | error |

**Glyph check.** For every string, `factoria validate` asks the fonts the game would use, with `fa::FontCoverage`, and
does not need a window or a GPU. The chain it tries:

- A table string: the `font` of each Text or widget that shows its `key` (the built-in font when none does), then
  `languageFonts[language]` and `fallbackFonts` of the language of the table.
- A text written in a scene or prefab (no `key`): the component's `font`, then the fonts of the default language; in a
  game without a `localization` section, the component's `font` alone.
- The `$name` of a language, which a language menu draws whatever language the game runs in: an error when the
  language itself cannot draw it, a warning when only some other language of the game cannot.

Thai SARA AM (U+0E33) and Lao AM (U+0EB3) are checked as the parts HarfBuzz always decomposes them into (U+0E4D U+0E32,
U+0ECD U+0EB2): a font that has the composed character but not the nikhahit would silently drop it. Thai, Khmer, Lao and
Burmese have no spaces between words and the engine has no dictionary: mark the places where a line may break with U+200B
ZERO WIDTH SPACE in the translation (it takes no width and draws nothing).

The error names the first characters (`U+65E5 '日'`), the text, the file, the pointer or the table key, the fonts that were
tried, and the fix: change the text, or list a font that has them in `localization.languageFonts."<tag>"` or
`localization.fallbackFonts`, with the Noto Sans font for the script to download (SIL Open Font License). A font that
cannot be read is reported once, at the place that names it, and the strings that depend on it are not blamed. A file
with more than 25 such texts lists 25 and sums up the rest with every missing character.

An AI that adds a language: add the tag to `languages`, create `locales/<tag>.json` with the same keys (or export the
spreadsheet below), list a font if the script needs one, and run `factoria validate` until it is clean.

### Dialogue keys

A dialogue file (`*.dialogue`, [DIALOGUE.md](DIALOGUE.md)) is translated through these same tables. The text written in the
file is the default language's text; the translation of a line is the key `dialogue.<file name>.<line id>` (the file name
without folders and without `.dialogue`, the id written as `#id:...` in the file), so `locales/es.json` holds
`{"dialogue": {"elder": {"a1f3c9": "Bienvenido."}}}` for `assets/dialogue/elder.dialogue`; the reason of a disabled choice is
`<id>_why`. `dialogue.fix_ids` writes the ids. `dialogue.check` and `factoria validate` warn about an id that a language
(other than the default) has no key for (`missing-translation`) and about a key whose line no longer exists
(`unused-translation`); lines with no written id are not compared. The scene `key` checks above do not apply to these keys.

## 8. Translators: spreadsheet and XLIFF

A translator needs neither the repository nor JSON. `i18n.export` writes what they read, `i18n.import` puts what they
send back into `locales/`.

```
factoria call i18n.export '{"format": "csv"}'                      # build/translations/translations.csv
factoria call i18n.export '{"format": "xliff", "languages": ["ja"]}'  # build/translations/translations.ja.xlf
factoria call i18n.import '{"file": "build/translations/translations.csv", "dryRun": true}'
factoria call i18n.import '{"file": "build/translations/translations.csv"}'
```

**Rows.** One row per string, with the default language's text next to the text to translate. A nested key is written
dotted (`menu.play`), a plural entry is **one row per form**, the category after a `#`: `coins#one`, `coins#other`
(Russian gets `few` and `many` too; the forms a language needs are the CLDR categories of section 2). A select entry
(section 5c) is one row per form too (`ship_the#f`, `ship_the#m`, `ship_the#other`) and a string with a gender in any
language gets a row `ship.light#gender` whose cell is `f`, `m` or `n`; to give a string a gender in a language that has
none yet, write that row (`i18n.import` turns the string into `{"text", "gender"}`). The row `$name`
is the language's own name. A placeholder (`{name}`, `{count}`) must stay in the translation exactly as in the source;
XLIFF files carry a note that says so.

**CSV** (`format: "csv"`, one file for every language): UTF-8 with a byte order mark, so Excel opens it with the accents
right; columns `key`, the default language, then one column per language to translate; fields with a comma, a quote or a
line break are quoted as in RFC 4180.

- Excel: open the file (Data > From Text/CSV, UTF-8), and **save as "CSV UTF-8"**, not plain "CSV", which uses the
  Windows code page and breaks the accents. If Excel is set to a language that writes decimals with a comma (Spanish,
  German, French...), it splits columns on `;`: export with `"delimiter": ";"`. Import reads commas, semicolons and tabs
  and finds out which one the file uses.
- LibreOffice Calc: open the file and choose UTF-8 and the separator in the import dialog; save as CSV with the same options.
- Google Sheets: File > Import > Upload, "Detect automatically"; File > Download > CSV.

**XLIFF 1.2** (`format: "xliff"`, one `translations.<tag>.xlf` per language): `source` is the default language's text,
`target` the translation (empty, `state="needs-translation"`, when there is none), and `id` and `resname` are the key.
Poedit, OmegaT and memoQ open XLIFF 1.2 files; any tool that reads the format works. Export once per language you send
to a different translator.

**Import.** `i18n.import {file, languages?, dryRun?}` takes a `.csv` or `.xlf` and updates `locales/<tag>.json` of every
language in the file (or only `languages`):

- Existing keys change in place: nested groups stay nested, flat `"menu.play"` keys stay flat, the order of the file is
  kept, the file is written with 2-space indentation. A key the table lacks is added (nested by its dots when the
  file is nested). A plural entry the table lacks needs its `other` row.
- **An empty cell never deletes a translation**; it is counted as `skippedEmpty`.
- The default language's own column is the source and is skipped. A column that is not a language of the game is an error
  with "did you mean" (`esp` -> `es`); nothing is written then, for any language.
- A warning (the row is reported and skipped, except placeholders, which are imported with the warning): a key the
  default language lacks (with the closest key), a `{placeholder}` that differs from the default text, a plural row on a
  plain string or the other way round.
- The result is `{file, format, dryRun, languages: {<tag>: {file, updated, added, unchanged, skippedEmpty, written,
  warnings}}}`. With `dryRun` nothing is written. A table is never written if the result would not load.

After an import, run `factoria validate`: it lists what is still missing, and the glyphs the new texts need.

**Does it fit? `ui.check_layout`.** `validate` cannot know whether a translation fits its widget: that depends on the
layout, the font and the text size. Run `factoria call ui.check_layout` (or the MCP tool) after you add a language or
change a menu. For every scene with UI it loads the scene in every language of the game at text scale 1 and 2, plus a
pseudo-localized pass (the default language with every string lengthened by at least 40 %: `Play` becomes `[Plaay]`)
that shows where a longer language would break, and lists every text that
overflows its box (the test of `ui.overflowed`, so `autoSize`, `autoShrink` and `maxTextScale` count), overlaps another
text or widget, or leaves the screen. Each problem comes once, with the scene, the entity id and path, the `key`, the
rectangle and every language and scale where it happens, so the fix goes to the widget: `autoSize`, `autoShrink` with
`minFontSize`, `maxWidth`, a bigger box or a shorter string. Narrow it with `scenes`, `languages` and `textScales`
(`{"languages":["de"],"textScales":[1,1.5,2],"pseudo":false}`); `uiScales` (default: the interface scale now in use) adds the
interface sizes (`ui.scale`) the game offers, crossed with the languages and text scales: `{"uiScales":[1,1.25,1.5]}`. A widget in a `ScrollList` is checked on the part the list shows (a row half scrolled out is judged by its visible half; a row
fully outside is skipped). It checks what is active when the scene has settled: a panel a script opens later (options, shop)
is not seen unless you open it with `steps`, a list per scene run before the checks
(`{"steps":{"scenes/menu.scene.json":[{"click":"options_button"},{"frames":10}]}}`; a step is `click` a widget by name or id,
`key`, `action` or `frames`; the state the steps reach stays for every language and scale of that scene), and a text a script
writes without a `key` is only checked at each text scale (in the state the steps reach). It reloads scenes and restores the language and text size afterwards, so run
it on a fresh game, not in the middle of a play session.

In a test, `game.checkLayout()` (docs/scripting/SCRIPTING_TESTS_TOOLS.md, "Layout of what is open") runs the same check with `current: true`: no scene is loaded, so it
measures the running scene with the panels the test has opened, and the game state is kept (`scenes` and `steps` do not apply).

## 9. Commands

- `i18n.state` (read-only): `{enabled, default, current, languages: [{code, name, file, loaded, keys, missing,
  missingKeys}], systemLanguages}`. `missing` counts the default table's keys that the language lacks; `missingKeys`
  lists up to 20.
- `i18n.set_language {"language": "es"}`: switches now; returns `{language, previous, changed}`. The choice is not saved.
- `i18n.export {format?, languages?, out?, delimiter?}` and `i18n.import {file, languages?, dryRun?}`: the files
  translators exchange (section 8). Both write files, `i18n.export` only under `out` (default `build/translations/`,
  never in `locales/`).

- `ui.check_layout {scenes?, languages?, textScales?, uiScales?, pseudo?, current?, settleFrames?}`: the layout check above; returns
  `{ok, checked, skipped, issueCount, issues: [{scene, kind, entity, path, key, text, rect, other?, cases}]}` with `kind`
  `overflow`, `overlap` or `offscreen`.

All are MCP tools and `factoria call` commands (`factoria call i18n.state`).
