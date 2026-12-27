# FactorIA architecture: the world and reflection

Part of [FactorIA architecture](ARCHITECTURE.md) (the entry page lists every page).

## World, entities, components
`fa::World` (engine/scene/include/fa/scene/world.h) stores entities (handles)
and reflected components in type-erased pools. Every entity has `EntityInfo`
(stable string `id`, `name`, `tags`, `active`) and `Transform`. Components are
plain data; systems in other modules read them. Pointers to components are
stable until removal. `destroy()` is deferred to the end of the frame (physics treats a
pending-destroy entity as gone at once: no body, no collisions, no query hits).

### The hierarchy cache
`World::world_matrix`, `world_position`, `active_in_hierarchy` and `pending_destroy` are answered from a cache kept per
entity, instead of walking the parent chain on every call (`engine/scene/src/world.cpp`, `World::Impl`):

- **What is cached**: the world matrix (the parent's world matrix times the local TRS, from the root down: the one
  definition of `world_matrix`, cached or not) and "active in hierarchy" (own `EntityInfo.active` and every ancestor's).
  `pending_destroy` is a flag `destroy()` sets on the whole subtree (a pending subtree takes no new child, so it stays true
  until the flush). `drawn_matrix` is the same product with the game feel poses and is not cached while one runs.
- **Invalidation**: every MUTABLE access to a `Transform` or an `EntityInfo` drops the entity's entry and, below it, the
  entries that are valid: `get<T>(e)` / `get(e, type)` / `add` / `info(e)` on a non-const `World`, each callback of
  `each<Transform, ...>` / `each<EntityInfo, ...>`, `set_parent` (the child's subtree), `set_world_position`,
  `set_active`. No setter of `Transform` is involved, so any way of writing (C++, scripts, reflection, commands, the
  inspector, animation) is seen. The cost of a write is one flag when the entry was already dropped. `create()` resets the
  entry of a reused entity index.
- **The UI layout offset**: the one thing besides Transform that goes into the local matrix. The UI layout (Panel,
  ScrollList) places a child by `World::set_ui_layout_offset(e, offset)`, a per-entity x/y kept in `World::Impl` (not a
  component: not saved, not in a snapshot, erased with the entity) and added to `Transform.position` when the local matrix is
  built (`world_matrix`, `drawn_matrix`). `set_ui_layout_offset` drops the entity's entry like a Transform write does, and the
  layout runs on the main thread before the render gather, so jobs never see it change. `Transform.position` of a laid-out
  child is the author's offset from the slot. Code that adds raw positions up the parents (`ui_layout_translation`,
  `ui_rect.h`) uses `position + offset`; `set_world_position` subtracts the offset.
  `set_parent` to the same parent (a reorder) touches neither the offset nor the Transform. To another parent it drops the
  offset (the placement belonged to the old parent; the next layout pass gives a new Panel parent's child a new one). With
  `keepWorld` the whole placed spot moves into `Transform.position`, so the child keeps its world place, except under a parent
  that lays its children out (`ui_layout_places`: a Panel with a layout or fallbackLayout, a ScrollList; the child a widget or
  a screen-space Text, Sprite or Shape2D): there x and y become 0 so the child lands in its slot, as it always did (rotation,
  scale and z are kept). `ui_layout_places` looks at the component type and the space only: the layout also skips an inactive
  child and one with no rectangle (a Text with no text, a Sprite with no size), which `ui_layout_places` still answers true for,
  so such a child gets position 0 without being placed. `scene.set_parent` says `positionReset: true` when it did this.
  `clear_ui_layout_offsets_except` erases the entries the layout did not just place, in place (the map is never copied to a list
  every frame); `drawn_local_matrix` is the local part of `drawn_matrix` (no parent inverse).
- **Rules for code**: read through a `const World&` (or `std::as_const(world).get<Transform>(e)`): a read through a mutable
  `World` counts as a write and throws the cache away for nothing (`resolve_obj` in the script bridge, the UI and render
  passes already read through const). A `Transform&` or `EntityInfo&` KEPT from an earlier `get` and written after a
  `world_matrix` call is not seen: get the reference again after the read (the engine does not do it anywhere; the tests
  of `test_hierarchy_cache.cpp` check every write path against a walk up the chain, bit for bit).
- **Threads**: jobs may read (the render gather does, `world_matrix` from several threads at once): a valid entry is read
  with an acquire load and no lock, a missing one is filled under a small spin lock and published with a release store.
  Nothing may write while jobs read (the rule of every job), so an entry never changes under a reader.
  `World::hierarchy_version()` counts the invalidations that dropped a valid entry (one per write that found its entry valid,
  not one per entry of the subtree below it; `create` / `destroy` do not move it): tests use it to see that a read did not
  write, and a system can compare it with the value it saw to know that no entry was dropped since.
- **Same results on every run**: the matrices are the same bits however the entries were filled (the order of reads, the
  threads), and `game.state_hash` does not read them. Since M94.1c the product is `parent * local` from the root down
  (before it was grouped from the leaf up), which can differ in the last bit of a float from earlier versions of the
  engine for an entity two or more levels deep.

## Reflection
`fa::TypeRegistry::global()` (core/reflect.h) holds every component type with
documented fields. From it we derive: JSON load/save, `scene.set_component`, script
property access, JSON Schemas, Markdown docs and TypeScript declarations.

### Versions

`tools/common/api_since.json` says which release added each component, field (`Component.field`), command
and script export, and the generated reference prints it. A new component, field, command or script export needs an
`"unreleased"` entry there (not in the registration call); the `"script"` section is keyed by the name of each export of
`engine/script/src/js/api.json` (`tween`, `NavAPI`; the object `nav` is of type `NavAPI`, so the version of
`nav.findTilePath` is the one of `NavAPI.findTilePath`), `Type.member` for each member or static of a class or interface
(`NavAPI.findTilePath`), and the same with a `test:` prefix for the `factoria:test` module (`test:TestGame.setDate`);
the generated `types/factoria.d.ts` gets an `@since` tag from it. The test `api_since` in `tools/common/tests` lists
the exact lines to add. A release renames `## Unreleased` in CHANGELOG.md to the version (CHANGELOG.md keeps `## Unreleased` and the newest minor version with its patches, because
`.github/workflows/release.yml` reads the tag's section from it; when a release is published, the previous minor version's sections move to
`changelog/0.<minor>.md`, one file per minor version with its patches, their relative links get a `../` in front (the docs links test reads that
folder), and the index line at the top of CHANGELOG.md gets the link; the test `changelog_split` fails while CHANGELOG.md holds two minor versions (the
patches of the newest stay); the README's "Version x.y" line and the Spanish README's "al día en la versión x.y" note
change to the new minor too, checked by `readme_version`), and the same test then tells you to replace every
`"unreleased"` with it and regenerate `docs/COMPONENTS.md` and the browsable pages in `docs/reference/` (`factoria call
docs.write_reference '{"out":"docs"}'` from the repository root, checked by the test `api_reference`; the same call also
rewrites the tools table of docs/AI_GUIDE.md section 4, the block between `<!-- generated: tools table ... -->` and
`<!-- end generated -->` (one row per command category: its tool names and a one-line purpose from
`tools/common/src/ai_guide_export.cpp`, checked by the test `ai_guide_tools_table`, which also fails on a category without
a purpose; a guide without the markers gives a `warnings` entry in the result and is left alone); plus
`factoria api --dts --project examples/<name>` for the committed typings).

### Deprecations

An API that gets a better replacement is deprecated for two minor versions and then removed, never changed
silently. The one source of truth is the `"deprecated"` section of `tools/common/api_since.json`, keyed like the sections
above: `"commands"` (`scene.old`), `"components"` (`Sprite` or `Sprite.<oldField>`) and `"script"` (`oldExport`,
`NavAPI.oldMember`, `test:` prefix as in the since marks). To deprecate something, keep it working, add the entry (the
section ships empty), and write the migration in CHANGELOG.md:

```jsonc
"deprecated": { "commands": { "scene.old_command": {
    "since": "0.30.0",              // the version that deprecates it ("unreleased" until the release renames it)
    "use": "scene.new_command",     // the replacement, a key of the SAME section, exactly; "" when nothing replaces it
    "note": "Takes the same arguments, plus `parent`." } } }   // one sentence; required when `use` is empty (say why)
```

What it does (`fa::Deprecations`, core/deprecation.h; `fa::install_deprecations()` loads the section into it before the
first Engine, in the CLI's `main`, and `register_project_commands` and the generators call it too, so a program that does
not load the tooling, an exported game, has an empty table and pays one atomic load):
- A warning in the log (category `deprecated`, level warning) the first time in the process that the thing is used, and
  never again: a command call (`CommandRegistry::call`, still runs), a scene or prefab with the component or field (the
  loader adds it to the `LoadReport` as a warning with the JSON pointer, and still applies the value) and a call of the
  script function, class or member (the `"factoria"` prelude wraps it at start-up; a property defined non-configurable, like
  `tween.pauseAll`, cannot be wrapped and only has the typings and the reference). The text names what is deprecated,
  since which version, what to use instead (or that nothing replaces it, and the `note`) and the version that removes it:
  `Deprecated: command 'scene.old_command' (since 0.30.0) will be removed in 0.32.0. Use 'scene.new_command' instead. <note>`.
  The limits of the warning (the typings, the reference and the generated output always carry the mark):
  - It comes from three places only: `CommandRegistry::call`, the scene and prefab loader (a scene or prefab file, and the
    patch behind `scene.set_component` and a script's `entity.add` / `entity.set`, which logs it) and the script prelude. A
    value written some other way does not warn: a field assigned through a script's component view (`e.Sprite.oldField = 1`),
    or by native code that uses the component struct. Such a project finds out from the reference, the typings or a test.
  - Once per process: `factoria validate` of several scenes flags the deprecated field in the first scene only, not in each
    (one process, one table of what was warned).
  - Only a process that called `install_deprecations()` has a table: `factoria` (its `main` and the commands of the tooling,
    editor and MCP server included) does; the player and exported games, `fa_bench`, the fuzzers and a test of one engine
    module never do, so nothing warns there unless the test fills `Deprecations::global()` itself.
  - The check on every command call and every loaded component is lock-free (a Bloom filter by name, `may_contain`): a table
    with entries costs a call that is not deprecated nothing, and a false positive only takes the lock once.
  The editor forgets which ones it warned about whenever it opens a project.
- The generated output marks it: `@deprecated 0.30.0: use `x`. Removed in 0.32.0. <note>` in the typings, a bold
  `Deprecated since 0.30.0 - use `x`. Removed in 0.32.0.` line in docs/COMPONENTS.md and docs/reference (under the heading
  of a component or command, in the description of a field), `_Deprecated._` in the reference index, a `deprecated` object
  (`since`, `use`, `note`, `removedIn`, `summary`) in `factoria api --json`, `docs.components`, `docs.commands` and the MCP
  tool's `_meta` (and `tool_describe`, `factoria commands <name>`, in the text and in `--json`), and the summary in the MCP
  tool description.
- Removal: two minor versions after `since` (deprecated in 0.30.x, removed in 0.32.0). The test `api_since` fails once
  the current version is that far, with "remove the API and this entry"; it also fails for an entry that names something
  that no longer exists (remove the entry), whose `use` does not exist or is deprecated itself, or without a `use` and a
  `note`. The removal and the deleted entry go in the same commit, with a line in CHANGELOG.md.
- Recording a break for `project.upgrade_check` (`tools/common/src/upgrade_check.cpp`): the check lists what the game uses that
  is in the `"deprecated"` table (`removedIn` is the version two minors after `since`: once the version it checks against
  reaches it, the edit is `removed`, not `deprecated`) and what `api_since.json` says was added after the game's version. So
  to make a break visible to it, deprecate first (entry with `since`, `use`, `note`) and keep the entry until the API goes.
  When a field is removed, add its row to `removed_field_hint` in `engine/core/src/deprecation.cpp` in the same commit: the entry
  is deleted with the field, and that row is what keeps naming it ("Camera.bloom was removed ..."). A removed component, command or
  script export has no record after its entry is deleted: say it in CHANGELOG.md. A rename that skips the deprecation is
  invisible to the check.

## World snapshots
`fa/scene/world_snapshot.h`: an exact copy of a running World, in memory. `capture(world, snapshot)` takes it,
`restore(snapshot, world)` puts the same World back in place (nothing is saved, no scene is instantiated again), and
`world_full_hash` / `first_difference` say whether two states are the same and where they differ first. Nothing here is a
file format. Entity handles, slots, the free list, creation order, hierarchy, prefab origins, the random generator, clock,
floating origin, scene generation, game feel, interpolation poses, pending events, every component with its runtime state
and the World's stores (particles, script meshes, terrain heights, water ripples, weather, voxel cells) come back.
Terrain, meshes, voxel chunks and large component arrays that did not change between two captures into the same snapshot
are not copied again, and a capture of a World that did not grow allocates nothing.

What a restore leaves to others:
- The machine's and the watcher's settings stay as they are: observers, safe insets, UI scale, language, tooltip settings,
  import limits. An open video decoder is not copied: the position is, and the next video update goes back to it.
- The vehicles' marks and sprays (`GroundFx`) are presentation: a restore to an earlier time clears the sprays and cuts
  the marks back to that time, so a rewound world does not show what did not happen yet. Marks that had already faded away
  do not come back.
- Destroy observers are not called for entities that did not exist at the capture, and their handles (index and
  generation) can be handed out again: whoever keys state by `Entity` outside the World (physics bodies, script instances,
  sounds) reconciles after a restore.
- Numbers that only say "written since" (`AnimatorRuntime::poseSerial` and its copies, voxel and terrain ids and
  versions) are not state: the hash only sees which of the serials are equal. A terrain or a voxel volume that goes back
  gets the id and the versions it had, so what physics or the renderer built from them then is still good, and its next
  edits take numbers above every one that was undone, so a cache of what was undone is never taken for the new contents.

**A new piece of state registers itself**, or a test or the build fails (`engine/scene/tests/test_world_snapshot.cpp`):
- A reflected component field needs nothing.
- A component member that is not reflected gets one line in `register_states()` (`src/snapshot_components.cpp`):
  `Registration<X>(s, "X").member<&X::rt>("rt")` (copied and hashed), `.reset<>` (only saves work: the copy starts empty)
  or `.keep<>` (what the component noticed about its own fields: it stays). A normal copy of a component keeps whatever
  meaning its own copy operator gives it: the snapshot's copy is separate.
- The type of a `.member<>` lists all its members with `FA_SNAPSHOT_STRUCT(Type, a, b, ...)` (`src/snapshot_structs.h`;
  it stops compiling when the struct gains one) or specialises `snap::Custom<Type>` when it needs its own copy (shared
  data, caches, identity). A member that holds a process-wide "written since" number is named by a `snapshot_serial`
  overload next to the list.
- A new member of `World` or `World::Impl` is copied by `Access<World>` (`src/snapshot_world.h`) or, for a store, by an
  `Access<Store>` in `src/world_snapshot.cpp`, and added to the test's list of members a snapshot knows.


## Feature profiles (fa_core, M89)
A player can leave out the big parts of the engine a game does not use: the small web player of a playable ad (preset
`web-playable`) has no 3D, ray tracing, vendor upscalers, 3D physics, generative audio and so on. `fa/core/features.h` is the
one definition of that, shared by the player, the CLI's export checks and the tests, so a warning cannot disagree with the player.

- **`enum class Feature`** lists the parts (`Mesh3D`, `Lighting3D`, `Terrain`, `RayTracing`, `Upscalers`, `Physics3D`, `PostFx3D`,
  `ComputeShaders`, `CustomShaders`, `KTX2`, `ComplexText`, `GenerativeAudio`, `Soundfont`, `Mp3`, `Video`, `DevCommands`,
  `PlatformServices`, `XR`). `FeatureSet` is a bit set: `full()`, `playable()` (today none of them: a 2D renderer, 2D physics, WAV and
  OGG, scripts and UI stay), `none()`, `has/with/without`, `FeatureSet::name(f)` and `FeatureSet::doc(f)` (a noun phrase, one
  line, that fits "the 'playable' profile has no <doc>"), and `FeatureSet::parse("full,-RayTracing")` (names in any case, `-name`
  removes, `full`/`playable`/`none` replace the set; an error names the bad word with a "did you mean").
- **`fa::player_features()`** is what engine code asks. With `-DFA_PLAYER_PROFILE=playable` (CMake, `cmake/FactoriaFeatures.cmake`;
  the `web-playable` preset sets it) every target of the tree is compiled with `FA_FEATURES_FIXED=<mask>`: `player_features()` is
  then `constexpr` and `has()` a compile-time constant. In the default `full` profile nothing is defined and it is a run-time value
  (full until a test or tool calls `set_player_features()`, which returns false in a fixed build). A playable tree never mixes
  modules built with another profile; the same unit tests run in a `FA_PLAYER_PROFILE=playable` tree on any platform. A
  test file may define `FA_FEATURES_FIXED` itself to check the constexpr path (`test_features_fixed.cpp`).
- **Guard at the dispatch point, not inside the feature.** The compiler can only drop what a constant condition skips, and
  wasm-ld then drops the functions nothing reaches:

  ```cpp
  if (player_features().has(Feature::Terrain)) draw_terrain(frame);   // the call site decides; draw_terrain stays plain
  ```

  Guard where the engine chooses to use the feature (the component registration, a command group, a render pass the planner
  schedules, a script API), never in `draw_terrain`: a guard inside leaves the function and everything it calls in the binary.
  Do not put `#if` inside component structs: the C++ type stays in the header, only its registration and system go.
- **Components a profile lacks.** `TypeRegistry::mark_unavailable(name, feature)` (or `mark_all_unavailable(feature, {names})`)
  records a name, never a doc, in the `unavailable` table next to the registered types; `find_unavailable(name)` reads it (exact
  spelling, then any case). Call it from the `else` of the registration block, so the full and the small player register from the
  same code:

  ```cpp
  if (player_features().has(Feature::Terrain)) { r.add<Terrain3D>("Terrain", ...); r.add<Foliage>("Foliage", ...); }
  else r.mark_all_unavailable(Feature::Terrain, {"Terrain", "Foliage"});
  ```

  The scene and prefab loader then answers a component of that name with "`Terrain` is not in this player: the 'playable'
  profile has no <doc>" and the hint "Export with the full web player (platform web) or remove it from `<file>#<pointer>`", with
  no "did you mean" (a similar name would be a component of the full player). An unmarked unknown name keeps "Unknown component".
  The built-in components are guarded (M89): `register_builtin_components(r, fs)`, `register_world_components(r, fs)` and
  `register_spring_bones_components(r, fs)` take the profile (default `player_features()`), register each block under
  `feature_on(fs, F)` and record the names of a block left out. The registration function of `components.cpp` is cut into
  static functions at the boundaries of the blocks (`register_meshes_and_lights`, `register_lighting3d`, `register_physics3d`...)
  so each guard is one call the compiler can drop, and the bodies keep their order and layout.
- **The name -> Feature table of the components.** `component_features()` (`fa/scene/component_features.h`) is a static
  `{name, Feature}` list of every built-in component that belongs to a feature (Mesh3D: MeshRenderer, Light, Decal, IK3D,
  MorphWeights, LodGroup, Occluder, OcclusionArea, OcclusionPortal, SpringBones; Lighting3D: ReflectionProbe, LightProbeGroup, RealtimeGI;
  Terrain: Terrain, Foliage, ScatterRule, StreamedWorld, StreamingAnchor; Physics3D: RigidBody3D, Collider3D, Heightfield3D,
  Joint3D, CharacterController3D, NavMesh3D, NavLink3D; Video: Video), with the names exactly as `r.add` spells them (the
  `Terrain3D` struct is "Terrain"; the Animator is not in it: its keyframed 2D clips are in every profile and only its glTF
  skeleton path is guarded by Mesh3D, in `resolve_skeleton` and `update_animators`). It does not depend on what is registered, so the export check of the CLI, which registers every
  feature, reads it to say which components of a project the playable player lacks. The `else` of a guarded block calls
  `mark_feature_components_unavailable(r, F)`, which marks the names of the table, so the registration and the table cannot
  differ. The CLI's export check (`tools/common/src/export_playable_features.cpp`) reads this table, `command_features()` and
  `script_native_features()` without registering or loading anything, so a name that is in a table but not registered (or the
  other way round) is the one way the export check and the player disagree: the tests below keep each table equal to the
  registration. **A new component of a feature:** put its `r.add` inside the block of that feature and its name in the table (the
  scene tests fail when a name of the table is not registered, and `fa_test_scene_playable` when a name is registered or left out
  of the unavailable table in the playable profile; `components: under the full profile every built-in component type is
  registered` (`engine/scene/tests/test_builtin_registered.cpp`) lists every built-in C++ type, so add the new one to it). Components of no feature (2D, UI, Camera, MusicPlayer, PostProcess,
  SceneSettings, SpringBones2D) are not in it. `fa_test_scene_playable` (ctest `scene_playable`) registers the built-ins with
  `FeatureSet::playable()` in its own process (the type slots are process-global, so one process registers once) and loads a
  scene with the teaching error and a 2D scene.
- **`feature_on(fs, f)`** is `fs.has(f)` in a normal tree and, in a playable tree, the build's own profile with `fs` ignored: its
  answer does not depend on `fs`, so an optimising compiler folds the guard to a constant even when the set is a parameter of a
  function it does not inline into its caller (an unoptimised build keeps the branch; `register_builtin_components(r, fs)` guards
  each block with `feature_on(fs, F)`). Where there is no parameter, use
  `player_features().has(F)`. A flag that is only known at run time (`if (ctx.rtLocal.want)`) does not fold: the guard must be
  on the branch that contains the call (`if (player_features().has(F) && want)`).
- **Commands a profile lacks.** `CommandRegistry::mark_unavailable(name, feature)` (or `mark_all_unavailable`) is the twin of the
  component table: a name, or a prefix that ends in `.` (`"wfc."`) for a group, recorded in the `else` of the block that
  registers the commands; `find_unavailable(name)` reads it (an exact record first, then the longest prefix; the call and the record
  are both compared with `_` read as `.`, the spelling MCP uses, so a record `scene.set_component` is found as `scene_set_component`
  too) and says nothing for a name that is registered. `mark_unavailable` is a registration-time call, made once by the thread that
  registers, before commands run. Calling such a name answers code `feature_unavailable` with
  "`wfc.generate` is not in this player: the 'playable' profile has no <doc>" and a hint that depends on the feature: for most,
  "Export with the full web player (platform web) or remove <removeFrom>"; for `DevCommands` (no export has them, the full web
  player included) "This is a development command: it runs in the editor, `factoria call` and MCP, and no exported game has it.
  Remove the call to `wfc.generate`." There is no "did you mean" of near names. The wording is one function,
  `feature_unavailable_error(name, feature, removeFrom)` (features.h), shared with the scene loader.
- **A World without the type.** A component type the profile did not register has no pool: `World::get<T>()` answers null,
  `has<T>()` false, `remove<T>()` does nothing, `count<T>()` is 0, `entities_with<T>()` is empty and `each<T, ...>()` visits
  nothing, in Debug and Release, so a system that a missed guard lets run does nothing instead of crashing (the guard is for the
  size of the player, not for its safety). `World::type_of_or_null<T>()` is the lookup they share (null for such a type). Only
  `add<T>()` / `set<T>()` of one stops, with a message that says to guard the call: a component cannot be made without its
  type. `World::type_of<T>()` (a reference) still stops for an unregistered type: use it only for a type every player registers
  or after the feature check. The registered types pay the same one read of their type slot as before, plus a branch, which
  takes the place of the assertion those accessors had in Debug. The price is that a built-in component that a full player forgot
  to register is now as silent as one a profile left out, so `components: under the full profile every built-in component type is
  registered` (`engine/scene/tests/test_builtin_registered.cpp`) checks the full profile registers every built-in type.
- **Where a new command's feature goes.** `engine/runtime/include/fa/runtime/command_features.h` holds the one static table
  (`command_features()`: a command name, or a prefix that ends in `.`, and its `Feature`; `command_feature_of(name, out)` looks one
  up), read by `register_builtin_commands` and by the export check of a game against the playable player (the CLI has every command
  registered, so it cannot learn this from registration). A command that needs a feature gets a row there and its registration is
  guarded where the group or the command is added: `if (feature_on(fs, Feature::X)) register_x_commands(engine, I);`. At the start
  of `register_builtin_commands` every row whose feature the profile lacks is marked unavailable, so a call answers
  `feature_unavailable` and a `declare_command_capabilities` row for a command that is left out is skipped without an error. A
  command with a 2D and a 3D form (`physics.raycast`, `physics.shape_cast`) stays; the test `command features:` in
  `engine/runtime/tests/command_features_tests.cpp` checks that every row names a command that exists and that a playable-like
  profile (`set_player_features`) leaves the rows out and keeps the rest. The per-frame systems of a cut feature (`update_ik3d`,
  `update_spring_bones`, `update_videos`, `update_spline_meshes` (Mesh3D: it reaches the whole model evaluator, about 1.4 MB of the
  native player), `terrain_splines_refresh` (Terrain), the world streamer, `auto_rebase_origin`, native plugins, the validator
  gates) are guarded in `Engine::run_frame` and `Engine::init` with `player_features().has(F)`; so are the scene
  validator's checks of `SplineMesh` and `SplineJunction` (`serialize.cpp`; the older 3D checks there are not guarded yet). A new system that only a 3D component uses gets the same guard where the
  engine calls it, not inside: measure it (a playable tree built with `-DFA_PLAYER_LINK_MAP=ON`, `scripts/player-size.sh measure`)
  because a call that is not guarded keeps its whole subtree in the small player. `scene.set_component` and the other commands that take a
  component name answer `feature_unavailable` for a component the scene table marks unavailable.
- **The three static tables and who reads them.** A cut feature is named in three places that do not depend on what is registered,
  so a process that registers everything (the CLI) can still say what the small player lacks: `component_features()`
  (`fa/scene/component_features.h`, name -> Feature of a component, plus `component_unavailable_error`, the one wording of the
  error the scene loader and the export share), `command_features()` / `command_feature_of()`
  (`fa/runtime/command_features.h`, a command or a `.` prefix -> Feature) and `script_native_features()`
  (`fa/script/native_features.h`, a script native -> Feature and the call as a game writes it). The player reads them to guard
  registration and to stub the natives; `factoria export --platform playable` reads them in
  `tools/common/src/export_playable_features.cpp` (called from `make_plan` after the project loads): the `components` keys of the
  scenes and prefabs that ship (entities, children, prefab overrides: `<file>#/entities/N/components/NAME`), the literal
  `fa.call("name")` and the native calls of the shipped scripts (`<file>:line:col`), and `world.floatingOrigin.enabled` (a
  warning; the player lists it as a startup problem, `Engine::init`). It builds no second `TypeRegistry` and loads no `World`.
  What it cannot see from a name (a field of a component that is in the player but needs a 3D feature) is listed in
  docs/exporting/EXPORTING_PLAYABLE.md, "What the export checks". The table of a new component, command or native is therefore
  also the export check of it: a test per table keeps each one equal to the registration.
- **Adding a Feature.** Append it to the enum (the order is the bit), raise `kFeatureCount`, add its line to `kFeatureTable` in
  `features.cpp` (name = the enumerator, doc = a noun phrase) and decide whether `playable()` carries it (if so, change
  `FA_FEATURES_PLAYABLE_MASK` in `cmake/FactoriaFeatures.cmake` with it: the test "the profile of this build" fails in a playable
  tree when the two differ). Tests: `engine/core/tests/test_features.cpp`, `test_features_fixed.cpp`; the loader error is in
  `engine/scene/tests/test_serialize.cpp`.

## Noise and erosion (fa_core, M75.5)
`fa/core/noise.h` and `fa/core/erosion.h` are the one shared, deterministic, pure-CPU implementation of procedural
height data; the terrain generator (`terrain.generate`) is their first user. The older ad-hoc noise of the model and
material code (`model_sdf.cpp`, `model_modifiers.cpp`, `model_texture_*.cpp`, `assets_texture.cpp`, `material_graph*.cpp`)
is deliberately untouched: its outputs are baked into fixtures.

- **Noise.** Primitives `perlin_2d/3d`, `value_2d/3d` (return [-1, 1]) and `cellular_2d/3d` (`CellularSample`: F1, F2, F2-F1 in
  lattice cells, and a per-cell value), each a pure function of `(seed, position)`: a 64-bit integer hash of the seed and the
  lattice coordinates, quintic fade, `+ - * /` and `sqrt` only (no libm transcendentals; the build has FP contraction off),
  so the same bits come out on every thread count and platform. `NoiseParams` (camelCase JSON: `type`, `dimension`, `fractal`,
  `cellularReturn`, `seed`, `frequency` in cycles per world unit, `octaves` 1-16, `lacunarity`, `gain`, `offset`, `jitter`,
  `warpAmplitude`, `warpFrequency`, `warpOctaves`, `output`) drives `sample_noise_2d/3d` (domain warp, then fBm, ridged or
  billow octaves with a seed of their own each, all remapped to [-1, 1]). `validate_noise_params` and
  `noise_params_from_json(value, pointer)` refuse bad values with the JSON pointer of the field, a hint and "did you mean" for
  misspelled keys and words; `noise_params_schema()` is the JSON Schema with a description per field.
- **`fill_noise(out, width, height, params, origin, cellSize, z)`** fills a grid on the jobs system (`parallel_for` over rows,
  about 16k samples per chunk). Sample (i, j) sits at `origin + (i, j) * cellSize`, so two tiles whose origins differ by
  `(width - 1) * cellSize` share their edge samples and line up. Every sample depends only on its own position, so the
  result is bit-identical with 0, 1 or many threads or in inline mode. Caps are deterministic counts checked before any
  work: `kMaxNoiseFillSamples` (2^28 samples) and `kMaxNoiseFillWork` (2^31 noise evaluations, `noise_fill_work`).
  Tileable noise (a wrapping period) is not offered; tile by origin instead.
- **Erosion.** A `HeightfieldView` (`span<float>`, width, height, cellSize in metres) is changed in place and an
  `ErosionResult` reports the work done, the volume before and after (`sum of heights * cellSize^2`) and the volume moved.
  `erode_thermal(field, ThermalErosionParams{iterations, talusAngle, strength})` is a Jacobi step in three passes (what
  each cell offers to its lower neighbours, how much of its inflow each receiver accepts, then the transfers), run on
  the jobs system in rows: thread-count independent. A receiver accepts at most half the way up to its lowest donor and
  donors lose only what was accepted. What holds: the sum of the heights is kept (up to float rounding; nothing leaves
  the grid), and every cell ends a pass within the range of its 3 x 3 neighbourhood of the previous pass, so a 1-cell
  pit or spike does not overshoot (tested). Slopes tend to fall, but there is no bound per pass and none on the
  steepest slope.
  `erode_hydraulic(field, HydraulicErosionParams, ErosionMasks)` is the
  droplet model (inertia, capacity, deposition, erosion, evaporation, gravity, brush `radius`, `maxLifetime`). It is SERIAL on
  purpose: droplets change the heights the next droplet reads, so a split over threads would make the result depend on the
  order they run; droplets come from a PCG stream seeded with `seed`. A droplet drops what it carries when it ends, so the
  volume is conserved up to float rounding. The optional masks (`flow`, `erosion`, `deposition`, each empty or
  width * height floats, cleared first) are for painting splat layers. Slopes are rise over run, so `cellSize` matters.
- **Caps** are work counts, never time: `kMaxThermalWork` (cells x iterations, 2^30), `kMaxHydraulicSteps` (droplets x
  `maxLifetime`, 2^28), `kMaxErosionScratchBytes` (the three buffers of the thermal pass, 1 GB: about 9400 x 9400 cells, computed in 64 bits with
  saturation before anything is allocated) and `kMaxHeightfieldSide`. An out-of-range request is refused up front with the
  numbers and a hint, and no height changes; a non-finite height is refused with its x, y.
- Tests: `engine/core/tests/test_noise.cpp` and `test_erosion.cpp` (ranges, seeds, continuity, tiling, thread-count
  independence, mass, slopes, caps). Benchmarks: `terrain.noise_fill`, `terrain.hydraulic_erosion`, `terrain.thermal_erosion`
  (`fa_bench`).

## Palettes and dithering (fa_core, M80)
`fa/core/palette.h` and `fa/core/dither.h` are the one shared implementation of palettes and dithering: the image
tools (quantize, dither, indexed export) and the runtime palette pass are built on them, because `tools/common` sits above
`runtime` and a runtime pass cannot call it. The threshold matrices, the blue noise, the built-in palettes and the readers are
bit-identical on every platform (integer maths); the nearest-colour choice uses `powf`/`cbrtf` (floats) and `pow`/`cbrt` (doubles),
so two libms or FMA settings may disagree on a colour that is almost exactly between two palette entries. A NaN colour takes entry 0:
`nearest` answers -1 only for an empty palette.

- **Palette.** `Palette{name, colors}` is an ordered list of at most 256 RGBA8 colours (`kMaxPaletteColors`). `builtin_palette(name)`
  / `builtin_palette_names()`: `1bit`, `handheld4`, `grey4`, `grey8`, `pc16`, `rgb332`, `websafe216` (generic names only). Readers
  return `Result<Palette>` with the file, the line (a byte offset for the binary), what is wrong and the accepted form:
  `parse_palette_jasc`, `parse_palette_riff`, `parse_palette_gpl`, `parse_palette_hex`, `palette_from_image` (distinct colours in
  reading order, alpha below 128 skipped, more than 256 is an error) and `load_palette(bytes, pathHint)`, which lets the content
  decide (RIFF, JASC-PAL, GIMP Palette, PNG/JPEG magic) before the extension. Fuzz target `palette`.
- **Nearest colour** is OKLab. Two precisions are kept on purpose so that the pinned results of the image tools do not change:
  `nearest_index` / `PaletteMatcher::nearest(r, g, b)` take bytes and work in double (the pixel-art tools),
  `PaletteMatcher::nearest(const float*)` takes floats and works in float (the quantize and dither operations). Both choose the first
  entry among equals and ignore alpha. The OKLab code uses `pow` and `cbrt`, so `palette.cpp` and `dither.cpp` are in `kExempt` of
  `test_det_scan.cpp`: it is tool and render-table maths, never the simulation step.
- **DitherMethod** (`none`, `bayer2/4/8/16`, `clusteredDot`, `blueNoise`, `floydSteinberg`, `atkinson`, `sierra`, `sierraLite`,
  `burkes`, `jarvis`, `stucki`; `parse_dither_method` teaches with "did you mean"). `ordered_matrix(method)` is an `OrderedMatrix`
  (a square tile of ranks; `threshold(x, y)` = (rank + 0.5) / cells, tiling for any integer position): Bayer by the classic
  recursion, an 8x8 clustered dot (a 45 degree screen, two dots per tile, ranked by torus distance to the nearest dot centre) and the
  blue noise. `blue_noise(size, seed)` is void-and-cluster on a torus (Ulichney) with an integer-only Gaussian (Q30 fixed point,
  sigma 1.5), a splitmix64 start and first-in-reading-order tie breaks, so every platform and compiler gives the same bytes
  (`test_dither.cpp` pins an FNV-1a hash of the default 64x64 texture). It is built on first use (tens of milliseconds for 64x64; sizes
  16..128, the work is a deterministic function of the size). Error-diffusion kernels are tap tables (`diffusion_kernel`, weights
  over a divisor); error diffusion is sequential, so it exists on the CPU only (`quantize_plane`, `quantize`,
  `quantize_indices`) and never in a shader. `quantize` stops at `kMaxQuantizePixels` (2^25) before allocating; at the cap an
  error-diffusion method holds the float plane, its copy and the index list, about 36 bytes per pixel (1.2 GB).
- **`quantize_plane`** repeats the loops the image tools had (same float maths, same order, not serpentine, transparent pixels
  skipped and never receiving error); `test_dither.cpp` compares it bit for bit with a copy of those loops. `originX/originY` keep an
  ordered pattern aligned for a crop.
- **Indexed PNG.** `encode_png_indexed(width, height, indices, palette)` in `image.cpp` writes colour type 3: PLTE in palette order,
  tRNS up to the last non-opaque entry, bit depth 1/2/4/8 by palette size, filter 0, the deflate of stb (deterministic).
- Tests: `test_palette.cpp` (built-ins, every reader and each error, `load_palette`, nearest, indexed PNG chunks and decoding) and
  `test_dither.cpp` (names, matrices, blue noise determinism/hash/low-frequency energy, kernel sums, quantize against the old loops).
