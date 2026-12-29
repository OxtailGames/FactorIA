# A project's own controls and actions in the editor

Two kinds of small file change how the editor edits one project:

- `tools/inspector/<name>.js` is a **control**: it draws a component (or one field, or a script's properties) in the
  Inspector its own way, a slider with a preview, a curve, a row of presets.
- `tools/actions/<name>.js` is an **action**: an entry of the menus, offered when the selection fits it.

Both run as the [windows a project makes](PROJECT_WINDOWS.md) do: the same runtime on a thread of its own, the same tree
of widgets, events, capabilities, trust, limits and Undo. Only the differences are written here. The files may be added,
changed, renamed and removed while the editor is open, and none of them goes into an exported game.

`factoria call project.new_control '{"name": "surface", "for": "MeshRenderer"}'` writes a control that runs as it is
(the Inspector's own editors of what `for` names, a component, `Component.field`, a script or a property of one), and
`project.new_action '{"name": "snap"}'` an action (it moves the selected entities to whole units). `dryRun` returns the
text without writing, and neither writes over a file. `factoria api --dts --project .` types both: `Control`,
`ControlCtx`, `Action`, `ActionCtx` and `ActionWhen` of the module `factoria:window`, which the templates name.

## A control

```js
// tools/inspector/surface.js
export default {
  for: "MeshRenderer",
  fields: ["roughness", "metallic"],
  view(ctx) {
    const rough = ctx.values.roughness;
    return { kind: "column", id: "root", props: { gap: 8 }, children: [
      { kind: "slider", id: "roughness", name: "Roughness",
        props: { value: rough, min: 0, max: 1, mixed: ctx.mixed.includes("roughness") } },
      { kind: "row", id: "presets", props: { gap: 4 }, children: [
        { kind: "button", id: "matte", name: "Matte" },
        { kind: "button", id: "mirror", name: "Mirror" },
      ] },
      { kind: "field", id: "metallic" },
    ] };
  },
  on: {
    roughness(event, ctx) {
      if (event.event === "change") ctx.preview("roughness", event.value);
      else if (event.event === "commit") ctx.set("roughness", event.value);
    },
    matte(event, ctx) { ctx.set("roughness", 1); },
    mirror(event, ctx) {
      ctx.set("roughness", 0);
      ctx.set("metallic", 1);
    },
  },
};
```

- **`for`** says what the control draws: a component (`"MeshRenderer"`), one of its fields (`"MeshRenderer.roughness"`),
  a script (`"scripts/enemy.js"`), one of its properties (`"scripts/enemy.js#patrol"`), or a list of these.
- **`fields`** names what the control stands for; the Inspector draws the others under it as always. Without it the
  control stands for all of them. A control of one field or property stands in that field's place.
- `for` and `fields` are read without running the file, so write them as literal values. A name that does not exist is
  reported in the log with what was probably meant, and the file is not used.
- **`ctx.values`** holds the fields of the component (the properties, for a script) of the primary selected entity, and
  **`ctx.mixed`** the names of those that differ across the selection. An array or a map of more than 4,096 entries is
  given as the summary the Inspector shows. **`ctx.ids`**, **`ctx.component`** and **`ctx.schema`** (the component's
  JSON Schema) say what is selected.
- A node `{ kind: "field", id: "metallic" }` places the Inspector's own editor of that field (or script property).
- **`ctx.set(field, value)`** writes the field of every selected entity, through the Inspector's own edit: prefab
  overrides, Undo, Play mode and copy and paste work as with any field. **`ctx.preview(field, value)`** writes the same
  way while a drag goes on; the whole drag, ended by `ctx.set`, is one Undo step. A drag that is cancelled, or that ends
  with no `ctx.set`, leaves no change.
  Only `on` writes. A refused write (a read-only or unknown field) throws. A write is of the entities the control showed:
  what was typed is written to them even when the press that ends it selects something else. A write of a cancelled
  drag, or an agent's while the person is editing, is dropped and does not throw.
- `capabilities` and `state` are those of a window; without `capabilities` a control has `read`, `state` and
  `writeProject`.

The control is asked for its tree when the values, the selection or the file change, not each frame. The last tree
stands while the next one is made, so moving through a selection does not flash. Until the first tree, and when the next
one is more than 100 ms late or fails, the plain fields are in its place, with a line that says why when it is late or
failed; after half a second at work it offers **Stop**. A mistake shows the file and line, with **Start again**. In a
project that is not trusted no control runs: the plain fields are shown and a line says so. A control unused for a minute
is ended at the editor's next frame, and at most eight are kept.

**Show the plain fields**, in the component's menu, turns a control off for you (not for the project), and **Show the
project's control** brings it back.

Two files for the same target: the first by name is used and the component says so, with a button for each. The choice
is kept with the project, in `factoria.json`:

```json
{ "editor": { "inspectorControls": { "MeshRenderer": "surface" } } }
```

## An action

```js
// tools/actions/polish.js
export default {
  title: { en: "Polish", es: "Pulir" },
  where: ["hierarchy", "scene", "search"],
  when: { all: ["MeshRenderer"], playing: false },
  run(ctx) {
    ctx.call("scene.set_components", {
      component: "MeshRenderer",
      entities: ctx.selection.ids.map((id) => ({ id, fields: { roughness: 0.1 } })),
    });
  },
};
```

- **`title`** is a text or `{ "en": ..., "es": ... }`; without it the file's name is shown.
- **`where`** lists the menus: `hierarchy` (a row's menu), `files` (the Project panel's), `scene` (the viewport's right
  click) and `search` (the field at the bottom, under the project's group, found by its words).
- **`when`** is data, never code, and every part given must hold:

| Key | Holds when |
|---|---|
| `all`, `any` | every selected entity has all, or one at least, of these components |
| `script` | every selected entity runs this script (`"scripts/enemy.js"`) |
| `fileKinds` | every selected file is one of these kinds (`"texture"`, `"mesh"`, `"table"`, `"scene"`, ...) |
| `path` | every selected file matches this glob (`"levels/**/*.json"`) |
| `count` | this many are selected: a number, or `{ "min": 2, "max": 10 }` |
| `playing` | the game is running (`true`) or not (`false`) |

  It is looked at when the selection changes, not while a menu is drawn. In the menus of entities an action needs at
  least one selected.
- **`run(ctx)`** gets **`ctx.selection`**: `ids` (entities) and `paths` (files of the project). It may also have `open`,
  `state` and imports, as a window has; it draws nothing.
- One run is one Undo step, with the rights of who pressed: an agent's press does no more than the agent may. An action
  that asks for `writeAnywhere` or `publish` and was changed since the project was opened asks in the status bar, and
  only the person can allow it. After half a second at work the status bar shows it with **Stop**. In a project that is
  not trusted no action runs: they are listed as off.

## Agents

`editor.ui.list` (panel `inspector`) shows what a control draws, with ids that stay the same; `editor.ui.press`, `set`
and `type` work on it with the agent's rights, and never cut a person's edit. An action is pressed by its name,
`action:<file name>`, in an open menu: `editor.ui.press` with `{"id": "tree:<entity id>", "button": "menu"}` opens a
row's. The buttons that choose between two files for one target are the person's: an agent writes
`editor.inspectorControls` with its own commands.
