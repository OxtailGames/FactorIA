// Game UI behaviour: layout of Panel / ScrollList children, focus and keyboard / gamepad / mouse navigation, widget
// values and the `ui.*` events. The components are in scene/components.h, their geometry in scene/ui_rect.h and their
// drawing in fa_render; this module is the part that reads Input and changes the world.
//
// One frame (the runtime calls update() right before scripts.update):
//   layout -> focus rules (lost focus, autoFocus) -> keys / pad (navigation, submit, cancel, text) -> pointer
//   (hover, press, drag, wheel; the pointer is the mouse or set_pointer()) -> the runtime flags of the widgets (focused / hovered / pressed / caret).
// Events go into world.events().game with the widget as source and `{id, ...}` as data: ui.click, ui.change {value},
// ui.submit {value}, ui.focus, ui.cancel {id|null}, ui.dragStart / ui.dragOver / ui.drop / ui.dragCancel (drag.cpp). Scripts get them through world.on / Behaviour.onEvent / ui.on.
//
// The ui_* actions it reads (ui_up, ui_down, ui_left, ui_right, ui_submit, ui_cancel) are installed with default
// bindings by the runtime unless factoria.json defines an action of the same name (ui_with_default_actions()).
#pragma once

#include <array>
#include <optional>
#include <set>
#include <vector>
#include <functional>
#include <map>
#include <string>
#include <unordered_map>
#include <unordered_set>

#include "fa/core/i18n.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/platform/clipboard.h"
#include "fa/platform/input.h"
#include "fa/scene/bounds.h"
#include "fa/scene/camera_mask.h"
#include "fa/scene/ui_rect.h"
#include "fa/scene/ui_tooltip.h"
#include "fa/scene/world.h"

