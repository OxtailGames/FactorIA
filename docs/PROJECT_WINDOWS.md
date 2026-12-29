# Windows of the project in the editor

A file `tools/windows/<id>.js` is a window of the editor made by the project: a level checker, a board of the game's
data, a button that does in one press what takes ten by hand. The `<id>` is the file's name (letters, digits, `_`, `-`
and `.`, at most 64). It opens from the Panels menu and the search field, under the project's group, and docks like any
other panel; the layout remembers it. Agents see it and press it with `editor.ui.*`.
A project's own controls in the Inspector and its own actions in the menus are in
[EXTENDING_EDITOR.md](EXTENDING_EDITOR.md).

The other files of `tools/` are command tools (`factoria docs extending`); those under `tools/windows/`, `tools/inspector/`,
`tools/actions/` and `tools/scene/` are not loaded as tools, and no file of `tools/` goes into an exported game.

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
