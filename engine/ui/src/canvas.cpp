// The pointers of the UI in the world (docs/UI_WORLD.md): a mouse, controller rays and finger tips on WorldCanvas
// widgets. Each pointer hovers, presses, drags and scrolls on its own, so two hands can work at once.
#include <algorithm>
#include <cmath>

#include "fa/scene/world_canvas.h"
#include "fa/ui/ui.h"
#include "ui_internal.h"

namespace fa {

using ui_detail::Item;
using ui_detail::slider_value_at;
using ui_detail::snap_slider;

namespace {

constexpr float kScrollSlop = 12.0f;  // canvas pixels a press travels before it drags the list instead
constexpr float kInFront = 0.02f;     // metres something solid may stand in front of a canvas without hiding it
constexpr float kPokeHover = 0.05f;   // metres in front of a canvas where a finger tip hovers instead of the ray
constexpr float kPokeArm = 0.15f;     // ...and where it counts as having come from the front
constexpr float kPokeBehind = 0.1f;   // metres past the surface where a finger tip is no longer on it

// The canvas a ray points at; with `held`, only that one (a press stays on the canvas it went down on).
struct Pick {
    Entity canvas;
    Vec2 px{};
};
Pick pick_canvas(const World& w, const UiCanvasRay& ray, Entity held) {
    Pick best;
    if (held) {
        if (w.alive(held))
            if (const std::optional<CanvasHit> hit = canvas_raycast(w, held, ray.origin, ray.direction, 1.0e9f))
                best = {held, hit->px};
        return best;
    }
    bool bestOnTop = false;
    float bestDistance = 0.0f;
    for (Entity e : w.entities()) {
        const WorldCanvas* c = w.get<WorldCanvas>(e);
        if (!c || !c->interactable || !w.active_in_hierarchy(e)) continue;
        const std::optional<CanvasHit> hit = canvas_raycast(w, e, ray.origin, ray.direction, 1.0e9f);
        // Only the front is pointed at: a doubleSided canvas seen from behind is a picture.
        if (!hit || !hit->front || (!c->onTop && hit->distance > ray.blockedAt + kInFront)) continue;
        // What is drawn over the scene takes the pointer before what stands in it.
        if (best.canvas && (bestOnTop != c->onTop ? bestOnTop : bestDistance <= hit->distance)) continue;
        best = {e, hit->px};
        bestOnTop = c->onTop;
        bestDistance = hit->distance;
    }
    return best;
}

void emit_pointer(World& w, const char* name, Entity source, const std::string& pointer, Json value = nullptr) {
    Json data = Json::object({{"id", w.id_of(source)}, {"pointer", pointer}});
    if (!value.is_null()) data["value"] = std::move(value);
    w.events().game.push_back(GameEvent{name, std::move(data), source});
}

bool under(const World& w, Entity e, Entity scope) {
    for (Entity a = e; a; a = w.parent(a))
        if (a == scope) return true;
    return false;
}

// The innermost ScrollList of a canvas under a point of it.
Entity scroll_list_at(const World& w, Entity canvas, Vec2 design, Vec2 p) {
    Entity found;
    int foundDepth = -1;
    if (!w.any<ScrollList>()) return found;
    const Entity modal = ui_detail::canvas_modal(w, canvas);
    for (Entity e : w.entities()) {
        if (!w.has<ScrollList>(e) || !w.active_in_hierarchy(e) || canvas_of(w, e) != canvas) continue;
        if (modal && !under(w, e, modal)) continue;
        if (!ui_contains(w, e, design, p) || !ui_clip_contains(w, e, design, p)) continue;
        const int depth = ui_detail::depth_of(w, e);
        if (depth >= foundDepth) {
            found = e;
            foundDepth = depth;
        }
    }
    return found;
}

}  // namespace

Entity UiSystem::canvas_pressed(std::string_view name) const {
    for (const CanvasState& s : canvasStates_)
        if (s.name == name && s.down) return s.canvas;
    return kNullEntity;
}

bool UiSystem::canvas_hovered(Entity e) const {
    return std::any_of(canvasStates_.begin(), canvasStates_.end(), [e](const CanvasState& s) { return s.hover == e; });
}

bool UiSystem::canvas_held(Entity e) const {
    return std::any_of(canvasStates_.begin(), canvasStates_.end(), [e](const CanvasState& s) { return s.press == e; });
}

std::optional<Entity> UiSystem::canvas_widget_at(const World& w, Vec2 screen, Entity ignore) const {
    if (!canvasRay_ || !w.any<WorldCanvas>()) return std::nullopt;
    const std::optional<UiCanvasRay> ray = canvasRay_(screen);
    if (!ray) return std::nullopt;
    const Pick pick = pick_canvas(w, *ray, kNullEntity);
    if (!pick.canvas) return std::nullopt;
    const Entity e = ui_canvas_widget_at(w, pick.canvas, pick.px, ignore);
    if (const Entity modal = ui_modal_panel(w);
        e && modal && !under(w, e, modal) && !ui_detail::keyboard_in_modal(w, e, modal))
        return Entity{};  // a modal dialog of the screen takes the pointer from the canvases
    return e;
}

UiClickAim UiSystem::canvas_click_aim(const World& w, Entity e, Entity canvas, Vec2 design) const {
    UiClickAim out;
    const std::string panel = "its WorldCanvas '" + w.id_of(canvas) + "'";
    const WorldCanvas& c = *w.get<WorldCanvas>(canvas);
    const std::optional<Rect> area = ui_rect(w, e, design);
    if (!w.active_in_hierarchy(e)) {
        out.problem = "it or one of its parents is inactive (active = false), so it is not drawn and takes no clicks";
        return out;
    }
    if (!c.interactable) {
        out.problem = panel + " has interactable = false, so it takes no pointer";
        return out;
    }
    if (const Entity modal = ui_modal_panel(w);
        modal && !under(w, e, modal) && !ui_detail::keyboard_in_modal(w, e, modal)) {
        out.problem = "the modal Panel '" + w.id_of(modal) + "' is open and it is not inside it";
        return out;
    }
    if (!area || !(area->w > 0) || !(area->h > 0)) {
        out.problem = "it has no area (its size is 0), so it was never laid out";
        return out;
    }
    const std::optional<Vec3> at = canvas_world_point(w, canvas, {area->x + area->w / 2, area->y + area->h / 2});
    const Vec2 p = project_(*at, nullptr);
    const std::optional<UiCanvasRay> ray = canvasRay_(p);
    // A point behind a perspective camera projects too, mirrored: the ray through it goes the other way.
    if (ray && !(dot(*at - ray->origin, ray->direction) > 0.0f)) {
        out.problem = panel + " is behind the camera: turn the camera to it first";
        return out;
    }
    // Off the edges of the screen is no obstacle, as for a widget of the screen: the pointer's ray still gets there.
    if (!ray) {
        out.problem = "the camera does not show that part of " + panel + ": turn the camera to it first";
        return out;
    }
    const Pick pick = pick_canvas(w, *ray, kNullEntity);
    if (pick.canvas == canvas) {
        out.point = p;
        return out;
    }
    const std::optional<CanvasHit> hit = canvas_raycast(w, canvas, ray->origin, ray->direction, 1.0e9f);
    if (!hit || !hit->front)
        out.problem = "the camera does not see the front of " + panel + ", and a canvas takes no pointer from behind";
    else if (!c.onTop && hit->distance > ray->blockedAt + kInFront)
        out.problem = "a solid body stands between the camera and " + panel;
    else if (pick.canvas)
        out.problem = "the WorldCanvas '" + w.id_of(pick.canvas) + "' is in front of " + panel;
    else
        out.problem = "the pointer does not reach " + panel;
    return out;
}

// The mouse is always a pointer while the game has a canvas, on one or not, so a button held from elsewhere never
// presses what it is dragged onto.
std::optional<UiCanvasPointer> UiSystem::mouse_canvas_pointer(const World& w, Vec2 screen, bool overScreenUi,
                                                              bool down) {
    mouseCanvas_ = kNullEntity;
    if (!canvasRay_ || !w.any<WorldCanvas>()) return std::nullopt;
    UiCanvasPointer pointer;
    pointer.name = "mouse";
    pointer.down = down;
    const Entity held = canvas_pressed("mouse");
    if (!held && overScreenUi) return pointer;
    const std::optional<UiCanvasRay> ray = canvasRay_(screen);
    if (!ray) return pointer;
    // A button that was already down stays on what it went down on, even on nothing.
    const bool wasDown = std::any_of(canvasStates_.begin(), canvasStates_.end(),
                                     [](const CanvasState& s) { return s.name == "mouse" && s.down; });
    if (wasDown && !held) return pointer;
    const Pick pick = pick_canvas(w, *ray, held);
    pointer.canvas = mouseCanvas_ = pick.canvas;
    pointer.px = pick.px;
    return pointer;
}

bool UiSystem::canvas_scrolls(std::string_view name) const {
    return std::any_of(canvasStates_.begin(), canvasStates_.end(),
                       [name](const CanvasState& s) { return s.name == name && s.overList; });
}

void UiSystem::resolve_canvas_pointer(const World& w, CanvasState& s, UiCanvasPointer& p) const {
    // A press of the button or trigger is the ray's until it is let go.
    if (p.tip && (!s.down || s.poking)) {
        const bool pressing = s.poking && s.down;
        Entity canvas;
        CanvasProbe probe;
        if (pressing) {
            // The canvas pressed, wherever over its plane the finger slides.
            if (w.alive(s.canvas) && w.has<WorldCanvas>(s.canvas))
                if (const std::optional<CanvasProbe> at = canvas_probe(w, s.canvas, *p.tip)) {
                    canvas = s.canvas;
                    probe = *at;
                }
        } else {
            for (Entity e : w.entities()) {
                const WorldCanvas* c = w.get<WorldCanvas>(e);
                if (!c || !c->interactable || !w.active_in_hierarchy(e)) continue;
                const std::optional<CanvasProbe> at = canvas_probe(w, e, *p.tip);
                if (!at || !at->inside || at->front > kPokeArm || at->front < -kPokeBehind) continue;
                if (canvas && std::fabs(probe.front) <= std::fabs(at->front)) continue;
                canvas = e;
                probe = *at;
            }
        }
        if (!canvas) {
            s.armed = kNullEntity;
        } else {
            const WorldCanvas& c = *w.get<WorldCanvas>(canvas);
            if (probe.front > 0.0f) s.armed = canvas;
            // Only a finger that was seen in front presses: never one that comes from behind.
            const bool down = pressing ? probe.front < c.pokeRelease && probe.front > -kPokeBehind
                                       : s.armed == canvas && probe.front <= -c.pokeDepth;
            const bool touching = down || s.down || (s.armed == canvas && probe.front <= kPokeHover);
            if (touching) {
                s.poking = true;
                p.canvas = canvas;
                p.px = probe.px;
                p.down = down;
                return;
            }
        }
    }
    s.poking = false;
    if (p.ray) {
        const Pick pick = s.down && !s.canvas ? Pick{} : pick_canvas(w, *p.ray, s.down ? s.canvas : kNullEntity);
        p.canvas = pick.canvas;
        p.px = pick.px;
    } else if (p.tip) {
        p.canvas = kNullEntity;
    }
}

void UiSystem::update_canvas_pointers(World& w, Input& in, Vec2 design, const VisualMeasure& measure,
                                      const std::vector<Item>& items, const std::optional<UiCanvasPointer>& mouse) {
    if (canvasStates_.empty() && canvasInput_.empty() && !mouse) return;
    std::vector<UiCanvasPointer> pointers;
    if (mouse) pointers.push_back(*mouse);
    pointers.insert(pointers.end(), canvasInput_.begin(), canvasInput_.end());

    auto find = [&](Entity e) -> const Item* {
        for (const Item& it : items)
            if (it.e == e) return &it;
        return nullptr;
    };
    auto custom_alive = [&](Entity e) { return e && w.alive(e) && ui_detail::is_custom(w, e); };
    // Lets a pointer's press go without a click: it was taken by a scroll, or its pointer or widget went away.
    auto cancel = [&](CanvasState& s) {
        if (custom_alive(s.press)) emit_pointer(w, "ui.release", s.press, s.name, Json(false));
        s.press = kNullEntity;
    };
    auto set_hover = [&](CanvasState& s, Entity e) {
        if (e == s.hover) return;
        if (custom_alive(s.hover)) emit_pointer(w, "ui.hover", s.hover, s.name, Json(false));
        if (custom_alive(e)) emit_pointer(w, "ui.hover", e, s.name, Json(true));
        s.hover = e;
    };
    for (std::size_t i = canvasStates_.size(); i-- > 0;) {
        const std::string& name = canvasStates_[i].name;
        if (std::any_of(pointers.begin(), pointers.end(), [&](const UiCanvasPointer& p) { return p.name == name; }))
            continue;
        cancel(canvasStates_[i]);
        set_hover(canvasStates_[i], kNullEntity);
        canvasStates_.erase(canvasStates_.begin() + std::ptrdiff_t(i));
    }

    for (const UiCanvasPointer& given : pointers) {
        std::size_t index = 0;
        while (index < canvasStates_.size() && canvasStates_[index].name != given.name) ++index;
        if (index == canvasStates_.size()) {
            CanvasState fresh;
            fresh.name = given.name;
            canvasStates_.push_back(std::move(fresh));
        }
        CanvasState& s = canvasStates_[index];
        UiCanvasPointer p = given;
        if (p.tip || p.ray) resolve_canvas_pointer(w, s, p);
        const WorldCanvas* component = p.canvas && w.alive(p.canvas) ? w.get<WorldCanvas>(p.canvas) : nullptr;
        const Entity canvas =
            component && component->interactable && w.active_in_hierarchy(p.canvas) ? p.canvas : kNullEntity;
        const bool pressedNow = p.down && !s.down;
        if (!s.down) s.canvas = canvas;  // a held pointer stays on the canvas it went down on
        const bool on = canvas && canvas == s.canvas;
        const Vec2 at = on ? p.px : s.last;
        if (s.press) {
            const Item* held = find(s.press);
            if (!held || !held->interactable) cancel(s);
        }

        Entity hover;
        if (on && !s.scrolling) {
            int layer = 0;
            for (const Item& it : items) {
                if (it.canvas != canvas || !it.interactable || !ui_detail::item_contains(it, at)) continue;
                if (!ui_clip_contains(w, it.e, design, at)) continue;
                if (!hover || it.layer >= layer) {
                    hover = it.e;
                    layer = it.layer;
                }
            }
        }
        set_hover(s, hover);

        if (pressedNow) {
            s.start = at;
            s.scrolling = false;
            s.list = on ? scroll_list_at(w, canvas, design, at) : kNullEntity;
            if (s.list) s.scrollStart = w.get<ScrollList>(s.list)->scroll;
            if (hover) {
                s.press = hover;
                if (!keyboard_keeps_focus(w, hover)) set_focus(w, hover);
                if (custom_alive(hover)) emit_pointer(w, "ui.press", hover, s.name);
            }
        }
        const float scale = ui_scale_clamped(w.ui_scale());
        if (p.down && on && s.list && !s.scrolling && std::fabs(at.y - s.start.y) > kScrollSlop * scale) {
            // A slider and a text field keep the drag for themselves.
            const Item* held = s.press ? find(s.press) : nullptr;
            const Interactable* ia = held && held->custom ? w.get<Interactable>(s.press) : nullptr;
            const bool keeps = held && (held->kind == UiKind::Slider || held->kind == UiKind::TextField ||
                                        (ia && ia->kind == InteractableKind::Slider));
            if (!keeps && w.alive(s.list) && ui_detail::scrollable(w, s.list, design, measure)) {
                cancel(s);
                set_hover(s, kNullEntity);
                s.scrolling = true;
            }
        }
        if (s.scrolling && on && w.alive(s.list))
            if (ScrollList* list = w.get<ScrollList>(s.list)) list->scroll = s.scrollStart - (at.y - s.start.y) / scale;

        if (s.press) {
            if (const Item* held = find(s.press); held && on) drag_slider(w, *held, at, design, s.name);
            if (on && p.down && focus_ == s.press)
                if (TextField* tf = w.get<TextField>(s.press))
                    field_pointer(w, s.press, *tf, in, design, at, pressedNow, p.down, measure);
        }
        if (!p.down) {
            if (s.press) {
                const bool inside = s.hover == s.press;
                if (ui_detail::is_custom(w, s.press)) {
                    emit_pointer(w, "ui.release", s.press, s.name, Json(inside));
                    if (inside) {
                        Interactable& ia = *w.get<Interactable>(s.press);
                        if (ia.kind == InteractableKind::Button) {
                            emit_pointer(w, "ui.click", s.press, s.name);
                        } else if (ia.kind == InteractableKind::Toggle) {
                            ia.on = !ia.on;
                            emit_pointer(w, "ui.change", s.press, s.name, Json(ia.on));
                        }
                    }
                } else if (inside) {
                    if (ui_kind(w, s.press) == UiKind::Button) {
                        emit_pointer(w, "ui.click", s.press, s.name);
                    } else if (Toggle* t = w.get<Toggle>(s.press)) {
                        t->value = !t->value;
                        emit_pointer(w, "ui.change", s.press, s.name, Json(t->value));
                    }
                }
                s.press = kNullEntity;
            }
            s.list = kNullEntity;
            s.scrolling = false;
        }
        s.down = p.down;
        s.last = at;

        const Entity listEntity = on ? scroll_list_at(w, canvas, design, at) : kNullEntity;
        const bool scrolls = listEntity && ui_detail::scrollable(w, listEntity, design, measure);
        s.overList = scrolls;
        if (p.scroll != 0.0f) {
            if (listEntity) {
                ScrollList& list = *w.get<ScrollList>(listEntity);
                list.scroll -= p.scroll * list.scrollSpeed;
                // As on the screen, a list with more to show keeps the mouse wheel from the game.
                if (scrolls && p.name == "mouse") {
                    wheelConsumed_ = true;
                    in.consume_mouse_wheel();
                }
            }
        }
    }
}

void UiSystem::drag_slider(World& w, const Item& item, Vec2 at, Vec2 design, const std::string& pointer) {
    if (item.custom) {
        Interactable* ia = w.get<Interactable>(item.e);
        if (!ia || ia->kind != InteractableKind::Slider) return;
        const float t = ui_detail::track_fraction(item, at);
        const float v = snap_slider(*ia, ia->min + t * (std::max(ia->min, ia->max) - ia->min));
        if (v != ia->value) {
            ia->value = v;
            emit_pointer(w, "ui.change", item.e, pointer, to_json(ia->value));
        }
        return;
    }
    Slider* s = w.get<Slider>(item.e);
    if (!s) return;
    const float v = slider_value_at(w, item, *s, at, design);
    if (v != s->value) {
        s->value = v;
        emit_pointer(w, "ui.change", item.e, pointer, to_json(s->value));
    }
}

}  // namespace fa
