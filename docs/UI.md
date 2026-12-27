# UI elements

How the UI widgets (Panel, Button, Toggle, Slider, TextField, ScrollList, Interactable) move and animate, bars with a trailing segment (`UiMeter`) and numbers that count (`NumberCounter`). Layout, widgets
and menus: [MENUS.md](MENUS.md); text: [TEXT.md](TEXT.md); widgets on a rectangle in the world: [UI_WORLD.md](UI_WORLD.md);
the component fields: `docs/reference/components/ui.md` (repository only, not in the binary).

## Motion

An element declares its transitions with the `UiMotion` component and the engine plays them: a panel that slides in, a button
that grows under the pointer, a row that fades out and goes away. A game needs no tween code and no script for any of it.

```json
{"id": "play_button", "components": {
  "Button": {"text": "Play", "size": [240, 56]},
  "UiMotion": {
    "appear": "slideUp", "appearDuration": 0.3, "appearEasing": "backOut",
    "hover": "scale", "hoverAmount": 0.08,
    "press": "scale",
    "disabled": "fade",
    "leave": "fade", "leaveDuration": 0.15, "onLeave": "hide"}}}
```

### The transitions

| Transition | Plays | Preset effect |
|---|---|---|
| `appear` | when the element becomes active: the scene loads, or it is set active again | starts from the preset's pose and settles to rest |
| `leave` | when a script sets `UiMotion.leaving` to `true` | goes from rest to the preset's pose, then `onLeave` happens |
| `hover`, `press`, `focus`, `disabled` | while the element is in that state | the pose is held while the state lasts and eases back to rest when it ends |
| `valueChanged` | when the value of a Toggle, Slider or Interactable (toggle, slider) changes | plays once and returns to rest |

The state comes from the Button, Toggle, Slider, TextField or Interactable on the same entity, with the priority of
`Interactable.state`: disabled, pressed, hover, focused. An element with none of them has no hover, press, focus or disabled.

