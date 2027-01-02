// Built-in components. Components are PLAIN DATA; behaviour lives in systems
// (fa_render, fa_physics, fa_audio, fa_script). Every field here is reflected
// in register_builtin_components() (components.cpp) with documentation — keep
// the doc strings there in sync when adding fields.
//
// JSON names: component = struct name ("Sprite"), field = camelCase member.
// Units: 2D world units are design-resolution pixels by default (a 2D camera
// with orthoSize 0 shows exactly the design resolution). 3D units are meters.
// Angles are degrees. Colors are linear 0..1 RGBA.
#pragma once

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <memory>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/typed_array.h"
#include "fa/core/types.h"
#include "fa/core/utf8.h"
#include "fa/scene/components_world.h"
#include "fa/scene/skeleton.h"

namespace fa {

class TypeRegistry;

// ---------------------------------------------------------------- core ----
// Present on every entity (added by World::create). Not listed under
// "components" in scene JSON: its fields are the entity's top-level keys
// (id, name, tags, active).
struct EntityInfo {
    std::string id;                 // stable string id, unique per world ("player", "enemy_3")
    std::string name;               // display name (not unique)
    std::vector<std::string> tags;  // free-form labels: "enemy", "pickup"...
    bool active = true;             // inactive entities (and their children) are skipped by all systems
    // Not serialized and not reflected: set on entities a script created at runtime (world.spawn, world.spawnPrefab).
    // scene.save leaves them out unless asked (SaveSceneOptions::includeSpawned), because the script builds them again.
    bool scriptSpawned = false;
    // Not serialized and not reflected: true on the root entity of a streamed cell (engine/runtime world_streamer.h). The cell's
    // content is its own file: scene.save and snapshots leave the whole subtree out. (The editor shows the cells apart from the scene in its Cells section.)
    bool streamedCell = false;
    // Not serialized and not reflected: true on the entity the streamer makes to draw the HLOD proxy of a streamed cell that is not loaded
    // (engine/runtime world_streamer.h, M75 P1e). It is transient: scene.save and snapshots leave it out, the streamer makes and
    // destroys it, and the renderer counts its mesh in renderStats.hlodProxies. The same flag marks the child sprites that
    // update_character_appearance makes for the slots of a CharacterAppearance: transient, never saved, never listed.
    bool streamedProxy = false;
    // Not serialized and not reflected: where the entity came from when a prefab made it. `prefab` is the project-relative
    // path of the prefab on the ROOT of an instance (a scene entry {"prefab": ...}, scene.spawn or instantiate_prefab) and
    // empty everywhere else. `fromPrefab` is true on the root of an instance and on every entity the prefab's own content
    // made (its children, nested prefabs too), false on a child that was added under the instance afterwards. scene.save
    // uses them to write the instance as {prefab, only the differences} instead of expanding it (docs/AI_GUIDE.md, section 6).
    std::string prefab;
    bool fromPrefab = false;
};

// Present on every entity (added by World::create).
struct Transform {
    Vec3 position{0, 0, 0};  // local position (relative to parent)
    Vec3 rotation{0, 0, 0};  // local euler degrees (pitch x, yaw y, roll z); 2D uses z
    Vec3 scale{1, 1, 1};     // local scale
};

// --------------------------------------------------------------- camera ---
enum class Projection : std::int32_t { Orthographic, Perspective };
// Accessibility filter, the last post-process of the frame (PostProcess.colorFilterMode).
enum class ColorFilter : std::int32_t { None, Greyscale, HighContrast, Protanopia, Deuteranopia, Tritanopia };
// Camera.lighting: Scene = the lights, ambient light, environment and fog of the scene; Studio = the camera's own key, fill and
// rim lights (see Camera::studioIntensity).
enum class CameraLighting : std::int32_t { Scene, Studio };
// Camera.viewportSpace: which rectangle the fractions of Camera.viewport count.
enum class ViewportSpace : std::int32_t { Screen, Design };
struct Camera {
    Projection projection = Projection::Orthographic;
    float fov = 60.0f;  // perspective: vertical field of view (degrees)
    float orthoSize =
        0.0f;  // orthographic: half of the visible height in world units; 0 = design height / 2 (pixel perfect)
    float nearPlane = 0.1f;    // perspective near clip (orthographic uses -1000)
    float farPlane = 1000.0f;  // far clip (orthographic uses +1000)
    Color clearColor{0.08f, 0.08f, 0.12f, 1.0f};
    bool clear =
        true;  // clear this camera's rectangle before it draws (the first camera also clears what no viewport covers)
    bool primary = true;  // every active primary camera renders, each into its viewport
    std::int32_t depth =
        0;  // cameras render in ascending depth order: the lowest is "the" camera (camera.main, post effects)
    // The rectangle of the screen this camera draws into, normalized [x, y, width, height] with (0, 0) the TOP-LEFT corner of
    // the screen and +Y down (like screen space and design pixels): [0, 0, 1, 1] is the whole screen (default), [0, 0, 0.5, 1]
    // the left half, [0.5, 0.5, 0.5, 0.5] the bottom-right quarter. See camera_viewport_problem().
    Rect viewport{0, 0, 1, 1};
    // Which rectangle the fractions of `viewport` count: Screen = the whole game target (the design resolution, grown by the
    // Expand scale mode; the letterbox bars of a window with another shape are outside it); Design = the design resolution
    // (display.designWidth x designHeight) from the top-left corner, which is where a UI laid out from anchor [0, 0] sits.
    ViewportSpace viewportSpace = ViewportSpace::Screen;
    // Scene = lit by the scene (lights, SceneSettings.ambientLight, sky, fog); Studio = lit by a studio rig that follows this
    // camera (a key, a fill and a rim light, a neutral ambient and environment, no sky, no fog), whatever the scene holds.
    CameraLighting lighting = CameraLighting::Scene;
    float studioIntensity = 1.0f;  // Studio only: multiplies the brightness of the rig
    // Render target: a name makes this camera draw into a texture of renderTargetSize pixels, live every frame, instead of the
    // screen. The texture is the id "target:<name>" (render_target_id), accepted wherever a texture path is. "" = the screen.
    std::string renderTarget;
    Vec2 renderTargetSize{1024, 1024};
    // Culling mask by entity tags (fa/scene/camera_mask.h): arrays of tag names. [] and [] = the camera draws everything.
    Json showTags =
        Json::array();  // non-empty: only entities that have one of these tags (or a parent that has) are drawn
    Json hideTags = Json::array();  // entities that have one of these tags (or a parent that has) are not drawn
    // false: this camera ignores the OcclusionArea / OcclusionPortal culling (a minimap, a top-down or editor-style view that sits
    // outside the building and must still see every room). The Occluders and the depth pyramid still apply.
    bool areaCulling = true;
};

// The texture id of the render target `name` ("target:book"): what MeshRenderer.texture, a material texture, Sprite.texture,
// Panel.texture and Button.icon take. render_target_name() is the reverse ("" when `id` is not a target id).
std::string render_target_id(const std::string& name);
std::string render_target_name(const std::string& id);
// "" when Camera.renderTarget / renderTargetSize are valid (an empty name is: the camera draws to the screen), else what is
// wrong, as the first half of an error message (the hint is the caller's). The size limit is the largest texture: 4096 px.
std::string camera_render_target_problem(const Camera& camera);
inline constexpr int kMaxRenderTargetSide = 4096;
// The pixel size of the texture a camera with Camera.renderTarget draws: renderTargetSize rounded; each side outside 1..4096 (or not
// a number) is clamped, and *clamped says so. The renderer and the pointer mapping (a click through the target) both use it.
void camera_render_target_pixels(const Camera& camera, int& width, int& height, bool* clamped = nullptr);

// "" when `viewport` is a valid Camera.viewport (x and y in 0..1, width and height above 0, x + width and y + height at most 1;
// a small tolerance for rounding), else what is wrong, as the first half of an error message (the hint is the caller's).
std::string camera_viewport_problem(const Rect& viewport);

// ------------------------------------------------------------------- 2D ---
enum class RenderSpace : std::int32_t { World, Screen };
// Screen space = UI/HUD: position is in design-resolution pixels with (0,0) at
// the TOP-LEFT and +Y DOWN; drawn after the world, unaffected by cameras.
// `anchor` (screen space only) picks the screen point the position is relative
// to: (0,0) top-left (default), (1,0) top-right, (0.5,0.5) center, (1,1)
// bottom-right — so HUDs stay glued to screen edges on any aspect ratio.
// `safeArea` (screen space only) makes the anchor name a point of the SAFE area instead of the whole screen: the screen
// minus the notch, rounded corners and system bars of a phone (World::safe_insets, screen.safeArea in scripts).

// How a 2D item is composited: alpha (default), additive (glow/neon, fire,
// lasers), multiply (shadows, tinting).
enum class BlendMode : std::int32_t { Alpha, Additive, Multiply };

// Start / End are the left / right edge in a left-to-right language and the right / left edge in a right-to-left one.
enum class Align : std::int32_t { Left, Center, Right, Start, End };

// Where a wrapped Text may start a new line inside a run of letters that have no spaces. Auto: Hangul breaks at spaces only
// (Korean), ideographs and kana between any two characters. Normal: Hangul between syllables too. KeepAll: Hangul and
// ideographs and kana at spaces only.
enum class WordBreak : std::int32_t { Auto, Normal, KeepAll };

// What one step of a Text reveal (Text.revealSpeed) is: a character (grapheme cluster), a word (a run between spaces; every
// ideograph and kana is a word) or a line (a line of the text as written, split at \n; wrapping by maxWidth does not split it).
enum class TextRevealUnit : std::int32_t { Character, Word, Line };
// How a character looks while it appears. None: it is there from its moment on. Fade: its alpha rises. Pop: it grows from nothing
// and overshoots its size a little. SlideUp / SlideDown: it rises from below / drops from above into its place while it fades in.
enum class TextRevealStyle : std::int32_t { None, Fade, Pop, SlideUp, SlideDown };

// The base direction of a Text paragraph. Auto: the first strong character decides (Unicode bidi), except that a Text with a
// localization key takes the language's direction. Ltr / Rtl: the paragraph runs that way whatever its first letter is.
enum class TextDirection : std::int32_t { Auto, Ltr, Rtl };

// The most GPU instances one MeshRenderer or Sprite draws (MeshRenderer.instances, Sprite.instances).
inline constexpr std::int32_t kMaxMeshInstances = 1 << 24;

// Where the normals of a lit sprite come from (Sprite.normalFrom).
enum class SpriteNormalFrom : std::int32_t { File, Sprite, Height };
struct Sprite {
    std::string texture;      // asset path; "" draws a solid quad of `color`
    Rect region{0, 0, 0, 0};  // source rect in texture pixels (top-left origin); 0 size = whole texture
    Vec2 size{0, 0};          // size in world units; 0 = region/texture pixel size
    Vec2 pivot{0.5f, 0.5f};   // 0,0 = bottom-left, 1,1 = top-right
    Color color{1, 1, 1, 1};  // tint multiplied with the texture
    bool flipX = false;
    bool flipY = false;
    std::int32_t layer =
        0;  // draw order: higher layers draw on top; ties sort by position.y (lower y on top), then by kind and creation
    RenderSpace space = RenderSpace::World;
    bool pixelArt = true;  // nearest-neighbour filtering when true, linear otherwise
    BlendMode blend = BlendMode::Alpha;
    Vec2 anchor{0, 0};      // screen space only: screen point the position is relative to (see above)
    bool safeArea = false;  // screen space only: the anchor names a point of the safe area (see above)
    Vec4 slice{0, 0, 0,
               0};     // 9-slice borders in texture pixels [left, top, right, bottom] (0 = stretch the whole region)
    bool lit = false;  // world space only: shaded by Light2D entities and SceneSettings.ambientLight
    std::string normalMap;  // tangent-space normal map with the same layout as `texture` ("" = flat); needs lit
    // M74: emission, light layers, rim light and generated normals.
    Color emissive{0, 0, 0,
                   1};  // light the sprite gives out (colour 0..1, HDR strength is emissiveIntensity); black = none
    float emissiveIntensity = 1.0f;
    std::string emissiveMap;       // texture laid out like `texture`: where the sprite glows ("" = whole sprite)
    std::int32_t lightLayers = 1;  // bit mask of the Light2D.lightLayers that light this sprite (bit 0 = 1)
    Color rimColor{1, 1, 1, 1};    // colour of the rim light
    float rimIntensity = 0.0f;     // 0 = no rim light
    float rimWidth = 0.1f;         // width of the rim as a fraction of the sprite's size
    SpriteNormalFrom normalFrom = SpriteNormalFrom::File;
    std::string heightMap;        // grey image the normals are made from with normalFrom height
    float normalStrength = 1.0f;  // relief of a generated normal map
    Vec2 skew{
        0,
        0};  // shear in degrees [x, y] about the pivot: x leans the top edge sideways, y tilts the right edge up/down
    std::int32_t meshColumns =
        0;  // > 0 with meshRows > 0: the sprite is a grid of this many cells across (a deformable sprite)
    std::int32_t meshRows = 0;  // > 0 with meshColumns > 0: grid cells down
    // grid sprites: [dx, dy, ...] per grid vertex, row-major from the TOP row, local units (+y up)
    ArrayF32 vertexOffsets;
    // grid sprites: [r, g, b, a, ...] per grid vertex (same order), multiplied with `color`
    ArrayF32 vertexColors;
    std::string material;  // "" = the built-in look; else a *.material.json of kind "sprite" (docs/SHADERS.md)
    Json materialParams =
        Json::object();  // per-entity overrides of the material's params, as MeshRenderer.materialParams
    std::int32_t instances =
        0;  // 0 = the sprite's one quad; N > 0 = N quads in ONE draw, placed by the material's vertex() from its compute buffers
    float reactive =
        -1.0f;  // -1 = by blend (Additive 1, others 0); 0..1 (M76): trusted over the history of the temporal antialiasing / upscaler
    std::int32_t cutBudget =
        0;  // M111: 0 = the sprite's quad; N >= 4 = a polygon of up to N vertices around the picture's opaque pixels (docs/rendering/RENDERING_PASSES.md, "Sprites cut to the silhouette")
};

// How a Billboard turns toward the camera (Billboard.mode).
enum class BillboardMode : std::int32_t { None, Spherical, Cylindrical };

// M109: puts the Sprite of the same entity in a 3D scene as a lit, shadow-casting, depth-tested cutout. The renderer draws it
// through the mesh pipeline (a quad with an alpha cutout), so the 3D Lights (ambient, sun with its shadows, point and spot)
// light it and it casts a shadow of its alpha shape; the Sprite then no longer draws in the 2D pass.
struct Billboard {
    BillboardMode mode = BillboardMode::
        Cylindrical;  // none: the Transform's own plane; spherical: faces the camera; cylindrical: turns about Y only
    float alphaCutoff = 0.5f;    // texels with alpha below this are not drawn and cast no shadow (0..1)
    bool castShadows = true;     // the sprite's alpha shape shadows the scene
    bool receiveShadows = true;  // the sprite is darkened by the shadows of the scene
    bool unlit = false;          // ignore the lights: the texture colour as it is
    float pixelsPerUnit = 100;   // world size of a sprite whose Sprite.size is 0: its region in pixels divided by this
};

// M107: a 2D object built from slices, like the pages of a book seen from above: the slice sheet is cut into `slices` equal
// cells (cell 0, the bottom slice, first) and the renderer draws each cell as one quad, every slice `spacing` world units
// above the one below along the screen's up axis (the world's +Y, before the entity's rotation), so a turning stack looks
// like a solid. One draw item, sorted by the position of its base like a Sprite. Fields named like those of Sprite mean the
// same. The renderer draws it (scene2d.cpp); sprite_stack.h holds the layout both it and entity.bounds() read.
struct SpriteStack {
    std::string texture;       // asset path of the slice sheet; "" draws solid slices of `color`
    std::string normalMap;     // optional sheet with the same layout as `texture`; needs lit
    std::int32_t slices = 8;   // 1..256: how many cells the sheet holds, bottom slice first
    std::int32_t columns = 0;  // cells per row of the sheet; 0 = every slice in one row
    float spacing = 0.0f;      // world units each slice sits above the one below; 0 = one texel at the sheet's pixels
    Vec2 size{0, 0};           // world size of one slice; 0 = the cell's size in pixels
    Vec2 pivot{0.5f, 0.0f};    // anchor inside a slice: 0,0 = bottom-left, 1,1 = top-right; of the BOTTOM slice
    Color color{1, 1, 1, 1};   // tint multiplied with the texture
    bool flipX = false;
    bool flipY = false;
    std::int32_t layer =
        0;  // draw order: higher layers draw on top; ties sort by position.y (lower y on top) then creation
    bool pixelArt = true;          // nearest-neighbour filtering when true, linear otherwise
    bool lit = false;              // shaded by Light2D entities and SceneSettings.ambientLight
    std::int32_t lightLayers = 1;  // bit mask of the Light2D.lightLayers that light this stack (bit 0 = 1)
};

// The runtime state of one VoxelVolume (fa/scene/voxel_volume.h: the loaded document, the dirty chunks, the chunk meshes and the
// meshing jobs in flight). Not reflected, not saved, not part of the state hash. Like TileEditLog, a copy (construction or
// assignment) starts EMPTY, because the state describes one entity's cells and the copy is a new volume, and a move keeps it,
// because the scene pool relocates components by moving them.
struct VoxelRuntime;
struct VoxelRuntimeSlot {
    std::unique_ptr<VoxelRuntime> state;
    VoxelRuntimeSlot();
    ~VoxelRuntimeSlot();
    VoxelRuntimeSlot(const VoxelRuntimeSlot&);
    VoxelRuntimeSlot& operator=(const VoxelRuntimeSlot&);
    VoxelRuntimeSlot(VoxelRuntimeSlot&&) noexcept;
    VoxelRuntimeSlot& operator=(VoxelRuntimeSlot&&) noexcept;
};

// M107: a grid of cubes (a voxel model) drawn in 3D, which a game can dig into. It shows the `*.voxel.json` named by
// `document` (the format and the commands that edit it: fa/scene/voxel_doc.h). Its own cells live in `voxels`: empty = the
// volume shows its document and the scene file stores only the path; the first edit by the game copies the document's frame
// into `voxels` and `size*`, and from then on those cells are saved with the scene. The meshing, drawing, collision and the
// scripts are 107.3d and 107.3e; this struct holds the data and the runtime slot of voxel_volume.h.
struct VoxelVolume {
    std::string document;    // project path of a *.voxel.json
    std::int32_t frame = 0;  // which frame of the document shows (0-based; out of range = the last)
    float voxelSize = 0.0f;  // world units per cell side; 0 = the document's
    bool smooth = false;     // true: marching cubes round the surface instead of showing blocks
    bool collision = false;  // true: static box colliders (a greedy cover of the solid cells) per chunk
    bool castShadows = true;
    ArrayF32
        lodDistances;  // camera distances (metres, ascending) from which the volume is drawn at half, a quarter... of the detail
    std::int32_t sizeX = 0;  // cells along x of `voxels`; 0 with `voxels` empty
    std::int32_t sizeY = 0;
    std::int32_t sizeZ = 0;
    ArrayU8
        voxels;  // sizeX * sizeY * sizeZ palette indices (0 = empty) in the ORDER of voxel_grid.h: x + sizeX * (z + sizeZ * y)
    // Runtime, not reflected: voxel_volume_update() (fa/scene/voxel_volume.h) keeps its document, dirty chunks and meshes here.
    VoxelRuntimeSlot runtime;
};

// The runtime state of one LevelGeometry (fa/scene/level_runtime.h: the loaded document and the built cells of 113.1b). Not reflected, not
// saved, not part of the state hash; a copy starts EMPTY and a move keeps it, like VoxelRuntimeSlot.
struct LevelRuntime;
struct LevelRuntimeSlot {
    std::unique_ptr<LevelRuntime> state;
    LevelRuntimeSlot();
    ~LevelRuntimeSlot();
    LevelRuntimeSlot(const LevelRuntimeSlot&);
    LevelRuntimeSlot& operator=(const LevelRuntimeSlot&);
    LevelRuntimeSlot(LevelRuntimeSlot&&) noexcept;
    LevelRuntimeSlot& operator=(LevelRuntimeSlot&&) noexcept;
};

// What a LevelGeometry gives the solid it builds: nothing, or a static triangle-mesh collider per cell.
enum class LevelCollision : std::int32_t { None, Mesh };

// M113: a level made of brushes (a greybox: boxes, wedges, cylinders, stairs, arches and polygons that add solid or cut it away) drawn
// in 3D. It shows the `*.level.json` named by `document` (the format and who writes it: fa/scene/level_doc.h), built in columns of
// the document's `cellSize` so only the columns that change are rebuilt and only the ones in view are drawn. The brush kernel, the cell
// builder and the system that draws, collides and occludes it are M113.1a and M113.1b: this struct holds the data and the runtime slot.
struct LevelGeometry {
    std::string document;  // project path of a *.level.json
    bool enabled = true;   // false: nothing is built, drawn or collided
    LevelCollision collision = LevelCollision::Mesh;
    bool occluders =
        false;  // true: every cell is also an occluder of the culling (docs: ARCHITECTURE_RENDERING_BIGWORLDS.md)
    bool castShadows = true;
    float lightmapScale = 1.0f;  // 0 = the level takes no lightmap; the lightmap texels per metre scale with it
    Entity guideEntity =
        kNullEntity;  // the character the editor's guides (jump height, reach) follow; empty = the first CharacterController3D
    std::string
        baked;  // folder written by level.bake (cells as .glb with lightmap UVs); empty = built live from the document
    // Runtime, not reflected: the level system (113.1b) keeps its built cells here.
    LevelRuntimeSlot runtime;
};

// Stackable effects of the engine's own sprite shader (M105): outline, hit flash, shine, glow, dissolve, burn, drop shadow. On the same
// entity as a Sprite or a Tilemap. Every field is a flat float, colour or vector (so a clip, a tween or a script animates it), and an
// effect is active only while its amount / width is above 0 (shadowColor: its alpha, shineProgress: strictly between 0 and 1): a
// component at its defaults costs nothing. The renderer packs the active effects of an entity into a per-frame table (the
// renderer's sprite_fx.h), so entities with different values still share their batches. Part 2 of the family (glitch, colour split,
// wave, wobble, pixelate, hue and palette swap, hologram, gradient, wind) is the block of fields after the drop shadow.
struct SpriteFx {
    // Outer outline: a line around the picture's silhouette, `outlineWidth` texture pixels wide.
    float outlineWidth = 0.0f;
    Color outlineColor{0, 0, 0, 1};
    // Inner outline: a line inside the silhouette, along its edge (and along the edge of the frame).
    float innerOutlineWidth = 0.0f;
    Color innerOutlineColor{1, 1, 1, 1};
    // Hit flash: the picture's colour moves towards flashColor by flashAmount, its alpha is kept.
    float flashAmount = 0.0f;
    Color flashColor{1, 1, 1, 1};
    // Shine: a bright band that sweeps across the picture as shineProgress goes from 0 to 1.
    float shineProgress = 0.0f;
    float shineWidth = 0.25f;
    float shineAngle = 30.0f;
    Color shineColor{1, 1, 1, 0.8f};
    // Glow: a soft halo around the silhouette.
    float glowAmount = 0.0f;
    Color glowColor{1, 0.9f, 0.4f, 1};
    float glowRadius = 4.0f;
    // Dissolve: noise-driven disappearance, with a coloured edge.
    float dissolveAmount = 0.0f;
    float dissolveEdgeWidth = 0.1f;
    Color dissolveEdgeColor{1, 0.5f, 0.1f, 1};
    // Burn: a front that eats the picture along burnAngle, a glowing edge and a charred zone ahead of it.
    float burnAmount = 0.0f;
    float burnEdgeWidth = 0.08f;
    float burnAngle = 90.0f;
    Color burnEdgeColor{1, 0.45f, 0.05f, 1};
    Color burnCharColor{0.05f, 0.03f, 0.02f, 1};
    // Size of one cell of the noise of dissolve and burn, in texture pixels.
    float noiseScale = 4.0f;
    // Drop shadow: the silhouette, moved by shadowOffset texture pixels and tinted with shadowColor, under the picture.
    Color shadowColor{0, 0, 0, 0};
    Vec2 shadowOffset{2, -2};
    float shadowSoftness = 1.0f;
    // ---- Part 2. Effects that move where the picture is read (glitch, wave, wobble, wind, pixelate), that recolour the texture before
    // the lights (colour split, hue shift, palette swap), and that colour the finished picture (hologram, gradient). All off at 0.
    // Glitch: horizontal bands of the picture jump sideways, a new pattern `glitchSpeed` times a second (a hash of the band and the step).
    float glitchAmount = 0.0f;
    float glitchShift = 6.0f;
    float glitchBandHeight = 4.0f;
    float glitchSpeed = 12.0f;
    // Colour split: the red channel is shifted `colorSplitAmount` pixels towards colorSplitAngle, the blue one the same distance the other way.
    float colorSplitAmount = 0.0f;
    float colorSplitAngle = 0.0f;
    // Wave: a ripple that runs through the picture; waveAmplitude.x moves rows sideways, waveAmplitude.y moves columns up and down.
    Vec2 waveAmplitude{0, 0};
    float waveLength = 16.0f;
    float waveSpeed = 1.0f;
    // Wobble: the picture squashes and stretches like jelly (wide while short, narrow while tall) wobbleSpeed times a second.
    float wobbleAmount = 0.0f;
    float wobbleSpeed = 2.0f;
    // Pixelate: the picture is read in blocks of this many texture pixels (active above 1).
    float pixelateSize = 0.0f;
    // Hue shift: the colours turn round the colour wheel by this many degrees.
    float hueShift = 0.0f;
    // Palette swap: up to four colours of the texture are replaced by others (a pair is used when its From has alpha above 0).
    float paletteAmount = 0.0f;
    float paletteTolerance = 0.1f;
    Color paletteFrom0{0, 0, 0, 0};
    Color paletteTo0{1, 1, 1, 1};
    Color paletteFrom1{0, 0, 0, 0};
    Color paletteTo1{1, 1, 1, 1};
    Color paletteFrom2{0, 0, 0, 0};
    Color paletteTo2{1, 1, 1, 1};
    Color paletteFrom3{0, 0, 0, 0};
    Color paletteTo3{1, 1, 1, 1};
    // Hologram: the picture becomes a tinted, scanlined, flickering projection.
    float hologramAmount = 0.0f;
    Color hologramColor{0.35f, 0.9f, 1.0f, 1.0f};
    float hologramLineSize = 3.0f;
    float hologramFlicker = 0.25f;
    float hologramScroll = 0.5f;
    // Gradient fill: the colour of the picture moves towards a gradient from gradientColorA to gradientColorB along gradientAngle.
    float gradientAmount = 0.0f;
    Color gradientColorA{1.0f, 0.9f, 0.2f, 1.0f};
    Color gradientColorB{1.0f, 0.2f, 0.5f, 1.0f};
    float gradientAngle = 90.0f;
    // Wind sway: the top of the picture leans sideways and sways, the base stays: a bend that grows with the height.
    float windStrength = 0.0f;
    float windSpeed = 0.7f;
    float windLean = 0.0f;
    float sceneWind =
        1.0f;  // how much the scene's wind (SceneSettings.wind) adds to the lean and the sway; 0 = ignores it
};

// How a SpriteAnimator walks its frames: forward (first to last), reverse (last to first), pingpong (first to last and back).
enum class SpriteAnimMode : std::int32_t { Forward, Reverse, PingPong };
enum class SpriteLoopMode : std::int32_t { Inherit, Loop, Once };

// Grid-based flipbook over a sprite sheet. Requires Sprite on the same entity;
// it overwrites Sprite.region every frame. `clip` takes the grid and the clip from the sheet entry of the texture in
// assets.json (docs/ASSETS.md); the numeric fields below stay and override it when they differ from their defaults.
struct SpriteAnimator {
    std::int32_t columns = 1;     // sheet grid columns
    std::int32_t rows = 1;        // sheet grid rows
    std::int32_t firstFrame = 0;  // inclusive, row-major index into the grid
    std::int32_t lastFrame = 0;   // inclusive
    float fps = 10.0f;
    bool loop = true;  // alias kept for old scenes: false = once; true (default) = no opinion (see loopMode)
    SpriteLoopMode loopMode = SpriteLoopMode::Inherit;  // inherit: the clip's own loop flag (or `loop`); loop; once
    bool playing = true;
    float time = 0.0f;       // runtime: elapsed time in the current clip (seconds)
    std::int32_t frame = 0;  // runtime: current frame index
    std::string clip;        // name of a clip of the texture's sheet entry; "" = the numeric fields alone
    SpriteAnimMode mode = SpriteAnimMode::Forward;
    bool sheetPivot =
        true;  // the sheet's / clip's pivot sets the pivot of a Sprite whose own pivot is the default centre
    Json events =
        Json::array();   // frame events: [{"clip": "attack", "frame": 9, "name": "hit", "feel": {"action": "hitStop"}}]
    bool ended = false;  // runtime: a non-looping clip reached its end and sent clipEnded
    std::string playedClip;  // runtime: the clip `time` belongs to (a change of `clip` restarts the animation)
    std::int32_t eventStep =
        -1;  // runtime, not reflected: the last step of the pass whose frame events ran (-1 = none yet)
};

// ----------------------------------------------------------- 2D bones ---
// A bone of a 2D skeleton: a plain entity of the hierarchy whose Transform poses it. The bone starts at the entity's origin
// and runs along its local +X axis for `length` units; its children (other bones) hang from the entity like any child
// (bones2d.h). Clips and scripts move a bone through its Transform (rotation.z, position, scale).
struct Bone2D {
    float length = 32.0f;  // how far the bone runs along local +X from the entity's origin (local units, before scale)
    float minAngle = -180.0f;  // lowest Transform.rotation.z (degrees) IK2D may give the bone
    float maxAngle = 180.0f;   // highest Transform.rotation.z (degrees) IK2D may give the bone
};

// Skins a Sprite's 2D mesh to bones (bones2d.h). Put it on the entity that has the Sprite.
struct SpriteSkin {
    Json bones =
        Json::array();  // the bones, in weight order: ids of entities or names (paths) of bones near the sprite
    Json weights = Json("auto");  // "auto", or per grid vertex [boneIndex, weight, ...] (up to 4 pairs)
    // [a, b, c, d, tx, ty] per bone: its matrix in the sprite's local space when it was bound
    ArrayF32 bindPose;
    bool outline =
        false;  // trace the mesh from the texture's opaque pixels instead of using Sprite.meshColumns / meshRows
    std::int32_t outlineDetail = 16;  // outline: grid cells along the longer side of the sprite
    bool warned = false;              // runtime, not reflected: a problem was already logged for this component
};

enum class IKSolver : std::int32_t { TwoBone, Ccd };
// Which way the joint of a two-bone chain bends: Positive = the lower bone's local rotation.z turns counter-clockwise from
// the upper bone (a knee or an elbow pointing one way), Negative = clockwise.
enum class IKBend : std::int32_t { Positive, Negative };
// Inverse kinematics for a chain of Bone2D entities that ends at this entity (bones2d.h): the chain's tip is moved to
// `target` by turning the bones, within their angle limits.
struct IK2D {
    Entity target = kNullEntity;  // the entity whose position the tip of this bone is brought to
    std::int32_t chainLength =
        2;  // bones in the chain, counting this one and going up through the parents (ccd; twoBone uses 2)
    IKBend bend = IKBend::Positive;  // twoBone: which way the middle joint bends
    float weight = 1.0f;             // 0 = keep the animated pose, 1 = the solved pose; in between blends the angles
    IKSolver solver = IKSolver::TwoBone;
    std::int32_t groundMask =
        0;  // physics layers the foot ray hits (bitmask); 0 = ground snapping off (the target is reached as it is)
    float groundReach = 24.0f;  // the ray looks this far above and below the target (world units)
    float groundOffset = 0.0f;  // distance from the hit point up to where the tip rests (world units)
    float groundRest =
        0.0f;  // height of the target over the character root's origin when the foot is planted on flat ground
    bool warned = false;            // runtime, not reflected: a problem was already logged for this component
    bool groundHit = false;         // runtime, not reflected: a ground ray has hit something at least once
    bool warnedGround = false;      // runtime, not reflected: the "ray never hits" warning was logged
    std::int32_t groundMisses = 0;  // runtime, not reflected: ground rays that hit nothing, counted until the first hit
};

enum class ShapeType : std::int32_t { Rectangle, Circle, Line, Triangle, Diamond, Polygon, Star };
enum class ShapeGradient : std::int32_t { None, Linear, Radial };
// The curve a Shape2D gradient follows between its stops: the names are those of the script tween easings (docs/ANIMATION.md)
// without the overshooting ones (the order is the index in the field's names, and gradient_ease_apply depends on it).
enum class GradientEase : std::int32_t {
    Linear,
    Smoothstep,
    QuadIn,
    QuadOut,
    QuadInOut,
    CubicIn,
    CubicOut,
    CubicInOut,
    QuartIn,
    QuartOut,
    QuartInOut,
    QuintIn,
    QuintOut,
    QuintInOut,
    SineIn,
    SineOut,
    SineInOut,
    ExpoIn,
    ExpoOut,
    ExpoInOut,
    CircIn,
    CircOut,
    CircInOut
};
// Maps t in [0, 1] through a gradient curve (0 -> 0, 1 -> 1); t is clamped first.
float gradient_ease_apply(GradientEase ease, float t);
// The most stops a Shape2D.gradientStops uses; further ones are ignored.
constexpr int kMaxGradientStops = 8;
inline constexpr int kShape2DMinTips = 3, kShape2DMaxTips = 64;  // Shape2D.sides and .points range
// Untextured primitive for prototypes, UI panels and debug visuals.
struct Shape2D {
    ShapeType shape = ShapeType::Rectangle;
    Vec2 size{
        32,
        32};  // rectangle/triangle/diamond/polygon/star: width,height; circle: diameter in x; line: end point offset
    Color color{1, 1, 1, 1};
    bool filled = true;
    float thickness = 2.0f;  // outline / line thickness in world units
    std::int32_t layer = 0;
    RenderSpace space = RenderSpace::World;
    Vec2 pivot{0.5f,
               0.5f};  // every shape but line: anchor within the shape's size box: 0,0 = bottom-left, 1,1 = top-right
    BlendMode blend = BlendMode::Alpha;
    Vec2 anchor{0, 0};      // screen space only: screen point the position is relative to
    bool safeArea = false;  // screen space only: the anchor names a point of the safe area (see above)
    std::int32_t sides =
        6;  // polygon: number of sides (kShape2DMinTips..kShape2DMaxTips); vertices on the ellipse inscribed in the size box, first one up
    std::int32_t points =
        5;  // star: number of tips (kShape2DMinTips..kShape2DMaxTips); tips on the inscribed ellipse, first one up
    float innerRadius = 0.5f;  // star: radius of the notches between the tips as a fraction of the outer radius (0..1)
    bool lit = false;          // world space only: shaded by Light2D entities and SceneSettings.ambientLight
    std::int32_t lightLayers = 1;  // M74: bit mask of the Light2D.lightLayers that light this shape (bit 0 = 1)
    float cornerRadius =
        0.0f;  // rectangle: radius of the rounded corners in world units (clamped to half the shorter side)
    float softness =
        0.0f;  // rectangle/circle: width of the blurred edge in world units, centred on the edge (0 = hard)
    ShapeGradient gradient =
        ShapeGradient::None;   // rectangle/circle fill: none (flat `color`), linear or radial between color and color2
    Color color2{1, 1, 1, 1};  // gradient: the colour at the end of the gradient (`color` is the start)
    float gradientAngle =
        0.0f;  // linear gradient: degrees; 0 = color on the left to color2 on the right, 90 = bottom to top
    Json gradientStops =
        Json::array();  // gradient: [[t, color], ...] (t 0..1, up to 8) replacing color -> color2; [] = just those two
    GradientEase gradientEase =
        GradientEase::Linear;  // gradient: the curve applied to the position before the colour lookup
    std::string material;      // "" = the built-in look; else a *.material.json of kind "sprite" (docs/SHADERS.md)
    Json materialParams =
        Json::object();  // per-entity overrides of the material's params, as MeshRenderer.materialParams
};

struct Text {
    std::string text = "Text";
    std::string
        key;  // localization key ("menu.play"); "" = none. While set, the runtime overwrites `text` with the translation
    Json keyArgs = Json::object();  // values of the key's {placeholders} (and `count` of a plural entry): {"score": 12}
    std::string font;               // asset path to .ttf; "" = built-in font
    float fontSize = 24.0f;         // in world units (pixels for 2D)
    bool lit = false;               // world space only: shaded by the 3D Light entities and SceneSettings.ambientLight
    Color color{1, 1, 1, 1};
    Align align = Align::Left;
    Vec2 pivot{0.0f, 1.0f};     // anchor within the text box: 0,1 = top-left
    float maxWidth = 0.0f;      // > 0 wraps lines at this width
    float maxHeight = 0.0f;     // > 0: the box height autoShrink fits the text into (0 = only the width counts)
    bool autoShrink = false;    // shrink the font (down to minFontSize) until the text fits maxWidth x maxHeight
    float minFontSize = 10.0f;  // autoShrink never goes under this font size (before ui.textScale)
    float maxTextScale = 0.0f;  // > 0: ui.textScale stops growing this text at this scale (screen space); 0 = no cap
    bool markup = false;        // true: [b], [c:colour] and [icon:name] in `text` are tags (fa/scene/rich_text.h)
    bool bold = false;          // true: the whole text is bold (the project's bold face, else emboldened by the engine)
    TextDirection direction = TextDirection::
        Auto;  // base direction of the paragraphs: first strong character (a keyed Text: the language's), ltr, rtl
    WordBreak wordBreak = WordBreak::
        Auto;  // where a wrapped line may break without a space: Hangul at spaces only (auto), anywhere (normal), keepAll
    std::int32_t visibleCharacters =
        -1;  // >= 0: only the first n characters (grapheme clusters) are drawn; the box keeps the size of the whole text. -1 = all
    // Timed reveal (fa/render/text_reveal.h, docs/text/TEXT_EFFECTS.md "Revealing text"). revealSpeed 0 (default) = no reveal.
    float revealSpeed = 0.0f;  // units (revealBy) revealed per second; 0 = the whole text shows
    TextRevealUnit revealBy = TextRevealUnit::Character;
    TextRevealStyle revealStyle = TextRevealStyle::None;
    float revealGlyphDuration = 0.15f;  // seconds a character takes to go from hidden to at rest (not with style none)
    float revealPause = 0.2f;           // extra seconds after a word that ends in one of revealPauseChars
    std::string revealPauseChars =
        ".,!?;:\xE2\x80\xA6\xE3\x80\x81\xE3\x80\x82\xEF\xBC\x81\xEF\xBC\x9F\xEF\xBC\x8C\xEF\xBC\x9B\xEF\xBC\x9A";
    bool revealCharEvents = false;  // true: the game event "textRevealChar" is sent as characters appear (for blips)
    float revealElapsed =
        0.0f;  // engine seconds into the reveal; a change of `text` sets it to 0 (saved with the scene)
    // Runtime, not reflected: what the reveal system remembers between steps.
    std::uint64_t revealSeen = 0;  // hash of the text `revealElapsed` belongs to (0 = not seen yet: adopt it as it is)
    std::int32_t revealAnnounced = 0;  // characters already announced by "textRevealChar"
    bool revealEnded = false;  // "textRevealed" was sent for this text (until revealElapsed goes back under revealEnd)
    float revealEnd = 0.0f;    // the plan's end time when revealEnded was set (a draw of an ended text needs no plan)
    std::int32_t layer = 100;
    RenderSpace space = RenderSpace::World;
    Vec2 anchor{0, 0};      // screen space only: screen point the position is relative to
    bool safeArea = false;  // screen space only: the anchor names a point of the safe area (see above)
    std::string material;   // "" = the built-in look; else a *.material.json of kind "sprite" (docs/SHADERS.md)
    Json materialParams =
        Json::object();  // per-entity overrides of the material's params, as MeshRenderer.materialParams
};

// Whether align start is the right edge of `t` (and end the left): direction rtl, or auto in a right-to-left language.
inline bool text_starts_right(const Text& t, bool languageRtl) {
    return t.direction == TextDirection::Rtl || (t.direction == TextDirection::Auto && languageRtl);
}
// The base direction its paragraphs are shaped with: Text.direction, except that auto with a localization key is the language's.
inline TextDirection text_paragraph_direction(const Text& t, bool languageRtl) {
    if (t.direction == TextDirection::Auto && !t.key.empty())
        return languageRtl ? TextDirection::Rtl : TextDirection::Ltr;
    return t.direction;
}

// One tile written through set_tilemap_tile(): `cell` is row * width + col, the indices are tile_index() of the old and the
// new value (-1 = empty), `version` is tiles.version() right after the write. 2D physics and the tile cost grid read these
// (tilemap_edits_since) to touch only the cells that changed.
struct TileEdit {
    std::int32_t cell = 0;
    std::int32_t oldIndex = -1;
    std::int32_t newIndex = -1;
    std::uint64_t version = 0;
};

// The list of TileEdits of a Tilemap. A copy (construction or assignment) starts EMPTY: the list explains the writes made to
// the array it was recorded for, and a copy is a new array. A move keeps it, because the moved array keeps its identity (the
// scene pool relocates components by moving them).
struct TileEditLog : std::vector<TileEdit> {
    TileEditLog() = default;
    TileEditLog(const TileEditLog&) : std::vector<TileEdit>() {}
    TileEditLog& operator=(const TileEditLog&) {
        clear();
        return *this;
    }
    TileEditLog(TileEditLog&&) noexcept = default;
    TileEditLog& operator=(TileEditLog&&) noexcept = default;
};

// How the cells of a Tilemap lie in the world: squares (Orthogonal) or diamonds seen from above at an angle (Isometric).
// The geometry of both is in fa/scene/tilemap.h.
enum class TilemapProjection : std::int32_t { Orthogonal, Isometric };

// Grid of tiles drawn from a tileset texture. Tile index -1 = empty.
// Optional static collision is generated by fa_physics for solid tiles.
struct Tilemap {
    std::string tileset;    // asset path to the tileset texture
    Vec2 tileSize{16, 16};  // size of one tile in the tileset AND in the world (world units)
    TilemapProjection projection = TilemapProjection::Orthogonal;
    float groundHeight = 0.0f;  // isometric only: height of the ground diamond inside a tile image; 0 = tileSize.y
    float groundOffset = 0.0f;  // isometric only: how far the diamond's top corner lies below the image's top edge
    std::int32_t columns = 0;   // tile columns in the tileset texture; 0 = derive from the texture width / tileSize.x
    std::int32_t margin = 0;    // pixels between the tileset image edge and the first tile (0 = packed)
    std::int32_t spacing = 0;   // pixels between two neighbouring tiles of the tileset image (0 = packed)
    std::int32_t width = 0;     // map width in tiles (see tilemap_size)
    std::int32_t height = 0;    // map height in tiles (flat tiles)
    ArrayI32 tiles;  // flat row-major tile values (width*height), row 0 = TOP row. A value is the tile index plus
                     // optional flip/rotate flag bits (fa/scene/tilemap.h); -1 (any negative) = empty. Written through
    // set_tilemap_tile() or the typed array's write calls, which count the change (tiles.version(), the
    // dirty range): reads must use the const accessors, see fa/core/typed_array.h
    Json solidTiles = Json::array();  // tile indices that collide (empty = none collide); flags are not part of them
    Json terrains = Json::array();  // autotile rules: terrains painted with tilemap.paint_terrain (fa/scene/autotile.h)
    ArrayI32 logic;  // M102: optional logic layer, same size and row order as `tiles` (width*height integers, row 0 =
    // TOP row); 0 = empty, 1..65535 = a meaning (ground, wall, water...); empty array = no logic layer.
    // Written through set_tilemap_logic(), which counts the change (fa/scene/tilemap.h)
    Json rules = Json::object();  // M102: rule layers that dress other cells from `logic` (fa/scene/tile_rules.h)
    Json tileAnimations =
        Json::array();  // M102: animated tiles, [{tile, frames: [{tile, ms}]}] (fa/scene/tile_rules.h)
    Json tileShapes =
        Json::array();  // M102: collision shapes of single tiles, [{tile, shapes}] (fa/scene/tile_rules.h)
    Color color{1, 1, 1, 1};
    std::int32_t layer = -10;
    bool lit = false;              // shaded by Light2D entities and SceneSettings.ambientLight
    std::string normalMap;         // normal map image with the same layout as the tileset ("" = flat); needs lit
    bool occludesLight = false;    // the tiles in solidTiles block the light of Light2D with castShadows
    std::int32_t lightLayers = 1;  // M74: bit mask of the Light2D.lightLayers that light this tilemap (bit 0 = 1)
    Color emissive{0, 0, 0,
                   1};  // M74: light the tiles give out (colour 0..1, HDR strength is emissiveIntensity); black = none
    float emissiveIntensity = 1.0f;  // M74: multiplies emissive
    // Runtime only (not a field, not saved): the last tiles written by set_tilemap_tile(), oldest first, a few thousand at
    // most (the oldest are dropped). Nobody empties it: every consumer (2D physics, the tile cost grid) keeps the
    // TilemapStamp it built from and asks tilemap_edits_since() for what happened after it. `editsArray` is the tiles.id()
    // the list belongs to: a Tilemap copied or assigned from another one starts with an empty list (TileEditLog), a moved one
    // keeps its list.
    TileEditLog edits;
    std::uint64_t editsArray = 0;
    // Runtime only: the same for `logic`: the last logic values written by set_tilemap_logic() (TileEdit.oldIndex and
    // newIndex hold the logic values, not tile indices), and the logic.id() the list belongs to.
    TileEditLog logicEdits;
    std::uint64_t logicEditsArray = 0;
    // Runtime only: how often `width` / `height` changed as tilemap_version() saw it (the part of the map's change counter
    // that `tiles.version()` does not count). `sizeSeen` is false until tilemap_version() looked once.
    std::int32_t seenWidth = 0;
    std::int32_t seenHeight = 0;
    std::uint32_t sizeChanges = 0;
    bool sizeSeen = false;
    std::string material;  // "" = the built-in look; else a *.material.json of kind "sprite" (docs/SHADERS.md)
    Json materialParams =
        Json::object();  // per-entity overrides of the material's params, as MeshRenderer.materialParams
};

// Draws this entity's 2D visuals (Sprite, Shape2D, Text, Tilemap) shifted by a fraction of the camera's movement, so
// far layers slide slower than near ones. Offset = camera position * (1 - factor) per axis: factor 1 moves with the
// world as usual, 0 stays glued to the camera (sky), between 0 and 1 is behind the action, above 1 in front of it.
// With the camera at (0, 0) the entity is exactly where its Transform says. Only world-space visuals are shifted.
struct Parallax {
    Vec2 factor{0.5f, 0.5f};  // [x, y] fraction of the camera movement the layer follows
    bool repeatX = false;     // Sprite only: tile the sprite endlessly along world x so the background never ends
    bool repeatY = false;     // Sprite only: same along world y
    Vec2 repeatSize{0, 0};    // distance between repeats; 0 = the sprite's own size on that axis
    Vec2 offset{0, 0};        // runtime: the shift applied to the drawing this frame (written by the renderer)
};

// An opening of a level piece (a door, a gap, a corridor end) that level.assemble joins to the opening of another piece. Put it on a
// CHILD entity of the piece prefab's root: the entity's Transform is the opening's position and `facing` points out of the piece.
struct Connector {
    std::string type = "door";  // two connectors join only when their types match (or the rules call them compatible)
    float size = 1.0f;     // opening width in world units (> 0); joined connectors need equal sizes within a tolerance
    Vec3 facing{1, 0, 0};  // outward direction in the entity's local space (2D uses x, y); opposite world facings join
};

// Marks the root of a level piece prefab and gives the box level.assemble rejects overlaps with (fa/scene/level_piece.h).
struct LevelPiece {
    Vec3 boundsMin{0, 0, 0};  // local box corner, used when autoBounds is false
    Vec3 boundsMax{0, 0, 0};  // local box corner, used when autoBounds is false
    bool autoBounds = true;   // true: measured from the piece's sprites, shapes, tilemaps and meshes
    Json tags =
        Json::array();  // free labels of the piece ("start", "boss"), strings; level.assemble rules can select by them
};

// Render interpolation of one entity (fa/scene/interpolation.h): whether it is DRAWN at the pose between the last two fixed steps
// (smooth on a display faster than the simulation) instead of the pose the last step left. Inherit follows factoria.json
// render.interpolation. Only the drawing changes: Transform, physics and scripts always see the real pose.
enum class InterpolationMode : std::int32_t { Inherit, On, Off };
struct Interpolation {
    InterpolationMode mode =
        InterpolationMode::On;  // On: interpolated whatever the project says; Off: never; Inherit: the project
};

// Colour multiplied into every 2D visual of this entity and of all its descendants (Sprite, Shape2D, Text, Tilemap, particles
// and screen-space UI widgets): fade or colour a whole group with one component. The tints of the entity and its ancestors
// multiply, alpha included.
struct Tint {
    Color color{1, 1, 1,
                1};  // RGBA multiplied into the colour (and alpha) of the entity's visuals and of its descendants'
};

// A light for lit 2D visuals (Sprite.lit, Tilemap.lit). Only lit visuals react to it; everything else is drawn as before.
enum class Light2DType : std::int32_t { Point, Directional };
struct Light2D {
    Light2DType type = Light2DType::Point;
    Color color{1, 1, 1, 1};
    float intensity = 1.0f;  // multiplies color; above 1 over-brightens
    float radius = 300.0f;   // point: distance in world units where the light has faded to nothing
    float falloff = 2.0f;    // point: how fast it fades: brightness = (1 - distance/radius)^falloff
    float height =
        80.0f;  // point: height above the drawing plane in world units; lower = more grazing normal-map relief
    float direction = 270.0f;  // directional: degrees the light travels towards (0 = right, 90 = up, 270 = down)
    float elevation = 45.0f;   // directional: degrees above the drawing plane (90 = straight at the picture)
    bool castShadows = false;  // point: solid tiles of Tilemaps with occludesLight block this light
    // M74: soft shadows, light layers and cookies.
    float size = 0.0f;               // point: radius of the light source in world units; 0 = hard shadow edges
    std::int32_t lightLayers = -1;   // bit mask of the layers this light shines on (-1 = all)
    std::string cookie;              // texture projected by the light ("" = none)
    float cookieRotationDeg = 0.0f;  // degrees the cookie is turned
    float cookieScale = 1.0f;        // size of the cookie as a multiple of the light's diameter
};

// M74: an occluder of Light2D shadows that is not a Tilemap tile.
enum class ShadowCaster2DShape : std::int32_t { SpriteAlpha, Polygon, Box };
struct ShadowCaster2D {
    ShadowCaster2DShape shape = ShadowCaster2DShape::SpriteAlpha;
    ArrayF32 points;                // polygon: [x0, y0, x1, y1, ...] in the entity's local space
    Vec2 size{32.0f, 32.0f};        // box: width and height in world units
    float alphaThreshold = 0.5f;    // sprite alpha: pixels with alpha above this block light
    bool selfShadow = false;        // true: the caster also darkens itself
    std::int32_t lightLayers = -1;  // bit mask of the Light2D.lightLayers it blocks (-1 = all)
    bool enabled = true;
};

// M74: scene-wide 2D global illumination (radiance cascades); nothing is computed unless this component exists and
// is enabled.
enum class GI2DQuality : std::int32_t { Low, Medium, High };
struct GlobalIllumination2D {
    bool enabled = true;
    GI2DQuality quality = GI2DQuality::Medium;
    float intensity = 1.0f;
    float bounce = 0.5f;  // 0..1 how much of its last frame's irradiance, times its colour, a blocker bounces back
    float range =
        512.0f;  // world units around the view that the field covers (emitters and occluders beyond do not count)
    float resolutionScale =
        0.5f;  // field texels per screen pixel (the field is computed at this fraction of the picture's size)
};

// M74: a reflective, refractive water area; its top edge is the surface.
struct Water2D {
    Vec2 size{256.0f, 128.0f};
    Color tint{0.2f, 0.5f, 0.7f, 0.5f};
    float reflection = 0.5f;
    float refraction = 4.0f;     // distortion in pixels
    float waveAmplitude = 2.0f;  // world units
    float waveLength = 64.0f;    // world units
    float waveSpeed = 1.0f;      // waves per second
    std::int32_t layer = 10;     // draw order: the water shows what is drawn before it (lower layers)
    std::string material;        // optional sprite material (M72)
};

// M74: a rectangle that distorts what is drawn behind it.
struct DistortionZone2D {
    Vec2 size{128.0f, 128.0f};
    float strength = 1.0f;
    std::int32_t layer = 20;  // draw order: the zone bends what is drawn before it (lower layers)
    std::string material;     // sprite material ("" = the built-in ripple)
};

// Where a ParticleEmitter's particles are born, how they leave, what they bounce on and what trail they leave: see
// fa/scene/particles.h and docs/PARTICLES.md.
enum class ParticleShape : std::int32_t { Point, Circle, Box, Cone, Edge, Mesh };
enum class ParticleShapeFrom : std::int32_t { Volume, Edge };
enum class ParticleShapeDirection : std::int32_t { Direction, Outward };
enum class ParticleTrail : std::int32_t { None, Particle, Emitter };
enum class ParticleCollision : std::int32_t { None, Plane, Tilemap };

struct ParticleEmitter {
    bool emitting = true;
    float rate = 20.0f;      // particles per second
    std::int32_t burst = 0;  // particles emitted once when the emitter starts
    std::int32_t maxParticles = 500;
    float lifetime = 1.0f;          // seconds
    float lifetimeVariance = 0.2f;  // +- fraction of lifetime
    float speed = 100.0f;           // initial speed (world units/s)
    float speedVariance = 0.3f;     // +- fraction of speed
    float direction = 90.0f;        // emission direction in degrees (90 = up)
    float spread = 30.0f;           // cone half-angle in degrees
    Vec3 gravity{0, -200, 0};       // acceleration (world units/s^2)
    float startSize = 8.0f;
    float endSize = 0.0f;
    Color startColor{1, 1, 1, 1};
    Color endColor{1, 1, 1, 0};
    std::string texture;     // "" = soft round particle
    bool worldSpace = true;  // particles stay where emitted when the emitter moves
    bool is3D = false;       // emit in a 3D cone (camera-facing billboards)
    std::int32_t layer = 50;
    BlendMode blend = BlendMode::Alpha;
    bool autoDestroy = false;  // destroy the entity once it stopped emitting and all particles died (one-shot effects)
    RenderSpace space =
        RenderSpace::World;  // screen: drawn in the HUD pass in design pixels (origin top-left); ignored when is3D
    Vec2 anchor{0, 0};       // screen space only: screen point the position is relative to
    bool safeArea = false;   // screen space only: the anchor names a point of the safe area (see above)