namespace fa {

namespace ui_detail {
struct Item;  // a widget a pointer can act on (engine/ui/src/ui_internal.h)
}

// `actions` (factoria.json input.actions, may be null) plus the default bindings of the ui_* actions that it does not
// define itself.
Json ui_with_default_actions(const Json& actions);

// Where `e` is on the screen, in design pixels (x, y = top-left, +Y down, the safe area and the interface scale ui.scale
// included): a widget's rectangle, else the box around its screen-space Text / Sprite / Shape2D (text sized through
// `measure`). nullopt for any other entity.
std::optional<Rect> ui_screen_rect(const World& world, Entity e, Vec2 designSize, const VisualMeasure& measure = {});

// The topmost visible widget at the screen point `p` (design pixels), or kNullEntity: every active entity with a UiBox
// counts, the interactable controls (Button, Toggle, Slider, TextField, also the ones with interactable false) and the
// ones that only hold things (Panel, ScrollList, a TouchStick / TouchButton that is shown, Video). Left out: what a
// ScrollList clips away at `p`, a Panel with a fully transparent colour and no texture (it draws nothing), a Captions
// line, an inactive entity and a box with no area. Topmost is the highest `layer`, and among equal layers the entity made
// last, as for the hover. Reads the rectangles the last layout wrote.
// `ignore` (and its descendants) is not looked at: the drag image that follows the pointer.
Entity ui_widget_at(const World& world, Vec2 designSize, Vec2 p, Entity ignore = kNullEntity);
// The modal Panel that scopes the input right now: the active Panel with `modal` and the highest layer (the later entity on a
// tie), or kNullEntity. ui_widget_at() and the UiSystem treat only it and its descendants as reachable while there is one.
Entity ui_modal_panel(const World& world);
// ui_widget_at() looks at screen widgets only. This is the same for the widgets of a WorldCanvas (world_canvas.h), with
// `p` in the canvas's pixels.
Entity ui_canvas_widget_at(const World& world, Entity canvas, Vec2 p, Entity ignore = kNullEntity);
// True when `e` is an Interactable widget: the component is there and the entity is not also a Button, Toggle, Slider or TextField
// (then the built-in widget wins and the Interactable is ignored).
bool ui_is_interactable(const World& world, Entity e);

// A TextField the player focused or left with a gamepad, for the platform's own keyboard (the runtime hands it to a native
// plugin: fa_plugin.h, FaTextInput). `rect` is in design pixels; the runtime converts it to window pixels.
struct TextInputRequest {
    bool focused = true;  // true: took the focus (or the pad's submit button was pressed on it again); false: lost it
    Rect rect;            // the field's rectangle, design pixels (empty when the field is gone)
    std::string text;
    std::int32_t maxLength = 0;
    bool multiline = false;  // no TextField is multi-line yet
    // The field's `password`: the platform's keyboard must not suggest or remember what is typed.
    bool password = false;
};
// Returns true when the platform shows its own keyboard for the field. For a request with `focused` false it is ignored.
using TextInputHandler = std::function<bool(const TextInputRequest&)>;

// ---- tooltips (docs/MENUS.md, "Tooltips") ------------------------------------------------------------------------------
// What a tooltip says, after the keys are translated: an optional title and the body lines (a line may have its own colour).
struct UiTooltipText {
    struct Line {
        std::string text;
        std::optional<Color> color;
    };
    std::string title;
    std::vector<Line> lines;
    bool empty() const { return title.empty() && lines.empty(); }
};

// Reads the `tooltip` content of a widget or of ui.showTooltip: a string, or {title, lines: [text | {text, color}], args}. Each
// text is a locale key when `i18n` is on and has it (placeholders from `args`), else it is shown as written. nullopt, and `error`
// says why, for any other shape; an empty result (nothing to say) is a value with empty().
std::optional<UiTooltipText> ui_tooltip_text(const Json& content, const I18n* i18n, std::string* error = nullptr);

// The size of a tooltip box in UI units for `text` in `style`: lines wrap at style.maxWidth, the padding is added. `measure`
// sizes the lines (approx_text_size when it has no textSize).
Vec2 ui_tooltip_size(const UiTooltipText& text, const UiTooltipStyle& style, const VisualMeasure& measure);

// Where the box of `size` goes when the pointer is at `pointer`, all in screen PIXELS: below and to the right, `gap` away, flipped to
// the left of the pointer and/or above it when it would cross `screen`, then pushed back inside (4 px margin) when it still
// does not fit. A box larger than the screen is placed at the margin and keeps hanging over the right / bottom edge.
Vec2 ui_tooltip_place(Vec2 pointer, Vec2 size, Vec2 screen, float gap);

// Builds the view of `text` for a pointer at `pointer` (screen pixels): measures, places and positions each line, in UI units
// (`k` = the interface scale). shown is true unless `text` is empty.
UiTooltipView ui_tooltip_layout(const UiTooltipText& text, const UiTooltipStyle& style, const VisualMeasure& measure,
                                Vec2 pointer, Vec2 screenPx, float k);

// Script hooks for the tooltips that are functions (ui.setTooltip / ui.setWorldTooltip). Both return the content (null = none).
struct UiTooltipHooks {
    std::function<Json(Entity)> widget;  // asked for a widget registered with set_script_tooltip
    std::function<Json(Vec2)> world;  // asked with the pointer when it rests on no widget, if set_world_tooltip(true)
};

// ---- drag and drop (docs/MENUS.md, "Drag and drop") -------------------------------------------------------------------------
// What `draggable` of a widget says: the payload the drag carries and the pixels the pointer must travel after the press.
struct UiDragSpec {
    Json payload;
    float slop = 6.0f;
};
// Reads UiBox.draggable: null / false = nullopt with no error (not draggable); true = defaults; {payload, slop}. nullopt with `error`
// set for any other shape.
std::optional<UiDragSpec> ui_drag_spec(const Json& draggable, std::string* error = nullptr);

// Whether a widget (or the world) takes a drop: Script asks a function through UiDropHooks.
enum class UiDropMode : std::int32_t { None, Accept, Reject, Script };
// `drag` is {id: source id, payload, x, y}.
struct UiDropHooks {
    std::function<bool(Entity target, const Json& drag)> widget;
    std::function<bool(const Json& drag)> world;
};

// Where a world point lands on the screen (design pixels) for the camera that draws at `pointer` (null = the main camera). The
// runtime gives the renderer's projection (perspective and viewports included); without one the UI uses the orthographic maths of
// the scene's cameras (fa/scene/camera_query.h), which is also what a game without a GPU gets.
using UiProjectFn = std::function<Vec2(Vec3 world, const Vec2* pointer)>;

// True when the pointer is over a place where the world is not drawn (a bar around the low-resolution picture): no world-space Interactable
// is hovered or newly pressed there. A press already in progress keeps its drag.
using UiWorldBlockedFn = std::function<bool(const Vec2* pointer)>;

// The Camera.showTags / hideTags of the camera that draws at `pointer` (null = the main camera), so world-space Interactables the
// camera does not draw take no pointer. The runtime gives the renderer's camera; without one the UI uses the scene's cameras.
using UiMaskFn = std::function<CameraMask(const Vec2* pointer)>;

// Which mesh and triangle a pointer landed on, so a drag that started there can follow the pointer off the mesh. Opaque to the UI.
struct UiSurfacePin {
    Entity mesh;                 // the entity with the MeshRenderer
    std::uint32_t triangle = 0;  // the triangle hit last
};

// The page behind the pointer: a MeshRenderer shows a render target (Camera.renderTarget), the pointer is on that mesh, and the
// world-space Interactables are the ones of the page, not of the main view. `project` puts a world point on the page's pixels (the
// target camera's view), `point` is where the pointer lands on it, in the same pixels. `mask` is the target camera's
// showTags / hideTags: only the Interactables it draws are on the page.
struct UiSurface {
    UiProjectFn project;
    CameraMask mask;
    Vec2 point;
    UiSurfacePin pin;
    Entity camera;  // the camera that draws the page (Camera.renderTarget), for tools that report how a click got there
};

// Where the pointer `screenPos` (design pixels) lands on a page. `pin` null: the nearest mesh showing a target under the pointer, nullopt
// when there is none. `pin` given: stay on that mesh while a drag goes on, extending its last triangle's plane when the pointer is
// off the mesh, so the point may lie outside the page. The runtime gives it (the renderer's cameras and the meshes' UVs).
using UiSurfaceFn = std::function<std::optional<UiSurface>(Vec2 screenPos, const UiSurfacePin* pin)>;

// Where the mouse has to go to click an Interactable that the main view does not show but a render target does (Camera.renderTarget shown
// on a MeshRenderer). `relevant` is true when a camera with a render target draws the widget, so the answer replaces the plain
// "the camera does not draw it" one. `point` (design pixels) is a point of the screen where the pointer, through the same path the
// real mouse takes, reaches exactly this widget; `mesh` and `camera` say through which. Without a point, `problem` says why not.
struct UiPageAim {
    bool relevant = false;
    std::optional<Vec2> point;
    Entity mesh, camera;
    std::string problem;
};
using UiPageAimFn = std::function<UiPageAim(Entity widget)>;

// A ray that looks for a canvas: the camera's through the mouse, a controller's, a hand's or the eyes'. blockedAt: how
// far along it something solid stands, which hides what is behind (not the canvases drawn on top).
struct UiCanvasRay {
    Vec3 origin, direction;
    float blockedAt = 1.0e9f;
};

// A pointer on a WorldCanvas this frame: a mouse, a controller's or a hand's ray, a finger tip. Each one hovers,
// presses and drags on its own; the ui.* events it causes carry its name as `pointer`.
struct UiCanvasPointer {
    std::string name;     // "mouse", "left", "right", "gaze"
    Entity canvas;        // the canvas it is on; kNullEntity: on none (a press it holds goes on until `down` drops)
    Vec2 px{};            // canvas pixels
    bool down = false;    // button or trigger held
    float scroll = 0.0f;  // wheel or stick this frame, in wheel notches (up = positive)
    // With either of these the UI finds `canvas` and `px` itself: along `ray`, or where the finger tip at `tip` (world)
    // touches one. A tip near a canvas wins over the ray and presses by crossing the surface, not by `down`.
    std::optional<UiCanvasRay> ray{};
    std::optional<Vec3> tip{};
};
using UiCanvasRayFn = std::function<std::optional<UiCanvasRay>(Vec2 screen)>;

// When the engine's virtual keyboard opens by itself for a focused TextField (factoria.json ui.virtualKeyboard).
enum class UiKeyboardMode : std::uint8_t { Headset, Gamepad, Always, Off };

// What the virtual keyboard needs to know and fa_ui cannot find out: the runtime sets it before every update().
struct UiKeyboardContext {
    UiKeyboardMode mode = UiKeyboardMode::Headset;
    std::optional<Mat4> head;  // the player's head in the world, while a headset draws the game
    // The project's keyboards/<name>.json, if it has one, and the names it has (for "did you mean").
    std::function<std::optional<std::string>(std::string_view name)> layout;
    std::function<std::vector<std::string>()> layouts;
};

// Where a click on a widget of the game goes (UiSystem::click_aim).
struct UiClickAim {
    std::optional<Vec2> point;  // design pixels; nullopt when the widget cannot be clicked, `problem` says why
    Entity mesh, camera;        // set when the click goes through a render target shown on a mesh (UiPageAim)
    std::string problem;        // why it cannot be clicked: no leading capital, no final full stop
};

class UiSystem {
public:
    UiSystem() = default;
    // Gives the IME back (a UiSystem that turned it on turns it off, see set_design_to_window).
    ~UiSystem();
    UiSystem(const UiSystem&) = delete;
    UiSystem& operator=(const UiSystem&) = delete;
    // Takes what `other` carries from one update() to the next (focus, press, drag, tooltip, motion, clicks), for an engine
    // that goes back to an earlier step (fa/runtime/snapshot.h). Hooks, warnings and what holds the IME or the phone's
    // keyboard stay as they are. A default-constructed UiSystem is a place to keep that state.
    void copy_state_from(const UiSystem& other);

