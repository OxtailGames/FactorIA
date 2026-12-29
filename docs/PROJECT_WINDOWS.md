# Windows of the project in the editor

A file `tools/windows/<id>.js` is a window of the editor made by the project: a level checker, a board of the game's
data, a button that does in one press what takes ten by hand. The `<id>` is the file's name (letters, digits, `_`, `-`
and `.`, at most 64). It opens from the Panels menu and the search field, under the project's group, and docks like any
other panel; the layout remembers it. Agents see it and press it with `editor.ui.*`.
A project's own controls in the Inspector and its own actions in the menus are in
[EXTENDING_EDITOR.md](EXTENDING_EDITOR.md).

The other files of `tools/` are command tools (`factoria docs extending`); those under `tools/windows/`, `tools/inspector/`
and `tools/actions/` are not loaded as tools, and no file of `tools/` goes into an exported game.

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

## How it runs

- Each open window has a JavaScript runtime of its own on a thread of its own, apart from the game's: Play, rewind and
  Stop never touch it, and it sees the game only through commands. Closing the panel ends it.
- Saving the file reloads the window. A file that goes away leaves its panel with a sentence saying so, until it comes
  back.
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

## Limits and mistakes

- **Limits**: for one event 5 s of processor time, 128 MB of memory, a tree of 5,000 nodes, 32 deep, 64 KB a text. A
  window at work for half a second says so and offers Stop; a mistake stops that window only, with the file and line.
