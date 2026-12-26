// The gradient editor (fa/toolui/widgets/pickers.h): two tracks of stops, of colour and of alpha, over the engine's
// Gradient, whose keys carry both: a key is made at every place where either track has a stop.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <optional>
#include <utility>
#include <vector>

#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/pickers.h"
#include "widgets/pickers_shared.h"
#include "widgets/widget.h"

namespace fa::toolui {

namespace {

enum Track : int { kColors = 0, kAlphas = 1 };

struct Stop {
    float t = 0.0f;
    Color value;  // the colour track reads the rgb, the alpha track the a
};
using Stops = std::vector<Stop>;

struct State {
    bool known = false;
    Gradient made;  // what the two tracks say
    std::array<Stops, 2> tracks;
    std::array<int, 2> chosen{0, 0};
    int active = kColors;
    bool editing = false, dragging = false;
    bool picked = false;   // the edit in course is of the colour picker, which is open
    bool stopHdr = false;  // the picker of the stop takes colours brighter than white
    Color chosenColor;     // what the picker gave in the edit in course
    int refused = 0;       // what the shared keys did not let happen last: 1 an add, 2 a move
    Gradient start;        // before the edit in course
    std::array<Stops, 2> startTracks;
};

float channel_of(const Color& c, int i) { return i == 0 ? c.r : i == 1 ? c.g : i == 2 ? c.b : c.a; }

bool same(const Color& a, const Color& b, float within) {
    for (int i = 0; i < 4; ++i)
        if (!(std::abs(channel_of(a, i) - channel_of(b, i)) <= within)) return false;
    return true;
}

// Whether two gradients are the same one, give or take what writing it as JSON rounds.
bool same(const Gradient& a, const Gradient& b) {
    if (a.keys.size() != b.keys.size()) return false;
    for (std::size_t i = 0; i < a.keys.size(); ++i)
        if (std::abs(a.keys[i].t - b.keys[i].t) > 2e-4f || !same(a.keys[i].color, b.keys[i].color, 2e-4f)) return false;
    return true;
}

std::array<Stops, 2> derive(const Gradient& gradient) {
    std::vector<GradientKey> keys = gradient.keys;
    for (GradientKey& k : keys) k.t = std::isfinite(k.t) ? std::clamp(k.t, 0.0f, 1.0f) : 0.0f;
    std::stable_sort(keys.begin(), keys.end(), [](const GradientKey& a, const GradientKey& b) { return a.t < b.t; });
    std::array<Stops, 2> out;
    if (keys.empty()) {  // what Gradient::eval says of none
        out[kColors] = {{0.0f, Color{1.0f, 1.0f, 1.0f, 1.0f}}};
        out[kAlphas] = {{0.0f, Color{1.0f, 1.0f, 1.0f, 0.0f}}};
        return out;
    }
    for (std::size_t i = 0; i < keys.size(); ++i) {
        bool flatColor = false, flatAlpha = false;  // the neighbours say the same without it
        if (i > 0 && i + 1 < keys.size() && keys[i - 1].t < keys[i].t && keys[i].t < keys[i + 1].t) {
            const float at = (keys[i].t - keys[i - 1].t) / (keys[i + 1].t - keys[i - 1].t);
            const Color between = lerp(keys[i - 1].color, keys[i + 1].color, at), &c = keys[i].color;
            flatColor = std::abs(between.r - c.r) <= 2e-4f && std::abs(between.g - c.g) <= 2e-4f &&
                        std::abs(between.b - c.b) <= 2e-4f;
            flatAlpha = std::abs(between.a - c.a) <= 2e-4f;
        }
        if (!flatColor || flatAlpha) out[kColors].push_back({keys[i].t, keys[i].color});
        if (!flatAlpha) out[kAlphas].push_back({keys[i].t, keys[i].color});
    }
    return out;
}

// What a track says just before and just after `t`.
std::pair<Color, Color> sides(const Stops& stops, float t) {
    const auto first = std::lower_bound(stops.begin(), stops.end(), t, [](const Stop& s, float v) { return s.t < v; });
    if (first != stops.end() && first->t == t) {
        auto last = first;
        while (last + 1 != stops.end() && (last + 1)->t == t) ++last;
        return {first->value, last->value};
    }
    if (first == stops.begin()) return {stops.front().value, stops.front().value};
    if (first == stops.end()) return {stops.back().value, stops.back().value};
    const Stop& a = *(first - 1);
    const Color between = lerp(a.value, first->value, (t - a.t) / (first->t - a.t));
    return {between, between};
}

Gradient merge(const std::array<Stops, 2>& tracks) {
    std::vector<float> places;
    for (const Stops& stops : tracks)
        for (const Stop& s : stops) places.push_back(s.t);
    std::sort(places.begin(), places.end());
    places.erase(std::unique(places.begin(), places.end()), places.end());
    Gradient out;
    for (const float t : places) {
        const auto [colorBefore, colorAfter] = sides(tracks[kColors], t);
        const auto [alphaBefore, alphaAfter] = sides(tracks[kAlphas], t);
        const Color before = colorBefore.with_alpha(alphaBefore.a), after = colorAfter.with_alpha(alphaAfter.a);
        out.keys.push_back({t, before});
        if (!same(before, after, 0.0f)) out.keys.push_back({t, after});
    }
    return out;
}

// The gradient of the host with no NaN and no infinity: with one, it never equals what was made of it.
Gradient finite(Gradient gradient) {
    for (GradientKey& k : gradient.keys) {
        k.t = std::isfinite(k.t) ? k.t : 0.0f;
        k.color = widget::finite_color(k.color);
    }
    return gradient;
}

// The gradient an edit of this editor reports, or written by hand: its colours as they are, over 1 too (the engine's
// reader takes those as 0 to 255).
std::optional<Gradient> given_gradient(const Json& value) {
    const Result<Gradient> all = Gradient::parse(value, "gradient");
    if (!all.ok()) return std::nullopt;
    Gradient out;
    for (const Json& k : value) {
        const Result<Gradient> one = Gradient::parse(Json::array({k}), "gradient");
        if (!one.ok() || one.value().keys.empty()) return std::nullopt;
        GradientKey key = one.value().keys.front();
        if (!widget::color_of(k[1], key.color)) key.color = one.value().keys.front().color;
        out.keys.push_back(key);
    }
    std::stable_sort(out.keys.begin(), out.keys.end(),
                     [](const GradientKey& a, const GradientKey& b) { return a.t < b.t; });
    return out;
}

bool over_white(const Color& c) { return std::max({c.r, c.g, c.b}) > 1.0f; }

std::size_t most_keys(const Gradient& given) {
    return std::max(given.keys.size(), static_cast<std::size_t>(kMaxCurveKeys));
}

// Sorts the track after the stop `chosen` moved, and keeps it chosen.
void settle(Stops& stops, int& chosen) {
    int i = chosen;
    while (i > 0 && stops[std::size_t(i - 1)].t > stops[std::size_t(i)].t) {
        std::swap(stops[std::size_t(i - 1)], stops[std::size_t(i)]);
        --i;
    }
    while (i + 1 < int(stops.size()) && stops[std::size_t(i + 1)].t < stops[std::size_t(i)].t) {
        std::swap(stops[std::size_t(i + 1)], stops[std::size_t(i)]);
        ++i;
    }
    chosen = i;
}

bool add_stop(State& s, int track, float t) {
    Stops& stops = s.tracks[std::size_t(track)];
    std::array<Stops, 2> next = s.tracks;
    Stops& to = next[std::size_t(track)];
    const auto at = std::upper_bound(stops.begin(), stops.end(), t, [](float v, const Stop& x) { return v < x.t; });
    const std::size_t i = std::size_t(at - stops.begin());
    to.insert(to.begin() + std::ptrdiff_t(i), Stop{t, sides(stops, t).second});
    if (to.size() > std::size_t(kMaxCurveKeys) || merge(next).keys.size() > most_keys(s.made)) return false;
    s.tracks = std::move(next);
    s.chosen[std::size_t(track)] = int(i);
    return true;
}

// The place halfway from the chosen stop to its neighbour.
float free_place(const Stops& stops, int chosen) {
    const float t = stops[std::size_t(chosen)].t;
    if (chosen + 1 < int(stops.size())) return 0.5f * (t + stops[std::size_t(chosen + 1)].t);
    if (chosen > 0) return 0.5f * (t + stops[std::size_t(chosen - 1)].t);
    return t < 0.5f ? 1.0f : 0.0f;
}

struct Editor {
    Ui& ui;
    State& s;
    const std::string& id;
    GradientEditorResult& out;

