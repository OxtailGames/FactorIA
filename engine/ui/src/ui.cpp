#include "fa/ui/ui.h"
#include "fa/platform/ime.h"
#include "fa/scene/chart.h"

#include <algorithm>
#include <array>
#include <cmath>

#include "fa/core/utf8.h"
#include "fa/scene/text_fit.h"
#include "fa/scene/world_canvas.h"
#include "ui_internal.h"

namespace fa {

namespace ui_detail {

float snap_slider(const Slider& s, float v) { return snap_value(v, s.min, s.max, s.step); }
float snap_slider(const Interactable& s, float v) { return snap_value(v, s.min, s.max, s.step); }

float slider_value_at(const World& w, const Item& it, const Slider& s, Vec2 at, Vec2 design) {
    const float k = ui_scale_clamped(w.ui_scale());  // the track is laid out in UI units, the pointer is in pixels
    // A turned slider: the pointer in the slider's own frame, against its own (unturned) rectangle.
    const Rect unitRect = it.oriented ? *ui_layout_rect(w, it.e, design)
                                      : Rect{it.rect.x / k, it.rect.y / k, it.rect.w / k, it.rect.h / k};
    const float px = it.oriented ? ui_local_point(w, it.e, design, at).x : at.x;
    const bool mirrored = ui_mirrored(w, it.e);
    const float t = ui_slider_fraction(ui_slider_track(s, unitRect, mirrored), px / k, mirrored);
    return snap_slider(s, s.min + t * (std::max(s.min, s.max) - s.min));
}

}  // namespace ui_detail

using ui_detail::control_of;
using ui_detail::depth_of;
using ui_detail::is_custom;
using ui_detail::Item;
using ui_detail::item_contains;
using ui_detail::slider_value_at;
using ui_detail::snap_slider;

namespace {

constexpr float kRepeatDelay = 0.4f, kRepeatInterval = 0.1f;  // seconds, real time

enum Dir { Up, Down, Left, Right };
const char* const kDirAction[4] = {"ui_up", "ui_down", "ui_left", "ui_right"};

// ---------------------------------------------------------------------------------------------------------- events --
// ui.* events: data = {id} (null without a source), plus {value} when `value` is given.
void emit(World& w, const char* name, Entity source, Json value = nullptr) {
    Json data = Json::object({{"id", source ? Json(w.id_of(source)) : Json(nullptr)}});
    if (!value.is_null()) data["value"] = std::move(value);
    w.events().game.push_back(GameEvent{name, std::move(data), source});
}

// ----------------------------------------------------------------------------------------------------------- slider --
// The keyboard / pad increment of a slider.
float slider_increment(float step, float lo, float hi) { return step > 0.0f ? step : (hi - lo) / 20.0f; }

// What the focus and the pointer flags of a widget are written to: a built-in's UiControl or an Interactable.
bool is_focusable(const World& w, Entity e) {
    if (!w.alive(e) || !w.active_in_hierarchy(e)) return false;
    if (const UiControl* c = control_of(w, e)) return c->interactable;
    const Interactable* ia = w.get<Interactable>(e);
    return ia && ia->enabled;
}
bool wants_auto_focus(const World& w, Entity e) {
    if (const UiControl* c = control_of(w, e)) return c->autoFocus;
    const Interactable* ia = w.get<Interactable>(e);
    return ia && ia->autoFocus;
}
void set_focused_flag(World& w, Entity e, bool on) {
    if (UiControl* c = control_of(w, e))
        c->focused = on;
    else if (Interactable* ia = w.get<Interactable>(e))
        ia->focused = on;
}

// Active Button / Toggle / Slider / TextField in creation order.
// Under a modal Panel the widgets outside it are listed as not interactable: no focus, navigation, hover or press.
std::vector<Item> controls(const World& w, Vec2 design, Entity modal) {
    std::vector<Item> out;
    bool any = false;
    for (const TypeInfo* t : {&World::type_of<Button>(), &World::type_of<Toggle>(), &World::type_of<Slider>(),
                              &World::type_of<TextField>()})
        any = any || w.any(t);
    if (!any) return out;
    for (Entity e : w.entities()) {
        const UiKind k = ui_kind(w, e);
        if (!ui_is_control(k) || !w.active_in_hierarchy(e)) continue;
        const UiControl* c = control_of(w, e);
        bool inScope = true;
        if (modal) {
            inScope = false;
            for (Entity a = e; a && !inScope; a = w.parent(a)) inScope = a == modal;
            inScope = inScope || ui_detail::keyboard_in_modal(w, e, modal);
        }
        out.push_back(ui_detail::widget_item(w, e, k, design, c->layer, c->interactable && inScope, inScope));
    }
    return out;
}

// The on-screen gamepad: the rectangles of the active TouchStick / TouchButton widgets go to Input in creation order (a
// later one wins an overlap, like the pointer); the touch pad's state comes back into their runtime fields.
void touch_controls(World& w, Input& in, Vec2 design) {
    static_assert(std::size_t(PadButton::RightThumb) + 1 == std::size_t(GamepadButton::Count),
                  "PadButton mirrors GamepadButton");
    if (!w.any<TouchStick>() && !w.any<TouchButton>()) {
        if (!in.touch_controls().empty()) in.set_touch_controls({});
        return;
    }
    std::vector<Input::TouchControl> list;
    for (Entity e : w.entities()) {
        const UiKind k = ui_kind(w, e);
        if ((k != UiKind::TouchStick && k != UiKind::TouchButton) || !w.active_in_hierarchy(e)) continue;
        Input::TouchControl c;
        c.id = e.bits();
        c.rect = *ui_rect(w, e, design);
        if (const TouchStick* s = w.get<TouchStick>(e)) {
            c.stick = true;
            c.rightStick = s->stick == TouchStickSide::Right;
        } else {
            c.button = GamepadButton(w.get<TouchButton>(e)->button);
        }
        list.push_back(c);
    }
    in.set_touch_controls(std::move(list));
    const bool touch = in.last_device() == InputDevice::Touch;
    for (const Input::TouchControl& c : in.touch_controls()) {
        const Entity e = Entity::from_bits(c.id);
        if (TouchStick* s = w.get<TouchStick>(e)) {
            s->value = c.value;
            s->pressed = c.down;
            s->shown = touch || !s->touchOnly;
        } else if (TouchButton* b = w.get<TouchButton>(e)) {
            b->pressed = c.down;
            b->shown = touch || !b->touchOnly;
        }
    }
}

void reading_order(std::vector<Item>& items) {
    std::stable_sort(items.begin(), items.end(), [](const Item& a, const Item& b) {
        return a.rect.y != b.rect.y ? a.rect.y < b.rect.y : a.rect.x < b.rect.x;
    });
}

}  // namespace

namespace ui_detail {

// The children of a ScrollList sit scroll pixels above their unscrolled place.
bool scrollable(const World& w, Entity e, Vec2 design, const VisualMeasure& measure) {
    const ScrollList& s = *w.get<ScrollList>(e);
    const Rect r = *ui_layout_rect(w, e, design);  // UI units, like screen_rect, padding and scroll
    float bottom = -1e30f;
    for (Entity c : w.children(e))
        if (w.active_in_hierarchy(c))
            if (const std::optional<Rect> cr = ui_detail::screen_rect(w, c, design, measure))
                bottom = std::max(bottom, cr->y + cr->h);
    if (bottom < -1e29f) return false;
    const float content = bottom + s.scroll - (r.y + s.padding.y);
    return content - (r.h - s.padding.y - s.padding.w) > 0.5f;
}

namespace {
// The topmost active modal Panel of one surface (kNullEntity: the screen).
Entity modal_of(const World& w, Entity canvas) {
    Entity best;
    int bestLayer = 0;
    if (!w.any<Panel>()) return best;
    const bool canvases = w.any<WorldCanvas>();
    for (Entity e : w.entities()) {
        const Panel* p = w.get<Panel>(e);
        if (!p || !p->modal || !w.active_in_hierarchy(e)) continue;
        if (canvases && canvas_of(w, e) != canvas) continue;
        if (!best || p->layer >= bestLayer) {
            best = e;
            bestLayer = p->layer;
        }
    }
    return best;
}
}  // namespace

Entity canvas_modal(const World& w, Entity canvas) { return modal_of(w, canvas); }

}  // namespace ui_detail

Entity ui_modal_panel(const World& w) { return ui_detail::canvas_modal(w, kNullEntity); }

namespace {
bool within(const World& w, Entity e, Entity scope) {
    for (Entity a = e; a; a = w.parent(a))
        if (a == scope) return true;
    return false;
}
}  // namespace

namespace {
// The topmost widget of one surface (kNullEntity: the screen) under `p`, in that surface's pixels.
Entity widget_on(const World& w, Entity canvas, Vec2 design, Vec2 p, Entity ignore) {
    Entity best;
    int bestLayer = 0;
    const Entity modal = ui_detail::canvas_modal(w, canvas);
    const bool canvases = w.any<WorldCanvas>();
    for (Entity e : w.entities()) {
        const UiKind k = ui_kind(w, e);
        if (k == UiKind::None || k == UiKind::Captions || !w.active_in_hierarchy(e)) continue;
        if (modal && !within(w, e, modal) && !ui_detail::keyboard_in_modal(w, e, modal)) continue;
        if (canvases && canvas_of(w, e) != canvas) continue;
        if (ignore) {
            bool under = false;
            for (Entity a = e; a && !under; a = w.parent(a)) under = a == ignore;
            if (under) continue;
        }
        const UiBox& box = *ui_box(w, e);
        if (k == UiKind::Panel && box.color.a <= 0.0f && box.texture.empty()) continue;
        if (const TouchStick* ts = w.get<TouchStick>(e); ts && !ts->shown) continue;
        if (const TouchButton* tb = w.get<TouchButton>(e); tb && !tb->shown) continue;
        const Rect r = *ui_rect(w, e, design);
        if (!(r.w > 0) || !(r.h > 0) || !ui_contains(w, e, design, p) || !ui_clip_contains(w, e, design, p)) continue;
        if (!best || box.layer >= bestLayer) {
            best = e;
            bestLayer = box.layer;
        }
    }
    return best;
}
}  // namespace

Entity ui_widget_at(const World& w, Vec2 design, Vec2 p, Entity ignore) {
    return widget_on(w, kNullEntity, design, p, ignore);
}

Entity ui_canvas_widget_at(const World& w, Entity canvas, Vec2 p, Entity ignore) {
    // Canvas widgets are laid out in the canvas's own pixels: the design size is not read.
    return canvas ? widget_on(w, canvas, {}, p, ignore) : kNullEntity;
}

// --------------------------------------------------------------------------------------------------------- actions --
static Json ui_default_actions() {
    return Json::parse(R"({
        "ui_up": ["Up", "GamepadDpadUp", "GamepadLeftStickUp"],
        "ui_down": ["Down", "GamepadDpadDown", "GamepadLeftStickDown"],
        "ui_left": ["Left", "GamepadDpadLeft", "GamepadLeftStickLeft"],
        "ui_right": ["Right", "GamepadDpadRight", "GamepadLeftStickRight"],
        "ui_next": ["Tab"],
        "ui_previous": ["Shift+Tab"],
        "ui_submit": ["Enter", "Space", "GamepadA"],
        "ui_cancel": ["Escape", "GamepadB"]})");
}