    // ---- M64.1: richer particles. Every default keeps what an emitter written before them does. ----
    // Over life (position 0 = born, 1 = dies). Curves and gradients are JSON: see fa/scene/curve.h.
    Json colorGradient = Json::array();  // [[t, colour], ...]: replaces startColor -> endColor; [] = those two
    Json sizeCurve = Json::array();      // multiplies the size (startSize -> endSize) over life; [] = 1
    Json speedCurve =
        Json::array();  // multiplies the speed over life (the particle's velocity is scaled, not changed); [] = 1
    Json alphaCurve = Json::array();  // multiplies the alpha over life; [] = 1
    float sizeVariance = 0.0f;        // +- fraction of the size, random per particle
    // Flipbook: the texture is a grid of frames; each particle shows one frame (or plays through them).
    std::int32_t flipbookColumns = 1;
    std::int32_t flipbookRows = 1;
    std::int32_t flipbookFrames = 0;   // 0 = columns * rows
    float flipbookFps = 0.0f;          // frames per second, looping; 0 = the frames play once over the particle's life
    bool flipbookRandomStart = false;  // each particle starts at a random frame
    // Motion
    Vec2 startRotation{0.0f, 0.0f};  // [min, max] degrees a particle starts turned by (random in between)
    Vec2 spin{0.0f, 0.0f};           // [min, max] degrees per second a particle turns (random in between)
    bool alignToVelocity =
        false;          // the particle's +x axis follows where it flies (streaks, arrows), on top of the rotation
    float drag = 0.0f;  // per second: how fast the velocity fades (0 = none)
    float noiseStrength = 0.0f;  // turbulence: acceleration of a smooth random field, world units/s^2 (0 = off)
    float noiseScale = 64.0f;    // turbulence: size of one eddy in world units
    float noiseSpeed = 0.5f;     // turbulence: how fast the field changes, in eddies per second
    float sceneWind =
        1.0f;  // how much the scene's wind (SceneSettings.wind) pushes the particles (through drag); 0 = ignores it
    float inheritVelocity =
        0.0f;  // fraction of a moving emitter's velocity added to each new particle (worldSpace only)
    float velocityStretch =
        0.0f;  // seconds: each particle is drawn longer along its velocity by speed * this, same width (0 = off)
    float prewarm = 0.0f;  // seconds the emitter is simulated for when it starts, so its first frame is already full
    // Emission shape (local to the emitter's Transform)
    ParticleShape shape = ParticleShape::Point;
    Vec3 shapeSize{32.0f, 32.0f,
                   32.0f};  // circle: radius = x; box: [width, height, depth]; edge: length = x; cone: base radius = x
    ParticleShapeFrom shapeFrom = ParticleShapeFrom::Volume;
    ParticleShapeDirection shapeDirection = ParticleShapeDirection::Direction;
    std::string shapeMesh;  // shape "mesh": the mesh whose surface is the source (3D)
    // Trails
    ParticleTrail trail = ParticleTrail::None;
    float trailTime = 0.5f;   // seconds of path a trail keeps
    float trailWidth = 4.0f;  // width of the head of a trail in world units
    Json trailWidthCurve =
        Json::array();  // multiplies trailWidth along the trail (0 = head, 1 = tail); [] = tapers to a point
    Json trailGradient = Json::array();  // colour along the trail (0 = head, 1 = tail); [] = white fading out
    // Sub-emitters
    Json subEmitters =
        Json::object();  // {"birth"|"death"|"collision": {count, emitter | prefab | entity, inherit, chance}}
    // Collision (worldSpace, not on screen space)
    ParticleCollision collision = ParticleCollision::None;
    Vec4 collisionPlane{0.0f, 1.0f, 0.0f,
                        0.0f};  // [nx, ny, nz, d]: the plane dot(n, p) = d; particles stay on the side n points to
    Entity collisionTilemap =
        kNullEntity;  // the Tilemap whose solidTiles stop the particles; none = the first Tilemap with solid tiles
    float collisionBounce = 0.5f;        // fraction of the speed along the surface normal that is kept, reversed
    float collisionFriction = 0.0f;      // fraction of the sliding speed lost on every hit (per second while resting)
    float collisionLifetimeLoss = 0.0f;  // fraction of its full lifetime a particle loses on every hit
    bool collisionKill = false;          // a particle dies on its first hit
    // Pixel mode
    bool pixelMode = false;  // particles are drawn as hard-edged squares on a pixel grid, colours from the palette
    float pixelSize = 1.0f;  // pixel mode: the size of one pixel in world units (design pixels for screen space)
    Json palette = Json::
        array();  // pixel mode: ["#rrggbb", ...] the colours snap to; [] = assets.json style.palette (none = unchanged)
    std::int32_t seed =
        0;  // 0 = derived from the entity's id; another number gives another (still repeatable) random run
    std::string material;  // "" = the built-in look; else a *.material.json of kind "sprite" (docs/SHADERS.md)
    Json materialParams =
        Json::object();  // per-entity overrides of the material's params, as MeshRenderer.materialParams
    float reactive =
        1.0f;  // 0..1: how much the temporal antialiasing / upscaler trusts these particles over their history (M76)
    bool castShadow = false;  // M127.2: the particles darken (and colour) the light under them, with shadow maps
};

// -------------------------------------------------------------------- UI ---
// Game UI widgets. They live in SCREEN SPACE only: design pixels, origin top-left, +Y down. Position is the entity's
// Transform.position (relative to its parent, like every entity); `anchor` and `pivot` mean what they mean on Shape2D
// in screen space. ponytail: rotation and scale of UI entities are ignored by layout and hit-testing.
// Behaviour lives in fa_ui (layout, focus, input, events) and fa_render (drawing); the geometry both need is in
// scene/ui_rect.h. components.cpp registers them (category "UI") with ui_box_fields(), so the shared doc strings exist once.
enum class UiLayout : std::int32_t { None, Row, Column, Grid };
enum class ButtonIconPosition : std::int32_t { Left, Top, Alone };
enum class UiAlign : std::int32_t { Start, Center, End };
// Panel.direction: Ltr = start is left; Rtl = start is right (rows run right to left); Auto = follows the current language.
enum class UiDirection : std::int32_t { Ltr, Auto, Rtl };

// Geometry and background shared by every widget.
struct UiBox {
    Vec2 size{320, 240};       // [w, h] in design pixels (each kind sets its own default)
    Vec2 pivot{0.5f, 0.5f};    // 0,0 = bottom-left, 1,1 = top-right (like Shape2D)
    Vec2 anchor{0, 0};         // screen point the position is relative to
    bool safeArea = false;     // screen space only: the anchor names a point of the safe area (see above)
    std::int32_t layer = 200;  // draw order; labels draw at layer + 1, the focus ring at layer + 2
    Color color{0.16f, 0.18f, 0.24f, 0.92f};  // background tint, multiplied with `texture`
    std::string texture;                      // optional background image, drawn 9-slice with `slice`
    Vec4 slice{0, 0, 0, 0};                   // 9-slice borders in texture pixels [left, top, right, bottom]
    Json tooltip;    // null = none; a locale key / text, or {title, lines, args}: shown after the pointer rests on it
    Json draggable;  // null / false = no; true or {payload, slop}: the player can drag it (ui.on("dragStart" ...))
    bool mirror =
        true;  // false: stays where it is written in a right-to-left language (ui.mirrorRtl): a map, a 3D view
    std::string material;  // "" = the built-in look; else a *.material.json of kind "sprite" (docs/SHADERS.md)
    Json materialParams =
        Json::object();  // per-entity overrides of the material's params, as MeshRenderer.materialParams
};

// What Button, Toggle, Slider and TextField add to UiBox.
struct UiControl : UiBox {
    std::string font;  // asset path to .ttf; "" = built-in font
    float fontSize = 24.0f;
    float maxTextScale = 0.0f;  // > 0: ui.textScale stops growing the label at this scale; 0 = no cap
    Color textColor{1, 1, 1, 1};
    Color accentColor{1.0f, 0.76f, 0.2f, 1.0f};  // focus ring, slider fill and knob, toggle check, caret
    std::string
        key;  // localization key; "" = none. Replaces Button.text, Toggle.label, Slider.label or TextField.placeholder
    Json keyArgs = Json::object();  // values of the key's {placeholders} (and `count` of a plural entry): {"price": 40}
    bool interactable = true;       // false: drawn at half alpha, never hovered, focused or clicked
    bool autoFocus = false;         // takes focus when nothing is focused
    bool focused = false;           // runtime: has keyboard / gamepad focus
    bool hovered = false;           // runtime: the pointer is over it
    bool pressed = false;           // runtime: the pointer is held down on it
};

// Container that groups children and can lay them out in a row, a column or a grid.
struct Panel : UiBox {
    UiLayout layout = UiLayout::None;
    float spacing = 8.0f;
    Vec4 padding{16, 16, 16, 16};              // left, top, right, bottom
    std::int32_t columns = 2;                  // grid only
    UiAlign align = UiAlign::Center;           // cross axis
    UiAlign justify = UiAlign::Start;          // main axis
    UiDirection direction = UiDirection::Ltr;  // horizontal reading direction of the layout
    bool fit = false;                          // size = content + padding, every frame
    Vec2 minSize{0, 0};        // lower bound of the size, per axis (0 = none); holds when fit is true too
    Vec2 maxSize{0, 0};        // upper bound of the size, per axis (0 = none); holds when fit is true too
    bool uniformSize = false;  // autoSize buttons / toggles / sliders inside share the largest size
    bool modal = false;        // while active: only the widgets inside it get the pointer, the wheel and navigation
    bool wheelPassThrough = false;  // modal only: the wheel is left to scripts (input.mouse.wheel) instead of consumed
    UiLayout fallbackLayout = UiLayout::None;  // layout used instead of `layout` when that would not fit the screen
    bool usingFallback = false;                // runtime: laid out with fallbackLayout right now
};

struct Button : UiControl {
    std::string text = "Button";
    float maxWidth = 0.0f;        // > 0 wraps the label at this width (design pixels); 0 = no wrap
    bool autoSize = false;        // grow to fit the label (at least `size`), at the current ui.textScale
    bool autoShrink = false;      // shrink the label (down to minFontSize) until it fits the button
    float minFontSize = 10.0f;    // autoShrink never goes under this font size (before ui.textScale)
    bool markup = false;          // true: [b], [c:colour] and [icon:name] in the label are tags (Text.markup)
    bool bold = false;            // true: the whole label is bold
    std::string icon;             // texture of an icon drawn inside the button ("" = none)
    Rect iconRegion{0, 0, 0, 0};  // part of `icon` in texture pixels (top-left origin); 0 size = the whole texture
    Vec2 iconSize{32, 32};        // the icon's size in design pixels
    ButtonIconPosition iconPosition = ButtonIconPosition::Left;  // left of the label, above it, or alone (no label)
    Button() { size = {240, 56}; }
};

struct Toggle : UiControl {
    std::string label = "Toggle";
    bool value = false;
    float maxWidth = 0.0f;      // > 0 wraps the label at this width (design pixels); 0 = no wrap
    bool autoSize = false;      // grow to fit the label (at least `size`), at the current ui.textScale
    bool autoShrink = false;    // shrink the label (down to minFontSize) until it fits beside the box
    float minFontSize = 10.0f;  // autoShrink never goes under this font size (before ui.textScale)
    bool markup = false;        // true: [b], [c:colour] and [icon:name] in the label are tags (Text.markup)
    bool bold = false;          // true: the whole label is bold
    Toggle() { size = {240, 40}; }
};

struct Slider : UiControl {
    std::string label;
    float value = 0.5f;
    float min = 0.0f;
    float max = 1.0f;
    float step = 0.1f;  // keyboard / gamepad increment and snapping; 0 = continuous
    bool showValue = true;
    std::string format;         // pattern of the shown value: {v}, {v:N}, {percent}; "" = the default ("60%" for 0..1)
    std::string formatKey;      // localization key whose translation is written into `format`; "" = none
    float maxWidth = 0.0f;      // > 0 wraps the label at this width (design pixels); 0 = no wrap
    bool labelAbove = false;    // the label sits above the track, on the full width, instead of at its left
    bool autoSize = false;      // grow to fit the label and value text (at least `size`), at the current ui.textScale
    bool autoShrink = false;    // shrink the label (down to minFontSize) until it fits its zone
    float minFontSize = 10.0f;  // autoShrink never goes under this font size (before ui.textScale)
    bool markup = false;        // true: [b], [c:colour] and [icon:name] in the label are tags (Text.markup)
    bool bold = false;          // true: the whole label is bold
    Slider() { size = {320, 40}; }
};

// ---- Interactable: any entity composition as a widget (the UI module, ui.h)
// What the widget does: a button clicks, a toggle flips `on`, a slider sets `value`.
enum class InteractableKind : std::int32_t { Button, Toggle, Slider };
// Where the hit area is: Auto = screen space when the entity (or a child, with the area from the children) draws in screen
// space or has a UI box, else world space.
enum class InteractableSpace : std::int32_t { Auto, World, Screen };
// Slider only: the local axis of the entity the knob runs along.
enum class InteractableAxis : std::int32_t { X, Y };
// The state the visuals follow (priority: disabled, pressed, hover, focused, normal).
enum class InteractableState : std::int32_t { Normal, Hover, Pressed, Focused, Disabled };
struct Interactable {
    InteractableKind kind = InteractableKind::Button;
    bool enabled = true;        // false: the Disabled state; never hovered, focused, pressed or clicked
    bool autoFocus = false;     // takes focus when nothing is focused (like UiControl.autoFocus)
    bool focusOnHover = false;  // the pointer entering it moves the keyboard / gamepad focus to it
    Vec2 size{0, 0};    // hit area [w, h] in the entity's local units; 0 = the bounds of the entity and its children
    Vec2 offset{0, 0};  // centre of the explicit area from the entity origin (ignored for size 0)
    InteractableSpace space = InteractableSpace::Auto;
    bool on = false;     // toggle: the value
    float value = 0.0f;  // slider: the value in [min, max]
    float min = 0.0f;    // slider: lowest value
    float max = 1.0f;    // slider: highest value
    float step = 0.0f;   // slider: keyboard / pad increment and snapping; 0 = continuous (keys move 1/20 of the range)
    InteractableAxis axis = InteractableAxis::
        X;  // slider: the track runs along the local x (min at the left) or y (min at the bottom) of the area
    Entity knob = kNullEntity;  // slider: entity moved along the track to the value
    Entity fill =
        kNullEntity;  // slider: entity whose scale along the axis becomes the fraction 0..1 (pivot at the track start)
    std::string label;  // accessibility label; "" = the text of the first Text among the entity and its children
    std::string key;    // localization key written into `label` ("" = none)
    Json keyArgs = Json::object();                        // values of the key's {placeholders}
    bool focused = false;                                 // runtime: has keyboard / gamepad focus
    bool hovered = false;                                 // runtime: the pointer is over it
    bool pressed = false;                                 // runtime: the pointer is held down on it
    InteractableState state = InteractableState::Normal;  // runtime: the one state the visuals show
};

// What a child of an Interactable does with its state, with no script: Show (the entity is active only while `when` holds) or
// Tint (the colour of the entity's Sprite / Shape2D / Text follows the state).
enum class VisualMode : std::int32_t { Show, Tint };
enum class VisualWhen : std::int32_t { Always, Normal, Hover, Pressed, Focused, Highlighted, Disabled, On, Off };
struct InteractableVisual {
    Entity target = kNullEntity;  // the Interactable to follow; empty = the nearest ancestor that has one
    VisualMode mode = VisualMode::Show;
    VisualWhen when = VisualWhen::Hover;     // Show: the condition that makes the entity active
    Color normal{1, 1, 1, 1};                // Tint: colour in the Normal state
    Color hover{1, 1, 1, 1};                 // Tint: colour in the Hover state
    Color pressed{1, 1, 1, 1};               // Tint: colour in the Pressed state
    Color focused{1, 1, 1, 1};               // Tint: colour in the Focused state (not hovered or pressed)
    Color disabled{0.5f, 0.5f, 0.5f, 0.6f};  // Tint: colour in the Disabled state
};

// ---- UiMotion: declared transitions of a UI element (the UI module plays them, engine/ui/src/motion.cpp)
// What a transition does to the element. The movement and scale are applied on top of the element's own Transform and the
// alpha on top of its Tint, in World::ui_motion_pose: the authored values are never changed and never saved.
enum class UiMotionPreset : std::int32_t {
    None,
    Fade,
    Scale,
    Pop,
    SlideUp,
    SlideDown,
    SlideLeft,
    SlideRight,
    Bounce,
    Shake,
    Pulse
};
// What happens when a leave transition ends: the element is hidden (set inactive), destroyed, or stays where it ended.
enum class UiMotionOnLeave : std::int32_t { Hide, Destroy, None };
struct UiMotion {
    // appear: plays when the element becomes active (the scene loads, or it is set active); leave: plays when `leaving`
    // is set to true; hover, press, focus, disabled: follow the state of its Button / Toggle / Slider / TextField /
    // Interactable; valueChanged: plays when the toggle / slider / Interactable value changes.
    // Per transition: preset, duration (s), delay (s), easing (a tween easing name, "" = the preset's own), amount (0 = default).
    UiMotionPreset appear = UiMotionPreset::None;
    float appearDuration = 0.25f;
    float appearDelay = 0.0f;
    std::string appearEasing;
    float appearAmount = 0.0f;
    UiMotionPreset leave = UiMotionPreset::None;
    float leaveDuration = 0.2f;
    float leaveDelay = 0.0f;
    std::string leaveEasing;
    float leaveAmount = 0.0f;
    UiMotionPreset hover = UiMotionPreset::None;
    float hoverDuration = 0.12f;
    float hoverDelay = 0.0f;
    std::string hoverEasing;
    float hoverAmount = 0.0f;
    UiMotionPreset press = UiMotionPreset::None;
    float pressDuration = 0.08f;
    float pressDelay = 0.0f;
    std::string pressEasing;
    float pressAmount = 0.0f;
    UiMotionPreset focus = UiMotionPreset::None;
    float focusDuration = 0.12f;
    float focusDelay = 0.0f;
    std::string focusEasing;
    float focusAmount = 0.0f;
    UiMotionPreset disabled = UiMotionPreset::None;
    float disabledDuration = 0.15f;
    float disabledDelay = 0.0f;
    std::string disabledEasing;
    float disabledAmount = 0.0f;
    UiMotionPreset valueChanged = UiMotionPreset::None;
    float valueChangedDuration = 0.25f;
    float valueChangedDelay = 0.0f;
    std::string valueChangedEasing;
    float valueChangedAmount = 0.0f;
    float stagger =
        0.0f;  // seconds between the `appear` of this element's children that have a UiMotion, in sibling order
    UiMotionOnLeave onLeave = UiMotionOnLeave::Hide;
    bool leaving = false;  // runtime: set it to true to play `leave`, then `onLeave` happens
};

// ---- UiMeter: a display-only bar with a trailing segment (the UI module animates it, engine/ui/src/meter.cpp)
enum class UiMeterDirection : std::int32_t { LeftToRight, RightToLeft, BottomToTop, TopToBottom };
// A health / energy / progress bar. UiBox.color and UiBox.texture draw its back. When `value` drops the fill snaps to the new
// value and a trail segment (trailColor) shows the lost part, then shrinks; when it rises a gain segment (gainColor) shows the
// new part at once and the fill catches up. The runtime fields hold the animation and are never saved.
struct UiMeter : UiBox {
    float value = 1.0f;  // the amount the bar shows, between min and max
    float min = 0.0f;    // the value of an empty bar
    float max = 1.0f;    // the value of a full bar
    Color fillColor{0.3f, 0.8f, 0.35f, 1.0f};
    Color trailColor{0.9f, 0.25f, 0.2f, 1.0f};  // the part just lost
    Color gainColor{1.0f, 1.0f, 1.0f, 0.85f};   // the part just gained, before the fill reaches it
    float trailDelay = 0.4f;                    // seconds the segment waits before the fill / trail moves
    float trailSpeed = 0.5f;  // fraction of the whole bar per second the segment shrinks; 0 = it jumps
    UiMeterDirection direction = UiMeterDirection::LeftToRight;
    std::int32_t segments = 0;  // > 1: tick marks that divide the bar into this many equal parts; 0 = none
    Color segmentColor{0, 0, 0, 0.6f};
    float padding = 2.0f;  // UI units between the box edge and the bar
    // The animation state (runtime only: not reflected, never saved):
    float shownFill = 0.0f;     // fraction (0..1) the solid fill shows
    float shownOther = 0.0f;    // the far end of the trail or gain segment (fraction 0..1)
    float shownLast = 0.0f;     // the fraction `value` had last frame
    float shownWait = 0.0f;     // delay still to wait (seconds)
    bool shownGaining = false;  // the segment is a gain (else a loss)
    bool shownStarted = false;  // the first update happened
    UiMeter() {
        size = {240, 24};
        color = {0.05f, 0.05f, 0.07f, 0.85f};
    }
};

// ---- NumberCounter: a Text whose number counts to its target (the UI module plays it, engine/ui/src/meter.cpp)
// Writes Text.text on the same entity: prefix + the number + suffix. `value` is the target; the shown number goes from where it
// was to the new `value` in `duration` seconds.
struct NumberCounter {
    float value = 0.0f;              // the target number
    float duration = 0.6f;           // seconds a count takes (0 = it jumps)
    std::string easing = "quadOut";  // a tween easing name
    std::int32_t decimals = 0;       // digits after the decimal point (0..9)
    std::string prefix;
    std::string suffix;
    bool thousandsSeparator =
        false;  // true: written in the current language's number format (grouped); false: plain digits
    // The count state (runtime only: not reflected, never saved):
    double shown = 0.0;     // the number shown now
    double from = 0.0;      // the number the count started from
    double target = 0.0;    // the `value` seen last frame
    float elapsed = 0.0f;   // seconds into the count
    bool counting = false;  // a count is running
    bool started = false;   // the first update happened (the first value is written at once)
    std::string finalText;  // Text.text for `value` itself (a saved scene holds this, never a mid-count number)
};

struct TextField : UiControl {
    std::string text;
    std::string placeholder;
    std::string keyboard;         // virtual keyboard layout; "" = the language's (virtual_keyboard.h)
    std::int32_t maxLength = 64;  // code points; 0 = unlimited
    bool caret = false;           // runtime: the caret is in the visible half of its blink
    // The editing contract (M98.6): code-point indices into `text`. selectionStart == selectionEnd means no selection.
    std::int32_t caretIndex = 0;
    std::int32_t selectionStart = 0, selectionEnd = 0;
    std::string composition;  // runtime: the IME's pre-edit string while the player is composing in this field, UTF-8
    std::int32_t compositionCaret = 0;  // runtime: the IME's caret inside `composition`, in code points
    // runtime: code points from compositionCaret the IME is converting (0 = none)
    std::int32_t compositionSelection = 0;
    bool password = false;  // draws every character as '*', and Copy / Cut do nothing
    float scrollX = 0.0f;   // runtime: how many UI units the text is scrolled to the left (keeps the caret in view)
    TextField() { size = {320, 48}; }
    // Puts caretIndex, selectionStart and selectionEnd inside 0..(code points of `text`). Called by the UI every frame, so a
    // scene that was loaded with a wrong index, or a script that shortened `text`, never leaves one outside. The usual state
    // of a field nobody edits (all three at 0) costs three comparisons, not a walk over the text; one that was edited costs a
    // count of the code points of its text (no allocation).
    void clamp_indices() {
        if (caretIndex == 0 && selectionStart == 0 && selectionEnd == 0) return;
        const std::int32_t n = std::int32_t(std::min<std::size_t>(utf8_length(text), 1000000));
        caretIndex = std::clamp(caretIndex, 0, n);
        selectionStart = std::clamp(selectionStart, 0, n);
        selectionEnd = std::clamp(selectionEnd, 0, n);
    }
};

// Container whose children are stacked in a column, scrolled and clipped to its rectangle.
struct ScrollList : UiBox {
    float spacing = 8.0f;
    Vec4 padding{8, 8, 8, 8};
    float scroll = 0.0f;        // runtime: pixels scrolled from the top
    float scrollSpeed = 40.0f;  // pixels per mouse-wheel notch
    bool fill = false;          // inside a column Panel: take the height the other children leave
    bool shrink = false;        // inside a column Panel: as tall as the content, up to the room the others leave
    ScrollList() { size = {320, 240}; }
};

// On-screen gamepad for phones and tablets: a stick and buttons that drive a virtual pad (Input's touch pad), so the
// actions bound to GamepadA, GamepadLeftStickRight... work on a touch screen without a change to the game. fa_ui hands
// their rectangles to Input and writes the runtime fields; fa_render draws them. Neither is focusable. Input takes only an
// axis-aligned rectangle: a TouchStick or TouchButton whose Transform (or a parent's) turns or scales it is drawn turned, but a
// finger is tested against (and the stick's offset measured in) the bounding box of that turned rectangle, so keep their
// rotation at 0 (a scale only grows the box).
enum class TouchStickSide : std::int32_t { Left, Right };
// A pad button, in fa::GamepadButton order (fa_ui checks the count), so scene does not depend on fa_platform.
enum class PadButton : std::int32_t {
    A,
    B,
    X,
    Y,
    Start,
    Back,
    Guide,
    DpadLeft,
    DpadRight,
    DpadUp,
    DpadDown,
    LeftShoulder,
    RightShoulder,
    LeftThumb,
    RightThumb
};

struct TouchStick : UiBox {
    TouchStickSide stick = TouchStickSide::Left;
    Color knobColor{1, 1, 1, 0.6f};
    bool touchOnly = true;  // drawn and active only while the player uses touch
    Vec2 value{0, 0};       // runtime: the finger's offset, length <= 1, +Y up
    bool pressed = false;   // runtime: a finger holds it
    bool shown = false;     // runtime: drawn this frame
    TouchStick() {
        size = {200, 200};
        safeArea = true;
        color = {1, 1, 1, 0.2f};
    }
};

struct TouchButton : UiBox {
    PadButton button = PadButton::A;
    std::string text;               // label; "" = none
    std::string key;                // localization key; "" = none. Replaces `text`
    Json keyArgs = Json::object();  // values of the key's {placeholders}
    std::string font;
    float fontSize = 32.0f;
    bool autoShrink = false;    // shrink the label (down to minFontSize) until it fits the button
    float minFontSize = 10.0f;  // autoShrink never goes under this font size (before ui.textScale)
    float maxTextScale = 0.0f;  // > 0: ui.textScale stops growing the label at this scale; 0 = no cap
    bool markup = false;        // true: [b], [c:colour] and [icon:name] in the label are tags (Text.markup)
    bool bold = false;          // true: the whole label is bold
    Color textColor{1, 1, 1, 0.9f};
    bool touchOnly = true;
    bool pressed = false;  // runtime: a finger holds it
    bool shown = false;    // runtime: drawn this frame
    TouchButton() {
        size = {96, 96};
        safeArea = true;
        color = {1, 1, 1, 0.2f};
    }
};

// The subtitles of the game: shows the lines that audio.play(path, { caption }) and ui.caption(text, seconds) put on the
// caption list (fa/scene/captions.h). The box is the area the captions may use (placement like any widget: anchor, pivot,
// safeArea, layer); the block of lines sits at its bottom edge and its background hugs the lines.
struct Captions : UiBox {
    std::int32_t maxLines = 3;   // lines shown at once; a new line drops the oldest
    Vec4 padding{16, 8, 16, 8};  // left, top, right, bottom between the background edge and the text
    std::string font;            // asset path to .ttf; "" = built-in font
    float fontSize = 28.0f;
    Color textColor{1, 1, 1, 1};
    Color speakerColor{1.0f, 0.82f, 0.35f, 1};
    Align align = Align::Center;
    float spacing = 4.0f;        // gap between lines
    Json lines = Json::array();  // runtime: [{text, speaker}] drawn now, oldest first (written by the engine)
    Captions() {
        size = {960, 180};
        anchor = {0.5f, 1.0f};
        pivot = {0.5f, 0.0f};
        safeArea = true;
        color = {0, 0, 0, 0.7f};
    }
};

enum class ChartKind : std::int32_t { Bar, Line };

// A bar or line chart drawn by the UI layer from `values`. The geometry is chart.h; the box is the whole chart (its colour is
// the background); the plot is the box minus `padding`.
struct Chart : UiBox {
    Json values =
        Json::array();  // [n, n, ...] one series, or [[n, ...], [n, ...]] several (a series per bar colour / line)
    ChartKind kind = ChartKind::Bar;
    Json colors =
        Json::array();         // colour of each series (a string or [r,g,b,a]); series beyond the list cycle through it
    Json min;                  // lowest value of the axis; null = automatic
    Json max;                  // highest value of the axis; null = automatic
    float baseline = 0.0f;     // the value bars grow from, and where the baseline rule is drawn
    bool showBaseline = true;  // draw the rule at `baseline` (when it is inside the axis)
    bool includeBaseline = true;  // automatic min / max always include `baseline` (zero by default)
    std::int32_t slots =
        0;       // samples the plot has room for; fewer values are right-aligned; 0 = as many as the longest series
    Json marks;  // sample indexes (numbers) where a thin vertical rule is drawn, e.g. the first day of a season
    Color baselineColor{1, 1, 1, 0.35f};
    Color markColor{1, 1, 1, 0.16f};
    float lineWidth = 2.0f;  // thickness of a line, in UI units
    float barGap = 0.2f;     // fraction of a slot left empty between the bars of neighbouring samples
    float padding = 6.0f;    // between the box and the plot, in UI units
    bool showLabels = true;  // write the axis maximum and minimum in the plot's corners
    std::int32_t decimals =
        -1;  // digits after the decimal separator of the labels; -1 = the digits the value has (at most 2)
    std::string font;
    float fontSize = 14.0f;
    Color textColor{1, 1, 1, 0.7f};
    std::int32_t hoverIndex = -1;   // runtime: the sample under the pointer, -1 = none
    std::int32_t hoverSeries = -1;  // runtime: its series, -1 = none
    Chart() {
        size = {480, 200};
        color = {0, 0, 0, 0.35f};
    }
};

// A named camera drawn inside the rectangle of this widget: the view is rendered into its own image of the widget's size (the
// camera's aspect follows the rectangle) and that image is drawn like the picture of a Video, so it is clipped by a ScrollList,
// layered by `layer` and mirrored in a right-to-left language like any widget.
struct CameraView : UiBox {
    std::string camera;         // id or name of the Camera entity to draw ("" = nothing)
    Color tint{1, 1, 1, 1};     // multiplied with the picture (alpha < 1 fades the view over what is below)
    bool pointerEvents = true;  // the pointer pressing, dragging and releasing over it sends ui.viewPointer events
    bool captureWheel =
        true;  // the wheel over it is sent as a ui.viewPointer event and kept from scripts that read input
    float resolution = 1.0f;  // pixels of the image per pixel of the rectangle (0.25 .. 2)
    CameraView() {
        size = {320, 240};
        color = {0, 0, 0, 0};
    }
};

// How a Video fills its rectangle: contain = all of the picture, bars of `color` where the shapes differ; cover = fills the
// rectangle, the overflowing edge of the picture is cut off; stretch = fills it by distorting the picture.
enum class VideoFit : std::int32_t { Contain, Cover, Stretch };

class VideoDecoder;  // fa/core/video.h

// What the video system (video.h) keeps per Video at run time. Never serialized. Copying it gives an EMPTY state (a decoder
// cannot be shared by two entities: the copy opens the file again), moving it keeps the state.
struct VideoRuntime {
    VideoRuntime() = default;
    VideoRuntime(const VideoRuntime&) {}
    VideoRuntime& operator=(const VideoRuntime& o) {
        if (this != &o) *this = VideoRuntime();
        return *this;
    }
    VideoRuntime(VideoRuntime&&) noexcept = default;
    VideoRuntime& operator=(VideoRuntime&&) noexcept = default;

