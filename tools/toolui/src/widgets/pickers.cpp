// The colour field and its picker (fa/toolui/widgets/pickers.h).
#include "fa/toolui/widgets/pickers.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <memory>
#include <utility>

#include "fa/core/image_float.h"
#include "fa/core/json.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/menus.h"
#include "widgets/overlay.h"
#include "widgets/pickers_shared.h"
#include "widgets/widget.h"

namespace fa::toolui {

namespace {

float unit(float v) { return v > 0.0f ? std::min(v, 1.0f) : 0.0f; }  // NaN is 0
float finite_or_0(float v) { return std::isfinite(v) ? v : 0.0f; }

// The transfer functions of sRGB, also past 1 (core's cut there).
float to_linear(float v) {
    if (!(v > 0.0f)) return 0.0f;
    return v <= 0.04045f ? v / 12.92f : std::pow((v + 0.055f) / 1.055f, 2.4f);
}
float to_stored(float v) {
    if (!(v > 0.0f)) return 0.0f;
    return v <= 0.0031308f ? v * 12.92f : 1.055f * std::pow(v, 1.0f / 2.4f) - 0.055f;
}

constexpr float kMaxStops = 10.0f;

int byte_of(float v) { return int(std::lround(unit(v) * 255.0f)); }

int nibble(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

bool near_color(const Color& a, const Color& b) {
    return std::abs(a.r - b.r) < 1e-3f && std::abs(a.g - b.g) < 1e-3f && std::abs(a.b - b.b) < 1e-3f &&
           std::abs(a.a - b.a) < 1e-3f;
}

// Whether the picker made another colour, however little: a step of the arrows with Shift is under near_color's.
bool other_color(const Color& a, const Color& b) {
    return std::abs(a.r - b.r) > 1e-5f || std::abs(a.g - b.g) > 1e-5f || std::abs(a.b - b.b) > 1e-5f ||
           std::abs(a.a - b.a) > 1e-5f;
}

// What the registry shows; the edits carry the exact colour (color_json), which 8 bits would not.
Json color_value(const Color& c) { return Json(color_to_hex(c, c.a < 1.0f)); }

struct Recent {
    std::vector<Color> colors;
};

struct Drop {
    Ui* ui = nullptr;
    std::optional<Color> color;
    bool done = false;
};

struct PickerState {
    bool open = false, editing = false, seeded = false;
    bool dropping = false, hexError = false;
    Color opened, made;  // the value when the picker opened, and the one it last gave
    Hsv hsv;
    float alpha = 1.0f, stops = 0.0f;
    int mode = 0;  // 0: red, green, blue; 1: hue, saturation, value
    Vec2 cursor;   // of the dropper, pixels of the framebuffer
    std::shared_ptr<Drop> drop;
};

// What the picker is on: state plus what the props say about it.
struct Picker {
    Ui& ui;
    const ColorFieldProps& props;
    PickerState& s;
    bool changed = false;

    Color base() const { return hsv_to_rgb(s.hsv, s.alpha); }
    Color value() const { return join_hdr(base(), props.hdr ? s.stops : 0.0f, props.linearLight); }

    void apply() {
        s.made = value();
        changed = true;
    }
    void set_hsv(const Hsv& to) {
        s.hsv = to;
        apply();
    }
    // From a colour not brighter than white; a grey keeps the hue it had, black also its saturation.
    void set_base(const Color& to) {
        Hsv next = rgb_to_hsv(to);
        if (next.v <= 0.0f) next.s = s.hsv.s;
        if (next.s <= 0.0f || next.v <= 0.0f) next.h = s.hsv.h;
        set_hsv(next);
    }
    void reseed(const Color& value) {
        HdrColor split{{unit(value.r), unit(value.g), unit(value.b), 1.0f}, 0.0f};
        if (props.hdr) split = split_hdr(value, props.linearLight);
        Hsv next = rgb_to_hsv(split.base);
        if (s.seeded && (next.s <= 0.0f || next.v <= 0.0f)) next.h = s.hsv.h;
        if (s.seeded && next.v <= 0.0f) next.s = s.hsv.s;
        s.hsv = next;
        s.stops = split.stops;
        s.alpha = unit(value.a);
        s.made = value;
        s.seeded = true;
    }
    // A colour chosen whole: from the palette, the last used, the dropper or typed.
    void choose(const Color& color, bool withAlpha) {
        if (withAlpha && props.alpha) s.alpha = unit(color.a);
        HdrColor split{{unit(color.r), unit(color.g), unit(color.b), 1.0f}, s.stops};
        if (props.hdr && std::max({color.r, color.g, color.b}) > 1.0f)
            split = split_hdr(color, props.linearLight);
        else if (props.hdr && withAlpha)
            split.stops = 0.0f;
        s.stops = split.stops;
        set_base(split.base);
    }
};

std::array<float, 8> what_of(float a, float b = 0.0f, float c = 0.0f, float d = 0.0f, float e = 0.0f, float f = 0.0f) {
    return {a, b, c, d, e, f, 0.0f, 0.0f};
}

// The square of saturation (across) and value (up).
void square(Picker& p, std::string_view key) {
    Ui& ui = p.ui;
    const std::string id = ui.child_id(key);
    Vec2 at{p.s.hsv.s, 1.0f - p.s.hsv.v};
    const widget::PadMove move = widget::pad_input(ui, id, at, false, 0.01f);
    if (move.moved) p.set_hsv({p.s.hsv.h, at.x, 1.0f - at.y});

    NodeDesc pad = widget::pad_desc("toolui.color.square"_k, ui.theme().size(Size::Field));
    pad.value = color_to_hex(p.base(), false);
    pad.canvas = widget::picture(ui, id, what_of(p.s.hsv.h, p.s.hsv.s, p.s.hsv.v), [&](Canvas& c, float w, float h) {
        const Color hue = hsv_to_rgb({p.s.hsv.h, 1.0f, 1.0f}), white = Color::white();
        const Color black{0.0f, 0.0f, 0.0f, 1.0f}, clear{0.0f, 0.0f, 0.0f, 0.0f};
        const std::array<Vec2, 4> all{Vec2{0.0f, 0.0f}, Vec2{w, 0.0f}, Vec2{w, h}, Vec2{0.0f, h}};
        c.quads.push_back({all, {white, hue, hue, white}});
        c.quads.push_back({all, {clear, clear, black, black}});
        widget::knob(c, ui.theme(), {p.s.hsv.s * w, (1.0f - p.s.hsv.v) * h},
                     0.5f * ui.theme().size(Size::Grip) * ui.scale() + 3.0f * ui.scale(), p.base().with_alpha(1.0f));
    });
    ui.leaf(key, pad);
}

// One ramp: `stops` colours along it at equal distances, the knob at `at`. True when it moved.
template <class ColorAtPlace>
bool ramp(Picker& p, std::string_view key, const Text& name, float& at, int stops, bool checked,
          const std::array<float, 8>& what, const Json& value, float step, ColorAtPlace&& color) {
    Ui& ui = p.ui;
    const std::string id = ui.child_id(key);
    Vec2 place{at, 0.0f};
    const widget::PadMove move = widget::pad_input(ui, id, place, true, step);
    if (move.moved) at = place.x;
    NodeDesc pad = widget::pad_desc(name, ui.theme().size(Size::Box));
    pad.value = value;
    pad.layout.grow = 1.0f;
    pad.layout.minWidth = 0.0f;
    std::array<float, 8> made = what;
    made[7] = at;
    pad.canvas = widget::picture(ui, id, made, [&](Canvas& c, float w, float h) {
        const float inset = std::round(2.0f * ui.scale());
        const Rect strip{0.0f, inset, w, h - 2.0f * inset};
        if (checked) widget::checkers(c, ui.theme(), ui.scale(), strip);
        for (int i = 0; i + 1 < stops; ++i) {
            const float from = float(i) / float(stops - 1), to = float(i + 1) / float(stops - 1);
            const Color a = color(from), b = color(to);
            const float x0 = from * w, x1 = to * w, y0 = strip.y, y1 = strip.y + strip.h;
            c.quads.push_back({{Vec2{x0, y0}, Vec2{x1, y0}, Vec2{x1, y1}, Vec2{x0, y1}}, {a, b, b, a}});
        }
        widget::knob(c, ui.theme(), {at * w, 0.5f * h}, 0.5f * h, color(at).with_alpha(1.0f));
    });
    ui.leaf(key, pad);
    return move.moved;
}

// A ramp with its number: `value` from 0 to `top`.
template <class ColorAtPlace>
bool channel(Picker& p, std::string_view key, const Text& name, float& value, float top, int stops, bool checked,
             const std::array<float, 8>& what, ColorAtPlace&& color) {
    Ui& ui = p.ui;
    Layout line;
    line.direction = Direction::Row;
    line.align = Align::Center;
    line.gap = Space::X8;
    ui.row(key, line);
    TextLook look;
    Layout letter;
    letter.width = ui.theme().size(Size::Control);
    letter.shrink = 0.0f;
    ui.text("name", name, look, letter);
    float at = value / top;
    bool moved = false;
    const double shown = std::round(double(value));
    if (ramp(p, "ramp", name, at, stops, checked, what, Json(shown), 1.0f / top, color)) {
        value = std::round(at * top);
        moved = true;
    }
    NumberFieldProps number;
    number.name = name;
    number.value = moved ? std::round(double(value)) : shown;
    number.min = 0.0;
    number.max = double(top);
    number.step = 1.0;
    number.decimals = 0;
    number.reportsEdits = false;
    number.layout.width = ui.theme().size(Size::Field) * 0.4f;
    number.layout.shrink = 0.0f;
    const NumberFieldResult typed = number_field(ui, "number", number);
    if (typed.changed) {
        value = float(std::clamp(typed.value, 0.0, double(top)));
        moved = true;
    }
    ui.close();
    return moved;
}

// A square of one colour that is pressed: of the palette and of the last used.
bool swatch(Picker& p, std::string_view key, const Color& color, const Text& name) {
    Ui& ui = p.ui;
    const std::string id = ui.child_id(key);
    const bool pressed = ui.response(id).clicked();
    NodeDesc box;
    box.kind = "colorSwatch";
    box.role = Role::Button;
    box.name = name.empty() ? literal_text(color_to_hex(color, color.a < 1.0f)) : name;
    box.tooltip = box.name;
    box.value = color_value(color);
    box.layout.width = box.layout.height = ui.theme().size(Size::Box) + 4.0f;
    box.layout.shrink = 0.0f;
    box.input.click = box.input.focus = box.input.hover = true;
    box.decor.ring = true;
    box.canvas = widget::picture(ui, id, what_of(color.r, color.g, color.b, color.a), [&](Canvas& c, float w, float h) {
        const Rect all{1.0f, 1.0f, w - 2.0f, h - 2.0f};
        if (color.a < 1.0f) widget::checkers(c, ui.theme(), ui.scale(), all);
        c.under.push_back({all, color, 0.0f});
    });
    ui.leaf(key, box);
    return pressed;
}

void swatch_rows(Picker& p, std::string_view key, const Text& title, const std::vector<PaletteColor>* palette,
                 const std::vector<Color>* plain) {
    Ui& ui = p.ui;
    const std::size_t count = std::min(palette ? palette->size() : plain->size(), kMaxPaletteColors);
    if (count == 0) return;
    Layout all;
    all.direction = Direction::Column;
    all.gap = Space::X4;
    ui.column(key, all, title);
    TextLook look;
    look.font = FontStep::Small;
    ui.text("title", title, look);
    constexpr std::size_t kInRow = 10;
    for (std::size_t first = 0; first < count; first += kInRow) {
        Layout line;
        line.direction = Direction::Row;
        line.gap = Space::X4;
        ui.row("row" + std::to_string(first / kInRow), line);
        for (std::size_t i = first; i < std::min(count, first + kInRow); ++i) {
            const Color color = palette ? (*palette)[i].color : (*plain)[i];
            if (swatch(p, "c" + std::to_string(i), color, palette ? (*palette)[i].name : Text())) p.choose(color, true);
        }
        ui.close();
    }
    ui.close();
}

// The node over the whole window that takes the press, or Enter at a cursor moved with the arrows.
void dropper_catcher(Picker& p) {
    Ui& ui = p.ui;
    PickerState& s = p.s;
    const std::string id = ui.child_id("catcher");
    const Response response = ui.response(id);
    const DrawSize frame = ui.frame_size();
    const float scale = ui.scale();
    const float width = float(frame.width), height = float(frame.height);
    std::optional<Vec2> picked;
    bool pressed = false, gaveUp = false;
    for (const FieldInput& input : response.input) {
        if (input.kind == FieldInput::Kind::Press) {
            picked = input.at * scale;
            pressed = true;
        } else if (input.kind == FieldInput::Kind::Key) {
            const float by = (input.modifiers & mods::kShift) != 0 ? 10.0f : 1.0f;
            if (input.key == UiKey::Left) s.cursor.x -= by;
            if (input.key == UiKey::Right) s.cursor.x += by;
            if (input.key == UiKey::Up) s.cursor.y -= by;
            if (input.key == UiKey::Down) s.cursor.y += by;
            if (input.key == UiKey::Escape) gaveUp = true;
        }
    }
    s.cursor = {std::clamp(s.cursor.x, 0.0f, std::max(0.0f, width - 1.0f)),
                std::clamp(s.cursor.y, 0.0f, std::max(0.0f, height - 1.0f))};
    if (!pressed && response.clicked()) picked = s.cursor;
    if (picked || gaveUp) {
        s.dropping = false;
        if (picked && p.props.dropper) {
            s.drop = std::make_shared<Drop>();
            s.drop->ui = &ui;
            p.props.dropper(*picked, [weak = std::weak_ptr<Drop>(s.drop)](std::optional<Color> color) {
                const std::shared_ptr<Drop> drop = weak.lock();
                if (!drop || drop->done) return;
                drop->color = color;
                drop->done = true;
                drop->ui->invalidate();
            });
        }
        ui.invalidate();
        return;
    }
    Overlay where;
    where.rect = Rect{0.0f, 0.0f, width, height};
    where.side = Side::Center;
    NodeDesc cover;
    cover.kind = "colorDropper";
    cover.role = Role::Button;
    cover.name = "toolui.color.picking"_k;
    cover.value = Json::array({std::lround(s.cursor.x), std::lround(s.cursor.y)});
    cover.overlay = where;
    cover.layout.width = width / scale;
    cover.layout.height = height / scale;
    cover.input.click = cover.input.focus = cover.input.hover = cover.input.presses = true;
    cover.input.arrows = cover.input.escape = true;
    const Vec2 cursor = s.cursor;
    cover.canvas = widget::picture(ui, id, what_of(cursor.x, cursor.y), [&](Canvas& c, float w, float h) {
        const Color ink = ui.theme().color(ColorRole::Text), back = ui.theme().color(ColorRole::Sunken);
        const float arm = 8.0f * scale, line = std::max(1.0f, scale);
        const float x = std::min(cursor.x, w), y = std::min(cursor.y, h);
        c.over.push_back({{x - arm, y - line, 2.0f * arm, 2.0f * line}, back, 0.0f});
        c.over.push_back({{x - line, y - arm, 2.0f * line, 2.0f * arm}, back, 0.0f});
        c.over.push_back({{x - arm, y, 2.0f * arm, line}, ink, 0.0f});
        c.over.push_back({{x, y - arm, line, 2.0f * arm}, ink, 0.0f});
    });
    ui.leaf("catcher", cover);
}

std::string three(double v) {
    const long long n = std::llround(std::max(0.0, std::min(v, 1.0e6)) * 1000.0);
    const std::string decimals = std::to_string(1000 + n % 1000);
    return std::to_string(n / 1000) + "." + decimals.substr(1);
}

void picker_content(Picker& p) {
    Ui& ui = p.ui;
    PickerState& s = p.s;
    const ColorFieldProps& props = p.props;

    square(p, "square");
    float hue = s.hsv.h;
    if (ramp(p, "hue", "toolui.color.hue"_k, hue, 7, false, what_of(0.0f), Json(std::lround(double(s.hsv.h) * 360.0)),
             1.0f / 360.0f, [](float t) { return hsv_to_rgb({t >= 1.0f ? 0.0f : t, 1.0f, 1.0f}); }))
        p.set_hsv({std::min(hue, 0.99999f), s.hsv.s, s.hsv.v});

    ChoiceProps modes;
    modes.name = "toolui.color.sliders"_k;
    modes.choices = {Choice{"rgb", "toolui.color.rgb"_k}, Choice{"hsv", "toolui.color.hsv"_k}};
    modes.value = s.mode == 0 ? "rgb" : "hsv";
    modes.reportsEdits = false;
    const ChoiceResult mode = segmented(ui, "mode", modes);
    if (mode.changed) s.mode = mode.value == "hsv" ? 1 : 0;

    if (s.mode == 0) {
        const std::array<std::pair<const char*, Text>, 3> names{
            {{"r", "toolui.color.red"_k}, {"g", "toolui.color.green"_k}, {"b", "toolui.color.blue"_k}}};
        for (int i = 0; i < 3; ++i) {
            const Color base = p.base();
            const std::array<float, 3> now{base.r, base.g, base.b};
            float value = now[std::size_t(i)] * 255.0f;
            const auto with = [&](float t) {
                std::array<float, 3> c = now;
                c[std::size_t(i)] = t;
                return Color{c[0], c[1], c[2], 1.0f};
            };
            if (channel(p, names[std::size_t(i)].first, names[std::size_t(i)].second, value, 255.0f, 2, false,
                        what_of(i == 0 ? 0.0f : base.r, i == 1 ? 0.0f : base.g, i == 2 ? 0.0f : base.b), with)) {
                const Color to = with(value / 255.0f);
                p.set_base({to.r, to.g, to.b, s.alpha});
            }
        }
    } else {
        float h = s.hsv.h * 360.0f;
        if (channel(p, "h", "toolui.color.hueShort"_k, h, 360.0f, 7, false, what_of(s.hsv.s, s.hsv.v),
                    [&](float t) { return hsv_to_rgb({t >= 1.0f ? 0.0f : t, s.hsv.s, s.hsv.v}); }))
            p.set_hsv({std::min(h / 360.0f, 0.99999f), s.hsv.s, s.hsv.v});
        float sat = s.hsv.s * 100.0f;
        if (channel(p, "s", "toolui.color.saturation"_k, sat, 100.0f, 2, false, what_of(s.hsv.h, s.hsv.v),
                    [&](float t) { return hsv_to_rgb({s.hsv.h, t, s.hsv.v}); }))
            p.set_hsv({s.hsv.h, unit(sat / 100.0f), s.hsv.v});
        float val = s.hsv.v * 100.0f;
        if (channel(p, "v", "toolui.color.value"_k, val, 100.0f, 2, false, what_of(s.hsv.h, s.hsv.s),
                    [&](float t) { return hsv_to_rgb({s.hsv.h, s.hsv.s, t}); }))
            p.set_hsv({s.hsv.h, s.hsv.s, unit(val / 100.0f)});
    }
    if (props.alpha) {
        const Color solid = p.base().with_alpha(1.0f);
        float a = s.alpha * 255.0f;
        if (channel(p, "a", "toolui.color.alpha"_k, a, 255.0f, 2, true, what_of(solid.r, solid.g, solid.b),
                    [&](float t) { return solid.with_alpha(t); })) {
            s.alpha = unit(a / 255.0f);
            p.apply();
        }
    }
    if (props.hdr) {
        NumberFieldProps stops;
        stops.name = "toolui.color.intensity"_k;
        stops.value = double(s.stops);
        stops.min = 0.0;
        stops.max = double(kMaxStops);
        stops.step = 0.1;
        stops.decimals = 2;
        stops.reportsEdits = false;
        TextLook look;
        ui.text("stopsName", stops.name, look);
        const NumberFieldResult typed = number_field(ui, "stops", stops);
        if (typed.changed) {
            s.stops = float(std::clamp(typed.value, 0.0, double(kMaxStops)));
            p.apply();
        }
    }

    // ---- Hex, and what the numbers mean ---------------------------------------------------------------------------
    TextFieldProps hex;
    hex.name = "toolui.color.hex"_k;
    hex.value = color_to_hex(p.base(), props.alpha && s.alpha < 1.0f);
    hex.maxLength = 16;
    hex.reportsEdits = false;
    if (s.hexError) hex.error = "toolui.color.badHex"_k;
    const TextFieldResult typed = text_field(ui, "hex", hex);
    if (typed.submitted || typed.committed) {
        const std::optional<HexColor> given = color_from_hex(typed.value);
        const bool wrong = !given.has_value();
        if (wrong != s.hexError) ui.invalidate();
        s.hexError = wrong;
        if (given) p.choose(given->color, given->alpha);
    } else if (typed.cancelled && s.hexError) {
        s.hexError = false;
        ui.invalidate();
    }

    const Color stored = p.value();
    TextLook words;
    words.font = FontStep::Small;
    words.wrap = true;
    words.tabular = true;
    ui.text(
        "srgb",
        Text("toolui.color.srgb"_k, Json{{"r", byte_of(stored.r)}, {"g", byte_of(stored.g)}, {"b", byte_of(stored.b)}}),
        words);
    ui.text("linear",
            Text("toolui.color.linear"_k, Json{{"r", three(double(to_linear(stored.r)))},
                                               {"g", three(double(to_linear(stored.g)))},
                                               {"b", three(double(to_linear(stored.b)))}}),
            words);

    // ---- Before and after, the dropper, the palette and the last used ----------------------------------------------
    const std::string catcher = ui.child_id("catcher");
    Layout line;
    line.direction = Direction::Row;
    line.align = Align::Center;
    line.gap = Space::X8;
    ui.row("tools", line);
    TextLook quiet;
    quiet.font = FontStep::Small;
    ui.text("before", "toolui.color.previous"_k, quiet);
    if (swatch(p, "old", s.opened, "toolui.color.previous"_k)) p.choose(s.opened, true);
    if (props.dropper) {
        ButtonProps drop;
        drop.name = "toolui.color.dropper"_k;
        drop.enabled = !s.drop;
        if (s.drop) drop.reason = "toolui.color.waiting"_k;
        if (button(ui, "dropper", drop).clicked) {
            s.dropping = true;
            s.cursor = {float(ui.frame_size().width) * 0.5f, float(ui.frame_size().height) * 0.5f};
            ui.set_focus(catcher);
            ui.invalidate();
        }
    }
    ui.close();
    if (!props.palette.empty()) swatch_rows(p, "palette", "toolui.color.palette"_k, &props.palette, nullptr);
    const std::vector<Color>& recent = recent_colors(ui);
    if (!recent.empty()) swatch_rows(p, "recent", "toolui.recent"_k, nullptr, &recent);
    if (s.dropping) dropper_catcher(p);
}

}  // namespace

// ---- Colour arithmetic ----------------------------------------------------------------------------------------------

Hsv rgb_to_hsv(const Color& color) {
    const float r = finite_or_0(color.r), g = finite_or_0(color.g), b = finite_or_0(color.b);
    const float most = std::max({r, g, b}), least = std::min({r, g, b}), span = most - least;
    Hsv out;
    out.v = most;
    out.s = most > 0.0f ? span / most : 0.0f;
    if (span > 0.0f) {
        const float sixth = most == r ? (g - b) / span : most == g ? 2.0f + (b - r) / span : 4.0f + (r - g) / span;
        out.h = sixth / 6.0f;
        if (out.h < 0.0f) out.h += 1.0f;
    }
    return out;
}

Color hsv_to_rgb(const Hsv& hsv, float alpha) {
    const float h = (hsv.h - std::floor(hsv.h)) * 6.0f;
    const float s = unit(hsv.s), v = std::max(0.0f, finite_or_0(hsv.v));
    const auto part = [&](float n) {
        const float k = std::fmod(n + h, 6.0f);
        return v - v * s * unit(std::min(k, 4.0f - k));
    };
    return {part(5.0f), part(3.0f), part(1.0f), alpha};
}

std::string color_to_hex(const Color& color, bool alpha) {
    constexpr std::string_view kDigits = "0123456789abcdef";
    std::string out = "#";
    const std::array<float, 4> channels{color.r, color.g, color.b, color.a};
    for (std::size_t i = 0; i < (alpha ? 4u : 3u); ++i) {
        const int v = byte_of(channels[i]);
        out += kDigits[std::size_t(v >> 4)];
        out += kDigits[std::size_t(v & 15)];
    }
    return out;
}

std::optional<HexColor> color_from_hex(std::string_view text) {
    while (!text.empty() && (text.front() == ' ' || text.front() == '\t')) text.remove_prefix(1);
    while (!text.empty() && (text.back() == ' ' || text.back() == '\t')) text.remove_suffix(1);
    if (!text.empty() && text.front() == '#') text.remove_prefix(1);
    const std::size_t n = text.size();
    if (n != 3 && n != 4 && n != 6 && n != 8) return std::nullopt;
    const bool brief = n < 6;
    std::array<float, 4> channels{0.0f, 0.0f, 0.0f, 1.0f};
    for (std::size_t i = 0; i < (brief ? n : n / 2); ++i) {
        const int high = nibble(text[brief ? i : 2 * i]);
        const int low = brief ? high : nibble(text[2 * i + 1]);
        if (high < 0 || low < 0) return std::nullopt;
        channels[i] = float(high * 16 + low) / 255.0f;
    }
    return HexColor{{channels[0], channels[1], channels[2], channels[3]}, n == 4 || n == 8};
}

HdrColor split_hdr(const Color& color, bool linearLight) {
    std::array<float, 3> c{std::max(0.0f, finite_or_0(color.r)), std::max(0.0f, finite_or_0(color.g)),
                           std::max(0.0f, finite_or_0(color.b))};
    HdrColor out{{c[0], c[1], c[2], color.a}, 0.0f};
    float most = std::max({c[0], c[1], c[2]});
    if (most <= 1.0f) return out;
    if (linearLight) {
        for (float& v : c) v = to_linear(v);
        most = to_linear(most);
    }
    out.stops = std::min(std::log2(most), kMaxStops);
    const float gain = std::exp2(out.stops);
    for (float& v : c) v = linearLight ? to_stored(v / gain) : v / gain;
    out.base = {unit(c[0]), unit(c[1]), unit(c[2]), color.a};
    return out;
}

Color join_hdr(const Color& base, float stops, bool linearLight) {
    if (!(stops > 0.0f)) return base;
    const float gain = std::exp2(std::min(stops, kMaxStops));
    const auto lit = [&](float v) { return linearLight ? to_stored(to_linear(v) * gain) : v * gain; };
    return {lit(base.r), lit(base.g), lit(base.b), base.a};
}

std::vector<Color>& recent_colors(Ui& ui) {
    constexpr std::string_view kId = "toolui.colors.recent";
    ui.keep(kId);
    return ui.state<Recent>(kId).colors;
}

// ---- The widget -----------------------------------------------------------------------------------------------------

ColorFieldResult color_field(Ui& ui, std::string_view key, const ColorFieldProps& props) {
    ColorFieldResult out;
    const std::string id = ui.child_id(key);
    PickerState& s = ui.state_while_declared<PickerState>(id);
    Picker p{ui, props, s};
    const Color value = widget::finite_color(props.value);

    const Response response = ui.response(id);
    const std::string popId = ui.child_id(std::string(key) + "-picker");
    const Response popup = ui.response(popId);

    const auto change = [&](const Color& to) {
        out.changed = true;
        if (!props.reportsEdits) return;
        if (!s.editing) ui.edit_begin(id, widget::color_json(s.opened));
        s.editing = true;
        ui.edit_change(id, widget::color_json(to));
    };
    const auto close = [&](bool escaped) {
        s.open = s.dropping = s.hexError = false;
        s.drop.reset();
        const bool other = other_color(s.made, s.opened);
        if (escaped) {
            if (other) {
                out.changed = out.cancelled = true;
                p.reseed(s.opened);
            }
            if (s.editing) ui.edit_cancel(id);
        } else if (other) {
            out.committed = true;
            widget::remember_color(ui, s.made);
            if (s.editing) ui.edit_commit(id, widget::color_json(s.made));
        } else if (s.editing) {
            ui.edit_cancel(id);
        }
        s.editing = false;
    };

    // Whether the host holds something else than it was last given. Asked before a dismissed picker closes, which
    // chooses what was done in it: a press outside may have brought both, and an Escape changes what was given.
    const bool other = !s.seeded || !(near_color(value, s.made) || near_color(value, widget::in_bytes(s.made)));
    if (s.open && popup.dismissed) close(popup.escaped);
    if (other) {
        p.reseed(value);
        if (s.open) {  // another value while open (an undo, another selection): the edit was of the one before
            if (s.editing) ui.edit_cancel(id, widget::color_json(value));
            s.editing = s.hexError = false;
            s.opened = value;
            s.drop.reset();
        }
    }
    const Color before = s.made;

    bool toggled = false;
    if (response.clicked() && props.enabled) {
        if (s.open) {
            close(false);
        } else {
            s.open = true;
            s.opened = s.made;
            toggled = true;
        }
    }
    if (s.open && (!props.enabled || !props.shown)) close(false);
    if (Color given; response.setValue && props.enabled && widget::color_of(*response.setValue, given)) {
        if (!props.alpha) given.a = s.alpha;
        s.opened = s.open ? s.opened : s.made;
        const Color was = s.made;
        p.choose(given, true);
        if (s.open) {
            change(s.made);
        } else if (other_color(was, s.made)) {
            out.changed = out.committed = true;
            widget::remember_color(ui, s.made);
            if (props.reportsEdits) ui.edit_set(id, widget::color_json(was), widget::color_json(s.made));
        }
    }
    if (s.drop && s.drop->done) {
        const std::optional<Color> picked = s.drop->color;
        s.drop.reset();
        if (picked && s.open) {
            const Color was = s.made, clean = widget::finite_color(*picked);
            p.choose({clean.r, clean.g, clean.b, s.alpha}, false);
            if (other_color(was, s.made)) {
                change(s.made);
                ui.invalidate();
            }
        }
    }

    // ---- The field --------------------------------------------------------------------------------------------------
    NodeDesc field;
    field.kind = "colorField";
    field.role = Role::ComboBox;
    field.name = props.name;
    field.value = color_value(s.made);
    widget::apply_common(field, props);
    field.input.click = field.input.focus = field.input.hover = true;
    field.input.set = true;
    field.decor.skin = Skin::Field;
    field.decor.ring = true;
    field.layout.direction = Direction::Row;
    field.layout.align = Align::Center;
    field.layout.gap = Space::X8;
    field.layout.paddingX = Space::X6;
    if (field.layout.width == kAuto && field.layout.grow == 0.0f) field.layout.width = ui.theme().size(Size::Field);
    field.layout.height = ui.theme().size(Size::Control);
    out.node = ui.open(key, field);
    {
        NodeDesc sample;
        sample.kind = "colorSample";
        sample.layout.width = ui.theme().size(Size::Switch);
        sample.layout.height = ui.theme().size(Size::Box);
        sample.layout.shrink = 0.0f;
        const Color shown = s.made;
        sample.canvas = widget::picture(
            ui, ui.child_id("sample"), what_of(shown.r, shown.g, shown.b, shown.a), [&](Canvas& c, float w, float h) {
                const Rect all{0.0f, 0.0f, w, h};
                if (shown.a < 1.0f) widget::checkers(c, ui.theme(), ui.scale(), all);
                c.under.push_back({{0.0f, 0.0f, w * 0.5f, h}, shown.with_alpha(1.0f), 0.0f});
                c.under.push_back({{w * 0.5f, 0.0f, w * 0.5f, h}, shown, 0.0f});
            });
        ui.leaf("sample", sample);
        TextLook look;
        look.tabular = true;
        Layout grow;
        grow.grow = 1.0f;
        grow.minWidth = 0.0f;
        std::string shownText = color_to_hex(s.made, props.alpha && s.made.a < 1.0f);
        const float stops = props.hdr ? split_hdr(s.made, props.linearLight).stops : 0.0f;
        if (stops > 0.0f) shownText += " +" + three(double(stops)).substr(0, three(double(stops)).size() - 1);
        ui.text("hex", literal_text(shownText), look, grow);
    }
    ui.close();
    widget::note_response(out, response);

    // ---- The picker -------------------------------------------------------------------------------------------------
    if (s.open) {
        PopoverProps pop;
        pop.name = props.name.empty() ? Text("toolui.color.color"_k) : props.name;
        pop.anchor = id;
        pop.layout.width = ui.theme().size(Size::Field) * 1.6f;
        const PopoverResult panel = popover_begin(ui, std::string(key) + "-picker", pop);
        if (panel.node != kNoNode) {
            const Color start = s.made;
            picker_content(p);
            if (p.changed && other_color(s.made, start)) {
                change(s.made);
                ui.invalidate();  // the field and what was declared before the change show the old colour
            }
        }
        popover_end(ui, panel);
        if (toggled) ui.invalidate();
    } else if (out.changed || !near_color(before, s.made)) {
        ui.invalidate();
    }
    out.open = s.open;
    out.picking = s.dropping;
    out.value = s.made;
    return out;
}

// ---- What the pads share ----------------------------------------------------------------------------------------------

namespace widget {

Color finite_color(const Color& color) {
    return {finite_or_0(color.r), finite_or_0(color.g), finite_or_0(color.b), finite_or_0(color.a)};
}

Json color_json(const Color& color) {
    const Json channels = to_json(color);
    if (std::max({color.r, color.g, color.b, color.a}) <= 1.0f) return channels;
    return Json{{"r", channels[0]}, {"g", channels[1]}, {"b", channels[2]}, {"a", channels[3]}};
}

Json gradient_json(const Gradient& gradient) {
    Json out = Json::array();
    for (const GradientKey& k : gradient.keys) out.push_back(Json::array({to_json(k.t), color_json(k.color)}));
    return out;
}

bool color_of(const Json& value, Color& out) {
    Color read;
    if (!json_to(value, read, nullptr)) return false;
    const auto channel = [](float v) { return std::clamp(finite_or_0(v), 0.0f, 1.0e6f); };
    out = {channel(read.r), channel(read.g), channel(read.b), channel(read.a)};
    return true;
}

Color in_bytes(const Color& color) {
    const auto channel = [](float v) { return std::round(v * 255.0f) / 255.0f; };
    return {channel(color.r), channel(color.g), channel(color.b), channel(color.a)};
}

void remember_color(Ui& ui, const Color& color) {
    std::vector<Color>& recent = recent_colors(ui);
    std::erase_if(recent, [&](const Color& c) { return near_color(c, color); });
    recent.insert(recent.begin(), color);
    if (recent.size() > kRecentColors) recent.resize(kRecentColors);
}

void knob(Canvas& canvas, const Theme& theme, Vec2 centre, float radius, Color fill) {
    const auto disc = [&](float r, Color color) {
        if (r > 0.0f) canvas.over.push_back({{centre.x - r, centre.y - r, 2.0f * r, 2.0f * r}, color, r});
    };
    disc(radius, theme.color(ColorRole::Sunken));
    disc(radius - 1.5f, theme.color(ColorRole::Text));
    disc(radius - 3.5f, fill);
}

void checkers(Canvas& canvas, const Theme& theme, float scale, const Rect& rect) {
    canvas.checkers.push_back({rect, std::max(1.0f, std::round(theme.size(Size::Grip) * scale * 0.75f)),
                               theme.color(ColorRole::CheckerA), theme.color(ColorRole::CheckerB)});
}

PadMove pad_input(Ui& ui, const std::string& id, Vec2& at, bool flat, float step) {
    struct Held {
        Vec2 before;
    };
    PadMove out;
    const Response response = ui.response(id);
    const Rect rect = ui.last_rect(id);
    const Vec2 size{rect.w / ui.scale(), rect.h / ui.scale()};
    if (size.x <= 0.0f || size.y <= 0.0f) return out;
    Held& held = ui.state<Held>(id + "/~pad");
    const Vec2 was = at;
    const auto go = [&](Vec2 to) { at = {unit(to.x / size.x), flat ? was.y : unit(to.y / size.y)}; };
    for (const FieldInput& input : response.input) {
        if (input.kind == FieldInput::Kind::Press) {
            held.before = at;
            go(input.at);
        } else if (input.kind == FieldInput::Kind::Key) {
            const float by = (input.modifiers & mods::kShift) != 0 ? step * 0.1f : step;
            if (input.key == UiKey::Left) at.x = unit(at.x - by);
            if (input.key == UiKey::Right) at.x = unit(at.x + by);
            if (input.key == UiKey::Up) (flat ? at.x : at.y) = unit(flat ? at.x + by : at.y - by);
            if (input.key == UiKey::Down) (flat ? at.x : at.y) = unit(flat ? at.x - by : at.y + by);
            if (input.key == UiKey::Home) at.x = 0.0f;
            if (input.key == UiKey::End) at.x = 1.0f;
        }
    }
    if (response.dragCancelled) {
        at = held.before;
        out.cancelled = true;
    } else if (response.dragging || response.dragEnded) {
        go(response.pointer);
    }
    out.ended = response.dragEnded || response.dragCancelled;
    out.moved = at.x != was.x || at.y != was.y;
    return out;
}

NodeDesc pad_desc(const Text& name, float height) {
    NodeDesc pad;
    pad.kind = "colorPad";
    pad.role = Role::Slider;
    pad.name = name;
    pad.layout.height = height;
    pad.layout.shrink = 0.0f;
    pad.input.presses = pad.input.drag = pad.input.focus = pad.input.arrows = pad.input.hover = true;
    pad.decor.ring = true;
    return pad;
}

}  // namespace widget

namespace {

void declare_color_field(DataNode& node) {
    ColorFieldProps props;
    widget::common_from_data(props, node);
    props.name = node.name;
    props.alpha = widget::bool_prop(node.props, "alpha", true);
    props.hdr = widget::bool_prop(node.props, "hdr", false);
    Color given = Color::white();
    if (const auto it = node.props.find("value"); it != node.props.end()) widget::color_of(*it, given);
    Color& kept = widget::data_value(node.ui, node.ui.child_id(node.key), given);
    props.value = kept;
    const ColorFieldResult result = color_field(node.ui, node.key, props);
    if (result.changed) kept = result.value;
}

void declare_gradient_editor(DataNode& node) {
    GradientEditorProps props;
    widget::common_from_data(props, node);
    props.name = node.name;
    props.hdr = widget::bool_prop(node.props, "hdr", false);
    Gradient given{{{0.0f, Color{0.0f, 0.0f, 0.0f, 1.0f}}, {1.0f, Color::white()}}};
    const auto it = node.props.find("value");
    if (it != node.props.end()) {
        const Result<Gradient> parsed = Gradient::parse(*it, "value");
        if (parsed.ok()) given = parsed.value();
    }
    Gradient& kept = widget::data_value(node.ui, node.ui.child_id(node.key), given);
    props.value = kept;
    const GradientEditorResult result = gradient_editor(node.ui, node.key, props);
    if (result.changed) kept = result.value;
}

}  // namespace

void register_pickers_kinds(KindTable& table) {
    table.add(widget::widget_kind(
        "colorField", Role::ComboBox, false,
        {{"value", PropType::Color, 0, 0, "", "\"#FFFFFF\"", "The colour, in hex or as an edit reports it."},
         {"alpha", PropType::Bool, 0, 0, "", "true", "false: it has no transparency."},
         {"hdr", PropType::Bool, 0, 0, "", "false", "Brighter than white, in stops."}},
        "A colour, with a picker that opens under it.", declare_color_field));
    table.add(widget::widget_kind(
        "gradientEditor", Role::Group, false,
        {{"value", PropType::Gradient, 0, 0, "", "black to white", "The keys, [[t, colour], ...], t from 0 to 1."},
         {"hdr", PropType::Bool, 0, 0, "", "false", "Stops brighter than white."}},
        "The stops of colour and of alpha of a gradient.", declare_gradient_editor));
}

}  // namespace fa::toolui
