// The engine's on-screen keyboard (docs/UI_WORLD.md, "Virtual keyboard"): ordinary widgets built under a VirtualKeyboard
// entity. It opens by itself for a focused TextField, on a WorldCanvas in front of the player with a headset and on a
// modal Panel at the foot of the screen without one, and its keys type the way a physical keyboard does (ui.change,
// ui.submit). Layouts are data: data/keyboards/*.json, and a project's own keyboards/*.json.
#include <algorithm>
#include <cmath>
#include <map>
#include <set>

#include "embedded_keyboards.h"
#include "fa/core/det_math.h"
#include "fa/core/json.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/core/utf8.h"
#include "fa/platform/input.h"
#include "fa/scene/components.h"
#include "fa/scene/virtual_keyboard.h"
#include "fa/scene/world_canvas.h"
#include "fa/ui/ui.h"
#include "fa/core/text_edit.h"
#include "ui_internal.h"

namespace fa {

namespace {

constexpr float kKeyUnit = 56.0f, kKeyGap = 6.0f, kKeyHeight = 56.0f, kPadding = 16.0f;
constexpr float kHoldSeconds = 0.45f;       // a key held this long shows its accents, and Backspace starts to repeat
constexpr float kRepeatSeconds = 0.07f;     // of Backspace while it stays held
constexpr float kPixelsPerMetre = 1400.0f;  // of the keyboard in the world: a key is 4 cm
constexpr float kAhead = 0.5f, kBelow = 0.35f, kTilt = 35.0f;  // where it opens, from the player's eyes
constexpr std::size_t kMaxRows = 8, kMaxKeys = 20, kMaxKeyBytes = 32, kMaxAccentEntries = 64, kMaxAccentBytes = 96;
constexpr std::int32_t kKeyboardLayer = 900;

struct KeyLayout {
    std::vector<std::vector<std::string>> rows;
    std::map<std::string, std::string> accents;  // key -> its variants, one code point each
    std::map<std::string, std::string> labels;   // "{done}" -> what the key says
};

// A layout file (comments are allowed). nullopt: `problem` says what is wrong and where.
std::optional<KeyLayout> parse_layout(std::string_view text, std::string& problem) {
    const auto wrong = [&](std::string what) {
        problem = std::move(what);
        return std::nullopt;
    };
    if (json_nesting_overflow(text) >= 0) return wrong("nested too deeply");
    Json j;
    try {
        j = Json::parse(text.begin(), text.end(), nullptr, true, true);
    } catch (const Json::exception& e) {
        return wrong(std::string("not valid JSON: ") + e.what());  // the library names the line and column
    }
    const auto rows = j.is_object() ? j.find("rows") : j.end();
    if (!j.is_object() || rows == j.end() || !rows->is_array() || rows->empty() || rows->size() > kMaxRows)
        return wrong("/rows: expected 1 to 8 rows of keys, as in {\"rows\": [[\"q\", \"w\"], [\"{done}\"]]}");
    KeyLayout out;
    for (const Json& row : *rows) {
        const std::string at = "/rows/" + std::to_string(out.rows.size());
        if (!row.is_array() || row.empty() || row.size() > kMaxKeys) return wrong(at + ": a row is 1 to 20 keys");
        std::vector<std::string> keys;
        for (const Json& key : row) {
            std::string token = key.is_string() ? key.get<std::string>() : std::string();
            if (token.empty() || token.size() > kMaxKeyBytes)
                return wrong(at + "/" + std::to_string(keys.size()) + ": a key is a string of 1 to 32 bytes");
            keys.push_back(std::move(token));
        }
        out.rows.push_back(std::move(keys));
    }
    const auto strings = [&](const char* name, std::map<std::string, std::string>& into) {
        const auto found = j.find(name);
        if (found == j.end() || !found->is_object()) return;
        for (const auto& [key, value] : found->items()) {
            if (into.size() >= kMaxAccentEntries || !value.is_string() || key.size() > kMaxKeyBytes) continue;
            const std::string said = value.get<std::string>();
            if (!said.empty() && said.size() <= kMaxAccentBytes) into[key] = said;
        }
    };
    strings("accents", out.accents);
    strings("labels", out.labels);
    return out;
}

bool layout_name_ok(std::string_view name) {
    return !name.empty() && name.size() <= 32 && std::all_of(name.begin(), name.end(), [](char c) {
        return (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '_' || c == '-';
    });
}

std::vector<std::string> engine_layouts() {
    std::vector<std::string> out;
    for (const auto& file : ui_data::files()) {
        const std::string_view path = file.path;  // keyboards/<name>.json
        out.emplace_back(path.substr(10, path.size() - 15));
    }
    return out;
}

// The project's file of that name, else the engine's own; nullopt when there is neither that can be read. A broken file
// of the project is said once.
std::optional<KeyLayout> load_layout(const UiKeyboardContext& context, const std::string& name,
                                     std::set<std::string>& warned) {
    if (!layout_name_ok(name)) return std::nullopt;
    std::string problem, ignored;
    if (context.layout)
        if (const std::optional<std::string> own = context.layout(name)) {
            if (std::optional<KeyLayout> parsed = parse_layout(*own, problem)) return parsed;
            if (own->empty()) problem = "empty, or larger than 64 KB";
        }
    std::optional<KeyLayout> builtin;
    const std::string path = "keyboards/" + name + ".json";
    for (const auto& file : ui_data::files())
        if (file.path == path) builtin = parse_layout(file.data, ignored);
    if (!problem.empty() && warned.insert(path + ": " + problem).second)
        log(LogLevel::Warn, "ui",
            path + ": " + problem + " (docs/UI_WORLD.md, \"Virtual keyboard\"). " +
                (builtin ? "The engine's own '" + name + "' is used." : "Another layout is used."));
    return builtin;
}

// A layout asked for by name that no file has: said once, with where it was asked for.
void warn_unknown_layout(const UiKeyboardContext& context, const std::string& name, const std::string& where,
                         std::set<std::string>& warned) {
    if (layout_name_ok(name) && context.layout && context.layout(name)) return;  // broken, and already said
    const std::string message = where + ": there is no keyboard layout '" + name + "'";
    if (!warned.insert(message).second) return;
    std::vector<std::string> names = engine_layouts();
    if (context.layouts)
        for (std::string& own : context.layouts()) names.push_back(std::move(own));
    log(LogLevel::Warn, "ui",
        message + ". " + did_you_mean(name, names) +
            " A project adds keyboards/<name>.json, the name in lowercase letters, digits, _ and - (at most 32). "
            "The 'en' layout is used.");
}

char32_t upper_of(char32_t c) {
    if (c >= U'a' && c <= U'z') return c - 32;
    if ((c >= 0xE0 && c <= 0xFE && c != 0xF7) || (c >= 0x3B1 && c <= 0x3C9 && c != 0x3C2) || (c >= 0x430 && c <= 0x44F))
        return c - 32;
    if (c >= 0x450 && c <= 0x45F) return c - 80;
    if (c == 0xFF) return 0x178;
    if (c == 0x153) return 0x152;
    if (c >= 0x100 && c <= 0x17E && c != 0x131 && c != 0x138 && c != 0x149) {
        // Latin Extended-A: capital and small letter side by side, which comes first changes twice
        const bool smallIsOdd = c < 0x139 || (c >= 0x14A && c <= 0x177);
        if (smallIsOdd == ((c & 1) != 0)) return c - 1;
    }
    return c;
}

// What a key types: its token, or the capital of its one letter while shift is on.
std::string typed_of(const std::string& token, bool shifted) {
    if (!shifted || utf8_length(token) != 1) return token;
    std::size_t at = 0;
    std::string out;
    utf8_append(out, upper_of(utf8_next(token, at)));
    return out;
}

std::string label_of(const std::string& token, const KeyLayout& layout, const VirtualKeyboard& kb) {
    if (token.size() < 3 || token.front() != '{' || token.back() != '}') return typed_of(token, kb.shift > 0);
    const std::string asked = token == "{shift}" && kb.shift == 2 ? "{caps}" : token;
    if (const auto found = layout.labels.find(asked); found != layout.labels.end()) return found->second;
    static const std::pair<const char*, const char*> kNames[] = {
        {"{shift}", "Shift"}, {"{caps}", "CAPS"}, {"{backspace}", "Del"}, {"{space}", "Space"}, {"{left}", "<"},
        {"{right}", ">"},     {"{done}", "Done"}, {"{close}", "Close"},   {"{symbols}", "123"}, {"{letters}", "ABC"}};
    for (const auto& [name, label] : kNames)
        if (asked == name) return label;
    return token;
}

float units_of(const std::string& token) {
    if (token == "{space}") return 4.0f;
    if (token == "{shift}" || token == "{backspace}" || token == "{done}" || token == "{close}" || token == ".com")
        return 1.5f;
    return 1.0f;
}

float row_width(const std::vector<std::string>& row) {
    float units = 0.0f;
    for (const std::string& token : row) units += units_of(token);
    return units * kKeyUnit - kKeyGap;
}

// The child of `parent` whose name starts with `prefix`.
Entity child_named(const World& w, Entity parent, std::string_view prefix) {
    for (Entity c : w.children(parent))
        if (!w.pending_destroy(c) && std::string_view(w.info(c).name).starts_with(prefix)) return c;
    return kNullEntity;
}

Entity keyboard_of(const World& w, Entity e) {
    if (!w.any<VirtualKeyboard>()) return kNullEntity;
    for (Entity a = e; a; a = w.parent(a))
        if (w.has<VirtualKeyboard>(a)) return a;
    return kNullEntity;
}

// The keys under an entity, in the order they were made.
void collect_keys(const World& w, Entity root, std::vector<Entity>& out) {
    for (Entity c : w.children(root)) {
        if (w.pending_destroy(c)) continue;
        if (std::string_view(w.info(c).name).starts_with("vk:")) out.push_back(c);
        collect_keys(w, c, out);
    }
}

// The layout a keyboard's keys were built from (the body's name is "vk-body:<layout>:<letters|symbols>").
std::string built_layout(const World& w, Entity keyboard) {
    const Entity body = child_named(w, keyboard, "vk-body:");
    if (!body) return {};
    const std::string& name = w.info(body).name;
    const std::size_t from = name.find(':') + 1, to = name.rfind(':');
    return from < to ? name.substr(from, to - from) : std::string();
}

// An entity of the keyboard: made by the engine at run time, so scene.save leaves it out.
Entity part(World& w, const std::string& name, Entity parent) {
    const Entity e = w.create(name);
    w.info(e).scriptSpawned = true;
    w.add<Transform>(e);
    if (parent) w.set_parent(e, parent);
    return e;
}

Panel& row_panel(World& w, Entity e, UiLayout direction) {
    Panel& p = w.add<Panel>(e);
    p.layout = direction;
    p.spacing = kKeyGap;
    p.padding = {0, 0, 0, 0};
    p.fit = true;
    p.color = {0, 0, 0, 0};
    p.layer = kKeyboardLayer;
    return p;
}

void add_key(World& w, Entity row, const std::string& token, const KeyLayout& layout, const VirtualKeyboard& kb) {
    const Entity e = part(w, "vk:" + token, row);
    Button& b = w.add<Button>(e);
    b.size = {units_of(token) * kKeyUnit - kKeyGap, kKeyHeight};
    b.text = label_of(token, layout, kb);
    b.fontSize = utf8_length(b.text) > 2 ? 20.0f : 28.0f;
    b.layer = kKeyboardLayer + 1;
    b.color = {0.24f, 0.27f, 0.36f, 1.0f};
}

std::string field_preview(const TextField& tf) {
    std::string shown;
    std::int32_t i = 0;
    for (std::size_t at = 0; at < tf.text.size(); ++i) {
        if (i == tf.caretIndex) shown += '|';
        const char32_t c = utf8_next(tf.text, at);
        utf8_append(shown, tf.password ? U'*' : c);
    }
    if (tf.caretIndex >= i) shown += '|';
    return shown;
}

}  // namespace

bool UiSystem::keyboard_keeps_focus(const World& w, Entity e) { return keyboard_of(w, e) != kNullEntity; }

bool UiSystem::keyboard_serves(const World& w, Entity field) const {
    if (keyboard_.mode == UiKeyboardMode::Always || (keyboard_.mode != UiKeyboardMode::Off && keyboard_.head))
        return true;
    for (Entity e : w.entities())
        if (const VirtualKeyboard* kb = w.get<VirtualKeyboard>(e);
            kb && !kb->automatic && w.active_in_hierarchy(e) && (kb->target.empty() || kb->target == w.id_of(field)))
            return true;
    return false;
}

bool ui_detail::keyboard_in_modal(const World& w, Entity e, Entity modal) {
    const Entity keyboard = keyboard_of(w, e);
    if (!keyboard) return false;
    const std::string& target = w.get<VirtualKeyboard>(keyboard)->target;
    Entity field = target.empty() ? kNullEntity : w.find(target);
    if (target.empty())  // a keyboard of the scene with no target types into the focused field
        for (Entity f : w.entities())
            if (const TextField* tf = w.get<TextField>(f); tf && tf->focused) {
                field = f;
                break;
            }
    if (!field || !w.has<TextField>(field)) return false;
    for (Entity a = field; a; a = w.parent(a))
        if (a == modal) return true;
    return false;
}

void UiSystem::keyboard_close(World& w, Entity keyboard, bool focusField) {
    const VirtualKeyboard kb = *w.get<VirtualKeyboard>(keyboard);
    if (!kb.automatic) return;
    const Entity field = kb.target.empty() ? kNullEntity : w.find(kb.target);
    w.set_active(keyboard, false);
    w.destroy(keyboard);
    if (focusField && field && w.has<TextField>(field) && focus_ != field && w.active_in_hierarchy(field)) {
        kbFocus_ = field;  // the focus going back to it does not open the keyboard again
        set_focus(w, field);
    }
}

// Puts the keys under `keyboard` in step with what it says: the body (again only when the layout or the layer of keys
// changes), the line over it (the field's text, or a key's accents) and the labels.
void UiSystem::keyboard_show(World& w, Entity keyboard, Entity field) {
    VirtualKeyboard& kb = *w.get<VirtualKeyboard>(keyboard);
    const TextField* tf = field ? w.get<TextField>(field) : nullptr;
    std::string name = !kb.layout.empty() ? kb.layout : tf ? tf->keyboard : std::string();
    if (name.empty()) name = w.language().substr(0, w.language().find_first_of("-_"));
    const std::string signature = "vk-body:" + name + (kb.symbols ? ":symbols" : ":letters");

    Entity body = child_named(w, keyboard, "vk-body:");
    const bool rebuild = !body || w.info(body).name != signature;
    // Parsed only when something is built: once per layout or line, never per frame.
    std::optional<KeyLayout> layout;
    const auto load = [&]() -> const KeyLayout& {
        if (!layout) {
            layout = load_layout(keyboard_, name, kbWarned_);
            if (!layout) {
                if (!kb.layout.empty())
                    warn_unknown_layout(keyboard_, name, "VirtualKeyboard '" + w.id_of(keyboard) + "' layout",
                                        kbWarned_);
                else if (tf && !tf->keyboard.empty())
                    warn_unknown_layout(keyboard_, name, "TextField '" + w.id_of(field) + "' keyboard", kbWarned_);
                layout = load_layout(keyboard_, "en", kbWarned_);  // a language with no layout of its own is no mistake
            }
            if (!layout) layout = KeyLayout{};
            if (kb.symbols) {
                const std::optional<KeyLayout> symbols = load_layout(keyboard_, "symbols", kbWarned_);
                layout->rows = symbols ? symbols->rows : layout->rows;
            }
        }
        return *layout;
    };

    if (rebuild) {
        const KeyLayout& keys = load();
        if (body) {
            w.set_active(body, false);
            w.destroy(body);
        }
        float width = 0.0f;
        for (const auto& row : keys.rows) width = std::max(width, row_width(row));
        const float height = float(keys.rows.size() + 1) * (kKeyHeight + kKeyGap) - kKeyGap;
        body = part(w, signature, keyboard);
        Panel& panel = row_panel(w, body, UiLayout::Column);
        panel.padding = {kPadding, kPadding, kPadding, kPadding};
        panel.color = {0.09f, 0.1f, 0.14f, 0.96f};
        panel.anchor = {0.5f, 0.5f};
        const Entity top = part(w, "vk-top:", body);
        Panel& line = row_panel(w, top, UiLayout::Row);
        line.fit = false;
        line.justify = UiAlign::Center;
        line.size = {width, kKeyHeight};
        for (const auto& tokens : keys.rows) {
            const Entity row = part(w, "vk-row", body);
            row_panel(w, row, UiLayout::Row);
            for (const std::string& token : tokens) add_key(w, row, token, keys, kb);
        }
        if (WorldCanvas* canvas = kb.automatic ? w.get<WorldCanvas>(keyboard) : nullptr)
            canvas->size = {(width + 2 * kPadding) / kPixelsPerMetre, (height + 2 * kPadding) / kPixelsPerMetre};
    }

    const Entity top = child_named(w, body, "vk-top:");
    if (!top) return;
    const std::string shown = "vk-top:" + kb.accents + ":" + std::to_string(kb.shift);
    if (w.info(top).name != shown) {
        const std::string was = w.info(top).name;
        w.info(top).name = shown;
        const std::string before = was.substr(0, was.rfind(':'));
        if (before != "vk-top:" + kb.accents || rebuild) {
            const std::vector<Entity> old = w.children(top);
            for (Entity c : old) {
                w.set_active(c, false);
                w.destroy(c);
            }
            const KeyLayout& keys = load();
            const auto variants = keys.accents.find(kb.accents);
            if (variants != keys.accents.end()) {
                for (std::size_t at = 0; at < variants->second.size();) {
                    std::string one;
                    utf8_append(one, utf8_next(variants->second, at));
                    add_key(w, top, one, keys, kb);
                }
            } else {
                const Entity preview = part(w, "vk-preview", top);
                Text& text = w.add<Text>(preview);
                text.space = RenderSpace::Screen;
                text.fontSize = 30.0f;
                text.pivot = {0.5f, 0.5f};
                text.align = Align::Center;
                text.layer = kKeyboardLayer + 2;
                text.text.clear();
            }
        }
        // Capitals or small letters.
        std::vector<Entity> keys;
        collect_keys(w, keyboard, keys);
        const KeyLayout& labels = load();
        for (Entity e : keys)
            if (Button* b = w.get<Button>(e)) b->text = label_of(w.info(e).name.substr(3), labels, kb);
    }
    if (const Entity preview = child_named(w, top, "vk-preview")) {
        Text* text = w.get<Text>(preview);
        const std::string line = tf ? field_preview(*tf) : std::string();
        if (text && text->text != line) text->text = line;
    }
}

void UiSystem::keyboard_key(World& w, Entity keyboard, Entity field, const std::string& token) {
    VirtualKeyboard& kb = *w.get<VirtualKeyboard>(keyboard);
    if (token == "{shift}") {
        kb.shift = (kb.shift + 1) % 3;
        return;
    }
    if (token == "{symbols}" || token == "{letters}") {
        kb.symbols = token == "{symbols}";
        kb.accents.clear();
        return;
    }
    if (token == "{close}") {
        keyboard_close(w, keyboard, true);
        return;
    }
    TextField* tf = field ? w.get<TextField>(field) : nullptr;
    if (!tf) return;
    if (token == "{done}") {
        const std::string value = tf->text;
        w.events().game.push_back(
            GameEvent{"ui.submit", Json::object({{"id", w.id_of(field)}, {"value", value}}), field});
        keyboard_close(w, keyboard, true);
        return;
    }
    std::int32_t caret = 0, anchor = 0;
    field_sync(field, *tf, caret, anchor);
    text_edit::State st{tf->text, caret, anchor, tf->password};
    bool changed = false;
    if (token == "{backspace}") {
        changed = text_edit::backspace(st, false);
    } else if (token == "{left}" || token == "{right}") {
        if (token == "{left}")
            text_edit::move_left(st, false, false);
        else
            text_edit::move_right(st, false, false);
    } else {
        const std::string typed = token == "{space}" ? std::string(" ") : typed_of(token, kb.shift > 0);
        changed = text_edit::insert(st, typed, text_edit::Options{tf->maxLength, true});
        if (kb.shift == 1) kb.shift = 0;
    }
    kb.accents.clear();
    caretStart_ = clock_;
    tf->text = st.text;
    field_store(field, *tf, st.caret, st.anchor);
    if (changed)
        w.events().game.push_back(
            GameEvent{"ui.change", Json::object({{"id", w.id_of(field)}, {"value", tf->text}}), field});
}

void UiSystem::keyboard_open(World& w, Entity field, bool pad) {
    Entity keyboard;
    for (Entity e : w.entities())
        if (const VirtualKeyboard* kb = w.get<VirtualKeyboard>(e); kb && w.active_in_hierarchy(e)) {
            // A keyboard of the scene that serves this field needs no other one.
            if (!kb->automatic && (kb->target.empty() || kb->target == w.id_of(field))) return;
            if (kb->automatic) keyboard = e;
        }
    if (keyboard) {
        VirtualKeyboard& kb = *w.get<VirtualKeyboard>(keyboard);
        if (Panel* panel = w.get<Panel>(keyboard)) panel->modal = pad;  // on the screen: as whoever opens it needs
        if (kb.target == w.id_of(field)) return;
        kb = VirtualKeyboard{};
        kb.target = w.id_of(field);
        kb.automatic = true;
        return;
    }
    keyboard = part(w, "virtualKeyboard", kNullEntity);
    VirtualKeyboard& kb = w.add<VirtualKeyboard>(keyboard);
    kb.target = w.id_of(field);
    kb.automatic = true;
    if (keyboard_.head) {
        const Mat4& head = *keyboard_.head;
        Vec3 ahead = head.transform_dir({0, 0, -1});
        ahead.y = 0.0f;
        ahead = length(ahead) > 1e-4f ? normalize(ahead) : Vec3{0, 0, -1};
        Transform& t = *w.get<Transform>(keyboard);
        t.position = head.transform_point({0, 0, 0}) + ahead * kAhead + Vec3{0, -kBelow, 0};
        t.rotation = {-kTilt, det::atan2(-ahead.x, -ahead.z) * kRadToDeg, 0.0f};
        WorldCanvas& canvas = w.add<WorldCanvas>(keyboard);
        canvas.pixelsPerMetre = kPixelsPerMetre;
        canvas.onTop = true;  // never lost inside a wall
    } else {
        Panel& panel = row_panel(w, keyboard, UiLayout::Column);
        panel.anchor = {0.5f, 1.0f};  // the foot of the screen (anchor y = 0 is its top, pivot y = 0 the widget's foot)
        panel.pivot = {0.5f, 0.0f};
        panel.safeArea = true;  // above a phone's home indicator
        panel.modal = pad;      // the d-pad and the stick walk the keys only; a mouse may still click elsewhere
    }
}

void UiSystem::keyboard_step(World& w, Input& in, float dt, std::size_t eventsFrom) {
    const Entity field = focus_ && w.alive(focus_) && w.has<TextField>(focus_) ? focus_ : kNullEntity;
    if (!field && !w.any<VirtualKeyboard>()) {
        kbFocus_ = kbPressed_ = kNullEntity;
        kbHolds_.clear();
        return;
    }
    const bool allowed = [&] {
        switch (keyboard_.mode) {
            case UiKeyboardMode::Off: return false;
            case UiKeyboardMode::Always: return true;
            case UiKeyboardMode::Headset: return keyboard_.head.has_value();
            case UiKeyboardMode::Gamepad:
                return keyboard_.head.has_value() ||
                       (in.last_device() == InputDevice::Gamepad && !in.platform_keyboard());
        }
        return false;
    }();
    if (field) {
        const TextField& tf = *w.get<TextField>(field);
        const bool pressedNow = tf.pressed && kbPressed_ != field;
        const bool asked = in.last_device() == InputDevice::Gamepad && in.action_pressed("ui_submit");
        kbPressed_ = tf.pressed ? field : kNullEntity;
        const bool arrived = field != kbFocus_;
        kbFocus_ = field;
        if (allowed && tf.interactable && (arrived || pressedNow || asked))
            keyboard_open(w, field, in.last_device() == InputDevice::Gamepad);
    } else {
        kbPressed_ = kNullEntity;
    }
    if (!w.any<VirtualKeyboard>()) return;

    std::vector<Entity> keyboards;
    for (Entity e : w.entities())
        if (w.has<VirtualKeyboard>(e) && w.active_in_hierarchy(e)) keyboards.push_back(e);

    // B or Escape closes what the engine opened, and is not heard by anything else.
    auto& events = w.events().game;
    for (std::size_t i = eventsFrom; i < events.size(); ++i) {
        if (events[i].name != "ui.cancel") continue;
        const auto open = std::find_if(keyboards.begin(), keyboards.end(), [&](Entity e) {
            return w.alive(e) && !w.pending_destroy(e) && w.get<VirtualKeyboard>(e)->automatic;
        });
        if (open == keyboards.end()) break;
        keyboard_close(w, *open, true);
        in.consume_action("ui_cancel");
        events.erase(events.begin() + std::ptrdiff_t(i));
        break;
    }

    // The keys clicked this frame.
    const std::size_t end = events.size();
    for (std::size_t i = eventsFrom; i < end; ++i) {
        if (events[i].name != "ui.click") continue;
        const Entity key = events[i].source;
        if (!key || !w.alive(key) || w.pending_destroy(key)) continue;
        const Entity keyboard = keyboard_of(w, key);
        if (!keyboard || w.pending_destroy(keyboard) || !std::string_view(w.info(key).name).starts_with("vk:"))
            continue;
        const bool held =
            std::any_of(kbHolds_.begin(), kbHolds_.end(), [key](const KeyHold& h) { return h.key == key && h.used; });
        if (held) continue;  // the hold already did what this key does
        const std::string target = w.get<VirtualKeyboard>(keyboard)->target;
        const std::string token = w.info(key).name.substr(3);
        keyboard_key(w, keyboard, target.empty() ? kbFocus_ : w.find(target), token);
    }

    // Keys held down: the accents of a letter, and Backspace again and again.
    std::vector<KeyHold> holds;
    for (Entity keyboard : keyboards) {
        if (!w.alive(keyboard) || w.pending_destroy(keyboard)) continue;
        std::vector<Entity> keys;
        collect_keys(w, keyboard, keys);
        for (Entity key : keys) {
            const Button* b = w.get<Button>(key);
            if (!b || !b->pressed) continue;
            KeyHold hold{key, 0.0f, kHoldSeconds, false};
            for (const KeyHold& h : kbHolds_)
                if (h.key == key) hold = h;
            hold.time += dt;
            const std::string token = w.info(key).name.substr(3);
            if (hold.time >= hold.next) {
                VirtualKeyboard& kb = *w.get<VirtualKeyboard>(keyboard);
                if (token == "{backspace}") {
                    keyboard_key(w, keyboard, kb.target.empty() ? kbFocus_ : w.find(kb.target), token);
                    hold.used = true;
                    hold.next += kRepeatSeconds;
                } else if (!hold.used) {
                    // Only a key that has accents keeps the hold from typing on release.
                    const std::optional<KeyLayout> layout =
                        load_layout(keyboard_, built_layout(w, keyboard), kbWarned_);
                    if (layout && layout->accents.contains(token) && kb.accents != token) {
                        kb.accents = token;
                        hold.used = true;
                    }
                    hold.next = 1.0e9f;
                }
            }
            holds.push_back(hold);
        }
    }
    kbHolds_ = std::move(holds);

    for (Entity keyboard : keyboards) {
        if (!w.alive(keyboard) || w.pending_destroy(keyboard)) continue;
        const VirtualKeyboard& kb = *w.get<VirtualKeyboard>(keyboard);
        Entity target = kb.target.empty() ? kbFocus_ : w.find(kb.target);
        if (target && (!w.alive(target) || !w.has<TextField>(target))) target = kNullEntity;
        if (kb.automatic) {
            // Gone with its field, when the player goes on to another widget, and when a real keyboard comes back.
            const bool left = focus_ && focus_ != target && w.alive(focus_) && !keyboard_keeps_focus(w, focus_);
            const bool typing = keyboard_.mode == UiKeyboardMode::Gamepad && !keyboard_.head &&
                                in.last_device() != InputDevice::Gamepad;
            if (!target || !w.active_in_hierarchy(target) || left || typing || keyboard_.mode == UiKeyboardMode::Off) {
                keyboard_close(w, keyboard, false);
                continue;
            }
        }
        keyboard_show(w, keyboard, target);
        // The pad walks the keys as soon as they are there.
        if (kb.automatic && !keyboard_.head && focus_ && !keyboard_keeps_focus(w, focus_) &&
            in.last_device() == InputDevice::Gamepad) {
            std::vector<Entity> keys;
            collect_keys(w, keyboard, keys);
            if (!keys.empty()) set_focus(w, keys.front());
        }
    }
}

}  // namespace fa