    std::shared_ptr<VideoDecoder> decoder;  // null until the file is opened (and after it failed to open)
    std::string openedPath;                 // the `path` the decoder was opened from (a different `path` reopens)
    bool tried = false;                     // openedPath was tried (a failed open is not retried every step)
    double lastTime = 0.0;  // value `time` had after the last step (a different value means a script seeked)
    bool resume = false;    // a World snapshot put the position back: the next update takes the decoder there
};

// A video on the screen: the picture of an .mpg (MPEG-1 video, MP2 audio) drawn in the rectangle of the UiBox, its sound
// played on a mixer bus. Time follows the game clock: it pauses with the game and a headless run decodes exactly what a
// windowed one does.
struct Video : UiBox {
    std::string path;         // project path of the .mpg
    bool autoplay = true;     // start playing as soon as the file is open (also after `path` changes)
    bool loop = false;        // wrap to the start at the end instead of stopping
    float volume = 1.0f;      // 0..1 loudness of the sound
    std::string bus = "sfx";  // mixer bus of the sound: "sfx", "music" or "ui"
    VideoFit fit = VideoFit::Contain;
    Color tint{1, 1, 1, 1};  // multiplied with the picture (alpha < 1 fades the video over what is below)
    bool playing = false;    // runtime: advancing; set true to play (or restart after the end), false to pause
    bool ended = false;      // runtime: reached the end of the file (never while `loop`)
    float time = 0.0f;       // runtime: seconds into the video (assignable: seek)
    float duration = 0.0f;   // runtime: length in seconds; 0 until the file is open
    VideoRuntime rt;
    Video() {
        size = {640, 360};
        color = {0, 0, 0, 1};
    }
};

// ------------------------------------------------------------------ vfx ---
struct VfxDoc;  // an effect document (vfx.h)

// A child entity a Vfx made (an emitter or a light): which part of the document it came from, and the intensity a light started with.
// `part` is -1 once the play that made it has ended: an emitter then only waits for its particles to drain (see drainLeft).
struct VfxChild {
    Entity entity = kNullEntity;
    std::int32_t part = 0;
    float baseIntensity = 1.0f;
    float drainFor =
        0.0f;  // emitter: seconds after it stops emitting until its last particle is certainly gone (vfx.cpp, drain_bound)
    float drainLeft =
        -1.0f;  // emitter: < 0 while it emits; from the moment it stops, counts down drainFor in game seconds; at 0 it is removed
    std::int32_t origin =
        -1;  // emitter: the part it was made from; kept when `part` goes to -1 (vfx_measure tells the emitters of a one-step effect apart)
};

// What the effect system (vfx.h) keeps per Vfx at run time. Never serialized. Copying it gives an EMPTY state (the children belong to
// the entity they were made under: a copy starts its effect again), moving it keeps the state.
struct VfxRuntime {
    VfxRuntime() = default;
    VfxRuntime(const VfxRuntime&) {}
    VfxRuntime& operator=(const VfxRuntime& o) {
        if (this != &o) *this = VfxRuntime();
        return *this;
    }
    VfxRuntime(VfxRuntime&&) noexcept = default;
    VfxRuntime& operator=(VfxRuntime&&) noexcept = default;

