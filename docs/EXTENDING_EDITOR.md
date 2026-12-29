# A project's own controls, actions, scene drawings and file editors

Four kinds of small file change how the editor edits one project:

- `tools/inspector/<name>.js` is a **control**: it draws a component (or one field, or a script's properties) in the
  Inspector its own way, a slider with a preview, a curve, a row of presets.
- `tools/actions/<name>.js` is an **action**: an entry of the menus, offered when the selection fits it.
- `tools/scene/<name>.js` draws in the **scene view**: shapes around the entities, handles to drag and brushes.
- `tools/editors/<name>.js` is a **file editor**: the project's own kind of file (recipes, quests, waves), which a
  double click opens in a tab of its own ([A file editor](#a-file-editor)).

All run as the [windows a project makes](PROJECT_WINDOWS.md) do: the same runtime on a thread of its own, the same tree
of widgets, events, capabilities, trust, limits and Undo. Only the differences are written here. The files may be added,
changed, renamed and removed while the editor is open, and none of them goes into an exported game.

`factoria call project.new_control '{"name": "surface", "for": "MeshRenderer"}'` writes a control that runs as it is
(the Inspector's own editors of what `for` names, a component, `Component.field`, a script or a property of one), and
`project.new_action '{"name": "snap"}'` an action (it moves the selected entities to whole units). `dryRun` returns the
text without writing, and neither writes over a file. `project.new_scene '{"name": "reach", "for": "Light"}'` writes a
drawing (with `brush: true` a brush) and `project.new_editor '{"name": "recipe", "ending": ".recipe.json"}'` a file
editor. `factoria api --dts --project .` types the four: `Control`, `ControlCtx`, `Action`, `ActionCtx`, `ActionWhen`,
`SceneFile`, `SceneCtx`, `Shape`, `Drag`, `Dab`, `FileEditor` and `EditorCtx` of the module `factoria:window`, which the
templates name.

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

Two files for the same target: see "The list, and two for one" below.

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

## A drawing in the scene

```js
// tools/scene/reach.js
export default {
  title: { en: "Reach", es: "Alcance" },
  for: "Light",
  draw(ctx) {
    return ctx.entities.flatMap((e) => [
      { kind: "circle", of: e.id, at: [0, 0, 0], radius: e.values.range, color: "ok" },
      { kind: "handle", of: e.id, id: "range", at: [e.values.range, 0, 0], axis: "x", shape: "arrow", on: "range" },
    ]);
  },
  on: {
    range(drag, ctx) {
      ctx.set("range", Math.round(Math.abs(drag.local[0]) * 100) / 100, { id: drag.of });
    },
  },
};
```

- **`for`** is a component, a script or a list of them (not one field): the file is at work while something it is for is
  selected. With **`always: true`** it also draws for the entities that are not selected. `title`, `for`, `always`,
  `brush` and `capabilities` are read without running the file, so write them as literal values.
- **`ctx.entities`** lists up to 200 entities the file is for, the primary one first, each with `id`, `name`, `selected`,
  `component`, `position` (world) and `values`. `ctx.values`, `ctx.mixed`, `ctx.component`, `ctx.schema` and `ctx.ids`
  are those of a control, `ctx.flat` says the view is 2D and `ctx.playing` that the game is running or paused.
- **`draw(ctx)`** returns a list of shapes. It is asked when the values, the selection or the file change (ten times a
  second at most while the game runs), never because the camera moved: the editor keeps the points and projects them
  itself, and a shape follows its entity. It writes nothing with `ctx.set`.
- Numbers are in the space of the entity `of` names (the primary one without `of`); `space: "world"` reads them as world
  coordinates. A point is `[x, y]` or `[x, y, z]`, an angle is in degrees.

| `kind` | Its keys |
|---|---|
| `line` | `from`, `to` |
| `polyline` | `points`, `closed` |
| `circle`, `disc` (filled) | `at`, `radius`, `normal` (up without it: Y in 3D, Z in 2D) |
| `arc` | those of a circle, `from`, `to` |
| `rect` | `at`, `size` `[width, height]`, `normal`, `fill` (a colour) |
| `box` | `at`, `size` `[x, y, z]` |
| `sphere` | `at`, `radius` |
| `cone` | `at`, `direction`, `angle` (the whole opening), `length` |
| `text` | `at`, `text` (200 bytes at most) |
| `icon` | `at`, `icon` (a name of the editor's icons), `size` (8 to 64) |
| `handle` | `id`, `at`, `axis` or `plane` or `screen`, `shape`, `on`, `surface` |

  Every shape also takes `color` (a colour of the theme such as `"text"`, `"ok"` or `"danger"`, `"#rrggbb"`,
  `"#rrggbbaa"` or `[r, g, b, a]` from 0 to 1) and `width` (1 to 8). A wrong shape or key draws nothing of that file,
  and the scene's hint and the Log say which one and what was probably meant.
- **Limits.** One file draws up to 2,000 shapes and 20,000 points; all of them together 4,000 shapes, 40,000 points,
  200 texts and icons and 200 handles (a circle is 48 points). Up to 16 files are at work at once. What does not fit is
  left out and the hint says how much.

### Handles

A handle moves along `axis` (`"x"`, `"y"`, `"z"` or a direction), in `plane` (`"xy"`, `"xz"`, `"yz"` or a normal) or,
without either, facing the camera. `shape` is `dot`, `square`, `diamond` or `arrow`. While it is dragged
**`on.<name>(drag, ctx)`** (the handle's `on`, `move` without it) gets `drag.point` (world), `drag.local` (the space of
the handle's entity), `drag.delta`, `drag.start`, `drag.of`, `drag.id` and `drag.done` (`true` once, at the release).
The whole drag is one Undo step and Esc puts everything back (while the game
runs, what `ctx.set` wrote). Holding Ctrl (Cmd on a Mac) snaps to the grid of the move
gizmo, and `surface: true` makes the point land on the meshes under the pointer in a 3D view. Where the move, turn or
size gizmo and a handle overlap, the gizmo takes the press; a handle takes it before selecting.

### Brushes

A file with `brush` is a tool: a button of the scene's toolbar and an entry of the search field at the bottom. With
`for`, only while something it is for is selected. One tool is armed at a time; Esc or the same button puts it down.

```js
// tools/scene/scatter.js
export default {
  title: { en: "Scatter rocks", es: "Repartir rocas" },
  brush: { radius: 1, spacing: 1, on: ["surface", "plane"] },
  on: {
    stroke(ctx, dabs) {
      for (const dab of dabs)
        ctx.call("scene.spawn", { entity: { name: "rock",
          components: { Transform: { position: dab.point }, MeshRenderer: { mesh: "sphere" } } } });
    },
  },
};
```

| Key of `brush` | Meaning |
|---|---|
| `radius` | world units, 0.05 to 4096 (1). `[` and `]` change it |
| `strength` | 0 to 1 (1). Shift with `[` and `]` changes it |
| `falloff` | 0 to 1 (1): under 1 an inner ring shows where it begins |
| `spacing` | between dabs, as a part of the radius, 0.05 to 4 (0.25) |
| `on` | `"surface"` (the default: meshes; the plane in a 2D view), `"plane"` (the ground), `"tiles"` (cells of a Tilemap), or a list |

**`on.stroke(ctx, dabs)`** gets the dabs in batches as the stroke goes: each has `point`, `normal`, `entity` (the one
under it, or `null`), `pressure` (1), `buttons`, `modifiers` (`shift`, `ctrl`, `alt`) and, on tiles, `cell`
(`[column, row]`). `ctx.stroke` has `id`, `first` and `last` (the last batch may be empty), and `ctx.brush` the radius
and the rest as they are now. What it does goes through `ctx.call`; a whole stroke is one Undo step. The right button
and the wheel still move the camera while a brush is armed. A file with a brush needs no `draw`. With more than four
brushes the scene's toolbar holds them in one **Brushes** button.

Esc during a drag or a stroke takes back what it had written, with `ctx.set` or `ctx.call`, and nothing it still had
queued runs. Somebody else's edit made in the middle of it stays, and so does the part of the step written before that
edit, as its own Undo step. In Play, Esc puts back only what `ctx.set` wrote: what `ctx.call` did stays. What a drag or
a stroke still asks for after the scene is read again (another one opened, a reload, an Undo that restores it) is dropped.

### What the person sees

**View > Project drawings** turns each file on and off, or all of them, for you (not for the project). Of two files with
one title, the one that is not used is listed with its name and the reason, with an entry that uses it instead. A file that
throws or runs too long stops, with a line in the scene's hint and in the Log; a drag it held is let go. It starts
again when it is saved, when you turn it off and on in that menu, or after nothing it is for has been selected for half
a minute. In a project that is not trusted no scene file runs. Capabilities are those of a control, and a file that
asks for more than an agent gets and was changed since the project was opened waits for **Allow** in that menu, as an
action does. None of this is in the Game view, in
`game.screenshot`, `play.snapshot`, thumbnails or an exported game.

## A file editor

```js
// tools/editors/recipes.js
export default {
  title: { en: "Recipes", es: "Recetas" },
  kind: { endings: [".recipe.json"], name: "Recipe", badge: "RCP", icon: "file" },
  new: { name: "New recipe", seconds: 1, parts: [] },
  schema: "schemas/recipe.schema.json",
  view(ctx) {
    return { kind: "column", id: "root", props: { gap: 8 }, children: [
      { kind: "textField", id: "name", name: "Name", props: { value: ctx.doc.name } },
      { kind: "slider", id: "seconds", name: "Seconds", props: { value: ctx.doc.seconds, min: 0, max: 60 } },
      { kind: "button", id: "add", name: "Add a part" },
      { kind: "list", id: "parts", name: "Parts", props: { count: ctx.doc.parts.length, grow: 1 } },
    ] };
  },
  rows: {
    parts(first, count, ctx) {
      return ctx.doc.parts.slice(first, first + count).map((part) => part.item + " x " + part.count);
    },
  },
  on: {
    name(event, ctx) {
      if (event.event === "commit") ctx.edit("/name", event.value);
    },
    seconds(event, ctx) {
      if (event.event === "change" || event.event === "commit") ctx.edit("/seconds", event.value);
    },
    add(event, ctx) {
      if (event.event === "press") ctx.edit("/parts/-", { item: "flour", count: 1 });
    },
  },
};
```

With the schema, in `schemas/recipe.schema.json`:

```json
{
  "type": "object",
  "required": ["name"],
  "properties": {
    "name": { "type": "string" },
    "seconds": { "type": "number", "minimum": 0, "maximum": 60 },
    "parts": { "type": "array", "items": { "type": "object", "properties": {
      "item": { "type": "string" },
      "count": { "type": "integer", "minimum": 1 }
    } } }
  }
}
```

**The head** (`title`, `kind`, `new`, `format`, `schema` and `capabilities`) is read without running the file, so write it
as literal values.

- **`kind`** is what the files are: `endings` (one to four, in lower case, such as `".recipe.json"`), `name`, and
  optionally a `badge` of four letters and an `icon` of the toolkit. In the Project panel they get their tile and their
  filter. A `.json`, `.txt` or `.md` alone, and an ending that another kind of file has, are refused: the Console says
  why. The kind goes when the file of the editor goes.
- **`new`** is what a new file holds. With it, the Project panel has **New** and each folder's menu "New Recipe".
- **`format: "text"`** makes `ctx.doc` the whole text, for files that are not JSON; change it with `ctx.replace(text)`.
- **`schema`** (optional) is a JSON Schema of the project. The places that do not fit are listed above the editor, each
  with a jump to it, and the file can be saved with them.

**The document** is the editor's, not the script's: a script that fails or is changed loses nothing. `ctx.doc` is the
file as parsed, read only, and only `on` changes it:

- `ctx.edit(path, value)` sets what is at a JSON Pointer (and adds it where there is nothing; `-` is the end of a list),
  `ctx.edit(path)` removes it, and `ctx.edit([{ op, path, value }])` makes several `add`, `replace` or `remove` at once.
  All of them or none: one that cannot be made throws and says why.
- `ctx.replace(value)` takes the whole new document and records what differs.
- JavaScript has one kind of number. `ctx.edit` and `ctx.replace` refuse `NaN`, `Infinity` and a whole number over 2^53,
  which it does not hold exactly (write a large id as text), and say where it is. Such a number that is already in the
  file stays as it is when what you write has it at the same place, and so does the `.0` of a number that had one.
  A list with two such numbers that JavaScript cannot tell apart is changed element by element, by path: written whole,
  it is refused.
- One event is one step of Undo; a drag, from its first `change` to its `commit`, is one. `ctx.edit(path, value,
  { gesture: "move" })` joins the events that carry the same name while the pointer is down. A tab keeps 200 steps and
  64 MB of them: the oldest go first, the newest one stays however large it is.
- `ctx.file` is `{ path, name, readOnly }` and `ctx.errors` the schema's `{ pointer, message, hint }`.

`view`, `rows`, `on`, `state`, `open` and `capabilities` are those of a window (without `capabilities`: `read` and
`state`; saving the file needs none of them). Ask only for the rows in sight, as above: a large file then makes no more
widgets than a small one. Without a `view`, when it fails, or with **Fields** chosen in the tab, the document is a tree
of fields made from the schema.

**A tab** edits one file, and each file has its own: its mark when it is not saved (in the Project panel too), its Undo
and Redo, and its Save (Ctrl/Cmd+S in the tab). The file keeps its indentation, line ends and byte order mark. Closing a
tab, the editor or the project with changes asks. A file changed outside is read again when the tab has no changes;
when it has, the tab asks **Keep mine** or **Take theirs**, and **Compare** lists what differs. A file deleted or renamed
outside is not written again unless you say so. In a project that is not trusted the script does not run and the fields
edit the file. A file may have 16 MB and 128 levels, and 32 files may be open.

Nothing of `tools/` goes into an exported game; the documents travel as any file of the project does.

## The list, and two for one

**Settings > Editor extensions** (under Project) lists every file of `tools/` that adds to the editor: its kind, what it
is for, what it asks to do and its state (on, turned off, failed with the mistake, waiting for trust, waiting for
**Allow**, replaced by another file). Each has **Open file**, **Reload** (it is read and run again) and **Turn off** or
**Turn on**, which is for you, not for the project. `editor.extensions` returns the same to an agent.

Two files can answer the same thing. One of them is used, by one rule for every kind: among those that are on, the one
the project chose, or else the first by name.

| Two | that share | say so |
|---|---|---|
| controls | a target (`MeshRenderer`, `MeshRenderer.color`, `scripts/a.js#speed`) | in the component's section |
| actions | a title, offered at once in one menu | in that menu: **Two called "Polish": use b.js** |
| drawings | a title | in **View > Project drawings** |
| file editors | an ending | in the panel of a file of that ending |

Two actions of one title conflict only in a menu that offers both (their `where`); their `when` is not looked at, since
it is known only by running it. A file that is open with unsaved changes stays in the tab of the editor it has when
another editor is chosen: save it or close the tab to open it with the chosen one.

Each can also be chosen in Settings > Editor extensions. The choice is kept with the project, in `factoria.json`, under
`editor.chosenExtensions`, by group (`inspector`, `actions`, `scene`, `editors`) and by what is shared:

```json
{ "editor": { "chosenExtensions": {
  "inspector": { "MeshRenderer": "surface" },
  "editors": { ".quest.json": "quest" } } } }
```

## Agents

`editor.extensions` returns every file with its state, and the pairs with which one is used. `editor.ui.list` (panel `inspector`) shows what a control draws, with ids that stay the same; `editor.ui.press`, `set`
and `type` work on it with the agent's rights, and never cut a person's edit. An action is pressed by its name,
`action:<file name>`, in an open menu: `editor.ui.press` with `{"id": "tree:<entity id>", "button": "menu"}` opens a
row's. An agent chooses between two files with the **Use** buttons of Settings > Editor extensions, or the action menu's
entry: that writes `factoria.json`, so it needs `writeProject`. Turning a file off or on there is the person's own
setting and needs `writeAnywhere`; **Open file** is the person's. Nothing turns on again what the person turned off
without `writeAnywhere`: not **Turn on** in a window or a file's tab, **View > Project drawings** or **Show the
project's control**. `editor.ui.list` says `needsCapability` on an entry this caller may not press.

In the panel `viewport`, `editor.ui.list` shows the handles of the scene and the armed brush. `editor.ui.set` gives a
handle a world point (an axis handle also takes the distance along its axis from its entity) and the brush the points of
one stroke, `[[x, y, z], ...]`, 256 at most; each is one Undo step. A point of a stroke gets its entity and tile cell as
the pointer's would, so it has to show in the view over something `brush.on` names; if not, the call is refused. The
brush's button is pressed with `editor.ui.press`. While a person holds a handle or draws a stroke, an agent's move is refused.

A file of a file editor is opened with `editor.ui.press` on `proj:file:<path>` and `times: 2`, and its tab is read and
pressed like the rest. Saving needs the caller's `writeProject` and keeps to the folders its chat holds. **Keep mine**,
**Take theirs**, **Write it back**, **Don't save** and **Allow** are the person's.