    // Every frame, before scripts.update: lays out containers, then updates hover / press / focus / values from `input`
    // and pushes ui.* events. `dt` is REAL (unscaled) seconds: the UI works while time.scale is 0. `designSize` is the
    // renderer's target size (anchors are relative to it). It also hands the rectangles of the active TouchStick and
    // TouchButton widgets to input.set_touch_controls (fingers landing before the next frame hit what is drawn now) and
    // writes their runtime fields (value, pressed, shown) back from the touch pad.
    void update(World& world, Input& input, Vec2 designSize, float dt, const VisualMeasure& measure);

    // The touch-controls part of update() alone: hands the rectangles to input and writes `shown` back. The runtime calls it
    // when the touch interface is forced (Input::set_force_touch) before a picture, so the controls show without a step.
    void sync_touch_controls(World& world, Input& input, Vec2 designSize);

    // Lays out Panel (layout != none) and ScrollList children only, in UI units (ui_rect.h: the world's ui_scale()), and holds a
    // Panel between its minSize and maxSize. A child is placed by World::ui_layout_offset, never by writing its Transform.position
    // (that stays the author's nudge from the slot); the offset of anything the pass did not place is cleared. update() calls it first; the runtime calls it again
    // right before drawing so changes a script made during the frame are drawn in place. `warn` false (ui.layout() from a
    // script, which is still changing the menu) skips the "fit panel larger than the screen" warning: the frame's own
    // layout logs it if the final menu is still too big.
    void layout(World& world, Vec2 designSize, const VisualMeasure& measure, bool warn = true);

    // Migrates a scene saved before 0.30, whose laid-out children carry the layout's result in Transform.position: sets x and y of
    // the position to 0 for every laid-out child whose position equals its layout offset (what the old engine wrote), after a
    // layout pass has run. Returns the ids of the entities it changed (dryRun: the ids it WOULD change, nothing is written). The
    // picture does not change: the offset stays. The test is a guess: a nudge made on purpose that equals the slot offset counts
    // too, and a child of a ScrollList is compared with the offset it has at the list's CURRENT scroll, so a list scrolled since
    // the scene was loaded can hide a baked position: run it right after loading the scene, and look at a dryRun first.
    std::vector<std::string> reset_baked_positions(World& world, bool dryRun = false);