    std::shared_ptr<const VfxDoc> doc;  // the version of the document this play started with
    std::string loadedEffect;           // the `effect` the document was loaded for (a different `effect` starts over)
    bool tried = false;                 // loadedEffect was tried (a file that failed is not read again every step)
    bool seen = false;                  // the system has looked at this Vfx (autoplay applied)
    bool finished = false;           // the effect ran to its end (or was stopped): `playing` set true again restarts it
    std::uint32_t started = 0;       // bit i: part i has started
    std::vector<VfxChild> children;  // the emitters and lights this play made
};

// A visual effect placed in the scene: plays the effect document `effect` (a *.vfx.json, docs/PARTICLES.md "Effect documents"). Its
// parts become child entities (emitters, lights) or happen once (a sound, a command) at their time on the document's timeline.
// `vfx.play` (a command, and `vfx.play()` in scripts) makes one of these at a position with autoDestroy on.
struct Vfx {
    std::string effect;    // project path of the *.vfx.json; changing it starts that effect from the beginning
    bool autoplay = true;  // start by itself when the system first sees this entity
    bool playing = false;  // runtime: advancing; set true to start (from the start when it had ended), false to pause
    bool loop = false;     // start again when the effect ends
    bool autoDestroy = false;  // remove this entity when the effect has ended and its emitters have emptied
    float speed = 1.0f;        // 1 = as written, 2 = twice as fast; scales the timeline, not the particles' own motion
    float time = 0.0f;         // runtime: seconds into the effect
    float duration = 0.0f;     // runtime: length of the effect in seconds; 0 until the document is read
    VfxRuntime rt;
};

// ------------------------------------------------------------ timeline ---
struct TimelineDoc;  // a timeline document (timeline.h)

// What the timeline system (timeline.h) keeps per Timeline at run time. Never serialized. Copying it gives an EMPTY state (a copy
// starts its timeline again), moving it keeps the state.
struct TimelineRuntime {
    TimelineRuntime() = default;
    TimelineRuntime(const TimelineRuntime&) {}
    TimelineRuntime& operator=(const TimelineRuntime& o) {
        if (this != &o) *this = TimelineRuntime();
        return *this;
    }
    TimelineRuntime(TimelineRuntime&&) noexcept = default;
    TimelineRuntime& operator=(TimelineRuntime&&) noexcept = default;

    std::shared_ptr<const TimelineDoc> doc;  // the version of the document this play started with
    std::string loadedPath;                  // the `path` the document was loaded for (a different `path` starts over)
    bool tried = false;                      // loadedPath was tried (a file that failed is not read again every step)
    bool seen = false;                       // the system has looked at this Timeline (autoplay applied)
    bool finished = false;  // the timeline ran to its end (or was stopped): `playing` set true again restarts it
    bool started = false;   // the first step of this play ran (the items at time 0 have fired)
    // The clock the system steps (seconds into the timeline, in double so steps of any size add up the same): `Timeline.time` is
    // this as a float. A `time` that is not the float of `lastTime` was assigned (a seek): the clock jumps there, nothing fires.
    double clock = 0.0;
    float lastTime = -1.0f;
    bool stopRequested = false;  // timeline_stop was called: the next step ends the music and clears the overlay
    bool presented = false;      // the host was given cards or fades that are still on screen
    int musicTrack = -1, musicItem = -1;  // the music item that plays now (-1 = none)
    bool musicMuted = false;              // the music is silenced because the timeline does not advance right now
    bool musicSeeked =
        false;  // the clock jumped (a seek, `from`) and the music has not followed yet: it starts where the clock is
    std::vector<Entity> targets;  // per track: the entity a property track writes (resolved once, again when it dies)
    std::vector<const Json*>
        lastRaw;  // per track: the stepping value written last (not written again while it is the same)
};

// A timeline placed in the scene: plays the document `path` (a *.timeline.json, docs/animation/ANIMATION_TIMELINE.md): property
// tracks move fields of entities (a camera track moves the Camera), and cards, fades, sounds, music, events and commands happen at
// their time. It is how a game plays its trailer or a cut-scene.
struct Timeline {
    std::string path;       // project path of the *.timeline.json; changing it starts that timeline from the beginning
    bool autoplay = false;  // start by itself when the system first sees this entity
    bool loop = false;      // start again when the timeline ends
    float speed = 1.0f;     // 1 = as written, 2 = twice as fast
    bool playing = false;   // runtime: advancing; set true to start (from the start when it had ended), false to pause
    float time = 0.0f;      // runtime: seconds into the timeline
    float duration = 0.0f;  // runtime: length of the timeline in seconds; 0 until the document is read
    TimelineRuntime rt;
};

// ------------------------------------------------------------ dialogue ---
// One conversation playing in the scene, from a `*.dialogue` document (fa/scene/dialogue.h, docs/DIALOGUE.md). The document says what
// is said; this component holds where the conversation is, so a saved game resumes it on the same line with the same variables.
// Every field is plain data and is saved with the scene (`scene.save`): there is no pointer to a parsed document here, the runner
// (dialogue_runner.h) loads the document by `file` whenever it needs it.
// DialogueRunner.state: where the conversation is.
enum class DialogueRunState : std::int32_t { Idle, Line, Choices, Ended };
struct DialogueDoc;  // a dialogue document (dialogue.h)

// One option of the choice list shown now: the index of the choice in the document's list and whether it can be taken.
struct DialogueListedChoice {
    int choice = 0;
    bool enabled = true;
};

// What the dialogue runner (dialogue_runner.h) keeps per DialogueRunner at run time. Never serialized. Copying it gives an EMPTY
// state (a copy loads its document again and, when it was mid-conversation, shows its line again), moving it keeps the state.
struct DialogueRuntime {
    DialogueRuntime() = default;
    DialogueRuntime(const DialogueRuntime&) {}
    DialogueRuntime& operator=(const DialogueRuntime& o) {
        if (this != &o) *this = DialogueRuntime();
        return *this;
    }
    DialogueRuntime(DialogueRuntime&&) noexcept = default;
    DialogueRuntime& operator=(DialogueRuntime&&) noexcept = default;

