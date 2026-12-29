# Windows of the project in the editor

A file `tools/windows/<id>.js` is a window of the editor made by the project: a level checker, a board of the game's
data, a button that does in one press what takes ten by hand. The `<id>` is the file's name (letters, digits, `_`, `-`
and `.`, at most 64). It opens from the Panels menu and the search field, under the project's group, and docks like any
other panel; the layout remembers it. Agents see it and press it with `editor.ui.*`.
A project's own controls in the Inspector and its own actions in the menus are in
[EXTENDING_EDITOR.md](EXTENDING_EDITOR.md).

The other files of `tools/` are command tools (`factoria docs extending`); those under `tools/windows/`, `tools/inspector/`,
`tools/actions/`, `tools/scene/` and `tools/editors/` are not loaded as tools, and no file of `tools/` goes into an
exported game. Settings > Project lists every one of them with its state, and `editor.extensions` returns that list.

## Start one

`factoria call project.new_window '{"name": "level_check"}'` writes `tools/windows/level_check.js`, a window that runs
as it is (the entities of the open scene, with a Refresh button); `title` names it, `dryRun` returns the text without
writing. `project.new_tool` does the same for a command tool `tools/<name>.js` (letters, digits and `_`; `summary`
says what it is for). Neither writes over a file that is there. In the editor, **New window...** (the last entry of
the project's group in Panels, and in the search of actions) asks for the name, writes the file, opens its panel and
opens the file in your text editor; an agent that presses it gets the panel, and no program is started for it.

`factoria api --dts --project .` writes `types/factoria.d.ts` with the module `factoria:window`: `Ctx`, `Event` and a
type for every kind of node with its properties, made from the same table the editor checks a tree against (and the
types of [controls and actions](EXTENDING_EDITOR.md)). Put it on
a function to have it checked and completed: `/** @param {import("factoria:window").Ctx} ctx */`.

## The file

```js
export default {
  title: { en: "Coins", es: "Monedas" },   // or a plain text; written as a literal so the menu knows it
  minSize: [320, 200],                      // points, optional
  capabilities: ["read", "state", "writeProject"],
  state: { said: "" },                      // copied for each window
  open(ctx) {},                             // optional: once, before the first view
  view(ctx) {                               // the window as data; called after each event
    return { kind: "column", id: "root", props: { gap: 8 }, children: [
      { kind: "textField", id: "name", name: "Name", props: { value: "coin" } },
      { kind: "button", id: "add", name: "Add a coin" },
      { kind: "text", id: "said", props: { text: ctx.state.said } },
    ] };
  },
  on: {
    add(event, ctx) {                       // event: { id, path, event, value }
      const made = ctx.call("scene.spawn", { entity: { name: ctx.values.name || "coin" } });
      ctx.state.said = "Added " + made.id;
    },
  },
};
```

- **The tree** is the toolkit's tree from data: nodes with `kind`, `id`, `name`, `props` and `children`, the kinds and
  properties of the editor's own widgets. A wrong node shows in its place with what is wrong and is written to the log
  with the window, the node's path and how to fix it.
- **Events** go to `on[path]`, else `on[id]`, else `on["*"]`; `on` may also be one function. A path is the ids from the
  root (`root/add`).
- **`ctx.state`** is what the window keeps while it is open. **`ctx.values`** holds what the person typed or chose, by
  the widget's path and by its id; the typed values stay when the file is saved and the window reloads.
- **`ctx.call(name, args)`** (also `fa.call`) runs a command and returns its result; a refusal throws an error with a
  `hint`.
- **`ctx.post(id, value)`** (in `open` and in the handlers of `on`) sends the window an event of its own, `event:
  "post"`, to `on[id]`, after the tree of this one is shown. It is how a long job runs in parts: each part is drawn
  before the next, the person's presses (a Stop) come in between, and the parts are one Undo step with the event that
  started them. One id per event is kept once (the latest value), at most 16 ids, and a window that posts to itself
  100,000 times in a row is stopped. In a control of the Inspector the selection may have changed by then: what is on
  `ctx` is what is selected when the handler runs.
- **Imports** are relative (`./words.js`) and stay inside the project; a link that leads out of it is refused. Helpers
  live in a subfolder of `tools/windows/`, which is not listed as a window.
- **`capabilities`** is the most the window's commands may do. A window that declares none gets `read`, `state` and
  `writeProject`; `["read"]` is enough for one that only shows things.

### Long lists

A `list` given `"count": 100000` declares the rows in sight and asks for them. Say how they are made, under the list's
path or id:

```js fragment
rows: { things(first, count, ctx) { return names.slice(first, first + count); } },
view: () => ({ kind: "list", id: "things", name: "Things", props: { count: names.length } }),
```

A row is a text or `{ "name": ..., "icon": ... }`. The event of such a list tells the chosen row's place as a number.

## Try it without the editor

`window_test.*` opens a window in a test or for an AI: no editor, the same runtime, the same toolkit.

| Command | What it does |
| --- | --- |
| `window_test.open {window}` | loads it; `answers` gives stand-in results for commands that are not to run |
| `window_test.read {window, role?, name?}` | its tree by role and name, with what is wrong and at which line |
| `window_test.press {window, id}` or `{window, role, name}` | a press; returns the commands it called |
| `window_test.type {window, role, name, text, submit?}` | replaces a field's text |
| `window_test.set {window, id, value}` | a slider, a number, a switch, a choice |
| `window_test.close {window}` | closes it |

Its commands run for real on the engine that runs them, with the rights of who drives it, no wider than the window
declares. A `factoria test` file has the rights `{read, state}`:

```js fragment
import { test, expect } from "factoria:test";
import { fa } from "factoria";

test("the checker finds the coin under the floor", () => {
  fa.call("scene.spawn", { entity: { name: "sunk", tags: ["coin"], components: { Transform: { position: [0, -5, 0] } } } });
  fa.call("window_test.open", { window: "level_check" });
  const pressed = fa.call("window_test.press", { window: "level_check", role: "button", name: "Check" });
  expect(pressed.calls[0].command).toBe("scene.list_entities");
});
```

An AI that makes a window goes: write the file (`project.new_window`, then `fs.edit`), `window_test.open` and read
`errors` (a wrong kind or property, a node without `id`: each says "Did you mean" with the file and line),
`window_test.read`, then `press` and `type` by role and name and look at `calls` and `warnings` (a press that ran no
handler while an `on` key close to it matches no widget: "Did you mean" with the file). An answer tells the last 1000
calls. In the editor, a command that a window in a test runs for an assistant's chat is not in what that chat's Revert
gives back, nor held by its file locks: give the commands that write files a stand-in in `answers`. One `factoria session` or `factoria mcp` keeps the window open from one call to the next. With the editor
running, open the panel from Panels (`editor.ui.press`) and look at it with `editor.ui.screenshot`.

## Three examples

The tests of the engine run these three as they are written here.

### A level checker

`tools/windows/level_check.js`: what is wrong with the open scene, and a button that repairs one kind of it.

```js
const lost = (e) => e.tags.includes("coin") && e.position && e.position[1] < 0;

/** @param {import("factoria:window").Ctx} ctx */
function check(ctx) {
  const all = ctx.call("scene.list_entities", { limit: 10000 }).entities;
  const found = all.filter(lost).map((e) => ({ id: "low:" + e.id, name: e.name + " is under the floor" }));
  if (!all.some((e) => e.tags.includes("player"))) found.push({ id: "player", name: "Nothing has the tag player" });
  ctx.state.found = found;
  ctx.state.said = found.length ? "Problems: " + found.length : "All is well";
}

export default {
  title: "Level check",
  capabilities: ["read", "state"],
  state: { found: [], said: "" },
  open: check,
  view: (ctx) => ({ kind: "column", id: "root", props: { padding: 12, gap: 8 }, children: [
    { kind: "row", id: "bar", props: { gap: 8 }, children: [
      { kind: "button", id: "check", name: "Check" },
      { kind: "button", id: "lift", name: "Lift the coins",
        props: { enabled: ctx.state.found.some((p) => p.id.startsWith("low:")), reason: "No coin is under the floor" } },
    ] },
    { kind: "text", id: "said", props: { text: ctx.state.said } },
    { kind: "list", id: "found", name: "Problems", props: { items: ctx.state.found, grow: 1 } },
  ] }),
  on: {
    check(event, ctx) { check(ctx); },
    lift(event, ctx) {
      const low = ctx.call("scene.list_entities", { tag: "coin", limit: 10000 }).entities.filter(lost);
      const entities = low.map((e) => ({ id: e.id, fields: { position: [e.position[0], 0, e.position[2]] } }));
      ctx.call("scene.set_components", { component: "Transform", entities });
      check(ctx);
    },
  },
};
```

### A table of 100,000 rows

`tools/windows/items.js`: only the rows in sight are made. The data is made here; yours may come from a file, with
`JSON.parse(ctx.call("fs.read", { path: "data/items.json" }).content)`.

```js
const items = Array.from({ length: 100000 }, (_, i) => ({ name: "item " + i, price: (i * 37) % 997 }));
const at = (ctx, row) => (ctx.state.shown ? ctx.state.shown[row] : row);

export default {
  title: "Items",
  capabilities: ["read"],
  state: { shown: null, chosen: "" },   // shown: the places of the items found, or null for all
  view(ctx) {
    const count = ctx.state.shown ? ctx.state.shown.length : items.length;
    return { kind: "column", id: "root", props: { padding: 12, gap: 8 }, children: [
      { kind: "textField", id: "find", name: "Find", props: { search: true, placeholder: "name" } },
      { kind: "text", id: "count", props: { text: count + " of " + items.length } },
      { kind: "list", id: "table", name: "Items", props: { count, grow: 1, placeholder: "Nothing has that name" } },
      { kind: "text", id: "chosen", props: { text: ctx.state.chosen } },
    ] };
  },
  rows: {
    table(first, count, ctx) {
      const rows = [];
      for (let row = first; row < first + count; row++) {
        const item = items[at(ctx, row)];
        if (item) rows.push(item.name + " · " + item.price);
      }
      return rows;
    },
  },
  on: {
    find(event, ctx) {
      if (event.event !== "change" && event.event !== "commit") return;
      const words = String(event.value).toLowerCase();
      ctx.state.shown = words ? [] : null;
      if (words) items.forEach((item, i) => { if (item.name.includes(words)) ctx.state.shown.push(i); });
    },
    table(event, ctx) {
      const item = items[at(ctx, event.value)];
      if (event.event === "commit" && item) ctx.state.chosen = item.name + " costs " + item.price;
    },
  },
};
```

### A batch job with progress

`tools/windows/resize.js`: every coin gets the size of the slider, 50 at a time, with a bar that fills and a Stop.

```js
const PART = 50;

export default {
  title: "Resize the coins",
  capabilities: ["read", "state"],
  state: { left: [], done: 0, total: 0, size: 2 },
  view(ctx) {
    const { left, done, total, size } = ctx.state;
    const busy = left.length > 0;
    return { kind: "column", id: "root", props: { padding: 12, gap: 8 }, children: [
      { kind: "slider", id: "size", name: "Size", props: { value: size, min: 0.5, max: 4, step: 0.5, enabled: !busy } },
      { kind: "row", id: "bar", props: { gap: 8 }, children: [
        { kind: "button", id: "start", name: "Start", props: { enabled: !busy } },
        { kind: "button", id: "stop", name: "Stop", props: { enabled: busy } },
      ] },
      { kind: "progress", id: "progress", name: "Progress", props: { value: total ? done / total : 0 } },
      { kind: "text", id: "said", props: { text: done + " of " + total + " coins" } },
    ] };
  },
  on: {
    size(event, ctx) { ctx.state.size = event.value; },
    start(event, ctx) {
      const coins = ctx.call("scene.list_entities", { tag: "coin", limit: 100000 }).entities;
      Object.assign(ctx.state, { left: coins.map((e) => e.id), done: 0, total: coins.length });
      ctx.post("part");
    },
    part(event, ctx) {
      const part = ctx.state.left.splice(0, PART);
      if (!part.length) return;   // stopped
      const scale = [ctx.state.size, ctx.state.size, ctx.state.size];
      ctx.call("scene.set_components", { component: "Transform", entities: part.map((id) => ({ id, fields: { scale } })) });
      ctx.state.done += part.length;
      if (ctx.state.left.length) ctx.post("part");
    },
    stop(event, ctx) { ctx.state.left = []; },
  },
};
```

## How it runs

- Each open window has a JavaScript runtime of its own on a thread of its own, apart from the game's: Play, rewind and
  Stop never touch it, and it sees the game only through commands. Closing the panel ends it.
- Saving the file reloads the window. A file that goes away leaves its panel with a sentence saying so, until it comes
  back.
- **Double clicks**: a button's handler gets two `press` events and no `doubleClick`; other widgets get the
  `doubleClick` too.
- **Events that wait**: a window busy with many drops the newest ones, and a reload drops those not yet run; the log
  says so once. A `commit` is never dropped.
- **Undo**: what one event changes in the scene, the project files its commands write or delete, and its `assets.move`
  is one step. What `game.step`, `game.input` and `project.test` do is not part of it. A change the person makes between
  two commands of one event parts it into two steps. A command that changes more than 4 MB or 256 files of files has
  those files left as they are by Undo (the log says so). A file changed by someone else since is left as it is. What a
  command writes outside the engine's file functions, or from a thread of its own, is not brought back.
- **Trust**: a project nobody trusted runs no window that asks for more than `["read", "state"]` (so a window that
  declares no capabilities does not run), and no command of a window may do more. Trust the project in the editor to
  run the others. Taking the trust back, or a changed file that ends a version trust, holds for the next command of the
  open windows.
## What a changed file may do

A window that asks for more than an agent gets (`writeAnywhere` or `publish`) runs with all of it while its file, and
what it imports, is the text the editor found when the project was opened. When the text changes, or the file is new,
the window gets no more than an agent does, and a bar at the top of its panel names what it asks for. **Allow** gives it,
for that text only: the next edit asks again, whoever made it. Only the person can press Allow. Such a window imports
files by name: a module it did not have when it was looked at is not loaded. Each command has the rights of the text
whose code asks for it, not of what the file holds by then. Trusting the project again counts as opening it: the windows
get the rights their files declare.

## Agents

A press or a typed value from `editor.ui.*` runs the window with the agent's rights, not the person's, also when the
event comes later (the `commit` of a field that loses the focus). Its commands are those of the agent's run: they are
refused where another run holds a folder, that run's Revert undoes what they changed, and once the run ended they are
refused.

## A panel for every tool

A command tool (`tools/<name>.js`, `factoria docs extending`) has a panel `project.<name>` with nothing to write. It
opens from the Panels menu and the search field and shows the tool's name in words, its `summary`, its `description`
behind the "?" button, a form made from `input`, **Run**, the result and the last 20 runs of the session, each of which
can fill the form again. A window `tools/windows/<name>.js` of the same name takes the tool's place: the tool then has
no form of its own.

The schema says what each field is:

| In `input` | In the form |
| --- | --- |
| `string` | a text box; long text with `"format": "text"` or a `maxLength` over 200 |
| `"format": "path"` (or `"x-fa-path": true`) | a path of the project: a file picker, a drop from the Project panel, a button that shows the file |
| `"format": "entity"` | the id of an entity of the scene: a picker, a drop from the Hierarchy, a button that selects it |
| `"format": "color"` | a colour: `"#RRGGBB"` for a `string`, `[r, g, b, a]` for an `array` |
| `"format": "password"` | a masked box. The value goes to one run: it is not kept, not listed, not given to an agent |
| `number`, `integer` | a number box with `minimum`, `maximum`, `multipleOf`; a slider when both limits are at most 1000 apart |
| `boolean` | a switch |
| `enum`, `const` | a list to choose from |
| `array` | rows that are added, removed and moved |
| `object` with `properties` | a group that folds |
| `anyOf`, `oneOf` | a choice of form, then its fields |
| anything else | a box for JSON text, with the error under it |

`title` names a field (else the property's name in words), `description` is its hint and `default` what it starts with
and what its restore button gives back. A box left empty is a value not given. What is typed is checked by the call's
own validator, and each error shows at the field it names. A form keeps what was typed while the project is open, also
when the tool is saved and reloads; what no longer fits the new schema is dropped.

- **Run** (Cmd+Enter or Ctrl+Enter) is one Undo step for everything the run changes, as for a window's event. The tool
  runs on the editor's main thread: a long one holds the editor until it ends, so the panel says it is running before it
  starts, and **Stop** cancels only before that. What it reported with `fa.progress` is listed with the result.
- **Rights**: a person's Run has the rights the tool declares; one pressed through `editor.ui.*` has the agent's. A tool
  whose file changed, or is new, and asks for more than an agent gets waits for the person's **Allow** ("What a changed
  file may do" above). In a project nobody trusted, a tool that asks for no more than `["read", "state"]` runs; the
  others are listed with the reason and **Review and trust...**.
- **Result**: values as text or a table; ids of entities and paths of files are links that select or show them;
  **Copy the result** copies it whole (up to 5 MB). An error shows its message, hint and place (`file:line`, which
  opens), and marks the field it names.
- **For agents**: every field, Run, the result and the runs are in `editor.ui.list`; `editor.ui.set` gives a number or a
  choice, `editor.ui.type` types a text. A field the person typed in is theirs: an agent does not write over it.
- **Sizes**: past 600 fields, 8 levels of nesting or 200 rows of a list, the rest is typed as JSON.

## Limits and mistakes

- **Limits**: for one event 5 s of processor time, 128 MB of memory, a tree of 5,000 nodes, 32 deep, 64 KB a text. A
  window at work for half a second says so and offers Stop; a mistake stops that window only, with the file and line.
