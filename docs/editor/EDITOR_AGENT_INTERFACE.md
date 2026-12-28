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
| `editor.ui.type` | Text into a field that takes it; `clear` empties it first, `"\n"` is Enter | all an AI builder has |
| `editor.ui.set` | The value of a slider, a choice or a box of the toolkit | all an AI builder has |
| `editor.ui.wait` | Until a widget is shown, present, absent, enabled, disabled or holds a value, or a dialog is open or gone | read |
| `editor.ui.screenshot` | A picture of the window, a panel or a widget; with `path`, a PNG in the project | read (`path`: writeProject) |

"All an AI builder has" is `state`, `writeProject`, `network`, `process` and `spend`: a button can set any of them
going. A reviewer role can look and wait, not act.

`path` of `screenshot` ends in `.png`, stays inside the project, respects the folder locks of other chats and is never
written over a file that is not a PNG.

## What a click is held to

A click is not a way round the permission system:

- While another chat or run holds a folder lock (`limits.folderLocks`), `press`, `type` and `set` are refused
  (`folder_locked`, with the folder and who holds it): the editor cannot know what a control will write. Checked when
  the call starts, again before the pointer goes down or the text is fed, and again before it is released, which is
  what clicks. Write with the command for that folder instead.
- A role that lacks a capability a control needs is refused (`capability_denied`): a setting of the user needs
  `writeAnywhere`.
- What the click sets going is run with the caller's capabilities: the frames that take the input and build the panels
  run under them, so a command a panel runs there is refused what the role is refused.
- What those frames write is the run's: the commands the panels run are held to the folder locks and noted, and the
  files they save and their changes of the open scene go to that run's change list. Revert of that chat undoes them;
  Revert of another chat whose run overlapped does not.
- A call given up or cancelled between the press and the release cancels the press: nothing is clicked.

Not covered: work a panel starts and finishes later (a later frame, a background job) is checked against neither the
capabilities nor the locks, and shows in a run's changes only as any change made in the project while it is on. A
caller with no chat behind it has no run and no checkpoint. The user's own settings are not project files.

```
editor.ui.list {"panel":"toolbar"}
editor.ui.press {"id":"toolbar:panels"}
editor.ui.wait {"id":"tree:filter"}
editor.ui.type {"id":"tree:filter","text":"door","clear":true}
editor.ui.screenshot {"panel":"hierarchy"}
```

## Ids and what is listed

The frame and everything built on the editor's toolkit give their own ids, roles and values. The panels not yet
rebuilt on it (most of them) give role `legacy`: the id is the name of the widget (`insp:add`), with its panel. Those
tell no value, except a text field while it has the keyboard, and take no `set`: press them, or type into the ones
listed with `takesText`. A widget of several numbers in one row, or a number with step buttons that is not listed so,
takes no `type`: use the command that sets the value.

`type` clicks a panel's widget with Ctrl (Command on a Mac) held: a slider or a dragged number opens for typing with
the value it had, and takes the one typed at Enter (`"3.5\n"`).

Only what is drawn is listed. A closed panel, a tab behind another and a folded section have nothing to list: open
them first (the Panels button, `toolbar:panels`, finds a panel by name). The long lists of the toolkit give the rows
in sight; pressing the id of a row further down scrolls to it. A widget a panel has scrolled out of view is listed
with `shown: false`, and a press scrolls to it.

## Errors

Each one says what stands in the way:

| Code | Why | What to do |
|---|---|---|
| `not_found` | No widget of that id is on screen | The hint gives the ids meant, or the panel to open |
| `blocked` | Off (with its reason), covered (by what), behind a dialog, takes no text or value, or it took no keyboard | Answer the dialog, close what covers it |
| `needs_person` | Only the person does it, or nobody has classified the control (below) | Ask the person, or use the command |
| `folder_locked` | Another chat holds a folder lock | Use the command that writes there, or wait |
| `capability_denied` | The role lacks what the control needs | Ask the person |
| `cancelled` | The run was cancelled or the call given up; nothing more is fed | |
| `timeout` | What `wait` waited for did not happen | The hint says what was there instead |
| `unavailable` | No window, a caller that cannot wait, or the picture cannot be read | See the message |

While a dialog is open nothing outside it is scrolled to or pressed. `wait` takes `timeoutMs` (5 s unless said, one
minute at most) and costs no frame while it waits: a still editor stays still.

## What only a person presses

An agent may use a control only when it is classified as an agent's
(`tools/editor/src/agent_ui_person.cpp`); one nobody has classified is the person's. Fields, choices, tabs and tree
rows of the toolkit are open unless the table says otherwise; its buttons, menu items and links are not until listed.
A test fails when a panel records a name the table does not classify.

The person's controls are listed with `needsPerson` and its reason, and a call on them is refused:

- Project trust, and everything that approves, grants or configures what the AIs may do: the AI settings and roles,
  releasing a lock, approving or declining an asset, reverting a run.
- Money: paying a review or a retrospective, an image provider's generation.
- What leaves the computer: publishing and uploading an export, the consent and settings of feedback sharing, sending
  a report.
- Keys, passwords and sign-in.
- Installing and updating, and running a program on the computer. That includes the JDK and Android SDK folders of
  the Android page: an export runs the programs in them.
- Whatever opens a file or folder dialog of the system (it would stop the editor until somebody closed it).
- Deleting for good, discarding unsaved work, replacing or overwriting a file. That includes a save or run button
  while the panel is set to write over one (an overwrite box ticked, a CSV import that replaces the table).
- Making or opening another project.
- Resetting the arrangement of the panels.
- Every button the toolkit paints as dangerous, and the confirm button of a dialog that nobody classified.
- Sending a message to an AI: Enter in the assistant's box or in the field at the bottom, and the row that asks it.
  The rows of that field that run a menu command are refused too: press the menu's own item.
- Enter while any dialog is open.
- Typing into a password or key field. Its value and length are never listed, and pictures paint over it.

The way out of those questions (Cancel, Close) is open to agents.

Some buttons that take something away are an agent's all the same, because what they change is the scene alone and one
Undo step gives it back: the Inspector's **Reset to defaults** and **Paste values** of a component, and Remove, and in
the Graph panel the deleting of a node, a parameter or a texture.

`type` checks before each step (select all, delete, the text, Enter) that the keyboard is still on the field and that
no dialog opened or closed; otherwise it stops and says how much was typed.

## What it cannot reach

- The menu bar of the system on macOS, and the system's file and folder dialogs. Use the command that does the thing,
  or ask the person.
- The Console's command line (and the completions under it): what is typed there runs as the person's own, so an agent
  calls the command itself. The rest of the Console, its lines and filters, it can read and use.
- A widget that no panel records by name, among the ones still drawn with ImGui: the export folder field is one.
- A window whose opener is none of the above.
- A minimised or wholly covered window draws nothing, so it gives no picture.
