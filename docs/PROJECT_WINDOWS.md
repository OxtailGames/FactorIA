# Windows of the project in the editor

A file `tools/windows/<id>.js` is a window of the editor made by the project: a level checker, a board of the game's
data, a button that does in one press what takes ten by hand. The `<id>` is the file's name (letters, digits, `_`, `-`
and `.`, at most 64). It opens from the Panels menu and the search field, under the project's group, and docks like any
other panel; the layout remembers it. Agents see it and press it with `editor.ui.*`.

The other files of `tools/` are command tools (`factoria docs extending`); those under `tools/windows/` are not loaded
as tools, and no file of `tools/` goes into an exported game.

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
- **Imports** are relative (`./words.js`) and stay inside the project. Helpers live in a subfolder of `tools/windows/`,
  which is not listed as a window.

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
- **Undo**: what one event changes in the scene, and the project files its commands write or delete, is one step. A
  file changed by someone else since is left as it is. What a command writes outside the engine's file functions, or
  from a thread of its own, is not brought back.
- **Trust**: a project nobody trusted runs no window that asks for more than `["read", "state"]`, and no command of a
  window may do more. Trust the project in the editor to run the others.
- **Limits**: for one event 5 s of processor time, 128 MB of memory, a tree of 5,000 nodes, 32 deep, 64 KB a text. A
  window at work for half a second says so and offers Stop; a mistake stops that window only, with the file and line.