Json ui_with_default_actions(const Json& actions) {
    if (!actions.is_null() && !actions.is_object()) return actions;  // a malformed value: set_actions reports it
    Json out = actions.is_object() ? actions : Json::object();
    const Json defaults = ui_default_actions();
    for (auto it = defaults.begin(); it != defaults.end(); ++it)
        if (!out.contains(it.key())) out[it.key()] = it.value();
    return out;
}

// The accessibility label of an Interactable: `label`, else the text of the first Text among the entity and its active children.
static std::string interactable_label(const World& w, Entity e, const Interactable& ia) {
    if (!ia.label.empty()) return ia.label;
    std::vector<Entity> todo{e};
    for (std::size_t i = 0; i < todo.size(); ++i) {
        if (const Text* t = w.get<Text>(todo[i]); t && !t->text.empty() && w.info(todo[i]).active) return t->text;
        for (Entity c : w.children(todo[i]))
            if (w.info(c).active) todo.push_back(c);
    }
    return {};
}

Entity UiSystem::widget_at(const World& w, Vec2 design, Vec2 p, const VisualMeasure& measure, Entity ignore) const {
    if (const Entity e = ui_widget_at(w, design, p, ignore)) return e;
    if (const std::optional<Entity> onCanvas = canvas_widget_at(w, p, ignore)) return *onCanvas;
    const Entity modal = ui_modal_panel(w);
    Entity best;
    bool any = false;
    int bestLayer = 0;
    const std::optional<UiSurface> surface =
        surface_ ? surface_(p, nullptr) : std::nullopt;  // a page under p: its Interactables, not the main view's
    std::vector<ui_detail::Item> candidates =
        surface
            ? ui_detail::interactable_items(w, design, measure, modal, surface->project, &surface->point, surface->mask)
            : ui_detail::interactable_items(w, design, measure, modal, project_, &p, mask_at(&p));
    const bool blocked = !surface && !press_ && world_blocked(&p);
    for (const ui_detail::Item& it : candidates) {
        if (blocked && it.custom && it.world) continue;
        if (!it.inScope || !item_contains(it, surface && it.world ? surface->point : p)) continue;
        if (ignore) {
            bool under = false;
            for (Entity a = it.e; a && !under; a = w.parent(a)) under = a == ignore;
            if (under) continue;
        }
        if (!any || it.layer >= bestLayer) {
            best = it.e;
            bestLayer = it.layer;
            any = true;
        }
    }
    return best;
}

