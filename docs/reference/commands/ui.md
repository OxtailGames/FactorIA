[Back to the index](../README.md)

# Commands: ui

## `ui.caption` (modifies state)

Since 0.2.0.

Show a subtitle line on the Captions component for a few seconds.

Capabilities: read, state

The same as `ui.caption(text, seconds, { key, speaker })` in a script: a line without a sound, drawn by the Captions component (docs/TEXT.md, "Captions") for `seconds` of the game clock; the newest Captions.maxLines lines show. With `key` (a localization key) the line is the translation and follows a language change. Without a Captions entity the line is only tracked and the log says so once. Example: ui.caption {"text":"Watch out!","seconds":2,"speaker":"Mara"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `text` | string | no | The line (the fallback when `key` is set and no string table has it). |
| `key` | string | no | Localization key of the line. |
| `speaker` | string | no | Name drawn before the line. |
| `seconds` | number | no | How long it shows, in game-clock seconds (default 3). |

## `ui.check_layout` (modifies state)

Since 0.2.0.

Load each screen in each language and text size and list every text that overflows its box, overlaps another text or leaves the screen.

Capabilities: read, state

For every scene (default: each scene with UI) and every case it loads the scene, switches the language, sets the text size, lets the scripts settle (a few frames) and reads ui.state. A text is reported when (1) `overflow`: it still does not fit its box at its effective size (the same test as ui.overflowed(id): after autoShrink and maxTextScale, see docs/TEXT.md), (2) `overlap`: two visible texts or labelled widgets (Text, Button, Toggle, Slider, TouchButton, neither the parent of the other) cover each other, (3) `offscreen`: its rectangle leaves the screen, or (4) `tooltip`: the `tooltip` of a visible widget is not a valid tooltip, or its box (the project's ui.tooltip style: maxWidth, font sizes, padding) is larger than the screen, so it cannot be placed inside it. Example: ui.check_layout {"textScales":[1,2],"uiScales":[0.75,1,1.5],"pseudo":true}

The cases are every language x every text scale x every interface scale (`uiScales`, default: the current ui.scale), plus (with `pseudo`) a pseudo-localized pass in the default language where each translation is lengthened ("[" + vowels doubled + "]", at least 40 % longer) to show where an unknown, longer language would break. Returns {ok, checked: [{scene, cases}], skipped: [scenes with no UI], issueCount, issues: [{scene, kind, entity, path, key, text, rect, other?: {entity, path, key, text, rect}, cases: [{language, textScale, uiScale, pseudo}]}]}: one issue per problem with every case where it happens, so the fix is to the widget (autoSize, autoShrink + minFontSize, maxWidth, a bigger box, a shorter string). A widget inside a ScrollList is checked on the part the list shows (its rectangle intersected with the list's), so a row half scrolled out is not reported for the half that is clipped, and a row fully outside is skipped. `steps` runs actions per scene (clicks on widgets by name or id, keys, actions, frames) before the checks, with a layout pass between them, so a panel a click opens is checked too; the state they reach stays for every case of that scene. Only texts with a localization `key` follow the language and the pseudo pass; a text a script writes is checked at each text scale only (and in the state the steps reach). It RELOADS scenes: afterwards the running scene is loaded again and the language, text size, interface scale and pseudo mode are restored, but the game state is lost, so run it on a fresh game or session. Refused while a frame runs. The warnings, errors and scripts of each load behave as in scene.load. A scene with an XROrigin (a headset game) also gets the headset rules, once, from where the player starts: `xrTextSize` (text under about 1 degree tall at the distance it is read, a rule of thumb: 20 pixels of a headset), `xrTargetSize` (a widget of a WorldCanvas under 2 cm within reach, or under 1.5 degrees further), `xrDistance` (a canvas under 0.35 m from the eyes), `xrOutOfView` and `xrHud` (screen-space UI the eyes never see, XROrigin.uiDistance 0, or see too close); those issues carry {scene, kind, entity, path, value, message, fix} and no cases (docs/UI_WORLD.md, "Layout checks"). With `current: true` it does not load anything: it measures the scene that runs, with the panels a test or the player has opened, in every language, text size and interface scale of the cases (it steps a few frames per case so the layout settles, then puts the language, text size and scale back; the game state is kept), and `scenes` and `steps` are not allowed. A test calls it as game.checkLayout() after opening a panel.

| Argument | Type | Required | Description |
|---|---|---|---|
| `scenes` | array | no | Project-relative scene paths to check, e.g. ["scenes/menu.scene.json"]. Default: every scene of the project that has UI (a widget or a screen-space Text). |
| `languages` | array | no | Languages to check, as in factoria.json localization.languages. Default: all of them (the current one when the game has no localization). |
| `textScales` | array | no | Text size options (ui.set_text_scale) to check. Default: [1, 2]. |
| `uiScales` | array | no | Interface scales (ui.set_scale) to check, every one with every language and text size. Default: the current ui.scale. List every size the Options menu offers. |
| `pseudo` | boolean | no | Also run the pseudo-localized pass (default language, every text scale). Default: true. |
| `steps` | object | no | Per scene (project-relative path, as in `scenes`), a list run once after the scene loads and settles, before the checks, to reach a panel or state that is not there at the start: {"click":"widget name or id"} (the centre of its laid-out rectangle; an error when it is hidden, clipped or has no area), {"key":"Enter"} (press and release), {"action":"jump"} (press and release an input action), {"frames":n} (step n frames). The UI is laid out between steps. Example: {"scenes/menu.scene.json":[{"click":"options_button"},{"frames":10}]}. |
| `current` | boolean | no | Measure the running scene as it is now (the panels open, the state reached) instead of loading each scene: no reload, the game state is kept. Not with `scenes` or `steps`. Default: false. |
| `settleFrames` | integer | no | Frames stepped after each change so scripts and layout settle. Default: 4. |

## `ui.clear_captions` (modifies state)

Since 0.2.0.

Remove every subtitle from the screen now.

Capabilities: read, state

The same as `ui.clearCaptions()` in a script. Sounds that have a caption keep playing. Example: ui.clear_captions {}

## `ui.force_touch` (modifies state)

Since 0.23.0.

Show the touch interface on a desktop: the touch-only controls are drawn and the last input device reads touch.

Capabilities: read, state

TouchStick and TouchButton with touchOnly (the default) are drawn only while the last input came from a finger, so a desktop run or screenshot never shows them. With `enabled` true the game behaves as if the last input were always a finger: those controls are shown at once (no step needed), `input.lastDevice` says "touch" and prompts and tooltips follow it. It stays on until you turn it off with `enabled` false, whatever keys, mouse or pad do. It does not send any finger: drive a control by touch with game.input {touch}, or with game.touch in a test. The same setting as `factoria run --touch` and game.screenshot {forceTouch}. Look at the result with game.screenshot. Example: ui.force_touch {"enabled":true}

| Argument | Type | Required | Description |
|---|---|---|---|
| `enabled` | boolean | no | true: force the touch interface on; false: back to following the real last input. Default true. |

## `ui.lint`

Since 0.53.0.

Find the generic look in game menus: default font, one text size, identical buttons, low contrast, uneven spacing, colours outside the palette.

Capabilities: read

Loads each scene with UI, lays it out at the design size and checks its look against the `## UI` section of the project's DESIGN.md (fonts, type scale, spacing unit, button variants, palette, minimum contrast). Each finding has scene, entity, path, rect, rule, severity (warning/info), measured, expected and a concrete fix. Example: {"scene":"scenes/menu.scene.json"}

Rules: `default-font` (a label with no `font`), `font-not-in-design`, `type-scale` (a fontSize off the scale), `no-hierarchy` (every label of the scene in one size and weight (at least 3 labels), or a title that is not larger or bolder than the body), `button-stack` (3+ centred, stacked buttons with the same size and style: no primary), `contrast` (WCAG ratio of the text against the nearest filled ancestor, the button's own fill for a Button, else the camera clear colour; a textured background is skipped), `uneven-spacing` (gaps between siblings more than 1 px apart), `spacing-unit` (gaps off a multiple of the spacing unit, info) and `palette` (a fill or text colour more than 2/255 per channel from every palette colour). Without DESIGN.md (or with no `## UI` section) the rules that need it do not run, `notes` says so once and `howToWriteDesign` shows the section; the others use the engine defaults (contrast 4.5:1). A line of the section that cannot be read is skipped and listed in `notes` with its line number (the rest of the section still counts); a `### sub` heading keeps the section going. The layout is the one project.validate uses, with the approximate text measure of a run without a renderer, so a text that wraps differently in the player can shift a gap. Findings are sorted by scene, entity path and rule. Returns {ok, design: {file, found, hasUiSection}, checked[], skipped[] (scenes with no UI), summary: {findings, warnings, info, byRule}, findings[], notes[], howToWriteDesign?}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `scene` | string | no | Project-relative path of one scene, e.g. scenes/menu.scene.json. Default: every scene that has UI. |
| `design` | string | no | Project-relative path of the design file with the `## UI` section. Default: DESIGN.md. |

## `ui.reset_layout_positions` (modifies state)

Since 0.30.0.

Migrate a scene saved before 0.30: set Transform.position x and y to 0 on the laid-out children whose position holds the old layout result.

Capabilities: read, state

Before 0.30 a Panel or ScrollList wrote where it placed a child into the child's Transform.position, and a saved scene kept it. Now the layout keeps its own offset and Transform.position of a laid-out child is the author's nudge from the slot (0 = in the slot), so such a child sits that far from where it was. This runs a layout pass and sets x and y of the position to 0 on every laid-out child whose position equals its layout offset (within half a pixel), so the picture stays what the old engine drew. It changes the open scene only: save it afterwards (scene.save); in the editor it is one undo step. Returns {count, ids, dryRun}. The test is a guess. A nudge you made on purpose that happens to equal the slot offset is reset too (the log names each such child the first time a layout sees it), and a child of a ScrollList is compared with the offset it has at the list's current scroll, so a list scrolled since the scene was loaded can hide a baked position: run this right after loading the scene. With `dryRun` true nothing is written: look at the ids first. Example: ui.reset_layout_positions {"dryRun":true}

| Argument | Type | Required | Description |
|---|---|---|---|
| `dryRun` | boolean | no | true = only list the entities that would be reset (count and ids), change nothing. Default false. |

## `ui.set_mirror_rtl` (modifies state)

Since 0.3.0.

Turn the mirroring of the screen-space UI in a right-to-left language on or off.

Capabilities: read, state

The same as `ui.mirrorRtl = value` in a script (docs/LOCALIZATION.md, "Right-to-left text"). On (the default, or the "ui": {"mirrorRtl"} of factoria.json) and with i18n.direction "rtl", the screen-space widgets and the Text, Sprite and Shape2D under them are mirrored: anchor.x, pivot.x and position.x flip, Toggle boxes sit on the right and Sliders run right to left; a widget with UiBox.mirror false stays. Returns {mirrorRtl, mirrored}: `mirrored` is whether the UI is mirrored now (the option and a right-to-left language). Example: ui.set_mirror_rtl {"value":false}

| Argument | Type | Required | Description |
|---|---|---|---|
| `value` | boolean | yes | true mirrors the UI in a right-to-left language, false never does. |

## `ui.set_scale` (modifies state)

Since 0.3.0.

Set the interface scale: every screen-space widget and Text gets bigger or smaller.

Capabilities: read, state

The same as `ui.scale = value` in a script (docs/TEXT.md, "Interface size"): the size, offset, padding, spacing, margins and font size of every screen-space widget (Panel, Button, Label, Slider..., Text with space "screen") are multiplied by `scale`, on top of the text size option (ui.set_text_scale); the layout, ui.state rectangles, clicks and the drawing all follow. The widgets are laid out in a screen of design size / scale, so a Panel with anchors keeps its place and its children stay inside it. World-space Text and entities are not scaled. 1 is as authored; the range is 0.5 to 3. The project default is the "ui": {"scale"} of factoria.json. A change sends the game event `ui.scale` {value, previous}. The engine does not save the option: the game stores it (storage) and sets it at start. Look at the result with game.screenshot, and check every size you offer with ui.check_layout {"uiScales": [...]}. Example: ui.set_scale {"scale":1.5}

| Argument | Type | Required | Description |
|---|---|---|---|
| `scale` | number | yes | Interface multiplier: 1 = as authored, 1.5 = 50% bigger, 0.5 = half. |

## `ui.set_slider` (modifies state)

Since 0.3.0.

Set a Slider the way a drag does: clamped, snapped to step, and ui.change is sent.

Capabilities: read, state

For tests and tools (game.setSlider(id, value) in a test calls it). The slider takes focus, `value` is clamped to [min, max] and snapped to `step` exactly as dragging the track does, and the "ui.change" event {id, value} is sent when the number changed (not when it was already there). Writing Slider.value from a script sends no event: that is the difference. Needs an active, interactable Slider, or an enabled Interactable of kind "slider". Returns {id, value, changed}. Example: ui.set_slider {"id":"music_volume","value":0.5}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Entity id (or name) of the Slider or of the slider Interactable. |
| `value` | number | yes | The wanted value; clamped to [min, max] and snapped to step. |

## `ui.set_text_scale` (modifies state)

Since 0.2.0.

Set the text size option: screen-space Text and the labels of UI widgets get bigger or smaller.

Capabilities: read, state

The player's "text size" setting (accessibility), the same as `ui.textScale = value` in a script: the font size of every screen-space Text (space "screen") and of the labels of Button, Toggle, Slider and TextField is multiplied by `scale`, and so is what ui.measureText returns for them (space "screen", the default). World-space Text is part of the world and is not scaled, nor is its entity.bounds(). 1 is normal size; the range is 0.5 to 3. Wrapped text keeps its maxWidth and grows taller, and widgets keep their rectangles, so lay a menu out with room for the biggest size you offer. The engine does not save the option: the game stores it (storage) and sets it at start. Look at the result with game.screenshot. Example: ui.set_text_scale {"scale":1.5}

| Argument | Type | Required | Description |
|---|---|---|---|
| `scale` | number | yes | Text size multiplier: 1 = normal, 1.5 = 50% bigger, 0.5 = half. |

## `ui.speak` (modifies state)

Since 0.2.0.

Say a line aloud with the system's text to speech (or record it, headless).

Capabilities: read, state

The same as `ui.speak(text, { interrupt })` in a script: the line is said in the game's current language (i18n.language) with the system voice for it. `interrupt` (default true) stops what is being said first; false queues the line. Output only: it never changes the simulation. A system without speech (Linux without speech-dispatcher, Android without a speech engine) says nothing and `spoken` is false. Headless runs, tests and the editor say nothing and record the line (game.spoken() in tests). Example: ui.speak {"text":"Play"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `text` | string | yes | What to say, already localized. |
| `interrupt` | boolean | no | Stop what is being said first (default true); false queues the line. |

## `ui.state`

Since 0.1.6.

List the UI widgets on screen (Panel, Button, Toggle, Slider, TextField, ScrollList, TouchStick, TouchButton, and screen-space Text) and which has focus.

Capabilities: read

Returns {focused, hovered, tooltip, widgets: [{id, kind, rect: [x, y, w, h], focused, hovered, pressed, interactable, visible, value?, text?}]} in reading order (top to bottom, then left to right). Only widgets that are active in the hierarchy are listed. rect is in design pixels, top-left origin, +Y down: click a widget with game.input {"mouse": {"position": [x, y], "left": true}} or move the focus with the ui_up / ui_down / ui_left / ui_right and ui_submit actions (game.input {"press": ["ui_down"]}). `visible` is false when a ScrollList clips the widget away entirely, and for an on-screen gamepad control that is hidden (touchOnly while the player is not using touch). `value` is a Toggle's boolean, a Slider's number or a TouchStick's [x, y]; `pressed` of a TouchStick or TouchButton is a finger holding it (drive one with game.input {"touch": ...}); `text` is a Button's or TouchButton's text, a Toggle's or Slider's label or a TextField's contents. Screen-space Text entities (space "screen") follow the widgets as {id, kind: "Text", rect, text} (they are never focused or pressed; use it to check where HUD text is). Example: ui.state {}

`textScale` is the text size option (ui.set_text_scale) and `uiScale` the interface scale (ui.set_scale); every rect already includes both. `tooltip` is the tooltip on screen now ({title, lines, rect, source, widget}, rect in pixels) or null (docs/MENUS.md, "Tooltips"). `within` lists only that widget and the widgets under it in the scene hierarchy. `complete` is true today (every visible widget is listed) and is kept for a future cap: if it is ever false, never read the list as "not there".

| Argument | Type | Required | Description |
|---|---|---|---|
| `within` | string | no | Entity id of a widget: list only it and the widgets under it (its children, their children...), in the same order. An id that is no listed widget is an error that suggests the widget ids. |
| `device` | any | no | Run it on a game linked to project.live: a devices.list id or ref, or "any". |

## `ui.stop_speaking` (modifies state)

Since 0.2.0.

Stop what is being said by ui.speak and drop the queued lines.

Capabilities: read, state

The same as `ui.stopSpeaking()` in a script. Does nothing when nothing is being said or the system has no speech. Example: ui.stop_speaking {}