    void begin() {
        if (s.editing) return;
        s.editing = true;
        s.start = s.made;
        s.startTracks = s.tracks;
        ui.edit_begin(id, s.start.to_json());
    }
    // The tracks changed: makes the gradient of them. False (and nothing changed) when it would take too many keys.
    bool take(const std::array<Stops, 2>& was) {
        Gradient next = merge(s.tracks);
        if (next.keys.size() > most_keys(s.made)) {
            s.tracks = was;
            refuse(2);
            return false;
        }
        if (same(next, s.made)) {
            s.made = std::move(next);
            return true;
        }
        const bool fresh = !s.editing;
        if (fresh) {
            s.editing = true;
            s.start = s.made;
            s.startTracks = was;
            ui.edit_begin(id, s.start.to_json());
        }
        s.made = std::move(next);
        s.refused = 0;
        out.changed = true;
        ui.edit_change(id, s.made.to_json());
        return true;
    }
    void refuse(int what) {
        if (s.refused != what) ui.invalidate();
        s.refused = what;
    }
    void commit() {
        if (!s.editing) return;
        s.editing = false;
        // A colour chosen with the picker is one of the last used, also when the picker goes with its row.
        if (std::exchange(s.picked, false) && !same(s.made, s.start)) widget::remember_color(ui, s.chosenColor);
        if (same(s.made, s.start)) {
            ui.edit_cancel(id);
        } else {
            out.committed = true;
            ui.edit_commit(id, s.made.to_json());
        }
    }
    void cancel() {
        if (!s.editing) return;
        s.editing = s.picked = false;
        if (!same(s.made, s.start)) out.changed = out.cancelled = true;
        s.made = s.start;
        s.tracks = s.startTracks;
        for (std::size_t k = 0; k < 2; ++k) s.chosen[k] = std::clamp(s.chosen[k], 0, int(s.tracks[k].size()) - 1);
        ui.edit_cancel(id);
    }
    // A step of its own (a key, a button): the edit of the colour picker, if one is open, ends first.
    void step(const std::array<Stops, 2>& was) {
        commit();
        take(was);
        commit();
    }
    void remove(int track) {
        Stops& stops = s.tracks[std::size_t(track)];
        int& chosen = s.chosen[std::size_t(track)];
        if (stops.size() < 2) return;
        const std::array<Stops, 2> was = s.tracks;
        stops.erase(stops.begin() + chosen);
        chosen = std::min(chosen, int(stops.size()) - 1);
        step(was);
    }
    void add(int track, float t) {
        const std::array<Stops, 2> was = s.tracks;
        if (add_stop(s, track, t))
            step(was);
        else
            refuse(1);
    }
};

// The knobs stay whole at both ends: a place 0 to 1 runs from `inset` to the width less it.
float x_of(float t, float width, float inset) { return inset + t * std::max(0.0f, width - 2.0f * inset); }

float knob_radius(const Ui& ui) { return std::round(ui.theme().size(Size::Box) * 0.5f * ui.scale()); }

void track_pad(Editor& e, std::string_view key, int track) {
    Ui& ui = e.ui;
    State& s = e.s;
    const std::string id = ui.child_id(key);
    const Response response = ui.response(id);
    Stops& stops = s.tracks[std::size_t(track)];
    int& chosen = s.chosen[std::size_t(track)];
    chosen = std::clamp(chosen, 0, int(stops.size()) - 1);
    const Rect rect = ui.last_rect(id);
    const float inset = knob_radius(ui), span = std::max(1.0f, rect.w - 2.0f * inset);
    const auto place = [&](float logicalX) { return std::clamp((logicalX * ui.scale() - inset) / span, 0.0f, 1.0f); };
    for (const FieldInput& input : response.input) {
        if (input.kind == FieldInput::Kind::Press) {
            e.commit();  // of the colour picker the press closed: the stop it adds or drags is a step of its own
            s.active = track;
            const float x = input.at.x * ui.scale();
            int hit = -1;
            float best = inset * 1.2f;
            for (int i = 0; i < int(stops.size()); ++i) {
                const float away = std::abs(x_of(stops[std::size_t(i)].t, rect.w, inset) - x);
                if (away <= best) {
                    best = away;
                    hit = i;
                }
            }
            if (hit >= 0) {
                chosen = hit;
                s.dragging = true;
            } else {
                const std::array<Stops, 2> was = s.tracks;
                if (add_stop(s, track, place(input.at.x))) {
                    s.dragging = true;
                    e.take(was);
                } else {
                    e.refuse(1);
                }
            }
        } else if (input.kind == FieldInput::Kind::Key && input.key == UiKey::Escape && s.dragging) {
            e.cancel();  // the pointer had not moved yet
            s.dragging = false;
        } else if (input.kind == FieldInput::Kind::Key && !s.dragging) {
            s.active = track;
            const float by = (input.modifiers & mods::kShift) != 0 ? 0.001f : 0.01f;
            const auto move = [&](float t) {
                const std::array<Stops, 2> was = s.tracks;
                stops[std::size_t(chosen)].t = std::clamp(std::round(t * 10000.0f) / 10000.0f, 0.0f, 1.0f);
                settle(stops, chosen);
                e.step(was);
            };
            switch (input.key) {
                case UiKey::Left: move(stops[std::size_t(chosen)].t - by); break;
                case UiKey::Right: move(stops[std::size_t(chosen)].t + by); break;
                case UiKey::Up:
                case UiKey::PageUp: chosen = std::max(0, chosen - 1); break;
                case UiKey::Down:
                case UiKey::PageDown: chosen = std::min(int(stops.size()) - 1, chosen + 1); break;
                case UiKey::Home: chosen = 0; break;
                case UiKey::End: chosen = int(stops.size()) - 1; break;
                case UiKey::Insert:
                case UiKey::Enter: e.add(track, free_place(stops, chosen)); break;
                case UiKey::Delete:
                case UiKey::Backspace: e.remove(track); break;
                default: break;
            }
        }
    }
    if (s.dragging && s.active == track) {
        if (response.dragCancelled) {
            e.cancel();
            s.dragging = false;
        } else {
            if ((response.dragging || response.dragEnded) && !stops.empty()) {
                const std::array<Stops, 2> was = s.tracks;
                const int at = chosen;
                stops[std::size_t(chosen)].t = std::round(place(response.pointer.x) * 1000.0f) / 1000.0f;
                settle(stops, chosen);
                if (!e.take(was)) chosen = at;
            }
            if (response.dragEnded || !response.pressed) {
                e.commit();
                s.dragging = false;
            }
        }
    }

    const Stops& drawn = s.tracks[std::size_t(track)];
    NodeDesc pad =
        widget::pad_desc(track == kColors ? Text("toolui.gradient.colorStops"_k) : Text("toolui.gradient.alphaStops"_k),
                         ui.theme().size(Size::Box) + 4.0f);
    pad.kind = "gradientStops";
    pad.value = Json{{"count", drawn.size()},
                     {"chosen", chosen + 1},
                     {"position", std::round(double(drawn[std::size_t(chosen)].t) * 10000.0) / 10000.0}};
    // What it shows, folded into the key: FNV-1a of the stops.
    std::uint32_t hash = 2166136261u;
    const auto mix = [&](float v) { hash = (hash ^ std::uint32_t(std::lround(v * 10000.0f))) * 16777619u; };
    for (const Stop& x : drawn) {
        mix(x.t);
        for (int i = 0; i < 4; ++i) mix(channel_of(x.value, i));
    }
    const std::array<float, 8> what{float(hash >> 16), float(hash & 0xFFFFu), float(chosen), float(drawn.size())};
    pad.canvas = widget::picture(ui, id, what, [&](Canvas& c, float w, float h) {
        for (int i = 0; i < int(drawn.size()); ++i) {
            const Stop& x = drawn[std::size_t(i)];
            const Vec2 at{x_of(x.t, w, inset), 0.5f * h};
            const float a = std::clamp(x.value.a, 0.0f, 1.0f);
            const Color fill = track == kColors ? x.value.with_alpha(1.0f) : Color{a, a, a, 1.0f};
            const float r = std::min(inset, 0.5f * h) - 1.0f;
            if (i == chosen) {
                const float out = r + 1.0f;
                c.over.push_back(
                    {{at.x - out, at.y - out, 2.0f * out, 2.0f * out}, ui.theme().color(ColorRole::SelectedLine), out});
            }
            widget::knob(c, ui.theme(), at, i == chosen ? r - 0.5f : r, fill);
        }
    });
    ui.leaf(key, pad);
}

// The strip, as the engine reads the gradient: linear between keys, so one quad from each to the next is exact.
void strip(Editor& e) {
    Ui& ui = e.ui;
    const std::string id = ui.child_id("strip");
    const Gradient& gradient = e.s.made;
    std::uint32_t hash = 2166136261u;
    const auto mix = [&](float v) { hash = (hash ^ std::uint32_t(std::lround(v * 10000.0f))) * 16777619u; };
    for (const GradientKey& k : gradient.keys) {
        mix(k.t);
        for (int i = 0; i < 4; ++i) mix(channel_of(k.color, i));
    }
    NodeDesc node;
    node.kind = "gradientStrip";
    node.role = Role::Image;
    node.name = "toolui.gradient.gradient"_k;
    node.layout.height = ui.theme().size(Size::Control);
    node.layout.shrink = 0.0f;
    const float inset = knob_radius(ui);
    const std::array<float, 8> what{float(hash >> 16), float(hash & 0xFFFFu), float(gradient.keys.size())};
    node.canvas = widget::picture(ui, id, what, [&](Canvas& c, float w, float h) {
        const Rect all{inset, 0.0f, std::max(0.0f, w - 2.0f * inset), h};
        widget::checkers(c, ui.theme(), ui.scale(), all);
        std::vector<float> places{0.0f, 1.0f};
        for (const GradientKey& k : gradient.keys) places.push_back(std::clamp(k.t, 0.0f, 1.0f));
        std::sort(places.begin(), places.end());
        places.erase(std::unique(places.begin(), places.end()), places.end());
        for (std::size_t i = 0; i + 1 < places.size(); ++i) {
            const Color a = gradient.eval(std::nextafter(places[i], 2.0f));
            const Color b = gradient.eval(std::nextafter(places[i + 1], -1.0f));
            const float x0 = x_of(places[i], w, inset), x1 = x_of(places[i + 1], w, inset);
            c.quads.push_back({{Vec2{x0, 0.0f}, Vec2{x1, 0.0f}, Vec2{x1, h}, Vec2{x0, h}}, {a, b, b, a}});
        }
    });
    ui.leaf("strip", node);
}

}  // namespace

GradientEditorResult gradient_editor(Ui& ui, std::string_view key, const GradientEditorProps& props) {
    GradientEditorResult out;
    const std::string id = ui.child_id(key);
    State& s = ui.state_while_declared<State>(id);
    const Gradient value = finite(props.value);
    if (!s.known || !same(value, s.made)) {
        s.known = true;
        s.made = value;
        s.tracks = derive(value);
        s.dragging = false;
        s.picked = false;
        s.refused = 0;
        if (s.editing) {  // the host took another value in the middle of an edit: the edit is its
            s.editing = false;
            ui.edit_cancel(id);
        }
    }
    Editor e{ui, s, id, out};
    const Response response = ui.response(id);
    if (response.setValue && props.enabled && !s.editing) {
        const std::optional<Gradient> given = given_gradient(*response.setValue);
        if (given && !same(*given, s.made)) {
            ui.edit_set(id, s.made.to_json(), given->to_json());
            s.made = *given;
            s.tracks = derive(s.made);
            out.changed = out.committed = true;
        }
    }

    NodeDesc root;
    root.kind = "gradientEditor";
    root.role = Role::Group;
    root.name = props.name;
    root.value = s.made.to_json();
    widget::apply_common(root, props);
    root.input.set = true;
    root.layout.direction = Direction::Column;
    root.layout.gap = Space::X4;
    if (root.layout.width == kAuto && root.layout.grow == 0.0f)
        root.layout.minWidth = ui.theme().size(Size::Field) * 1.5f;
    out.node = ui.open(key, root);

    track_pad(e, "alphas", kAlphas);
    strip(e);
    track_pad(e, "colors", kColors);

    const std::size_t track = std::size_t(s.active);
    const bool full = s.made.keys.size() >= std::size_t(kMaxCurveKeys);
    Layout line;
    line.direction = Direction::Row;
    line.align = Align::Center;
    line.gap = Space::X8;
    ui.row("actions", line);
    {
        ButtonProps add;
        add.name = "toolui.gradient.add"_k;
        add.enabled = !full;
        if (full) add.reason = Text("toolui.gradient.full"_k, Json{{"count", kMaxCurveKeys}});
        if (button(ui, "add", add).clicked) e.add(s.active, free_place(s.tracks[track], s.chosen[track]));
        ButtonProps remove;
        remove.name = "toolui.gradient.remove"_k;
        remove.enabled = s.tracks[track].size() > 1;
        if (!remove.enabled) remove.reason = "toolui.gradient.last"_k;
        if (button(ui, "remove", remove).clicked) e.remove(s.active);
        ButtonProps even;
        even.name = "toolui.gradient.space"_k;
        even.enabled = s.tracks[track].size() > 1;
        if (!even.enabled) even.reason = "toolui.gradient.last"_k;
        if (button(ui, "space", even).clicked) {
            const std::array<Stops, 2> was = s.tracks;
            Stops& stops = s.tracks[track];
            for (std::size_t i = 0; i < stops.size(); ++i) stops[i].t = float(i) / float(stops.size() - 1);
            e.step(was);
        }
    }
    ui.close();

    ui.row("stop", line);
    {
        const std::size_t now = std::size_t(s.active);
        const int chosen = std::clamp(s.chosen[now], 0, int(s.tracks[now].size()) - 1);
        const Stop stop = s.tracks[now][std::size_t(chosen)];
        NumberFieldProps position;
        position.name = "toolui.gradient.position"_k;
        position.value = std::round(double(stop.t) * 10000.0) / 100.0;
        position.min = 0.0;
        position.max = 100.0;
        position.decimals = 2;
        position.unit = "%";
        position.reportsEdits = false;
        TextLook look;
        ui.text("positionName", position.name, look);
        const NumberFieldResult moved = number_field(ui, "position", position);
        if (moved.changed && !moved.cancelled) {
            if (s.picked) e.commit();
            const std::array<Stops, 2> was = s.tracks;
            Stops& stops = s.tracks[now];
            int& at = s.chosen[now];
            const int before = at;
            stops[std::size_t(at)].t = float(std::clamp(moved.value, 0.0, 100.0) / 100.0);
            settle(stops, at);
            if (!e.take(was)) at = before;
        }
        if (moved.cancelled) e.cancel();
        if (moved.committed) e.commit();

        if (now == kColors) {
            ColorFieldProps color;
            color.name = "toolui.gradient.stopColor"_k;
            color.value = stop.value.with_alpha(1.0f);
            color.alpha = false;
            color.palette = props.palette;
            color.dropper = props.dropper;
            // A stop that is brighter than white keeps it, and for as long as its picker edits it.
            s.stopHdr = props.hdr || over_white(stop.value) || (s.picked && s.stopHdr);
            color.hdr = s.stopHdr;
            color.reportsEdits = false;
            color.enabled = props.enabled;
            color.layout.grow = 1.0f;
            color.layout.minWidth = 0.0f;
            const ColorFieldResult picked = color_field(ui, "color", color);
            if (picked.changed && !picked.cancelled) {
                s.picked = true;
                const std::array<Stops, 2> was = s.tracks;
                Color& to = s.tracks[kColors][std::size_t(s.chosen[kColors])].value;
                to = picked.value.with_alpha(to.a);
                s.chosenColor = picked.value;
                e.take(was);
            }
            // Only the edit that is the picker's: a press on a row has ended it and may have begun its own. Closed with
            // nothing new left of it (a colour chosen and chosen back), it ends all the same.
            if (s.picked) {
                if (picked.cancelled)
                    e.cancel();
                else if (picked.committed || !picked.open)
                    e.commit();
            }
        } else {
            NumberFieldProps alpha;
            alpha.name = "toolui.gradient.opacity"_k;
            alpha.value = std::round(double(stop.value.a) * 255.0);
            alpha.min = 0.0;
            alpha.max = 255.0;
            alpha.step = 1.0;
            alpha.decimals = 0;
            alpha.reportsEdits = false;
            ui.text("alphaName", alpha.name, look);
            const NumberFieldResult typed = number_field(ui, "alpha", alpha);
            if (typed.changed && !typed.cancelled) {
                const std::array<Stops, 2> was = s.tracks;
                s.tracks[kAlphas][std::size_t(s.chosen[kAlphas])].value.a =
                    float(std::clamp(typed.value, 0.0, 255.0) / 255.0);
                e.take(was);
            }
            if (typed.cancelled) e.cancel();
            if (typed.committed) e.commit();
        }
    }
    ui.close();
    if (s.refused != 0) {  // an alert: the screen reader says it
        NodeDesc why;
        why.kind = "text";
        why.role = Role::Alert;
        why.text = Text(s.refused == 1 ? "toolui.gradient.full"_k : "toolui.gradient.noRoom"_k,
                        Json{{"count", kMaxCurveKeys}});
        why.look.font = FontStep::Small;
        why.look.wrap = true;
        why.decor.ink = ColorRole::Danger;
        ui.leaf("refused", why);
    }
    ui.close();

    widget::note_response(out, response);
    if (out.changed) ui.invalidate();  // what was declared before the change shows the old one
    out.value = s.made;
    return out;
}

}  // namespace fa::toolui