    std::shared_ptr<const DialogueDoc> doc;  // the version of the document this conversation started (or resumed) with
    std::string loadedFile;                  // the `file` the document was loaded for
    bool seen = false;         // the system has looked at this runner (autostart applied, a resumed line shown)
    bool listedValid = false;  // `listed` is the list of the choices shown now
    std::vector<DialogueListedChoice> listed;
};

struct DialogueRunner {
    std::string file;       // project path of the *.dialogue; changing it ends the conversation that was running
    std::string startNode;  // node to begin at; "" = the document's `@start`, else the node "start", else the first one
    bool autostart = false;  // begin by itself when the system first sees this entity active
    DialogueRunState state = DialogueRunState::
        Idle;            // runtime: idle (not started), line (waiting for advance), choices (waiting for choose), ended
    std::string node;    // runtime: the node the conversation is in ("" when idle)
    std::string lineId;  // runtime: the id of the line or choice list shown now ("" when none)
    Json cursor = Json::
        array();  // runtime: the position in the document, as a path of indexes (opaque; dialogue.snapshot has it too)
    Json variables =
        Json::object();            // runtime: the values of the `@var` variables, by name; a game may set any of them
    Json visits = Json::object();  // runtime: how many times each node was entered, by node name (`visits("node")`)
    Json chosen = Json::array();  // runtime: the ids of the `[once]` choices already taken (they are not offered again)
    DialogueRuntime rt;
};

// ------------------------------------------------------------------- 3D ---
// The retro 3D look (M80.4, docs/rendering/RENDERING_RETRO3D.md): the whole-game defaults are SceneSettings.retro3d*, a MeshRenderer overrides
// them field by field. MeshRenderer.affine and colorDither: inherit = the scene's value, off, on.
enum class Retro3dToggle : std::int32_t { Inherit, Off, On };
// MeshRenderer.filter: how the base texture of the standard mesh path is sampled; inherit = SceneSettings.retro3dFilter.
enum class MeshFilter : std::int32_t { Inherit, Linear, Nearest };
// SceneSettings.retro3dFilter and SceneSettings.fogMode.
enum class SceneFilter : std::int32_t { Linear, Nearest };
enum class FogMode : std::int32_t { Exp2, Linear };

// The channel of a displacement map that holds the height.
enum class DisplacementChannel { R, G, B, A };

// mesh: "cube" | "sphere" | "plane" | "cylinder" | "capsule" | "cone" | "quad"
//       or an asset path to a .gltf/.glb file ("assets/models/ship.glb").
struct MeshRenderer {
    std::string mesh = "cube";
    std::string texture;       // base color texture ("" = none / glTF material)
    std::string normalMap;     // tangent-space normal map ("" = none / glTF normalTexture)
    float normalScale = 1.0f;  // strength of the normal map
    Color color{1, 1, 1, 1};   // base color (multiplied with texture)
    Color tint{1, 1, 1, 1};    // per-entity RGB multiplied into the base color; does not split batches (alpha ignored)
    float metallic = 0.0f;
    float roughness = 0.6f;
    Color emissive{0, 0, 0, 1};
    float emissiveStrength =
        1.0f;  // HDR multiplier of the emissive light (glTF KHR_materials_emissive_strength): above 1 passes white and feeds bloom
    bool unlit = false;  // ignore lighting
    bool castShadows = true;
    bool receiveShadows = true;
    Vec2 uvScale{1, 1};  // texture tiling
    // M129.5a: a height map that builds real geometry on a static mesh (fa/scene/mesh_displacement.h); "" = none.
    std::string displacementMap;
    DisplacementChannel displacementChannel = DisplacementChannel::R;
    float displacementScale = 0.05f;  // metres of the model from the map's 0 to its 1
    float displacementMiddle = 0.5f;  // the value of the map that does not move the surface
    float displacementError = 0.0f;   // how far the geometry may be from the map, in metres; 0 = chosen from the scale
    std::string material;             // "" = the standard material; else a *.material.json (docs/SHADERS.md)
    Json materialParams =
        Json::object();  // per-entity overrides of the material's params and textures: {"glow": [1,0,0,1]}
    Json materialColors =
        Json::object();               // glTF material name -> [r,g,b,a] replacing that material's base color factor
    Json materials = Json::object();  // glTF material name -> the *.material.json of the parts that use it
    Json lods = Json::
        array();  // lower-detail meshes, nearest first: [{"mesh": "assets/lamp.lod1.glb", "distance": 12}, ...] (lod_mesh, fa/scene/lod.h)
    std::int32_t instances =
        0;  // 0 = one normal draw; N > 0 = N GPU instances read from the material's compute buffers
    float instanceBounds =
        0.0f;  // instances > 0: half-extent (local metres) of the box around the entity; 0 = never culled
    // The fields below belong to the lighting of M73 (docs/rendering/RENDERING_LIGHTING.md): they are read, written, validated and saved
    // today, and drawn by the package named in each doc string. Their defaults keep the look of every scene made before M73.
    float lightmapScale =
        1.0f;  // M73.4: texels per metre of the lightmap, as a multiple of the scene's density; 0 = not in the lightmap
    bool contributeGI = true;  // M73.4: the surface bounces light onto others in a bake and in the realtime GI
    bool receiveGI =
        true;  // M73.4: the surface is lit by the baked lightmap, the light probes (M73.4d) and, later, the realtime GI
    Entity probeAnchor =
        kNullEntity;  // M73.4d: the entity whose position samples the light probes; empty = the centre of the mesh's bounds
    float clearcoat = 0.0f;  // M73.6: strength of the clear coat layer (KHR_materials_clearcoat)
    float clearcoatRoughness = 0.03f;
    Color sheenColor{0, 0, 0, 1};  // M73.6: the cloth sheen layer's colour (KHR_materials_sheen); black = none
    float sheenRoughness = 0.5f;
    float anisotropy = 0.0f;          // M73.6: stretch of the highlight along the tangent (KHR_materials_anisotropy)
    float anisotropyRotation = 0.0f;  // degrees, turns the stretch direction around the normal
    float hair =
        0.0f;  // M82: how much the hair shading (two shifted highlights along the strand, a wrapped diffuse) replaces the GGX specular; 0 = off
    float hairShift = -0.1f;  // M82: where the primary highlight sits along the strand (negative toward the root)
    float hairSecondaryShift = 0.2f;       // M82: where the coloured secondary highlight sits (positive toward the tip)
    Color hairSecondaryColor{1, 1, 1, 1};  // M82: the colour of the secondary highlight
    float hairWrap = 0.3f;                 // M82: how far the diffuse light wraps past the terminator
    bool hairFlowMap = false;              // M82: the RG of the normal map is the strand direction instead of a bump
    float leafTransmission =
        0.0f;  // M111.2: how much of the light behind a two-sided leaf shows through it; 0 = off (the model's own value)
    Color leafTransmissionColor{
        1, 1, 1, 1};  // M111.2: the tint of that light, times the albedo; white leaves the model's own value
    float leafBacklightFalloff =
        2.0f;               // M111.2: how fast the glow dies off the light's axis; 2 leaves the model's own value
    float specular = 1.0f;  // M73.6: strength of the dielectric specular (KHR_materials_specular)
    float ior = 1.5f;       // M73.6: index of refraction (KHR_materials_ior)
    float transmission =
        0.0f;                // M73.6: how much light passes through instead of reflecting (KHR_materials_transmission)
    float thickness = 0.0f;  // M73.6: metres the light travels inside (KHR_materials_volume)
    Color attenuationColor{1, 1, 1, 1};
    float attenuationDistance = 0.0f;  // metres until attenuationColor is reached; 0 = the light is not tinted inside
    std::int32_t volumePriority =
        0;                     // M125: ray tracing, 0..255: of two glass volumes that overlap the higher one is there
    bool solidShadow = false;  // M125, M127.2: the shadows treat this mesh as solid (no light through it)
    bool translucentShadow = false;  // M127.2: a blended mesh lets light through its shadow-map shadow, in its colour
    CutoutShadow cutoutShadow = CutoutShadow::Hard;  // M127.2: how the holes of a cut-out mesh cut its shadow
    float subsurface = 0.0f;         // M73.5: screen-space subsurface scattering, for skin and wax (the strength)
    float subsurfaceRadius = 0.01f;  // M73.5: metres the diffuse light spreads (of the widest colour channel)
    Color subsurfaceColor{1.0f, 0.4f, 0.25f, 1.0f};  // M73.5: the spread of each colour channel, relative to the radius
    bool receiveDecals = true;                       // M73.5b: Decal components project onto this mesh
    std::int32_t decalLayer = 0;     // M73.5b: 0..15, the layer a Decal's `layers` mask is tested against
    std::int32_t lightChannels = 1;  // M127.3: bit mask (bits 0..7); a Light lights this mesh when the two share a bit
    float weatherResponse =
        1.0f;  // M109: 0..1, how much the Weather's wet and snowy look (wetness, snowCover, puddles) shows on this mesh
    // The wind of plants (M111.2b): read for a mesh that has the wind channel (COLOR_1 of the model, which the `tree` op writes) and for nothing else.
    float windStrength =
        0.0f;  // metres the top of the plant sways by itself, 0..10; 0 = only the scene's wind moves it
    float windFrequency = 0.5f;  // swings per second of all three levels, 0..20
    float sceneWind = 1.0f;      // how much the scene's wind (SceneSettings.wind, with its gusts) moves the plant, 0..4
    float branchWind = 1.0f;     // the branches' swing, 0..4 times its default
    float leafWind = 1.0f;       // the leaves' flutter, 0..4 times its default
    float windStiffness = 0.0f;  // 0..1: how much of the sway the plant resists; 1 = none
    // The fields below belong to the big worlds of M75 (docs/BIG_WORLDS.md): read, written and validated today, drawn by the
    // package named in each doc string. Their defaults keep the LOD of every scene made before M75.
    LodMode lodMode = LodMode::Distance;  // M75.1: what the thresholds of `lods` and `impostorDistance` measure
    float lodCrossFade = 0.0f;            // M75.1: seconds a switch between two LODs fades over; 0 = a hard switch
    std::string impostor;           // M75.1: the baked impostor atlas (*.impostor.json) drawn from impostorDistance on
    float impostorDistance = 0.0f;  // M75.1: where the impostor replaces the last LOD (unit: lodMode); 0 = never
    // The retro 3D look of M80.4 (SceneSettings.retro3d* are the defaults; the defaults here inherit them, so a scene that sets none looks as before).
    std::int32_t vertexSnap = -1;                   // M80.4: -1 = inherit, 0 = off, else the grid height in pixels
    Retro3dToggle affine = Retro3dToggle::Inherit;  // M80.4: screen-space linear texture coordinates
    MeshFilter filter = MeshFilter::Inherit;        // M80.4: sampler of the base texture
    std::int32_t colorDepth = -1;                   // M80.4: -1 = inherit, 0 = off, else bits per colour channel 1..8
    Retro3dToggle colorDither = Retro3dToggle::Inherit;  // M80.4: 4x4 ordered dither of the colour depth
    // M128.3, the ground texture of a terrain (Terrain.groundTexture).
    bool inGroundTexture = false;  // the mesh is composed into the ground texture it lies on and not drawn by itself
    float groundBlend = 0.0f;      // metres above the ground over which the mesh fades into its look; 0 = off
};
// M73.5b: a texture projected onto the 3D meshes inside the box of the entity (docs/rendering/RENDERING_DECALS_FOG.md,
// "Decals"). The box is the entity's world transform applied to the cube [-0.5, 0.5]^3; the decal projects along the
// entity's forward (-Z) and faces +Z.
struct Decal {
    std::string albedo;            // texture painted onto the surface; empty = only `color`
    std::string normal;            // optional normal map that bends the normal of the surface
    Color color{1, 1, 1, 1};       // tint multiplied with the albedo (flat paint when there is no texture)
    float opacity = 1.0f;          // 0..1 strength of the whole decal
    float normalStrength = 1.0f;   // 0..4 how strongly `normal` bends the surface
    float angleFade = 60.0f;       // degrees 0..90: fades out where the surface turns away from the decal
    std::int32_t sortOrder = 0;    // decals draw in ascending order, a larger one on top
    std::int32_t layers = 0;       // bit mask of the MeshRenderer.decalLayer values that receive it; 0 = every layer
    bool inGroundTexture = false;  // M128.3: composed into the ground texture under it instead of projected every frame
};
// M73.3b: a reflection probe captures the scene around its position into a small octahedral map (and its diffuse
// spherical harmonics) that fills the engine's probe atlas (docs/rendering/RENDERING_LIGHTING.md, "Reflection probes").
// The box (boxSize, boxOffset in the entity's local axes) is the region the probe lights: a lit mesh inside it reflects the
// probe (M73-P3c; blended with the next probe or the sky inside blendDistance of the box edge), a mesh outside every box
// reflects the sky.
enum class ProbeMode : std::int32_t { Baked, Realtime };
enum class ProbeClear : std::int32_t { Sky, Color };
enum class ProbeUpdate : std::int32_t { EveryFrame, TimeSliced, OnDemand };
struct ReflectionProbe {
    ProbeMode mode =
        ProbeMode::Baked;  // baked: read from bakedMap (probe.bake); realtime: captured while the game runs
    Vec3 boxSize{10.0f, 10.0f,
                 10.0f};  // metres: the region the probe lights, in the entity's local axes (scale applies)
    Vec3 boxOffset{0.0f, 0.0f, 0.0f};  // metres: where the box's centre is, from the entity's origin
    float blendDistance = 1.0f;        // metres: the fade-out band inside the box edge
    std::int32_t importance = 0;  // the probe with the larger importance wins where boxes overlap, and is evicted last
    std::int32_t resolution = 128;             // texels per side of the probe's octahedral map: 32, 64, 128 or 256
    float nearPlane = 0.1f;                    // metres: nearest distance the capture draws
    float farPlane = 100.0f;                   // metres: farthest distance the capture draws
    ProbeClear clear = ProbeClear::Sky;        // what the capture shows where no mesh is drawn
    Color clearColor{0.0f, 0.0f, 0.0f, 1.0f};  // used with clear color
    Json showTags = Json::array();  // culling mask like Camera.showTags: only entities with a tag are captured
    Json hideTags = Json::array();  // entities with one of these tags (or a parent that has) are not captured
    ProbeUpdate update = ProbeUpdate::TimeSliced;  // realtime only: every frame, one cube face per frame, or on demand
    std::string bakedMap;       // project-relative .probe.json written by probe.bake (the manifest of the pages)
    float intensity = 1.0f;     // multiplies what the probe reflects
    bool boxProjection = true;  // correct the reflection for the box (parallax): a nearby wall reflects where it is
};
// M73.4d: light probes for moving objects (docs/rendering/RENDERING_LIGHT_PROBES.md). A grid of probes over an axis-aligned box
// of the world (centred on the entity's world position + `offset`; the entity's rotation and scale do not turn it) plus optional single points.
// lightmap.bake traces the light at every probe and stores it as spherical harmonics next to the lightmap pages.
struct LightProbeGroup {
    Vec3 size{10.0f, 4.0f, 10.0f};  // metres, the box of the grid; 0 on an axis = one layer of probes on it
    float spacing = 2.0f;           // metres between two probes of the grid, 0.25..100
    Vec3 offset{0.0f, 0.0f, 0.0f};  // metres: the box's centre relative to the entity's world position
    bool grid = true;               // false = no grid, only `points`
    Json points = Json::
        array();  // extra probes [[x, y, z], ...] in world metres, up to 256; they light the objects close to them
    bool showGizmo = true;  // the editor draws the probes of this group as small spheres coloured by their baked light
};
// M73.5d: realtime global illumination without ray tracing: a grid of probes over an axis-aligned box of the world that the renderer
// captures a few at a time (the capture of a reflection probe, at 16 or 32 texels a face), each into a spherical-harmonics irradiance and
// depth moments (docs/rendering/RENDERING_LIGHT_PROBES.md, "Realtime global illumination"). The lit meshes read the grid (the diffuse
// light of the probes around each pixel, with a visibility test); the commands render.gi_grid and render.probes show what it holds.
struct RealtimeGI {
    Vec3 size{20.0f, 6.0f, 20.0f};    // metres, the box of the grid; 0 on an axis = one layer of probes on it
    Vec3 offset{0.0f, 0.0f, 0.0f};    // metres: the box's centre relative to the entity's world position
    float spacing = 2.0f;             // metres between two probes, 0.25..100
    std::int32_t probesPerFrame = 2;  // probes captured a frame (six faces each), 1..32
    std::int32_t resolution = 16;     // texels per side of a capture face: 16 or 32
    float intensity = 1.0f;           // 0..16 multiplies the light the grid gives
    float bounce = 1.0f;              // 0..1 how much of the grid's own light the captures see (the extra bounces)
    float hysteresis =
        0.9f;  // 0..0.99 how much of a probe's old value a new capture keeps (less flicker, slower reaction)
    float nearExclusion = 0.1f;  // metres 0.01..10: what is closer than this to a probe is not captured
    float maxDistance =
        30.0f;  // metres 1..1000: the farthest surface a probe sees; the depth moments are clamped to it
    float backfaceTolerance =
        0.25f;  // 0.02..0.9: a probe whose rays hit this fraction of back faces first is inside geometry
    std::int32_t raysPerProbe =
        64;  // M79: rays a probe traces in an update when render.rayTracing.gi is "probes", 16..256
    std::int32_t rtProbesPerFrame =
        16;  // M79: probes of this grid updated by rays a frame when render.rayTracing.gi is "probes", 1..64
    Json showTags = Json::array();  // culling mask like Camera.showTags
    Json hideTags = Json::array();  // like Camera.hideTags: what is not in the captures (the player, particles...)
};
// M126.2: probe volumes that place themselves (docs/rendering/RENDERING_PROBE_VOLUMES.md). One component gives a level its bounce
// light: probes in bricks of 4x4x4, dense near the static geometry that receives light and sparse in the air, placed and baked by
// lightmap.bake. The lattice is aligned with the world: the entity's rotation and scale do not turn it.
// The component is "ProbeVolume"; the struct has a longer name because the renderer has a ProbeVolume of its own (the box of a
// reflection probe, probe_select.h).
enum class ProbeVolumeMode : std::int32_t { Baked, Realtime };
struct ProbeVolumeComponent {
    ProbeVolumeMode mode = ProbeVolumeMode::Baked;
    bool fitScene = true;  // the box is that of the static geometry that receives light, grown by one coarse cell
    Vec3 size{20.0f, 6.0f, 20.0f};  // metres, the box when fitScene is false
    Vec3 offset{0.0f, 0.0f, 0.0f};  // metres: the box's centre relative to the entity's world position, fitScene false
    float minSpacing = 1.0f;        // metres between the probes of the finest bricks, 0.25..100
    float maxSpacing = 8.0f;        // metres between the probes of the coarsest: minSpacing times 1, 2, 4 ... 64
    float density = 1.0f;           // 0..8: how near geometry splits a brick, in cells of that brick
    bool skyOcclusion = true;       // the sky is kept apart, so a sky that changes is followed
    float intensity = 1.0f;         // 0..16 multiplies the light the volume gives
    float bounce = 1.0f;            // 0..1 how much of the light beyond the first bounce is kept
    float backfaceTolerance =
        0.25f;  // 0.02..0.9: a probe whose rays hit this fraction of back faces first is inside geometry
    float maxDistance =
        30.0f;  // metres 1..1000: the farthest surface a probe sees; the depth moments are clamped to it
    Json showTags = Json::array();  // culling mask like Camera.showTags
    Json hideTags = Json::array();  // like Camera.hideTags: what the volume does not see (the player, particles...)
    bool showGizmo = true;          // the editor draws the bricks of this volume
    Json hours = Json::array();     // hours of the day, 0..24, each baked into its own set of light
    // mode realtime: the captures, as RealtimeGI's.
    std::int32_t probesPerFrame = 4;  // probes captured a frame (six faces each), 1..32
    std::int32_t resolution = 16;     // texels per side of a capture face: 16 or 32
    float hysteresis = 0.9f;          // 0..0.99 how much of a probe's old value a new capture keeps
};
enum class LightType : std::int32_t { Directional, Point, Spot, Area };
enum class LightShape : std::int32_t { Rectangle, Disc, Tube };
enum class ShadowFilter : std::int32_t { Pcf, Hard, Pcss };
enum class LightMode : std::int32_t { Realtime, Baked, Mixed };
struct Light {
    LightType type = LightType::Directional;  // directional lights point along the entity's forward (-Z rotated)
    Color color{1, 1, 1, 1};
    float intensity = 1.0f;
    float range = 10.0f;       // point/spot attenuation distance (meters)
    float spotAngle = 30.0f;   // spot cone half-angle (degrees)
    bool castShadows = false;  // directional (cascades), point and spot lights (the shadow atlas, with a budget)
    // The fields below belong to the lighting of M73 (docs/rendering/RENDERING_LIGHTING.md); the doc string of each says whether it is drawn yet
    // (the shadow fields are, since M73.2a) or names the package that brings it.
    float innerAngle =
        0.0f;  // M73.1a: spot cone half-angle (degrees) inside which the light is at full strength; 0 = as today
    LightShape shape = LightShape::Rectangle;  // M73.1b: type area only
    Vec2 size{
        1.0f,
        1.0f};  // M73.1b: type area (a tube uses x as its length and y as its thickness); a directional cookie's tile, metres
    std::string
        cookie;  // M73.1b: texture projected by a spot light (perspective), a directional one (tiled) or a point light (equirectangular, a cube of 6 faces)
    std::string ies;  // M73.1b: IES profile (.ies) of a point or spot light's distribution
    std::int32_t shadowResolution =
        0;                          // M73.2: texels of the light's shadow map; 0 = the engine picks from the distance
    float shadowBias = 0.0f;        // M73.2a: depth offset in metres; 0 = the engine's own
    float shadowNormalBias = 0.0f;  // M73.2: offset along the normal; 0 = the engine's own
    ShadowFilter shadowFilter = ShadowFilter::Pcf;
    float shadowSoftness = 1.0f;  // M73.2: penumbra size with shadowFilter pcss
    float shadowDistance = 0.0f;  // M73.2: how far from the camera the light shadows; 0 = the scene's shadowDistance
    LightMode mode = LightMode::Realtime;  // M73.4: realtime, baked into lightmaps, or mixed
    float volumetric = 0.0f;  // M73.5: strength of the light shafts of this light in the volumetric fog; 0 = none
    float contactShadowLength = 0.0f;  // M73.2c: metres of the screen-space contact shadow ray of this light; 0 = none
    std::string function;              // "" = none; else a *.material.json of kind "light": the light's drawn picture
    Json functionParams = Json::object();  // values for the params and textures of `function`
    std::int32_t lightChannels = 1;  // M127.3: bit mask (bits 0..7) of the channels this light shines on (-1 = all)
};

struct ClipRuntime;  // what the Animator keeps while it plays *.anim.json clips (src/clip_animator.h)

// Owner of the ClipRuntime of an Animator. A copy starts EMPTY (the bindings belong to the entity tree they were made
// for; the copy binds to its own); a move keeps the contents.
class ClipRuntimeBox {
public:
    ClipRuntimeBox();
    ~ClipRuntimeBox();
    ClipRuntimeBox(const ClipRuntimeBox& other);
    ClipRuntimeBox& operator=(const ClipRuntimeBox& other);
    ClipRuntimeBox(ClipRuntimeBox&&) noexcept;
    ClipRuntimeBox& operator=(ClipRuntimeBox&&) noexcept;
    ClipRuntime* get() const { return p_.get(); }
    ClipRuntime& ensure();  // creates it on first use

private:
    std::unique_ptr<ClipRuntime> p_;
};

// What an Animator does with the movement of the clip's root bone (Animator.rootMotion, docs/animation/ANIMATION_3D_MOTION.md, "Root motion").
enum class RootMotionMode : std::int32_t { Off, Planar, Full };

// Where the root bone is at time 0 of `clip` (root motion): what the visible pose keeps of the extracted axes.
// `clip` is the clip index it was sampled from (-1 = not sampled).
struct AnimRootStart {
    int clip = -1;
    Vec3 pos{0, 0, 0};
    float yaw = 0.0f;  // radians
};

struct AnimBlendDef;  // a state's `blend` (anim_blend.h)

// Which transitions may take over while a transition's cross-fade runs (its `interrupt`, anim_graph.h).
enum class AnimInterrupt : std::uint8_t { None, Source, Destination, Any };

// What the state machine (anim_graph.h) of an Animator, or of a 2D layer, keeps between steps besides the path of its
// state. A save keeps what a graph uses of it in Animator.blendState.
struct AnimMachineRuntime {
    std::string active;   // the path the machine is in; a `state` that differs from it was written by a script
    double cycles = 0.0;  // cycles the state has played since it was entered (`exitTime`)
    // {machine path, the child it was left at}: the machines with `history`.
    std::vector<std::pair<std::string, std::string>> history;
    std::string fadeFrom;  // the state the transition of the running cross-fade was taken from
    AnimInterrupt interrupt = AnimInterrupt::Destination;  // ... and its `interrupt`
    bool reverse = false;                                  // the state's speed is negative: what plays runs backwards
    bool fadeTail = false;          // a clip that does not loop ended during its cross-fade, which goes on
    std::uint16_t shortStates = 0;  // transitions in a row out of states that have no length
    bool shortWarned = false;
};

// A transition an Animator took, as animator.state lists it. Runtime only: not saved and not part of the state hash.
struct AnimTransitionRecord {
    std::uint64_t step = 0;        // World::frame() when it was taken
    std::string layer;             // "" = the base machine
    std::string from, to, reason;  // state paths, and what made it happen
};
inline constexpr std::size_t kAnimTransitionLog = 32;  // how many an Animator remembers (per machine of a 3D one)
// The last kAnimTransitionLog transitions of a machine. anim_log_transition makes the slots at the first one, with room
// for the usual texts, and writes over them after that: a warm step that takes a transition allocates nothing.
struct AnimTransitionLog {
    std::vector<AnimTransitionRecord> slots;
    std::size_t taken = 0;  // every transition logged, also the ones written over since

