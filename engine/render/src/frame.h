// Per-frame CPU state shared by the gather passes (2D, particles, debug, 3D).
#pragma once

#include <functional>
#include <memory>
#include <set>
#include <string>
#include <unordered_map>
#include <unordered_set>

#include "fa/core/asset_manifest.h"
#include "fa/scene/camera_mask.h"
#include "fa/scene/precipitation.h"
#include "fa/scene/sprite_animator.h"
#include "fa/scene/text_fit.h"
#include "gradient_ramp.h"
#include "render_internal.h"
#include "shadow2d.h"
#include "tile_anim.h"

namespace fa {
class Compute;
}

namespace fa::render {

// The shadow rows computed for lights, kept while a light, its radius and the solid tiles around it stay the same: a light
// that does not move casts the same shadow every frame, so only a moving or newly lit one pays for its rays (light2d.cpp).
// The key is a hash of everything a row is computed from.
struct ShadowCache {
    struct Entry {
        std::vector<std::uint8_t> row;  // kShadowAngles RGBA8 texels
        std::uint64_t used = 0;         // the tick of the last frame that read it
    };
    std::unordered_map<std::uint64_t, Entry> rows;
    std::uint64_t tick = 0;  // one per drawn frame (the renderer counts it): a row not used this frame may be dropped
    ContourCache contours;   // the outlines of the sprites with a ShadowCaster2D (shadow2d.cpp)
};

// A CameraView the UI gather met: the camera it shows rendered into an image of pxW x pxH pixels, drawn in `size` design pixels.
struct ViewRequest {
    std::uint64_t key = 0;  // the CameraView widget (its entity bits): one image and one job per widget
    Entity camera;          // the Camera entity to draw
    Vec2 size{0, 0};  // the widget's rectangle in design pixels: the aspect of the camera and the size of its UI units
    int pxW = 1, pxH = 1;  // the image's pixels
};

struct Frame {
    CameraInfo cam;
    // What this frame gathers: one camera's world (a view into its viewport) and/or the screen-space items drawn once over the
    // whole screen after every camera (Sprite/Shape2D/Text/ParticleEmitter with space "screen", UI, debug text). A game with
    // one camera and the whole screen as its viewport gathers both in one frame.
    bool wantWorld = true, wantScreen = true;
    // The WorldCanvas this frame draws (renderer_canvas.cpp): its screen-space items are those under that entity, laid out
    // in the canvas's pixels (targetW x targetH). kNullEntity: the screen, which draws nothing that is under a canvas.
    Entity canvas{};
    // A reflection probe's capture face (Renderer::Impl::probe_face_frame): its meshes reflect the sky only, never another probe
    // (no bounce: a capture would depend on the order the probes were captured in).
    bool noProbes = false;
    // The capture of a RealtimeGI grid's own probe (renderer_gi.cpp): its meshes see the grid's light times the grid's `bounce`. Every other
    // frame (a camera, a ReflectionProbe's capture) sees the grid at full strength.
    bool giCapture = false;
    // A probe or GI capture (M75.1): it has no camera that picks levels of detail, it draws the levels the first main camera of the frame
    // picked (and no cross-fade).
    bool lodFollowMain = false;
    int targetW = 0, targetH = 0;
    float dt = 0;
    float time =
        0;  // World::time(): what a material's fa_time reads in its 2D draws, and what animates the character effects
    // weather_output(world) of this frame (M109): wetness, snowCover, lightningFlash, puddles, 0..1 each; what fa_weather holds in the shaders (all 0
    // without a Weather).
    float weather[4] = {0.0f, 0.0f, 0.0f, 0.0f};
    // The rain, the snow and the wind of this frame (fa_weather2): rain rate and snow rate (weather_output().precipitation of that kind, 0..1; 0
    // for the other kind), then the steady wind's x and z in m/s. All 0 without a Weather.
    float weather2[4] = {0.0f, 0.0f, 0.0f, 0.0f};
    // The roof map of the weather look (PrecipitationCover::export_window; M109): the height of the roof of each covered cell of the 32 x 32 window
    // by ring slot (-1e30 = open), and the window's lowest cell. Only while `coverActive`: the shaders keep the wet, the snow and the puddles off
    // under a roof. The render jobs read it from here, never from the World.
    bool coverActive = false;
    int coverOx = 0, coverOz = 0;
    float cover[kPrecipGridSide * kPrecipGridSide] =
        {};  // (renderer_draw.cpp static_asserts it is light_clusters.h's kCoverCells)
    // The world origin the puddles and the ripples are placed by (fa_weather4.xy; mesh_common.glsl fa_weather_origin): the x and z of
    // World::origin() in whole metres modulo 1280. 0 at the origin (0, 0, 0).
    float weatherOrigin[2] = {};
    double clock =
        0;  // World::time() as the double it is (Renderer::set_fx_clock replaces it in the editor's edit view): the SpriteFx phases are reduced from it (a float stops resolving a frame after hours)
    // World::feel().reduce_motion() (set by Scene2D::gather): text effects that move ([wave], [shake], [pulse]) stand still and
    // the colour ones ([rainbow], [fade]) run slower (docs/TEXT.md "Character effects").
    bool reduceMotion = false;
    std::unordered_map<std::string, std::shared_ptr<const assets::Sheet>>
        sheets;  // this frame's lookups of the sheet entries (SpriteAnimator)
    QuadList world, screen, debugWorld, debugScreen;
    std::vector<Vertex2D> debugLines;  // GL line list (perspective cameras)
    RenderStats* stats = nullptr;
    Assets* assets = nullptr;
    Compute* compute =
        nullptr;  // the renderer's: the buffers a Sprite whose material has "buffers" is drawn from (null: none)
    Fonts* fonts = nullptr;
    bool linear =
        false;  // SceneSettings.colorSpace linear: the colours of the gather (lights, ambient) are linear light
    // A pass of display (sRGB) values over a linear scene (the HUD after the final pass): `linear` is false there, but a texture
    // made in the scene's format (a CameraView, a render target) still holds linear light and is encoded as it is read.
    bool displayOverLinear = false;
    float renderScale = 1.0f;  // Renderer::set_render_scale: glyphs are rasterized this many times larger (sharp text)
    // The scale the screen-space items (HUD, UI, debug text) are rasterized and clipped at: the render scale, or 1 when the upscale
    // stage draws them over the upscaled picture at the output size (render_upscale.h). Everything else uses renderScale.
    float screenScale = 1.0f;
    float textScale = 1.0f;  // Renderer::set_text_scale: multiplies the font size of screen-space Text and UI labels
    float uiScale =
        1.0f;  // World::ui_scale() of this frame: screen-space UI is drawn this many times as big (ui_rect.h)
    bool white_used = false;
    // CameraViews (ui2d.cpp, draw_camera_view): `viewImage` makes (or keeps) the image of a view and answers its texture (null when it
    // cannot be made), `views` collects what the renderer must draw before the frame's own jobs. `viewFlipV`: the images of this
    // backend are stored bottom-up (GL), so the quad that shows one reads it upside down.
    std::function<TextureAsset*(std::uint64_t key, int pxW, int pxH)> viewImage;
    std::vector<ViewRequest> views;
    bool viewFlipV = false;
    // Lit 2D visuals (Sprite.lit, Tilemap.lit): the lights of this frame (gather_2d) and the base light.
    std::vector<Light2DData> lights2d;
    Color ambient2d{0.25f, 0.25f, 0.3f, 1.0f};
    bool* warnedLights2d =
        nullptr;  // set once gather_2d warned that more than kMaxLights2D lights are in view (per scene)
    // The shadow rows of the point lights with castShadows (light2d.cpp): shadowRows rows of kShadowAngles RGBA8 texels,
    // row r for the light whose Light2DData::extra[0] is r. Empty when no light casts a shadow this frame.
    std::vector<std::uint8_t> shadowData;
    int shadowRows = 0;
    std::uint64_t shadowKey = 0;       // identifies the content of shadowData: equal keys, equal bytes (0 = no rows)
    bool* warnedSpriteMesh = nullptr;  // set once gather_2d warned about a Sprite mesh with too many cells (per scene)
    bool* warnedGradientStops = nullptr;  // set once gather_2d warned about malformed Shape2D gradientStops (per scene)
    ShadowCache* shadowCache = nullptr;   // the renderer's rows kept across frames; null = none kept
    TileAnimCache* tileAnims =
        nullptr;  // the animated tiles' tables kept across frames (tile_anim.h); null = none kept
    GradientRamps* ramps =
        nullptr;  // Shape2D gradient ramps (gradient_ramp.h); null = gradients with stops draw two-colour
    // Tint components (scene/components.h): set by gather_2d when the scene has at least one, which makes every visual walk its
    // parent chain; false = no visual pays for the feature.
    bool anyTint = false;
    // SceneSettings.tint2D (set by gather_2d): multiplied into the colour of every world-space visual (inherited_tint). White = none.
    Color sceneTint2d{1, 1, 1, 1};
    // Some entity flashes now (World::feel(), feel.h): the draw passes then look for the flash of each visual (feel_flash_of).
    bool anyFlash = false;
    // Renderer::capture_world of an entity: only this entity and its descendants are drawn, and the `active` flag of the entity
    // and of its ancestors is not looked at, so a hidden subject is captured. Null = the whole world as usual.
    Entity scopeRoot = kNullEntity;
    // Camera.showTags / hideTags of this frame's camera (setup_frame): world-space visuals the camera does not draw are skipped by
    // every gather (and so cast no shadow and take no pointer). Empty for a frame without a Camera entity and for capture_world.
    CameraMask mask;
    // Renderer::set_editor_hidden: the entities (bits) the editor's viewport does not draw. Null when none (every game, every capture).
    const std::unordered_set<std::uint64_t>* editorHidden = nullptr;
    bool editor_hidden(Entity e) const { return editorHidden && editorHidden->count(e.bits()) != 0; }
};

// The product of the Tint colours of `e` and its ancestors (white when there are none). Cheap when the scene has no Tint:
// the walk happens only if f.anyTint.
// `worldSpace` false (screen-space visuals, UI widgets) leaves the scene's own tint (SceneSettings.tint2D) out.
Color inherited_tint(const World& world, const Frame& f, Entity e, bool worldSpace = true);

// The flash colour of `e` (rgb, alpha = how much of it shows, 0..1): the nearest flash among `e` and its ancestors, so flashing
// a parent flashes its whole drawn subtree. Null when nothing flashes (a walk only if f.anyFlash).
std::optional<Color> inherited_flash(const World& world, const Frame& f, Entity e);
// `base` pulled towards the flash colour by its alpha; the alpha of `base` is kept.
Color flash_mix(const Color& base, const Color& flash);

// Emits the 4 vertices of an axis-aligned local rectangle (y up) transformed by `m`.
// flipY: local y is negated first (screen space is y down).
struct QuadEmitter {
    QuadList& list;
    Mat4 m;
    bool flipY = false;
    std::uint32_t color = 0xFFFFFFFFu;
    float mode = 0, aux = 0;
    float halfW = 0;  // Vertex2D::halfW of the quads (a glyph's grown quad: the share of margin along v, see emit_text)
    float fxRow =
        0;  // Vertex2D::halfH of the quads: the glyph's texel of a SpriteFx row (emit_text), relative to the item's row

