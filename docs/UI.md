# UI elements

How the UI widgets (Panel, Button, Toggle, Slider, TextField, ScrollList, Interactable) move and animate. Layout, widgets
and menus: [MENUS.md](MENUS.md); text: [TEXT.md](TEXT.md); the component fields: `docs/reference/components/ui.md` (repository only, not in the binary).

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

### Checking the layout

`ui.check_layout` measures where every transition ends: it finishes the running ones before it reads the rectangles, so a panel that
slides in from off-screen is not reported as `offscreen`.