    // The clipboard a focused TextField pastes from (Ctrl+V / Cmd+V) and copies to (Ctrl+C / Cmd+C). The Engine sets it;
    // without one the keys do nothing.
    void set_clipboard(Clipboard* clipboard) { clipboard_ = clipboard; }

    // The platform keyboard (native plugins, plugin API 3). With a handler, a TextField that takes the focus while the last input
    // was a gamepad (or gets the pad's submit button again) is offered to it; when it answers true, input.platformKeyboard()
    // is true until the field loses the focus, and the menu kit's on-screen keyboard stays closed. Without a handler nothing
    // changes. The handler runs inside update() and reset() on the game thread.
    void set_text_input_handler(TextInputHandler handler) { textInput_ = std::move(handler); }
    // How the IME is told where the caret is (fa/platform/ime.h): the UI turns the IME on while a TextField has the focus and
    // sends the exact rectangle of the field's caret every frame (a thin bar at the caret, or inside the composition).
    // `mapper` takes a design pixel to a FRAMEBUFFER pixel (the Engine sets it from its window, the same mapping as the platform
    // keyboard's rectangle: not divided by the DPI scale); without one, design pixels are framebuffer pixels. The editor's
    // embedded game view sets none, so a candidate window there sits at the design pixel, not under the viewport's caret.
    // A turned TextField gives the IME the axis-aligned bounding box of its caret bar as drawn: the candidate window of a
    // rotated field sits at that box, not on the tilted bar.
    // The IME is one per process, so only ONE UiSystem has it at a time: the first whose focused field wants it keeps it until that
    // field loses the focus, the UiSystem is reset or destroyed, or it stops updating (more than 30 update() calls of other
    // UiSystems go by without one of its own: the editor's panels while a game runs, left with a focused field; the other UI then
    // drops what was composing and takes over). Another UiSystem's TextField is typed into as a plain field (no composition, no
    // candidate window) meanwhile and takes the IME on the update after it is free. Neither UiSystem is thread-safe: the game thread.
    void set_design_to_window(std::function<Vec2(Vec2)> mapper) { designToWindow_ = std::move(mapper); }
    // Text the platform keyboard returned: replaces the text of the field that took the keyboard if it still has the focus
    // (cut to its maxLength, control characters dropped) and sends ui.change when the text changed. False when no field is
    // waiting for it: the text is dropped.
    bool submit_text(World& world, const std::string& text);

    // A virtual pointer for a gamepad cursor and for tests: from the next update() on, the UI takes the pointer's place
    // and left button from here instead of from the mouse, so hover, press, drag of a Slider, click and the wheel's
    // target work as with the mouse (a click is a `down` that goes true and then false). The real mouse is ignored until
    // clear_pointer(). A scene load clears it.
    void set_pointer(Vec2 position, bool down) {
        pointerOn_ = true;
        pointerPos_ = position;
        pointerDown_ = down;
    }
    void clear_pointer() { pointerOn_ = false; }
    bool has_pointer() const { return pointerOn_; }
    // True when the pointer (the mouse, or the virtual one) is over ui_widget_at() something at the last update().
    bool pointer_over_ui() const { return pointerOverUi_; }
    // True when the wheel of the last update() scrolled a ScrollList under the pointer: Input::mouse_wheel() reads 0 for
    // the rest of that frame, so scripts and the game do not also zoom or scroll with it.
    bool wheel_consumed() const { return wheelConsumed_; }

    // ---- The virtual keyboard (fa/scene/virtual_keyboard.h): update() opens, draws and types with it.
    void set_keyboard_context(UiKeyboardContext context) { keyboard_ = std::move(context); }

    // ---- WorldCanvas pointers. The mouse (or the virtual pointer) is followed through set_canvas_ray; a headset's rays
    // and finger tips are given here before update(), and stay until given again.
    void set_canvas_ray(UiCanvasRayFn fn) { canvasRay_ = std::move(fn); }
    void set_canvas_pointers(std::vector<UiCanvasPointer> pointers) { canvasInput_ = std::move(pointers); }
    // The canvas on which the pointer `name` holds a press (kNullEntity: none), so its owner can go on reporting the
    // point on that canvas while the drag leaves it.
    Entity canvas_pressed(std::string_view name) const;
    // Whether the pointer `name` is over a ScrollList of a canvas that has more to show: its stick scrolls, so the game
    // leaves it alone.
    bool canvas_scrolls(std::string_view name) const;
    // Where the mouse goes through the camera to reach the canvas, or nothing: what the last update() found.
    Entity mouse_canvas() const { return mouseCanvas_; }

    // The camera projection the world-space Interactable widgets are hit-tested with (see UiProjectFn). Empty = the default.
    void set_world_projection(UiProjectFn project) { project_ = std::move(project); }
    // The culling mask of the camera that draws at the pointer (see UiMaskFn). Empty = no world-space Interactable is hidden.
    void set_world_mask(UiMaskFn mask) { mask_ = std::move(mask); }
    // Where no world-space Interactable can be newly hovered or pressed (see UiWorldBlockedFn). Empty = nowhere.
    void set_world_blocked(UiWorldBlockedFn blocked) { blocked_ = std::move(blocked); }
    // How the pointer reaches a render target shown on a mesh (see UiSurfaceFn). Empty = never: Interactables are only seen through the
    // main camera. Under the pointer a page replaces the main view's world-space Interactables with the ones seen by the page's camera:
    // hover, click, press / release and slider drags work through it. Screen widgets still win over the page.
    void set_surface_pointer(UiSurfaceFn fn) { surface_ = std::move(fn); }

