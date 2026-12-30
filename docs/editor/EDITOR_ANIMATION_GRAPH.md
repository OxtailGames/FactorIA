Part of [EDITOR.md](../EDITOR.md): The Graph tab of the Animation panel.

# Editor: animation graph

The **Graph** tab of the Animation panel shows an animation graph as a diagram and edits it. It works on a `*.animgraph.json` file or on the inline
`states` / `transitions` / `layers` of an Animator, for 2D and 3D animators alike ([the graph format](../animation/ANIMATION_GRAPH.md)). Every edit runs the
`animator.*` command an AI would call and is one step of the editor's Undo, so a person and an AI can take turns on the same file.

## Opening a graph

- **Open graph**, the button under the `graph` field of an Animator in the Inspector. With the field empty it opens the entity's inline fields.
- A double click on a `*.animgraph.json` in the Project panel.
- The **Graph** choice of the Animation panel, next to 2D and 3D, then **Open graph** (a list of the project's graph files, found by typing) or
  **Open the graph of** the selected entity.

The panel grows when a graph is opened.

The toolbar above the diagram has the graph that is open (press it to open another), the breadcrumb, **Add state**, **Fit**, **Align**, **Check** and
**Find state**, which finds a state of any layer or machine by name, shows its level and selects it.

## The diagram

States are boxes: a clip state, a blend space (green) or a machine (blue, with a double frame). **entry** points at the state the level starts in,
**any state** holds the transitions that apply whatever plays, and inside a machine **exit** is where it is left from. Arrows are the transitions, with
their condition; several between two states lie side by side, and one that would run over another state bows round it. A graph without positions is laid out by itself (the same way every time); the first node
you move saves the positions in the file's `layout`. The positions of inline fields are kept by the editor only, not written to the scene.

Double click a machine (or Enter) to look inside; the breadcrumb on the toolbar and Escape go back out.

| To | Do |
| --- | --- |
| Pan / zoom | drag with the middle or right button / wheel; **F** or **Fit** shows the whole level |
| Select | click; Ctrl or Shift click adds; drag on the background selects a box; Ctrl+A all states |
| Move | drag, or the arrow keys (Shift: bigger steps) |
| Line up | **Align**: left edges or top edges of two or more states, spread across or down with three or more |
| Add a state | **Add state** or a double click on the background (a list to type in: each kind, and a clip state per clip), a right click, or **N** for a clip state |
| Make a transition | drag from the dot at the right of a node, or **T** and click the target; from **entry** it sets the start state |
| Rename | **F2** |
| Delete | **Del** or Backspace (a state goes with its transitions) |
| Copy, paste, duplicate | Ctrl+C, Ctrl+V, Ctrl+D (Cmd on macOS); the copy is text, so it goes into another graph too |

## The side panel

Beside the diagram, in the tabs **Edit**, **Params**, **Layers**, **Check** and **Live**. It scrolls when the panel is short.

**Edit** shows what is selected.

- A state: name, what it plays (clip, blend space or machine), clip, loop, speed (a number, a parameter or a scaled parameter), `onEnter` / `onExit`
  events, **Set as start**, **New transition to...**.
- A transition: its place in the order (**Try earlier** / **Try later**: the first one that holds is taken), target, `when`, on finish, exit time, and the
  fade with its seconds, curve, frozen pose, sync, offset and which transitions may cut it. The condition shows its error under the text (the column and
  what was expected) and is written only once it parses; Tab completes a parameter name that is partly typed, and the buttons below the box put one in.
- Nothing selected: the start state of the level; for a machine its conditional entry choices and history; on an Animator's inline fields, **Move to a
  graph file** (`animator.extract`).

A blend space is drawn as a ruler (1D) or a plane (2D: cartesian, directional or grid). Drag a point to move it (on a grid its row and column go with
it); drag the background to move the preview point, which shows the weight each clip would have there.

**Params** declares, sets and removes parameters.

**Layers** lists the base machine and the layers over it, with their order, mode, weight and bone mask. Picking a layer shows its machine on the
diagram. The mask is edited as the bone tree of a model: a box is checked, empty or dashed (some of the bones below it are in), with the weight of each
bone next to its name; feather, children, the name patterns and the morph targets are below. A mask with a name is shared by the layers that use it.

**Check** lists what `anim.check` finds; the same findings mark the nodes and arrows. **Show** selects what a finding is about and **Fix** runs the
command it offers. Graphs of up to 64 states (all layers together) are checked when opened and after an edit; bigger ones when you press
**Check now**, and a change drops their findings until you check again.

Every edit made in these forms, a dragged number or blend point included, is one step of Undo. Escape gives up a drag or a value that is being
typed; the window losing the keyboard gives up a drag.

**Live** shows the running machine of one entity that uses the graph (the selected one, when it does): the state and its path, outlined on the diagram,
the fade's progress, the clips and weights, the layers and the last transitions with the reason of each. While the game runs, **Params** holds the live
values (`animator.set`, not saved) and a button per trigger, and the toolbar has **Pause** and **Step**. **Scrub** picks a state, a time and parameter
values and shows what would play there (`animator.scrub`), without touching the game.

A blend space plays on a 3D (glTF) Animator only: a 2D one says so in the console when it enters such a state.

## When it cannot edit

The diagram is read-only while the game runs or when the file is read-only, and says so; every layer can still be looked at. When the file changes on
disk the panel reads it again and says so, and a file that was deleted or renamed leaves the screen. Editing an Animator's inline fields changes the
scene, which has to be saved. A command that refuses an edit leaves the graph as it was and shows the reason and the hint. An edit that
breaks an inline field of an Animator in an open scene is made, and the warning is shown. Undo does not write over a file
that somebody else changed after the edit: it says so, and that step is dropped from the history.
