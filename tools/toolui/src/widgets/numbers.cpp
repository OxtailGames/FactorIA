// The number field, the slider and the vector field (fa/toolui/widgets/fields.h). All three are built from one number
// box, which reports what was done to its number; the widget around it makes of that the edit of its own id.
#include <algorithm>
#include <cmath>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/toolui/number_text.h"
#include "fa/toolui/widgets/fields.h"
#include "widgets/widget.h"

namespace fa::toolui {

namespace {

constexpr std::string_view kDash = "\xE2\x80\x94";  // U+2014, what a mixed value shows
constexpr double kFine = 0.1;                       // what Shift leaves of a movement or a step
constexpr std::array<std::string_view, 4> kAxisKeys = {"x", "y", "z", "w"};
constexpr std::array<std::string_view, 4> kAxisNames = {"X", "Y", "Z", "W"};

// The limits, the grid and the digits of a number.
struct Scale {
    double min = 0.0, max = 0.0;  // min <= max, either may be infinite
    double step = 0.0;
    int places = 3;

    double clamped(double v) const { return std::clamp(v, min, max); }
    double rounded(double v) const {
        const double factor = std::pow(10.0, places);
        return std::abs(v) < 1.0e15 ? std::round(v * factor) / factor : v;
    }
    // On the grid that starts at `base`, and within the limits.
    double snapped(double v, double base) const {
        if (step > 0.0) v = base + std::round((v - base) / step) * step;
        return clamped(rounded(v));
    }
    // What a key moves by.
    double key_step(bool fine) const {
        const double smallest = std::pow(10.0, -places);
        const double range = max - min;
        double out = step > 0.0 ? step : std::isfinite(range) && range > 0.0 ? range / 100.0 : places == 0 ? 1.0 : 0.1;
        if (fine) out *= kFine;
        return std::max(out, smallest);
    }
};

int places_of(double step) {
    double scaled = step;
    for (int places = 0; places < 9; ++places, scaled *= 10.0)
        if (std::abs(scaled - std::round(scaled)) < 1.0e-7) return places;
    return 9;
}

Scale scale_of(double min, double max, double step, int decimals) {
    Scale s;
    s.min = std::isnan(min) ? -std::numeric_limits<double>::infinity() : min;
    s.max = std::isnan(max) ? std::numeric_limits<double>::infinity() : max;
    if (s.min > s.max) std::swap(s.min, s.max);
    s.step = std::isfinite(step) && step > 0.0 ? step : 0.0;
    if (decimals >= 0) {
        s.places = std::min(decimals, 9);
    } else {
        // Three, and more when the step or a short range needs them: a number is shown as it is, on the grid or not.
        s.places = 3;
        const double range = s.max - s.min;
        for (double covered = range * 1000.0; s.places < 9 && covered > 0.0 && covered < 1000.0; covered *= 10.0)
            ++s.places;
        if (s.step > 0.0) s.places = std::max(s.places, places_of(s.step));
    }
    return s;
}

// A number typed by hand, with its unit or without.
std::optional<double> typed_number(std::string_view text, std::string_view unit) {
    const auto trim = [&] {
        while (!text.empty() && (text.back() == ' ' || text.back() == '\t')) text.remove_suffix(1);
    };
    trim();
    if (!unit.empty() && text.ends_with(unit)) text.remove_suffix(unit.size());
    trim();
    return evaluate_number(text);
}

// How wide the number of a slider is: room for the longest one its range and places can write, so that it is not cut
// and the track does not move while it is dragged. An estimate by the digit; past the most, the text elides.
float slider_number_width(const Theme& theme, const Scale& scale, std::string_view unit) {
    std::size_t whole = 1;
    for (const double end : {scale.min, scale.max}) {
        if (!std::isfinite(end)) continue;
        const std::string text = format_number(std::trunc(end), 0);
        whole = std::max(whole, text.size() + (end < 0.0 && !text.starts_with('-') ? 1 : 0));
    }
    const float digit = theme.font(FontStep::Body) * 0.65f;
    float width = theme.space(Space::X6) * 2.0f + digit * float(whole);
    if (scale.places > 0) width += digit * (float(scale.places) + 0.5f);  // the point is narrow
    std::size_t letters = 0;
    for (const char c : unit)
        if ((static_cast<unsigned char>(c) & 0xC0) != 0x80) ++letters;
    if (letters > 0) width += theme.space(Space::X4) + digit * float(letters);
    const float field = theme.size(Size::Field);
    return std::clamp(width, field * 0.4f, field * 0.75f);
}

// What was done to a number in this build.
struct NumberStep {
    bool began = false, changed = false, committed = false, cancelled = false;  // a drag
    bool set = false;                                                           // a whole edit at once
    double before = 0.0, value = 0.0;
    bool beforeMixed = false, mixed = false;
    bool typing = false;  // the box is a text field now