    // How a click reaches a widget that is only shown on a page (see UiPageAimFn). Empty = never.
    void set_page_aim(UiPageAimFn fn) { pageAim_ = std::move(fn); }
    // The page under the screen point `p` (see UiSurfaceFn): the mesh and camera a click there goes through. nullopt over the main view.
    std::optional<UiSurface> page_at(Vec2 p) const { return surface_ ? surface_(p, nullptr) : std::nullopt; }

    // ui_widget_at() plus the Interactable widgets: a screen widget (or screen-space Interactable) wins over a world-space one under the
    // same point, which is seen through the camera that draws at `p`. `measure` sizes the visuals of the Interactables.
    Entity widget_at(const World& world, Vec2 designSize, Vec2 p, const VisualMeasure& measure = {},
                     Entity ignore = kNullEntity) const;
    // Where the Interactable `e` is on the screen, in design pixels: the box around its hit area, seen through the camera that draws
    // it. nullopt for an inactive entity, one that is no Interactable, or one with no hit area (no size and no children with bounds).
    // `hiddenByCamera` (optional) is set to true when the entity is an Interactable in world space whose hit area exists but the camera
    // that draws at its centre does not draw it (Camera.showTags / hideTags): it takes no pointer through that camera.
    std::optional<Rect> interactable_rect(const World& world, Entity e, Vec2 designSize,
                                          const VisualMeasure& measure = {}, bool* hiddenByCamera = nullptr) const;

    // The hit area of the Interactable `e` as a quad of corners (design pixels, or page pixels when `project` is a page's), seen through
    // `project` and `mask` (the camera it belongs to). nullopt for an entity that is no Interactable, is inactive, has no hit area, or is
    // not drawn by `mask`. Does not use the main view's projection: this is how a page's camera sees the widget.
    std::optional<std::array<Vec2, 4>> interactable_quad(const World& world, Entity e, Vec2 designSize,
                                                         const VisualMeasure& measure, const UiProjectFn& project,
                                                         const CameraMask& mask) const;
    // Where to click the Interactable `e` (also any other widget with a screen rectangle): the centre of its rectangle on the screen,
    // or, for a widget the main view does not show, a point of a mesh that shows the render target the widget is drawn on. When it
    // cannot be clicked, `problem` says why and the caller adds how to fix it. Same checks as interactable_rect.
    UiClickAim click_aim(const World& world, Entity e, Vec2 designSize, const VisualMeasure& measure = {}) const;

    Entity focused() const { return focus_; }
    // Gives focus to `e` (kNullEntity clears it, and the focus then stays empty: an open Panel's autoFocus does not take
    // it back until the next ui_up / ui_down / ui_left / ui_right press) and emits ui.focus. Returns false, and changes nothing, when `e` cannot
    // take focus: not alive, not a Button / Toggle / Slider / TextField, inactive or not interactable.
    bool set_focus(World& world, Entity e);
    Entity hovered() const { return hover_; }

    // Sets a Slider as a drag would: focuses it, clamps `value` to [min, max], snaps it to `step`, and sends ui.change when the
    // number changed. Returns the value the slider now has. `e` must be an alive, active, interactable Slider (checked by the
    // ui.set_slider command, which is what tests call).
    float set_slider(World& world, Entity e, float value);

    // The ui.state command: {focused, hovered, uiScale, widgets: [{id, kind, rect: [x, y, w, h], focused, hovered, pressed,
    // interactable, visible, value?, text?, overflowed?}]} in reading order (top, then left). `visible` is false when a ScrollList
    // clips the widget away entirely, or for a TouchStick / TouchButton that is not shown.
    // Screen-space Text entities follow the widgets, as {id, kind: "Text", rect, text, ...}; `measure` sizes their rect.
    // `within` (not kNullEntity): only that entity and the ones under it in the scene hierarchy are listed, in the same order.
    // The result also has `complete`, always true today: every active widget and screen-space Text with text is listed
    // (the field is kept so a future cap can say "cut" without changing the shape).
    Json state(const World& world, Vec2 designSize, const VisualMeasure& measure = {},
               Entity within = kNullEntity) const;

    // ---- tooltips. The Engine sets the I18n; update() decides what shows (World::ui_tooltip()).
    void set_i18n(const I18n* i18n) { i18n_ = i18n; }
    void set_tooltip_hooks(UiTooltipHooks hooks) { tooltipHooks_ = std::move(hooks); }
    // `e` has a script function that gives its tooltip (or not any more).
    void set_script_tooltip(Entity e, bool on);
    // A function gives the tooltip for the pointer resting on no widget.
    void set_world_tooltip(bool on) { worldTooltip_ = on; }
    // Shows `content` now, near `at` (screen pixels), whatever the rest timer says; it stays until hide_tooltip(), until the pointer
    // moves more than the slop from where it was, or a scene load. Returns the problem when `content` is not a tooltip.
    Result<void> show_tooltip(World& world, const Json& content, Vec2 at, Vec2 designSize,
                              const VisualMeasure& measure);
    void hide_tooltip(World& world);
    // Seconds of rest still needed before the tooltip under the pointer shows (0 once it shows), for tests.
    float tooltip_wait() const { return tooltipShown_ ? 0.0f : std::max(0.0f, tooltipDelay_ - tooltipRest_); }