Each transition has the fields `<name>` (the preset), `<name>Duration` and `<name>Delay` in seconds, `<name>Easing` (a tween
easing name of [ANIMATION.md](ANIMATION.md), such as `"quadOut"` or `"backOut"`; empty = the preset's own) and `<name>Amount`
(0 = the preset's default). The presets:

- `fade`: the alpha drops by `amount` (0..1). `scale`: the size changes by the fraction `amount`. `pop`: `scale` with an overshoot.
- `slideUp`, `slideDown`, `slideLeft`, `slideRight`: the element moves `amount` design pixels (64 on appear and leave); on
  appear it arrives moving that way, on leave it goes away moving that way.
- `bounce`, `shake`, `pulse`: play once and return to rest; their easing is ignored.

The defaults of every preset and state are in the doc string of each field (`factoria docs component UiMotion`).

### Leaving

```js
world.find("dialog").set("UiMotion.leaving", true);   // plays `leave`, then onLeave
```

`onLeave` says what happens when `leave` ends: `hide` (the entity is set inactive; setting it active again plays `appear`),
`destroy` (it and its children are destroyed) or `none` (it stays at the end pose until `leaving` goes back to `false`, which plays
`appear` again). `leaving` is a runtime field: it is never saved.

### Several elements: stagger

`stagger` on a parent adds `stagger` seconds of delay per sibling to the `appear` of its direct children that have a UiMotion,
in sibling order (the first child 0, the second `stagger`, the third twice that), on top of each child's own `appearDelay`. A menu
of six rows with `stagger: 0.06` appears row by row.

### What it changes, and what it does not

A transition adds a movement, a scale and an alpha on top of the element's own `Transform` and `Tint`. The authored values never
change: a scene saved in the middle of a transition (`scene.save`, the editor) holds the values you wrote, and the pose is
not part of the undo history either. The movement and the scale apply to the element and everything below it; the pointer
hit area follows the movement but not the scale (a `press` that shrinks a button does not make the pointer lose it at its edge);
the focus ring follows both. A Panel or ScrollList that lays the element out keeps its slot where it was (a hovered button that
grows does not push its neighbours). The alpha multiplies the element's `Tint` and that of its children.

A Button, Toggle, Slider or TextField that has a `hover`, `press` or `disabled` transition does not get the engine's
instant look for that state (brighter on hover, darker on press, half alpha when disabled): the transition replaces it, unless it
does not play (with reduce motion on only `fade` plays, see below): then the instant look stays. Without a UiMotion nothing
changes.

In the editor, the Inspector's **Preview** button on each transition row and **Preview all appear / leave** on a panel play them in the edit
view without Play or any change to the scene ([Previews in the Inspector](editor/EDITOR_ANIMATION.md#previews-in-the-inspector-uimotion-text-reveal-spritefx)).

### Reduce motion

With the player's reduce-motion setting on ([GAME_FEEL.md](GAME_FEEL.md), "Accessibility"), a `slide*`, `scale`, `pop`, `bounce`,
`shake` or `pulse` on `appear` or `leave` plays as a fade of at most 0.15 s, and on `hover`, `press`, `focus`, `disabled` and
`valueChanged` it does nothing, and the element keeps its instant hover, press and disabled look. `fade` is never changed.

### In the menu kit

The kit's `MenuStack` puts a `UiMotion` on its panels and buttons and plays a transition between panels
([MENUS_HOW.md](menus/MENUS_HOW.md), "Motion and screen transitions").

### Checking the layout

`ui.check_layout` measures where every transition ends: it finishes the running ones before it reads the rectangles, so a panel that
slides in from off-screen is not reported as `offscreen`.

## Effects on widgets (SpriteFx)

A `SpriteFx` on a UI entity gives its background, image and label an outline, a flash, a gradient, a shine or any other stackable effect
(on a `UiMeter`, its bar). Children do not inherit it: put the component on each widget. On a Chart it covers the background and the
axis labels (not the plot), on a Video or CameraView the background (not the picture), on Captions the background and the lines, on a
TouchStick or TouchButton the textured background and the button's label (not the disc, the knob or a stick's texture-less back). A
Toggle's box, a Slider, a Button's icon and the focus ring ignore it. See "Text and UI" in
[SHADERS_SPRITES.md](shaders/SHADERS_SPRITES.md).

## Meters

`UiMeter` is a display-only bar: health, energy, progress, a cooldown. The player cannot drag it (a `Slider` is for that). It is a
widget like a `Panel`: it has a size, a pivot, an anchor and a `layer`, takes part in a Panel's layout and blocks clicks to the
world below. `color` and `texture` of the widget draw the back (a 9-slice texture works), `fillColor` the bar inside it, `padding`
UI units from the edge.

```json
{"id": "hp", "components": {
  "UiMeter": {"size": [320, 28], "anchor": [0, 0], "min": 0, "max": 100, "value": 100,
              "fillColor": [0.3, 0.8, 0.35, 1], "trailColor": [0.9, 0.25, 0.2, 1],
              "trailDelay": 0.4, "trailSpeed": 0.5, "segments": 10}}}
```

```js
world.find("hp").set("UiMeter.value", hp);   // a field write is all a script needs
```

- When `value` drops, the fill snaps to the new value and the lost part stays as a trail segment in `trailColor`. It waits
  `trailDelay` seconds, then shrinks at `trailSpeed` (a fraction of the whole bar per second, 0.5 = a full bar in two seconds;
  0 = it ends right after the delay). A second hit during the trail extends it.
- When `value` rises, the gained part shows at once in `gainColor` and the fill stays where it was; after `trailDelay` the fill
  grows over it at `trailSpeed`.
- `direction` is `leftToRight`, `rightToLeft`, `bottomToTop` or `topToBottom` (the side the fill starts from); a right-to-left
  language mirrors the two horizontal ones unless `mirror` is false.
- `segments` (more than 1) draws that many equal parts with tick marks in `segmentColor`.
- The first value shows at once: a scene never animates when it loads. The segment moves linearly on the UI's frame time
  (real time, so it also moves at `time.scale` 0), and the same dt sequence always gives the same picture. The editor animates it
  in edit mode too.
- Like every widget a meter takes the pointer: it hides hover and clicks from a Button under it that has an equal or lower
  `layer` (give the bar a lower `layer`, or put it away from buttons). A `value` that is NaN or infinite (+inf too) draws an empty bar: write a finite number.
- Reduce motion ([GAME_FEEL.md](GAME_FEEL.md), "Accessibility"): the segment still shows the change for `trailDelay` seconds,
  then ends at once. Nothing slides.
- The animation state is not reflected and never saved: a scene saved mid-animation (`scene.save`, the editor) holds the authored
  fields. `ui.check_layout` measures the rectangle of the widget, which the animation never changes.

## Counting numbers

`NumberCounter` goes on an entity with a `Text`. Write the target in `value`: the engine counts the shown number from where it
was to the new target and writes `prefix + number + suffix` into `Text.text` every frame.

```json
{"id": "score", "components": {
  "Text": {"fontSize": 32, "space": "screen"},
  "NumberCounter": {"value": 0, "duration": 0.8, "easing": "quadOut", "decimals": 0,
                    "prefix": "Score ", "thousandsSeparator": true}}}
```

```js
world.find("score").set("NumberCounter.value", score);   // counts up from the number shown
```

- The count lasts `duration` seconds with `easing` (a tween easing name, [ANIMATION.md](ANIMATION.md)) and ends exactly on `value`.
  A new `value` in the middle of a count restarts from the number shown. `duration` 0 jumps.
- The first update writes `value` at once; a scene never counts when it loads.
- `decimals` (0..9) digits after the point. `thousandsSeparator: false` writes plain digits with a "." (12345.5); `true` writes the
  number in the current language's format ([LOCALIZATION.md](LOCALIZATION.md), "Numbers and times": 12,345.5 in English, 12.345,5
  in Spanish). Neither depends on the machine's locale. A number that rounds to zero is written without a minus sign.
- `value` is a float: whole numbers are exact up to 16,777,216.
- Reduce motion: the number jumps to `value`.
- The count runs on the UI's frame time (real time, also at `time.scale` 0): the same dt sequence gives the same numbers. The editor
  counts in edit mode too. A `value` that is NaN or infinite shows as 0.
- A prefab instance with a `Text` and a `NumberCounter` saves the shown `Text.text` as an override of the prefab's text; the
  counter rewrites it every frame, so that override is harmless.
- Saving: while a count runs `Text.text` holds a half-counted number, but a scene saved then (`scene.save`, the editor) writes the
  final formatted text, so loading it shows the target and the counter never counts from a stale number.
- It works on a screen-space and on a world-space `Text` (a floating score above a unit): the counters run with the UI update
  every frame, whether or not there is a canvas. Do not set `Text.key` on the same entity: the translation overwrites the text.
