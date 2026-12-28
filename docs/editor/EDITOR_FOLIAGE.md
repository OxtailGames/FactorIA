Part of [EDITOR.md](../EDITOR.md): The foliage tool: a brush on the selected Foliage.

# Editor: foliage tool

## Foliage tool

The tool is a section of the Inspector, **Foliage tool**, above the components whenever ONE entity with a `Foliage` component is selected.
Panels > Foliage tool (and the quick open) shows the Inspector, brings the section into view and arms the mode used last; with something else
selected it selects the only entity with a `Foliage`, or says what to select. While a mode is on the viewport paints on the terrain instead
of selecting and moving: the gizmo is off, a click and drag is a brush stroke, and a line over the viewport says which tool has the mouse. It
is the editor's face of `foliage.paint`, `foliage.scatter` and `foliage.clear` (docs/BIG_WORLDS_TERRAIN.md, "Foliage commands"). The ground
is the terrain of the Foliage's `ScatterRule.terrain`, else the entity itself when it has a `Terrain3D` (a terrain with a Foliage on it),
else its parent; a Foliage with none says what to set. Edit mode only. Only one viewport tool is on at a time.

A mode is given up by clicking it again, by another selection, by Escape (during a stroke Escape only takes the stroke back), by Play, by
closing the Inspector and by another viewport tool. A stroke in progress is taken back when the editor window loses the focus.

- **Add / Remove.** Add plants instances by the rules of the ScatterRule (slope, height, layers, spacing); Remove erases the ones inside the
  brush. Hold Ctrl (Cmd on a Mac) while you stroke to do the other one: the same key as the terrain
  tool's (ImGui swaps Cmd and Ctrl on a Mac, and Ctrl+click is a right click there, which a stroke never sees).
- **Brush.** Radius in metres (`[` and `]` with the mouse over the viewport or after a press in the section, never while a number is typed), the density (the ScatterRule's, or its own slider in instances per square
  metre; an add stroke never puts two instances closer than half the average gap, so painting a spot twice does not stack them) and the mesh
  (every mesh of `Foliage.meshes`, or one: add plants only it, remove erases only it). A ring on the ground follows the relief: green for add,
  red for remove.
- **Scatter all** fills the whole Foliage from its ScatterRule (it replaces the instances there are) and **Clear** empties it; Clear asks first
  (the first click arms it, the second clears). Each is one undo step.
- **A stroke is one undo step.** The stamps are sent as a few `foliage.paint` pieces that share one step of the Foliage's history
  (`continueStroke`) and the release records one editor undo entry (`foliage.undo` on Ctrl+Z, `foliage.redo` on Ctrl+Shift+Z). Esc during a
  stroke takes it back and records nothing. A click that misses the terrain (the sky, another object) keeps the Foliage selected and the tool on.
- **What it costs.** Every piece rewrites the WHOLE instances file (52 MB at 2,000,000 instances), so the pieces are rate-limited: one every
  0.2 s, or every twice the time the last one took when that is longer, with what the mouse drew meanwhile going in the next one (up to 512
  stamps). A big Foliage paints in jumps a few times a second; the release sends what is left. `foliage.paint` also refuses a call whose
  stamps visit more than 16.7 million grid cells ((2 r sqrt(density) + 2)^2 each): an add piece therefore carries fewer stamps when the
  radius and the density are big (at least one), the density slider stops where one stamp of the brush's radius stops fitting (the section
  says where), and a ScatterRule whose density is too high for the radius shows a warning and the radius it allows.
- **The history is bounded.** A Foliage keeps its last 64 edits / 128 MB, and all of them together 512 MB (the one edited longest ago clears
  first). When a step goes, the editor takes the undo rows of it out of the list and a toast says how many and names those limits. Editing the
  instances file or the Foliage's meshes outside the commands clears that Foliage's history the same way. A Foliage that was deleted
  loses its history at the next foliage command (the result lists it in `historiesPruned`): the editor takes its undo rows out of the
  lists quietly, with no toast, so Undo of the delete brings back the entity and no row that would fail.
