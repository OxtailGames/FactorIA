# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.77](changelog/0.77.md), [0.76](changelog/0.76.md), [0.75](changelog/0.75.md), [0.74](changelog/0.74.md), [0.73](changelog/0.73.md), [0.72](changelog/0.72.md), [0.71](changelog/0.71.md), [0.70](changelog/0.70.md), [0.69](changelog/0.69.md), [0.68](changelog/0.68.md), [0.67](changelog/0.67.md), [0.66](changelog/0.66.md), [0.65](changelog/0.65.md), [0.64](changelog/0.64.md), [0.63](changelog/0.63.md), [0.62](changelog/0.62.md), [0.61](changelog/0.61.md), [0.60](changelog/0.60.md), [0.59](changelog/0.59.md), [0.58](changelog/0.58.md), [0.57](changelog/0.57.md), [0.56](changelog/0.56.md), [0.55](changelog/0.55.md), [0.54](changelog/0.54.md), [0.53](changelog/0.53.md), [0.52](changelog/0.52.md), [0.51](changelog/0.51.md), [0.50](changelog/0.50.md), [0.49](changelog/0.49.md), [0.48](changelog/0.48.md), [0.47](changelog/0.47.md), [0.46](changelog/0.46.md), [0.45](changelog/0.45.md), [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

## 0.78.0

The animation system grows up: state machines in files that several entities share, with machines inside states, blend spaces
in phase, layers with bone masks, additive clips and aim offsets, all of it built and watched with commands or in the
editor's new Graph tab. Things attach to bones, constraints move helper bones, skins take 8 influences a vertex and are
checked against each platform's budget, and clips move between rigs that rest in different poses.

- **Animation graph files and a fuller `when`.** The Animator's state machine can live in a `*.animgraph.json` file that
  several entities share (`Animator.graph`); inline `params`, `states` and `transitions` add to it or replace by name,
  and saving the file changes the running game. Conditions take `||`, `!` and parentheses besides `&&`, and glTF clips,
  2D clips and 2D layers run the same machine. `validate` now reports what a machine gets wrong without running it: a
  state or clip that does not exist, a transition that can never fire, a `when` it cannot read (with the column) and
  states nothing leads to. One expression changes meaning: `!!x` now means `x` (before, it held whatever `x` was).