    // ---- drag and drop. update() starts a drag when the pointer moves past the slop of a draggable widget it pressed, emits
    // ui.dragStart / ui.dragOver / ui.drop / ui.dragCancel (data: {id: source, payload, x, y, target: id | null, accepts}, and
    // `reason` on a cancel) and swallows the click. A target is the nearest widget at or above the one under the pointer that
    // has a rule from set_drop_target(); a widget with none refuses, the world (nothing under the pointer) accepts unless
    // set_drop_target(kNullEntity, ...) says otherwise.
    void set_drop_hooks(UiDropHooks hooks) { dropHooks_ = std::move(hooks); }
    void set_drop_target(Entity e, UiDropMode mode);
    // The widget that follows the pointer while dragging (its centre under the pointer; it is ignored by hit-testing). kNullEntity = none.
    void set_drag_image(Entity e) { dragImage_ = e; }
    bool dragging() const { return drag_.active; }
    // null when no drag; else {id, payload, from: [x, y], x, y, target: id | null, accepts}.
    Json drag_json(const World& world) const;
    // Ends the drag with ui.dragCancel {reason} (no-op when none).
    void cancel_drag(World& world, const char* reason = "cancel");

    // Charts. update() finds the topmost widget under the pointer; when it is a Chart, the sample under the pointer (chart.h) is
    // written to Chart.hoverIndex / hoverSeries and the game event ui.chartHover {id, index, series, value} is sent each time the
    // chart or the sample changes; {index: -1, series: -1} (no value) when the pointer leaves the chart or the chart goes away.

    // CameraViews. update() sends the game event ui.viewPointer {id, phase, x, y, u, v, dx, dy, wheel} for the pointer over the topmost
    // CameraView: "down" at the press, "drag" while it moves with the button held, "up" at the release (to the view that was
    // pressed, wherever the pointer is then), "wheel" for the mouse wheel (which the view then keeps from scripts and ScrollLists).

    // Interactable. Writes the runtime state of every Interactable (`state`, no flags while disabled), moves the knob and fill of
    // the sliders to their value and applies the InteractableVisual entities. update() ends with it and layout() starts with it,
    // so what a script changed (enabled, on, value) is drawn in the same frame.
    void sync_interactables(World& world, Vec2 designSize, const VisualMeasure& measure);

    // Scene load: no focus, no hover, no press, no tooltip, no drag.
    void reset();

    // UiMotion (motion.cpp, docs/UI.md "Motion"): update() advances every transition with its dt. This one finishes them all
    // now (every appear, leave, hover... reaches its end state, a leave does its onLeave) and clears the poses: what ui.check_layout
    // measures.
    void settle_motion(World& world);

private:
    // The playing state of one UiMotion (motion.cpp). Runtime only: nothing of it is saved.
    struct MotionRec {
        bool started = false;      // appear began
        float appearT = 0.0f;      // seconds since the element became active
        float appearExtra = 0.0f;  // delay added by the parent's stagger
        bool leaveStarted = false;
        float leaveT = 0.0f;
        std::array<float, 4> weight{};     // hover, press, focus, disabled: 0..1 towards the state
        std::array<float, 4> entryT{};     // seconds since the state began (the one-shot presets)
        std::array<float, 4> holdDelay{};  // delay still to wait before the state moves
        std::array<bool, 4> was{};         // the state held last frame
        float valueT = -1.0f;              // seconds since the value changed (< 0 = none running)
        double lastValue = 0.0;
        bool haveValue = false;
        bool warnedEasing = false;
    };
    void update_motion(World& world, float dt);
    std::map<std::uint64_t, MotionRec> motion_;
    // UiMeter and NumberCounter (meter.cpp, docs/UI.md "Meters", "Counting numbers"): their animation state lives in the
    // components' runtime fields (never saved); update() advances them with its dt, next to update_motion.
    void update_meters(World& world, float dt);
    void update_counters(World& world, float dt);
    std::unordered_set<u64> warnedCounterEasing_;  // counters whose unknown easing name was reported

    // Auto-repeat of a held direction / key: fires on the press, then after 0.4 s and every 0.1 s (real time).
    struct Repeat {
        bool held = false;
        float time = 0.0f, next = 0.0f;
        bool tick(bool pressed, bool down, float dt);
    };

    // autoSize: the design size of a widget and the size the UI wrote last (a different current size is a new design size).
    struct AutoSizeMemo {
        Vec2 design, applied;
    };
    std::unordered_map<u64, AutoSizeMemo> autoSizes_;
    std::unordered_set<u64> warnedClip_;  // turned ScrollLists already reported (their scissor is the bounding box)
    std::unordered_set<u64> warnedFit_;   // fit panels already reported as larger than the screen
    std::unordered_set<u64>
        warnedBaked_;  // laid-out children whose position looks baked by an older engine, already reported
    std::unordered_set<u64>
        placed_;  // what the running layout pass gave a layout offset (the rest is cleared at its end)