// ---------------------------------------------------------------------------------------------------------- update --
bool UiSystem::Repeat::tick(bool pressed, bool down, float dt) {
    if (!down && !pressed) {
        held = false;
        return false;
    }
    if (pressed ||
        !held) {  // a press edge (also when the key went up again before this frame), or a held key first seen
        held = down;
        time = 0.0f;
        next = kRepeatDelay;
        return true;
    }
    time += dt;
    if (time < next) return false;
    next += kRepeatInterval;
    return true;
}

float UiSystem::set_slider(World& w, Entity e, float value) {
    if (Interactable* ia = is_custom(w, e) ? w.get<Interactable>(e) : nullptr) {
        set_focus(w, e);
        const float v = snap_slider(*ia, value);
        if (v != ia->value) {
            ia->value = v;
            emit(w, "ui.change", e, to_json(ia->value));
        }
        return ia->value;
    }
    Slider& s = *w.get<Slider>(e);
    set_focus(w, e);
    const float v = snap_slider(s, value);
    if (v != s.value) {
        s.value = v;
        emit(w, "ui.change", e, to_json(s.value));
    }
    return s.value;
}

void UiSystem::release_platform_keyboard(const World* w) {
    if (!platformField_) return;
    TextInputRequest r;
    r.focused = false;
    if (w && w->alive(platformField_))
        if (const TextField* tf = w->get<TextField>(platformField_)) {
            r.text = tf->text;
            r.maxLength = tf->maxLength;
        }
    platformField_ = kNullEntity;
    if (textInput_) textInput_(r);
}

bool UiSystem::submit_text(World& w, const std::string& text) {
    TextField* tf = platformField_ && platformField_ == focus_ && w.alive(platformField_)
                        ? w.get<TextField>(platformField_)
                        : nullptr;
    if (!tf) return false;
    std::string clean;
    for (std::size_t i = 0; i < text.size();) {
        const char32_t c = utf8_next(text, i);
        if (c < 32 || c == 127) continue;
        if (tf->maxLength > 0 && utf8_length(clean) >= std::size_t(tf->maxLength)) break;
        utf8_append(clean, c);
    }
    if (clean != tf->text) {
        tf->text = clean;
        const std::int32_t n = std::int32_t(std::min<std::size_t>(utf8_length(clean), 1000000));
        field_store(platformField_, *tf, n, n);
        caretStart_ = clock_;
        emit(w, "ui.change", platformField_, Json(tf->text));
    }
    return true;
}

namespace {
// The UiSystem that holds the IME (fa/platform/ime.h is one global state: two UiSystems, the editor's and a play session's, would
// step on each other). Only the game thread touches it.
const UiSystem* g_imeHolder = nullptr;
// How many UiSystem::update calls the process made, and how many a holder may miss while another UiSystem updates before it is
// taken to have stopped (a UI that was left with a focused field while its owner is not running: the editor's own panels during
// Play). A count, not a time: the result does not depend on the machine's speed.
std::uint64_t g_imeUpdates = 0;
constexpr std::uint64_t kImeStaleUpdates = 30;
}  // namespace

bool UiSystem::holds_ime() const { return g_imeHolder == this; }

UiSystem::~UiSystem() { release_ime(); }

void UiSystem::release_ime(bool cancel) {
    if (!holds_ime()) return;
    g_imeHolder = nullptr;
    if (cancel) ime_cancel();
    ime_set_enabled(false);
}

void UiSystem::reset() {
    canvasStates_.clear();
    canvasInput_.clear();
    mouseCanvas_ = kNullEntity;
    kbFocus_ = kbPressed_ = submitKey_ = kNullEntity;
    kbHolds_.clear();
    motion_.clear();
    warnedCounterEasing_.clear();
    release_platform_keyboard(nullptr);
    askedField_ = kNullEntity;
    focus_ = hover_ = press_ = prevHover_ = hoverFocused_ = kNullEntity;
    release_ime();
    imeField_ = kNullEntity;
    warnedKnobs_.clear();
    focusCleared_ = false;
    pointerOn_ = pointerDown_ = pointerPrevDown_ = pointerOverUi_ = wheelConsumed_ = false;
    scrollToFocus_ = false;
    for (Repeat& r : nav_) r = Repeat{};
    backspace_ = delete_ = Repeat{};
    fieldMemo_ = FieldMemo{};
    clickField_ = kNullEntity;
    clickCount_ = 0;
    imeCaretValid_ = false;
    autoSizes_.clear();
    warnedFit_.clear();
    warnedClip_.clear();
    scriptTooltips_.clear();
    worldTooltip_ = false;
    tooltipRest_ = 0.0f;
    tooltipShown_ = tooltipManual_ = false;
    tooltipTarget_ = 0;
    tooltipManualContent_ = nullptr;
    tooltipWarned_.clear();
    drag_ = DragState{};
    viewDrag_ = kNullEntity;
    chartHover_ = kNullEntity;
    chartHoverSeries_ = chartHoverIndex_ = -1;
    dragCand_ = dragImage_ = kNullEntity;
    dropRules_.clear();
    worldDrop_ = UiDropMode::Accept;
}