    bool edited() const { return changed || set; }
    bool ended() const { return committed || set; }
};

// The edit of the widget `id`, whose value is `before` and `value`.
void report(Ui& ui, const std::string& id, const NumberStep& step, const Json& before, const Json& value) {
    if (step.began) ui.edit_begin(id, before);
    if (step.changed) ui.edit_change(id, value);
    if (step.committed) ui.edit_commit(id, value);
    if (step.cancelled) ui.edit_cancel(id);
    if (step.set) ui.edit_set(id, before, value);
}

Json number_json(double value, bool mixed) { return mixed || !std::isfinite(value) ? Json() : Json(value); }

struct BoxState {
    bool dragging = false, reported = false;  // a drag, and whether it has changed anything yet
    double start = 0.0, raw = 0.0, last = 0.0;
    bool typing = false, error = false;
    bool entering = false;    // the text field has been asked for and the keyboard is not in it yet
    std::string typed, seed;  // what the field holds, and what it held when the typing began
};

struct Box {
    Text name;
    double value = 0.0;
    bool mixed = false;
    Scale scale;
    const std::string* unit = nullptr;
    bool enabled = true;
    bool settable = false;     // takes a value of its own from the registry
    bool focusable = true;     // the keyboard stops on it
    bool startTyping = false;  // what holds it asks for the text field
    bool limitsTyped = true;   // NumberFieldProps::limitsTyped
    std::string returnTo;      // where the keyboard goes when Enter or Escape ends the typing
};

// The nodes of a number under `root`, which is opened as `key`, and what was done to it.
NumberStep number_box(Ui& ui, std::string_view key, const Box& box, NodeDesc root, WidgetResult& result) {
    const std::string id = ui.child_id(key);
    const std::string editId = id + "/edit";
    BoxState& s = ui.state_while_declared<BoxState>(id);  // a drag or a typing ends with the node
    if (ui.edit_retarget(id)) {
        if (s.typing && ui.focus() == editId) ui.set_focus(box.returnTo);
        s = {};
    }
    const Response response = ui.response(id);
    result.clicked = result.clicked || response.clicked();
    result.hovered = result.hovered || response.hovered;
    result.focused = result.focused || response.focused;

    const Scale& scale = box.scale;
    const bool mixed = box.mixed || !std::isfinite(box.value);
    NumberStep out;
    out.value = box.value;
    out.mixed = out.beforeMixed = mixed;
    const auto apply = [&](double to, bool limit = true) {
        if (limit) to = scale.clamped(to);
        if (!std::isfinite(to) || (!out.mixed && to == out.value)) return;
        if (!out.set) {
            out.before = out.value;
            out.beforeMixed = out.mixed;
        }
        out.value = to;
        out.mixed = false;
        out.set = true;
    };

    // ---- A drag ---------------------------------------------------------------------------------------------------
    const bool dragNews = response.dragStarted || response.dragging || response.dragEnded || response.dragCancelled;
    if (s.dragging && !dragNews) s.dragging = false;
    if (response.dragStarted && !mixed && !s.typing && box.enabled) {
        s.dragging = true;
        s.reported = false;
        s.start = s.last = box.value;
        s.raw = scale.clamped(box.value);  // a value of the host's out of the limits moves from the nearest one
    }
    if (s.dragging) {
        const double range = scale.max - scale.min;
        const double speed = scale.step > 0.0       ? scale.step / 4.0
                             : std::isfinite(range) ? range / 200.0
                                                    : std::max(0.01, std::abs(s.start) * 0.005);
        const double fine = (response.held & mods::kShift) != 0 ? kFine : 1.0;
        s.raw += double(response.dragDelta.x) * speed * fine;
        if (!std::isfinite(s.raw)) s.raw = s.start;
        // Not moved sideways, the number is the one it was, even off the grid.
        const bool still = s.raw == scale.clamped(s.start);
        const double to = response.dragCancelled || still ? s.start : scale.snapped(s.raw, 0.0);
        out.before = s.start;
        out.value = to;
        if (!response.dragCancelled && to != s.last) {
            out.began = !s.reported;
            s.reported = true;
            out.changed = true;
            s.last = to;
        }
        if (response.dragEnded || response.dragCancelled || !box.enabled) {
            s.dragging = false;
            if (s.reported) {
                // Back where it began there is no step for the host.
                if (to == s.start)
                    out.cancelled = true;
                else
                    out.committed = true;
            }
        }
    }

    // ---- Keys, clicks, the registry -------------------------------------------------------------------------------
    bool start = box.startTyping || response.clicked();
    for (const FieldInput& input : response.input) {
        if (input.kind != FieldInput::Kind::Key || s.dragging || mixed || s.typing) continue;
        if ((input.modifiers & ~mods::kShift) != 0) continue;
        const double by = scale.key_step((input.modifiers & mods::kShift) != 0);
        const double at = out.value;
        switch (input.key) {
            case UiKey::Up:
            case UiKey::Right: apply(scale.rounded(at + by)); break;
            case UiKey::Down:
            case UiKey::Left: apply(scale.rounded(at - by)); break;
            case UiKey::PageUp: apply(scale.rounded(at + by * 10.0)); break;
            case UiKey::PageDown: apply(scale.rounded(at - by * 10.0)); break;
            case UiKey::Home:
                if (std::isfinite(scale.min)) apply(scale.min);
                break;
            case UiKey::End:
                if (std::isfinite(scale.max)) apply(scale.max);
                break;
            default: break;
        }
    }
    if (response.setValue) {
        const Json& given = *response.setValue;
        std::optional<double> to;
        if (given.is_number()) to = given.get<double>();
        if (given.is_string()) to = typed_number(given.get_ref<const std::string&>(), *box.unit);
        if (to) {
            apply(*to, box.limitsTyped);
            s.typing = false;
        }
    }

    // ---- Typing ---------------------------------------------------------------------------------------------------
    if (start && !s.typing && box.enabled) {
        s.typing = s.entering = true;
        s.error = s.dragging = false;
        s.seed = out.mixed ? std::string() : format_number(out.value, scale.places);
        s.typed = s.seed;
        widget::forget_text_field(ui, editId);
        ui.set_focus(editId);
    }
    if (!box.enabled) s.typing = false;

    root.value = number_json(out.value, out.mixed);
    root.input.set = box.settable;
    if (s.typing) {
        bool escape = false;
        for (const FieldInput& input : ui.response(editId).input)
            escape = escape || (input.kind == FieldInput::Kind::Key && input.key == UiKey::Escape);
        result.node = ui.open(key, root);
        TextFieldProps field;
        field.name = box.name;
        field.value = s.typed;
        field.reportsEdits = false;
        field.holdsEscape = true;
        if (out.mixed) field.placeholder = literal_text(std::string(kDash));
        if (s.error) field.error = "toolui.notNumber"_k;
        const TextFieldResult typed = text_field(ui, "edit", field);
        ui.close();
        result.focused = result.focused || typed.focused;
        if (s.error && typed.value != s.typed) {
            s.error = false;
            ui.invalidate();  // the message was declared before the text was read
        }
        s.typed = typed.value;

        bool done = false, back = false;
        const std::optional<double> number = typed_number(s.typed, *box.unit);
        if (typed.submitted) {
            if (s.typed == s.seed || s.typed.empty()) {
                done = back = true;
            } else if (number) {
                apply(*number, box.limitsTyped);
                done = back = true;
            } else {
                s.error = true;
                ui.invalidate();
            }
        } else if (escape || typed.cancelled) {
            done = back = true;
        } else if (!typed.focused && !std::exchange(s.entering, false)) {
            if (s.typed != s.seed && number) apply(*number, box.limitsTyped);
            done = true;
        }
        if (typed.focused) s.entering = false;
        if (done) {
            s.typing = false;
            ui.invalidate();
            if (back && !box.returnTo.empty()) ui.set_focus(box.returnTo);
        }
        out.typing = s.typing;
        return out;
    }

    root.input.click = root.input.drag = root.input.hover = true;
    root.input.focus = root.input.arrows = box.focusable;
    root.decor.skin = Skin::Field;
    root.decor.ring = true;
    root.layout.direction = Direction::Row;
    root.layout.height = ui.theme().size(Size::Control);
    root.layout.paddingX = Space::X6;
    root.layout.gap = Space::X4;
    root.layout.align = Align::Center;
    result.node = ui.open(key, root);
    NodeDesc text;
    text.kind = "text";
    text.text = literal_text(out.mixed ? std::string(kDash) : format_number(out.value, scale.places));
    text.look.tabular = true;
    text.decor.ink = out.mixed ? ColorRole::TextDim : ColorRole::Text;
    text.decor.tip = true;
    text.layout.grow = 1.0f;
    text.layout.minWidth = 0.0f;
    ui.leaf("text", text);
    if (!box.unit->empty() && !out.mixed) {
        NodeDesc unit;
        unit.kind = "text";
        unit.text = literal_text(*box.unit);
        unit.decor.ink = ColorRole::TextDim;
        unit.layout.shrink = 0.0f;
        ui.leaf("unit", unit);
    }
    ui.close();
    return out;
}

// The outer node of a number widget: what every widget has, and its width.
template <class Props>
NodeDesc number_root(const char* kind, Role role, const Props& props, float width) {
    NodeDesc root;
    root.kind = kind;
    root.role = role;
    root.name = props.name;
    widget::apply_common(root, props);
    if (root.layout.width == kAuto) root.layout.width = width;
    if (root.layout.minWidth == kAuto) root.layout.minWidth = 0.0f;
    return root;
}

void note_step(WidgetResult& result, const NumberStep& step) {
    result.changed = result.changed || step.edited() || step.cancelled;
    result.committed = result.committed || step.ended();
    result.cancelled = result.cancelled || step.cancelled;
}

struct SliderState {
    bool dragging = false, reported = false;
    bool startMixed = false;
    double start = 0.0, raw = 0.0, last = 0.0;
    bool ignoreClick = false;  // the click of the press that reset it
};

struct VectorState {
    std::array<double, 4> start{};  // the values when a drag of a component began
    std::uint8_t startMixed = 0;
};

}  // namespace

NumberFieldResult number_field(Ui& ui, std::string_view key, const NumberFieldProps& props) {
    NumberFieldResult out;
    const std::string id = ui.child_id(key);
    Box box;
    box.name = props.name;
    box.value = props.value;
    box.mixed = props.mixed;
    box.scale = scale_of(props.min, props.max, props.step, props.decimals);
    box.unit = &props.unit;
    box.enabled = props.enabled;
    box.settable = true;
    box.limitsTyped = props.limitsTyped;
    box.returnTo = id;
    NodeDesc root = number_root("numberField", Role::TextField, props, ui.theme().size(Size::Field));
    const NumberStep step = number_box(ui, key, box, std::move(root), out);
    if (props.reportsEdits)
        report(ui, id, step, number_json(step.before, step.beforeMixed), number_json(step.value, step.mixed));
    note_step(out, step);
    out.value = step.value;
    out.typing = step.typing;
    return out;
}

NumberFieldResult slider(Ui& ui, std::string_view key, const SliderProps& props) {
    NumberFieldResult out;
    const std::string id = ui.child_id(key);
    const std::string trackId = id + "/track";
    SliderState& s = ui.state_while_declared<SliderState>(id);
    if (ui.edit_retarget(id)) s = {};
    const Response response = ui.response(id);
    const Response track = ui.response(trackId);
    widget::note_response(out, response);
    out.hovered = out.hovered || track.hovered;
    out.clicked = track.clicked();

    Scale scale = scale_of(props.min, props.max, props.step, props.decimals);
    // A track has two ends: the one not given is 0 or 1, or stands clear of the other.
    if (!std::isfinite(scale.min)) scale.min = std::isfinite(scale.max) ? std::min(0.0, scale.max - 1.0) : 0.0;
    if (!std::isfinite(scale.max)) scale.max = std::max(1.0, scale.min + 1.0);
    const double range = scale.max - scale.min;
    const bool mixed = props.mixed || !std::isfinite(props.value);

    NumberStep step;
    step.value = props.value;
    step.mixed = step.beforeMixed = mixed;
    const auto apply = [&](double to) {
        to = scale.clamped(to);
        if (!std::isfinite(to) || (!step.mixed && to == step.value)) return;
        if (!step.set) {
            step.before = step.value;
            step.beforeMixed = step.mixed;
        }
        step.value = to;
        step.mixed = false;
        step.set = true;
    };

    // ---- The track ----------------------------------------------------------------------------------------------------
    const double knob = double(ui.theme().size(Size::Box));
    const double width = double(ui.last_rect(trackId).w) / std::max(double(ui.scale()), 0.01);
    const double travel = std::max(1.0, width - knob);
    const auto fraction = [&](double v) { return range > 0.0 ? (scale.clamped(v) - scale.min) / range : 0.0; };
    const auto value_at = [&](double x) { return scale.min + std::clamp((x - knob * 0.5) / travel, 0.0, 1.0) * range; };
    const auto on_knob = [&](double x) {
        return !step.mixed && std::abs(x - (knob * 0.5 + fraction(step.value) * travel)) <= knob * 0.5 + 2.0;
    };

    const bool dragNews = track.dragStarted || track.dragging || track.dragEnded || track.dragCancelled;
    if (s.dragging && !dragNews) s.dragging = false;
    if (track.dragStarted && props.enabled) {
        const double pressed = double(track.pointer.x) - double(track.dragTotal.x);
        s.dragging = true;
        s.reported = false;
        s.startMixed = mixed;
        s.start = s.last = mixed ? scale.min : props.value;
        // From the knob the value moves with the pointer; from elsewhere on the track it goes there first.
        s.raw = on_knob(pressed) ? scale.clamped(props.value) : value_at(pressed);
    }
    if (s.dragging) {
        const double fine = (track.held & mods::kShift) != 0 ? kFine : 1.0;
        s.raw += double(track.dragDelta.x) / travel * range * fine;
        const bool still = s.raw == scale.clamped(s.start) && !s.startMixed;
        double to = still ? s.start : scale.snapped(s.raw, scale.min);
        if (track.dragCancelled) to = s.start;
        step.before = s.start;
        step.beforeMixed = s.startMixed;
        step.value = to;
        step.mixed = s.startMixed && (track.dragCancelled || (!s.reported && to == s.start));
        if (!track.dragCancelled && (to != s.last || (s.startMixed && !s.reported))) {
            step.mixed = false;
            step.began = !s.reported;
            s.reported = true;
            step.changed = true;
            s.last = to;
        }
        if (track.dragEnded || track.dragCancelled || !props.enabled) {
            s.dragging = false;
            if (s.reported) {
                if (track.dragCancelled || (to == s.start && !s.startMixed)) {
                    step.cancelled = true;
                    step.value = s.start;
                    step.mixed = s.startMixed;
                } else {
                    step.committed = true;
                }
            }
        }
    }
    if (track.doubleClicked && props.reset && props.enabled) {
        apply(*props.reset);
        s.ignoreClick = true;  // its release would go to the pointer again
    }
    if (track.clicked()) {
        const double x = double(track.pointer.x);
        if (!s.ignoreClick && !track.doubleClicked && !on_knob(x)) apply(scale.snapped(value_at(x), scale.min));
    }
    if (!track.pressed) s.ignoreClick = false;

    // ---- Keys and the registry ----------------------------------------------------------------------------------------
    bool startTyping = false;
    for (const FieldInput& input : response.input) {
        if (input.kind != FieldInput::Kind::Key || (input.modifiers & ~mods::kShift) != 0) continue;
        if (input.key == UiKey::Enter || input.key == UiKey::Space) startTyping = !input.repeat;
        if (s.dragging || step.mixed) continue;
        const double by = scale.key_step((input.modifiers & mods::kShift) != 0);
        const double at = step.value;
        switch (input.key) {
            case UiKey::Up:
            case UiKey::Right: apply(scale.rounded(at + by)); break;
            case UiKey::Down:
            case UiKey::Left: apply(scale.rounded(at - by)); break;
            case UiKey::PageUp: apply(scale.rounded(at + by * 10.0)); break;
            case UiKey::PageDown: apply(scale.rounded(at - by * 10.0)); break;
            case UiKey::Home: apply(scale.min); break;
            case UiKey::End: apply(scale.max); break;
            default: break;
        }
    }
    if (response.setValue && response.setValue->is_number()) apply(response.setValue->get<double>());

    // ---- What is shown --------------------------------------------------------------------------------------------
    NodeDesc root = number_root("slider", Role::Slider, props, ui.theme().size(Size::Field));
    root.value = number_json(step.value, step.mixed);
    root.input.focus = root.input.arrows = root.input.set = root.input.hover = true;
    root.decor.ring = true;
    root.layout.direction = Direction::Row;
    root.layout.align = Align::Center;
    root.layout.gap = Space::X8;
    out.node = ui.open(key, root);

    NodeDesc bar;
    bar.kind = "sliderTrack";
    bar.tooltip = props.tooltip;
    bar.input.click = bar.input.drag = bar.input.hover = true;
    bar.layout.grow = 1.0f;
    bar.layout.minWidth = 0.0f;
    bar.layout.height = ui.theme().size(Size::Control);
    bar.decor.skin = Skin::Slider;
    bar.decor.fraction = step.mixed ? -1.0f : float(fraction(step.value));
    ui.leaf("track", bar);

    Box box;
    box.name = props.name;
    box.value = step.value;
    box.mixed = step.mixed;
    box.scale = scale;
    box.unit = &props.unit;
    box.enabled = props.enabled;
    box.limitsTyped = props.limitsTyped;
    box.focusable = false;  // one stop for the keyboard: Enter on the slider types
    box.startTyping = startTyping;
    box.returnTo = id;
    NodeDesc number;
    number.kind = "sliderNumber";
    number.layout.width = slider_number_width(ui.theme(), scale, props.unit);
    number.layout.shrink = 0.0f;
    WidgetResult part;
    const NumberStep typed = number_box(ui, "number", box, std::move(number), part);
    ui.close();
    out.hovered = out.hovered || part.hovered;
    out.focused = out.focused || part.focused;

    report(ui, id, step, number_json(step.before, step.beforeMixed), number_json(step.value, step.mixed));
    note_step(out, step);
    out.value = step.value;
    if (typed.edited() || typed.committed || typed.cancelled) {
        report(ui, id, typed, number_json(typed.before, typed.beforeMixed), number_json(typed.value, typed.mixed));
        note_step(out, typed);
        out.value = typed.value;
    }
    if (out.changed) ui.invalidate();  // the track was declared before the number
    out.typing = typed.typing;
    return out;
}

VectorFieldResult vector_field(Ui& ui, std::string_view key, const VectorFieldProps& props) {
    VectorFieldResult out;
    const std::string id = ui.child_id(key);
    const int count = std::clamp(props.count, 2, 4);
    const Scale scale = scale_of(props.min, props.max, props.step, props.decimals);
    VectorState& s = ui.state_while_declared<VectorState>(id);
    if (ui.edit_retarget(id)) s = {};
    const Response response = ui.response(id);
    widget::note_response(out, response);

    out.values = props.values;
    out.linked = props.linkable && props.linked;
    if (props.linkable && ui.response(id + "/link").clicked()) {
        out.linked = !out.linked;
        out.linkChanged = true;
    }
    std::uint8_t mixed = std::uint8_t(props.mixed & ((1u << count) - 1u));
    for (int i = 0; i < count; ++i)
        if (!std::isfinite(out.values[std::size_t(i)])) mixed = std::uint8_t(mixed | (1u << i));

    const auto list = [count](const std::array<double, 4>& values, std::uint8_t differ) {
        Json json = Json::array();
        for (int i = 0; i < count; ++i) json.push_back(number_json(values[std::size_t(i)], (differ & (1u << i)) != 0));
        return json;
    };

    // A value given to the whole of it: each number of the list to its component, null leaves that one.
    if (response.setValue && response.setValue->is_array() && response.setValue->size() == std::size_t(count)) {
        const std::array<double, 4> before = out.values;
        const std::uint8_t beforeMixed = mixed;
        NumberStep set;
        for (int i = 0; i < count; ++i) {
            const Json& given = (*response.setValue)[std::size_t(i)];
            if (!given.is_number()) continue;
            const double to = props.limitsTyped ? scale.clamped(given.get<double>()) : given.get<double>();
            if (!std::isfinite(to)) continue;
            out.values[std::size_t(i)] = to;
            mixed = std::uint8_t(mixed & ~(1u << i));
            out.edited = std::uint8_t(out.edited | (1u << i));
            set.set = true;
        }
        report(ui, id, set, list(before, beforeMixed), list(out.values, mixed));
        note_step(out, set);
    }

    NodeDesc root;
    root.kind = "vectorField";
    root.role = Role::Group;
    root.name = props.name;
    widget::apply_common(root, props);
    // Each component needs room for a few figures.
    const float each = ui.theme().size(Size::Field) * 0.375f;
    // One that grows takes the room there is: a column narrower than the natural width does not shrink a width.
    if (root.layout.width == kAuto && root.layout.grow <= 0.0f)
        root.layout.width = std::max(ui.theme().size(Size::Field),
                                     each * float(count) + (props.linkable ? ui.theme().size(Size::Control) : 0.0f));
    if (root.layout.minWidth == kAuto) root.layout.minWidth = 0.0f;
    root.value = list(out.values, mixed);
    root.input.set = root.input.hover = true;
    root.layout.direction = Direction::Row;
    root.layout.align = Align::Start;
    root.layout.gap = Space::X4;
    out.node = ui.open(key, root);

    for (int i = 0; i < count; ++i) {
        const std::size_t at = std::size_t(i);
        const std::uint8_t bit = std::uint8_t(1u << i);

        NodeDesc axis;
        axis.kind = "text";
        axis.text = literal_text(std::string(kAxisNames[at]));
        axis.decor.ink = ColorRole::TextDim;
        axis.look.font = FontStep::Small;
        axis.layout.height = ui.theme().size(Size::Control);
        axis.layout.shrink = 0.0f;
        ui.leaf(std::string(kAxisKeys[at]) + "Name", axis);

        Box box;
        box.name = literal_text(std::string(kAxisNames[at]));
        box.value = out.values[at];
        box.mixed = (mixed & bit) != 0;
        box.scale = scale;
        box.unit = &props.unit;
        box.enabled = props.enabled;
        box.limitsTyped = props.limitsTyped;
        box.returnTo = id + "/" + std::string(kAxisKeys[at]);
        NodeDesc number;
        number.kind = "vectorNumber";
        number.role = Role::TextField;
        number.name = box.name;
        number.layout.width = each;  // what it would like: in less room every component gives up the same
        number.layout.grow = 1.0f;
        number.layout.minWidth = 0.0f;
        const std::array<double, 4> before = out.values;
        const std::uint8_t beforeMixed = mixed;
        WidgetResult part;
        const NumberStep step = number_box(ui, kAxisKeys[at], box, std::move(number), part);
        out.clicked = out.clicked || part.clicked;
        out.hovered = out.hovered || part.hovered;
        out.focused = out.focused || part.focused;
        if (!step.edited() && !step.committed && !step.cancelled) continue;

        if (step.began) {
            s.start = before;
            s.startMixed = beforeMixed;
        }
        // Where the others come from: the values at the start of the drag, or those of just before a single change.
        const bool single = step.set;
        const std::array<double, 4>& from = single ? before : s.start;
        const std::uint8_t fromMixed = single ? beforeMixed : s.startMixed;
        out.values[at] = step.value;
        mixed = step.mixed ? std::uint8_t(mixed | bit) : std::uint8_t(mixed & ~bit);
        out.edited = std::uint8_t(out.edited | bit);
        if (out.linked && (fromMixed & bit) == 0) {
            for (int j = 0; j < count; ++j) {
                const std::size_t other = std::size_t(j);
                if (j == i || (fromMixed & (1u << j)) != 0) continue;
                double to = from[other];
                if (from[at] != 0.0)
                    to = from[other] * (step.value / from[at]);
                else if (from[other] == 0.0)
                    to = step.value;
                // At the value it started from, exactly what it was.
                if (step.value == from[at]) to = from[other];
                if (to != from[other]) to = scale.clamped(scale.rounded(to));
                if (!std::isfinite(to)) to = from[other];  // the proportion left the numbers there are
                if (to != out.values[other]) out.edited = std::uint8_t(out.edited | (1u << j));
                out.values[other] = to;
            }
        }
        if (step.cancelled) {
            out.values = s.start;
            mixed = s.startMixed;
        }
        report(ui, id, step, list(from, fromMixed), list(out.values, mixed));
        note_step(out, step);
        ui.invalidate();  // the components before this one were declared with what they had
    }

    if (props.linkable) {
        NodeDesc link;
        link.kind = "button";
        link.role = Role::Toggle;
        link.name = "toolui.link"_k;
        link.tooltip = "toolui.link"_k;
        link.value = out.linked;
        link.selected = out.linked;
        link.layout.width = link.layout.height = ui.theme().size(Size::Control);
        link.layout.shrink = 0.0f;
        link.input.click = link.input.focus = link.input.hover = true;
        link.decor.skin = Skin::Toggle;
        link.decor.icon = Icon::Link;
        link.decor.ring = true;
        ui.leaf("link", link);
    }
    ui.close();
    return out;
}

// ---- From data ------------------------------------------------------------------------------------------------------

namespace {

constexpr double kMostData = 1.0e15;

struct Held {
    double value = 0.0;
    bool mixed = false;
    bool operator==(const Held&) const = default;
};

struct HeldVector {
    std::array<double, 4> values{};
    std::uint8_t mixed = 0;
    bool linked = false;
    bool operator==(const HeldVector&) const = default;
};

template <class Props>
void number_props(Props& props, const DataNode& node) {
    props.name = node.name;
    props.step = widget::number_prop(node.props, "step", 0.0);
    props.decimals = int(std::clamp(widget::number_prop(node.props, "decimals", -1.0), -1.0, 9.0));
    props.unit = widget::text_prop(node.props, "unit");
    widget::common_from_data(props, node);
}

void declare_number_field(DataNode& node) {
    NumberFieldProps props;
    number_props(props, node);
    props.min = widget::number_prop(node.props, "min", props.min);
    props.max = widget::number_prop(node.props, "max", props.max);
    Held& held = widget::data_value(
        node.ui, node.ui.child_id(node.key),
        Held{widget::number_prop(node.props, "value", 0.0), widget::bool_prop(node.props, "mixed", false)});
    props.value = held.value;
    props.mixed = held.mixed;
    const NumberFieldResult result = number_field(node.ui, node.key, props);
    held.value = result.value;
    if (result.changed && !result.cancelled) held.mixed = false;
}

void declare_slider(DataNode& node) {
    SliderProps props;
    number_props(props, node);
    props.min = widget::number_prop(node.props, "min", 0.0);
    props.max = widget::number_prop(node.props, "max", 1.0);
    if (node.props.contains("reset")) props.reset = widget::number_prop(node.props, "reset", 0.0);
    Held& held = widget::data_value(
        node.ui, node.ui.child_id(node.key),
        Held{widget::number_prop(node.props, "value", props.min), widget::bool_prop(node.props, "mixed", false)});
    props.value = held.value;
    props.mixed = held.mixed;
    const NumberFieldResult result = slider(node.ui, node.key, props);
    held.value = result.value;
    if (result.changed && !result.cancelled) held.mixed = false;
}

void declare_vector_field(DataNode& node) {
    VectorFieldProps props;
    number_props(props, node);
    props.min = widget::number_prop(node.props, "min", props.min);
    props.max = widget::number_prop(node.props, "max", props.max);
    props.linkable = widget::bool_prop(node.props, "linkable", false);
    HeldVector given;
    given.linked = widget::bool_prop(node.props, "linked", false);
    props.count = 3;
    if (const auto it = node.props.find("value"); it != node.props.end() && it->is_array()) {
        props.count = int(std::min<std::size_t>(it->size(), 4));
        for (std::size_t i = 0; i < std::size_t(props.count); ++i) {
            if ((*it)[i].is_number())
                given.values[i] = (*it)[i].template get<double>();
            else
                given.mixed = std::uint8_t(given.mixed | (1u << i));
        }
    }
    HeldVector& held = widget::data_value(node.ui, node.ui.child_id(node.key), given);
    props.values = held.values;
    props.mixed = held.mixed;
    props.linked = held.linked;
    const VectorFieldResult result = vector_field(node.ui, node.key, props);
    held.values = result.values;
    held.linked = result.linked;
    if (result.changed && !result.cancelled) held.mixed = std::uint8_t(held.mixed & ~result.edited);
}

}  // namespace

void widget::add_number_kinds(KindTable& table) {
    const PropSpec step{
        "step", PropType::Number, 0, kMostData, "", "0", "The grid of a drag and what an arrow moves by."};
    const PropSpec decimals{"decimals",
                            PropType::Integer,
                            -1,
                            9,
                            "",
                            "-1",
                            "Digits after the point; -1: 3, or more for a finer step or range."};
    const PropSpec unit{"unit", PropType::String, 0, 0, "", "", "Written after the number: \"px\", \"s\"."};
    const PropSpec min{"min", PropType::Number, -kMostData, kMostData, "", "", "The least it takes."};
    const PropSpec max{"max", PropType::Number, -kMostData, kMostData, "", "", "The most it takes."};
    const PropSpec mixed{"mixed", PropType::Bool, 0, 0, "", "false", "A dash: the selected objects differ."};
    table.add(widget::widget_kind("numberField", Role::TextField, false,
                                  {{"value", PropType::Number, -kMostData, kMostData, "", "0", "What it holds."},
                                   mixed,
                                   min,
                                   max,
                                   step,
                                   decimals,
                                   unit},
                                  "A number that is dragged or typed, called by its \"name\".", declare_number_field));
    table.add(widget::widget_kind(
        "slider", Role::Slider, false,
        {{"value", PropType::Number, -kMostData, kMostData, "", "", "What it holds; the least when not given."},
         mixed,
         {"min", PropType::Number, -kMostData, kMostData, "", "0", "The left end of the track."},
         {"max", PropType::Number, -kMostData, kMostData, "", "1", "The right end of the track."},
         step,
         decimals,
         unit,
         {"reset", PropType::Number, -kMostData, kMostData, "", "", "What a double click on the track brings back."}},
        "A number between two ends, on a track with the number beside it.", declare_slider));
    table.add(widget::widget_kind(
        "vectorField", Role::Group, false,
        {{"value", PropType::Numbers, -kMostData, kMostData, "", "[0, 0, 0]",
          "Two to four numbers; null is a mixed one."},
         min,
         max,
         step,
         decimals,
         unit,
         {"linkable", PropType::Bool, 0, 0, "", "false", "A button that keeps the proportion between them."},
         {"linked", PropType::Bool, 0, 0, "", "false", "That button is on."}},
        "Two to four numbers in a row.", declare_vector_field));
}

}  // namespace fa::toolui
