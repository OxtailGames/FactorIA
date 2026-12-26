# The interface for agents: `editor.ui.*`

An agent that works inside the editor can use its interface as a person does: read what is on screen, press, type,
wait and take a picture. Prefer the commands that edit the project (`scene.set_component`, `asset.write_file`...):
they are faster and say what they did. `editor.ui.*` is for what only the interface does, and to check what the person
sees.

The commands exist in an open editor window, for its AI chats and for the CLI agents they run (each chat's MCP
endpoint). They answer after the editor's next frames, so a caller that cannot wait (the Console) is told
`unavailable`.

| Command | What it does | Capabilities |
|---|---|---|
| `editor.ui.list` | What is on screen: id, role, name, value, state and rect of each widget, by panel, role, name or id, a page at a time | read |
| `editor.ui.press` | A click (or a double click, or the context menu) | all an AI builder has |
| `editor.ui.type` | Text into a field; `clear` empties it first, `"\n"` is Enter | all an AI builder has |
| `editor.ui.set` | The value of a slider, a choice or a box of the toolkit | all an AI builder has |
| `editor.ui.wait` | Until a widget is shown, present, absent, enabled, disabled or holds a value, or a dialog is open or gone | read |
| `editor.ui.screenshot` | A picture of the window, a panel or a widget; with `path`, a PNG in the project | read (`path`: writeProject) |

"All an AI builder has" is `state`, `writeProject`, `network`, `process` and `spend`: a button can set any of them
going. A reviewer role can look and wait, not act. A press is made with the person's rights: it is not held to the
folders an AI run is limited to (`limits.folderLocks`), and what it changes is not counted as that run's changes.

```
editor.ui.list {"panel":"toolbar"}
editor.ui.press {"id":"toolbar:panels"}
editor.ui.wait {"id":"tree:filter"}
editor.ui.type {"id":"tree:filter","text":"door","clear":true}
editor.ui.screenshot {"panel":"hierarchy"}
```

## Ids and what is listed

The frame and everything built on the editor's toolkit give their own ids, roles and values. The panels not yet
rebuilt on it (most of them) give role `legacy`: the id is the name of the widget (`insp:add`), with its panel. Those tell no value, except a text field while it has the
keyboard, and take no `set`: type into them or press them.

Only what is drawn is listed. A closed panel, a tab behind another and a folded section have nothing to list: open
them first (the Panels button, `toolbar:panels`, finds a panel by name). The long lists of the toolkit give the rows
in sight; pressing the id of a row further down scrolls to it. A widget a panel has scrolled out of view is listed
with `shown: false`, and a press scrolls to it.

## Errors

Each one says what stands in the way:

| Code | Why | What to do |
|---|---|---|
| `not_found` | No widget of that id is on screen | The hint gives the ids meant, or the panel to open |
| `blocked` | Off (with its reason), covered (by what), behind a dialog, or it took no keyboard | Answer the dialog, close what covers it |
| `needs_person` | Only the person does it (below) | Ask the person |
| `timeout` | What `wait` waited for did not happen | The hint says what was there instead |
| `unavailable` | No window, a caller that cannot wait, or the picture cannot be read | See the message |

While a dialog is open nothing outside it is scrolled to or pressed. `wait` takes `timeoutMs` (5 s unless said, one
minute at most) and costs no frame while it waits: a still editor stays still.

## What only a person presses

A press never answers a question that is the person's. Such items are listed with `needsPerson` and its reason, and a
call on them is refused:

- Project trust: what a project may run on this computer.
- Money: approving an AI's asset, paying a review, an image provider's generation.
- The AI settings and roles: what the AIs may do and spend.
- What leaves the computer: the consent and settings of feedback sharing, sending a report.
- Installing: setting up the computer's tools, updating the editor.
- Creating a signing key.
- Confirming a deletion (a project, a file, a memory, a report, a column, a time-bar mark), discarding unsaved work
  and replacing a file with another.
- Every button the toolkit paints as dangerous.
- Sending a message to an AI: Enter in the assistant's box or in the field at the bottom, and the row that asks it.
- Enter while any dialog is open.
- Typing into a password or key field. Its value and length are never listed, and pictures paint over it.

The way out of those questions (Cancel, Close) is open to agents.

## What it cannot reach

- The menu bar of the system on macOS, and the system's file and folder dialogs. Use the command that does the thing,
  or ask the person.
- A widget that no panel records by name, among the ones still drawn with ImGui: the Console's command line and the
  export folder field are two.
- A window whose opener is none of the above.
- A minimised or wholly covered window draws nothing, so it gives no picture.