    // ---- The virtual keyboard (virtual_keyboard.cpp).
    struct KeyHold {
        Entity key;
        float time = 0.0f, next = 0.0f;  // seconds held, and when the hold does something
        bool used = false;               // it did: the release types nothing
    };
    void keyboard_step(World& world, Input& input, float dt, std::size_t eventsFrom);
    void keyboard_open(World& world, Entity field, bool pad);
    void keyboard_close(World& world, Entity keyboard, bool focusField);
    void keyboard_show(World& world, Entity keyboard, Entity field);
    void keyboard_key(World& world, Entity keyboard, Entity field, const std::string& token);
    static bool keyboard_keeps_focus(const World& world, Entity e);  // e is part of a keyboard: a press keeps the focus
    // The engine's keyboard, or one of the scene's, types into `field` whatever the platform has: its own stays down.
    bool keyboard_serves(const World& world, Entity field) const;
    UiKeyboardContext keyboard_;
    Entity kbFocus_;    // the TextField the keyboard was last opened (or closed) for
    Entity kbPressed_;  // the TextField held down at the last update
    std::vector<KeyHold> kbHolds_;
    std::set<std::string> kbWarned_;  // what is wrong with a layout file or name is said once
    Entity submitKey_;  // a key of a keyboard that ui_submit (a pad's A, Enter) holds down: it types on release

    // What a canvas pointer is doing, kept from one update() to the next.
    struct CanvasState {
        std::string name;
        Entity canvas, hover, press;
        Entity list;  // the ScrollList under the press: a drag scrolls it
        Vec2 start{}, last{};
        float scrollStart = 0.0f;
        bool down = false, scrolling = false;
        Entity armed;  // the canvas the finger tip was last seen in front of
        bool poking = false, overList = false;
    };
    // Where a pointer with a ray or a finger tip is, into its canvas, px and down.
    void resolve_canvas_pointer(const World& world, CanvasState& state, UiCanvasPointer& pointer) const;
    std::vector<CanvasState> canvasStates_;
    std::vector<UiCanvasPointer> canvasInput_;
    UiCanvasRayFn canvasRay_;
    Entity mouseCanvas_;
    std::optional<UiCanvasPointer> mouse_canvas_pointer(const World& world, Vec2 screen, bool overScreenUi, bool down);
    void update_canvas_pointers(World& world, Input& input, Vec2 designSize, const VisualMeasure& measure,
                                const std::vector<ui_detail::Item>& items, const std::optional<UiCanvasPointer>& mouse);
    bool canvas_hovered(Entity e) const;
    bool canvas_held(Entity e) const;
    // The widget at a screen point on the WorldCanvas that takes the pointer there (kNullEntity: the canvas has none
    // there); nullopt when no canvas does.
    std::optional<Entity> canvas_widget_at(const World& world, Vec2 screen, Entity ignore) const;
    // click_aim() of a widget of a WorldCanvas: where the camera shows it, or why the pointer cannot reach it.
    UiClickAim canvas_click_aim(const World& world, Entity e, Entity canvas, Vec2 designSize) const;
    // A press that drags a slider, as the screen pointer does; ui.change carries the pointer's name.
    void drag_slider(World& world, const ui_detail::Item& item, Vec2 at, Vec2 design, const std::string& pointer);

    Entity focus_, hover_, press_;
    Entity hoverFocused_;  // the hovered Interactable whose focusOnHover entry already moved the focus
    Entity prevHover_;     // the Interactable the pointer was over at the last update (ui.hover is sent on a change)
    UiProjectFn project_;
    UiMaskFn mask_;
    UiWorldBlockedFn blocked_;
    bool world_blocked(const Vec2* pointer) const { return blocked_ && blocked_(pointer); }
    UiSurfaceFn surface_;
    UiPageAimFn pageAim_;
    CameraMask mask_at(const Vec2* pointer) const { return mask_ ? mask_(pointer) : CameraMask{}; }
    UiSurfacePin pressSurface_;  // the page mesh the pressed Interactable sits on (mesh null: it is not on a page)
    std::unordered_set<u64> warnedKnobs_;  // knobs / fills that are not children of their slider, already reported
    bool focusCleared_ = false;            // set_focus(null) was called: autoFocus waits for a navigation press
    bool pointerOn_ = false, pointerDown_ = false, pointerPrevDown_ = false, pointerOverUi_ = false,
         wheelConsumed_ = false;
    Vec2 pointerPos_{};
    TextInputHandler textInput_;
    std::function<Vec2(Vec2)> designToWindow_;
    // This UI holds the IME (a TextField has the focus and no other UiSystem had it first).
    bool holds_ime() const;
    std::uint64_t imeUpdate_ =
        0;             // the process-wide count of update() calls at this UI's last one (a holder that stopped)
    Entity imeField_;  // the TextField the IME is working for (the focused one; kNullEntity = none)
    // Gives the IME back if this UI holds it: (cancels the composition,) turns it off.
    void release_ime(bool cancel = true);
    Clipboard* clipboard_ = nullptr;
    Entity platformField_;  // the TextField the platform keyboard was taken for (kNullEntity = none)
    Entity askedField_;     // the TextField the handler was asked about since it got the focus
    void release_platform_keyboard(const World* world);
    void drop_focus(World& world);  // lets go of the focus: the flag goes down, an Interactable sends ui.blur
    // The UI asked for the phone's keyboard (a TextField has focus, last input not a pad).
    bool keyboardRaised_ = false;
    bool scrollToFocus_ = false;  // the focus changed: the next layout scrolls the focused widget into view
    float clock_ = 0.0f;          // the UI's own unscaled clock (caret blink)
    float caretStart_ = 0.0f;     // clock_ at the last edit or focus change: the caret is visible then
    std::array<Repeat, 4> nav_;   // up, down, left, right
    Repeat backspace_, delete_;