    std::size_t size() const { return std::min(taken, slots.size()); }
    // 0 is the oldest one kept.
    const AnimTransitionRecord& operator[](std::size_t i) const { return slots[(taken - size() + i) % slots.size()]; }
};

// One point of a blend state being played.
struct AnimBlendVoice {
    int clip = -1;  // as AnimSource::clip
    float duration = 0.0f;
    float weight = 0.0f;
    float time = 0.0f;   // seconds into its clip
    float from = 0.0f;   // ... at the start of this step
    float moved = 0.0f;  // seconds it moved in this step, wraps included
    AnimRootStart root;
};

// The blend a source plays (anim_blend.h): `def` null for a source that plays one clip.
struct AnimBlendLayer {
    std::shared_ptr<const AnimBlendDef> def;
    std::string state;                   // the state it was made for
    std::vector<AnimBlendVoice> voices;  // one per point of `def`
    // The sync track (anim_sync_track): the marker names the shared phase is measured between, and per voice where each
    // is and how long the part that follows it is (voices x max(1, marks)).
    std::vector<std::string> marks;
    std::vector<float> markAt, markLen;
    double phase = 0.0;  // 0..1: the shared one, or the dominant clip's when the blend is not synced
    int dominant = 0;    // the heaviest voice
    bool fresh = false;  // entered and not moved yet: an event at time 0 is still to fire
};

// One layer of what the glTF Animator is mixing (AnimatorRuntime::sources): a clip, or a blend of clips.
struct AnimSource {
    int clip = -1;      // the model's animations first, then AnimatorRuntime::extraClips
    float time = 0.0f;  // seconds into it
    bool loop = true;
    float weight = 1.0f;                            // over the sources under it, before its fade
    float fadeElapsed = 0.0f, fadeDuration = 0.0f;  // fading in over the sources under it (0: not fading)
    int fadeCurve = 0;     // the easing of that fade, an index of clip_ease_names() (anim_clip.h)
    bool reverse = false;  // under another source: it goes on playing backwards
    bool frozen = false;   // under a `"from": "frozen"` fade: AnimatorRuntime::frozenPose, or this clip held still
    using RootStart = AnimRootStart;
    RootStart root;
    Vec3 travel{0, 0, 0};  // what the root moved and turned in this step's span of the clip
    float travelYaw = 0.0f;
    AnimBlendLayer blend;  // with a blend, `clip` and `time` are those of its dominant voice
};

struct AnimGraphAsset;  // a *.animgraph.json file (anim_graph.h)

// An Animator with a `graph`: the file and the inline fields merged (anim_graph_sync, anim_graph.h).
struct AnimGraphRuntime {
    std::string path;                            // the `graph` it was built for
    std::shared_ptr<const AnimGraphAsset> file;  // the last one that loaded
    bool built = false;
    int sincePoll = 0;                             // steps since the last look at the file
    Json fromParams, fromStates, fromTransitions;  // the inline fields it was merged from
    Json params, states, transitions;              // the merged machine
    Json markers;                                  // the file's `markers`: clip name -> sync markers
    std::string problem;                           // the load error already said
    // A change under a started machine that no step has acted on yet (anim_graph_ensure merges between two steps): the
    // fields of AnimGraphChange (anim_graph.h).
    bool reloaded = false, stateGone = false, stateChanged = false;
};

struct AnimLayers;  // the layers of a 3D Animator (src/anim_layers_runtime.h)

// Owner of the AnimLayers of an Animator: null without layers, and a copy of the Animator copies it.
class AnimLayersBox {
public:
    AnimLayersBox();
    ~AnimLayersBox();
    AnimLayersBox(const AnimLayersBox& other);
    AnimLayersBox& operator=(const AnimLayersBox& other);
    AnimLayersBox(AnimLayersBox&&) noexcept;
    AnimLayersBox& operator=(AnimLayersBox&&) noexcept;
    AnimLayers* get() const { return p_.get(); }
    AnimLayers& ensure();  // creates it on first use
    void reset();

private:
    std::unique_ptr<AnimLayers> p_;
};

// What the animation system (animation.h) keeps per Animator at run time. Never serialized; copying an Animator copies it.
struct AnimatorRuntime {
    std::shared_ptr<const SkeletonAsset> skeleton;
    std::string skeletonPath;  // the model `skeleton` was loaded from
    std::uint64_t skeletonLimitsGen =
        0;                   // World::import_limits_generation() it was loaded under: read again when it differs
    bool started = false;    // the first update ran (initial clip / state entered)
    bool warned = false;     // a problem was already logged (once per animator)
    std::string activeClip;  // clip the animator is playing (its `clip` field differing means a script changed it)
    // The clips being mixed, bottom first. The last one plays `activeClip`, at Animator.time and Animator.loop (copied
    // into it before a use); the ones under it fade out. Empty: the bind pose. Today at most two.
    std::vector<AnimSource> sources;
    AnimMachineRuntime machine;  // the state machine of this Animator (not its 2D layers)
    AnimTransitionLog log;       // the last transitions
    // The pose a `"from": "frozen"` fade fades from (the `frozen` source). Not saved: after a load that source's clip is
    // sampled where it was held.
    Pose frozenPose;
    // animator_aim: where the bone it aims from rests on the model, found once per skeleton and `from`. Not saved.
    std::shared_ptr<const SkeletonAsset> aimSkeleton;
    std::string aimFrom;
    Vec3 aimOrigin;
    float prevTime =
        -1.0f;  // time of the previous step, the start of the window of events to fire (-1: the clip just started)
    float lastTime = 0.0f;  // value `time` had after the last update (a different value means a script seeked)
    bool finished = false;  // a non-looping clip reached its end (transitions with onFinish)
    std::vector<std::string> triggers;         // trigger() calls, true for one update
    std::vector<std::string> conditionsSeen;   // `when` texts already warned about (anim_graph.h)
    std::vector<std::string> conditionsQuiet;  // ... and those looked at that had nothing to say (triggers)
    AnimGraphRuntime graph;                    // Animator.graph
    ClipRuntimeBox clip;  // *.anim.json clips: bindings, driven fields, layers (empty while the Animator plays a glTF)
    // 3D clip files (anim3d.h): the `clips` of an Animator that plays a glTF model, converted to the model's bones. Their indices
    // follow the model's own animations (clip index >= skeleton->clips.size() is extraClips[index - size]).
    std::shared_ptr<const std::vector<AnimClip>> extraClips;  // null: none; the layers share it
    Json extraClipsFrom;  // the `clips` value extraClips was built from (a change rebuilds them)
    bool extraClipsBuilt = false;
    std::vector<std::string>
        clipWarnings;  // what the last build of extraClips dropped (bones the model lacks...), once logged
    // The morph targets this Animator wrote into MorphWeights at its last step (sorted): one that leaves the pose (a clip stopped,
    // a cross-fade finished) is written once more with 0, then released to the game (write_morph_weights, animation.h).
    std::vector<std::string> morphWritten;
    Pose pose;  // the animated pose the palettes were built from, before IK3D (empty until the first build)
    // The pose after the clip and IK3D, before SpringBones (spring_bones.h) moves the chains: the springs start from it every step
    // and the palettes are rewritten from it plus the swinging chains. Empty until a component that solves on top of the clip has run.
    Pose solvedPose;
    // Set by update_animators every step: the entity has a SpringBones (which starts from `solvedPose`) or a Face (whose eye bones
    // are turned on it). Without either the copy of the pose into `solvedPose` is skipped (it is empty then and a reader falls
    // back to `pose`).
    bool needsSolvedPose = false;
    // Set while a Ragdoll poses this skeleton from its bodies or blends it back (engine/runtime/src/ragdoll.cpp): the
    // pose is built every step, and IK3D and root motion leave the character alone.
    bool ragdollPose = false;
    // Set while some bones of an animated Ragdoll are physical: the pose is built every step, but IK3D and root motion go on.
    bool ragdollPartial = false;
    std::uint64_t ragdollSerial = 0;  // baseSerial of the palettes the Ragdoll wrote last
    // A BoneAttachment hangs from a bone of this entity (set by prepare_bone_attachments every step), or a script asked where one
    // is (boneTransform; stays set). Either way the pose is built every step, whatever rateByDistance says: simulation reads it.
    bool boneTarget = false;
    bool boneQueried = false;
    // Which write of the palettes animator_apply_pose made last: a number taken from one counter shared by every Animator, so it
    // never repeats, not even after the runtime was reset or the component added again. A system that rewrites the palettes every
    // step (SpringBones) sees that another writer (a rebuilt clip pose, IK3D) replaced its palettes when the number is not the one it left.
    std::uint64_t poseSerial = 0;
    // Poses that jumped from the one before: a clip started with no fade, or a stop. `cutPending` until the palettes of the
    // new pose are written. Physics gives a body on a bone no velocity for such a step.
    std::uint32_t cuts = 0;
    bool cutPending = false;
    // The last write that was not derived (animator_apply_pose): the pose BoneConstraints and SpringBones put theirs on top of.
    // A system whose pose they start from (the eyes of a Face) looks here: a write on top of its own kept what it did.
    std::uint64_t baseSerial = 0;
    // ---- Root motion (Animator.rootMotion, animation.h). The extraction runs in the sequential part of the step, the pose jobs only read.
    // The root bone: -2 = not resolved, -1 = the model has none, else the node; `rootChain` runs from the top-most ancestor to it.
    // `rootNodeKey` (the rootBone text) and `rootNodeFor` (the skeleton) are what it was resolved for: a change resolves it again.
    int rootNode = -2;
    std::string rootNodeKey;
    const SkeletonAsset* rootNodeFor = nullptr;
    std::vector<int> rootChain;
    RootMotionMode rootModeSeen =
        RootMotionMode::Off;  // the mode the last pose was built with (a change rebuilds the pose)
    // True from the step that made a movement (Animator.rootDelta, rootYawDelta) until apply_root_motion (runtime/root_motion.h) used it.
    bool rootPending = false;
    bool rootWarned = false;  // the controller warning of apply_root_motion was given
    // Update rate by distance (Animator.rateByDistance, update_animation_rates): a hint the rendering camera writes, presentation state that is
    // never saved, hashed or replayed. How often the pose is rebuilt: 1 = every step, 2 or 4 = every 2nd or 4th step, 0 = not at all (the
    // entity is out of the camera's view). Time, events and the state machine always run; only the palette is skipped.
    std::uint8_t rateEvery = 1;
    std::uint8_t rateSkipped = 0;  // steps since the pose was last built
    bool palettePending = false;   // a step wanted a new pose and skipped it: the next allowed step builds it
    // ---- Layers (`layers` of a glTF Animator). A layer plays on a runtime of its own, inside `layers` of the Animator's:
    // there `layer` is its name ("" for the Animator itself), `speedScale` its `speed` and `syncPhase` (>= 0) the point of
    // the cycle it is told to be at (`sync`).
    AnimLayersBox layers;
    std::string layer;
    float speedScale = 1.0f;
    float syncPhase = -1.0f;
    // ---- MotionMatcher (motion_match.h). Written by its step and consumed by the next update_animators: the pose it
    // shows replaces this Animator's, which is then not built, and a layer with `"sync": "base"` follows its clip.
    bool matched = false;
    bool matchedLoop = false;
    float matchedTime = 0.0f, matchedDuration = 0.0f;  // seconds into the clip it plays, and that clip's length
};

// Skeletal animation of a skinned glTF model, played by the animation system every fixed step (headless runs too).
struct Animator {
    std::string model;  // glTF to animate; "" = the `mesh` of the MeshRenderer on the same entity
    std::string clip;   // clip playing now (glTF animation name, or a key of `clips`); "" = bind pose
    Json clips =
        Json::object();  // keyframed 2D clips: {"walk": "anim/hero_walk.anim.json"}; used when there is no glTF `model`
    // 2D clips and glTF models: [{"name": "arms", "clip": "shoot", "weight": 1, "mode": "override", "mask": ...}]; a
    // mask lists part paths in 2D and bones in 3D
    Json layers = Json::array();
    float speed = 1.0f;  // playback speed multiplier (1 = authored speed, 0 = frozen)
    bool loop = true;
    bool playing = true;
    bool rateByDistance =
        false;          // far or off-screen: rebuild the pose less often (QualityLimits.animationFullRateDistance...)
    float fade = 0.2f;  // seconds of cross-fade when `clip` is changed by assignment
    Json params = Json::object();  // state machine: parameters and their start values {"speed": 0, "jump": false}
    Json states =
        Json::object();  // state machine: {"idle": {"clip": "Idle", "loop": true, "speed": 1, "onEnter": "event"}}
    Json transitions =
        Json::array();             // state machine: [{"from": "idle", "to": "run", "when": "speed > 0.1", "fade": 0.2}]
    std::string graph;             // *.animgraph.json: the base that params, states and transitions add to or replace
    Json events = Json::array();   // clip events: [{"clip": "Walk", "time": 0.3, "name": "footstep"}]
    std::string state;             // state machine: current state ("" = the first state of `states`)
    float time = 0.0f;             // runtime: seconds into the current clip (assignable: seek)
    Json values = Json::object();  // runtime: current value of every parameter
    RootMotionMode rootMotion = RootMotionMode::Off;  // what the root bone's movement does to the entity
    std::string rootBone;                             // the bone it is taken from; "" = the rig's root, else the hips
    Vec3 rootDelta{
        0, 0, 0};  // runtime: the movement of the last step in the entity's own frame, model units (before its scale)
    float rootYawDelta = 0.0f;           // runtime: the turn of the last step, degrees around Y
    Json blendWeights = Json::object();  // runtime: the weight of each clip of the blend that plays
    Json blendState = Json::object();    // runtime: what resumes a blend state (phase, times, fade)
    // Runtime, not reflected. The renderer reads `palette`: one skinning matrix per joint of skin 0 (jointGlobal *
    // inverseBind, in the glTF's model space); empty while there is no skin. Written by update_animators (animation.h).
    // C++ that writes it by hand adds one to rt.poseSerial, or the renderer keeps the pose it had.
    std::vector<Mat4> palette;
    // Runtime, not reflected: the palette of every skin of the model (index = glTF skin; the importer's rigid skins come
    // after the file's own). A mesh is drawn with the palette of its own skin; `palette` is skinPalettes[0].
    std::vector<std::vector<Mat4>> skinPalettes;
    AnimatorRuntime rt;
};

// What a GeometryCache does at the end of its range.
enum class GeometryCacheLoop : std::int32_t { Once, Loop, PingPong };
// Where a GeometryCache's frames are while it plays: see the `playback` field.
enum class GeometryCachePlayback : std::int32_t { Auto, Stream, Gpu };

// Plays a deforming mesh animation imported as a geometry cache (.fageo, docs/assets/ASSETS_GEOMETRY_CACHE.md). The clock runs
// in the fixed step (update_geometry_caches, geo_cache_player.h); the renderer streams and draws the frame of `time`.
struct GeometryCache {
    std::string cache;                // .fageo path
    std::string track;                // "" = every track of the cache
    std::string material;             // material of every slot `materials` does not name
    Json materials = Json::object();  // slot name of the cache -> *.material.json
    std::string texture;
    std::string normalMap;
    Color color{1, 1, 1, 1};
    float metallic = 0.0f;
    float roughness = 0.6f;
    float time = 0.0f;  // seconds from the first frame of the cache
    float speed = 1.0f;
    bool playing = true;
    GeometryCacheLoop loop = GeometryCacheLoop::Loop;
    bool backwards = false;  // runtime: a ping-pong is on its returning half
    float startTime = 0.0f;
    float endTime = 0.0f;  // 0 = the last frame
    bool interpolate = true;
    bool castShadows = true;
    bool receiveShadows = true;
    GeometryCachePlayback playback = GeometryCachePlayback::Auto;
};

// The weights of the morph targets (blend shapes) of the model on this entity (M108). `names` (a JSON array of strings) are targets of the model by name, empty
// = the model's own order (the engine never fills it); `weights[i]` belongs to `names[i]`. The Animator writes it when a clip has weight tracks; a script or a game may set it.
struct MorphWeights {
    Json names = Json::array();  // array of strings
    ArrayF32 weights;
};
// The weight of the target `name` (0 when the component has no such name or no entry for it).
float morph_weight(const MorphWeights& m, std::string_view name);
// Sets the weight of `name`, appending the name when it is absent (and padding `weights` with zeros up to it).
void morph_set_weight(MorphWeights& m, std::string_view name, float w);
// The index of `name` in `names`, or -1.
int morph_index(const MorphWeights& m, std::string_view name);
// A hash of the names (in order; an entry that is not a string counts as an empty name): what a system that maps names to targets
// keeps to see that the list changed, one number to compare per step instead of the names.
std::uint64_t morph_names_hash(const MorphWeights& m);

// How a LipSync gets the time of its visemes (LipSync.mode): `Track` follows a `*.visemes.json` on the engine clock, `Live` reads the
// voice that is playing on `source` while it plays.
enum class LipSyncMode : std::int32_t { Track, Live };
// What a LipSync writes (LipSync.target): `Auto` picks the first that the entity has (MorphWeights, then Puppet2D, then SpriteAnimator).
enum class LipSyncTarget : std::int32_t { Auto, Morph, Puppet2D, Sprite };

// What update_lip_sync (lip_sync.h) keeps per LipSync between steps. Never serialized; copying a LipSync copies it.
struct LipSyncRuntime {
    // The value a driven field had before LipSync (`base`) and the one LipSync wrote last (`written`). A field that no longer
    // equals `written` was posed again by a clip or a script: it is the new base.
    struct Slot {
        float base = 0.0f, written = 0.0f;
        bool active = false;
    };
    std::array<float, 15> smooth{};  // the smoothed weight of each viseme (kVisemeCount of them)
    float presence =
        0.0f;        // 0..1: how much the voice holds the mouth (ramps with `smoothing` after a start and a stop)
    double t = 0.0;  // seconds into the track, in double
    float lastTime = 0.0f;  // the `time` this system wrote last: a different value is a seek
    bool prevPlaying = false, prevSource = false, engaged = false;
    std::int32_t kind = 0;  // what was driven last: 0 nothing, 1 morph, 2 puppet2d, 3 sprite
    // Morph: the target indices per viseme and per mouth channel (jawOpen, smile, mouthRound, mouthWide, cheekPuff), built from
    // the names whose hash is `namesHash`; `mode` 0 = no targets known, 1 = viseme targets, 2 = channel targets.
    std::uint64_t namesHash = 0;
    std::vector<std::vector<int>> visemeTargets, channelTargets;
    std::vector<float> scratchValue;  // per step, kept so a step allocates nothing
    std::vector<char> scratchTouched;
    std::int32_t mode = 0;
    bool mapped = false;
    std::vector<Slot> slots;  // morph: per target index; puppet2d: mouthOpen, mouthSmile, mouthRound
    // Sprite: what the animator had before the voice took it, and the frame of each viseme.
    bool taken = false;
    std::string savedClip;
    std::int32_t savedColumns = 1, savedRows = 1, savedFirst = 0, savedLast = 0, savedFrame = 0;
    bool savedPlaying = true, savedEnded = false;
    float savedTime = 0.0f;
    Json framesSeen;
    std::string sheetTexture;              // the texture and sheet the frames were read from
    std::shared_ptr<const void> sheetKey;  // (an assets::Sheet, kept so the same address means the same sheet)
    bool sheetSeen = false;
    std::array<std::int32_t, 15> frameOf{};
    std::uint32_t frameMask = 0;
    std::int32_t cells = 1;
    // Problems already logged (once each).
    std::string warnedTrack, warnedFrames;
    bool warnedNoTarget = false, warnedSource = false, warnedSprite = false, warnedNames = false;
};

// Makes a face speak (M108): turns the visemes of a voice into mouth shapes. Fields only here; update_lip_sync does the work.
// docs/animation/ANIMATION_FACES.md.
struct LipSync {
    std::string visemes;  // asset path of a *.visemes.json
    Entity source =
        kNullEntity;  // the entity whose AudioSource is the voice; starting it starts the track; empty = `playing` does
    LipSyncMode mode = LipSyncMode::Track;
    LipSyncTarget target = LipSyncTarget::Auto;
    float weight = 1.0f;           // 0..1: how much of the mouth the voice drives
    float smoothing = 0.04f;       // seconds the written values take to follow the visemes
    Json frames = Json::object();  // viseme name -> frame index of the SpriteAnimator sheet (any subset)
    bool playing = false;          // true while the track runs; set true to start it from the beginning
    float time = 0.0f;             // runtime: seconds into the track
    std::string viseme;            // runtime, read-only: name of the viseme that weighs most now
    float activity = 0.0f;         // runtime, read-only: 0 = silent, 1 = a full sound
    LipSyncRuntime rt;
};

struct MoodsDoc;

// What update_face (face.h) keeps per Face between steps. Never serialized. Copying it gives a FRESH state (like Puppet2D's): a
// duplicated face draws its own blink times instead of blinking in step with the original, and takes nothing it does not own;
// moving it keeps the state.
struct FaceRuntime {
    FaceRuntime() = default;
    FaceRuntime(const FaceRuntime&) {}
    FaceRuntime& operator=(const FaceRuntime& o) {
        if (this != &o) *this = FaceRuntime();
        return *this;
    }
    FaceRuntime(FaceRuntime&&) noexcept = default;
    FaceRuntime& operator=(FaceRuntime&&) noexcept = default;