void UiSystem::update_chart_hover(World& w, Vec2 design, Vec2 mouse) {
    Entity chart;
    std::optional<ChartSample> sample;
    const Entity top = ui_widget_at(w, design, mouse, dragImage_);
    if (top && w.has<Chart>(top)) {
        const Chart& c = *w.get<Chart>(top);
        const float k = ui_scale_clamped(w.ui_scale());  // the chart is laid out in UI units, the pointer is in pixels
        const Vec2 local = ui_local_point(w, top, design, mouse);  // a turned chart: the pointer in its own frame
        sample = chart_sample_at(c, chart_series(c), *ui_layout_rect(w, top, design), local / k);
        if (sample) chart = top;
    }
    const std::int32_t series = sample ? sample->series : -1, index = sample ? sample->index : -1;
    if (chart == chartHover_ && series == chartHoverSeries_ && index == chartHoverIndex_) return;
    // Tell the chart the pointer left (or moved to another sample), then the new one.
    if (chartHover_ && w.alive(chartHover_))
        if (Chart* old = w.get<Chart>(chartHover_)) {
            old->hoverIndex = old->hoverSeries = -1;
            if (chart != chartHover_) {
                w.events().game.push_back(GameEvent{
                    "ui.chartHover", Json::object({{"id", w.id_of(chartHover_)}, {"index", -1}, {"series", -1}}),
                    chartHover_});
            }
        }
    chartHover_ = chart;
    chartHoverSeries_ = series;
    chartHoverIndex_ = index;
    if (chart) {
        Chart& c = *w.get<Chart>(chart);
        c.hoverIndex = index;
        c.hoverSeries = series;
        w.events().game.push_back(GameEvent{"ui.chartHover",
                                            Json::object({{"id", w.id_of(chart)},
                                                          {"index", index},
                                                          {"series", series},
                                                          {"value", to_json(float(sample->value))}}),
                                            chart});
    }
}

bool UiSystem::set_focus(World& w, Entity e) {
    if (!e) focusCleared_ = true;
    if (e && !is_focusable(w, e)) return false;
    if (e) focusCleared_ = false;
    if (e == focus_) return true;
    drop_focus(w);
    focus_ = e;
    caretStart_ = clock_;
    if (e) {
        field_focus(w, e);
        set_focused_flag(w, e, true);
        scrollToFocus_ = true;
        emit(w, "ui.focus", e);
    }
    return true;
}

// The focused widget lets go of the focus: its flag goes down and an Interactable sends ui.blur.
void UiSystem::drop_focus(World& w) {
    if (!focus_) return;
    if (w.alive(focus_)) {
        set_focused_flag(w, focus_, false);
        if (is_custom(w, focus_)) emit(w, "ui.blur", focus_);
    }
    focus_ = kNullEntity;
}

void UiSystem::sync_touch_controls(World& w, Input& in, Vec2 design) { touch_controls(w, in, design); }