    // TextField editing (textfield.cpp). The UI remembers what it last wrote to the focused field, so a script that writes the
    // text, caretIndex or the selection in between is told from the player's edits.
    struct FieldMemo {
        Entity e;
        std::string text;
        std::int32_t caret = 0, selStart = 0, selEnd = 0;
    };
    FieldMemo fieldMemo_;
    float clickTime_ = -100.0f;  // clock_ at the last press on a TextField (double and triple click)
    Entity clickField_;
    Vec2 clickPos_;
    int clickCount_ = 0;
    Rect imeCaret_;  // the focused field's caret in design pixels, this frame (valid when imeCaretValid_)
    bool imeCaretValid_ = false;
    void field_focus(World& world, Entity e);  // the caret goes to the end of a field that got the focus
    // Reads the caret and the anchor of the selection from the field, after what a script may have written since
    // the UI last did.
    void field_sync(Entity e, TextField& tf, std::int32_t& caret, std::int32_t& anchor);
    // Writes them (`text` is already written); the memo follows only when `e` is the field it is about.
    void field_store(Entity e, TextField& tf, std::int32_t caret, std::int32_t anchor);
    // Typing, deleting, clipboard, Home / End.
    void field_keys(World& world, Entity e, TextField& tf, Input& in, float dt);
    void field_arrow(World& world, Entity e, TextField& tf, Input& in, bool left);
    // Types the IME's composition into field `e` at its caret (once) and ends it in `in`; the caller then tells the backend.
    void field_commit_composition(World& world, Entity e, Input& in);
    // A press, drag or release of the pointer on the focused TextField `e` (mouse in screen pixels).
    void field_pointer(World& world, Entity e, TextField& tf, Input& in, Vec2 design, Vec2 mouse, bool pressed,
                       bool down, const VisualMeasure& measure);
    // Per frame, for the focused or any field: the scroll, composition caret and (focused) the IME's caret rectangle.
    void field_frame(World& world, Entity e, TextField& tf, Input& in, Vec2 design, const VisualMeasure& measure);

    // Chart hover: the chart and sample the pointer was over at the last update (ui.chartHover is sent when it changes).
    void update_chart_hover(World& world, Vec2 designSize, Vec2 mouse);
    Entity chartHover_;
    std::int32_t chartHoverSeries_ = -1, chartHoverIndex_ = -1;

    // CameraView pointer events (view.cpp): the view a press landed on, and where the pointer was at the last event.
    void update_view_pointer(World& world, Input& input, Vec2 designSize, Vec2 mouse, bool down, bool pressed,
                             bool released);
    Entity viewDrag_;
    Vec2 viewLast_{};

    // drag and drop (drag.cpp)
    struct DragState {
        bool active = false;
        Entity source;
        std::string sourceId;
        Json payload;
        Vec2 from{}, pos{};
        Entity target;
        bool accepts = false;
        bool started = false;  // dragStart not sent yet
    };
    void update_drag(World& world, Vec2 designSize, Vec2 mouse, bool down, bool pressed, bool released,
                     const VisualMeasure& measure, bool navCancel);
    void drag_emit(World& world, const char* name, const char* reason = nullptr);
    DragState drag_;
    Entity dragCand_;  // a draggable widget the pointer pressed and has not yet moved far enough
    Vec2 dragCandFrom_{};
    UiDropHooks dropHooks_;
    std::unordered_map<u64, UiDropMode> dropRules_;
    UiDropMode worldDrop_ = UiDropMode::Accept;
    Entity dragImage_;
    Vec2 lastDragPos_{};
    u64 lastDragTarget_ = 0;
    bool lastDragAccepts_ = false;

    // tooltips (tooltip.cpp)
    void update_tooltip(World& world, const Input& input, Vec2 designSize, float dt, const VisualMeasure& measure,
                        Vec2 pointer, bool pointerDown);
    Vec2 lastPointer_{};  // where the pointer was at the last update()
    Vec2 manualAt_{};     // where show_tooltip() was asked to put the tooltip
    const I18n* i18n_ = nullptr;
    UiTooltipHooks tooltipHooks_;
    std::unordered_set<u64> scriptTooltips_;
    bool worldTooltip_ = false;
    float tooltipRest_ = 0.0f, tooltipDelay_ = 0.5f;
    bool tooltipShown_ = false, tooltipManual_ = false;
    Vec2 tooltipAnchor_{};
    u64 tooltipTarget_ = 0;  // the widget bits the timer runs for (0 = the world)
    Json tooltipManualContent_;
    std::string tooltipWarned_;  // the last bad-tooltip warning, so one that stays on screen is logged once
};

// UiMotion preview (motion.cpp): what the editor's "Preview" buttons play. These read the component and the hierarchy and write
// nothing: no record of the UiSystem is touched, so a preview never changes what a running game plays. The reduce motion setting
// is not applied (a preview shows the motion as designed).
// `transition` is 0..6: appear, leave, hover, press, focus, disabled, valueChanged (the order of the UiMotion fields).
inline constexpr int kUiMotionTransitions = 7;
// How long the preview of one transition lasts, in seconds: the delay and the duration (for appear, the stagger delay of this
// element too); for hover, press, focus and disabled the state comes on, is held for a moment and goes off again (a bounce, shake or
// pulse plays once). 0 when the transition has no preset or the entity has no UiMotion.
float ui_motion_preview_length(const World& world, Entity e, int transition);
// The pose `t` seconds into that preview (identity before it starts and after it ends, except that a leave ends at its away pose).
World::UiMotionPose ui_motion_preview_pose(const World& world, Entity e, int transition, float t);

}  // namespace fa