    // A float Face drives: `pre` is what it had before Face wrote (what the Animator or LipSync left), `written` what Face wrote.
    // face_begin_step gives `pre` back while the field still holds `written`, so the systems that run before Face see their own
    // values; a field somebody rewrote since is left alone.
    struct Slot {
        float pre = 0.0f, written = 0.0f;
        bool active = false;
    };
    static constexpr int kChannels = 17;     // kFaceChannelCount (fa/scene/viseme.h; face.cpp asserts it)
    std::array<float, kChannels> moodRaw{};  // the mood `moodSeen` names, at full weight
    std::array<float, kChannels> mood{};     // the blended mood, per face channel
    std::array<float, kChannels> moodTo{};   // the mood being blended to (the named mood times moodWeight)
    float moodLeft = 0.0f;                   // seconds the blend still takes
    bool started = false;            // the first step ran (the mood and the look start at their target, not at 0)
    std::string moodSeen, moodPath;  // the mood and document `moodTo` was read for
    std::shared_ptr<const MoodsDoc>
        docSeen;              // the document `moodTo` was read from; held, so a reloaded one never shares its address
    double time = 0.0;        // seconds on this face's own clock
    double nextBlink = -1.0;  // `time` of the next blink (-1 = to be drawn)
    double blinkStart = 0.0;
    bool blinking = false;
    float blinkCurve = 0.0f;           // 0..1: how shut the lids are because of the blink
    float lookX = 0.0f, lookY = 0.0f;  // the smoothed look, -1..1
    float yawSign = 1.0f;  // the side the look was last turned to (a target straight behind does not flip it)
    Vec3 eyeTarget{};      // the look target in world space; `hasTarget` says whether there is one
    bool hasTarget = false;
    // Morph targets: the target indices per face channel (lookX/lookY: positive and negative halves), built from the names whose
    // morph_names_hash is `namesHash` (a step compares one number, never the names).
    std::uint64_t namesHash = 0;
    bool mapped = false;
    std::array<std::vector<int>, kChannels> pos, neg;
    // The targets that are no face channel and no viseme (an imported expression such as "happy"): `Face.mood` drives the one it
    // names, in place of the channels of that mood.
    struct MoodTarget {
        int index = 0;
        std::string name;    // lower case
        float level = 0.0f;  // the blended weight
        bool mood = false;   // named like a mood, so the face has something to drive before one is set
    };
    std::vector<MoodTarget> moodTargets;
    bool moodByTarget = false;       // the mood `moodSeen` names is one of `moodTargets`
    std::vector<Slot> morphSlots;    // per target index
    std::vector<float> morphValue;   // scratch, one per target index
    std::vector<char> morphTouched;  // scratch: 1 where some channel drives the target
    std::array<Slot, 8>
        puppetSlots{};  // Puppet2D: eyeOpen, browRaise, mouthOpen, mouthSmile, mouthRound, lookX, lookY, headTurn
    // 3D eyes: the nodes `eye_l` and `eye_r` of the skeleton at `eyeSkeleton` (-1 = none) and the turn each carries between steps.
    std::shared_ptr<const SkeletonAsset> eyeSkeleton;  // held, so a reloaded skeleton is never taken for this one
    std::array<std::int32_t, 2> eyeNode{-1, -1};
    std::array<Quat, 2> eyeTurn{};
    std::array<Quat, 2> eyeApplied{};  // the rotation last written to each eye bone
    std::uint64_t eyeSerial = 0;       // Animator baseSerial after this system's own write
    bool eyesDriven = false;           // an eye bone is driven (lookX and lookY are not written to morph targets)
    bool warned = false;               // "nothing to drive" or a bad mood was already logged
};

// Looks, blinks and moods of a face (M108): the eyes follow a target within limits, blink on their own, and the face holds a
// mood. Fields only here; update_face does the work. docs/animation/ANIMATION_FACES.md.
struct Face {
    Entity lookAt = kNullEntity;       // the entity the eyes (and head) look at; empty = `lookPoint` when `lookAtPoint`
    Entity lookOrigin = kNullEntity;   // the entity the look is measured from (the head); empty = this entity
    Vec3 lookPoint{0.0f, 0.0f, 0.0f};  // a world point to look at when `lookAt` is empty and `lookAtPoint` is true
    bool lookAtPoint =
        false;  // true = look at `lookPoint` when `lookAt` is empty (false and no lookAt = straight ahead)
    float lookWeight = 1.0f;         // 0..1: how far the look goes (0 = straight ahead)
    float lookYawLimit = 40.0f;      // degrees the eyes may turn sideways
    float lookPitchLimit = 25.0f;    // degrees the eyes may turn up and down
    bool blink = true;               // blink on its own
    Vec2 blinkInterval{2.0f, 6.0f};  // [min, max] seconds between two blinks
    float blinkDuration = 0.15f;     // seconds one blink takes (shut and open again)
    std::string mood =
        "neutral";  // the expression: a built-in (neutral, happy, sad, angry, surprised, afraid, disgusted, thinking) or one of `moods`
    float moodWeight = 1.0f;  // 0..1: how strongly the mood shows
    float moodBlend = 0.25f;  // seconds a change of mood takes
    std::string moods;        // asset path of a *.moods.json with moods of your own (optional)
    FaceRuntime rt;
};

// The range blinks are spaced in, as update_face uses it: [min, max] seconds with min >= 0 and max >= min (a NaN counts as the
// default end; a swapped or negative pair is put right, never an error). Face.blinkInterval is bounded to 0..3600 by reflection.
inline Vec2 face_blink_range(const Face& f) {
    auto fix = [](float v, float fallback) { return std::isfinite(v) ? std::clamp(v, 0.0f, 3600.0f) : fallback; };
    const float lo = fix(f.blinkInterval.x, 2.0f);
    const float hi = fix(f.blinkInterval.y, 6.0f);
    return Vec2{std::min(lo, hi), std::max(lo, hi)};
}

// What update_ik3d (ik3d.h) keeps per IK3D between steps. Never serialized; copying an IK3D copies it.
struct IK3DRuntime {
    std::vector<Quat> turn;    // per solver: the look-at turn carried between steps (smoothing)
    std::vector<float> lift;   // per solver: the smoothed ground offset of a foot, model units
    float pelvisShift = 0.0f;  // the smoothed vertical shift of the pelvis, model units
    bool started = false;      // the first step ran (smoothing starts from the first answer, not from zero)
    bool warned = false;       // a problem was already logged (once per component)
};

// What update_bone_attachments (bone_attachment.h) keeps per BoneAttachment between steps. Never serialized.
struct BoneAttachmentRuntime {
    std::string warned;  // the problem already logged: the same one is not logged again
};

// Keeps this entity on a bone of a skinned model (docs/animation/ANIMATION_3D_ATTACH.md): while it applies, the entity's
// world matrix is the bone's, then `offset`, `rotation` and `scale`; the Transform is not used, and never written.
struct BoneAttachment {
    Entity target = kNullEntity;  // the entity with the model; empty = the nearest ancestor with an Animator
    std::string bone;             // socket, bone (node) name or rig role with side ("hand_r")
    Vec3 offset{0, 0, 0};         // from the bone, in the bone's space
    Vec3 rotation{0, 0, 0};       // degrees, as Transform.rotation
    Vec3 scale{1, 1, 1};
    bool inheritScale = true;  // false: the bone's and the target's scale do not resize the entity
    bool enabled = true;
    BoneAttachmentRuntime rt;
};

// What a Ragdoll is doing: following its animation, simulated by physics, or coming back from the floor.
enum class RagdollState : std::int32_t { Animated, Ragdoll, GettingUp };

// A character that physics can take over (docs/animation/ANIMATION_RAGDOLL.md). Its bodies are its direct children with a
// BoneAttachment, a RigidBody3D and a Collider3D (`ragdoll.create` makes them); the runtime system (engine/runtime,
// ragdoll.cpp) lets them go, poses the model from them and brings it back.
struct Ragdoll {
    RagdollState state = RagdollState::Animated;
    std::string rootBone;        // the pelvis: "" = the bone of the topmost body
    bool selfCollision = false;  // its own bodies collide with each other
    Json getUpClips = Json::array();
    std::string resumeState;  // Animator.state written when getting up ends ("" = left as it is)
    bool autoGetUp = false;
    float settleSpeed = 0.15f;       // m/s: the pelvis is slow under this
    float settleTime = 1.0f;         // seconds (counted in steps) it has to stay slow to be settled
    float blendTime = 0.5f;          // seconds of the blends into and out of the get-up clip
    Vec3 impulse{0, 0, 0};           // N*s given at the next step it is physical, then cleared
    std::string impulseBone;         // the bone `impulse` hits ("" = all of it)
    bool settled = false;            // runtime: physical and at rest for settleTime
    Json progress = Json::object();  // engine state that is saved with the scene: not for writing
    ArrayF32 fromPose;               // engine state: the pose a get-up started from (translation, rotation per node)
    ArrayF32 anchor;                 // engine state: the entity's world matrix when the bodies were last placed
    // Muscles, partial physics and hits (engine/runtime/src/ragdoll_muscles.cpp).
    float power = 0.0f;                 // 0 = limp .. 1 = the joints of its physical bodies hold the animation
    Json strengths = Json::object();    // {bone: factor} of `power` for that bone and everything below it
    float balance = 0.0f;               // 0 .. 1: pull of a physical pelvis towards its animated place
    Json physicalFrom = Json::array();  // bones whose subtrees are physical while animated
    float fallImpulse = 0.0f;           // N*s: a hit this strong makes it go limp; 0 = none does
    Json reactions = Json::object();    // engine state that is saved with the scene: hits, grabs, muscles
    std::string warnedBones;            // runtime: the bone names already reported as unknown
    bool holdsSeen = false;             // runtime: the holds of `reactions` were looked at once since it was made
};

// 3D inverse kinematics on the skinned model of the Animator on the same entity (docs/ANIMATION.md, "3D IK"): after the
// animation poses the bones each fixed step, `solvers` adjust them. A solver is an object {type, ...}: "twoBone" (an arm or a leg:
// root, mid, end, target, pole), "lookAt" (a head or an eye: bone, target, limits) or "foot" (a leg on the ground: thigh, shin,
// foot; a ray down finds the ground, the pelvis lowers to fit). They apply in order.
struct IK3D {
    bool enabled = true;           // false: the animated pose is drawn untouched
    float weight = 1.0f;           // 0 = the animated pose, 1 = the solved pose; multiplies every solver's own weight
    Json solvers = Json::array();  // [{"type": "lookAt", "bone": "head", "target": "player"}, ...]
    std::string pelvis =
        "root";            // foot placement: the bone moved down when the ground is lower (or up when it is higher)
    float rayUp = 0.5f;    // foot placement: world units above the animated foot the ground ray starts
    float rayDown = 0.8f;  // foot placement: world units below the animated foot the ray reaches
    std::int32_t groundMask =
        -1;  // foot placement: layers the ray hits (bitmask, -1 = all); the entity's own colliders are ignored
    float pelvisSmooth =
        0.1f;  // foot placement: seconds the pelvis and the feet take to settle on a new height (0 = at once)
    float maxPelvisDrop = 0.4f;   // foot placement: the most the pelvis goes down, model units
    float maxPelvisRise = 0.15f;  // foot placement: the most the pelvis goes up, model units
    Json status = Json::array();  // runtime: one object per solver {name, type, active, reached, error, ...}
    IK3DRuntime rt;
};

// -------------------------------------------------------------------------------------------------------- crowds ---
// How a crowd agent is drawn this frame, from the nearest to the cheapest (M115.2): `Full` = its own skinning (a real animated pose),
// `Baked` = a frame of a baked clip (one palette frame shared by every agent of the same clip and phase), `Impostor` = a frame of
// the animated impostor atlas (a card), `Culled` = not drawn (outside the view or past the budget). The numbers are the `tier` of
// CrowdInstance (crowd_render.h) and are stable: a renderer and a test may compare them.
enum class CrowdTier : std::uint8_t { Full = 0, Baked = 1, Impostor = 2, Culled = 3 };

// What the crowd system keeps per Crowd between steps, struct of arrays: index i of every vector is the same agent. Never serialized;
// copying a Crowd copies it. Every vector has the same size (an agent that left keeps its slot with `alive` 0 until the system
// compacts the arrays and raises `version`).
struct CrowdRuntime {
    std::vector<Vec3> position;  // world metres
    std::vector<Vec3> velocity;  // world metres per second
    std::vector<float> facing;   // yaw in radians about +Y (0 looks along +Z)
    std::vector<float>
        phase;  // 0..1 of the clip's length: the agent's own offset, drawn once from `seed` and world.rng()
    std::vector<std::uint32_t> clipIndex;  // 0 idle, 1 walk, 2 run (the order of Crowd.clips)
    std::vector<std::uint32_t> tint;       // 0xRRGGBB multiplied into the agent's colour (0xFFFFFF = unchanged)
    std::vector<CrowdTier> tier;           // how the agent is drawn now
    std::vector<std::uint8_t> alive;       // 1 = a live agent, 0 = a free slot
    // What changes how the agent moves from now on, so it travels with the agent when a Crowd is copied and is part of the state hash:
    // its own walking speed (0.9 to 1.1 times Crowd.speed), how long it has wanted to move without moving, and whether it stands at
    // its goal. What the system keeps outside the component (and a copy of a Crowd therefore loses): the grid and flow fields (rebuilt
    // from the scene), whether `crowd.set_goal` asked to run (back to walking), and the count of spawn calls (only mixes the next
    // spawn's draws, which come from world.rng() as well).
    std::vector<float> speedFactor;
    std::vector<float> stuckTime;  // seconds
    std::vector<std::uint8_t> arrived;
    // For the motion vectors of the renderer: where the agent was and which way it faced one simulation step ago (the same as the
    // current ones when it was just spawned, and for the step after a position written from outside, a teleport). The renderer reads
    // them only when they have as many entries as `position`; a system that does not keep them leaves them empty (no motion of its own
    // is drawn for the agents, only the animation moves in the velocity image). Not in the state hash: they follow from the others.
    std::vector<Vec3> prevPosition;
    std::vector<float> prevFacing;
    std::uint64_t version = 0;  // raised every time the set of agents changes (spawn, clear, compaction)
    bool started = false;       // the initial `count` agents were spawned
    bool warned = false;        // a problem was already logged (once per component)
};

// The most agents one Crowd keeps (Crowd.count and crowd.spawn stop here); the graphics presets lower it further (maxCrowdAgents).
inline constexpr std::int32_t kMaxCrowdAgents = 100000;

// A crowd of agents that walk to a goal and avoid each other, drawn as instances of one skinned model (M115.2, docs/NAVIGATION.md,
// "Crowds"). This is only the configuration: the agents are runtime data (CrowdRuntime), not entities, and they are not saved with
// the scene: a copy of the struct in C++ keeps its agents, but an entity duplicated or a prefab instanced goes through JSON, which has only this
// configuration, so that copy starts its own crowd. `count` agents are spawned inside `spawnArea` when the scene starts; scripts and commands add, remove and redirect agents.
// The box fields (`spawnArea`, `bounds`) are objects {"min": [x, y, z], "max": [x, y, z]} in world space.
struct Crowd {
    std::string model;  // asset path of the skinned model (.glb/.gltf) every agent shows
    Json clips =
        Json::object();  // {"idle": name, "walk": name, "run": name}: clip names of the model or paths of 3D clip files
    std::string impostor;             // asset path of an animated impostor atlas for the far tier (optional)
    std::int32_t count = 0;           // agents spawned at the start, 0..kMaxCrowdAgents
    Json spawnArea = Json::object();  // {"min": [x, y, z], "max": [x, y, z]}: where the first agents appear
    Vec3 goal{0, 0, 0};               // where the agents walk to
    Json goals = Json::array();    // optional list of [x, y, z]: each agent walks to one of them (the goal when empty)
    Json bounds = Json::object();  // {"min": [x, y, z], "max": [x, y, z]}: the area of the navigation grid
    float cellSize = 0.5f;         // metres a cell of the navigation grid is wide
    float speed = 1.4f;            // walking speed, metres per second
    float maxSpeed = 3.0f;         // the fastest an agent runs, metres per second
    float radius = 0.3f;           // the space an agent takes, metres
    float avoidance = 0.5f;        // 0..1: how strongly agents steer around each other
    float neighbourRadius = 3.0f;  // metres an agent looks around for others to avoid
    std::int32_t maxNeighbours = 8;  // the most others an agent considers
    std::int32_t seed = 0;  // 0..2147483647 (read as a u32): mixed with world.rng() for each agent's own phase and tint
    float tint = 0.0f;      // 0..1: how much each agent's colour differs from the model's
    CrowdRuntime rt;
};

// ------------------------------------------------------------------------------------------------ motion matching ---
struct MotionMatcherCache;  // the loaded database, its clips bound to the model's bones (src/motion_match.cpp)

// What the motion matcher (motion_match.h) keeps per MotionMatcher between steps. Never serialized; copying a MotionMatcher copies it.
struct MotionMatcherRuntime {
    std::int32_t entry = -1;  // the index in the database of the frame being played (-1 = none yet)
    float clipTime = 0.0f;  // seconds into the clip of `entry` (the row's own time when it was chosen, then advancing)
    float sinceSearch = 0.0f;     // seconds since the last search
    float costTrajectory = 0.0f;  // the cost parts of the chosen frame at the last search
    float costFeet = 0.0f;
    float costHips = 0.0f;
    float costTotal = 0.0f;
    std::uint32_t searches = 0;     // searches made so far
    std::uint32_t jumps = 0;        // searches that moved to another frame
    std::uint32_t rowsVisited = 0;  // rows the last search weighed
    // Inertial blend (M115.5): per node of the model, what the pose the last jump left behind still differs by (the local
    // translation to add, the local rotation to put in front), fading to 0 over `blendTime` as `blendElapsed` grows. Empty while no
    // blend runs.
    std::vector<Vec3> offsetPosition;
    std::vector<Quat> offsetRotation;
    float blendElapsed = 0.0f;
    // Early searches (the playing row is far from where the character is asked to go, or its clip has ended): while they keep
    // finding the row already playing they come further apart, `searchBackoff` seconds at least, doubling up to `searchInterval`; 0 =
    // the first one is not delayed. Any jump, a new database or a search at the regular time that moves to another row resets it.
    float searchBackoff = 0.0f;
    // MotionMatcher.weights as the search reads them (trajectory, feet, hips), read again only when the Json differs from
    // `weightsSource`.
    float weightValues[3] = {1.0f, 1.0f, 1.0f};
    Json weightsSource;
    bool weightsRead = false;
    std::uint64_t databaseGen =
        0;  // the generation of the database `entry` indexes (a different one resets the search)
    std::shared_ptr<const MotionMatcherCache>
        cache;                   // never changed in place: a matcher that needs another one makes a new one
    Vec3 lastPosition{0, 0, 0};  // the entity's place at the last step (the velocity it moved at)
    bool hasLastPosition = false;
    bool started = false;
    // Problems already logged, one bit per kind (kWarn*): each kind is said once per component.
    std::uint8_t warned = 0;
    static constexpr std::uint8_t kWarnNoDatabase = 1;   // `database` is empty
    static constexpr std::uint8_t kWarnDatabase = 2;     // the database or one of its clips does not load
    static constexpr std::uint8_t kWarnWeightPart = 4;   // `weights` names a part that does not exist
    static constexpr std::uint8_t kWarnWeightValue = 8;  // a weight that is not a number
    // Foot lock (MotionMatcher.footLock): per foot (the rig's left then right foot), whether it is pinned, how strongly (1 pinned, fading
    // to 0 over the release blend) and where, in world space.
    struct FootLock {
        bool locked = false;
        float weight = 0.0f;
        Vec3 target{0, 0, 0};
        bool contact = false;  // the foot is planted in the row now playing (before any pin)
    };
    std::array<FootLock, 2> foot{};
    // The last jumps to another frame, oldest first (at most kMaxJumpLog), for the debug view (anim3d.motion_debug).
    struct Jump {
        std::uint32_t step = 0;  // the matcher's step count when it jumped
        std::int32_t from = -1;  // row of the database that was playing (-1 = none: the first frame)
        std::int32_t to = -1;    // row it jumped to
        float cost = 0.0f;       // the weighted cost of `to`
        float stayCost = -1.0f;  // what staying on `from` would have cost (-1 = unknown)
    };
    static constexpr std::size_t kMaxJumpLog = 8;
    std::vector<Jump> recentJumps;
    std::uint32_t steps = 0;  // steps the matcher posed its Animator
};

// Picks every `searchInterval` seconds the frame of a motion database (anim3d.motion_db, *.motiondb.json) whose pose and future path
// best fit where the character wants to go, and plays on from there (M115.5). It drives the pose of the Animator on the same entity.
// Only the configuration is saved: `desiredVelocity` and `desiredFacing` are set by a script every step (or taken from the
// CharacterController3D when `followController` is on).
struct MotionMatcher {
    std::string database;  // asset path of the *.motiondb.json
    Json weights = Json::
        object();  // {"trajectory": w, "feet": w, "hips": w}: how much each part of the cost counts (1 each when missing)
    float searchInterval = 0.1f;    // seconds between two searches (0.016..1)
    float blendTime = 0.2f;         // seconds a jump to another frame takes to blend in (0..1)
    bool footLock = true;           // keep a planted foot where it is (the IK3D foot solvers)
    bool followController = true;   // take desiredVelocity and desiredFacing from the CharacterController3D
    Vec3 desiredVelocity{0, 0, 0};  // where the character wants to go, metres per second in world space
    float desiredFacing = 0.0f;     // the yaw it wants to look at, radians about +Y
    bool mirror = true;             // allow the mirrored entries of the database
    MotionMatcherRuntime rt;
};

// ------------------------------------------------------------- physics ---
enum class BodyType : std::int32_t { Static, Dynamic, Kinematic };
enum class ColliderShape : std::int32_t { Box, Circle, Capsule };

struct RigidBody2D {
    BodyType type = BodyType::Dynamic;
    float gravityScale = 1.0f;
    float linearDamping = 0.0f;
    float angularDamping = 0.05f;
    bool fixedRotation = false;    // true for platformer characters
    bool bullet = false;           // continuous collision for fast objects
    Vec2 velocity{0, 0};           // world units/s; read/write — writes are applied before the next physics step
    float angularVelocity = 0.0f;  // degrees/s
};

struct Collider2D {
    bool enabled = true;  // false: the collider is switched off (no queries, no contacts), the component stays
    ColliderShape shape = ColliderShape::Box;
    Vec2 size{32, 32};       // box: width,height; capsule: width,height (vertical)
    float radius = 16.0f;    // circle radius
    Vec2 offset{0, 0};       // local offset from the entity origin
    bool isTrigger = false;  // sensor: reports overlaps, no collision response
    float friction = 0.4f;
    float restitution = 0.0f;  // bounciness 0..1
    float density = 1.0f;
    std::int32_t layer = 0;  // collision layer 0..31 (this collider's category bit)
    std::int32_t mask = -1;  // bitmask of layers it collides with (-1 = all)
    bool oneWay = false;     // one-way platform: only blocks bodies coming from above (+Y side of the entity)
};

// A Box2D joint between this entity's body and another one (or the world). Put it on the body entity; both entities need a
// RigidBody2D or Collider2D. Lengths and anchors are in world units (pixels), angles in degrees; gameplay never sees meters.
// Anchors are in the entity's local space and scaled with its Transform.scale, like Collider2D.offset. Revolute angles are
// measured from the relative angle of the two bodies when the joint was created (0 = the creation pose); prismatic
// translation is 0 where the two anchors coincide.
enum class JointType2D : std::int32_t { Revolute, Distance, Prismatic, Weld };
struct Joint2D {
    JointType2D type = JointType2D::Revolute;
    Entity connected =
        kNullEntity;    // the other body; empty = fixed to the world (connectedAnchor is then a world position)
    Vec2 anchor{0, 0};  // joint point in this entity's local space
    Vec2 connectedAnchor{
        0, 0};        // joint point in the connected entity's local space (a world position when `connected` is empty)
    Vec2 axis{1, 0};  // prismatic: slide direction in this entity's local space (normalised by the engine)
    bool collideConnected = false;  // the two bodies still collide with each other
    float length = 0.0f;  // distance: rest length; 0 = the distance between the anchors when the joint is created
    bool enableLimit = false;
    float lowerLimit = 0.0f;      // revolute: degrees; prismatic: translation; distance: minimum length (world units)
    float upperLimit = 0.0f;      // revolute: degrees; prismatic: translation; distance: maximum length (world units)
    bool enableMotor = false;     // revolute and prismatic: drive towards motorSpeed; distance: needs enableSpring
    float motorSpeed = 0.0f;      // revolute: degrees/s; prismatic and distance: world units/s
    float maxMotorTorque = 0.0f;  // largest torque (revolute) or force (prismatic, distance) the motor may use
    bool enableSpring = false;    // revolute, prismatic, distance: soft constraint along the free axis
    float springHertz = 0.0f;     // spring stiffness in cycles per second; weld: 0 = rigid, above 0 = soft
    float dampingRatio = 0.0f;    // 0 = bounces forever, 1 = no overshoot
    Vec2 reactionForce{0, 0};     // runtime: force the joint applies to hold the bodies together
    float reactionTorque = 0.0f;  // runtime: torque the joint applies
    float angle = 0.0f;           // runtime: revolute and weld: current joint angle in degrees
    float translation = 0.0f;     // runtime: prismatic: slide position; distance: current length (world units)
};

// Simple 3D physics for arcade games: spheres and oriented boxes (they follow the entity's world rotation), automatic
// continuous collision. Dynamic boxes are rigid bodies: contacts apply torque (inertia tensor from size and mass), so
// they tip over, tumble and settle; lockRotation keeps a box upright. A sphere is an arcade rolling ball while
// rollWithMotion is on (the default); with it off the sphere is a rigid body too (contacts spin it, so it rolls).
struct RigidBody3D {
    BodyType type = BodyType::Dynamic;
    float mass = 1.0f;
    float gravityScale = 1.0f;
    float linearDamping = 0.0f;
    Vec3 velocity{0, 0, 0};         // m/s, read/write
    Vec3 angularVelocity{0, 0, 0};  // deg/s around x,y,z, read/write; integrated into Transform.rotation
    bool rollWithMotion = true;     // sphere colliders: arcade rolling (spin matches the motion); false = rigid sphere
    float rollingFriction = 0.02f;  // rollWithMotion spheres: rolling resistance instead of sliding friction (>= 0)
    float angularDamping = 0.0f;    // rotation drag (>= 0): angularVelocity decays by 1 / (1 + dt * damping) per step
    bool lockRotation = false;      // contacts never spin the body (characters, upright crates, sliding balls)
    float chainDrag = 1.0f;         // extra damping (1/s) of a dynamic body in a chain of 3+ jointed bodies; 0 = off
    Vec3 centerOfMass{0, 0, 0};  // of a dynamic body, from the centre of the collider, on the entity's axes (x scale)
    Vec3 inertiaScale{1, 1, 1};  // multiplies the inertia about each of the body's own axes (0.001..1000)
};

// Box and Sphere are the primitive shapes; Capsule is a segment along the entity's local Y plus a radius; Convex is the
// convex hull of a mesh's vertices; Mesh is the mesh's triangles (static bodies only); Heightfield is the grid of heights
// of the Heightfield3D on the same entity (terrain; static bodies only).
enum class ColliderShape3D : std::int32_t { Box, Sphere, Capsule, Convex, Mesh, Heightfield };
struct Collider3D {
    bool enabled = true;  // false: the collider is switched off (no queries, contacts or NavMesh bake)
    ColliderShape3D shape = ColliderShape3D::Box;
    Vec3 size{1, 1, 1};    // box extents (full size, in the entity's rotated frame, scaled by Transform.scale)
    float radius = 0.5f;   // sphere / capsule radius
    float height = 2.0f;   // capsule: full height tip to tip along the entity's local Y (>= 2 * radius)
    std::string mesh;      // convex / mesh: primitive name or project-relative .gltf/.glb path
    Vec3 offset{0, 0, 0};  // shape centre from the entity origin; rotated and scaled with the entity
    bool isTrigger = false;
    float friction = 0.4f;
    float restitution = 0.0f;
    std::int32_t layer = 0;
    std::int32_t mask = -1;
    bool navObstacle = false;    // left out of the NavMesh3D bake; blocks the cells it covers while it is there
    bool navWalkable = false;    // left out of the NavMesh3D bake; its top surface is walkable wherever it is NOW
    std::string noCollideGroup;  // colliders with the same non-empty value do not collide with each other
    std::string surface;         // what a wheel meets on it (fa/scene/surface.h); "" = asphalt
    float meshError = 0.0f;  // convex / mesh of a model: above 0, a coarser cut of its mesh clusters this near to it
    bool displaced = false;  // convex / mesh: collide with what the displacement of the MeshRenderer draws
};

// The samples of a heightfield collider (terrain): a Collider3D with shape "heightfield" on the same entity collides with
// this grid. Row-major: sample (row r, column c) is heights[r * columns + c] at x = (c - (columns - 1) / 2) * cellSize.x,
// z = (r - (rows - 1) / 2) * cellSize.y from the entity origin, y = heights[i] * heightScale + heightOffset. Cell (r, c) of
// (rows - 1) x (columns - 1) is split into two triangles along the diagonal from its (r, c) corner to its (r + 1, c + 1) one.
struct Heightfield3D {
    std::int32_t rows = 2;                     // samples along z (>= 2)
    std::int32_t columns = 2;                  // samples along x (>= 2)
    Vec2 cellSize{1.0f, 1.0f};                 // meters between neighbouring samples: [x, z], before Transform.scale
    float heightScale = 1.0f;                  // meters per unit of `heights`
    float heightOffset = 0.0f;                 // meters added after the scale
    ArrayF32 heights{0.0f, 0.0f, 0.0f, 0.0f};  // rows * columns numbers, row by row
    ArrayU8 holes;  // (rows - 1) * (columns - 1) cells, 1 = no collision there; empty = no holes
};

// Joins this entity's RigidBody3D to another body (or to the world). Solved with the 3D contacts. A jointed dynamic body
// is always a rotating rigid body (lockRotation and rollWithMotion are ignored). Bodies joined together fall asleep
// together once the whole chain is at rest (never while a speed motor drives one of the joints).
enum class JointType3D : std::int32_t { Hinge, Ball, Fixed, Slider, Distance, SixDof };
// What a sixDof joint allows along or about one of its axes.
enum class JointMotion3D : std::int32_t { Locked, Free, Limited };
struct Joint3D {
    JointType3D type = JointType3D::Hinge;
    Entity connected;      // the other body; empty (null or "") = the world (a fixed point)
    Vec3 anchor{0, 0, 0};  // joint point in THIS entity's local space (scaled with it)
    Vec3 connectedAnchor{
        0, 0, 0};            // joint point in the connected entity's local space (the world, when `connected` is empty)
    bool autoAnchor = true;  // compute connectedAnchor so that the joint holds exactly where the bodies are
    Vec3 axis{0, 0, 1};      // hinge / slider axis and ball twist axis in this entity's local space
    bool useLimits = false;  // hinge, slider, distance: keep the value within [lowerLimit, upperLimit]
    float lowerLimit = -45.0f;  // hinge: degrees; slider: meters; distance: shortest length in meters
    float upperLimit = 45.0f;
    float swingLimit = 180.0f;        // ball: cone half angle about `swingAxis`, degrees; 180 = free
    float swingLimit2 = 0.0f;         // ball: cone half angle about axis x swingAxis; 0 = the same as swingLimit
    Vec3 swingAxis{0, 0, 0};          // ball: direction swingLimit turns about; zero = chosen by the engine
    float twistLowerLimit = -180.0f;  // ball: lowest twist about `axis`, degrees; -180 = free
    float twistUpperLimit = 180.0f;   // ball: highest twist about `axis`, degrees; 180 = free
    float length = 0.0f;              // distance: rest length in meters; 0 = the length when first simulated
    bool enableSpring = false;        // distance: a spring towards `length` instead of a rigid rod
    float springHertz = 0.0f;         // spring stiffness in cycles per second
    float dampingRatio = 0.0f;        // 0 = bounces forever, 1 = no overshoot
    bool useMotor = false;            // hinge, slider: drive at motorSpeed
    float motorSpeed = 0.0f;          // hinge: degrees/second; slider: meters/second
    float maxMotorTorque = 10.0f;     // hinge: N*m; slider: N
    bool collideConnected = false;    // false: the two joined bodies do not collide with each other
    float damping = 0.0f;             // resistance to the relative turning of the two bodies (1/s); 0 = free
    ArrayF32 reference;               // the pose the joint measures from, written by the engine; [] = take it again
    Entity referenceBody;             // `connected` when `reference` was taken
    float angle = 0.0f;               // runtime: current hinge angle in degrees (read only)
    float translation = 0.0f;         // runtime: slider position / distance length in meters (read only)
    bool stalled = false;             // runtime: the motor cannot move the joint (something blocks it); read only
    // sixDof. Its axes: Z is `axis`, X is the part of `swingAxis` across it, Y = Z x X (with the defaults, the entity's
    // own axes). The Vec3 fields hold one value per joint axis.
    JointMotion3D linearX = JointMotion3D::Locked;
    JointMotion3D linearY = JointMotion3D::Locked;
    JointMotion3D linearZ = JointMotion3D::Locked;
    JointMotion3D angularX = JointMotion3D::Locked;
    JointMotion3D angularY = JointMotion3D::Locked;
    JointMotion3D angularZ = JointMotion3D::Locked;
    Vec3 linearLower{-0.5f, -0.5f, -0.5f};  // meters, limited axes
    Vec3 linearUpper{0.5f, 0.5f, 0.5f};
    Vec3 angularLower{-45, -45, -45};  // degrees, limited axes
    Vec3 angularUpper{45, 45, 45};
    Vec3 linearMotorSpeed{0, 0, 0};      // m/s
    Vec3 linearMotorForce{0, 0, 0};      // N; 0 = no motor on that axis
    Vec3 angularMotorSpeed{0, 0, 0};     // degrees/second
    Vec3 angularMotorTorque{0, 0, 0};    // N*m; 0 = no motor on that axis
    Vec3 linearSpringHertz{0, 0, 0};     // cycles/second; 0 = no spring on that axis
    Vec3 linearSpringDamping{1, 1, 1};   // damping ratio
    Vec3 linearSpringRest{0, 0, 0};      // meters
    Vec3 angularSpringHertz{0, 0, 0};    // cycles/second; 0 = no spring on that axis
    Vec3 angularSpringDamping{1, 1, 1};  // damping ratio
    Vec3 angularSpringRest{0, 0, 0};     // degrees
    // ball and sixDof: the orientation motor.
    Vec3 targetRotation{0, 0, 0};    // euler degrees, this body's rotation from the reference pose (its local axes)
    float motorHertz = 0.0f;         // stiffness in cycles per second; 0 = no motor
    float motorDampingRatio = 1.0f;  // 1 = reaches the target without overshooting
    // Breaking.
    float breakForce = 0.0f;       // N; the joint breaks over it; 0 = never
    float breakTorque = 0.0f;      // N*m; 0 = never
    bool broken = false;           // saved: the joint does nothing
    Vec3 reactionForce{0, 0, 0};   // runtime: N, on this body, world axes; read only
    Vec3 reactionTorque{0, 0, 0};  // runtime: N*m, on this body about the joint point, world axes; read only
};

// Kinematic capsule that moves and slides: walks along floors, up steps and slopes, stops at walls, pushes dynamic
// bodies. Moved with physics.moveCharacter(entity, delta) or by `velocity`; the entity origin is the capsule centre
// (plus `center`). Do not add a RigidBody3D / Collider3D to the same entity.
struct CharacterController3D {
    float radius = 0.4f;       // capsule radius (scaled by Transform.scale)
    float height = 1.8f;       // capsule height tip to tip (>= 2 * radius)
    Vec3 center{0, 0, 0};      // capsule centre from the entity origin
    float stepOffset = 0.3f;   // highest step it climbs, meters
    float slopeLimit = 45.0f;  // steepest walkable slope, degrees
    float skin = 0.02f;        // gap kept to surfaces, meters
    std::int32_t layer = 0;
    std::int32_t mask = -1;
    Vec3 velocity{0, 0, 0};          // m/s: if not zero, the character moves by velocity * dt every physics step
    bool carriedByPlatforms = true;  // a kinematic body it stands on carries it (displacement and turn)
    bool applyWeight = true;         // press on the dynamic body below with mass * gravity (at its feet)
    float mass = 70.0f;              // kg, the weight applied when applyWeight is on
    float pushStrength = 1.0f;       // scale of the speed given to the free dynamic bodies it walks into (0 = none)
    bool isGrounded = false;         // runtime: standing on walkable ground after the last move (read only)
    Vec3 groundNormal{0, 1, 0};      // runtime: normal of that ground (read only)
};

// A navigation mesh baked from the static 3D colliders inside a box around the entity: walkable cells for path finding
// (physics.nav_bake / nav.find_path, scripts' nav.findPath). Walkable = flat enough (maxSlope), tall enough (agentHeight),
// at least agentRadius from walls and drops, connected to the next cell when the height step is at most stepHeight.
struct NavMesh3D {
    Vec3 size{40, 10, 40};     // bounds in meters, centred on the entity's world position (rotation and scale ignored)
    float cellSize = 0.25f;    // width of a cell on the ground plane, meters
    float cellHeight = 0.05f;  // heights are rounded to a multiple of this, meters
    float agentRadius = 0.3f;  // radius of the walker the mesh is baked for, meters
    float agentHeight = 1.8f;  // height of the walker, meters (the clearance a cell needs overhead)
    float stepHeight = 0.4f;   // highest step the walker climbs, meters
    float maxSlope = 45.0f;    // steepest walkable slope, degrees
    bool autoBake = true;      // bake when the scene loads and again when static colliders change
    bool enabled = true;       // false: ignored by nav.find_path
    std::int32_t walkableCells = 0;  // runtime: walkable cells after the last bake (read only)
    std::int32_t regions = 0;        // runtime: separate walkable areas after the last bake (read only)
};

// An off-mesh link of the NavMesh3D: a jump, a climb, a ladder or a drop that the walkable cells do not join. The link
// goes from the entity's world position to `end`; both ends must be on (or near) walkable cells. nav.findPath may take
// it and says where (NavPath.links), so a script makes the character jump or climb there.
struct NavLink3D {
    Vec3 end{0, 0, 0};          // world position where the link ends
    bool bidirectional = true;  // false: only from the entity's position to `end` (a drop, a one-way jump)
    float cost =
        0.0f;  // extra path length in meters added to the straight distance: raise it to make a path prefer walking
};

// ---------------------------------------------------------------- audio ---
// How a spatial sound gets quieter with distance (AudioSource.rolloff, audio.play's rolloff): see audio_spatial_gain in fa/audio/audio.h.
enum class AudioRolloff : std::int32_t { Linear, Inverse, Exponential, Curve };

// How an AudioListener places a spatial sound for the ears: Pan (the classic left/right pan and volume) or Hrtf (headphones; the
// parametric head model of docs/sound/SOUND_SPATIAL.md, "Headphones").
enum class AudioSpatialization : std::int32_t { Pan, Hrtf };

struct AudioSource {
    std::string clip;  // asset path (.wav, .ogg, .mp3)
    std::int32_t variants =
        0;  // 0 or 1: play `clip`; 2..64: each play picks one of clip_01 ... clip_NN (sfx.bake of a patch with `variations`)
    float volume = 1.0f;  // 0..1
    float pitch = 1.0f;   // playback rate multiplier
    bool loop = false;
    bool playOnStart = false;  // start when the entity is spawned / scene loads
    bool playing = false;      // runtime: true while a voice is playing; set true to play, false to stop
    bool spatial = false;      // pan/attenuate relative to the AudioListener
    float range = 800.0f;      // spatial: distance where volume reaches 0 (world units)
    AudioRolloff rolloff = AudioRolloff::Linear;  // spatial: the fall-off curve between refDistance and range
    float refDistance =
        0.0f;  // spatial: distance up to which the sound is at full volume (0: linear starts at 0, the others use range / 20)
    float rolloffFactor =
        1.0f;  // spatial: steepness of the curve (linear: 1 reaches 0 at range; inverse and exponential: higher = faster)
    Json rolloffCurve =
        Json::array();  // spatial, rolloff "curve": gain over distance / range (fa/scene/curve.h); [] = linear
    // Cone (spatial): the sound is louder in front. The angles are full cone angles in degrees, as in OpenAL and Web Audio.
    float coneInnerAngle = 360.0f;  // full volume inside this cone around coneAxis (360 = no cone)
    float coneOuterAngle = 360.0f;  // outside this cone the volume is coneOuterGain; between the two it blends
    float coneOuterGain = 0.0f;     // volume multiplier outside the outer cone (0..1)
    Vec3 coneAxis{0, 0, -1};        // the cone's direction in the entity's local space (default: forward, -Z)
    // Doppler. Velocities come from the change of the world position between frames.
    float dopplerLevel = 0.0f;  // 0 = off; 1 = the real shift; more exaggerates
    // Occlusion by physics rays.
    bool occlusion = false;  // a ray from the listener to the source that hits a collider of occlusionMask muffles it
    std::int32_t occlusionMask = -1;   // physics layers that block the sound (bitmask, -1 = all)
    float occlusionGain = 0.4f;        // volume multiplier of a blocked path (ramped in about 20 ms, no click)
    float occlusionLowpass = 1500.0f;  // low-pass cutoff in Hz of a blocked path (20000 = none)
    std::int32_t priority = 128;  // 0..255: voice stealing with every voice taken (higher wins; equal: the louder wins)
};

// How a song is played (MusicPlayer.mode): "live" synthesizes the song from its document when the player starts (the same render as
// music.preview), "stems" plays the stem files music.render wrote (cheap to start, for phones), "auto" picks one for the device.
enum class MusicMode : std::int32_t { Auto, Live, Stems };

// When a change of the music lands: right away, on the next beat, on the next bar line or when the section ends.
enum class MusicQuantize : std::int32_t { None, Beat, Bar, Section };

// Plays a song document (`*.song.json`, docs/MUSIC.md) as adaptive music: its layers fade in and out with `intensity`, section changes,
// stingers and crossfades wait for a beat or a bar, and the beats reach scripts as events. State lives in the audio mixer; this component
// is its handle: edit a field to change the music, or use `entity.music` in scripts (docs/SCRIPTING.md).
struct MusicPlayer {
    std::string song;  // asset path of the *.song.json; changing it while playing crossfades to the new song
    MusicMode mode = MusicMode::Auto;
    float volume = 0.8f;        // 0..1 loudness of the player (the bus volume applies on top)
    std::string bus = "music";  // mixer bus: "music", "sfx", "ui" or a bus of the project
    float intensity = 0.0f;     // 0..1: which layers play (layer thresholds from the song, see layerRange)
    bool playOnStart = true;    // start when the entity spawns / the scene loads
    bool loop =
        true;  // stay in the song's loop section (a song without one restarts at its end); false plays through to the end
    std::string startSection;                           // section to start at ("" = the beginning of the song)
    MusicQuantize quantize = MusicQuantize::Bar;        // default for section changes, stingers and crossfades
    MusicQuantize layerQuantize = MusicQuantize::None;  // when an intensity change lands (the fade starts there)
    float layerFade = 1.0f;                             // seconds a layer takes to fade in or out
    float layerRange =
        0.25f;  // intensity span of a layer's fade-in (0.25: it is full at its threshold and silent 0.25 below it)
    float transitionFade = 0.05f;  // seconds of the equal-power crossfade at a section jump
    float crossfadeBars = 2.0f;    // length of a crossfade to another song, in bars of the outgoing song
    bool playing =
        false;  // runtime: the song is sounding (or waiting for its quantized start); set true to play, false to stop
    bool ready = false;      // runtime: the song is rendered or loaded; false while it loads
    std::string section;     // runtime: the section being played
    std::int32_t bar = 0;    // runtime: bar of the song being played (1-based)
    std::int32_t beat = 0;   // runtime: beat of the bar (1-based; in 6/8 a beat is a dotted quarter)
    float tempo = 0.0f;      // runtime: quarter notes per minute of the song being played
    std::string activeMode;  // runtime: "live" or "stems", what `mode` resolved to
};

// The listener for spatial audio (usually on the camera). If none exists,
// the primary camera is used.
struct AudioListener {
    float volume = 1.0f;
    float zoom = 1.0f;  // scales the distance positional sounds are heard at (AudioSource.range * zoom)
    AudioSpatialization spatialization = AudioSpatialization::Pan;  // Hrtf: headphones (a parametric head model)
    float headRadius =
        0.0875f;  // Hrtf: radius of the listener's head in world units (sets the time difference between the ears)
    float speedOfSound =
        343.0f;  // world units per second the sound travels at: the doppler shift, and the hrtf ear delay (headRadius / this)
};

// ------------------------------------------------------------- scripting ---
// JavaScript behaviour attached to the entity. `path` is an ES module whose
// default export is a class extending `Behaviour` (see docs/SCRIPTING.md).
// `props` are assigned onto the instance before onStart (scene-tunable values).
struct Script {
    std::string path;
    Json props = Json::object();
    bool enabled = true;
};

// --------------------------------------------------------------------------
// SceneSettings.colorSpace: how lighting and blending are computed. Gamma = on the sRGB-encoded values (the look of every project
// made before M71); Linear = in linear light, converted to sRGB for the display (needs the M71 pipeline).
enum class ColorSpace : std::int32_t { Gamma, Linear };
// SceneSettings.hdrOutput: whether a display that can show more than white is used. Off = the standard range; Auto = HDR where the
// window's display and the platform allow it (Windows HDR10 / scRGB, macOS EDR), the standard range elsewhere.
enum class HdrOutput : std::int32_t { Off, Auto };

// SceneSettings.skyModel: how the sky behind the 3D scene is made when there is no sky material and no environment map.
// (Physical: renderer_sky_phys.h, docs/rendering/RENDERING_LIGHTING.md, "The physical sky".)
enum class SkyModel : std::int32_t { Gradient, Physical };

// SceneSettings.volumetricQuality: how many samples the volumetric fog takes and at what resolution (M73.5;
// docs/rendering/RENDERING_DECALS_FOG.md, "Volumetric fog and light shafts").
enum class VolumetricQuality : std::int32_t { Low, Medium, High };

// SceneSettings.shadowMethod: how the shadows of the 3D lights are stored (docs/rendering/RENDERING_VIRTUAL_SHADOWS.md).
enum class ShadowMethod : std::int32_t { Cascades, Virtual };

// SceneSettings.occlusionMode: which occlusion culling the 3D cameras use (M75.2, docs/BIG_WORLDS.md, "Occlusion"). Cpu = the Occluder
// entities rasterised on the CPU (the default); Gpu = a hierarchical depth image of the last frame, read back with one frame of latency
// (needs compute shaders; a backend without them uses Cpu, with one warning); Auto = Gpu where the backend has compute shaders, else Cpu.
enum class OcclusionMode : std::int32_t { Cpu, Gpu, Auto };

// SceneSettings.softwareRays (M126.3): a world of distance fields that compute shaders trace, for light that bounces on a GPU without
// ray tracing hardware. High traces four times the rays of On.
enum class SoftwareRays : std::int32_t { Off, On, High };

// SceneSettings.globalIllumination (M126.4): which per-pixel technique brings the bounced diffuse light. None leaves it to the
// other fields (PostProcess.ssgiEnabled, softwareRays); Probes adds no per-pixel technique; Screen is the screen-space GI;
// Gather traces from probes on the screen through the screen and the fields of softwareRays.
enum class GlobalIllumination : std::int32_t { None, Probes, Screen, Gather };

// Scene-wide settings (stored in the scene file under "settings").
struct SceneSettings {
    Color ambientLight{0.25f, 0.25f, 0.3f, 1.0f};
    Color tint2D{1.0f, 1.0f, 1.0f, 1.0f};  // M109: multiplied into every world-space 2D visual (white = no change)
    Vec2 gravity2D{0, -980};               // world units/s^2 (pixels for 2D)
    Vec3 gravity3D{0, -9.81f, 0};          // m/s^2
    std::int32_t ragdollBudget = 16;  // ragdolls that keep simulating; beyond it resting ones freeze (0 = no limit)
    Color fogColor{0.5f, 0.6f, 0.7f, 1.0f};
    float fogDensity = 0.0f;                      // 0 = no fog
    Color skyColor{0.45f, 0.62f, 0.85f, 1.0f};    // 3D background gradient top (used when a perspective camera clears)
    Color horizonColor{0.8f, 0.85f, 0.9f, 1.0f};  // gradient bottom
    std::string skyMaterial;                      // "" = the gradient; else a *.material.json of kind "sky"
    Json skyMaterialParams = Json::object();      // overrides of the sky material's params
    std::string music;                            // asset path, looped background music ("" = none)
    float musicVolume = 0.6f;
    float lightScale = 1.0f;  // size of the Light2D light buffer as a fraction of the picture (0.25 .. 1)
    ColorSpace colorSpace = ColorSpace::Gamma;  // gamma (every existing project) or linear lighting (M71)
    HdrOutput hdrOutput = HdrOutput::Off;       // off, or auto: an HDR display where the platform has one
    float paperWhiteNits = 200.0f;              // brightness of white (1.0) on an HDR display, in nits (80 .. 1000)
    // The fields below belong to the lighting of M73 (docs/rendering/RENDERING_LIGHTING.md): the doc string of each says whether it is drawn
    // yet (the shadow fields are, since M73.2a) or names the package that brings it. Their defaults keep the look of every scene made before M73.
    std::int32_t shadowCascades = 1;      // M73.2: cascades of the directional light's shadow map (1 .. 4)
    float shadowCascadeSplit = 0.5f;      // M73.2: 0 = linear splits, 1 = logarithmic
    float shadowCascadeBlend = 0.1f;      // M73.2: fraction of a cascade over which it blends into the next
    float shadowDistance = 0.0f;          // M73.2: how far from the camera shadows are drawn; 0 = the engine's own fit
    std::int32_t shadowAtlasSize = 4096;  // M73.2: texels per side of the shadow atlas
    ShadowMethod shadowMethod = ShadowMethod::Cascades;  // M127: cascades and atlas, or virtual shadow maps (pages)
    std::int32_t shadowPageBudget = 900;                 // M127: physical pages of the virtual shadow maps
    float shadowPageBias = 0.0f;                         // M127: levels coarser (+) or finer (-) than a pixel asks for
    bool contactShadows = false;                         // M73.2: screen-space contact shadows
    std::string environmentMap;              // M73.3: HDR image of the surroundings ("" = the sky material or gradient)
    float environmentIntensity = 1.0f;       // M73.3
    float environmentRotation = 0.0f;        // M73.3: degrees around the up axis
    bool environmentBackground = true;       // M73.3: the environment map is also the background (no sky material set)
    SkyModel skyModel = SkyModel::Gradient;  // M73.3: gradient (the colours above) or physical (sun and atmosphere)
    std::string
        lightmaps;  // M73.4: the lightmap manifest of the scene (*.lightmap.json, written by lightmap.bake); "" = none
    // The physical sky (skyModel = physical, M73-P3d): read only then. Defaults are a clear mid-day sky.
    float skySunSize = 0.53f;                       // angular diameter of the sun disc, degrees
    float skyTurbidity = 2.0f;                      // aerosols: 1 = very clean air .. 10 = heavy haze
    Color skyGroundAlbedo{0.3f, 0.3f, 0.3f, 1.0f};  // colour of the ground the atmosphere sees below the horizon
    float skyExposure = 1.0f;                       // brightness of the sky and of the light it gives the meshes
    bool skyTintsSun = true;                        // the directional light takes the colour of the sun through the air
    float cloudCoverage = 0.25f;                    // 0 = a clear sky .. 1 = overcast
    float cloudDensity = 0.6f;                      // how opaque and dark the clouds are, 0..1
    float cloudAltitude = 2500.0f;                  // metres above the observer
    Vec2 cloudWind{8.0f, 3.0f};                     // metres per second the clouds drift along world x and z
    Vec3 skyMoonDirection{0, -1, 0};  // M109: unit vector from the ground to the moon (TimeOfDay writes it)
    float skyMoonPhase = 0.5f;        // M109: lit fraction of the moon's disc, 0 new .. 1 full
    float skyStars = 0.0f;            // M109: brightness of the stars, 0 = none .. 1 = all
    float skyMoonSize = 1.0f;         // M109: angular diameter of the moon disc of the physical sky, degrees
    // The volumetric fog (M73.5): read only with volumetricFog on. The medium's colour is fogColor.
    bool volumetricFog = false;            // off = nothing changes
    float volumetricDensity = 0.02f;       // extinction per metre at the height base
    float volumetricHeightBase = 0.0f;     // world y below which the density is constant
    float volumetricHeightFalloff = 0.0f;  // per metre above the base; 0 = the same density at every height
    float volumetricAnisotropy = 0.4f;     // Henyey-Greenstein g: -0.99 (back) .. 0 (even) .. 0.99 (forward)
    float volumetricAmbient = 1.0f;        // how much of ambientLight the fog scatters
    float volumetricDistance = 100.0f;     // metres from the camera the medium extends to
    VolumetricQuality volumetricQuality = VolumetricQuality::Medium;
    OcclusionMode occlusionMode =
        OcclusionMode::Cpu;  // M75.2: cpu (Occluder entities), gpu (Hi-Z of the last frame) or auto
    // The scene's wind (M109.4, docs/OUTDOORS.md, "Wind"): one wind for the foliage, the sprite wind sway, the particles, the spring bones
    // and the clouds, each scaled by a `sceneWind` of its own. The defaults blow nothing, so a scene made before it looks the same.
    Vec3 wind{0.0f, 0.0f,
              0.0f};        // the world direction of the wind times its speed, metres per second (2D reads x and y)
    float windGust = 0.0f;  // 0 = a steady wind .. 1 = gusts that drop it to nothing and double it
    float windGustFrequency = 0.25f;  // gusts passing a point per second
    // Draw-distance fog and the retro 3D look of M80.4 (the whole-game defaults of the MeshRenderer fields of the same name).
    FogMode fogMode = FogMode::Exp2;     // exp2 = fogDensity; linear = from fogStart to fogEnd
    float fogStart = 0.0f;               // linear fog: metres where it starts
    float fogEnd = 100.0f;               // linear fog: metres where it is complete
    std::int32_t retro3dVertexSnap = 0;  // 0 = off, else the grid height in pixels (the width follows the aspect)
    bool retro3dAffine = false;          // screen-space linear texture coordinates
    SceneFilter retro3dFilter = SceneFilter::Linear;  // sampler of the base texture of meshes
    std::int32_t retro3dColorDepth = 0;               // 0 = off, else bits per colour channel 1..8
    bool retro3dColorDither = false;                  // 4x4 ordered dither of the colour depth
    std::int32_t skidMarkPoints = 4000;               // M122: points of all the vehicles' skid marks together; 0 = none
    SoftwareRays softwareRays = SoftwareRays::Off;    // M126.3: traced bounced light without ray tracing hardware
    GlobalIllumination globalIllumination = GlobalIllumination::None;  // M126.4: the per-pixel bounced light
};

// M103.4: which cells of a Tilemap one viewer has seen (fog of war). Written by tilemap.fov with `memory`; read with
// a script that draws the fog (docs/ai-guide/AI_GUIDE_RECIPES_WORLD.md, "9.18.1 Fog of war"). The helpers that
// decode and update it are in fa/scene/tile_memory.h.
struct TileMemory {
    std::int32_t width = 0;   // columns of the map this memory was written for (0 = nothing remembered yet)
    std::int32_t height = 0;  // rows of that map
    // Run lengths over the cells in row-major order (row 0 = TOP), starting with a run of UNSEEN cells (it may be 0), then
    // alternating seen, unseen, seen...; the runs add up to width * height. Empty = nothing seen.
    ArrayI32 runs;
};

// Registers every component above (plus SceneSettings as a reflected type)
// in the registry. Called once by World construction via ensure_builtin_components().
// `fs` is the profile to register for (core/features.h): the blocks of a feature it lacks are not registered, their names go to
// the registry's unavailable table (component_features.h lists them). The default is the build's profile.
void register_builtin_components(TypeRegistry& registry, FeatureSet fs = player_features());
void ensure_builtin_components();  // idempotent, registers into TypeRegistry::global()

}  // namespace fa