void UiSystem::update(World& w, Input& in, Vec2 design, float dt, const VisualMeasure& measure) {
    imeUpdate_ = ++g_imeUpdates;
    layout(w, design, measure);
    const std::size_t eventsBefore = w.events().game.size();  // the virtual keyboard reads this update's own
    touch_controls(w, in, design);
    clock_ += dt;
    const Entity modal = ui_modal_panel(w);
    // The pointer: the virtual one (set_pointer) when there is one, else the mouse.
    const Vec2 mouse = pointerOn_ ? pointerPos_ : in.mouse_position();
    const bool ptrDown = pointerOn_ ? pointerDown_ : in.mouse_down(MouseButton::Left);
    const bool ptrPressed = pointerOn_ ? pointerDown_ && !pointerPrevDown_ : in.mouse_pressed(MouseButton::Left);
    const bool ptrReleased = pointerOn_ ? !pointerDown_ && pointerPrevDown_ : in.mouse_released(MouseButton::Left);
    pointerPrevDown_ = pointerOn_ && pointerDown_;
    std::vector<Item> items = controls(w, design, modal);  // creation order
    for (Item& it : ui_detail::interactable_items(w, design, measure, modal, project_, &mouse, mask_at(&mouse)))
        items.push_back(std::move(it));
    // Widgets drawn on a WorldCanvas: their rectangles are in its pixels, and their own modal Panel scopes them.
    if (w.any<WorldCanvas>())
        for (Item& it : items) {
            it.canvas = it.world ? kNullEntity : canvas_of(w, it.e);
            if (!it.canvas) continue;
            const Entity canvasModal = modal ? modal : ui_detail::canvas_modal(w, it.canvas);
            if (canvasModal && !within(w, it.e, canvasModal) && !ui_detail::keyboard_in_modal(w, it.e, canvasModal))
                it.inScope = it.interactable = false;
        }
    if (!press_ &&
        world_blocked(&mouse))  // over a bar of the low-resolution picture: the world takes no new hover or press
        for (Item& it : items)
            if (it.custom && it.world) it.interactable = false;
    std::vector<Item> ordered = items;  // reading order: top, then left
    reading_order(ordered);
    // A page under the pointer (a render target shown on a mesh): its world-space Interactables are seen through the page's camera and
    // the pointer is where it lands on the page, so they replace the ones seen through the main camera.
    for (Item& it : items) it.at = mouse;
    std::optional<UiSurface> surface;
    if (surface_ && (!press_ || pressSurface_.mesh))  // a press that began off the pages stays in the main view
        surface = surface_(mouse, press_ ? &pressSurface_ : nullptr);
    if (surface) {
        std::erase_if(items, [](const Item& it) { return it.custom && it.world; });
        for (Item& it : ui_detail::interactable_items(w, design, measure, modal, surface->project, &surface->point,
                                                      surface->mask)) {
            if (!it.world) continue;
            it.surface = true;
            it.at = surface->point;
            items.push_back(std::move(it));
        }
    }
    auto find = [&](Entity e) -> const Item* {
        for (const Item& it : items)
            if (it.e == e) return &it;
        return nullptr;
    };

    // ---- focus rules: a focused widget that cannot be focused any more loses it; then autoFocus applies
    if (focus_) {
        const Item* it = find(focus_);
        if (!it || !it->interactable) drop_focus(w);
    }
    if (press_) {
        const Item* it = find(press_);
        if (!it || !it->interactable) press_ = kNullEntity;
    }
    if (!press_) pressSurface_ = {};
    // set_focus(null) holds until the player navigates: the arrows' first press then lets autoFocus work again (and is
    // spent on that, it does not also move the new focus).
    bool navWoke = false;
    if (focusCleared_) {
        for (const char* a : kDirAction) navWoke = navWoke || in.action_pressed(a);
        if (navWoke) focusCleared_ = false;
    }
    if (!focus_ && !focusCleared_) {
        for (const Item& it : ordered) {
            // A panel in the world never takes the focus by itself: the arrows would move in it while the game plays.
            if (!it.interactable || it.canvas || !wants_auto_focus(w, it.e))
                continue;  // out of scope: not interactable
            set_focus(w, it.e);
            break;
        }
        // The panel's autoFocus widget is greyed out: the first interactable widget takes the focus instead.
        if (!focus_) {
            bool anyAuto = modal != kNullEntity;  // a modal keeps the focus inside whatever its widgets are
            for (const Item& it : ordered) anyAuto = anyAuto || (it.inScope && !it.canvas && wants_auto_focus(w, it.e));
            if (anyAuto)
                for (const Item& it : ordered)
                    if (it.interactable && !it.canvas) {
                        set_focus(w, it.e);
                        break;
                    }
        }
    }

    // ---- keys and pad
    for (int d = 0; d < 4; ++d) {
        if (!nav_[std::size_t(d)].tick(in.action_pressed(kDirAction[d]), in.action_down(kDirAction[d]), dt) ||
            !focus_ || navWoke)
            continue;
        const UiKind kind = ui_kind(w, focus_);
        if (d >= Left && kind == UiKind::TextField) {  // the caret moves (a held key repeats); Up / Down move the focus
            field_arrow(w, focus_, *w.get<TextField>(focus_), in, d == Left);
            continue;
        }
        if (Interactable* ia = kind == UiKind::None ? w.get<Interactable>(focus_) : nullptr;
            ia && ia->kind == InteractableKind::Slider) {
            // A custom slider: the keys along its axis change the value (right / up raise it), the others move the focus.
            const bool along = ia->axis == InteractableAxis::X ? d >= Left : d < Left;
            if (along) {
                const float inc = slider_increment(ia->step, ia->min, ia->max);
                const float v = snap_slider(*ia, ia->value + ((d == Right || d == Up) ? inc : -inc));
                if (v != ia->value) {
                    ia->value = v;
                    emit(w, "ui.change", focus_, to_json(ia->value));
                }
                continue;
            }
        }
        if (d >= Left && kind == UiKind::Slider) {
            Slider& s = *w.get<Slider>(focus_);
            const float inc = s.step > 0.0f ? s.step : (s.max - s.min) / 20.0f;
            // On a mirrored slider the knob runs right to left: the right arrow lowers the value.
            const float v = snap_slider(s, s.value + ((d == Right) != ui_mirrored(w, focus_) ? inc : -inc));
            if (v != s.value) {
                s.value = v;
                emit(w, "ui.change", focus_, to_json(s.value));
            }
            continue;
        }
        const Item* cur = find(focus_);
        const Vec2 dir = d == Up ? Vec2{0, -1} : d == Down ? Vec2{0, 1} : d == Left ? Vec2{-1, 0} : Vec2{1, 0};
        // Widgets in the beam (overlapping the focused one across the direction: the next tab along a row, the row
        // under a tab) win, nearest first. Otherwise the nearest in that half of the screen, sideways distance doubled.
        const Rect& r = cur->rect;
        const Item* best = nullptr;
        std::array<float, 3> bestKey{};
        for (const Item& it : ordered) {
            if (it.e == focus_ || !it.interactable || it.canvas != cur->canvas) continue;
            const Vec2 delta = it.rect.center() - r.center();
            const float along = dot(delta, dir);
            if (along <= 1e-3f) continue;  // not in that half-plane of the current centre
            const float across = std::fabs(dot(delta, perp(dir)));
            const Rect& o = it.rect;
            const bool inBeam = d >= Left ? o.y < r.y + r.h && r.y < o.y + o.h : o.x < r.x + r.w && r.x < o.x + o.w;
            const std::array<float, 3> key =
                inBeam ? std::array<float, 3>{0, along, across} : std::array<float, 3>{1, along + 2.0f * across, 0};
            if (!best || key < bestKey) {
                best = &it;
                bestKey = key;
            }
        }
        if (best) set_focus(w, best->e);
    }

    // ---- Tab / Shift+Tab: the next / previous widget in reading order, wrapping around (only from a focused widget)
    for (const int step : {1, -1}) {
        if (!focus_ || navWoke || !in.action_pressed(step > 0 ? "ui_next" : "ui_previous")) continue;
        std::vector<const Item*> order;
        std::size_t at = 0;
        const Item* from = find(focus_);
        for (const Item& it : ordered) {
            if (from && it.canvas != from->canvas) continue;  // Tab stays on the screen, or on its canvas
            if (it.e == focus_) at = order.size();
            if (it.interactable || it.e == focus_) order.push_back(&it);
        }
        for (std::size_t n = 1; n < order.size(); ++n) {
            const Item* cand = order[(at + (step > 0 ? n : order.size() - n)) % order.size()];
            if (cand->interactable && set_focus(w, cand->e)) break;
        }
    }

    if (in.action_pressed("ui_submit") && focus_) {
        const UiKind kind = ui_kind(w, focus_);
        if (kind == UiKind::Button && keyboard_keeps_focus(w, focus_)) {
            submitKey_ = focus_;  // held, it shows accents or repeats like under a pointer
            in.consume_action("ui_submit");
        } else if (kind == UiKind::Button) {
            emit(w, "ui.click", focus_);
            in.consume_action("ui_submit");  // handled: a script that reads the same key later does not act on it too
        } else if (kind == UiKind::Toggle) {
            Toggle& t = *w.get<Toggle>(focus_);
            t.value = !t.value;
            emit(w, "ui.change", focus_, Json(t.value));
            in.consume_action("ui_submit");
        } else if (Interactable* ia = kind == UiKind::None ? w.get<Interactable>(focus_) : nullptr) {
            if (ia->kind == InteractableKind::Button) {
                emit(w, "ui.click", focus_);
                in.consume_action("ui_submit");
            } else if (ia->kind == InteractableKind::Toggle) {
                ia->on = !ia->on;
                emit(w, "ui.change", focus_, Json(ia->on));
                in.consume_action("ui_submit");
            }
        }
    }
    if (submitKey_ && (submitKey_ != focus_ || !in.action_down("ui_submit"))) {
        if (submitKey_ == focus_) emit(w, "ui.click", focus_);  // moved away while held: nothing is typed
        submitKey_ = kNullEntity;
    }
    const bool navCancel = in.action_pressed("ui_cancel");
    if (navCancel && !drag_.active) emit(w, "ui.cancel", focus_);   // while dragging, cancel ends the drag instead
    if (navCancel && drag_.active) in.consume_action("ui_cancel");  // the drag took it

    if (focus_) {
        if (TextField* tf = w.get<TextField>(focus_)) {
            field_keys(w, focus_, *tf, in, dt);
            if (in.key_pressed(Key::Enter)) emit(w, "ui.submit", focus_, Json(tf->text));
        }
    }

    // ---- pointer: hovered = the top-most (highest layer, then latest) visible interactable widget under the mouse
    const Entity uiUnder = ui_widget_at(w, design, mouse, dragImage_);
    pointerOverUi_ = modal || uiUnder != kNullEntity;
    wheelConsumed_ = false;
    // The mouse on a panel in the world: it goes before what the camera sees behind it, after the screen's widgets.
    std::optional<UiCanvasPointer> canvasMouse;
    bool overScreenItem = pointerOverUi_;
    for (const Item& it : items)
        overScreenItem = overScreenItem || (!it.world && !it.canvas && it.interactable && item_contains(it, it.at));
    canvasMouse = mouse_canvas_pointer(w, mouse, overScreenItem, ptrDown);
    if (canvasMouse && canvasMouse->canvas) {
        canvasMouse->scroll = in.mouse_wheel();
        pointerOverUi_ = true;
    }
    update_chart_hover(w, design, mouse);
    hover_ = kNullEntity;
    // Two tiers: what is drawn on the screen (built-in widgets and screen-space Interactables), then, when the pointer is over no
    // screen widget, the Interactables in the world (seen through the camera).
    for (const bool worldTier : {false, true}) {
        if (worldTier && (hover_ || uiUnder || mouseCanvas_)) break;
        int hoverLayer = 0;
        for (std::size_t i = 0; i < items.size(); ++i) {  // creation order, so on equal layers the later entity wins
            const Item& it = items[i];
            if (it.world != worldTier || it.canvas || !it.interactable || !item_contains(it, it.at)) continue;
            if (!it.surface && !ui_clip_contains(w, it.e, design, mouse)) continue;
            if (dragImage_) {  // the drag image is not a target
                bool onImage = false;
                for (Entity a = it.e; a && !onImage; a = w.parent(a)) onImage = a == dragImage_;
                if (onImage) continue;
            }
            if (!hover_ || it.layer >= hoverLayer) {
                hover_ = it.e;
                hoverLayer = it.layer;
            }
        }
    }
    if (hover_ && is_custom(w, hover_)) pointerOverUi_ = true;
    // ui.hover / ui.blur-free pointer edges of the Interactables, and focusOnHover.
    if (hover_ != prevHover_) {
        if (prevHover_ && w.alive(prevHover_) && is_custom(w, prevHover_)) emit(w, "ui.hover", prevHover_, Json(false));
        if (hover_ && is_custom(w, hover_)) {
            emit(w, "ui.hover", hover_, Json(true));
        }
        prevHover_ = hover_;
        hoverFocused_ =
            kNullEntity;  // a new hover is an entry, whether the pointer moved or the widget appeared under it
    }
    // focusOnHover: once per entry. Not done yet = the entry did not get to focus (the widget could not take the focus yet,
    // or focusOnHover was switched on while the pointer already rested on it), so it is tried again until it does.
    if (hover_ && hoverFocused_ != hover_ && is_custom(w, hover_) && w.get<Interactable>(hover_)->focusOnHover &&
        set_focus(w, hover_))
        hoverFocused_ = hover_;

    if (ptrPressed && hover_) {
        press_ = hover_;
        const Item* hit = find(hover_);
        pressSurface_ = hit && hit->surface && surface ? surface->pin : UiSurfacePin{};
        if (!keyboard_keeps_focus(w, hover_)) set_focus(w, hover_);  // a key types where the focus is
        if (is_custom(w, hover_)) emit(w, "ui.press", hover_);
    }
    // A press on a TextField puts the caret there (a double click selects a word, a triple click all), a drag selects.
    if (focus_ && press_ == focus_ && (ptrPressed || ptrDown))
        if (TextField* tf = w.get<TextField>(focus_))
            field_pointer(w, focus_, *tf, in, design, mouse, ptrPressed, ptrDown, measure);
    update_drag(w, design, mouse, ptrDown, ptrPressed, ptrReleased, measure, navCancel);
    if (press_) {
        if (Interactable* ia = is_custom(w, press_) ? w.get<Interactable>(press_) : nullptr;
            ia && ia->kind == InteractableKind::Slider) {
            if (const Item* it = find(press_)) {
                const float t = ui_detail::track_fraction(*it, it->at);
                const float v = snap_slider(*ia, ia->min + t * (std::max(ia->min, ia->max) - ia->min));
                if (v != ia->value) {
                    ia->value = v;
                    emit(w, "ui.change", press_, to_json(ia->value));
                }
            }
        }
        if (Slider* s = w.get<Slider>(press_)) {
            const Item* it = find(press_);
            const float v = slider_value_at(w, *it, *s, mouse, design);
            if (v != s->value) {
                s->value = v;
                emit(w, "ui.change", press_, to_json(s->value));
            }
        }
        if (ptrReleased || !ptrDown) {
            if (Interactable* ia = is_custom(w, press_) ? w.get<Interactable>(press_) : nullptr) {
                emit(w, "ui.release", press_, Json(hover_ == press_));
                if (hover_ == press_) {
                    if (ia->kind == InteractableKind::Button) {
                        emit(w, "ui.click", press_);
                    } else if (ia->kind == InteractableKind::Toggle) {
                        ia->on = !ia->on;
                        emit(w, "ui.change", press_, Json(ia->on));
                    }
                }
            } else if (hover_ == press_) {
                if (ui_kind(w, press_) == UiKind::Button) {
                    emit(w, "ui.click", press_);
                } else if (Toggle* t = w.get<Toggle>(press_)) {
                    t->value = !t->value;
                    emit(w, "ui.change", press_, Json(t->value));
                }
            }
            press_ = kNullEntity;
            pressSurface_ = {};
        } else if (surface && pressSurface_.mesh) {
            pressSurface_ = surface->pin;  // the drag follows the triangle the pointer is on now
        }
    }

    // ---- the pointers on panels in the world (canvas.cpp), then the wheel
    update_canvas_pointers(w, in, design, measure, items, canvasMouse);

    // ---- wheel: scrolls the innermost ScrollList under the pointer
    update_view_pointer(w, in, design, mouse, ptrDown, ptrPressed,
                        ptrReleased);  // before the lists: a view under the pointer takes the wheel
    if (in.mouse_wheel() != 0.0f) {
        ScrollList* target = nullptr;
        Entity targetEntity;
        int targetDepth = -1;
        w.each<ScrollList>([&](Entity e, ScrollList& s) {
            if (!w.active_in_hierarchy(e) || canvas_of(w, e) || !ui_contains(w, e, design, mouse)) return;
            if (modal && !within(w, e, modal)) return;
            if (!ui_clip_contains(w, e, design, mouse)) return;
            const int depth = depth_of(w, e);
            if (depth >= targetDepth) {
                target = &s;
                targetEntity = e;
                targetDepth = depth;
            }
        });
        if (target) {
            const bool scrolls = ui_detail::scrollable(w, targetEntity, design, measure);  // before the scroll moves
            target->scroll -= in.mouse_wheel() * target->scrollSpeed;  // wheel up (positive) scrolls towards the top
            // A list with more to show keeps the wheel for itself, also at the end of its range (the map must not zoom there).
            if (scrolls) {
                wheelConsumed_ = true;
                in.consume_mouse_wheel();
            }
        }
    }

    const Panel* modalPanel = modal ? w.get<Panel>(modal) : nullptr;
    if (modal && in.mouse_wheel() != 0.0f && !wheelConsumed_ &&
        !(modalPanel && modalPanel->wheelPassThrough)) {  // the wheel stays in the modal: the game below must not zoom
        wheelConsumed_ = true;
        in.consume_mouse_wheel();
    }

    // ---- tooltips: the rest timer, what shows and where (tooltip.cpp)
    lastPointer_ = mouse;
    update_tooltip(w, in, design, dt, measure, mouse, ptrDown);

    // ---- an IME composition belongs to the TextField that had the focus when it began: when the focus moves to another field
    // or leaves, it is cancelled (here, before the flags below hand it to the new field), and the backend is told to drop it.
    {
        const Entity field = focus_ && w.get<TextField>(focus_) ? focus_ : kNullEntity;
        if (field != imeField_) {
            if (in.composing()) field_commit_composition(w, imeField_, in);  // typed into the field it began in
            if (imeField_ && holds_ime()) ime_cancel();
            imeField_ = field;
        }
    }

    // ---- runtime flags the renderer and scripts read
    imeCaretValid_ = false;
    for (const Item& it : items) {
        if (it.custom) {
            Interactable* ia = w.get<Interactable>(it.e);
            ia->focused = it.e == focus_;
            ia->hovered = it.e == hover_ || canvas_hovered(it.e);
            ia->pressed = it.e == press_ || canvas_held(it.e);
            continue;
        }
        UiControl* c = control_of(w, it.e);
        c->focused = it.e == focus_;
        c->hovered = it.e == hover_ || canvas_hovered(it.e);
        c->pressed = it.e == press_ || it.e == submitKey_ || canvas_held(it.e);
        if (TextField* tf = w.get<TextField>(it.e)) {
            tf->caret = it.e == focus_ && std::fmod(clock_ - caretStart_, 1.0f) < 0.5f;
            tf->clamp_indices();
            if (it.e != focus_ && tf->text.empty())
                tf->scrollX = 0.0f;   // a script emptied it: nothing to be scrolled past
            tf->composition.clear();  // the IME's pre-edit string belongs to the focused field only
            tf->compositionCaret = tf->compositionSelection = 0;
            if (it.e == focus_ && in.composing())
                for (const char32_t ch : in.composition_text()) utf8_append(tf->composition, ch);
            if (it.e == focus_) field_frame(w, it.e, *tf, in, design, measure);
        }
    }
    // An Interactable that is not among the items this frame (inactive, or hidden from the camera at the pointer by
    // Camera.showTags / hideTags) is not hovered, pressed or focused any more: its flags would stay as the last frame left them.
    if (w.any<Interactable>())
        w.each<Interactable>([&](Entity e, Interactable& ia) {
            ia.focused = e == focus_;
            ia.hovered = e == hover_ || canvas_hovered(e);
            ia.pressed = e == press_ || canvas_held(e);
        });
    sync_interactables(w, design, measure);
    update_motion(w, dt);
    update_meters(w, dt);
    update_counters(w, dt);

    // ---- the platform's own keyboard (a native plugin): offered a TextField that a gamepad player focused, and told when
    // the player leaves it. It stays up while the field keeps the focus whatever the last input is: the Steam Deck's
    // floating keyboard types into the window as key presses, which makes the keyboard the last device.
    if (platformField_ && (focus_ != platformField_ || !w.alive(platformField_))) release_platform_keyboard(&w);
    if (textInput_) {
        const TextField* tf = focus_ ? w.get<TextField>(focus_) : nullptr;
        const bool padOnField = tf && in.last_device() == InputDevice::Gamepad && !keyboard_serves(w, focus_);
        // A on the field after the player closed the keyboard.
        const bool again = padOnField && in.action_pressed("ui_submit");
        if (!padOnField && !platformField_) askedField_ = kNullEntity;
        if (padOnField && (focus_ != askedField_ || again)) {
            askedField_ = focus_;
            TextInputRequest r;
            r.rect = *ui_rect(w, focus_, design);
            r.text = tf->text;
            r.maxLength = tf->maxLength;
            r.password = tf->password;
            if (textInput_(r))
                platformField_ = focus_;
            else if (platformField_ == focus_)
                platformField_ = kNullEntity;
        }
    }
    in.set_platform_keyboard(platformField_ != kNullEntity);
    // Text input mode: a focused TextField takes the typed keys, so game actions bound to letters read as up meanwhile.
    in.set_ui_text_input(focus_ && w.get<TextField>(focus_));

    // ---- the IME (candidate window, composition): on while a TextField has the focus, and told where its caret is (the
    // caret's bar, inside the composition while the player composes).
    const TextField* imeTf = focus_ ? w.get<TextField>(focus_) : nullptr;
    const bool imeWanted = imeTf && !imeTf->password;  // a password is never composed: the input method stays off
    if (!imeWanted) {
        release_ime(false);  // the focus move above cancelled what was composing
    } else if (!holds_ime()) {
        // Another UiSystem that holds it keeps it until its field lets go, unless it has stopped updating (a UI left with a
        // focused field while its owner does not run): then what it was composing is dropped and this one takes over.
        const bool stale = g_imeHolder && g_imeUpdates - g_imeHolder->imeUpdate_ > kImeStaleUpdates;
        if (!g_imeHolder || stale) {
            if (stale) ime_cancel();
            g_imeHolder = this;
            ime_set_enabled(true);
        }
    }
    if (holds_ime() && imeCaretValid_) {
        const Rect& c = imeCaret_;
        const Vec2 a = designToWindow_ ? designToWindow_({c.x, c.y}) : Vec2{c.x, c.y};
        const Vec2 b = designToWindow_ ? designToWindow_({c.x + c.w, c.y + c.h}) : Vec2{c.x + c.w, c.y + c.h};
        ime_set_caret_rect({a.x, a.y, b.x - a.x, b.y - a.y});
    }

    // ---- the phone's keyboard follows a TextField's focus: up when one gets it, down when it goes. Only the changes
    // count, so a script's input.showKeyboard() in between still works. A pad player gets the game's on-screen keyboard
    // instead (docs/MENUS.md), not the phone's.
    // The phone's (or the headset's) own keyboard stays down where the engine's one, or the scene's, serves the field.
    const bool wantKeyboard =
        focus_ && w.get<TextField>(focus_) && in.last_device() != InputDevice::Gamepad && !keyboard_serves(w, focus_);
    if (wantKeyboard != keyboardRaised_) {
        keyboardRaised_ = wantKeyboard;
        in.set_keyboard_shown(wantKeyboard);
    }
    keyboard_step(w, in, dt, eventsBefore);
}