    Vec3 xf(float x, float y, float z = 0) const { return m.transform_point({x, flipY ? -y : y, z}); }
    // Local rectangle [x0,x1] x [y0,y1] with uv rect (u0,v0 = top-left).
    void rect(float x0, float y0, float x1, float y1, float u0, float v0, float u1, float v1) const;
    // The same rectangle with a uv per corner, in the order top-left, bottom-left, bottom-right, top-right (a turned tile).
    void rect_uv(float x0, float y0, float x1, float y1, const Vec2 (&uv)[4]) const;
};

// The clock and the accessibility setting the character effects of a text ([wave], [shake], [pulse], [rainbow], [fade]) read.
// The default (time 0, motion on) is the text at rest: effects start at their rest pose, so a text drawn with it looks the same
// as the first frame of an animated one.
struct TextMotion {
    float time = 0;  // Frame::time
    bool reduceMotion = false;
    // SpriteFx of the Text's entity (null = none): the built-in 2D effects on every glyph (docs/shaders/SHADERS_SPRITES.md, "Text and UI").
    // `fxClock` is Frame::clock, `fxWorldX` the x of the entity's origin (the wind's phase offset).
    const SpriteFx* fx = nullptr;
    double fxClock = 0;
    float fxWorldX = 0;
    // The timed reveal of the text (Text.revealSpeed, text_reveal.h): null = no reveal, every character is drawn as before.
    // `revealStart[g]` is the elapsed time grapheme cluster g starts to appear at; a character is `revealDuration` seconds
    // from hidden to at rest (0 = it is there from its start), looking as `revealStyle` says. The vector outlives the call.
    const std::vector<float>* revealStart = nullptr;
    float revealElapsed = 0;
    float revealDuration = 0;
    TextRevealStyle revealStyle = TextRevealStyle::None;
};

// Draws a text layout (text_draw.cpp): all its glyphs as one item of the glyph atlas whatever their colours and weights
// (`color` is the text's; a run colour of a rich text replaces its RGB and keeps its alpha), then the pictures of a rich text,
// one item per texture. `m` places the layout's local units (y up; `screen` flips y as QuadEmitter does).
// `visible` >= 0 draws only the glyphs and pictures of the first `visible` grapheme clusters (Text.visibleCharacters): the layout
// is the whole text's, so nothing moves while a line reveals. Returns the number of glyphs drawn (pictures not counted).
// `tint` (Tint component): `color` already includes it; it is multiplied into the run colours and pictures of a rich text too.
// `material` (Assets::sprite_material of Text.material; empty = the built-in look): only the glyph item gets it, the
// glyph atlas stays the main texture; the pictures of a rich text keep the built-in programs.
// `motion`: the character effects of the layout (TextLayout::effects) are evaluated at `motion.time` per glyph on the CPU, so a
// text with effects is still ONE glyph item. A glyph moves with its tag's wave or shake, grows about its centre with a pulse,
// and takes the hue of a rainbow and the alpha of a fade (multiplied into its own colour); the pictures of a rich text move,
// pulse and fade too. The same layout, time and setting give the same vertices on the same platform; a text with no effect gives the
// vertices it always did.
int emit_text(QuadList& list, const Mat4& m, bool screen, const TextLayout& lay, Color color, Fonts& fonts,
              Assets& assets, int layer, float secondary, const Rect& clip, int visible = -1,
              Color tint = Color{1, 1, 1, 1}, const MaterialRef& material = {}, const TextMotion& motion = {});

// Writes Sprite.region of every SpriteAnimator from the frame it is on (`frame`, chosen by the simulation:
// fa::update_sprite_animators), with the size of the GPU texture. The simulation already wrote the same rectangle from the size of the
// file; this covers what only the GPU knows (a `runtime:` or `target:` texture) and what is drawn without a simulation step (a hidden
// subject of a capture, a tool's own world). Idempotent: it never moves time or runs events.
void apply_sprite_frames(World& world, Frame& f);
void gather_2d(World& world, Frame& f);
// Gives the point lights of f.lights2d that ask for shadows (extra[1]) a row of f.shadowData when a Tilemap with
// occludesLight is in the scene, at most kMaxShadowLights2D (the ones ranked first); sets extra[0] to the row and counts
// them in the stats. light2d.cpp.
void assign_shadow_rows(World& world, Frame& f);
// Panel, Button, Toggle, Slider, TextField and ScrollList (ui2d.cpp): screen space, after gather_2d.
void gather_ui(World& world, Frame& f);
// The widgets under f.canvas (not those under a canvas nested in it). No tooltip: that is the screen's.
void gather_ui_canvas(World& world, Frame& f);
// The scissor rectangle of a screen-space item of entity `e`: the ScrollLists around it (`clip` stays empty, w = 0,
// when there are none). False when they clip it away entirely, so there is nothing to draw.
bool screen_clip(const World& world, Entity e, const Frame& f, Rect& clip);
// True when the screen-space visual `e` is not on the surface `f` draws: it is under a canvas and `f` draws the screen or
// another canvas, or `f` draws a canvas and `e` is not under it.
bool other_surface(const World& world, Entity e, const Frame& f);

// The renderer's text layout as a TextExtent for fit_text (text_fit.h): size of text at a final font size `px`, so a fit
// decided here is the one `Renderer::measure_text(Text)` and `ui.overflowed` decide.
// `ppu`: the raster size per unit the text is drawn at, relative to 1 (screen-space text: f.uiScale; world-space: 1).
TextExtent frame_text_extent(Frame& f, float ppu = 1.0f);
// Draws the particles the world's ParticleStore holds (World::particles()). The runtime steps them in the fixed simulation step.
void gather_particles(World& world, Frame& f);
void gather_debug(DebugDrawData& dd, Frame& f);

// Helpers
bool entity_active(const World& w, Entity e);
// The same for a visual of a frame: with f.scopeRoot set, true for the root and for the descendants whose own flag and whose
// ancestors' flags below the root are on, whatever the root's and its ancestors' flags say; false outside the subtree.
bool entity_active(const World& w, const Frame& f, Entity e);
float matrix_scale_x(const Mat4& m);

}  // namespace fa::render