- **Blend spaces and phase sync in the 3D Animator.** A state can `blend` clips by one parameter (1d) or two (2d,
  cartesian or directional) instead of playing one `clip`. With `sync` the clips share one phase, measured between sync
  markers (`markers` in 3D clip files and graph files; a clip's foot contacts count when it has none), and a transition
  with `sync` starts its target at the same phase. Events come from the heaviest clip (`"blend": "all"` on an event for
  every clip that weighs), root motion is the weighted sum, `Animator.blendWeights` shows the mix and
  `Animator.blendState` keeps it across a save. `validate` checks blends. 2D clips have no blend spaces yet.
- **Cross-fades of the 3D Animator keep each side's `loop`.** The clip that fades out used to take the `loop` of the state
  entered, so a walk froze at its end under a jump that plays once. A recorded replay that fades between states of
  different `loop` can differ from the one recorded before.
- **The full state machine of the Animator, for 3D and 2D.** A state can be a machine of its own (`states`,
  `transitions`, `entry`, optional `history`, `"to": "exit"` with the parent's `onExit` transitions), up to 8 levels, and
  `Animator.state` is its path (`combo/slash2`). Transitions take `exitTime`, `curve`, `offset`, `interrupt`
  (`none`, `source`, `destination`, `any`) and a fade from the frozen pose; a state's `speed` can follow a parameter and
  play a looping clip backwards, and states have `onExit` next to `onEnter`. `validate` reports machines without an entry
  or that nothing leaves, exit times that never come and transitions that never win. A graph that uses none of this plays
  as before (docs/animation/ANIMATION_GRAPH.md).
- A script that assigns `Animator.state` now enters that state (no fade, with its events); before, the clip that played
  went on.
- Fixed: a fade whose incoming clip does not loop and ends before the fade froze half way.
- Things on bones: the `BoneAttachment` component keeps an entity (a sword, a hat, a hit box) on a bone, rig role or
  socket of a skinned model, through clips, root motion, IK and spring bones, with its own offset, rotation and scale.
  Sockets are named places of a model (`rig.add_socket`, `rig.remove_socket`), stored in `.rig.json` or in the model's
  import settings; `rig.info` also reads `.glb` and `.gltf` files. Scripts read `entity.animator.boneTransform(name)`.
  The editor adds "Attach to bone..." to the Hierarchy, a bone picker to the Inspector, and the gizmo moves what is held
  (docs/animation/ANIMATION_3D_ATTACH.md).
- **Sync markers and generated blends for 3D clips.** `anim3d.sync_markers` marks when each foot lands (from the clip's
  contacts, detected from the motion, or by hand) in a clip file or in a graph file for a glTF animation;
  `anim3d.blend_space` makes the walk, jog and run (or eight-way strafe) clips of a rig and the synced blend that plays
  them; `anim3d.mirror` mirrors a whole clip; the gaits of `anim3d.generate` take a `direction`; `anim3d.set_clip` with
  `stretch` retimes a clip. The editor's 3D animation panel shows the markers on the timeline and edits them, and
  `anim.list`/`anim.check` report them (docs/animation/ANIMATION_3D_BLEND.md).
- **Eight skin weights a vertex.** A skinned mesh may follow up to 8 joints a vertex: `JOINTS_1` / `WEIGHTS_1` are read
  and written, the FBX, USD and VRM importers and USD export keep them, and every pass draws them (shadows, velocity,
  outline, ray tracing, custom materials, CPU skinning). A mesh with 4 or fewer keeps the layout and the cost it had.
  Past 8 the heaviest are kept and `assets.validate_model` says so (`too_many_influences`). The quality preset field
  `maxSkinInfluences` (8; 4 in `low`) limits how many the GPU blends.
- **Rigs of up to 512 bones and 8 influences, and skin budgets per platform.** `rig.bake`, `rig.skin` and the `skin3d`
  edits make rigs of up to 512 bones with up to 8 influences per vertex (`maxInfluences`, default 4).
  `assets.validate_model`, `project.validate` and the Android and iOS exports check joints, influences, skinned
  vertices, morph targets and palettes against the budgets of each platform (`budgets` in factoria.json: `skinJoints`,
  `vertexInfluences`, `skinnedVertices`, `morphTargets`, `skinPalettes`); a project that names no `platforms` is checked
  against those of every platform, phones included. `assets.optimize_skin`, or the `skin` setting
  of `assets.import`, reduces influences and drops the joints nothing uses, and lists what it keeps and why. The 3D
  animation panel filters its bone list and stays quick with hundreds of bones.
- **Layers with bone masks in the 3D Animator.** A glTF scene that had `layers` on its Animator, ignored until now, shows
  them from this version. A layer plays a clip, a blend or a state machine of its own on the bones of a mask (by name,
  with `*`, or by rig role, with `without`, per-bone `weights` and `feather`; a graph file may name `masks`), over the
  base of the Animator or the pose of a MotionMatcher: `override` or `additive`, in `local` or `model` space, with its
  own events, `weight` as a number or a parameter, `sync` with the base and `root` motion. Layers are saved and hashed.
  Scripts: `animator.playLayer(layer, clip, {fade, fadeOut, once})` and `setLayerWeight(layer, weight, {fade})` work on
  glTF models; `validate` checks masks against the model's bones. `Crowd` agents take no layers.
- **Additive 3D clips and aim offsets.** A 3D clip file marked `"additive"` holds differences and is layered over any
  stance by a layer with `mode: additive`. `anim3d.make_additive` turns a clip into its differences from a chosen pose
  (a new file, `dryRun`, stated error, undo), `anim3d.generate` gains the additive kinds `breathe`, `flinch`, `recoil`
  and `lean`, and `anim3d.aim_offset` writes the aim poses of a rig with the graph layer that blends them;
  `entity.animator.aim(point)` drives it from a script. 2D blend spaces gain `"space": "grid"` (bilinear over a full
  grid). The other animation tools keep the mark or say why they cannot use such a clip, previews draw it over its
  reference, and `validate` warns when one is played as an ordinary pose.
- Animation graphs can be built, changed and watched with commands. `animator.create`, `get`, `set_param`, `remove_param`,
  `set_state`, `remove_state`, `rename_state`, `set_transition`, `remove_transition`, `move_transition`, `set_layer`,
  `remove_layer`, `move_layer`, `set_mask`, `set_layout`, `extract` and `inline` edit a `*.animgraph.json` file or an
  Animator's own fields with undo and `dryRun`; an edit that would not validate writes nothing, and renaming a state
  follows every reference. `animator.state`, `set`, `trigger` and `scrub` show and drive the machine of a running game,
  with the last 32 transitions and why each was taken. `anim.check` also checks a graph (`graph`, or `entity`): states
  nothing reaches, parameters nobody sets, clips of another skeleton, gaps and wrong speeds in blend spaces, masks that
  touch no bone and synced clips without common markers, with the command that fixes each. Graph files take an `editor`
  key that games ignore and exports leave out.
  (docs/animation/ANIMATION_GRAPH_COMMANDS.md)
- The editor's Animation panel has a **Graph** tab: an animation graph (a `*.animgraph.json` or an Animator's inline
  fields, 2D and 3D) as a diagram of states, blend spaces, machines and transitions, edited by dragging and by an
  inspector (conditions with their errors and completion, fades, blend spaces with draggable points, layers and bone
  masks), with one Undo step per edit, `anim.check` findings on the nodes with their fixes, and the running machine
  watched and scrubbed live (docs/editor/EDITOR_ANIMATION_GRAPH.md).
- **`anim3d.retarget` between rigs that rest in different poses.** Between two humanoids (rig.bake, imported VRM or MMD)
  whose arms or legs rest in another direction, such as a T-pose and an A-pose, the retarget now turns the upper arms,
  forearms, thighs and shins so that they point where the source's point, instead of copying the rotations and keeping the
  difference. The hand follows its arm, the foot stays flat, the result lists what was turned (`compensated`), and
  `matchRest: false` (a checkbox "Match rest pose" in the Animation panel) keeps the plain copy. Rigs with equal rest
  poses give the same clip as before. Regenerating a clip retargeted before between rigs that rest differently now gives
  the turned result.
- **`anim3d.retarget` and bones without a role.** The fingers and twist bones of an imported model have no role, and their
  tracks could land on an unrelated bone of the target (or fail with a repeated track). They now go to the bone of the same
  name, or are listed in `dropped`; the strands of hair and capes keep to their own strand in the same way.
- Bone constraints: a new component, `BoneConstraints`, makes bones of a skinned model follow others (`roll` takes a twist
  about an axis, `aim` points an axis at a bone, `rotation` copies a turn), solved after `IK3D` and before `SpringBones` and
  checked by `factoria validate`. `assets.import` turns the node constraints of a VRM into it, so forearm twist bones and
  helper bones move instead of staying at rest (docs/animation/ANIMATION_3D_CONSTRAINTS.md).
