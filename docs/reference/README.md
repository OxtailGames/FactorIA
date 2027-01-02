# API reference

Every component and every command of FactorIA, one page per category. The pages are generated from the engine itself (`factoria call docs.write_reference '{"out":"docs"}'`), so they are exact for this version; a test fails when they fall behind. The same data is available offline with `factoria api --md`, `factoria commands` and, over MCP, `docs_components` and `docs_commands`. Use your browser's find (Ctrl+F) on this page to locate anything.

Version marks: an entry added after 0.1.0 ends with "(Since 0.1.x)", and "(Not released yet ...)" means it is only on the main branch, in no download. Nothing is shown for what existed in 0.1.0. If your factoria is older than a mark, that item is missing there (`factoria --version`).

## Components

### [2D](components/2d.md)

- [Animator](components/2d.md#animator): Plays animation clips: the skeletal clips of a skinned glTF model (the model of the MeshRenderer on the same entity, or `model`), or, when there is no glTF model, the keyframed 2D clips of `clips` (*.anim.json files that animate fields of this entity and its children: position, rotation.z, color.a, Sprite.region...). _Since 0.2.0._
- [Bone2D](components/2d.md#bone2d): A bone of a 2D skeleton, on a plain entity of the hierarchy (docs/ANIMATION.md, "Bones and IK"). _Since 0.7.0._
- [CharacterAppearance](components/2d.md#characterappearance): Dresses this entity from a character kit (a *.kit.json: slots such as body, hair, top and hat, and the items that fill them). _Since 0.63.0._
- [Connector](components/2d.md#connector): An opening of a level piece (a door, a gap, the end of a corridor) that level.assemble joins to the opening of another piece. _Since 0.71.0._
- [DistortionZone2D](components/2d.md#distortionzone2d): A rectangle that bends what is drawn behind it (heat haze, a shockwave, a force field, a lens): the picture under the area is displaced by a ripple, or by the pattern of a sprite material. _Since 0.34.0._
- [GlobalIllumination2D](components/2d.md#globalillumination2d): Scene-wide 2D global illumination with radiance cascades: light bounces off coloured sprites, shapes and tiles, and emissive visuals (Sprite.emissive, Tilemap.emissive, Light2D discs) light the scene around them, with no baking. _Since 0.34.0._
- [IK2D](components/2d.md#ik2d): Inverse kinematics for a chain of Bone2D entities: put it on the LAST bone (the hand, the foot) and name a `target`; every fixed step, after the animators have posed the bones and before the frame is drawn, the bones from this one up through its parents are turned so the tip of this bone reaches the target entity's position, within each bone's minAngle / maxAngle. _Since 0.7.0._
- [LevelPiece](components/2d.md#levelpiece): Marks the root of a level piece prefab (a room, corridor or junction) and gives the box level.assemble rejects overlaps with. _Since 0.71.0._
- [Light2D](components/2d.md#light2d): A light for lit 2D visuals: sprites, shapes and tilemaps with `lit` true. _Since 0.2.0._
- [Parallax](components/2d.md#parallax): Shifts the drawing of this entity's world-space visuals (Sprite, Shape2D, Text, Tilemap) with the camera so far layers slide slower than near ones. _Since 0.2.0._
- [ParticleEmitter](components/2d.md#particleemitter): Emits short-lived particles (smoke, sparks, explosions, fire, trails).
- [Puppet2D](components/2d.md#puppet2d): A 2D puppet: named parameters (headTurn, eyeOpen, mouthOpen...) that blend keyed deformations of its Bone2D tree. _Since 0.62.0._
- [ShadowCaster2D](components/2d.md#shadowcaster2d): Makes this entity block the light of Light2D entities with castShadows, like a solid tile of a Tilemap with occludesLight does, but for a sprite, a moving character, a prop or any shape. _Since 0.34.0._
- [Shape2D](components/2d.md#shape2d): Untextured 2D primitive for prototypes, UI panels and debug visuals.
- [SpringBones2D](components/2d.md#springbones2d): Secondary motion for a chain of Bone2D entities (docs/ANIMATION.md, "Bones and IK"): a tail, a scarf, hair or an antenna swings after the character without a clip. _Since 0.48.0._
- [Sprite](components/2d.md#sprite): Draws a textured (or solid color) quad.
- [SpriteAnimator](components/2d.md#spriteanimator): Flipbook animation over a grid sprite sheet.
- [SpriteFx](components/2d.md#spritefx): Stackable effects of the engine's own sprite shader on the Sprite (or Tilemap) of the same entity: outer and inner outline, hit flash, shine sweep, glow, dissolve, burn, drop shadow, glitch, colour split, wave, wobble, pixelate, hue shift, palette swap, hologram, gradient fill and wind sway, all in the one pass the sprite is drawn in (no extra draw call, no render target). _Since 0.60.0._
- [SpriteSkin](components/2d.md#spriteskin): Deforms the Sprite on the same entity with bones (docs/ANIMATION.md, "Bones and IK"): each vertex of the sprite's 2D mesh follows up to 4 bones, so one picture bends at an elbow or a tail without cutting it in pieces. _Since 0.7.0._
- [SpriteStack](components/2d.md#spritestack): A 2D object built from slices, like the pages of a book seen from above: the picture `texture` holds `slices` equal cells (the bottom slice first) and the renderer draws each cell as one quad, every slice `spacing` world units above the one below along the screen's up axis, so a stack that turns (the entity's rotation) looks like a solid object in a top-down or three-quarter game. _Since 0.72.0._
- [Text](components/2d.md#text): Draws a string with a TrueType font (or the built-in font).
- [TileMemory](components/2d.md#tilememory): The cells of a Tilemap that one viewer (the player, a scout) has already seen, for fog of war in roguelikes and tactics games. _Since 0.71.0._
- [Tilemap](components/2d.md#tilemap): A grid of tiles drawn from a tileset texture; tile index -1 is empty.
- [Timeline](components/2d.md#timeline): A timeline placed in the scene (docs/animation/ANIMATION_TIMELINE.md): plays the document `path` (a *.timeline.json that puts tracks on one time line), the way a game makes a trailer or a cut-scene. _Since 0.52.0._
- [Tint](components/2d.md#tint): Multiplies a colour (and an opacity) into every 2D visual of this entity and of all its children, grandchildren and so on: Sprite, Shape2D, Text (glyph colours and rich-text colours too), Tilemap, ParticleEmitter, and the screen-space UI widgets (Panel, Button, Toggle, Slider, TextField, ScrollList, the touch controls, Video, CameraView, Chart, Captions) drawn by the renderer. _Since 0.4.0._
- [Vfx](components/2d.md#vfx): A visual effect placed in the scene, like a prefab (docs/PARTICLES.md, "Effect documents"): plays the effect document `effect` (a *.vfx.json that bundles emitters, a light flash, sounds and commands such as a camera shake on one timeline). _Since 0.17.0._
- [Water2D](components/2d.md#water2d): A rectangle of water: it reflects what is above its surface, refracts what is below it and waves along its top edge. _Since 0.34.0._

### [3D](components/3d.md)

- [AeroSurface](components/3d.md#aerosurface): A wing, tailplane or fin: the air pushes the RigidBody3D on its entity or above it, at the point where the entity is (put it at a quarter of the chord). _Since 0.80.0._
- [Aircraft](components/3d.md#aircraft): Makes a Vehicle one that flies: what the pilot asks of it, the flying aids and the air around it. _Since 0.80.0._
- [Billboard](components/3d.md#billboard): Puts the Sprite of the same entity in a 3D scene: a flat cutout that the 3D Lights light (ambient, the sun with its shadows, point and spot lights), that the meshes hide by depth and that casts a shadow of its alpha shape. _Since 0.64.0._
- [BoneAttachment](components/3d.md#boneattachment): Keeps the entity on a bone of a skinned model: a sword in a hand, a hat on a head, a lamp on a belt (docs/animation/ANIMATION_3D_ATTACH.md). _Since 0.78.0._
- [BoneConstraints](components/3d.md#boneconstraints): Bones of the skinned model of the Animator on the same entity that follow other bones: forearm twist bones, eyes, the helper bones of sleeves and shoulders (docs/animation/ANIMATION_3D_CONSTRAINTS.md). _Since 0.78.0._
- [Buoyancy](components/3d.md#buoyancy): How a RigidBody3D floats: every fixed step the engine pushes each sample point under the surface of a Water up in proportion to how deep it is (Archimedes: the water displaced weighs `waterDensity`), at the point, so the body rights itself and rolls with the waves; the water slows the body (`linearDrag`, `angularDrag`, only while it is under) and a river's current pushes it (`flowForce`). _Since 0.66.0._
- [Crowd](components/3d.md#crowd): A crowd of up to 100000 agents that walk to a goal and steer around each other, drawn as instances of one skinned model (docs/NAVIGATION.md, "Crowds"). _Since 0.70.0._
- [Decal](components/3d.md#decal): A texture projected onto the 3D meshes that stand inside the box of this entity: bullet holes, blood, graffiti, dirt, road markings, the cracks of a wall. _Since 0.33.0._
- [Foliage](components/3d.md#foliage): Thousands of copies of a few meshes (grass, flowers, rocks) drawn with GPU instancing from a data file of positions, rotations, scales and mesh indices, with wind, a fade-out and LODs. _Since 0.35.0._
- [FollowCamera](components/3d.md#followcamera): A 3D camera that follows `target`: put it on the entity that has the Camera (with no parent is simplest). _Since 0.80.0._
- [GeometryCache](components/3d.md#geometrycache): Plays a deforming mesh animation imported as a geometry cache (.fageo: cloth, fluids, simulations, anything a skeleton cannot describe; docs/assets/ASSETS_GEOMETRY_CACHE.md). _Since 0.77.0._
- [HoverCushion](components/3d.md#hovercushion): The air cushion of a hovercraft, on the entity with a dynamic RigidBody3D: it carries the body `height` over ground and water (waves too), leaks on steep ground and over edges, and slides with little friction. _Since 0.80.0._
- [IK3D](components/3d.md#ik3d): 3D inverse kinematics on the skinned model of the Animator on the same entity (docs/ANIMATION.md, "3D IK"). _Since 0.16.0._
- [LevelGeometry](components/3d.md#levelgeometry): A level made of brushes (a greybox: boxes, wedges, cylinders, stairs, arches and extruded polygons that add solid or cut it away) drawn in 3D. _Since 0.73.0._
- [Light](components/3d.md#light): A light source for 3D meshes.
- [LightProbeGroup](components/3d.md#lightprobegroup): Light probes for moving objects: a grid of points that lightmap.bake fills with the light around them (spherical harmonics, as the direct light of the baked lights, the sky and their bounces). _Since 0.33.0._
- [LodGroup](components/3d.md#lodgroup): The levels of detail of a model made of several meshes, and the far-away stand-in of a whole area. _Since 0.35.0._
- [MeshRenderer](components/3d.md#meshrenderer): Draws a 3D mesh with a PBR material (GGX highlights, sky reflections, normal maps; glTF materials are read).
- [MorphWeights](components/3d.md#morphweights): The weights of the morph targets (blend shapes) of the 3D model on this entity: facial expressions, muscle bulges, corrective shapes. _Since 0.58.0._
- [MotionMatcher](components/3d.md#motionmatcher): Motion matching for the skinned model of the Animator on the same entity (docs/animation/ANIMATION_3D_MOTION.md, "Motion matching"): every `searchInterval` seconds it looks in a motion database (`anim3d.motion_db`) for the frame whose pose and future path fit `desiredVelocity` and `desiredFacing` best, and plays on from there; a jump to another frame blends over `blendTime` as an inertial offset that fades out (never a cross-fade). _Since 0.70.0._
- [Occluder](components/3d.md#occluder): A solid that hides what is behind it from the camera, for the occlusion culling of dense scenes (a wall, a hill, the body of a building): the renderer rasterises it into a small depth buffer and does not draw the objects that the depth proves hidden. _Since 0.35.0._
- [OcclusionArea](components/3d.md#occlusionarea): A room of an interior, for portal culling (M75.2): a mesh whose world bounds touch this box belongs to the area (and also to area 0, "outside", unless its bounds lie wholly inside one box), and is drawn in the main pass only when one of its areas is reached: the camera is in it, or a chain of open OcclusionPortal entities in view leads to it. _Since 0.35.0._
- [OcclusionPortal](components/3d.md#occlusionportal): An opening between two OcclusionArea rooms (M75.2; a door, a window, an archway): what is seen through it from the first room is drawn in the second. _Since 0.35.0._
- [ProbeVolume](components/3d.md#probevolume): Probe volume: one component that gives a level its bounce light with no size to think about. _Since 0.86.0._
- [Propeller](components/3d.md#propeller): A propeller, water jet or fan: it pushes the RigidBody3D on its entity or above it, at the point where the entity is and along the entity's -Z (turned by `pitch` and `yaw`), and can carry a rudder blade there. _Since 0.80.0._
- [RealtimeGI](components/3d.md#realtimegi): Realtime global illumination: a grid of probes over an axis-aligned box of the world (centred on the entity's world position + `offset`, `size` and `spacing` as LightProbeGroup) that the renderer captures a few at a time while the game runs. _Since 0.33.0._
- [ReflectionProbe](components/3d.md#reflectionprobe): Captures the scene around this entity into a small map (an octahedral image: the six directions of a cube unfolded onto a square) with its blurry versions for rough surfaces and the diffuse light as nine spherical harmonics, and keeps it in the engine's probe atlas. _Since 0.33.0._
- [Rotor](components/3d.md#rotor): A rotor of a helicopter or a drone: it pushes the RigidBody3D above it along the entity's +Y, at the point where the entity is. _Since 0.80.0._
- [Sail](components/3d.md#sail): A sail: the scene's wind (SceneSettings.wind) pushes the RigidBody3D on its entity or above it, at the point where the entity is (put it at the middle of the cloth). _Since 0.80.0._
- [ScatterRule](components/3d.md#scatterrule): The recipe `foliage.scatter` follows to fill the Foliage of this entity (or of the entity named by `terrain`'s) with instances: which meshes, how dense, on which slopes, heights and painted layers. _Since 0.35.0._
- [Shells](components/3d.md#shells): Fur, short grass or moss drawn as shells: the mesh of the entity's MeshRenderer is drawn `layers` more times, each copy pushed a little further out along the surface normal (up to `height` metres), and every layer keeps only the pixels a strand passes through, so the stack reads as thousands of strands on a mesh with no hair geometry. _Since 0.67.0._
- [SpringBones](components/3d.md#springbones): Secondary motion for the skinned model of the Animator on the same entity (docs/animation/ANIMATION_3D.md): the chains of bones the skeleton marks (hair, a tail, a cape, a skirt, ears, made by rig.add_chain or the tail and chain templates of rig.create) swing after the body without a clip. _Since 0.48.0._
- [Terrain](components/3d.md#terrain): A large landscape: a heightmap drawn as a mesh that coarsens with distance, painted with up to 8 material layers weighted by splat maps, with holes (caves, wells) and an automatic collider. _Since 0.35.0._
- [Tracks](components/3d.md#tracks): Makes the Vehicle on this entity a tracked one (a tank, an excavator): the Wheel children of each side turn as one under a track, none of them steers, and the vehicle turns by the difference of the two speeds, on the spot too. _Since 0.80.0._
- [Vehicle](components/3d.md#vehicle): A vehicle: put it on the entity that has the RigidBody3D and Collider3D of the body, and give it child entities with a Wheel component (kind wheeled; a Tracks beside this component makes it tracked) or with Propeller and Sail components (kind boat, or hovercraft with a HoverCushion). _Since 0.80.0._
- [VehicleEffects](components/3d.md#vehicleeffects): Skid marks, dust, sound and rumble of a Vehicle, on the same entity. _Since 0.80.0._
- [VoxelVolume](components/3d.md#voxelvolume): A grid of cubes (a voxel model) drawn in 3D that the game can dig into. _Since 0.72.0._
- [Water](components/3d.md#water): A body of water in 3D: a lake or pond (`plane`), a model (`mesh`), a river that follows a Spline (`spline`) or the open sea (`ocean`). _Since 0.66.0._
- [Wheel](components/3d.md#wheel): One wheel of a Vehicle, on a child entity (at any depth) placed where the wheel's centre is with the car standing still. _Since 0.80.0._

### [Animation](components/animation.md)

- [Face](components/animation.md#face): The life of a face: the eyes look at something within limits, the eyelids blink on their own, and the face holds a mood. _Since 0.69.0._
- [LipSync](components/animation.md#lipsync): Makes a face speak: it turns the visemes (mouth shapes: sil PP FF TH DD kk CH SS nn RR aa E I O U) of a voice into the mouth of the entity. _Since 0.69.0._

### [Audio](components/audio.md)

- [AudioListener](components/audio.md#audiolistener): The 'ears' for spatial audio, usually on the camera or player.
- [AudioSource](components/audio.md#audiosource): Plays a sound clip from the entity.
- [MusicPlayer](components/audio.md#musicplayer): Plays a song document (*.song.json, docs/MUSIC.md) as adaptive music. _Since 0.16.0._

### [Camera](components/camera.md)

- [Camera](components/camera.md#camera): Renders the scene to the screen.
- [PostProcess](components/camera.md#postprocess): A stack of screen effects (tonemap, exposure, bloom, colour grading, vignette, chromatic aberration, film grain, lens distortion, sharpen, outline, pixelate, posterize, ambient occlusion, bounced light, depth of field, motion blur, reflections, fog, sun shafts, the view under water, radial blur, temporal antialiasing, colour filter), every one off by default except the view under a Water (underwaterEnabled, on by default: the engine draws it whether the camera has a PostProcess or not, and switching it off here turns it off for this camera). _Since 0.31.0._

### [Core](components/core.md)

- [EntityInfo](components/core.md#entityinfo): Identity of an entity; present on every entity.
- [Interpolation](components/core.md#interpolation): Draws this entity at the pose BETWEEN the last two fixed simulation steps, so a 60 Hz simulation moves smoothly on a 120-144 Hz display (docs/RENDERING.md, "Render interpolation"). _Since 0.30.0._
- [Transform](components/core.md#transform): Position, rotation and scale of an entity relative to its parent.

### [Gameplay](components/gameplay.md)

- [Networked](components/gameplay.md#networked): Replicates the entity in a multiplayer session (docs/MULTIPLAYER.md): the server owns its state and sends the fields listed here to the clients. _Since 0.81.0._

### [Physics](components/physics.md)

- [CharacterController3D](components/physics.md#charactercontroller3d): A walking character: a kinematic capsule that moves and slides. _Since 0.2.0._
- [Collider2D](components/physics.md#collider2d): Collision shape for 2D physics.
- [Collider3D](components/physics.md#collider3d): Collision shape for 3D physics: box, sphere, capsule, convex hull, triangle mesh or heightfield (terrain).
- [Heightfield3D](components/physics.md#heightfield3d): The grid of heights of a terrain collider: put it with a Collider3D whose shape is "heightfield" on a static entity (no RigidBody3D, or type static). _Since 0.27.0._
- [Joint2D](components/physics.md#joint2d): A Box2D joint on this entity's body: revolute (a hinge / pendulum / wheel axle), distance (a rope or spring of fixed length), prismatic (a slider along an axis) or weld (glue two bodies together). _Since 0.2.0._
- [Joint3D](components/physics.md#joint3d): Joins this entity's RigidBody3D to another body or to the world: a hinge (door, pendulum, wheel), a ball joint (rope link, ragdoll shoulder, with a swing cone and a twist range), a fixed joint (welds the two bodies), a slider (piston, drawer, lift), a distance joint (rod, rope, spring) or a sixDof joint (each of three translations and three rotations locked, free or limited). _Since 0.2.0._
- [NavLink3D](components/physics.md#navlink3d): An off-mesh link of the NavMesh3D: a jump across a gap, a climb up a ladder, a drop off a ledge. _Since 0.3.0._
- [NavMesh3D](components/physics.md#navmesh3d): A navigation mesh for path finding on 3D ground. _Since 0.3.0._
- [Ragdoll](components/physics.md#ragdoll): A character physics can take over: it falls, is hit, lies and gets up again (docs/animation/ANIMATION_RAGDOLL.md). _Since 0.79.0._
- [RigidBody2D](components/physics.md#rigidbody2d): Puts the entity under 2D physics (Box2D).
- [RigidBody3D](components/physics.md#rigidbody3d): Simple 3D physics body for arcade games (spheres, oriented boxes, capsules and convex hulls; a triangle-mesh collider is for static level geometry only).
- [SoftBody2D](components/physics.md#softbody2d): A soft 2D body: a closed outline of points that falls, squashes, pushes rigid bodies and is pushed by them, rests on colliders and tilemaps and collides with other soft bodies (jelly, slime, a balloon, a tyre). _Since 0.75.0._

### [Scene](components/scene.md)

- [Footprints](components/scene.md#footprints): Put it on a character or a vehicle: while it moves over snow, mud or wet ground it leaves prints (docs/outdoors/OUTDOORS_WEATHER.md, "Footprints"). _Since 0.64.0._
- [SceneSettings](components/scene.md#scenesettings): Scene-wide settings stored under "settings" in the scene file: lighting, fog, gravity and background music.
- [Spline](components/scene.md#spline): A curve through points, in the entity's local space (so the entity's Transform moves, turns and scales the whole curve). _Since 0.65.0._
- [SplineFollower](components/scene.md#splinefollower): Moves its own entity along the curve of a Spline (another entity's `spline`), `speed` metres per second, until the end (`once`), round again (`loop`) or back and forth (`pingPong`). _Since 0.65.0._
- [SplineJunction](components/scene.md#splinejunction): Where 2 to 6 roads (Splines with a SplineMesh) meet: a filled surface with rounded corners that joins the road edges, and the roads stop short of it so the meshes meet edge to edge, without a gap or an overlap. _Since 0.65.0._
- [SplineMesh](components/scene.md#splinemesh): A mesh that follows a Spline: a road, a path, a rail, a wall, a fence, a pipe (kind "extrude": a cross-section swept along the curve), a model repeated along it (kind "repeat": fence posts, a rail piece, lamps) or hanging cables (kind "cable": wires between poles). _Since 0.65.0._
- [TimeOfDay](components/scene.md#timeofday): The clock of the game day and the sun and moon it drives (docs/OUTDOORS.md). _Since 0.64.0._
- [Weather](components/scene.md#weather): The weather of the scene (docs/OUTDOORS.md, "Weather"): blends weather STATES (the built-in clear, cloudy, rain, storm, snow, fog and sandstorm, or your own *.weather.json) on top of the TimeOfDay. _Since 0.64.0._

### [Scripting](components/scripting.md)

- [Script](components/scripting.md#script): Attaches JavaScript behaviour to the entity.

### [UI](components/ui.md)

- [Button](components/ui.md#button): Clickable button with a text label. _Since 0.1.6._
- [CameraView](components/ui.md#cameraview): A 3D (or 2D) view inside the UI (docs/MENUS.md, "A camera inside the UI"): draws the camera named by `camera` into this entity's rectangle, so an item turning on a stage, a character portrait or a map lives in a menu with the clipping of a ScrollList, the `layer` order, the right-to-left mirroring and the modal Panel of any widget. _Since 0.3.0._
- [Captions](components/ui.md#captions): The subtitles of the game (docs/TEXT.md, "Captions"): draws the lines that `audio.play(path, { caption })` and `ui.caption(text, seconds)` put on the caption list, the newest `maxLines` of them, at the bottom of this entity's rectangle on a background that hugs the text. _Since 0.2.0._
- [Chart](components/ui.md#chart): A bar or line chart (docs/MENUS.md, "Charts"): draws `values` as bars or lines inside this entity's rectangle, scaled to the axis, in one batch by the UI layer, with a baseline rule, the axis maximum and minimum written in the current language's number format, and optional vertical `marks`. _Since 0.3.0._
- [DialogueRunner](components/ui.md#dialoguerunner): A conversation playing in the scene (docs/DIALOGUE.md): the document `file` (a *.dialogue written like a script, with nodes, lines with a speaker, choices with conditions, variables and jumps) says what is said, and this component holds where the conversation is, so a saved game resumes it on the same line. _Since 0.57.0._
- [Interactable](components/ui.md#interactable): Makes this entity, whatever it is made of (sprites, shapes, text, children), a widget that joins the same focus, navigation and events as Button, Toggle and Slider: hover, press, click, focus, the arrow keys / d-pad (spatial navigation), ui_next / ui_previous (Tab), ui_submit / ui_cancel, Panel.modal scopes, game.click, ui.widgetAt and the ui.* commands find it by id. _Since 0.4.0._
- [InteractableVisual](components/ui.md#interactablevisual): Makes this entity follow the state of an Interactable with no script. _Since 0.4.0._
- [NumberCounter](components/ui.md#numbercounter): Counts a number up or down on the Text of the same entity (a score, coins, a price): set `value` and the engine writes prefix + the number + suffix into Text.text every frame (on the UI's frame time: real time, also at time.scale 0), from the number it showed to the new `value` in `duration` seconds with `easing`. _Since 0.60.0._
- [Panel](components/ui.md#panel): Container widget: a background rectangle (solid or 9-slice) whose children are laid out in a row, a column or a grid. _Since 0.1.6._
- [ScrollList](components/ui.md#scrolllist): Scrolling container: its children are stacked in a column (aligned left, packed at the top) at -scroll, and everything drawn by them and their descendants (widgets, Text, Sprite, Shape2D) is CLIPPED to the list's rectangle. _Since 0.1.6._
- [Slider](components/ui.md#slider): Horizontal value slider: label in the left 35% (when not empty), the track in the next 50% (85% without a label) with a fill and a knob in accentColor, the value in the last 15% (with labelAbove the label is above the track and the track gets the 85%). _Since 0.1.6._
- [TextField](components/ui.md#textfield): Single-line text input with a caret, a selection, the clipboard and IME composition. _Since 0.1.6._
- [Toggle](components/ui.md#toggle): Check box with a label: a square box at the left (a filled inner square in accentColor when on) and the label to its right. _Since 0.1.6._
- [TouchButton](components/ui.md#touchbutton): On-screen button for phones and tablets (docs/MOBILE.md): a disc in `color` (darker while held) with an optional label. _Since 0.2.0._
- [TouchStick](components/ui.md#touchstick): On-screen analog stick for phones and tablets (docs/MOBILE.md): a disc in `color` with a knob that follows the finger. _Since 0.2.0._
- [UiMeter](components/ui.md#uimeter): A display-only bar (health, energy, progress) with a trailing segment: the engine animates it, a game needs no tween code (docs/UI.md, "Meters"). _Since 0.60.0._
- [UiMotion](components/ui.md#uimotion): Declared transitions of a UI element: the engine plays them, a game needs no tweens. _Since 0.60.0._
- [Video](components/ui.md#video): A video on the screen (docs/menus/MENUS_RECIPES.md, "A studio intro"): plays an .mpg file (MPEG-1 video with MP2 sound, the same decoder on every platform) in this entity's rectangle, the way an image fills a widget. _Since 0.3.0._
- [VirtualKeyboard](components/ui.md#virtualkeyboard): An on-screen keyboard that types into a TextField: the keys are built below this entity, which is a WorldCanvas or a Panel. _Since 0.82.0._
- [WorldCanvas](components/ui.md#worldcanvas): A rectangle in the world that shows the UI widgets below this entity (Panel, Button, Slider, ...): a menu on a wall, a watch, a computer screen. _Since 0.82.0._

### [World](components/world.md)

- [StreamedWorld](components/world.md#streamedworld): Turns this scene into a streamed world: `world` names an index file (<name>.world.json: the cell size and, for each cell, its bounds and its scene file). _Since 0.35.0._
- [StreamingAnchor](components/world.md#streaminganchor): Makes the world around this entity load and unload as it moves: a streamed scene is cut into cells (the `world.cells` command lists them), and the cells nearer than loadRadius to any enabled anchor are loaded, those farther than unloadRadius from all of them are unloaded. _Since 0.35.0._

### [XR](components/xr.md)

- [RealAnchor](components/xr.md#realanchor): Puts the entity where an anchor is (game.xr.anchors.create or load): it takes the anchor's position and rotation while the headset tracks it, so it stays on the same spot of the real room when the headset corrects itself, and keeps its last pose while it does not. _Since 0.82.0._
- [RealPiece](components/xr.md#realpiece): Written by the engine on the entity of one piece of the player's room (RealRoom): read it, do not set it. _Since 0.82.0._
- [RealRoom](components/xr.md#realroom): On the XROrigin: makes an entity under the origin for every piece of the player's real room (floor, walls, table, ...; a headset that knows the room, or xr.simulate {room}), moves it when the device corrects itself and destroys it when the piece is gone. _Since 0.82.0._
- [RealSurface](components/xr.md#realsurface): Shows the real world where this entity's mesh is, for a headset that can see through (or xr.simulate): the mesh of its MeshRenderer is used as a shape only, its material is not seen. _Since 0.82.0._
- [XRGrabbable](components/xr.md#xrgrabbable): A thing that XRGrabber hands can take. _Since 0.82.0._
- [XRGrabber](components/xr.md#xrgrabber): Lets this entity grab XRGrabbable and XRMechanism things: on a hand of the headset (an XRTracked or XRHand child of the XROrigin) or, in a flat game, on a camera or player with a mouse or forward ray. _Since 0.82.0._
- [XRHand](components/xr.md#xrhand): Shows a hand of the headset's player: give it to a child of the XROrigin, one for each hand. _Since 0.82.0._
- [XRLocomotion](components/xr.md#xrlocomotion): Moving the player, on the XROrigin entity: teleport, smooth movement, snap or smooth turn, climbing and the comfort vignette. _Since 0.82.0._
- [XRMechanism](components/xr.md#xrmechanism): A lever, wheel, slider, door, push button or dial that hands move within real limits: put it on a body with a Joint3D (hinge for lever, wheel, door and dial; slider for slider and button). _Since 0.82.0._
- [XROrigin](components/xr.md#xrorigin): Where the player of a headset stands: the entity's place is the headset's tracking origin, and its Transform (and its parents') moves, turns and scales the player (the same number in x, y, z: 10 makes a giant, whose eyes are also ten times as far apart). _Since 0.82.0._
- [XRSocket](components/xr.md#xrsocket): A place that takes a thing: a holster, a slot, a lock for a key. _Since 0.82.0._
- [XRTracked](components/xr.md#xrtracked): Keeps this entity at a hand (or the gaze) of the headset's player: give it to a child of the XROrigin and put a controller model, a tool or a pointer on it. _Since 0.82.0._

## Commands

Every command is a CLI call (`factoria call <name> '<json>'`), an MCP tool (dots become underscores) and a script function (`fa.call(name, args)`). Commands of plugins (for example `steam.*`) and the project's own `tools/*.js` are not listed: they depend on the project.

### [ai](commands/ai.md)

- [`agent.cost`](commands/ai.md#agentcost): Read the transcript of one AI CLI run that made a game (scripts/agent-cost.sh): steps and tokens to the first playable build, engine errors met and missed. _Since 0.22.0._
- [`ai.extensions`](commands/ai.md#aiextensions): Show the extensions (plugins, skills, hooks) AI runs load, per role, and what stops one from loading. _Since 0.11.0._
- [`ai.hooks`](commands/ai.md#aihooks): List the hooks (programs and JavaScript modules run on events) and the recent runs of every hook. _Since 0.11.0._
- [`ai.hooks_test`](commands/ai.md#aihooks_test-modifies-state): Run the configured hooks of one event with a sample input and show what they decide. _Since 0.11.0._
- [`ai.memory`](commands/ai.md#aimemory): List the project memory: the facts, decisions and preferences the AI keeps about this project. _Since 0.53.0._
- [`ai.memory_consolidate`](commands/ai.md#aimemory_consolidate-modifies-state): Tidy the project memory: merge duplicates, drop facts about things that are gone, link related entries. _Since 0.53.0._
- [`ai.memory_delete`](commands/ai.md#aimemory_delete-modifies-state): Delete an entry of the project memory (and the links to it); it can be restored. _Since 0.53.0._
- [`ai.memory_set`](commands/ai.md#aimemory_set-modifies-state): Remember a fact, decision or preference about this project, edit an entry of the memory, or restore a deleted one. _Since 0.53.0._
- [`ai.models`](commands/ai.md#aimodels-modifies-state): List the models each AI provider offers (the values for roles.<role>.model).
- [`ai.plugin_install`](commands/ai.md#aiplugin_install-modifies-state): Install a Claude Code marketplace plugin (the user's action) and add it to ai.json extensions. _Since 0.11.0._
- [`ai.providers`](commands/ai.md#aiproviders): List configured AI providers and roles, or diagnose which ones are usable (doctor).
- [`ai.retrospective`](commands/ai.md#airetrospective-modifies-state): Look back at this project's recorded AI runs, find where they wasted steps, minutes or tokens and file at most three efficiency entries. _Since 0.17.0._
- [`ai.review`](commands/ai.md#aireview-modifies-state): Ask the art critics (kind art) or the game reviewers (kind game) for their opinion and a score (blocks until done). _Since 0.4.0._
- [`ai.review_feedback`](commands/ai.md#aireview_feedback-modifies-state): Check an ENGINE_FEEDBACK.json entry's `share` text before it can be shared: a real gap, about the engine, not possible yet. _Since 0.10.0._
- [`ai.reviews`](commands/ai.md#aireviews): List the saved reviews of the art critics and the game reviewers, newest first, with their scores. _Since 0.4.0._
- [`ai.run`](commands/ai.md#airun-modifies-state): Run an AI agent on a task in the current project (blocks until it finishes).
- [`ai.saver_fact`](commands/ai.md#aisaver_fact-modifies-state): Accept or decline a proposed project fact: one line added to the project's AGENTS.md. _Since 0.11.0._
- [`ai.saver_group`](commands/ai.md#aisaver_group-modifies-state): Accept or decline a proposed tool group for this project (loaded in full up front from the next run). _Since 0.11.0._
- [`ai.savers`](commands/ai.md#aisavers): Show the engine's token savers (loop guard, learned tool groups, project facts), what this project's runs learned and the proposals waiting for an answer. _Since 0.11.0._
- [`ai.session_timeline`](commands/ai.md#aisession_timeline): Show where the time of a recorded AI session went: the long gaps and what was going on in each. _Since 0.9.0._
- [`ai.settings.get`](commands/ai.md#aisettingsget): Show the AI settings (roles, limits, assets, savers, tool servers, extensions) with where each value comes from: this project, your defaults or the engine. _Since 0.17.0._
- [`ai.settings.set`](commands/ai.md#aisettingsset-modifies-state): Change one AI setting of this project; a project change waits for the user to accept it in the editor. Your own defaults (scope user) only the user changes. _Since 0.17.0._
- [`ai.tool_plan`](commands/ai.md#aitool_plan): Show which commands the built-in AI agent of a role gets as tools in full and which only as catalog lines. _Since 0.11.0._
- [`ai.tool_servers`](commands/ai.md#aitool_servers): List the external tool servers (MCP) the user configured in ai.json, and optionally test them. _Since 0.8.0._

### [anim](commands/anim.md)

- [`anim.add_event`](commands/anim.md#animadd_event-modifies-state): Add an event to a clip: a game event and/or game feel actions run when the clip passes its time. _Since 0.7.0._
- [`anim.add_track`](commands/anim.md#animadd_track-modifies-state): Add a track to a clip, with keys or the part's current value as its first key. _Since 0.7.0._
- [`anim.check`](commands/anim.md#animcheck-modifies-state): Find what is wrong with a clip, and with how it fits its character. _Since 0.7.0._
- [`anim.create_clip`](commands/anim.md#animcreate_clip-modifies-state): Write a new keyframed 2D clip file (*.anim.json). _Since 0.7.0._
- [`anim.exposure`](commands/anim.md#animexposure-modifies-state): One still picture of a 2D or 3D clip over time (ghost poses, joint trails, skeleton, foot contacts) plus the numbers: foot slides, pops and joints past their limits. CLI, editor, MCP only (not in the exported player). _Since 0.61.0._
- [`anim.filmstrip`](commands/anim.md#animfilmstrip-modifies-state): One picture with a grid of a clip's poses, to see the whole motion at once. CLI, editor, MCP only (not in the exported player). _Since 0.7.0._
- [`anim.list`](commands/anim.md#animlist): List the 2D clips of an entity's Animator (or of a clip file): tracks, events, layers and the current state. CLI, editor, MCP only (not in the exported player). _Since 0.7.0._
- [`anim.move_event`](commands/anim.md#animmove_event-modifies-state): Move an event of a clip to another time. _Since 0.7.0._
- [`anim.move_keys`](commands/anim.md#animmove_keys-modifies-state): Move and scale a selection of keys in time. _Since 0.7.0._
- [`anim.pose`](commands/anim.md#animpose-modifies-state): Pose an entity as one of its clips is at a time, and leave it there. CLI, editor, MCP only (not in the exported player). _Since 0.7.0._
- [`anim.remove_event`](commands/anim.md#animremove_event-modifies-state): Remove an event from a clip. _Since 0.7.0._
- [`anim.remove_keys`](commands/anim.md#animremove_keys-modifies-state): Remove keys of one track of a clip, by time or all of them. _Since 0.7.0._
- [`anim.remove_track`](commands/anim.md#animremove_track-modifies-state): Remove a whole track (all its keys) from a clip. _Since 0.7.0._
- [`anim.restore`](commands/anim.md#animrestore-modifies-state): Put a clip file back to a whole document, or delete it: the undo and redo of the anim.* edits. _Since 0.7.0._
- [`anim.set_clip`](commands/anim.md#animset_clip-modifies-state): Set the duration, loop or description of a clip. _Since 0.7.0._
- [`anim.set_event`](commands/anim.md#animset_event-modifies-state): Rename an event of a clip, or replace its data or its game feel actions. _Since 0.7.0._
- [`anim.set_interp`](commands/anim.md#animset_interp-modifies-state): Set how selected keys reach the next key: interp or easing, and bezier tangents. _Since 0.7.0._
- [`anim.set_keys`](commands/anim.md#animset_keys-modifies-state): Add or replace keys of one track of a clip, creating the track if it is missing. _Since 0.7.0._
- [`anim2d.generate`](commands/anim.md#anim2dgenerate-modifies-state): Write a 2D clip (idle, breath, blink, walk, run, jump, attack, hit, death) made from the proportions of a rig2d.create rig, the feet planted by IK2D. _Since 0.62.0._
- [`anim2d.generators`](commands/anim.md#anim2dgenerators): List the 2D clip generators (idle, breath, blink, walk, run, jump, attack, hit, death) with the parameters of each: type, range, default and what it does. _Since 0.62.0._
- [`anim3d.add_event`](commands/anim.md#anim3dadd_event-modifies-state): Add an event to a 3D clip: a game event and/or game feel actions the Animator runs when the clip passes its time. _Since 0.16.0._
- [`anim3d.aim_offset`](commands/anim.md#anim3daim_offset-modifies-state): Make the poses of an aim offset (a rig turning its spine, neck and arms by yaw and pitch) and the animation graph layer that blends them. _Since 0.78.0._
- [`anim3d.blend_space`](commands/anim.md#anim3dblend_space-modifies-state): Make a walk/jog/run (or eight-way strafe) blend for a rig: the clips, their sync markers and the animation graph. _Since 0.78.0._
- [`anim3d.clean`](commands/anim.md#anim3dclean-modifies-state): Clean a 3D clip (an imported glTF animation or any .anim.json): smooth jitter, find and plant the feet, keep the root over them, drop keys within an error budget; returns a before/after filmstrip. _Since 0.48.0._
- [`anim3d.create`](commands/anim.md#anim3dcreate-modifies-state): Write a new, empty 3D bone clip (*.anim.json, format factoria.anim3d/1) for a skinned rig; add tracks with anim3d.set_keys. _Since 0.16.0._
- [`anim3d.generate`](commands/anim.md#anim3dgenerate-modifies-state): Generate a 3D bone clip for a baked rig from parameters: walk and run (stride, cadence, bounce, arm swing), quadruped trot and gallop, idle breathing, swings of tails and chains, hit reactions and whole-body actions (anim3d.generators lists every kind). Planted feet do not slide. _Since 0.16.0._
- [`anim3d.generators`](commands/anim.md#anim3dgenerators): List the clip generators of anim3d.generate with their parameters, ranges and defaults. _Since 0.16.0._
- [`anim3d.info`](commands/anim.md#anim3dinfo): Describe a 3D bone clip (duration, tracks, events, contacts, how it was generated) and, with `rig`, check its bones against a baked rig; with no `path`, list the 3D clips of the project. _Since 0.16.0._
- [`anim3d.make_additive`](commands/anim.md#anim3dmake_additive-modifies-state): Turn a 3D clip into an additive one (its differences from a reference pose) to layer over other clips; writes a new file. _Since 0.78.0._
- [`anim3d.mirror`](commands/anim.md#anim3dmirror-modifies-state): Mirror a whole 3D clip left to right (bones, contacts, footL/footR markers, travel direction). _Since 0.78.0._
- [`anim3d.mirror_pose`](commands/anim.md#anim3dmirror_pose-modifies-state): Key the left/right mirror of a 3D clip's pose at a time: swap both sides, or copy one side onto the other (bones are paired by canonical name: thigh_l <-> thigh_r). _Since 0.16.0._
- [`anim3d.motion_db`](commands/anim.md#anim3dmotion_db-modifies-state): Build the motion database of a set of 3D clips (one row of 27 features per frame, mirrored copies too) and list the speeds and turns it has no clip for. _Since 0.70.0._
- [`anim3d.motion_db_info`](commands/anim.md#anim3dmotion_db_info): List the motion databases of the project, or one's clips, holes and whether a clip changed since it was built. _Since 0.70.0._
- [`anim3d.move_keys`](commands/anim.md#anim3dmove_keys-modifies-state): Move keys of a 3D clip in time by dt seconds (a dopesheet drag); a moved key replaces the key it lands on. _Since 0.16.0._
- [`anim3d.pose`](commands/anim.md#anim3dpose-modifies-state): Key a named pose (head_down, arms_up, crouch, wings_open...) into a 3D clip at a time. _Since 0.48.0._
- [`anim3d.poses`](commands/anim.md#anim3dposes): List the named poses (head_down, arms_up, crouch, wings_open...) and which of them a rig can be given. _Since 0.48.0._
- [`anim3d.preview`](commands/anim.md#anim3dpreview-modifies-state): Draw a 3D bone clip as a filmstrip: the baked rig posed at evenly spaced times, shaded, on a ground grid, with the feet that are on the ground marked; returns the PNG. _Since 0.16.0._
- [`anim3d.remove_event`](commands/anim.md#anim3dremove_event-modifies-state): Remove an event from a 3D clip. _Since 0.16.0._
- [`anim3d.remove_keys`](commands/anim.md#anim3dremove_keys-modifies-state): Delete keys of a 3D clip by bone, channel and time; a track left with no key goes away. _Since 0.16.0._
- [`anim3d.remove_track`](commands/anim.md#anim3dremove_track-modifies-state): Remove the tracks of one bone from a 3D clip (all its channels, or the one in `channel`; a weights track by `target`). _Since 0.16.0._
- [`anim3d.restore`](commands/anim.md#anim3drestore-modifies-state): Put a 3D clip file back to a whole document, or delete it: the undo and redo of the anim3d.* edits. _Since 0.16.0._
- [`anim3d.retarget`](commands/anim.md#anim3dretarget-modifies-state): Carry a 3D clip from one baked rig to another (other proportions, a different template) by bone role, index and side; root motion and feet are scaled and planted feet stay planted. _Since 0.16.0._
- [`anim3d.set_clip`](commands/anim.md#anim3dset_clip-modifies-state): Set the duration (cut or retime), loop, ground speed or description of a 3D clip. _Since 0.16.0._
- [`anim3d.set_event`](commands/anim.md#anim3dset_event-modifies-state): Move, rename or change the data or the game feel actions of an event of a 3D clip. _Since 0.16.0._
- [`anim3d.set_interp`](commands/anim.md#anim3dset_interp-modifies-state): Set how selected keys of a 3D clip reach the next key: linear, step, bezier or an easing (the M42 curves). _Since 0.16.0._
- [`anim3d.set_keys`](commands/anim.md#anim3dset_keys-modifies-state): Add or replace keys of one bone's track in a 3D clip (rotation as euler degrees or quaternion, translation, scale, or the weight of a morph target); a key at the time of an existing one replaces it. _Since 0.16.0._
- [`anim3d.sync_markers`](commands/anim.md#anim3dsync_markers-modifies-state): Find or set the sync markers (footL, footR: when each foot lands) that keep the clips of a synced blend in step. _Since 0.78.0._
- [`ik3d.check`](commands/anim.md#ik3dcheck): Check the `solvers` of an IK3D component against a baked rig: types, keys, number ranges, bone names ('did you mean') and chains (root -> mid -> end). _Since 0.16.0._
- [`ik3d.key`](commands/anim.md#ik3dkey-modifies-state): Solve a 3D IK solver (two-bone with pole, or look-at) on a clip's pose at a time and key the bones it moved: the way an IK handle poses a chain. _Since 0.16.0._
- [`ik3d.solve`](commands/anim.md#ik3dsolve): Run one IK3D solver offline on a baked rig (its rest pose, or a clip's pose at a time) and report whether it reached, the error and where the bones ended up. _Since 0.16.0._
- [`timeline.add_item`](commands/anim.md#timelineadd_item-modifies-state): Add an item to a track that has items (card, fade, sound, music, event, command, animation). _Since 0.52.0._
- [`timeline.add_track`](commands/anim.md#timelineadd_track-modifies-state): Add a track to a timeline: a property track (keys) or a track of items (cards, fades, sounds...). _Since 0.52.0._
- [`timeline.check`](commands/anim.md#timelinecheck): Read a timeline file and list every problem, with its JSON pointer and the fix. _Since 0.52.0._
- [`timeline.create`](commands/anim.md#timelinecreate-modifies-state): Write a new timeline file (*.timeline.json). _Since 0.52.0._
- [`timeline.move_keys`](commands/anim.md#timelinemove_keys-modifies-state): Move and scale a selection of keys of a property track in time. _Since 0.52.0._
- [`timeline.remove_item`](commands/anim.md#timelineremove_item-modifies-state): Remove an item from a track. _Since 0.52.0._
- [`timeline.remove_keys`](commands/anim.md#timelineremove_keys-modifies-state): Remove keys of a property track by time. _Since 0.52.0._
- [`timeline.remove_track`](commands/anim.md#timelineremove_track-modifies-state): Remove a whole track (all its keys or items) from a timeline. _Since 0.52.0._
- [`timeline.restore`](commands/anim.md#timelinerestore-modifies-state): Put a timeline file back to a whole document, or delete it: the undo and redo of the timeline.* edits. _Since 0.52.0._
- [`timeline.set`](commands/anim.md#timelineset-modifies-state): Set the duration, description or markers of a timeline. _Since 0.52.0._
- [`timeline.set_item`](commands/anim.md#timelineset_item-modifies-state): Change keys of an item (move it, change its text, volume, fade...). _Since 0.52.0._
- [`timeline.set_keys`](commands/anim.md#timelineset_keys-modifies-state): Add or replace keys of a property track. _Since 0.52.0._
- [`timeline.set_track`](commands/anim.md#timelineset_track-modifies-state): Rename, mute, unmute or re-aim a track. _Since 0.52.0._
- [`timeline.snap`](commands/anim.md#timelinesnap-modifies-state): Move cuts, keys and markers onto the beats, bars, half beats or markers of the music. _Since 0.52.0._

### [api](commands/api.md)

- [`api.commands`](commands/api.md#apicommands): Describe every registered command (name, summary, schema).
- [`api.components`](commands/api.md#apicomponents): Describe every component type: fields, kinds, defaults, docs.
- [`api.scripting`](commands/api.md#apiscripting): Machine-readable JavaScript API (modules, classes, functions) for gameplay scripts.

### [assets](commands/assets.md)

- [`assets.analyze_audio`](commands/assets.md#assetsanalyze_audio-modifies-state): Measure the loudness of a sound (or of every sound) and keep the result in assets.json. _Since 0.1.6._
- [`assets.animate_svg`](commands/assets.md#assetsanimate_svg-modifies-state): Draw an animation with code (a JS module that returns the SVG of each frame, or an SVG with SMIL) and bake it into a sprite sheet PNG plus its `sheet` entry, offline: no provider, no key. _Since 0.6.0._
- [`assets.bake_directions`](commands/assets.md#assetsbake_directions-modifies-state): Bake a 3D model (a model document with knobs, or a glTF with clips) from 1 to 16 compass directions (1, 2, 4, 8 or 16) into a sprite sheet: for 2D, top-down and isometric games, with an optional pixel-art grid and palette. _Since 0.51.0._
- [`assets.bake_displacement`](commands/assets.md#assetsbake_displacement-modifies-state): Make the geometry of the meshes with a displacement map now, and report its triangles and size. _Since 0.86.0._
- [`assets.bake_sheet`](commands/assets.md#assetsbake_sheet-modifies-state): Bake an entity the engine draws (a prefab, or an entity of a scene) into a sprite sheet: Shape2D, tweens, particles and scripts play and are captured frame by frame. _Since 0.6.0._
- [`assets.bake_stack`](commands/assets.md#assetsbake_stack-modifies-state): Turn a voxel document or a 3D model into the slice sheet of a SpriteStack (a pseudo-3D top-down sprite), with an optional normal sheet and prefab. _Since 0.72.0._
- [`assets.check_art`](commands/assets.md#assetscheck_art-modifies-state): Check pictures against the house style and how they read in the game: palette fit, contrast over the real backgrounds, readability at phone and desktop size, halos on alpha edges, and set consistency; returns an annotated picture. _Since 0.16.0._
- [`assets.check_licenses`](commands/assets.md#assetscheck_licenses): Check the licence of every asset: missing, unclear, forbidden for a sold game, credit missing. _Since 0.61.0._
- [`assets.check_mix`](commands/assets.md#assetscheck_mix-modifies-state): Measure every sound of the project together: loudness per bus, music masking effects, clicks, loop seams, clipping, true peak; each finding has a fix. _Since 0.16.0._
- [`assets.check_set`](commands/assets.md#assetscheck_set-modifies-state): Check the pictures of one kit (a tileset, the props of a level) against each other: the ones that break the kit's palette, texel density or scale, named against the kit's median with the fix. _Since 0.51.0._
- [`assets.compare_models`](commands/assets.md#assetscompare_models): Compare two models (an original and its LOD, simplified or compressed copy) as one picture, before on the left and after on the right from the same camera, with triangles, vertices, materials, file bytes, bounds and what changed. _Since 0.54.0._
- [`assets.contact_sheet`](commands/assets.md#assetscontact_sheet-modifies-state): Look at a set of images (or .glb models) side by side at their on-screen size, over light, dark and camera-colour backgrounds and in greyscale, labelled with their file names. _Since 0.16.0._
- [`assets.convert_audio`](commands/assets.md#assetsconvert_audio-modifies-state): Convert a WAV in the project to Ogg Vorbis (smaller, streams well) and record where it came from. _Since 0.3.0._
- [`assets.directions_from_image`](commands/assets.md#assetsdirections_from_image-modifies-state): Make walk sheets for every direction from ONE illustration, cleaned and checked against it. _Since 0.47.0._
- [`assets.disclosure`](commands/assets.md#assetsdisclosure): Write the AI-generated content disclosure for store forms (Steam) from the provenance records. _Since 0.1.6._
- [`assets.draw_capsules`](commands/assets.md#assetsdraw_capsules-modifies-state): Make the store page images (capsules, heroes, covers, screenshots) at each store's sizes from one piece of key art and a logo. _Since 0.2.0._
- [`assets.draw_icon`](commands/assets.md#assetsdraw_icon-modifies-state): Draw the game's icon (1024x1024 PNG) and the Android adaptive-icon foreground from shapes and text, no image provider needed. _Since 0.2.0._
- [`assets.export_gif`](commands/assets.md#assetsexport_gif-modifies-state): Play a clip of a sprite sheet out into an animated GIF (palette, loop, integer scale, baseline alignment), with the loop-seam check. _Since 0.51.0._
- [`assets.generate_image`](commands/assets.md#assetsgenerate_image-modifies-state): Generate a PNG image with the image asset provider and record where it came from. _Since 0.1.6._
- [`assets.generate_loop`](commands/assets.md#assetsgenerate_loop-modifies-state): Make a seamless loop offline (a wind or fire bed, a clock, a drone or chord pad) as a WAV or Ogg: no provider, no key. _Since 0.3.0._
- [`assets.generate_model`](commands/assets.md#assetsgenerate_model-modifies-state): Generate a 3D model with the model3d asset provider and record where it came from. _Since 0.1.6._
- [`assets.generate_music`](commands/assets.md#assetsgenerate_music-modifies-state): Generate a music track with the music asset provider and record where it came from. _Since 0.1.6._
- [`assets.generate_sound`](commands/assets.md#assetsgenerate_sound-modifies-state): Generate a sound effect with the sound asset provider and record where it came from. _Since 0.1.6._
- [`assets.generate_sprite_sheet`](commands/assets.md#assetsgenerate_sprite_sheet-modifies-state): Generate a sprite sheet (a grid of animation frames) and record its layout for SpriteAnimator. _Since 0.1.6._
- [`assets.generate_texture`](commands/assets.md#assetsgenerate_texture-modifies-state): Make a material texture (paper, parchment, wood, planks, leather, fabric, stone, brick, tiles, cobble, concrete, plaster, metal, dirt, bark, leaf, grass, moss, pebbles, strata, noise, gradient, vignette) offline: a seeded PNG, no provider and no key. _Since 0.4.0._
- [`assets.generate_voice`](commands/assets.md#assetsgenerate_voice-modifies-state): Generate spoken audio from text with the voice asset provider and record where it came from. _Since 0.1.6._
- [`assets.import`](commands/assets.md#assetsimport-modifies-state): Bring a file made elsewhere (Aseprite, PSD, MagicaVoxel, OBJ, FBX, VRM, Alembic, USD, PNG, WAV, glTF, MP4...) into the project's assets/ folder and record where it came from. _Since 0.1.6._
- [`assets.import_gif`](commands/assets.md#assetsimport_gif-modifies-state): Turn an animated GIF into a sprite sheet PNG with its `sheet` entry: one clip, the frame delays kept. _Since 0.51.0._
- [`assets.inspect`](commands/assets.md#assetsinspect): Say how a picture was made (the recipe inside a baked PNG, compared with assets.json), or what a .fageo geometry cache holds. _Since 0.51.0._
- [`assets.list`](commands/assets.md#assetslist): List project asset files with type and size. Types: texture, audio, font, mesh, script, scene, prefab, material, vfx, hdri, other (by file name).
- [`assets.move`](commands/assets.md#assetsmove-modifies-state): Rename or move files and folders, rewriting every reference to them _Since 0.84.0._
- [`assets.optimize_report`](commands/assets.md#assetsoptimize_report): Report what the project's textures and meshes cost on each platform (disk and video memory), what to change and how much each change saves, against per-platform budgets; optionally estimate one scene's GPU memory. _Since 0.54.0._
- [`assets.optimize_skin`](commands/assets.md#assetsoptimize_skin-modifies-state): Make a .glb or .gltf's skin cost less: keep each vertex's heaviest joints (maxInfluences) and drop the joints no vertex follows and nothing names (pruneJoints), with a report of what stays and why. _Since 0.78.0._
- [`assets.pack_atlas`](commands/assets.md#assetspack_atlas-modifies-state): Pack a folder of images into one atlas PNG and write the frame table (rect and pivot per frame) that a Sprite's `region` reads. _Since 0.3.0._
- [`assets.pick`](commands/assets.md#assetspick-modifies-state): Keep the candidate the person chose: it becomes the slot, the others are dropped. _Since 0.18.0._
- [`assets.preload`](commands/assets.md#assetspreload-modifies-state): Read a list of asset files in the background, ready for their first use. _Since 0.19.0._
- [`assets.preview_in_scene`](commands/assets.md#assetspreview_in_scene-modifies-state): See an asset inside a scene of the game: it is placed (a PNG as a Sprite, a .glb as a MeshRenderer) in a private run of the scene and captured at phone and desktop resolutions. _Since 0.16.0._
- [`assets.preview_sheet`](commands/assets.md#assetspreview_sheet-modifies-state): Look at a sprite sheet the way the game plays it: a labelled grid of its frames (numbers, cell edges, pivot, optional onion skin) plus checks for empty, cut or jumping frames and a loop seam. _Since 0.6.0._
- [`assets.provenance`](commands/assets.md#assetsprovenance): Show where assets came from: the provenance record of one file, or all of them. _Since 0.1.6._
- [`assets.rasterize_svg`](commands/assets.md#assetsrasterize_svg-modifies-state): Turn an SVG (text or a project file) into a PNG at a given size, offline: art you write as vector shapes, no provider and no key. _Since 0.4.0._
- [`assets.regenerate`](commands/assets.md#assetsregenerate-modifies-state): Make a made asset again from the recipe its provenance records, and say what changed. _Since 0.6.0._
- [`assets.review`](commands/assets.md#assetsreview-modifies-state): A cheap one-shot vision review of the pictures you made: a verdict and concrete fixes, grounded on assets.check_art and the style references. _Since 0.16.0._
- [`assets.search`](commands/assets.md#assetssearch): Find an asset by what it shows or sounds like ("a red potion", "footstep on gravel"): ranked paths with why each matched. _Since 0.61.0._
- [`assets.set_provenance`](commands/assets.md#assetsset_provenance-modifies-state): Record where an asset came from (hand-made, imported, or made with AI elsewhere). _Since 0.1.6._
- [`assets.slice_sheet`](commands/assets.md#assetsslice_sheet-modifies-state): Make an image playable by SpriteAnimator: check its frame grid, or find the frames of an uneven sheet and repack them. _Since 0.1.6._
- [`assets.spectrogram`](commands/assets.md#assetsspectrogram-modifies-state): See a sound: a picture of its waveform, spectrogram (log frequency) and loudness curve, with the clipped samples and the loop seam marked. _Since 0.16.0._
- [`assets.subset_font`](commands/assets.md#assetssubset_font-modifies-state): Cut a font down to the characters of the locale tables plus Latin and punctuation (a CJK font from 17 MB to a few hundred KB), pinning a variable font's axes. _Since 0.3.0._
- [`assets.synth_sound`](commands/assets.md#assetssynth_sound-modifies-state): Make a game sound (bark, growl, coin, jump, explosion...) offline from a preset: a deterministic WAV, no provider and no key. _Since 0.3.0._
- [`assets.validate_model`](commands/assets.md#assetsvalidate_model): Check a .glb or .gltf of the project for faults in the file itself (broken accessors, indices out of range, NaN, bad normals, skin weights and joints, missing UVs, degenerate triangles, units, axes, unused data), each finding with where, what and how to fix it. _Since 0.54.0._
- [`audio.bake`](commands/assets.md#audiobake-modifies-state): Render audio documents to WAV/OGG files next to them (only the missing or stale ones unless forced), with their recipe in assets.json. _Since 0.16.0._
- [`audio.create`](commands/assets.md#audiocreate-modifies-state): Write a new audio document (a source and a chain of steps) and bake it. _Since 0.16.0._
- [`audio.edit`](commands/assets.md#audioedit-modifies-state): Add, change, remove or move one step of an audio document (or change its source, seed or output), then bake it. _Since 0.16.0._
- [`audio.info`](commands/assets.md#audioinfo): Check an audio document and say what its chain renders to; with no arguments, list the step types and their fields. _Since 0.16.0._
- [`audio.render`](commands/assets.md#audiorender-modifies-state): Render an audio document in memory: measurements, what each step did, and a waveform/spectrogram picture. Writes no sound. _Since 0.16.0._
- [`building.generate`](commands/assets.md#buildinggenerate-modifies-state): Write a model document with one building built from a footprint (walls with windows and a door, floors, a roof) and bake it to a .glb. _Since 0.65.0._
- [`building.street`](commands/assets.md#buildingstreet-modifies-state): Line a Spline (a road) with buildings: lots on one or both sides, a building model per variant, one entity per lot under a parent entity of the scene file. _Since 0.65.0._
- [`dialogue.add_node`](commands/assets.md#dialogueadd_node-modifies-state): Add a node to a dialogue file, after another node or at the end. _Since 0.57.0._
- [`dialogue.check`](commands/assets.md#dialoguecheck): Read dialogue files and list every problem, with file, line, column, code, message and fix. _Since 0.57.0._
- [`dialogue.cover`](commands/assets.md#dialoguecover): Which dialogue lines a play session showed and which it never did. _Since 0.57.0._
- [`dialogue.create`](commands/assets.md#dialoguecreate-modifies-state): Create a new dialogue file with a start node (it refuses to overwrite one). _Since 0.57.0._
- [`dialogue.fix_ids`](commands/assets.md#dialoguefix_ids-modifies-state): Write the line ids that a dialogue file does not have yet (`#id:...`). _Since 0.57.0._
- [`dialogue.list`](commands/assets.md#dialoguelist): List the nodes, texts, speakers and variables of a dialogue file. _Since 0.57.0._
- [`dialogue.remove_node`](commands/assets.md#dialogueremove_node-modifies-state): Remove a node (and the comments right above its header) from a dialogue file. _Since 0.57.0._
- [`dialogue.rename_node`](commands/assets.md#dialoguerename_node-modifies-state): Rename a node and every `->`, `visits("...")` and `@start` that names it. _Since 0.57.0._
- [`dialogue.restore`](commands/assets.md#dialoguerestore-modifies-state): Put a dialogue file back to a whole text, or delete it: the undo and redo of the dialogue.* edits. _Since 0.57.0._
- [`dialogue.set_node`](commands/assets.md#dialogueset_node-modifies-state): Replace the text of one node of a dialogue file, keeping the rest of the file byte for byte. _Since 0.57.0._
- [`image.bake`](commands/assets.md#imagebake-modifies-state): Draw a layered image document (*.image.json) into its PNG and return the picture. _Since 0.16.0._
- [`image.clean_edges`](commands/assets.md#imageclean_edges-modifies-state): Remove the light or dark fringe along the edge of a cut-out sprite. _Since 0.47.0._
- [`image.create`](commands/assets.md#imagecreate-modifies-state): Make a new layered image document (*.image.json) with a canvas size, a background and optional first layers, and bake its PNG. _Since 0.16.0._
- [`image.detect_pixel_grid`](commands/assets.md#imagedetect_pixel_grid): Find the pixel grid of art that was scaled up or generated at a high resolution (cell size, offset, confidence), or say there is none. _Since 0.47.0._
- [`image.draw`](commands/assets.md#imagedraw-modifies-state): Draw pixel-exact shapes (lines, rectangles, ellipses, polygons, flood fills) onto an indexed pixel-art layer by palette colour. _Since 0.16.0._
- [`image.edit`](commands/assets.md#imageedit-modifies-state): Change the selected pixels of one layer of an image document: fill, recolor, move, transform (scale, rotate, flip), delete, copy or cut to a new layer. _Since 0.16.0._
- [`image.export`](commands/assets.md#imageexport-modifies-state): Write the flattened picture of a document, or one layer or group of it, to a PNG, optionally scaled or trimmed. _Since 0.16.0._
- [`image.frame.add`](commands/assets.md#imageframeadd-modifies-state): Add frames to an image document (making it an animation), copying a frame or blank, and keep the tags in place. _Since 0.16.0._
- [`image.frame.cel`](commands/assets.md#imageframecel-modifies-state): Make a layer show in one frame what it shows in another, or show nothing there. _Since 0.16.0._
- [`image.frame.move`](commands/assets.md#imageframemove-modifies-state): Move a frame to another place in the animation; tags follow their frames. _Since 0.16.0._
- [`image.frame.remove`](commands/assets.md#imageframeremove-modifies-state): Remove one frame of an animated image document; later frames and tags move down. _Since 0.16.0._
- [`image.frame.set`](commands/assets.md#imageframeset-modifies-state): Set how long frames show, in milliseconds. _Since 0.16.0._
- [`image.frame.sheet`](commands/assets.md#imageframesheet-modifies-state): Choose how many frames the baked sprite sheet has per row. _Since 0.16.0._
- [`image.generate_layer`](commands/assets.md#imagegenerate_layer-modifies-state): Generate a picture with the image provider and add it to an image document as a `provider` layer, optionally masked by a selection. _Since 0.16.0._
- [`image.info`](commands/assets.md#imageinfo): Describe a layered image document: its layers as a tree with index paths, sizes, bake status, the files it reads and its stored selections. _Since 0.16.0._
- [`image.inpaint`](commands/assets.md#imageinpaint-modifies-state): Repaint the selected part of an image document with the image provider and add the result as a masked `provider` layer. _Since 0.16.0._
- [`image.layer.add`](commands/assets.md#imagelayeradd-modifies-state): Add a layer to an image document (at the top, or at an index, or inside a group) and bake the picture. _Since 0.16.0._
- [`image.layer.add_provider`](commands/assets.md#imagelayeradd_provider-modifies-state): Add a PNG an image provider made to an image document as a `provider` layer, with its provenance and an optional mask from a stored selection. _Since 0.16.0._
- [`image.layer.convert`](commands/assets.md#imagelayerconvert-modifies-state): Turn a layer into an indexed pixel-art layer (quantized to the palette, optional dither) or an indexed layer back into a pixels layer. _Since 0.16.0._
- [`image.layer.move`](commands/assets.md#imagelayermove-modifies-state): Move a layer to another position in its list, or into another group (or back to the top level), and bake. _Since 0.16.0._
- [`image.layer.remove`](commands/assets.md#imagelayerremove-modifies-state): Remove a layer (and the children of a group) from an image document and bake. _Since 0.16.0._
- [`image.layer.set`](commands/assets.md#imagelayerset-modifies-state): Change fields of one layer (name, visible, opacity, blend, x, y, clip, masks, adjustments, effects, its kind's fields) and bake. _Since 0.16.0._
- [`image.make_seamless`](commands/assets.md#imagemake_seamless-modifies-state): Make a picture tile: a new PNG of the same size whose opposite edges join, cut from the picture's own pixels and verified with the seam check. _Since 0.74.0._
- [`image.normal.generate`](commands/assets.md#imagenormalgenerate-modifies-state): Make a tangent-space normal map from a layer or the whole picture as a new hidden pixels layer, ready to paint, smooth, flip and export. _Since 0.34.0._
- [`image.paint`](commands/assets.md#imagepaint-modifies-state): Paint round-brush strokes onto a pixels layer of an image document (deterministic stamping), creating the layer's PNG when asked. _Since 0.16.0._
- [`image.palette`](commands/assets.md#imagepalette-modifies-state): Show or change the palette and the colour ramps that indexed pixel-art layers of an image document are locked to. _Since 0.16.0._
- [`image.palette.generate`](commands/assets.md#imagepalettegenerate-modifies-state): Build a palette of colour ramps by parameters (hues, shades per ramp, hue shift, saturation, value), check it and save it as a palette file. _Since 0.51.0._
- [`image.palette.import`](commands/assets.md#imagepaletteimport-modifies-state): Read a palette file (.pal, .gpl, .hex, a picture) or a built-in palette and return its colours; optionally keep it as a .hex file of the project. _Since 0.46.0._
- [`image.palette.list`](commands/assets.md#imagepalettelist): List the built-in colour palettes (1bit, handheld4, pc16, ...) with their colours. _Since 0.46.0._
- [`image.palette.move`](commands/assets.md#imagepalettemove-modifies-state): Move one colour of an image document's palette to another position; the pixels follow it, so the picture does not change. _Since 0.16.0._
- [`image.palette.remove`](commands/assets.md#imagepaletteremove-modifies-state): Remove one colour from an image document's palette; its pixels become another colour or transparent. _Since 0.16.0._
- [`image.pixel`](commands/assets.md#imagepixel-modifies-state): Write exact pixels (a list, runs or a text stamp) onto an indexed pixel-art layer by palette colour; no anti-aliasing. _Since 0.16.0._
- [`image.pixel.cleanup`](commands/assets.md#imagepixelcleanup-modifies-state): Clean an indexed layer: orphan pixels, doubles at line bends and uneven steps on nearly straight lines; reports what changed. _Since 0.16.0._
- [`image.pixel.dither`](commands/assets.md#imagepixeldither-modifies-state): Fill a region of an indexed layer with a dithered blend of palette colours (Bayer or checker), constant or as a gradient along a direction. _Since 0.16.0._
- [`image.pixel.outline`](commands/assets.md#imagepixeloutline-modifies-state): Outline an indexed pixel-art layer by palette colour: inside or outside, 4- or 8-connected, flat, darkest of the ramp, or selective (sel-out). _Since 0.16.0._
- [`image.pixel.rotate`](commands/assets.md#imagepixelrotate-modifies-state): Rotate the pixels of an indexed layer (or a selection) by any angle, RotSprite-style: no new colours, no blur. _Since 0.16.0._
- [`image.pixel.scale`](commands/assets.md#imagepixelscale-modifies-state): Scale the pixels of an indexed layer (or a selection) cleanly: whole factors repeat pixels, reductions take the commonest colour, scale2x/scale3x round corners; no blending. _Since 0.16.0._
- [`image.pixel.shade`](commands/assets.md#imagepixelshade-modifies-state): Shade an indexed pixel-art shape from a light direction: shadow and highlight bands stepping along the colour ramps, optional dithered transition. _Since 0.16.0._
- [`image.remove_background`](commands/assets.md#imageremove_background-modifies-state): Make the flat background of a picture transparent. _Since 0.47.0._
- [`image.resize`](commands/assets.md#imageresize-modifies-state): Change the canvas size of an image document, moving or cropping every layer, frame and cel by an anchor, and bake. _Since 0.23.0._
- [`image.save`](commands/assets.md#imagesave-modifies-state): Check an image document, write it to a *.image.json file and bake its PNG; nothing is written when the document has a problem. _Since 0.16.0._
- [`image.select`](commands/assets.md#imageselect-modifies-state): Select part of an image document's canvas (by colour, alpha, rectangle, ellipse, polygon or a layer's shape) and store it by name for image.edit and image.paint. _Since 0.16.0._
- [`image.sheet_fix`](commands/assets.md#imagesheet_fix-modifies-state): Fix a rough sprite sheet: feet on one baseline with no jitter, one uniform cell, retimed, wrong-facing frames flipped. _Since 0.47.0._
- [`image.sheet_from_video`](commands/assets.md#imagesheet_from_video-modifies-state): Turn an imported video into a looping sprite sheet: sample frames, key the background, pick the loop. _Since 0.47.0._
- [`image.synthesize`](commands/assets.md#imagesynthesize-modifies-state): Make a larger texture that looks like a small example, without visible repetition, optionally tileable. _Since 0.74.0._
- [`image.tag.remove`](commands/assets.md#imagetagremove-modifies-state): Remove a tag (and so its clip) from an image document. _Since 0.16.0._
- [`image.tag.set`](commands/assets.md#imagetagset-modifies-state): Name a run of frames (a tag); the bake makes a SpriteAnimator clip of it. _Since 0.16.0._
- [`image.tile.check`](commands/assets.md#imagetilecheck): Check that a picture (or each tile of a sheet) repeats without a visible seam, with a preview of 3 x 3 copies. _Since 0.16.0._
- [`image.tile.set`](commands/assets.md#imagetileset-modifies-state): Turn tile mode (wrap-around editing) on or off for an image document. _Since 0.16.0._
- [`image.tileset.build`](commands/assets.md#imagetilesetbuild-modifies-state): Make an autotile tileset (16 or 47 tiles) from a few parts (inside, edge, corner), bake the sheet and write the Tilemap rules. _Since 0.16.0._
- [`image.tileset.check`](commands/assets.md#imagetilesetcheck): Check an autotile tileset: every part is one tile big, and every pair of tiles that can touch in a map fits. _Since 0.16.0._
- [`image.tileset.extract`](commands/assets.md#imagetilesetextract-modifies-state): Split a mock-up or level picture into its unique tiles and the tilemap that rebuilds it. _Since 0.51.0._
- [`image.tileset.info`](commands/assets.md#imagetilesetinfo): Explain the parts of an autotile tileset and list its tiles (slot, neighbours, position in the sheet). _Since 0.16.0._
- [`image.tileset.rules`](commands/assets.md#imagetilesetrules-modifies-state): Write the Tilemap autotile rules file of a tileset layer (the recipe command that keeps it current). _Since 0.16.0._
- [`image.to_material`](commands/assets.md#imageto_material-modifies-state): Turn a picture of a surface into a tileable material: albedo, height, normal, roughness and occlusion maps and the .material.json that uses them. _Since 0.74.0._
- [`image.to_pixel_art`](commands/assets.md#imageto_pixel_art-modifies-state): Turn a painted, generated or imported picture (a layer or a PNG) into palette-exact pixel art: area-aware downscale, quantize, clean up, into an indexed layer. _Since 0.16.0._
- [`kit.check`](commands/assets.md#kitcheck): Check a character kit (*.kit.json): the file, the pictures of every item and that every item has the grid and the clips of the kit. _Since 0.63.0._
- [`kit.compose`](commands/assets.md#kitcompose-modifies-state): Dress a character kit: bake the chosen items into one sprite sheet, or into a prefab (with its pictures next to it). _Since 0.63.0._
- [`kit.random`](commands/assets.md#kitrandom): Make a random but valid appearance of a character kit from a seed: the same seed gives the same character. _Since 0.63.0._
- [`kit.restore`](commands/assets.md#kitrestore-modifies-state): Put back the pictures, the prefab and the assets.json entries that kit.compose replaced (its undo), or delete the new ones. _Since 0.63.0._
- [`level.bake`](commands/assets.md#levelbake-modifies-state): Bake a level document (*.level.json) into one .glb per column with lightmap UVs, plus a manifest. _Since 0.73.0._
- [`level.to_model`](commands/assets.md#levelto_model-modifies-state): Turn a greybox level (or one group of it) into an editable *.model.json with a bevel and a wear pass, and bake it. _Since 0.73.0._
- [`lightmap.bake`](commands/assets.md#lightmapbake-modifies-state): Bake the scene's baked and mixed lights and its sky into lightmaps, wait for it, and write the pages and the manifest. _Since 0.33.0._
- [`lightmap.bake_cancel`](commands/assets.md#lightmapbake_cancel-modifies-state): Stop a running bake job; no file is changed unless it was already writing them. _Since 0.33.0._
- [`lightmap.bake_plan_start`](commands/assets.md#lightmapbake_plan_start-modifies-state): Internal: start a bake job from a plan another process made (the helper process of a GPU bake). _Since 0.39.0._
- [`lightmap.bake_start`](commands/assets.md#lightmapbake_start-modifies-state): Start a lightmap bake in the background and get a job id; poll lightmap.bake_status, stop it with lightmap.bake_cancel. _Since 0.33.0._
- [`lightmap.bake_status`](commands/assets.md#lightmapbake_status-modifies-state): The state of a bake job: running with a phase and progress, or done with its result, failed or cancelled. _Since 0.33.0._
- [`model.bake`](commands/assets.md#modelbake-modifies-state): Build model documents into .glb files next to them (only the missing or stale ones unless forced), with their recipe in assets.json. _Since 0.16.0._
- [`model.bake_cache`](commands/assets.md#modelbake_cache-modifies-state): Record an animated entity (skinned, morphed, spring bones, moving or procedural meshes) into a .fageo geometry cache. _Since 0.77.0._
- [`model.bake_impostor`](commands/assets.md#modelbake_impostor-modifies-state): Bake an impostor atlas of a model: pictures from many directions that a camera-facing quad shows far away. _Since 0.35.0._
- [`model.bake_maps`](commands/assets.md#modelbake_maps-modifies-state): Bake a model's ambient occlusion, curvature, thickness, position and normal maps in its UV atlas and measure them (nothing is written): what texturing masks are built from. Returns the maps as pictures. _Since 0.16.0._
- [`model.check`](commands/assets.md#modelcheck): Measure a model document's mesh for faults an artist finds by eye: scale, origin, flipped or inconsistent triangles, open and non-manifold edges, degenerate triangles, platform budgets. Each finding says where, what and how to fix. _Since 0.16.0._
- [`model.compare_reference`](commands/assets.md#modelcompare_reference-modifies-state): Measure how a model document's silhouette matches a reference picture seen from the same side: overlap, outline distance, and both per band of the height, with a picture of where they differ. _Since 0.50.0._
- [`model.create`](commands/assets.md#modelcreate-modifies-state): Write a new model document (a tree of primitives, modifiers, groups and transforms) and bake it to a .glb. _Since 0.16.0._
- [`model.decal`](commands/assets.md#modeldecal-modifies-state): Add, replace, remove or clear the decals of a model document: pictures (logos, stains, markings) projected on its surface and baked into the texture. _Since 0.16.0._
- [`model.edit`](commands/assets.md#modeledit-modifies-state): Add, change, remove or move one node of a model document by its id (or JSON pointer), or change its materials, output or note; then bake it. _Since 0.16.0._
- [`model.face`](commands/assets.md#modelface-modifies-state): Set where a model's eyes, mouth, jaw, brows and nose are (the `face` section of its document): detect them from the parts or the head's front, set or remove them by hand. _Since 0.69.0._
- [`model.from_outline`](commands/assets.md#modelfrom_outline-modifies-state): Make a solid from a drawn outline (points, or the shape of a picture): write a model document with an `outline` node and bake it. _Since 0.74.0._
- [`model.game_ready`](commands/assets.md#modelgame_ready-modifies-state): Make a model document game-ready: origin, merged submeshes, LODs, a collider and a triangle budget report per platform; the settings live in the document. _Since 0.16.0._
- [`model.generate_lods`](commands/assets.md#modelgenerate_lods-modifies-state): Generate a chain of simplified LOD meshes of a model and wire it for screen-size LOD. _Since 0.35.0._
- [`model.hair_cards`](commands/assets.md#modelhair_cards-modifies-state): Grow hair cards on a model document: the hair_cards node, a strand texture, a hair material (alpha clip, double sided), a bake, and with a rig the chain of bones that makes them swing. Returns counts and a picture. _Since 0.48.0._
- [`model.import_clean`](commands/assets.md#modelimport_clean-modifies-state): Clean a generated or imported mesh (.glb, .gltf, .obj) into a game-ready model document: weld, drop floating bits, recentre, scale to a reference, decimate to a platform budget, optionally remesh, unwrap, and bake. _Since 0.16.0._
- [`model.info`](commands/assets.md#modelinfo): Check a model document and measure what it builds; with no arguments, list the operations (primitives, modifiers, group) and their fields. _Since 0.16.0._
- [`model.morph.add`](commands/assets.md#modelmorphadd-modifies-state): Add a morph target (blend shape) to a model document: a named shape with the model's own topology, from other knob values, another document, a glTF file or operations; the .glb carries it. _Since 0.69.0._
- [`model.morph.face`](commands/assets.md#modelmorphface-modifies-state): Make the face morph targets of a model (blinks, brows, jaw, smile, mouth, look and the 14 visemes) from its face landmarks, ready for LipSync and Face. _Since 0.69.0._
- [`model.morph.list`](commands/assets.md#modelmorphlist): List a model document's morph targets: names, sources, vertices moved, default weights and the preset budgets. _Since 0.69.0._
- [`model.morph.remove`](commands/assets.md#modelmorphremove-modifies-state): Remove morph targets from a model document by name; an existing .glb is baked again. _Since 0.69.0._
- [`model.paint.info`](commands/assets.md#modelpaintinfo): What is painted on a model: its layers, the channels with their image documents and pictures. _Since 0.74.0._
- [`model.paint.layer`](commands/assets.md#modelpaintlayer-modifies-state): The painted layers of a model: add, remove, reorder, set opacity or blend mode, or fill (all of it, some parts or some faces) with a colour, roughness, metal, height or emission. Bakes the .glb. _Since 0.74.0._
- [`model.paint.stroke`](commands/assets.md#modelpaintstroke-modifies-state): Paint a stroke on a model: 3D points in model space and a radius in metres paint the surface they pass over (colour, roughness, metal, height, emission) across uv seams, with mirror and stencil; bakes the .glb. _Since 0.74.0._
- [`model.palette`](commands/assets.md#modelpalette-modifies-state): Colour a model with a palette without a texture: the `vertexColors` section (style palette or your own colours, one colour or a gradient per part, flat low-poly faces); returns the palette swatches. _Since 0.16.0._
- [`model.preview`](commands/assets.md#modelpreview-modifies-state): Draw a model document from 4 to 8 sides (a turntable sheet, shaded and/or wireframe) beside a 1.8 m reference figure, with its triangle count and size; returns the PNG. _Since 0.16.0._
- [`model.retopo`](commands/assets.md#modelretopo-modifies-state): Remake a dense mesh (.glb or model document) as a light quad mesh with uvs, and bake the original's detail and colour onto it. _Since 0.74.0._
- [`model.select`](commands/assets.md#modelselect): Try a selection of faces or edges chosen by meaning (normal direction, part, region, top/bottom, border, sharp, seam) on the mesh a node receives, and report what it matched. _Since 0.16.0._
- [`model.texture`](commands/assets.md#modeltexture-modifies-state): Texture a model document: materials with tiling textures projected triplanar into the UV atlas, vertex colours, baked ambient occlusion and wear (worn edges, dirt in cavities) built from baked curvature and thickness, and decals; the result is a layered image document you can paint on. Returns the texture picture. _Since 0.16.0._
- [`model.uv`](commands/assets.md#modeluv-modifies-state): Give a model document UVs (automatic unwrap, seams hidden where nobody looks, or box, cylinder, sphere and planar projections per part, packed into one texture at the style's texel density) and measure them; returns the UV layout picture. _Since 0.16.0._
- [`model.variants`](commands/assets.md#modelvariants-modifies-state): Draw `count` variants of a model kit from a seed: each is its own small model document with the knob values set, plus a preview picture. _Since 0.47.0._
- [`music.arpeggio`](commands/assets.md#musicarpeggio-modifies-state): Make an arpeggio over a chord progression as note text, and optionally put it in a song. _Since 0.16.0._
- [`music.bassline`](commands/assets.md#musicbassline-modifies-state): Make a bassline over a chord progression as note text, and optionally put it in a song. _Since 0.16.0._
- [`music.check`](commands/assets.md#musiccheck-modifies-state): Find what is wrong in a song before listening: notes outside the key or the instrument's range, clashes, mud, silent tracks, loudness. _Since 0.16.0._
- [`music.chord`](commands/assets.md#musicchord): Spell a chord by name, or a chord progression in a key: notes, MIDI numbers and the note text to paste. _Since 0.16.0._
- [`music.create`](commands/assets.md#musiccreate-modifies-state): Write a new song document: pad, bass, drums and an arpeggio over a chord progression, with intro, loop and outro. _Since 0.16.0._
- [`music.drums`](commands/assets.md#musicdrums-modifies-state): Make a drum pattern in a style (rock, funk, waltz, ...), and optionally put it in a song. _Since 0.16.0._
- [`music.edit`](commands/assets.md#musicedit-modifies-state): Change a song document: tempo, tracks, patterns, sections, the arrangement, mutes and automation, checked before anything is written. _Since 0.16.0._
- [`music.export_midi`](commands/assets.md#musicexport_midi-modifies-state): Write a song as a format-1 Standard MIDI File that a DAW or notation program opens. _Since 0.16.0._
- [`music.import_midi`](commands/assets.md#musicimport_midi-modifies-state): Turn a Standard MIDI File (.mid) into a song document: tracks, patterns, sections from markers, drums as grids. _Since 0.16.0._
- [`music.info`](commands/assets.md#musicinfo-modifies-state): Check a song document and say what it holds: structure, bars, seconds, a summary per section, and a piano-roll picture. _Since 0.16.0._
- [`music.instrument`](commands/assets.md#musicinstrument-modifies-state): List the built-in song instruments (by family), the drum kits and lanes, sfx presets and project SoundFonts, show the patch behind an instrument, or list a SoundFont's presets. _Since 0.16.0._
- [`music.mix`](commands/assets.md#musicmix-modifies-state): Render a song in memory and report the mix: each track's level, the buses and what the master's loudness normalization and limiter did. _Since 0.16.0._
- [`music.notes`](commands/assets.md#musicnotes): List the notes of one pitched pattern of a song (pitch, tick, duration, velocity), or the hits of a drum pattern, as a piano roll sees them. _Since 0.16.0._
- [`music.preview`](commands/assets.md#musicpreview-modifies-state): Render a song to a stereo WAV or OGG next to it (offline, deterministic) and see its spectrogram. _Since 0.16.0._
- [`music.render`](commands/assets.md#musicrender-modifies-state): Render a whole song (intro, loop, outro) to a game-ready WAV or OGG with sample-exact loop points, and optionally one stem per layer. _Since 0.16.0._
- [`music.scale`](commands/assets.md#musicscale): Say which notes a scale or mode has and the chords built on its degrees (with Roman numerals). _Since 0.16.0._
- [`probe.bake`](commands/assets.md#probebake-modifies-state): Capture a ReflectionProbe once and write its baked page and manifest into the project. _Since 0.33.0._
- [`probes.preview`](commands/assets.md#probespreview): Where the ProbeVolumes of the scene would put their probes, without baking. _Since 0.86.0._
- [`rig.add_chain`](commands/assets.md#rigadd_chain-modifies-state): Add a chain of swinging bones (hair, a cape, a skirt, ears) along a model part of a rig document, fit and bake again. _Since 0.48.0._
- [`rig.add_socket`](commands/assets.md#rigadd_socket-modifies-state): Add a named place on a skinned model (a grip on a hand, a slot on the back) for things to hang from with a BoneAttachment. _Since 0.78.0._
- [`rig.bake`](commands/assets.md#rigbake-modifies-state): Fit rig documents to their models and write the skinned .glb files next to them (only the missing or stale ones unless forced), with their recipe in assets.json. _Since 0.16.0._
- [`rig.create`](commands/assets.md#rigcreate-modifies-state): Write a rig document for a model: a skeleton template (humanoid, quadruped, bird, tail, chain, generic) fitted to the model by its parts and landmarks, and bake it to a skinned .glb. _Since 0.16.0._
- [`rig.fit`](commands/assets.md#rigfit-modifies-state): Change what a rig document tells the fit (parts, landmarks, options, symmetry, strict), fit the template to the model again and show what it matched; then bake. _Since 0.16.0._
- [`rig.info`](commands/assets.md#riginfo): Check a rig document and fit it to its model without writing anything: every issue with its fix, the bones, where each joint came from and what the fit noticed. Of a .glb/.gltf: the sockets, bones and roles a BoneAttachment may name. _Since 0.16.0._
- [`rig.remove_chain`](commands/assets.md#rigremove_chain-modifies-state): Remove a chain that rig.add_chain added to a rig document, fit and bake again. _Since 0.48.0._
- [`rig.remove_socket`](commands/assets.md#rigremove_socket-modifies-state): Remove a socket that rig.add_socket added to a rig document or to a model's import settings. _Since 0.78.0._
- [`rig.templates`](commands/assets.md#rigtemplates): List the skeleton templates (humanoid, quadruped, bird, tail, chain, generic) with their options and the words in part names they recognise; with `name`, the bones of one. _Since 0.16.0._
- [`rig2d.create`](commands/assets.md#rig2dcreate-modifies-state): Build a 2D rig prefab from named parts (a PSD or layered image document, or a list of part PNGs): a Bone2D tree from a template, joints where the parts overlap, skinned parts, IK2D feet and spring chains. _Since 0.62.0._
- [`rig2d.restore`](commands/assets.md#rig2drestore-modifies-state): Put a prefab back to the document it had (the undo of rig2d.create), or delete it. _Since 0.62.0._
- [`rig2d.split`](commands/assets.md#rig2dsplit-modifies-state): Cut one flat picture of a character into parts at the joints you mark, extend each part under its child so a bent joint shows no hole, and build the rig from them. _Since 0.62.0._
- [`rig2d.templates`](commands/assets.md#rig2dtemplates): List the 2D rig templates (humanoid_side, humanoid_front, quadruped, bird, chain); with `template`, the bones, the words in a part name that mean each one, the angle limits and the IK chains. _Since 0.62.0._
- [`rock.cliff`](commands/assets.md#rockcliff-modifies-state): Make a cliff (a wall of layered rock) along a Spline of a scene or the edge of a terrain: write and bake the model, place the entity. _Since 0.67.0._
- [`rock.create_set`](commands/assets.md#rockcreate_set-modifies-state): Make a set of rocks (boulders, stones, gravel) as model documents with strata, bake them with a LOD1 and return the `meshes` list of a ScatterRule. _Since 0.67.0._
- [`sfx.bake`](commands/assets.md#sfxbake-modifies-state): Render every sound patch of the project whose WAV is missing or out of date. _Since 0.16.0._
- [`sfx.edit`](commands/assets.md#sfxedit-modifies-state): Change one field of a sound patch by JSON pointer (set, remove, add to an array, move inside an array); the result must still be a valid patch. _Since 0.16.0._
- [`sfx.family`](commands/assets.md#sfxfamily-modifies-state): Make a consistent set of interface sounds (click, hover, confirm, cancel, error, open, close, notify) from one base patch. _Since 0.16.0._
- [`sfx.info`](commands/assets.md#sfxinfo): Check a sound patch and say what it holds and how loud it renders, without writing anything. _Since 0.16.0._
- [`sfx.preset`](commands/assets.md#sfxpreset-modifies-state): List the sound presets, return one as an editable patch, or write it to a *.sfx.json file. _Since 0.16.0._
- [`sfx.render`](commands/assets.md#sfxrender-modifies-state): Render a sound patch (*.sfx.json) to a WAV or OGG next to it and see its spectrogram: the engine's own synthesizer, offline and deterministic. _Since 0.16.0._
- [`sfx.tweak`](commands/assets.md#sfxtweak-modifies-state): Turn a patch's macros by meaning (brighter, longer tail, heavier) and write the change back to the patch. _Since 0.16.0._
- [`skin3d.add`](commands/assets.md#skin3dadd-modifies-state): Add weight to a bone (or take it away with a negative amount) on the vertices of a part or a selection. _Since 0.16.0._
- [`skin3d.auto`](commands/assets.md#skin3dauto-modifies-state): Choose how the weights are computed (auto, heat, voxel, rigid), for the whole rig or one part, and their settings; recompute and bake. _Since 0.16.0._
- [`skin3d.clear`](commands/assets.md#skin3dclear-modifies-state): Remove one edit (by index) or all the edits from a rig document's skin, recompute and bake. _Since 0.16.0._
- [`skin3d.info`](commands/assets.md#skin3dinfo): Show a rig document's skin: the method, its settings and edits, the bones with the parts they follow, and the quality of the weights it gives. _Since 0.16.0._
- [`skin3d.limit`](commands/assets.md#skin3dlimit-modifies-state): Keep at most N influences per vertex (1 to 8) on a part or a selection, strongest first, and normalise. _Since 0.16.0._
- [`skin3d.mirror`](commands/assets.md#skin3dmirror-modifies-state): Copy the weights of one side of the character to the other (_l to _r or the other way), pairing each vertex with its mirror image. _Since 0.16.0._
- [`skin3d.normalize`](commands/assets.md#skin3dnormalize-modifies-state): Drop negligible influences and make each vertex's weights sum to 1, on a part or a selection. _Since 0.16.0._
- [`skin3d.preview`](commands/assets.md#skin3dpreview-modifies-state): Draw the skin weights of a rig: a heat map of one bone or one colour per bone, and optionally the model bent at a bone to see how the skin deforms; returns the PNG. _Since 0.16.0._
- [`skin3d.set`](commands/assets.md#skin3dset-modifies-state): Give a bone an exact weight on the vertices of a part or a selection; the other bones share the rest. _Since 0.16.0._
- [`skin3d.smooth`](commands/assets.md#skin3dsmooth-modifies-state): Smooth the weights over the surface on the vertices of a part or a selection, to soften a crease at a joint. _Since 0.16.0._
- [`spline.bake_mesh`](commands/assets.md#splinebake_mesh-modifies-state): Bake the SplineMesh of an entity of a scene file into a model document and a .glb (with LODs), and optionally make the entity draw it. _Since 0.65.0._
- [`sprite.generate`](commands/assets.md#spritegenerate-modifies-state): Draw a procedural pixel-art sprite (creature, fish, ship, plant, face or creature_parts) from a seed, or 2..16 variants on a review sheet to choose from; creature_parts writes a folder with one picture per bone of a 2D rig template. _Since 0.63.0._
- [`sprite.generators`](commands/assets.md#spritegenerators): List the procedural sprite generators (creature, fish, ship, plant, face, creature_parts) with the parameters of each: type, range, default and what it does. _Since 0.63.0._
- [`sprite.restore`](commands/assets.md#spriterestore-modifies-state): Put a picture back as sprite.generate found it: the previous file, or no file. This is sprite.generate's undo. _Since 0.63.0._
- [`style.add_reference`](commands/assets.md#styleadd_reference-modifies-state): Add a reference picture or video to the house style (assets.json style.references), with the dimensions it rules and a note; an entry with the same path is updated. _Since 0.50.0._
- [`style.ignore`](commands/assets.md#styleignore-modifies-state): Skip style rules for a file, folder or glob (all rules, or only the rules you name); recorded in assets.json style.ignore. _Since 0.23.0._
- [`style.reference_brief`](commands/assets.md#stylereference_brief-modifies-state): Measure a style reference (a picture or an .mpg video) into a contact sheet and a short brief the artist and the critic read: palette, value range and, for a video, its cut rhythm. _Since 0.50.0._
- [`style.set_role`](commands/assets.md#styleset_role-modifies-state): Give every asset that matches a path or glob a role (ui, icon, effect); the style rules that do not apply to the role are turned off for them. _Since 0.23.0._
- [`tree.create`](commands/assets.md#treecreate-modifies-state): Make a tree, bush, palm, dead tree or grass tuft: a model document with a `tree` node, knobs, bark and leaf textures, LOD and trunk collider, baked to a .glb. _Since 0.67.0._
- [`vector.add`](commands/assets.md#vectoradd-modifies-state): Add a path, rectangle, ellipse or line to an SVG. _Since 0.16.0._
- [`vector.align`](commands/assets.md#vectoralign-modifies-state): Align SVG elements to each other, the canvas or a key element. _Since 0.16.0._
- [`vector.assign_ids`](commands/assets.md#vectorassign_ids-modifies-state): Give every drawn element without an id one. _Since 0.16.0._
- [`vector.blob`](commands/assets.md#vectorblob-modifies-state): Add a smooth organic shape or curve through or around a few points. _Since 0.16.0._
- [`vector.boolean`](commands/assets.md#vectorboolean-modifies-state): Union, subtract, intersect or exclude SVG shapes into one path. _Since 0.16.0._
- [`vector.delete`](commands/assets.md#vectordelete-modifies-state): Delete SVG elements. _Since 0.16.0._
- [`vector.distribute`](commands/assets.md#vectordistribute-modifies-state): Space SVG elements evenly along an axis. _Since 0.16.0._
- [`vector.duplicate`](commands/assets.md#vectorduplicate-modifies-state): Copy SVG elements right after the originals. _Since 0.16.0._
- [`vector.group`](commands/assets.md#vectorgroup-modifies-state): Wrap SVG elements in a new group. _Since 0.16.0._
- [`vector.info`](commands/assets.md#vectorinfo): List the shapes and groups of an SVG with ids, bounds and node counts. _Since 0.16.0._
- [`vector.mirror`](commands/assets.md#vectormirror-modifies-state): Mirror shapes across a vertical or horizontal axis and weld the halves, or add the mirrored copy. _Since 0.16.0._
- [`vector.nodes`](commands/assets.md#vectornodes-modifies-state): Edit the nodes of a path: move anchors and handles, insert, delete, convert, break, join, close, append. _Since 0.16.0._
- [`vector.offset`](commands/assets.md#vectoroffset-modifies-state): Grow or shrink SVG shapes by a distance (offset path, inset). _Since 0.16.0._
- [`vector.reorder`](commands/assets.md#vectorreorder-modifies-state): Change the drawing order of SVG elements or move them into another group. _Since 0.16.0._
- [`vector.repeat`](commands/assets.md#vectorrepeat-modifies-state): Repeat an SVG element in a grid or around a circle. _Since 0.16.0._
- [`vector.set`](commands/assets.md#vectorset-modifies-state): Set the style, visibility, lock, id or attributes of SVG elements. _Since 0.16.0._
- [`vector.set_path`](commands/assets.md#vectorset_path-modifies-state): Replace the path data of a shape. _Since 0.16.0._
- [`vector.shade`](commands/assets.md#vectorshade-modifies-state): Add a shadow band and a highlight band to shapes from the light direction. _Since 0.16.0._
- [`vector.shape`](commands/assets.md#vectorshape-modifies-state): Add a star, gear, rounded polygon, arrow, speech bubble or ribbon to an SVG. _Since 0.16.0._
- [`vector.simplify`](commands/assets.md#vectorsimplify-modifies-state): Reduce the nodes of SVG paths within a tolerance. _Since 0.16.0._
- [`vector.smooth`](commands/assets.md#vectorsmooth-modifies-state): Round the corners of SVG paths into smooth Bezier curves. _Since 0.16.0._
- [`vector.stroke_to_path`](commands/assets.md#vectorstroke_to_path-modifies-state): Turn the stroke of SVG shapes into a filled outline path. _Since 0.16.0._
- [`vector.style`](commands/assets.md#vectorstyle-modifies-state): Apply the project's style guide to an SVG: outline and palette. _Since 0.16.0._
- [`vector.text_to_path`](commands/assets.md#vectortext_to_path-modifies-state): Turn text into path outlines with the engine's fonts, so it needs no font. _Since 0.16.0._
- [`vector.to_rig`](commands/assets.md#vectorto_rig-modifies-state): Turn an SVG whose named groups are the parts of a character into part pictures, joints and a Bone2D prefab that animates in parts. _Since 0.16.0._
- [`vector.trace`](commands/assets.md#vectortrace-modifies-state): Trace a picture into an SVG: one filled group per colour, curves fitted to the outlines. _Since 0.47.0._
- [`vector.transform`](commands/assets.md#vectortransform-modifies-state): Move, scale, rotate or flip SVG elements in the drawing space. _Since 0.16.0._
- [`vector.ungroup`](commands/assets.md#vectorungroup-modifies-state): Dissolve SVG groups, keeping what is in them where it was. _Since 0.16.0._
- [`vfx.create`](commands/assets.md#vfxcreate-modifies-state): Write a new effect document (*.vfx.json) with one burst emitter, as a starting point to edit. _Since 0.17.0._
- [`vfx.edit`](commands/assets.md#vfxedit-modifies-state): Change one field of an effect document by JSON pointer (set, remove, add to an array, move inside an array); the result must still be a valid effect. _Since 0.17.0._
- [`voxel.bake`](commands/assets.md#voxelbake-modifies-state): Build a voxel document (*.voxel.json) into a .glb model with a palette picture, LOD files and a collider hint. _Since 0.72.0._

### [audio](commands/audio.md)

- [`audio.beats`](commands/audio.md#audiobeats): Find the beats and bars of a song or any music file, in seconds, to cut or animate on the beat. _Since 0.52.0._
- [`audio.bus`](commands/audio.md#audiobus-modifies-state): Set a bus's volume and effects (low-pass, reverb, ducking), or read its state. _Since 0.3.0._
- [`audio.log`](commands/audio.md#audiolog): List the sounds played so far (clip path, frame, volume, bus, source entity), oldest first.
- [`audio.music`](commands/audio.md#audiomusic-modifies-state): Drive a MusicPlayer: play, stop, setIntensity, goToSection, playStinger or crossfadeTo. _Since 0.16.0._
- [`audio.music_state`](commands/audio.md#audiomusic_state): What the MusicPlayer components are doing: song, section, bar, beat, layers and pending changes. _Since 0.16.0._
- [`audio.snapshot`](commands/audio.md#audiosnapshot-modifies-state): Apply a named mixer snapshot from factoria.json, or list the snapshots. _Since 0.3.0._
- [`audio.visemes`](commands/audio.md#audiovisemes-modifies-state): Make the mouth-shape track (*.visemes.json) of a voice clip, for a LipSync to play. _Since 0.69.0._

### [crypto](commands/crypto.md)

- [`crypto.keygen`](commands/crypto.md#cryptokeygen-modifies-state): Make an Ed25519 signing key pair: the private key goes to an owner-only file, the public key is returned. _Since 0.40.0._
- [`crypto.sign_file`](commands/crypto.md#cryptosign_file-modifies-state): Sign a file with an Ed25519 private key; writes the detached signature file <file>.sig. _Since 0.40.0._
- [`crypto.verify_file`](commands/crypto.md#cryptoverify_file): Check a file against its detached signature file and a public key. _Since 0.40.0._

### [data](commands/data.md)

- [`data.add`](commands/data.md#dataadd-modifies-state): Add one or more rows to a table. _Since 0.57.0._
- [`data.add_column`](commands/data.md#dataadd_column-modifies-state): Add a column to a table; the rows that exist take its default. _Since 0.57.0._
- [`data.check`](commands/data.md#datacheck): Read the tables and list every problem, with file, JSON pointer, row, column, code, message and fix. _Since 0.57.0._
- [`data.create`](commands/data.md#datacreate-modifies-state): Make a data table file (*.table.json) with its columns and, optionally, its rows. _Since 0.57.0._
- [`data.export_csv`](commands/data.md#dataexport_csv-modifies-state): Write a table as a CSV file a spreadsheet opens. _Since 0.57.0._
- [`data.import_csv`](commands/data.md#dataimport_csv-modifies-state): Fill a table from a CSV file (a spreadsheet export), replacing or merging its rows. _Since 0.57.0._
- [`data.move_column`](commands/data.md#datamove_column-modifies-state): Change the order of the columns. _Since 0.57.0._
- [`data.remove`](commands/data.md#dataremove-modifies-state): Remove rows from a table; refused while other tables refer to them, unless forced. _Since 0.57.0._
- [`data.remove_column`](commands/data.md#dataremove_column-modifies-state): Remove a column and its cells; refused while a computed column reads it, unless forced. _Since 0.57.0._
- [`data.rename_column`](commands/data.md#datarename_column-modifies-state): Rename a column and everything that reads it: rows, expressions and translations. _Since 0.57.0._
- [`data.rename_row`](commands/data.md#datarename_row-modifies-state): Change a row's id and every reference to it in the project's tables. _Since 0.57.0._
- [`data.restore`](commands/data.md#datarestore-modifies-state): Put table and CSV files back to whole texts, or delete them: the undo and redo of the data.* edits. _Since 0.57.0._
- [`data.set`](commands/data.md#dataset-modifies-state): Set cells of a table: one cell, or a batch of them. _Since 0.57.0._
- [`data.set_column`](commands/data.md#dataset_column-modifies-state): Change a column's settings: type, range, enum values, default, doc, unique, localized... _Since 0.57.0._

### [docs](commands/docs.md)

- [`docs.commands`](commands/docs.md#docscommands): Reference of the available commands (tools) with arguments: a list of names, or one command in full.
- [`docs.components`](commands/docs.md#docscomponents): Reference of components and fields (types, defaults, docs): a list of names, or one component in full.
- [`docs.list`](commands/docs.md#docslist): List the engine documentation available offline.
- [`docs.read`](commands/docs.md#docsread): Read a documentation page (Markdown), a section or a line range; long pages come in parts.
- [`docs.search`](commands/docs.md#docssearch): Search the documentation by keywords.
- [`docs.write_reference`](commands/docs.md#docswrite_reference-modifies-state): Write the browsable API reference pages (docs/reference/) and docs/COMPONENTS.md. _Since 0.2.0._

### [engine](commands/engine.md)

- [`engine.info`](commands/engine.md#engineinfo): Show engine version, platform, graphics backend and loop state.
- [`engine.update_status`](commands/engine.md#engineupdate_status): Tell whether FactorIA was updated on disk while this process runs, and so whether a restart is due. _Since 0.4.0._

### [feedback](commands/feedback.md)

- [`feedback.archive`](commands/feedback.md#feedbackarchive-modifies-state): Move the closed feedback entries (fixed-in-engine, wont-fix, duplicate, rejected) to the archive file. _Since 0.4.0._
- [`feedback.check`](commands/feedback.md#feedbackcheck): Check, before filing, whether the engine already has what a feedback report says is missing. _Since 0.16.1._
- [`feedback.check_fixed`](commands/feedback.md#feedbackcheck_fixed-modifies-state): Close the open feedback entries whose gap this engine version fixed. _Since 0.10.0._
- [`feedback.delete`](commands/feedback.md#feedbackdelete-modifies-state): Delete a closed feedback entry (rejected, wont-fix, duplicate, fixed) from the file and its archive. _Since 0.16.1._
- [`feedback.list`](commands/feedback.md#feedbacklist): List the engine-feedback entries recorded for this project.
- [`feedback.report`](commands/feedback.md#feedbackreport-modifies-state): Record an engine gap (missing feature, bug, confusing doc) and the workaround you used.
- [`feedback.share`](commands/feedback.md#feedbackshare-modifies-state): Send the queued feedback to the engine developer now (only what the user's mode allows). _Since 0.10.0._
- [`feedback.share_preview`](commands/feedback.md#feedbackshare_preview): Show exactly what sharing would send for the entries that have a `share`, and what the sanitizer removed. _Since 0.10.0._
- [`feedback.share_status`](commands/feedback.md#feedbackshare_status): Sharing with the engine developer: the mode, the server, whether the user signed in, and the outbox. _Since 0.10.0._
- [`feedback.update`](commands/feedback.md#feedbackupdate-modifies-state): Change the status of a feedback entry (with a reason when it is rejected) or link it to an engine issue.
- [`feedback.verdicts`](commands/feedback.md#feedbackverdicts-modifies-state): Ask the feedback server what the engine developers decided about the reports this installation sent. _Since 0.16.1._

### [feel](commands/feel.md)

- [`feel.cancel`](commands/feel.md#feelcancel-modifies-state): Ends the game feel effects of an entity at once (flash, squash, shake, knockback, and the screen effects of a camera), or of everything. _Since 0.17.0._
- [`feel.fade`](commands/feel.md#feelfade-modifies-state): Fades the screen to a colour (default black) and holds it, or from that colour back to the picture. _Since 0.31.0._
- [`feel.flash`](commands/feel.md#feelflash-modifies-state): Draws an entity in one colour for a moment (a hit flash): sprites, shapes and 3D meshes, fading or square. _Since 0.17.0._
- [`feel.floatingText`](commands/feel.md#feelfloatingtext-modifies-state): Shows a floating label (damage number, pickup, "+50 gold") that moves for a moment: preset rise, arc or critical. _Since 0.60.0._
- [`feel.heatHaze`](commands/feel.md#feelheathaze-modifies-state): Heat haze: a rippling distortion over a region of the screen for a while. _Since 0.31.0._
- [`feel.hitStop`](commands/feel.md#feelhitstop-modifies-state): Hit-stop: freezes or slows gameplay for a moment of real time; UI, audio and the stop's own timer keep going. _Since 0.17.0._
- [`feel.knockback`](commands/feel.md#feelknockback-modifies-state): Pushes an entity away and holds `isKnockedBack` for a moment: an impulse on its physics body, else a decaying velocity. _Since 0.17.0._
- [`feel.radialBlur`](commands/feel.md#feelradialblur-modifies-state): A radial blur pulse: the picture streaks away from a point and settles, for a speed or impact burst. _Since 0.31.0._
- [`feel.screenFlash`](commands/feel.md#feelscreenflash-modifies-state): Flashes the whole screen in one colour for a moment (a damage or pickup flash), drawn over the finished picture. _Since 0.31.0._
- [`feel.settings`](commands/feel.md#feelsettings-modifies-state): The accessibility choices of the game feel effects: reduceMotion and reducedEffects. _Since 0.17.0._
- [`feel.shake`](commands/feel.md#feelshake-modifies-state): Camera shake: adds trauma to a camera (2D and 3D); it stacks up to `cap` and dies out over `duration`. _Since 0.17.0._
- [`feel.shockwave`](commands/feel.md#feelshockwave-modifies-state): Screen shockwave: a ring that expands from a point and bends the picture, drawn by the camera's post-processing pass. _Since 0.31.0._
- [`feel.sound`](commands/feel.md#feelsound-modifies-state): Plays a sound once through the audio system (the same one a clip event's "sound" action uses). _Since 0.17.0._
- [`feel.spawn`](commands/feel.md#feelspawn-modifies-state): Makes an effect appear: instantiates a prefab at an entity (or at a point) the next frame. _Since 0.17.0._
- [`feel.squash`](commands/feel.md#feelsquash-modifies-state): Squash and stretch: a short scale pulse that keeps the volume and springs back to exactly the entity's scale. _Since 0.17.0._
- [`feel.state`](commands/feel.md#feelstate): What the game feel effects are doing now: hit-stop, and per entity its shake, flash, squash, knockback and drawn pose. _Since 0.17.0._

### [fs](commands/fs.md)

- [`fs.delete`](commands/fs.md#fsdelete-modifies-state): Delete a file or folder from the project.
- [`fs.edit`](commands/fs.md#fsedit-modifies-state): Replace exact text in a file (must match exactly once unless replaceAll).
- [`fs.list`](commands/fs.md#fslist): List files and folders in the project.
- [`fs.read`](commands/fs.md#fsread): Read a text file (optionally a line range).
- [`fs.search`](commands/fs.md#fssearch): Search text in project files (substring or regex).
- [`fs.write`](commands/fs.md#fswrite-modifies-state): Create or overwrite a file (text, or binary via base64; parent folders are created; the write is atomic).

### [game](commands/game.md)

- [`compute.create_buffer`](commands/game.md#computecreate_buffer-modifies-state): Makes a GPU storage buffer shaped like one buffer of a compute material; returns its id. _Since 0.32.0._
- [`compute.create_image`](commands/game.md#computecreate_image-modifies-state): Makes a GPU storage image a compute material writes and a material shows; returns its id. _Since 0.32.0._
- [`compute.destroy_buffer`](commands/game.md#computedestroy_buffer-modifies-state): Frees a compute storage buffer. _Since 0.32.0._
- [`compute.destroy_image`](commands/game.md#computedestroy_image-modifies-state): Frees a compute storage image. _Since 0.32.0._
- [`compute.dispatch`](commands/game.md#computedispatch-modifies-state): Runs a compute material once over its storage buffers. _Since 0.32.0._
- [`compute.list_buffers`](commands/game.md#computelist_buffers): Lists the live compute storage buffers and whether this backend runs compute. _Since 0.32.0._
- [`compute.list_images`](commands/game.md#computelist_images): Lists the live compute storage images and whether this backend runs compute. _Since 0.32.0._
- [`compute.read_buffer`](commands/game.md#computeread_buffer): Reads elements of a compute storage buffer back to the game (waits for the GPU). _Since 0.32.0._
- [`compute.read_image`](commands/game.md#computeread_image): Reads pixels of a compute storage image back to the game (waits for the GPU). _Since 0.32.0._
- [`compute.resize_image`](commands/game.md#computeresize_image-modifies-state): Gives a compute storage image another size (its pixels are lost, its texture id stays). _Since 0.32.0._
- [`compute.write_buffer`](commands/game.md#computewrite_buffer-modifies-state): Overwrites elements of a compute storage buffer with values from the game. _Since 0.32.0._
- [`crowd.budget`](commands/game.md#crowdbudget): What the crowds of a scene cost on each graphics preset: agents per tier, baked texels, draw calls, palette texels, with the fixes. _Since 0.70.0._
- [`data.get`](commands/game.md#dataget): Read one row of a data table, or one cell of it. _Since 0.57.0._
- [`data.list`](commands/game.md#datalist): List the data tables of the project, or the row ids of one. _Since 0.57.0._
- [`data.query`](commands/game.md#dataquery): Find rows of a data table: filter by a condition, sort, limit. _Since 0.57.0._
- [`dialogue.advance`](commands/game.md#dialogueadvance-modifies-state): Move a conversation on from the line it shows. _Since 0.57.0._
- [`dialogue.choose`](commands/game.md#dialoguechoose-modifies-state): Take an option of the choice list a conversation shows. _Since 0.57.0._
- [`dialogue.resume`](commands/game.md#dialogueresume-modifies-state): Put a saved conversation back where it was. _Since 0.57.0._
- [`dialogue.set`](commands/game.md#dialogueset-modifies-state): Set a variable of a conversation from the game. _Since 0.57.0._
- [`dialogue.snapshot`](commands/game.md#dialoguesnapshot): The state of a conversation as plain JSON, to keep in a save slot. _Since 0.57.0._
- [`dialogue.start`](commands/game.md#dialoguestart-modifies-state): Start a conversation (a *.dialogue document) from the beginning. _Since 0.57.0._
- [`dialogue.state`](commands/game.md#dialoguestate): What a conversation shows now: its line or choices, variables and visit counts. _Since 0.57.0._
- [`dialogue.stop`](commands/game.md#dialoguestop-modifies-state): End a conversation where it is. _Since 0.57.0._
- [`game.click`](commands/game.md#gameclick-modifies-state): Click the game like a player: move the mouse, press, release; scripts see pressed/released and UI widgets get the click. _Since 0.4.0._
- [`game.input`](commands/game.md#gameinput-modifies-state): Inject input: press/release actions or keys, or set an action state, mouse position/buttons, gamepad buttons/sticks, touches.
- [`game.logs`](commands/game.md#gamelogs): Read recent log lines (engine, scripts, assets...).
- [`game.pause`](commands/game.md#gamepause-modifies-state): Pause the simulation (frame() stops simulating; game.step still works).
- [`game.render_stats`](commands/game.md#gamerender_stats): What the renderer drew in the picture now: draw calls, triangles, lights, shadow casters, texture memory. _Since 0.3.0._
- [`game.resume`](commands/game.md#gameresume-modifies-state): Resume the simulation after game.pause.
- [`game.rumble`](commands/game.md#gamerumble-modifies-state): Rumble a gamepad (the heavy and the light motor, 0..1, for some seconds), stop it, or just read what every pad does and whether it can rumble. _Since 0.30.0._
- [`game.screenshot`](commands/game.md#gamescreenshot-modifies-state): Capture the game view as a PNG and show it: whole, a magnified region, or a filmstrip of frames.
- [`game.screenshot_diff`](commands/game.md#gamescreenshot_diff-modifies-state): Compare two screenshots of the game and list the regions that changed (boxes, areas, colours), with a picture of them. _Since 0.61.0._
- [`game.state`](commands/game.md#gamestate): Dump the game state as JSON: entities, physics, script errors, recent warnings, render stats.
- [`game.state_hash`](commands/game.md#gamestate_hash): One 64-bit hash of the whole simulation state: every entity, component and field, the live particles of every emitter, the clock and the random generator. _Since 0.19.0._
- [`game.step`](commands/game.md#gamestep-modifies-state): Advance the simulation by N fixed frames (deterministic) and return a state summary.
- [`graphics.backend`](commands/game.md#graphicsbackend-modifies-state): Reads which GPU backend draws the game, or stores the one the next start draws with ("takes effect at the next start"). _Since 0.37.0._
- [`graphics.detect`](commands/game.md#graphicsdetect): Measures this GPU with a short benchmark and suggests the graphics preset that suits it. Changes nothing. _Since 0.36.0._
- [`graphics.preset`](commands/game.md#graphicspreset-modifies-state): Reads or applies a graphics preset (low, medium, high, ultra, custom): a quality layer over the render settings of the game. _Since 0.36.0._
- [`input.record`](commands/game.md#inputrecord-modifies-state): Record the input the game receives as an input replay (start / stop). _Since 0.3.0._
- [`play.forget`](commands/game.md#playforget-modifies-state): Drop a snapshot, or all of them, and free its memory. _Since 0.81.0._
- [`play.rename`](commands/game.md#playrename-modifies-state): Give a snapshot another name. _Since 0.81.0._
- [`play.restore`](commands/game.md#playrestore-modifies-state): Take the running game back: to a snapshot by name, or to an earlier step of runtime.rewind. _Since 0.81.0._
- [`play.snapshot`](commands/game.md#playsnapshot-modifies-state): Keep the running game as it is now, under a name, to go back to it with play.restore. _Since 0.81.0._
- [`play.snapshots`](commands/game.md#playsnapshots): The snapshots kept and how far back the running game can go. _Since 0.81.0._
- [`render.debug_view`](commands/game.md#renderdebug_view-modifies-state): Show the depth or the normals of the depth and normal prepass, the ambient occlusion, the cascades of the sun's shadow, the pages of the virtual shadow maps, the occlusion culling, the overdraw, the shading cost, the texel density or the pages of virtual textures, instead of the game picture, or report which view is on. _Since 0.31.0._
- [`render.dynamic_resolution`](commands/game.md#renderdynamic_resolution-modifies-state): Reads or changes the dynamic resolution: the render scale follows the frame time so the game holds a target. _Since 0.36.0._
- [`render.frame_generation`](commands/game.md#renderframe_generation-modifies-state): Reads or changes the frame generation setting: a vendor SDK puts a generated frame between two rendered ones. _Since 0.38.0._
- [`render.frame_graph`](commands/game.md#renderframe_graph): Where the last frame's time went, pass by pass: the frame graph with the CPU and GPU time of every pass. _Since 0.28.0._
- [`render.gi2d_field`](commands/game.md#rendergi2d_field-modifies-state): The 2D global illumination field of the last frame: its size, texel size and world rectangle, what fills it and its cascades; optionally the images as PNGs. _Since 0.34.0._
- [`render.gi_grid`](commands/game.md#rendergi_grid): The realtime GI's probe grids: probe count, update progress, memory and the probes that are inside geometry. _Since 0.33.0._
- [`render.inspect`](commands/game.md#renderinspect): Luminance profile of the current picture along a line, with the hard steps (seams, bands) in it. _Since 0.4.0._
- [`render.latency`](commands/game.md#renderlatency-modifies-state): Reads or changes the low-latency setting: how the game shortens the time from an input to the frame it shows. _Since 0.38.0._
- [`render.light_probes`](commands/game.md#renderlight_probes): The baked light probes of the scene and the light a MeshRenderer receives from them. _Since 0.33.0._
- [`render.material_cost`](commands/game.md#rendermaterial_cost): What the material of a mesh entity costs the renderer: its extra passes, its phase and the features that only add shader work. _Since 0.33.0._
- [`render.occlusion`](commands/game.md#renderocclusion-modifies-state): The occlusion culling of the last frame (CPU Occluders and the GPU depth pyramid): Occluders rasterised, meshes tested and hidden; optionally the depth picture as a PNG. _Since 0.35.0._
- [`render.output`](commands/game.md#renderoutput): What the game window shows: the standard range or HDR, in which encoding, and what the display can do. _Since 0.31.0._
- [`render.path_tracer`](commands/game.md#renderpath_tracer-modifies-state): Reads or changes the path tracer: a path-traced reference picture that replaces the lit colour of the main camera. _Since 0.39.0._
- [`render.pathtrace`](commands/game.md#renderpathtrace-modifies-state): Renders the scene from the main camera with the path tracer until it converges and writes the image (PNG or EXR). _Since 0.39.0._
- [`render.pick`](commands/game.md#renderpick): Which entities draw a design-space pixel of the picture, topmost first. _Since 0.4.0._
- [`render.probe_refresh`](commands/game.md#renderprobe_refresh-modifies-state): Capture a realtime reflection probe again (or every realtime probe) as soon as the frame budget allows. _Since 0.33.0._
- [`render.probes`](commands/game.md#renderprobes): The reflection probes the renderer keeps: the atlas, each probe's tile, state and last capture. _Since 0.33.0._
- [`render.ray_tracing`](commands/game.md#renderray_tracing-modifies-state): Reads or changes the ray tracing setting: which effects the renderer traces with rays. _Since 0.39.0._
- [`render.reset_post_history`](commands/game.md#renderreset_post_history-modifies-state): Start again the history of the custom post passes that read their own output of the frame before (fa_history). _Since 0.32.0._
- [`render.supports`](commands/game.md#rendersupports): What this renderer can do on this graphics backend and GPU: float targets, linear colour, HDR output, post effects. _Since 0.31.0._
- [`render.upscaler`](commands/game.md#renderupscaler-modifies-state): Reads or changes the upscaler setting: how a picture drawn at a lower resolution reaches the screen. _Since 0.36.0._
- [`timeline.play`](commands/game.md#timelineplay-modifies-state): Play a timeline document (*.timeline.json) from its start, or from `from` seconds. _Since 0.52.0._
- [`timeline.seek`](commands/game.md#timelineseek-modifies-state): Move a timeline to a time and show the picture there; nothing fires. _Since 0.52.0._
- [`timeline.state`](commands/game.md#timelinestate): Which timelines play, and where they are. _Since 0.52.0._
- [`timeline.stop`](commands/game.md#timelinestop-modifies-state): Stop a playing timeline where it is. _Since 0.52.0._
- [`vfx.budget`](commands/game.md#vfxbudget): What an effect document costs on a phone: live particles and the screen they cover, with the fixes. _Since 0.17.0._
- [`vfx.check`](commands/game.md#vfxcheck): Read an effect document (*.vfx.json) and list every problem, with its JSON pointer and the fix. _Since 0.17.0._
- [`vfx.filmstrip`](commands/game.md#vfxfilmstrip-modifies-state): Film an effect playing in the game: one picture with a grid of frames, to see its timing and look at once. _Since 0.17.0._
- [`vfx.list`](commands/game.md#vfxlist): The effects that play now, and the limits of an effect. _Since 0.17.0._
- [`vfx.play`](commands/game.md#vfxplay-modifies-state): Play an effect document (*.vfx.json) at a position, or on an entity. _Since 0.17.0._
- [`vfx.review`](commands/game.md#vfxreview-modifies-state): A cheap one-shot vision review of an effect: its filmstrip graded for readability, timing, palette and overdraw, with vfx.edit fixes. _Since 0.17.0._
- [`vfx.stop`](commands/game.md#vfxstop-modifies-state): End an effect started by vfx.play (or a Vfx entity). _Since 0.17.0._
- [`voxel.dig`](commands/game.md#voxeldig-modifies-state): Dig a round hole in a VoxelVolume at a world point. _Since 0.72.0._
- [`voxel.fill_sphere`](commands/game.md#voxelfill_sphere-modifies-state): Fill a ball of a VoxelVolume with one palette colour at a world point. _Since 0.72.0._
- [`voxel.get_at`](commands/game.md#voxelget_at): Read the palette index of one cell of a VoxelVolume in the scene (0 = empty). For a *.voxel.json file use voxel.info. _Since 0.72.0._
- [`voxel.raycast`](commands/game.md#voxelraycast): Shoot a ray at a VoxelVolume and report the first filled cell it enters. _Since 0.72.0._
- [`voxel.set_at`](commands/game.md#voxelset_at-modifies-state): Set one cell of a VoxelVolume to a palette index (0 digs it). _Since 0.72.0._

### [i18n](commands/i18n.md)

- [`i18n.export`](commands/i18n.md#i18nexport-modifies-state): Write the game's string tables as a spreadsheet (CSV) or XLIFF files for translators. _Since 0.2.0._
- [`i18n.import`](commands/i18n.md#i18nimport-modifies-state): Read a translator's CSV or XLIFF file back into locales/<language>.json. _Since 0.2.0._
- [`i18n.set_language`](commands/i18n.md#i18nset_language-modifies-state): Switch the game to another language now: every Text and widget with a key is rewritten at once. _Since 0.2.0._
- [`i18n.state`](commands/i18n.md#i18nstate): Show the languages of the game: which is current, which strings each lacks compared with the default language. _Since 0.2.0._

### [jobs](commands/jobs.md)

- [`jobs.info`](commands/jobs.md#jobsinfo): The job system now: worker threads, mode, jobs run and queued last frame, how busy each thread was. _Since 0.19.0._

### [material](commands/material.md)

- [`material.check`](commands/material.md#materialcheck): Warn about values no real surface has, in a material, an entity or a scene, naming the nearest preset. _Since 0.74.0._
- [`material.graph.generate`](commands/material.md#materialgraphgenerate-modifies-state): Generate the GLSL snippet of a material from its node graph and record its hash in the material file. _Since 0.32.0._
- [`material.graph.nodes`](commands/material.md#materialgraphnodes): List the node types of the material graph library, with their inputs, outputs and the kinds they work in. _Since 0.32.0._
- [`material.graph.validate`](commands/material.md#materialgraphvalidate): Check the node graph of a material and say whether its snippet is in sync with it. _Since 0.32.0._
- [`material.info`](commands/material.md#materialinfo): Describe a custom material: lighting, alpha mode, params with types, defaults, ranges and docs, textures, programs and compile state. _Since 0.2.0._
- [`material.param.create`](commands/material.md#materialparamcreate-modifies-state): Add a param to a material file (the Graph panel's "+"). _Since 0.32.0._
- [`material.param.delete`](commands/material.md#materialparamdelete-modifies-state): Remove a param from a material file; refused while graph nodes read it unless forced. _Since 0.32.0._
- [`material.param.rename`](commands/material.md#materialparamrename-modifies-state): Rename a param of a material file and the graph nodes that read it. _Since 0.32.0._
- [`material.param.set_default`](commands/material.md#materialparamset_default-modifies-state): Set the default value of one param of a material file (the Graph panel's "Set as default"). _Since 0.32.0._
- [`material.presets`](commands/material.md#materialpresets): Physical values of real surfaces and lights by name: base color, roughness, metalness, ior; color temperature and relative intensity. _Since 0.74.0._
- [`material.texture.create`](commands/material.md#materialtexturecreate-modifies-state): Add a texture to a material file (the Graph panel's "+"). _Since 0.32.0._
- [`material.texture.delete`](commands/material.md#materialtexturedelete-modifies-state): Remove a texture from a material file; refused while graph nodes read it unless forced. _Since 0.32.0._
- [`material.texture.rename`](commands/material.md#materialtexturerename-modifies-state): Rename a texture of a material file and the graph nodes that read it. _Since 0.32.0._
- [`material.toon`](commands/material.md#materialtoon-modifies-state): Write a toon material (two tones, rim, matcap, outline) with FactorIA's stock toon shader. _Since 0.77.0._

### [net](commands/net.md)

- [`net.call`](commands/net.md#netcall-modifies-state): Calls another machine of the session as a script's net.call does. _Since 0.81.0._
- [`net.check`](commands/net.md#netcheck): Find what will break or cost too much in a multiplayer game: its files, and a session of play.auto {clients}. _Since 0.81.0._
- [`net.command`](commands/net.md#netcommand-modifies-state): Gives a command of the game's to every machine of a rollback or lockstep match. _Since 0.81.0._
- [`net.discover`](commands/net.md#netdiscover-modifies-state): Looks for games of this project on the local network and lists those that answered. _Since 0.81.0._
- [`net.host`](commands/net.md#nethost-modifies-state): Makes this engine the server of a multiplayer session: its world is replicated to who joins. _Since 0.81.0._
- [`net.info`](commands/net.md#netinfo): The multiplayer session: peers, replicated entities and the bytes each one and each field costs. _Since 0.81.0._
- [`net.join`](commands/net.md#netjoin-modifies-state): Joins a multiplayer session: loads the server's scene and follows its world. _Since 0.81.0._
- [`net.leave`](commands/net.md#netleave-modifies-state): Ends the multiplayer session of this engine, as server or client. _Since 0.81.0._
- [`net.lobby.chat`](commands/net.md#netlobbychat-modifies-state): Says something to everybody in the lobby. _Since 0.81.0._
- [`net.lobby.create`](commands/net.md#netlobbycreate-modifies-state): Makes a lobby, where players meet before a game, and enters it. _Since 0.81.0._
- [`net.lobby.info`](commands/net.md#netlobbyinfo): The lobby this game is in. _Since 0.81.0._
- [`net.lobby.invite`](commands/net.md#netlobbyinvite-modifies-state): An invitation to this lobby: a text to share, or sent to a friend. _Since 0.81.0._
- [`net.lobby.join`](commands/net.md#netlobbyjoin-modifies-state): Enters a lobby by its code or its id. _Since 0.81.0._
- [`net.lobby.kick`](commands/net.md#netlobbykick-modifies-state): Puts a member out of the lobby (owner only). _Since 0.81.0._
- [`net.lobby.leave`](commands/net.md#netlobbyleave-modifies-state): Leaves the lobby. _Since 0.81.0._
- [`net.lobby.list`](commands/net.md#netlobbylist-modifies-state): The public lobbies of this game and version that have room. _Since 0.81.0._
- [`net.lobby.set_data`](commands/net.md#netlobbyset_data-modifies-state): Changes the lobby's data, name or visibility (owner only). _Since 0.81.0._
- [`net.lobby.set_member`](commands/net.md#netlobbyset_member-modifies-state): Changes this player's name, data or readiness in the lobby. _Since 0.81.0._
- [`net.lobby.set_ready`](commands/net.md#netlobbyset_ready-modifies-state): Says this player is ready to play, or not yet. _Since 0.81.0._
- [`net.lobby.start`](commands/net.md#netlobbystart-modifies-state): Turns the lobby into a game: this engine hosts and every member joins (owner only). _Since 0.81.0._
- [`net.quick_match`](commands/net.md#netquick_match-modifies-state): Enters the first public lobby that fits, or makes one. _Since 0.81.0._
- [`net.replay_save`](commands/net.md#netreplay_save-modifies-state): Saves the rollback or lockstep match being played or watched as an input replay. _Since 0.81.0._
- [`net.serve_relay`](commands/net.md#netserve_relay-modifies-state): Run a relay: rooms by code for games whose host and players cannot reach each other. _Since 0.81.0._
- [`net.set_owner`](commands/net.md#netset_owner-modifies-state): Gives a replicated entity to a peer of the session (server only). _Since 0.81.0._
- [`net.simulate`](commands/net.md#netsimulate-modifies-state): Makes the engine's real-time network bad on purpose: delay, jitter, loss, duplicates, reorder, bandwidth. _Since 0.81.0._
- [`net.stats`](commands/net.md#netstats): The engine's real-time connections: who is connected, round trip, loss, bytes, send queue. _Since 0.81.0._
- [`net.sync_test`](commands/net.md#netsync_test-modifies-state): Runs a scene the way a rollback or lockstep match does and reports what would make two machines disagree. _Since 0.81.0._

### [physics](commands/physics.md)

- [`nav.bake`](commands/physics.md#navbake): Bake the NavMesh3D walkable grid from the static 3D colliders and return its stats. _Since 0.3.0._
- [`nav.find_path`](commands/physics.md#navfind_path): Find a walkable path between two 3D points on the baked NavMesh3D. _Since 0.3.0._
- [`nav.find_paths`](commands/physics.md#navfind_paths): Find many walkable paths on the baked NavMesh3D in one call (run in parallel on the job threads). _Since 0.19.0._
- [`nav.find_tile_path`](commands/physics.md#navfind_tile_path): Find a path over the cells of a Tilemap (or a plain cost grid) with A*. _Since 0.3.0._
- [`nav.find_tile_paths`](commands/physics.md#navfind_tile_paths): Find many tile paths on one Tilemap (or cost grid) in one call (run in parallel on the job threads). _Since 0.19.0._
- [`nav.flow_field`](commands/physics.md#navflow_field): Distance field over the cells of a Tilemap (or a plain cost grid) from one or more goal cells. _Since 0.3.0._
- [`nav.info`](commands/physics.md#navinfo): List the NavMesh3D components with their bounds, agent size, bake state and stats. _Since 0.3.0._
- [`physics.raycast`](commands/physics.md#physicsraycast): Cast a ray against colliders (2D segment or 3D ray) and return the first hit.
- [`physics.raycast_all`](commands/physics.md#physicsraycast_all): Cast a ray against colliders (2D segment or 3D ray) and return EVERY hit, nearest first. _Since 0.3.0._
- [`physics.shape_cast`](commands/physics.md#physicsshape_cast): Sweep a circle, sphere or box from one point to another and return the first collider it touches.
- [`ragdoll.activate`](commands/physics.md#ragdollactivate-modifies-state): Make a character with a Ragdoll go limp, with an optional shove. _Since 0.79.0._
- [`ragdoll.grab`](commands/physics.md#ragdollgrab-modifies-state): Hold a bone of a character with a joint, to drag it, carry it or hang it. _Since 0.79.0._
- [`ragdoll.hit`](commands/physics.md#ragdollhit-modifies-state): Hit a character with a Ragdoll: the struck part gives, then returns to the animation. _Since 0.79.0._
- [`ragdoll.recover`](commands/physics.md#ragdollrecover-modifies-state): Get a limp character up. _Since 0.79.0._
- [`ragdoll.release`](commands/physics.md#ragdollrelease-modifies-state): Let go of what ragdoll.grab holds. _Since 0.79.0._
- [`vehicle.hitch`](commands/physics.md#vehiclehitch-modifies-state): Couple a trailer to a tractor that stands at it. _Since 0.80.0._
- [`vehicle.info`](commands/physics.md#vehicleinfo): What a vehicle is doing and, when it does not move, why. _Since 0.80.0._
- [`vehicle.set`](commands/physics.md#vehicleset-modifies-state): Drive a vehicle from a tool or a script, or put it back on its wheels. _Since 0.80.0._
- [`vehicle.telemetry`](commands/physics.md#vehicletelemetry-modifies-state): Record what a vehicle does, step by step, and summarise it. _Since 0.80.0._
- [`vehicle.tune_report`](commands/physics.md#vehicletune_report): Check how a vehicle is set up and say what to change. _Since 0.80.0._
- [`vehicle.unhitch`](commands/physics.md#vehicleunhitch-modifies-state): Uncouple a trailer. _Since 0.80.0._

### [platform](commands/platform.md)

- [`platform.add_backend`](commands/platform.md#platformadd_backend-modifies-state): Set up a store backend for this game: its plugin, its build and what the store needs. _Since 0.2.0._
- [`platform.emit`](commands/platform.md#platformemit-modifies-state): Send an event to the game as the store would: a purchase, the overlay opening or closing, a sign-in change. _Since 0.2.0._
- [`platform.remote_play_connect`](commands/platform.md#platformremote_play_connect-modifies-state): A guest joins the fake platform's Remote Play Together session, as Steam would tell the game. _Since 0.3.0._
- [`platform.remote_play_disconnect`](commands/platform.md#platformremote_play_disconnect-modifies-state): A guest leaves the fake platform's Remote Play Together session. _Since 0.3.0._
- [`platform.reset`](commands/platform.md#platformreset-modifies-state): Reset the fake platform backend: nothing unlocked, bought or saved, no scripted answers, signed in, an empty request log. _Since 0.2.0._
- [`platform.respond`](commands/platform.md#platformrespond-modifies-state): Script the next answer(s) the fake platform backend gives to a method: an error, an exact result, or a change to the default. _Since 0.2.0._
- [`platform.revoke`](commands/platform.md#platformrevoke-modifies-state): Take a purchase back in the fake platform backend, as a refund does, and send the game the event a real store would. _Since 0.3.0._
- [`platform.serve_validator`](commands/platform.md#platformserve_validator-modifies-state): Run the purchase validator: checks store purchases and answers entitlements signed with the project's key. _Since 0.44.0._
- [`platform.set_ad`](commands/platform.md#platformset_ad-modifies-state): Script what the fake platform backend's test ad does: watched to the end, closed early, no ad to show, or consent refused. _Since 0.3.0._
- [`platform.set_fake`](commands/platform.md#platformset_fake-modifies-state): Change how the fake platform backend behaves: signed in or out, how many frames it holds its answers, and the time of its cloud saves. _Since 0.2.0._
- [`platform.state`](commands/platform.md#platformstate): Show which platform backend runs, its services, the player, the declared ids and, for the fake backend, everything it holds. _Since 0.2.0._

### [play](commands/play.md)

- [`design.review`](commands/play.md#designreview): Grade play sessions against game-design rules (stuck, broken, slow first stage, lopsided pacing, too easy, too hard, perf) with the evidence and what to fix. _Since 0.61.0._
- [`play.auto`](commands/play.md#playauto-modifies-state): Let the game play itself, headless and fast, and write the run as a play session: phases, score, how it ended, problems found, pictures. _Since 0.18.0._
- [`play.best_window`](commands/play.md#playbest_window-modifies-state): Find the most eventful stretch of a recorded play session and show it as a grid of frames (for the art critic and for trailers). _Since 0.50.0._
- [`play.check`](commands/play.md#playcheck-modifies-state): Check the screenshots of a play session (and, with replay, a recording of its input) for unreadable text and text outside a store's safe margins. _Since 0.52.0._
- [`play.report`](commands/play.md#playreport): What happened while the game was played (by the user or by play.auto): perf, spikes, warnings/errors, the problem marks and screenshots.
- [`play.sessions`](commands/play.md#playsessions): List the recent play sessions (recorded by the editor on Play .. Stop, or by play.auto), newest first.
- [`play.to_test`](commands/play.md#playto_test-modifies-state): Turn a recorded play session into a factoria:test file: each click, tap, key or action becomes a step that waits until the game is still and checks what the player sees. _Since 0.49.0._
- [`play.tune`](commands/play.md#playtune-modifies-state): Let bots tune a level: try values of numbers in your scenes and prefabs, play each combination with several seeds (play.auto) and report the win rate and time to win, and the values that fit your target. _Since 0.55.0._

### [project](commands/project.md)

- [`checkpoint.create`](commands/project.md#checkpointcreate-modifies-state): Save a checkpoint: a snapshot of every file of the project that checkpoint.restore can put back. _Since 0.2.0._
- [`checkpoint.diff`](commands/project.md#checkpointdiff): Show which files changed since a checkpoint (modified, added, deleted). _Since 0.2.0._
- [`checkpoint.list`](commands/project.md#checkpointlist): List the project's checkpoints, newest first. _Since 0.2.0._
- [`checkpoint.read`](commands/project.md#checkpointread): Read one file as it was at a checkpoint (text inline; a binary as base64 or into a file) without restoring anything. _Since 0.4.0._
- [`checkpoint.restore`](commands/project.md#checkpointrestore-modifies-state): Put the project's files back as they were at a checkpoint (the user's Revert); ask the user before calling it. _Since 0.2.0._
- [`devices.deploy`](commands/project.md#devicesdeploy-modifies-state): Run the game on a phone, an emulator or a simulator, linked to project.live: one call builds the development app, installs it and launches it. _Since 0.76.0._
- [`devices.list`](commands/project.md#deviceslist): The devices linked to project.live, what each one last applied and its script errors. _Since 0.76.0._
- [`perf.baseline`](commands/project.md#perfbaseline-modifies-state): Measure the game and write or refresh THIS runner's entry in its performance budget file (perf.json). _Since 0.2.0._
- [`perf.check`](commands/project.md#perfcheck): Measure the game and fail when it costs more than its performance budget (perf.json) allows on this runner. _Since 0.2.0._
- [`perf.measure`](commands/project.md#perfmeasure): Run the game headless for N frames and report its cost: CPU time per frame, peak memory, draw calls, entities, triangles, lights, texture memory. _Since 0.2.0._
- [`perf.profile`](commands/project.md#perfprofile): Run the game headless with the profiler on and report where the time goes: per engine system, per script behaviour class, GPU time, memory. _Since 0.2.0._
- [`player.run_ios_sim`](commands/project.md#playerrun_ios_sim-modifies-state): Play an input replay on the iOS player in the iOS Simulator (an iPhone or an iPad), turn the screen and take a screenshot. _Since 0.3.0._
- [`project.add_menu_kit`](commands/project.md#projectadd_menu_kit-modifies-state): Copy the menu kit (main menu, options, pause, loading screen, ...) into the game and merge its strings into the locales. _Since 0.3.0._
- [`project.create`](commands/project.md#projectcreate-modifies-state): Create a new game project from a template.
- [`project.create_storage_secret`](commands/project.md#projectcreate_storage_secret-modifies-state): Create the random secret that makes storage.set(..., {encrypt: true}) work, in factoria.json. _Since 0.30.0._
- [`project.credits`](commands/project.md#projectcredits-modifies-state): List the game's credit lines (assets by author, AI-made assets, engine software); write data/credits.json. _Since 0.61.0._
- [`project.examples`](commands/project.md#projectexamples-modifies-state): List the example games of the installed FactorIA version: what each shows and the docs to read first. _Since 0.30.0._
- [`project.export`](commands/project.md#projectexport-modifies-state): Package the game for a platform: a desktop bundle, an Android APK/AAB, an iOS project, or a web page (HTML5). _Since 0.1.2._
- [`project.graph`](commands/project.md#projectgraph): Who uses what: the files a file uses, the files that use it, unused assets, what a rename or delete breaks. _Since 0.53.0._
- [`project.graphics`](commands/project.md#projectgraphics-modifies-state): Reads or writes the graphics preset, the upscaler, the dynamic resolution, the low-latency mode, the frame generation, the ray tracing, the path tracer, the low resolution and the display screen a game starts with, in factoria.json. _Since 0.36.0._
- [`project.info`](commands/project.md#projectinfo): Show the project settings, input actions, current scene, scenes and scripts.
- [`project.keys`](commands/project.md#projectkeys-modifies-state): The release keys of this project (pack key and pack-signing key): where they are, make the missing ones, write them as CI variables. _Since 0.43.0._
- [`project.live`](commands/project.md#projectlive-modifies-state): Send changed scripts, scenes and assets to a game that is running in a development player, without restarting it. _Since 0.76.0._
- [`project.new_action`](commands/project.md#projectnew_action-modifies-state): Write a new menu action of the editor (tools/actions/<name>.js) from a template. _Since 0.84.0._
- [`project.new_ci_workflow`](commands/project.md#projectnew_ci_workflow-modifies-state): Write a GitHub Actions workflow that validates, tests and exports the game on every push. _Since 0.2.0._
- [`project.new_control`](commands/project.md#projectnew_control-modifies-state): Write a new Inspector control of the project (tools/inspector/<name>.js) from a template. _Since 0.84.0._
- [`project.new_editor`](commands/project.md#projectnew_editor-modifies-state): Write a new file editor of the project (tools/editors/<name>.js) from a template. _Since 0.84.0._
- [`project.new_plugin`](commands/project.md#projectnew_plugin-modifies-state): Create a native plugin (C/C++) for this game and declare it in factoria.json. _Since 0.1.6._
- [`project.new_scene`](commands/project.md#projectnew_scene-modifies-state): Write a new drawing or brush of the scene view (tools/scene/<name>.js) from a template. _Since 0.84.0._
- [`project.new_tool`](commands/project.md#projectnew_tool-modifies-state): Write a new command of the project (tools/<name>.js) from a template. _Since 0.84.0._
- [`project.new_window`](commands/project.md#projectnew_window-modifies-state): Write a new window of the editor (tools/windows/<name>.js) from a template. _Since 0.84.0._
- [`project.package_examples`](commands/project.md#projectpackage_examples-modifies-state): Zip every example game of examples/ and write examples-manifest.json, the files a release publishes. _Since 0.30.0._
- [`project.protect_player`](commands/project.md#projectprotect_player-modifies-state): Put this project's release keys into the player slot of an Android libfactoria_player*.so. _Since 0.43.0._
- [`project.serve_web`](commands/project.md#projectserve_web-modifies-state): Serve the game's web build on this computer, or on the Wi-Fi to try it on a phone; it reloads when the project changes. _Since 0.18.0._
- [`project.templates`](commands/project.md#projecttemplates): List the project templates `project.create` can start from.
- [`project.test`](commands/project.md#projecttest-modifies-state): Run the project's JavaScript tests (tests/*.test.js) headless and return the report.
- [`project.trust_status`](commands/project.md#projecttrust_status): Say whether this project may run its native plugins, tools and tests, and what changed since you accepted it. _Since 0.40.0._
- [`project.upgrade_check`](commands/project.md#projectupgrade_check): List what changes for this game when it moves to a newer engine version (read-only). _Since 0.55.0._
- [`project.validate`](commands/project.md#projectvalidate): Check the whole project for errors: project file, scenes, assets, input bindings, scripts, feedback file.
- [`window_test.close`](commands/project.md#window_testclose-modifies-state): Close a window opened with window_test.open. _Since 0.84.0._
- [`window_test.open`](commands/project.md#window_testopen-modifies-state): Open a window of the project (tools/windows/<id>.js) without the editor. _Since 0.84.0._
- [`window_test.press`](commands/project.md#window_testpress-modifies-state): Press a widget of a window opened with window_test.open. _Since 0.84.0._
- [`window_test.read`](commands/project.md#window_testread-modifies-state): The tree of a window opened with window_test.open: what a person sees, by role and name. _Since 0.84.0._
- [`window_test.set`](commands/project.md#window_testset-modifies-state): Give a value to a widget of a window opened with window_test.open. _Since 0.84.0._
- [`window_test.type`](commands/project.md#window_testtype-modifies-state): Type a text into a field of a window opened with window_test.open. _Since 0.84.0._

### [publish](commands/publish.md)

- [`publish.appstore`](commands/publish.md#publishappstore-modifies-state): Upload the iOS build (.ipa) or the Mac App Store package (.pkg) to App Store Connect (xcrun altool, macOS only). _Since 0.2.0._
- [`publish.epic`](commands/publish.md#publishepic-modifies-state): Upload the desktop exports to the Epic Games Store (BuildPatchTool UploadBinary, one artifact per platform). _Since 0.2.0._
- [`publish.gog`](commands/publish.md#publishgog-modifies-state): Upload the desktop exports to GOG (Galaxy Pipeline Builder build-game, one project file per platform). _Since 0.2.0._
- [`publish.googleplay`](commands/publish.md#publishgoogleplay-modifies-state): Upload the release Android App Bundle (.aab) to Google Play (fastlane supply). _Since 0.2.0._
- [`publish.itch`](commands/publish.md#publishitch-modifies-state): Upload the desktop exports to itch.io (butler push, one channel per platform). _Since 0.2.0._
- [`publish.microsoft`](commands/publish.md#publishmicrosoft-modifies-state): Upload the Windows MSIX package to the Microsoft Store (msstore publish). _Since 0.3.0._
- [`publish.steam`](commands/publish.md#publishsteam-modifies-state): Upload the desktop exports to Steam (steamcmd, one depot per platform). _Since 0.2.0._

### [render](commands/render.md)

- [`mesh.create`](commands/render.md#meshcreate-modifies-state): Create a procedural mesh from arrays and get its id for MeshRenderer.mesh. _Since 0.9.0._
- [`mesh.destroy`](commands/render.md#meshdestroy-modifies-state): Free a procedural mesh. _Since 0.9.0._
- [`mesh.info`](commands/render.md#meshinfo): Describe one procedural mesh: counts, bounds, submeshes and materials. _Since 0.9.0._
- [`mesh.list`](commands/render.md#meshlist): List the live procedural meshes of the running scene. _Since 0.9.0._
- [`mesh.save`](commands/render.md#meshsave-modifies-state): Write a procedural mesh as a .glb file that loads back as a normal model. _Since 0.9.0._
- [`mesh.update`](commands/render.md#meshupdate-modifies-state): Replace the data of a procedural mesh; arrays left out are kept. _Since 0.9.0._

### [review](commands/review.md)

- [`review.build_to`](commands/review.md#reviewbuild_to-modifies-state): Build or change a scene towards a reference picture or video: a loop of review.fix_step, each step kept only if it wins a blind A/B, under a budget, until the differences stop falling. _Since 0.50.0._
- [`review.cleanup`](commands/review.md#reviewcleanup-modifies-state): Delete the candidate files a review pick moved away long ago, the folders of sheets that were never finished and the old fix-step and build folders. _Since 0.18.0._
- [`review.compare`](commands/review.md#reviewcompare-modifies-state): Capture the game next to a reference picture or video and list the biggest differences: palette, value, saturation, silhouette and UI scale. _Since 0.50.0._
- [`review.fix_step`](commands/review.md#reviewfix_step-modifies-state): One round of making the game closer to a reference: the art critic words a fix for the biggest measured difference, the artist applies it, and the change stays only if it wins a blind A/B. _Since 0.50.0._
- [`review.info`](commands/review.md#reviewinfo): The manifest of one review sheet (items, facts, the choice) and its picture. _Since 0.18.0._
- [`review.list`](commands/review.md#reviewlist): List the review sheets of the project, newest first, with what was picked. _Since 0.18.0._
- [`review.pick`](commands/review.md#reviewpick-modifies-state): Record which numbered thumbnail of a review sheet the person chose, and move the other candidates' files away (the pick itself deletes nothing; review.cleanup deletes the dropped files after 7 days, or never with droppedDays 0). _Since 0.18.0._
- [`review.sheet`](commands/review.md#reviewsheet-modifies-state): Show N candidates as ONE picture with big numbers (images, scenes, prefabs, level seeds, vector art, effects, model variants) so a person can answer with one number. _Since 0.18.0._
- [`video.check`](commands/review.md#videocheck-modifies-state): Check a recording without watching it: black and frozen stretches, text that is hard to read or outside a store's safe margins, a soundtrack too loud, too quiet, clipping or silent. _Since 0.52.0._

### [scene](commands/scene.md)

- [`anim3d.motion_debug`](commands/scene.md#anim3dmotion_debug): What a MotionMatcher is doing: the wanted and matched paths, the clip and frame, the cost, the last jumps. _Since 0.70.0._
- [`animator.create`](commands/scene.md#animatorcreate-modifies-state): Write a new animation graph file, and give it to an entity's Animator. _Since 0.78.0._
- [`animator.extract`](commands/scene.md#animatorextract-modifies-state): Move an Animator's inline machine to a graph file. _Since 0.78.0._
- [`animator.get`](commands/scene.md#animatorget): Read an animation graph or an Animator's machine: its parts, revision and problems. _Since 0.78.0._
- [`animator.inline`](commands/scene.md#animatorinline-modifies-state): Move the graph file of an Animator into its own fields. _Since 0.78.0._
- [`animator.move_layer`](commands/scene.md#animatormove_layer-modifies-state): Change the order of the layers. _Since 0.78.0._
- [`animator.move_transition`](commands/scene.md#animatormove_transition-modifies-state): Move a transition to another position (the order they are tried in). _Since 0.78.0._
- [`animator.remove_layer`](commands/scene.md#animatorremove_layer-modifies-state): Remove a layer. _Since 0.78.0._
- [`animator.remove_param`](commands/scene.md#animatorremove_param-modifies-state): Remove a parameter nothing reads. _Since 0.78.0._
- [`animator.remove_state`](commands/scene.md#animatorremove_state-modifies-state): Remove a state (by path). _Since 0.78.0._
- [`animator.remove_transition`](commands/scene.md#animatorremove_transition-modifies-state): Remove the transition at a position. _Since 0.78.0._
- [`animator.rename_state`](commands/scene.md#animatorrename_state-modifies-state): Rename a state and every reference to it in the graph. _Since 0.78.0._
- [`animator.restore`](commands/scene.md#animatorrestore-modifies-state): Undo or redo an animator.* edit: put graph files and Animator fields back. _Since 0.78.0._
- [`animator.scrub`](commands/scene.md#animatorscrub): What an Animator would show in a state at a time: evaluated on a copy, the world does not change. _Since 0.78.0._
- [`animator.set`](commands/scene.md#animatorset-modifies-state): Set a parameter of an Animator's state machine, or go to a state. _Since 0.78.0._
- [`animator.set_layer`](commands/scene.md#animatorset_layer-modifies-state): Add or change a layer. _Since 0.78.0._
- [`animator.set_layout`](commands/scene.md#animatorset_layout-modifies-state): Positions of the nodes of a graph's diagram (the runtime ignores them). _Since 0.78.0._
- [`animator.set_mask`](commands/scene.md#animatorset_mask-modifies-state): Add, change or remove a named bone mask of a graph file. _Since 0.78.0._
- [`animator.set_param`](commands/scene.md#animatorset_param-modifies-state): Declare or change a parameter of a graph. _Since 0.78.0._
- [`animator.set_state`](commands/scene.md#animatorset_state-modifies-state): Add or change a state (by path), also one inside a sub-machine. _Since 0.78.0._
- [`animator.set_transition`](commands/scene.md#animatorset_transition-modifies-state): Add a transition, or change the one at a position. _Since 0.78.0._
- [`animator.state`](commands/scene.md#animatorstate): What an Animator is doing now: open states, weights, layers, parameters and its last transitions. _Since 0.78.0._
- [`animator.trigger`](commands/scene.md#animatortrigger-modifies-state): Fire a trigger of an Animator's state machine for its next step. _Since 0.78.0._
- [`biomes.create`](commands/scene.md#biomescreate-modifies-state): Write a new biome set file (*.biomes.json) from a preset. _Since 0.68.0._
- [`bones.create`](commands/scene.md#bonescreate-modifies-state): Create a chain of Bone2D entities along points, under a parent. _Since 0.7.0._
- [`crowd.clear`](commands/scene.md#crowdclear-modifies-state): Remove every agent of a Crowd. _Since 0.70.0._
- [`crowd.info`](commands/scene.md#crowdinfo): What a Crowd is doing: agents, how they are drawn, speed, stuck ones, the grid. _Since 0.70.0._
- [`crowd.set_goal`](commands/scene.md#crowdset_goal-modifies-state): Send a Crowd somewhere else: one goal point or several. _Since 0.70.0._
- [`crowd.spawn`](commands/scene.md#crowdspawn-modifies-state): Add agents to a Crowd, inside its spawn area or a box you give. _Since 0.70.0._
- [`daycycle.create`](commands/scene.md#daycyclecreate-modifies-state): Write a new day cycle file (*.daycycle.json) from a preset. _Since 0.64.0._
- [`footprints.list`](commands/scene.md#footprintslist): The prints the Footprints components of the scene have made: the live marks of each, and why a mark would not appear now. _Since 0.64.0._
- [`level.add_brush`](commands/scene.md#leveladd_brush-modifies-state): Add a brush to a level document. _Since 0.73.0._
- [`level.array`](commands/scene.md#levelarray-modifies-state): Repeat brushes with a step. _Since 0.73.0._
- [`level.assemble`](commands/scene.md#levelassemble-modifies-state): Build a level from your own room, corridor and junction prefabs that join where their Connectors meet. _Since 0.71.0._
- [`level.assemble_cancel`](commands/scene.md#levelassemble_cancel-modifies-state): Drop an assembly started with level.assemble_start. _Since 0.71.0._
- [`level.assemble_start`](commands/scene.md#levelassemble_start-modifies-state): Check the arguments of level.assemble, measure the prefabs and start an assembly you advance with level.assemble_step. _Since 0.71.0._
- [`level.assemble_step`](commands/scene.md#levelassemble_step-modifies-state): Advance an assembly started with level.assemble_start by a bounded amount of work. _Since 0.71.0._
- [`level.check`](commands/scene.md#levelcheck): Check a level document for leaks, slivers and unreachable or too tight places before anyone plays it. _Since 0.73.0._
- [`level.check_progression`](commands/scene.md#levelcheck_progression): Prove that a level made of tiles can be finished: keys, doors and abilities read from the Tilemap's marks. _Since 0.71.0._
- [`level.clip`](commands/scene.md#levelclip-modifies-state): Cut a brush with a plane. _Since 0.73.0._
- [`level.create`](commands/scene.md#levelcreate-modifies-state): Write a new level document (*.level.json): an empty level with the "default" material slot. _Since 0.73.0._
- [`level.generate_progression`](commands/scene.md#levelgenerate_progression-modifies-state): Generate a level of rooms whose doors need keys and abilities, prove it can be finished, and mark start, goal, keys and locks. _Since 0.71.0._
- [`level.group`](commands/scene.md#levelgroup-modifies-state): Make, change or dissolve a group of brushes. _Since 0.73.0._
- [`level.hollow`](commands/scene.md#levelhollow-modifies-state): Make a room out of a box or a cylinder. _Since 0.73.0._
- [`level.info`](commands/scene.md#levelinfo): Read a level document: counts, bounds, columns, brushes, slots, groups. _Since 0.73.0._
- [`level.kit_fit`](commands/scene.md#levelkit_fit-modifies-state): Fit a modular kit (a folder of prefabs) to a greybox level: walls, corners, doorways and floor tiles, and report what does not fit. _Since 0.73.0._
- [`level.mirror`](commands/scene.md#levelmirror-modifies-state): Mirror brushes across a plane of the world. _Since 0.73.0._
- [`level.move`](commands/scene.md#levelmove-modifies-state): Move, rotate and scale brushes or a group around a pivot. _Since 0.73.0._
- [`level.remove_brush`](commands/scene.md#levelremove_brush-modifies-state): Remove brushes from a level document. _Since 0.73.0._
- [`level.restore`](commands/scene.md#levelrestore-modifies-state): Put back a level document: run the `restore` another level command returned. _Since 0.73.0._
- [`level.roles`](commands/scene.md#levelroles): Report what every surface of a level document is for: floor, wall, ceiling, step, ground, trim, with wall spans, openings, trim placements and texel-density problems. _Since 0.73.0._
- [`level.set_brush`](commands/scene.md#levelset_brush-modifies-state): Change fields of a brush. _Since 0.73.0._
- [`level.set_material`](commands/scene.md#levelset_material-modifies-state): Set the material slot of a brush or of some of its faces. _Since 0.73.0._
- [`level.set_materials`](commands/scene.md#levelset_materials-modifies-state): Edit the material slots of a level document. _Since 0.73.0._
- [`level.texture`](commands/scene.md#leveltexture-modifies-state): Texture a greybox level by surface role: without `plan` a skeleton for the AI, with `plan` the textures, materials and slots. _Since 0.73.0._
- [`load.cancel`](commands/scene.md#loadcancel-modifies-state): Stop a background load, or drop the files a finished one read ahead. _Since 0.19.0._
- [`load.status`](commands/scene.md#loadstatus): Show the background loads: progress, items, bytes, errors. _Since 0.19.0._
- [`postprocess.apply_preset`](commands/scene.md#postprocessapply_preset-modifies-state): Apply a named look (cinematic, retro, noir...) to the PostProcess of an entity. _Since 0.31.0._
- [`postprocess.get`](commands/scene.md#postprocessget): Read the PostProcess component of an entity, or (resolved) the stack a camera really draws and where each value comes from. _Since 0.31.0._
- [`postprocess.presets`](commands/scene.md#postprocesspresets): List the named post-processing looks that postprocess.apply_preset can apply. _Since 0.31.0._
- [`postprocess.set`](commands/scene.md#postprocessset-modifies-state): Set fields of the PostProcess component of an entity (added when missing). _Since 0.31.0._
- [`prefab.apply`](commands/scene.md#prefabapply-modifies-state): Write an instance's values into its prefab file: one field, one component, or everything; the other instances follow. _Since 0.30.0._
- [`prefab.overrides`](commands/scene.md#prefaboverrides): List what a prefab instance of the open scene overrides: what differs from its prefab. _Since 0.30.0._
- [`prefab.revert`](commands/scene.md#prefabrevert-modifies-state): Put the prefab's values back into an instance: one field, one component, or everything. _Since 0.30.0._
- [`prefab.save`](commands/scene.md#prefabsave-modifies-state): Save an entity of the running world, with its children, as a prefab file.
- [`ragdoll.create`](commands/scene.md#ragdollcreate-modifies-state): Give a character with a skeleton its ragdoll: bodies and joints on its bones. _Since 0.79.0._
- [`scene.ascii_edit`](commands/scene.md#sceneascii_edit-modifies-state): Edit the ASCII map of a level file (a scene.import_ascii args file) with operations instead of rewriting rows, then rebuild the level. _Since 0.2.0._
- [`scene.copy_entities`](commands/scene.md#scenecopy_entities): Write entities of the running world, with their subtrees, as one JSON text. _Since 0.30.0._
- [`scene.destroy`](commands/scene.md#scenedestroy-modifies-state): Destroy an entity and its children.
- [`scene.diff`](commands/scene.md#scenediff): See what changed in a scene: entities added, removed and changed, field by field. _Since 0.61.0._
- [`scene.export_usd`](commands/scene.md#sceneexport_usd-modifies-state): Write the open scene, or a scene or prefab file, as USD (.usda with textures, or .usdz). _Since 0.77.0._
- [`scene.format`](commands/scene.md#sceneformat-modifies-state): Rewrite scene and prefab files in the canonical compact layout, without loading them.
- [`scene.get_entity`](commands/scene.md#sceneget_entity): Get one entity with every component field (including defaults and runtime values) and its revision.
- [`scene.import_ascii`](commands/scene.md#sceneimport_ascii-modifies-state): Build a Tilemap level and the objects standing on it (coins, enemies, spawn points) from ASCII rows and a legend.
- [`scene.import_map`](commands/scene.md#sceneimport_map-modifies-state): Import a Tiled (.tmx, .tmj) or LDtk (.ldtk) map into a scene file: Tilemap entities per layer, the objects as entities or prefab instances, collision and animation from the tilesets, LDtk auto-layer rules as Tilemap rules; importing an edited map again keeps what was changed in the engine. _Since 0.56.0._
- [`scene.list_entities`](commands/scene.md#scenelist_entities): List entities (id, name, tags, components, revision) with optional filters.
- [`scene.load`](commands/scene.md#sceneload-modifies-state): Replace the running scene with a scene file.
- [`scene.paste_entities`](commands/scene.md#scenepaste_entities-modifies-state): Create the entities of a scene.copy_entities text in the running world. _Since 0.30.0._
- [`scene.place_ascii`](commands/scene.md#sceneplace_ascii-modifies-state): Build a Tilemap level and the objects standing on it into the RUNNING world from ASCII rows and a legend; never writes a file. _Since 0.25.0._
- [`scene.preload`](commands/scene.md#scenepreload-modifies-state): Read a scene's files in the background, so a later scene.load waits for nothing. _Since 0.19.0._
- [`scene.reload`](commands/scene.md#scenereload-modifies-state): Reload the current scene from disk (discards runtime changes).
- [`scene.remove_component`](commands/scene.md#sceneremove_component-modifies-state): Remove a component from an entity.
- [`scene.save`](commands/scene.md#scenesave-modifies-state): Save the running world to a scene file (current scene path by default).
- [`scene.set_component`](commands/scene.md#sceneset_component-modifies-state): Add a component to an entity (if missing) and set the given fields.
- [`scene.set_components`](commands/scene.md#sceneset_components-modifies-state): Set fields of one component on several entities at once, all of them or none. _Since 0.84.0._
- [`scene.set_element`](commands/scene.md#sceneset_element-modifies-state): Set one element of an array field of a component. _Since 0.84.0._
- [`scene.set_parent`](commands/scene.md#sceneset_parent-modifies-state): Move an entity under another entity, or to the top level of the scene. _Since 0.2.0._
- [`scene.spawn`](commands/scene.md#scenespawn-modifies-state): Create an entity from entity JSON, or instantiate a prefab at a position.
- [`skin.auto_weights`](commands/scene.md#skinauto_weights-modifies-state): Write the skin's automatic weights out as explicit ones, to paint over with skin.set_weights. _Since 0.7.0._
- [`skin.bind`](commands/scene.md#skinbind-modifies-state): Skin a Sprite to bones: add the SpriteSkin, name its bones and bind it at the pose they have now. _Since 0.7.0._
- [`skin.set_weights`](commands/scene.md#skinset_weights-modifies-state): Paint the bone weights of chosen vertices: set, add or smooth. _Since 0.7.0._
- [`softbody.outline_from_sprite`](commands/scene.md#softbodyoutline_from_sprite-modifies-state): Trace a SoftBody2D outline around the opaque pixels of the entity's Sprite. _Since 0.75.0._
- [`spline.connect`](commands/scene.md#splineconnect-modifies-state): Join the ends of 2 to 6 splines at one point and add the junction that fills the gap. _Since 0.65.0._
- [`spline.info`](commands/scene.md#splineinfo): The length, shape and bounds of the Spline on an entity. _Since 0.65.0._
- [`spline.nearest`](commands/scene.md#splinenearest): The point of a Spline nearest to a point. _Since 0.65.0._
- [`spline.sample`](commands/scene.md#splinesample): Places and frames along a Spline: by distance, a list of distances, or every `step` metres. _Since 0.65.0._
- [`tilemap.apply_rules`](commands/scene.md#tilemapapply_rules-modifies-state): Dress a Tilemap from its logic layer: evaluate Tilemap.rules over the whole map or a rectangle. _Since 0.56.0._
- [`tilemap.cell_at`](commands/scene.md#tilemapcell_at): The cell of a Tilemap under a world point (orthogonal squares or isometric diamonds). _Since 0.3.0._
- [`tilemap.cell_to_world`](commands/scene.md#tilemapcell_to_world): The world position of the centre of a Tilemap cell (orthogonal squares or isometric diamonds). _Since 0.3.0._
- [`tilemap.check_rules`](commands/scene.md#tilemapcheck_rules): Check the rules of a Tilemap: what is wrong in them and what they never do. _Since 0.56.0._
- [`tilemap.copy`](commands/scene.md#tilemapcopy): Read a rectangle of a Tilemap as a block that tilemap.stamp can write elsewhere. _Since 0.56.0._
- [`tilemap.fill`](commands/scene.md#tilemapfill-modifies-state): Fill a rectangle, or the connected region around a cell, of a Tilemap with a tile or logic value. _Since 0.56.0._
- [`tilemap.fov`](commands/scene.md#tilemapfov-modifies-state): Field of view on a Tilemap: which cells a viewer sees, with walls that block, and optional fog-of-war memory. _Since 0.71.0._
- [`tilemap.from_map`](commands/scene.md#tilemapfrom_map-modifies-state): Fill a Tilemap with a 2D overworld made from a painted map: a biome per cell, painted as autotile terrains. _Since 0.68.0._
- [`tilemap.generate`](commands/scene.md#tilemapgenerate-modifies-state): Generate a level from an example with Wave Function Collapse: a grid that only contains the patterns of the sample. _Since 0.17.0._
- [`tilemap.generate_cancel`](commands/scene.md#tilemapgenerate_cancel-modifies-state): Drop a generation started with tilemap.generate_start and free its memory. _Since 0.17.0._
- [`tilemap.generate_start`](commands/scene.md#tilemapgenerate_start-modifies-state): Check the arguments of tilemap.generate and start a generation that you advance yourself with tilemap.generate_step. _Since 0.17.0._
- [`tilemap.generate_step`](commands/scene.md#tilemapgenerate_step-modifies-state): Advance a generation started with tilemap.generate_start by a bounded amount of work. _Since 0.17.0._
- [`tilemap.line_of_sight`](commands/scene.md#tilemapline_of_sight): Can one cell of a Tilemap see another? Returns visible, the cells on the line and the first cell in the way. _Since 0.71.0._
- [`tilemap.paint_terrain`](commands/scene.md#tilemappaint_terrain-modifies-state): Paint (or erase) a terrain on a Tilemap's cells and re-tile the cells around them with its autotile rules. _Since 0.16.0._
- [`tilemap.retile`](commands/scene.md#tilemapretile-modifies-state): Re-tile every terrain cell of a Tilemap from its neighbours. _Since 0.16.0._
- [`tilemap.rewrite`](commands/scene.md#tilemaprewrite-modifies-state): Rewrite a grid of logic values with the rules of a rewrite document (a cave smoothed, a river grown, a dungeon dressed). _Since 0.71.0._
- [`tilemap.set_terrains`](commands/scene.md#tilemapset_terrains-modifies-state): Set a Tilemap's autotile rules from a list or a rules file (as image.tileset.build writes them). _Since 0.16.0._
- [`tilemap.set_tile`](commands/scene.md#tilemapset_tile-modifies-state): Change one tile of a Tilemap in the running scene, in place. _Since 0.3.0._
- [`tilemap.set_tiles`](commands/scene.md#tilemapset_tiles-modifies-state): Write a list of cells of a Tilemap in one step (a brush stroke): tiles or logic values. _Since 0.56.0._
- [`tilemap.stamp`](commands/scene.md#tilemapstamp-modifies-state): Write a block of tiles (or logic values) into a Tilemap, optionally flipped or rotated. _Since 0.56.0._
- [`tilemap.terrains`](commands/scene.md#tilemapterrains): The autotile rules of a Tilemap: its terrains, their slots and how many cells belong to each. _Since 0.16.0._
- [`timeofday.evaluate`](commands/scene.md#timeofdayevaluate): What the TimeOfDay gives at an hour: sun and moon, light colours, ambient, fog, stars. _Since 0.64.0._
- [`vehicle.apply_preset`](commands/scene.md#vehicleapply_preset-modifies-state): Tune a vehicle with a preset and a feel. _Since 0.80.0._
- [`vehicle.create`](commands/scene.md#vehiclecreate-modifies-state): Make a car, boat or aircraft out of a model, out of an entity's parts or out of simple shapes. _Since 0.80.0._
- [`voxel.add_frame`](commands/scene.md#voxeladd_frame-modifies-state): Add an animation frame to a voxel document: empty, or a copy of another frame. _Since 0.72.0._
- [`voxel.add_layer`](commands/scene.md#voxeladd_layer-modifies-state): Add an empty layer to a voxel document (in every frame). _Since 0.72.0._
- [`voxel.boolean`](commands/scene.md#voxelboolean-modifies-state): Combine another voxel document into a layer: union, subtract or intersect. _Since 0.72.0._
- [`voxel.box`](commands/scene.md#voxelbox-modifies-state): Fill the box between two cells (both inclusive) with a colour. _Since 0.72.0._
- [`voxel.check`](commands/scene.md#voxelcheck): Check a voxel document and list its problems with the fix. _Since 0.72.0._
- [`voxel.create`](commands/scene.md#voxelcreate-modifies-state): Write a new voxel document (*.voxel.json): an empty grid, one layer and one frame. _Since 0.72.0._
- [`voxel.extrude_face`](commands/scene.md#voxelextrude_face-modifies-state): Push out or cut in the connected face of a filled cell (the face tool). _Since 0.72.0._
- [`voxel.fill`](commands/scene.md#voxelfill-modifies-state): Flood fill: recolour the connected cells that hold the same value as the start cell. _Since 0.72.0._
- [`voxel.from_heightmap`](commands/scene.md#voxelfrom_heightmap-modifies-state): Raise columns from a picture: brighter pixels make taller columns. _Since 0.72.0._
- [`voxel.from_model`](commands/scene.md#voxelfrom_model-modifies-state): Voxelise a glTF model into a new voxel document, with its colours. _Since 0.72.0._
- [`voxel.info`](commands/scene.md#voxelinfo): Read a voxel document: size, palette, layers, frames and how many cells use each colour. _Since 0.72.0._
- [`voxel.mirror`](commands/scene.md#voxelmirror-modifies-state): Mirror a layer along an axis: copy one half onto the other, or flip it. _Since 0.72.0._
- [`voxel.paint`](commands/scene.md#voxelpaint-modifies-state): Recolour filled cells (never adds a cell) inside a box, a sphere or a list of cells. _Since 0.72.0._
- [`voxel.remove_frame`](commands/scene.md#voxelremove_frame-modifies-state): Remove an animation frame (with its cells in every layer) from a voxel document. _Since 0.72.0._
- [`voxel.remove_layer`](commands/scene.md#voxelremove_layer-modifies-state): Remove a layer (with its cells in every frame) from a voxel document. _Since 0.72.0._
- [`voxel.replace_color`](commands/scene.md#voxelreplace_color-modifies-state): Change every cell of one palette index to another index (0 removes them). _Since 0.72.0._
- [`voxel.resize`](commands/scene.md#voxelresize-modifies-state): Change the size of a voxel document: cut or pad every layer and frame, keeping the cells on a side. _Since 0.72.0._
- [`voxel.restore`](commands/scene.md#voxelrestore-modifies-state): Put back a voxel document edit: run the `restore` another voxel command returned. _Since 0.72.0._
- [`voxel.set`](commands/scene.md#voxelset-modifies-state): Write a list of cells of a voxel document. _Since 0.72.0._
- [`voxel.set_frame`](commands/scene.md#voxelset_frame-modifies-state): Change the duration of an animation frame of a voxel document. _Since 0.72.0._
- [`voxel.set_info`](commands/scene.md#voxelset_info-modifies-state): Change the voxel size or the pivot of a voxel document. _Since 0.72.0._
- [`voxel.set_layer`](commands/scene.md#voxelset_layer-modifies-state): Rename a layer of a voxel document or show or hide it. _Since 0.72.0._
- [`voxel.set_palette`](commands/scene.md#voxelset_palette-modifies-state): Set palette colours and colour properties (emissive, roughness, metalness, transparency). _Since 0.72.0._
- [`voxel.sphere`](commands/scene.md#voxelsphere-modifies-state): Fill the cells within a radius of a centre cell with a colour. _Since 0.72.0._
- [`water.add_lake`](commands/scene.md#wateradd_lake-modifies-state): Make a lake or pond: a rectangle of water at a height. _Since 0.66.0._
- [`water.add_ocean`](commands/scene.md#wateradd_ocean-modifies-state): Make the ocean: one infinite sea per scene, driven by the wind. _Since 0.66.0._
- [`water.add_river`](commands/scene.md#wateradd_river-modifies-state): Make a river along a Spline: a Water bound to it and, on a Terrain, a carved bed. _Since 0.66.0._
- [`water.ripple`](commands/scene.md#waterripple-modifies-state): Make a ripple on a 3D Water at a world point: a dropped stone, a drop, a fish, an oar. Visual only. _Since 0.66.0._
- [`water.sample`](commands/scene.md#watersample): Where is the water surface at a world point? Height, depth, normal and current of the Water components, waves included. _Since 0.66.0._
- [`weather.covered`](commands/scene.md#weathercovered): Is a world point under a roof? Read from the cover map of the weather's precipitation. _Since 0.64.0._
- [`weather.create`](commands/scene.md#weathercreate-modifies-state): Write a new weather state file (*.weather.json) that starts from a built-in state. _Since 0.64.0._
- [`worldmap.create`](commands/scene.md#worldmapcreate-modifies-state): Write a new world map file (*.worldmap.json) and, without `elevation`, a blank elevation picture. _Since 0.68.0._

### [screen](commands/screen.md)

- [`screen.set_safe_area`](commands/screen.md#screenset_safe_area-modifies-state): Pretend the device has a notch, rounded corners or system bars (a notched phone, headless). _Since 0.2.0._

### [script](commands/script.md)

- [`script.errors`](commands/script.md#scripterrors): List script errors (load/runtime) and scene load problems.
- [`script.eval`](commands/script.md#scripteval-modifies-state): Evaluate JavaScript in the running game context (REPL) and return the value, or call an exported function of a module.
- [`script.reload`](commands/script.md#scriptreload-modifies-state): Re-import script modules edited on disk and restart the behaviours (the world is kept).
- [`script.symbolicate`](commands/script.md#scriptsymbolicate): Turn a stack trace from a shipped game back into files and lines, with the export's script map. _Since 0.43.0._
- [`script.trace`](commands/script.md#scripttrace): Debug scripts: run the game headless and record the stack, locals and watch expressions each time chosen lines run. _Since 0.2.0._
- [`storage.clear`](commands/script.md#storageclear-modifies-state): Delete one storage key (`key`) or all of them (`all`) from the game's memory and from the save folder. _Since 0.4.0._
- [`storage.list`](commands/script.md#storagelist): List the keys of the game's save storage (storage.set): the ones the running game holds and the key files in the save folder. _Since 0.4.0._

### [setup](commands/setup.md)

- [`setup.install`](commands/setup.md#setupinstall-modifies-state): Install what an export needs: the Android JDK + SDK, the players of other platforms, CMake, the AppImage tools, sokol-shdc, the VS Code debugger extension, ffmpeg, the app launcher, the DirectStorage DLLs, the NVIDIA Streamline, Intel XeSS and AMD FidelityFX DLLs (or open Xcode's App Store page). _Since 0.1.4._
- [`setup.status`](commands/setup.md#setupstatus-modifies-state): Check what this computer has for exporting: the Android JDK and SDK, the players of other platforms, CMake, Xcode, the AppImage tools, sokol-shdc, the VS Code debugger extension, ffmpeg, the FactorIA app launcher, the DirectStorage DLLs of Windows games, the vendor SDKs (NVIDIA Streamline, Intel XeSS, AMD FidelityFX) a Windows game ships with. _Since 0.1.4._

### [shader](commands/shader.md)

- [`shader.compile`](commands/shader.md#shadercompile-modifies-state): Compile a custom material's GLSL snippet for the dialects of some platforms and report errors with file, line and fixes. _Since 0.2.0._

### [sign](commands/sign.md)

- [`sign.macos`](commands/sign.md#signmacos-modifies-state): Sign, notarize and staple the exported macOS app (Developer ID), or sandbox and sign it as a .pkg for the Mac App Store. _Since 0.2.0._
- [`sign.windows`](commands/sign.md#signwindows-modifies-state): Sign the Windows MSIX package (and the exe) with a code-signing certificate, to install it outside the Microsoft Store. _Since 0.3.0._

### [skills](commands/skills.md)

- [`skills.list`](commands/skills.md#skillslist): List the skills (topic guides) available to a role: name, description, where each lives. _Since 0.11.0._
- [`skills.new`](commands/skills.md#skillsnew-modifies-state): Create a skill: skills/<name>/SKILL.md in the project (or in ~/.factoria/skills). _Since 0.11.0._
- [`skills.read`](commands/skills.md#skillsread): Read a skill: its SKILL.md instructions, or another file of the skill. _Since 0.11.0._

### [ui](commands/ui.md)

- [`ui.caption`](commands/ui.md#uicaption-modifies-state): Show a subtitle line on the Captions component for a few seconds. _Since 0.2.0._
- [`ui.check_layout`](commands/ui.md#uicheck_layout-modifies-state): Load each screen in each language and text size and list every text that overflows its box, overlaps another text or leaves the screen. _Since 0.2.0._
- [`ui.clear_captions`](commands/ui.md#uiclear_captions-modifies-state): Remove every subtitle from the screen now. _Since 0.2.0._
- [`ui.force_touch`](commands/ui.md#uiforce_touch-modifies-state): Show the touch interface on a desktop: the touch-only controls are drawn and the last input device reads touch. _Since 0.23.0._
- [`ui.lint`](commands/ui.md#uilint): Find the generic look in game menus: default font, one text size, identical buttons, low contrast, uneven spacing, colours outside the palette. _Since 0.53.0._
- [`ui.reset_layout_positions`](commands/ui.md#uireset_layout_positions-modifies-state): Migrate a scene saved before 0.30: set Transform.position x and y to 0 on the laid-out children whose position holds the old layout result. _Since 0.30.0._
- [`ui.set_mirror_rtl`](commands/ui.md#uiset_mirror_rtl-modifies-state): Turn the mirroring of the screen-space UI in a right-to-left language on or off. _Since 0.3.0._
- [`ui.set_scale`](commands/ui.md#uiset_scale-modifies-state): Set the interface scale: every screen-space widget and Text gets bigger or smaller. _Since 0.3.0._
- [`ui.set_slider`](commands/ui.md#uiset_slider-modifies-state): Set a Slider the way a drag does: clamped, snapped to step, and ui.change is sent. _Since 0.3.0._
- [`ui.set_text_scale`](commands/ui.md#uiset_text_scale-modifies-state): Set the text size option: screen-space Text and the labels of UI widgets get bigger or smaller. _Since 0.2.0._
- [`ui.speak`](commands/ui.md#uispeak-modifies-state): Say a line aloud with the system's text to speech (or record it, headless). _Since 0.2.0._
- [`ui.state`](commands/ui.md#uistate): List the UI widgets on screen (Panel, Button, Toggle, Slider, TextField, ScrollList, TouchStick, TouchButton, and screen-space Text) and which has focus. _Since 0.1.6._
- [`ui.stop_speaking`](commands/ui.md#uistop_speaking-modifies-state): Stop what is being said by ui.speak and drop the queued lines. _Since 0.2.0._

### [world](commands/world.md)

- [`foliage.clear`](commands/world.md#foliageclear-modifies-state): Remove every instance of a Foliage, or those in a rectangle. _Since 0.35.0._
- [`foliage.cut_cards`](commands/world.md#foliagecut_cards-modifies-state): Replace the quads of the foliage cards of a .glb by a mesh cut to the picture's alpha. _Since 0.67.0._
- [`foliage.pack_atlas`](commands/world.md#foliagepack_atlas-modifies-state): Pack the leaf and grass textures of the scene's Foliage species into one atlas and report the draw calls saved. _Since 0.67.0._
- [`foliage.paint`](commands/world.md#foliagepaint-modifies-state): Add or remove foliage instances by hand in a circle on the ground. _Since 0.35.0._
- [`foliage.paint_wind`](commands/world.md#foliagepaint_wind-modifies-state): Paint where the wind blows on a Foliage: a low resolution mask the plants' sway is multiplied by. _Since 0.67.0._
- [`foliage.redo`](commands/world.md#foliageredo-modifies-state): Redo the foliage edit the last foliage.undo took back. _Since 0.35.0._
- [`foliage.scatter`](commands/world.md#foliagescatter-modifies-state): Fill a Foliage's instances by a ScatterRule over a terrain, deterministically. _Since 0.35.0._
- [`foliage.undo`](commands/world.md#foliageundo-modifies-state): Undo the last foliage.scatter, foliage.paint or foliage.clear of a Foliage. _Since 0.35.0._
- [`terrain.apply_spline`](commands/world.md#terrainapply_spline-modifies-state): Flatten a Terrain under a Spline (a road) or carve a bed into it (a river), with a falloff; optionally paint a layer and clear foliage. _Since 0.65.0._
- [`terrain.create`](commands/world.md#terraincreate-modifies-state): Create a Terrain entity with a new flat 16-bit heightmap file, or one that imports a heightmap. _Since 0.35.0._
- [`terrain.from_map`](commands/world.md#terrainfrom_map-modifies-state): Build a whole 3D world from a painted map: heights with detail, biome paint, rivers, lakes and scatter rules. _Since 0.68.0._
- [`terrain.generate`](commands/world.md#terraingenerate-modifies-state): Fill a Terrain's heightmap with seeded procedural noise and optional erosion (one undo step). _Since 0.35.0._
- [`terrain.holes`](commands/world.md#terrainholes-modifies-state): Cut or fill holes (caves, tunnels) in a Terrain with a circle brush (live, one undo step). _Since 0.35.0._
- [`terrain.paint`](commands/world.md#terrainpaint-modifies-state): Paint a material layer of a Terrain with a brush (splat maps, live, one undo step). _Since 0.35.0._
- [`terrain.redo`](commands/world.md#terrainredo-modifies-state): Redo the terrain edit the last terrain.undo took back. _Since 0.35.0._
- [`terrain.remove_spline`](commands/world.md#terrainremove_spline-modifies-state): Take a spline's modifier off a Terrain: the ground (and the foliage it cleared) comes back. _Since 0.65.0._
- [`terrain.save`](commands/world.md#terrainsave-modifies-state): Write the edited files of one Terrain, or of every Terrain, to the project. _Since 0.35.0._
- [`terrain.sculpt`](commands/world.md#terrainsculpt-modifies-state): Raise, lower, smooth or flatten the heights of a Terrain with a brush (live, one undo step). _Since 0.35.0._
- [`terrain.undo`](commands/world.md#terrainundo-modifies-state): Undo the last terrain edit of a Terrain (one command's worth of heights, holes and splat maps). _Since 0.35.0._
- [`tilemap.split_cells`](commands/world.md#tilemapsplit_cells-modifies-state): Cut the Tilemap of a scene into a streamed 2D world: one chunk scene per cell and an index. _Since 0.35.0._
- [`world.absolute_position`](commands/world.md#worldabsolute_position): Read an entity's position in double precision: the floating origin plus its local position. _Since 0.35.0._
- [`world.bake_cell_hlods`](commands/world.md#worldbake_cell_hlods-modifies-state): Bake the HLOD proxy of every cell of a streamed world and name it in the world index. _Since 0.35.0._
- [`world.bake_hlod`](commands/world.md#worldbake_hlod-modifies-state): Bake the HLOD proxy of an entity: one simplified mesh that stands for everything under it. _Since 0.35.0._
- [`world.cells`](commands/world.md#worldcells): List the cells of the streamed world and which are loaded. _Since 0.35.0._
- [`world.merge_cells`](commands/world.md#worldmerge_cells-modifies-state): Merge the cells of a streamed world back into one scene file. _Since 0.35.0._
- [`world.origin`](commands/world.md#worldorigin): Read the floating origin: where the world's origin is, in double precision. _Since 0.35.0._
- [`world.rebase`](commands/world.md#worldrebase-modifies-state): Move the floating origin now, shifting every entity so the camera is near (0, 0, 0) again. _Since 0.35.0._
- [`world.split_cells`](commands/world.md#worldsplit_cells-modifies-state): Cut a scene into a streamed world: an index, one scene per cell and a persistent scene. _Since 0.35.0._
- [`world.stream_status`](commands/world.md#worldstream_status): Read what the world streaming is doing: loads in flight, budget, cells loaded. _Since 0.35.0._

### [xr](commands/xr.md)

- [`xr.anchor`](commands/xr.md#xranchor-modifies-state): The game's anchors: list them, or create, save, load and remove one. _Since 0.82.0._
- [`xr.info`](commands/xr.md#xrinfo): Whether a headset runtime (OpenXR) is installed, what it and the headset offer, and the game's session. _Since 0.82.0._
- [`xr.recenter`](commands/xr.md#xrrecenter-modifies-state): Make where the player stands and looks the centre. _Since 0.82.0._
- [`xr.simulate`](commands/xr.md#xrsimulate-modifies-state): A headset without a headset: put its head somewhere, walk it, change its state. _Since 0.82.0._
- [`xr.start`](commands/xr.md#xrstart-modifies-state): Start a session with the machine's headset. _Since 0.82.0._
- [`xr.stop`](commands/xr.md#xrstop-modifies-state): End the headset session (real or simulated). _Since 0.82.0._