// ----------------------------------------------------------------------------------------------------------- state --
Json UiSystem::state(const World& w, Vec2 design, const VisualMeasure& measure, Entity within) const {
    const auto in_scope = [&](Entity e) { return !within || e == within || w.is_ancestor(within, e); };
    std::vector<Item> items;
    for (Entity e : w.entities()) {
        const UiKind k = ui_kind(w, e);
        if (k == UiKind::None || !w.active_in_hierarchy(e) || !in_scope(e)) continue;
        const UiControl* c = control_of(w, e);
        items.push_back(ui_detail::widget_item(w, e, k, design, 0, c && c->interactable, true));
    }
    for (Item& it : ui_detail::interactable_items(w, design, measure, kNullEntity, project_, &lastPointer_,
                                                  mask_at(&lastPointer_))) {
        if (!in_scope(it.e)) continue;
        it.interactable = w.get<Interactable>(it.e)->enabled;
        items.push_back(std::move(it));
    }
    reading_order(items);
    Json list = Json::array();
    for (const Item& it : items) {
        const std::optional<Rect> clip = ui_clip_rect(w, it.e, design);
        const bool visible = !clip || (clip->w > 0 && clip->h > 0 && clip->overlaps(it.rect));
        Json j = Json::object({{"id", w.id_of(it.e)},
                               {"kind", it.custom ? "Interactable" : ui_kind_name(it.kind)},
                               {"rect", to_json(it.rect)},
                               {"focused", it.e == focus_},
                               {"hovered", it.e == hover_},
                               {"pressed", it.e == press_},
                               {"interactable", it.interactable},
                               {"visible", visible}});
        if (it.custom) {
            const Interactable& ia = *w.get<Interactable>(it.e);
            static const char* const kinds[] = {"button", "toggle", "slider"};
            j["interactableKind"] = kinds[int(ia.kind)];
            j["state"] =
                std::array<const char*, 5>{"normal", "hover", "pressed", "focused", "disabled"}[std::size_t(ia.state)];
            j["world"] = it.world;
            if (ia.kind == InteractableKind::Toggle) j["value"] = ia.on;
            if (ia.kind == InteractableKind::Slider) j["value"] = to_json(ia.value);
            const std::string label = interactable_label(w, it.e, ia);
            if (!label.empty()) j["text"] = label;
        } else if (const Toggle* t = w.get<Toggle>(it.e)) {
            j["value"] = t->value;
            j["text"] = t->label;
        } else if (const Slider* s = w.get<Slider>(it.e)) {
            j["value"] = to_json(s->value);
            if (!s->label.empty()) j["text"] = s->label;
        } else if (const Button* b = w.get<Button>(it.e)) {
            j["text"] = b->text;
        } else if (const TextField* f = w.get<TextField>(it.e)) {
            j["text"] = f->text;
        } else if (const TouchStick* ts = w.get<TouchStick>(it.e)) {
            j["value"] = to_json(ts->value);
            j["pressed"] = ts->pressed;
            j["visible"] = visible && ts->shown;
        } else if (const TouchButton* tb = w.get<TouchButton>(it.e)) {
            j["pressed"] = tb->pressed;  // a finger holds it (the pointer never presses a touch control)
            j["visible"] = visible && tb->shown;
            if (!tb->text.empty()) j["text"] = tb->text;
        }
        if (ui_text_overflowed(w, it.e, design, measure)) j["overflowed"] = true;
        list.push_back(std::move(j));
    }
    // Screen-space Text is no widget, but a test checks where the HUD text is (and that it fits).
    std::vector<std::pair<Rect, Entity>> texts;
    for (Entity e : w.entities()) {
        const Text* t = w.get<Text>(e);
        if (!t || t->space != RenderSpace::Screen || !w.active_in_hierarchy(e) || !in_scope(e)) continue;
        // An empty Text draws nothing and has no rectangle on purpose; one with text and a size always has one.
        if (const std::optional<Rect> r = ui_screen_rect(w, e, design, measure)) texts.push_back({*r, e});
    }
    std::stable_sort(texts.begin(), texts.end(), [](const auto& a, const auto& b) {
        return a.first.y != b.first.y ? a.first.y < b.first.y : a.first.x < b.first.x;
    });
    for (const auto& [rect, e] : texts) {
        const std::optional<Rect> clip =
            ui_clip_rect(w, e, design);  // a ScrollList clips its Text children like its widgets
        const bool visible = !clip || (clip->w > 0 && clip->h > 0 && clip->overlaps(rect));
        Json j = Json::object({{"id", w.id_of(e)},
                               {"kind", "Text"},
                               {"rect", to_json(rect)},
                               {"text", w.get<Text>(e)->text},
                               {"focused", false},
                               {"hovered", false},
                               {"pressed", false},
                               {"interactable", false},
                               {"visible", visible}});
        if (ui_text_overflowed(w, e, design, measure)) j["overflowed"] = true;
        list.push_back(std::move(j));
    }
    Json out = Json::object({{"focused", focus_ && w.alive(focus_) ? Json(w.id_of(focus_)) : Json(nullptr)},
                             {"hovered", hover_ && w.alive(hover_) ? Json(w.id_of(hover_)) : Json(nullptr)},
                             {"uiScale", ui_scale_clamped(w.ui_scale())},
                             {"tooltip", ui_tooltip_json(w.ui_tooltip(), ui_scale_clamped(w.ui_scale()))},
                             {"widgets", std::move(list)},
                             {"complete", true}});  // every visible widget is listed; kept for a future cap
    return out;
}

}  // namespace fa
