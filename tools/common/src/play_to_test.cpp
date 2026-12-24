// play.to_test (fa/tooling/play_to_test.h): a recorded play session becomes a `factoria:test` file.
#include "fa/tooling/play_to_test.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstdlib>
#include <filesystem>
#include <map>
#include <set>

#include "assets_internal.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/platform/input.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/play_session.h"
#include "headless_run.h"
#include "util.h"

namespace fa {
namespace play_to_test {

namespace stdfs = std::filesystem;

namespace {

// ------------------------------------------------------------------------------------------------ text helpers

// A JSON value as JavaScript source (JSON is JavaScript); invalid UTF-8 never throws.
// U+2028 and U+2029 are line breaks to some JavaScript readers: they are written as escapes.
std::string js_value(const Json& v) {
    const std::string raw = v.dump(-1, ' ', false, Json::error_handler_t::replace);
    std::string out;
    for (std::size_t i = 0; i < raw.size(); ++i) {
        if (static_cast<unsigned char>(raw[i]) == 0xE2 && i + 2 < raw.size() &&
            static_cast<unsigned char>(raw[i + 1]) == 0x80 &&
            (static_cast<unsigned char>(raw[i + 2]) == 0xA8 || static_cast<unsigned char>(raw[i + 2]) == 0xA9)) {
            out += static_cast<unsigned char>(raw[i + 2]) == 0xA8 ? "\\u2028" : "\\u2029";
            i += 2;
        } else {
            out += raw[i];
        }
    }
    return out;
}
std::string js_string(const std::string& s) { return js_value(Json(s)); }

// A coordinate: whole numbers without a decimal point, else at most 3 decimals.
std::string number_js(double v) {
    const double d = std::round(v * 1000.0) / 1000.0;
    if (!std::isfinite(d)) return "0";
    if (d == std::floor(d) && std::fabs(d) < 1e9) return std::to_string(static_cast<long long>(d));
    return js_value(Json(d));
}

// A coordinate as number_js writes it, so the click that runs is the click the test makes.
float round_coord(float v) { return static_cast<float>(std::round(static_cast<double>(v) * 1000.0) / 1000.0); }

std::string position_js(Vec2 p) { return "{ x: " + number_js(p.x) + ", y: " + number_js(p.y) + " }"; }

// Text that goes into a `//` comment: a line break would end the comment and let what follows run as code (a widget id, a game.state
// key or a game error message comes from the project), so every line break becomes a space.
std::string comment_text(const std::string& s) {
    std::string out;
    for (std::size_t i = 0; i < s.size(); ++i) {
        const unsigned char c = static_cast<unsigned char>(s[i]);
        if (c == '\r' || c == '\n') {
            out += ' ';
        } else if (c == 0xE2 && i + 2 < s.size() && static_cast<unsigned char>(s[i + 1]) == 0x80 &&
                   (static_cast<unsigned char>(s[i + 2]) == 0xA8 || static_cast<unsigned char>(s[i + 2]) == 0xA9)) {
            out += ' ';  // U+2028, U+2029
            i += 2;
        } else {
            out += s[i];
        }
    }
    return out;
}

std::string frames_text(int n) { return std::to_string(n) + (n == 1 ? " frame" : " frames"); }

std::string join(const std::vector<std::string>& parts, const char* sep) {
    std::string out;
    for (std::size_t i = 0; i < parts.size(); ++i) out += (i ? sep : "") + parts[i];
    return out;
}

// ------------------------------------------------------------------------------------------------ the recording

std::uint8_t modifier_bit_of(Key k) {
    switch (k) {
        case Key::LeftShift:
        case Key::RightShift: return modifier::Shift;
        case Key::LeftControl:
        case Key::RightControl: return modifier::Ctrl;
        case Key::LeftAlt:
        case Key::RightAlt: return modifier::Alt;
        case Key::LeftSuper:
        case Key::RightSuper: return modifier::Super;
        default: return 0;
    }
}

// What a key name of the recording is: a modifier bit, or a key (canonical name), or neither.
struct KeyKind {
    std::uint8_t bit = 0;
    std::string name;
    bool valid = false;
};
KeyKind classify_key(const std::string& text) {
    KeyKind k;
    Key key = key_from_name(text);
    if (key != Key::Unknown) {
        k.bit = modifier_bit_of(key);
        k.name = key_name(key);
        k.valid = true;
        return k;
    }
    k.bit = modifier_from_name(text);  // "Ctrl", "Shift", "Alt", "Super"
    k.valid = k.bit != 0;
    k.name = k.valid ? modifier_name(k.bit) : text;
    return k;
}

std::vector<std::string> modifier_names(std::uint8_t bits) {
    std::vector<std::string> out;
    for (const std::uint8_t b : {modifier::Ctrl, modifier::Shift, modifier::Alt, modifier::Super})
        if (bits & b) out.emplace_back(modifier_name(b));
    return out;
}

std::string at_text(Vec2 p) { return "(" + number_js(p.x) + ", " + number_js(p.y) + ")"; }

struct Held {
    std::size_t index = 0;
    std::uint64_t frame = 0;
    Vec2 start;
    bool moved = false;
};

class Reader {
public:
    Reader(const std::vector<std::string>& actionNames) : actions_(actionNames.begin(), actionNames.end()) {}

    RecordedInput read(const Json& input) {
        if (!input.is_object() || !input.contains("frames") || !input["frames"].is_object()) return std::move(out_);
        std::vector<std::pair<std::uint64_t, const Json*>> frames;
        for (auto it = input["frames"].begin(); it != input["frames"].end(); ++it) {
            const std::string& key = it.key();
            if (key.empty() || key.size() > 18 || key.find_first_not_of("0123456789") != std::string::npos) continue;
            frames.emplace_back(std::strtoull(key.c_str(), nullptr, 10), &it.value());
        }
        std::sort(frames.begin(), frames.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
        for (const auto& [frame, entry] : frames)
            if (entry->is_object()) entry_(frame, *entry);
        note_counts_();
        return std::move(out_);
    }

private:
    RecordedInput out_;
    std::set<std::string> actions_;
    std::map<std::string, Held> keys_, actionsDown_;
    std::map<std::int64_t, Held> touches_;
    Held mouse_[3];
    bool mouseDown_[3] = {false, false, false};
    Vec2 mousePos_;
    std::uint8_t mods_ = 0, modsUsed_ = 0;
    int gamepadFrames_ = 0, clipboardFrames_ = 0, httpFrames_ = 0, xrFrames_ = 0;

    static int hold_between(std::uint64_t from, std::uint64_t to) {
        return static_cast<int>(std::clamp<std::uint64_t>(to > from ? to - from : 1, 1, 100000));
    }

    std::size_t add_(Input::Kind kind, std::uint64_t frame) {
        Input in;
        in.kind = kind;
        in.frame = frame;
        out_.inputs.push_back(std::move(in));
        return out_.inputs.size() - 1;
    }

    void skip_(std::uint64_t frame, const std::string& what) {
        out_.skipped.push_back("frame " + std::to_string(frame) + ": " + what);
    }

    void key_down_(std::uint64_t frame, const std::string& text, bool asKey) {
        const KeyKind k = classify_key(text);
        if (!k.valid) {
            skip_(frame, "the key '" + text + "' is not a key the engine knows: left out");
            return;
        }
        if (asKey && k.bit) return;       // handled with the modifiers
        if (keys_.count(k.name)) return;  // a repeat of a key that is already down
        const std::size_t i = add_(Input::Kind::Key, frame);
        out_.inputs[i].name = k.name;
        out_.inputs[i].mods = modifier_names(mods_);
        modsUsed_ |= mods_;
        keys_[k.name] = Held{i, frame, {}, false};
    }

    void key_up_(std::uint64_t frame, const std::string& text) {
        const KeyKind k = classify_key(text);
        auto it = keys_.find(k.name);
        if (it == keys_.end()) return;
        out_.inputs[it->second.index].hold = hold_between(it->second.frame, frame);
        keys_.erase(it);
    }

    void action_(std::uint64_t frame, const std::string& name, bool down) {
        auto it = actionsDown_.find(name);
        if (down && it == actionsDown_.end()) {
            const std::size_t i = add_(Input::Kind::Action, frame);
            out_.inputs[i].name = name;
            actionsDown_[name] = Held{i, frame, {}, false};
        } else if (!down && it != actionsDown_.end()) {
            out_.inputs[it->second.index].hold = hold_between(it->second.frame, frame);
            actionsDown_.erase(it);
        }
    }

    void named_(std::uint64_t frame, const std::string& name, bool down) {  // an entry of a press / release list
        if (actions_.count(name)) {
            action_(frame, name, down);
        } else if (down) {
            key_down_(frame, name, false);
        } else {
            key_up_(frame, name);
        }
    }

    void keys_entry_(std::uint64_t frame, const Json& keys) {
        // Modifiers first on a press, last on a release: the chord is the same whatever order the object lists them in.
        struct Change {
            std::string name;
            bool down;
            std::uint8_t bit;
        };
        std::vector<Change> changes;
        for (auto it = keys.begin(); it != keys.end(); ++it) {
            const bool down = it->is_boolean() ? it->get<bool>() : true;
            const KeyKind k = classify_key(it.key());
            if (!k.valid) {
                skip_(frame, "the key '" + it.key() + "' is not a key the engine knows: left out");
                continue;
            }
            changes.push_back({it.key(), down, k.bit});
        }
        for (const Change& c : changes)
            if (c.bit && c.down) {
                if (!(mods_ & c.bit)) modsUsed_ &= static_cast<std::uint8_t>(~c.bit);
                mods_ |= c.bit;
            }
        for (const Change& c : changes)
            if (!c.bit && c.down) key_down_(frame, c.name, true);
        for (const Change& c : changes)
            if (!c.bit && !c.down) key_up_(frame, c.name);
        for (const Change& c : changes)
            if (c.bit && !c.down) {
                if ((mods_ & c.bit) && !(modsUsed_ & c.bit))
                    skip_(frame, "the modifier " + std::string(modifier_name(c.bit)) +
                                     " was pressed on its own: left out (it only counts with a key)");
                mods_ &= static_cast<std::uint8_t>(~c.bit);
            }
    }

    void mouse_entry_(std::uint64_t frame, const Json& m) {
        if (m.contains("position")) {
            Vec2 p;
            std::string err;
            if (json_to(m["position"], p, &err)) {
                mousePos_ = p;
                for (int b = 0; b < 3; ++b)
                    if (mouseDown_[b]) mouse_[b].moved = true;
            }
        }
        static const char* const names[3] = {"left", "right", "middle"};
        for (int b = 0; b < 3; ++b) {
            if (!m.contains(names[b]) || !m[names[b]].is_boolean()) continue;
            const bool down = m[names[b]].get<bool>();
            if (down && !mouseDown_[b]) {
                const std::size_t i = add_(Input::Kind::Click, frame);
                out_.inputs[i].position = mousePos_;
                out_.inputs[i].button = names[b];
                mouse_[b] = Held{i, frame, mousePos_, false};
                mouseDown_[b] = true;
            } else if (!down && mouseDown_[b]) {
                mouseDown_[b] = false;
                if (mouse_[b].moved && (mouse_[b].start.x != mousePos_.x || mouse_[b].start.y != mousePos_.y))
                    skip_(frame, "a drag from " + at_text(mouse_[b].start) + " to " + at_text(mousePos_) +
                                     " is a click at " + at_text(mouse_[b].start) +
                                     " in the test (game.drag does the real drag: add it by hand)");
            }
        }
    }

    void touch_one_(std::uint64_t frame, const Json& t) {
        if (!t.is_object()) return;
        const std::int64_t id = t.contains("id") && t["id"].is_number_integer() ? t["id"].get<std::int64_t>() : 0;
        const bool down = t.contains("down") && t["down"].is_boolean() ? t["down"].get<bool>() : true;
        Vec2 p;
        bool hasPos = false;
        std::string err;
        if (t.contains("position") && json_to(t["position"], p, &err)) hasPos = true;
        auto it = touches_.find(id);
        if (down && it == touches_.end()) {
            const std::size_t i = add_(Input::Kind::Touch, frame);
            out_.inputs[i].position = p;
            touches_[id] = Held{i, frame, p, false};
        } else if (down && hasPos) {
            it->second.moved = true;
        } else if (!down && it != touches_.end()) {
            out_.inputs[it->second.index].hold = hold_between(it->second.frame, frame);
            if (it->second.moved)
                skip_(frame, "a finger moved while it touched " + at_text(it->second.start) +
                                 ": the test touches there and lifts (game.touchMove does the drag: add it by hand)");
            touches_.erase(it);
        }
    }

    void entry_(std::uint64_t frame, const Json& e) {
        for (const char* list : {"press", "release"}) {
            if (!e.contains(list) || !e[list].is_array()) continue;
            for (const Json& n : e[list])
                if (n.is_string()) named_(frame, n.get<std::string>(), std::string(list) == "press");
        }
        if (e.contains("actions") && e["actions"].is_object())
            for (auto it = e["actions"].begin(); it != e["actions"].end(); ++it)
                if (it->is_boolean()) action_(frame, it.key(), it->get<bool>());
        if (e.contains("keys") && e["keys"].is_object()) keys_entry_(frame, e["keys"]);
        if (e.contains("mouse") && e["mouse"].is_object()) mouse_entry_(frame, e["mouse"]);
        if (e.contains("touch")) {
            if (e["touch"].is_array())
                for (const Json& t : e["touch"]) touch_one_(frame, t);
            else
                touch_one_(frame, e["touch"]);
        }
        if (e.contains("back") && e["back"].is_boolean() && e["back"].get<bool>()) add_(Input::Kind::Back, frame);
        if (e.contains("gamepad")) ++gamepadFrames_;
        if (e.contains("clipboard")) ++clipboardFrames_;
        if (e.contains("http")) ++httpFrames_;
        if (e.contains("xr")) ++xrFrames_;
    }

    void note_counts_() {
        if (gamepadFrames_)
            out_.skipped.push_back("gamepad input in " + std::to_string(gamepadFrames_) +
                                   " recorded frame(s) is not turned into steps: drive it with game.gamepad() by hand");
        if (xrFrames_)
            out_.skipped.push_back("the headset poses of " + std::to_string(xrFrames_) +
                                   " recorded frame(s) are not replayed by the test");
        if (clipboardFrames_)
            out_.skipped.push_back("the clipboard text of " + std::to_string(clipboardFrames_) +
                                   " recorded frame(s) is not replayed by the test");
        if (httpFrames_)
            out_.skipped.push_back("the http answers of " + std::to_string(httpFrames_) +
                                   " recorded frame(s) are not replayed by the test (game.platform.respond does it)");
    }
};

// ------------------------------------------------------------------------------------------------ the emitted file

const Json& member(const Json& o, const char* key) {
    static const Json none;
    auto it = o.find(key);
    return it == o.end() ? none : *it;
}

std::string settle_js(const std::vector<std::string>& keys) {
    std::string s = "game.settle({ timeoutMs: " + std::to_string(kSettleTimeoutMs);
    if (!keys.empty()) s += ", keys: " + js_value(Json(keys));
    return s + " });";
}

// The `expected` argument of one step's game.expectSeen, as indented source.
std::string expected_js(const Step& step, const Json& before, const std::vector<std::string>& keys) {
    std::vector<std::string> lines;
    const Json& seen = step.seen;
    lines.push_back("    scene: " + js_value(member(seen, "scene")) + ",");
    lines.push_back("    errors: " + js_value(member(seen, "errors")) + ",");
    Json state = Json::object();
    for (const std::string& k : keys) {
        if (member(seen, "state").contains(k)) state[k] = member(seen, "state")[k];
    }
    if (!state.empty()) lines.push_back("    state: " + js_value(state) + ",");
    const Json widgets =
        changed_widgets(before.is_null() ? Json() : member(before, "widgets"), member(seen, "widgets"));
    if (!widgets.empty()) {
        lines.push_back("    widgets: [");
        for (const Json& w : widgets) lines.push_back("      " + js_value(w) + ",");
        lines.push_back("    ],");
    }
    return "{\n" + join(lines, "\n") + "\n  }";
}

}  // namespace

// ------------------------------------------------------------------------------------------------ pure functions

RecordedInput read_recorded_input(const Json& input, const std::vector<std::string>& actionNames) {
    return Reader(actionNames).read(input);
}

std::vector<Op> ops_for(const Input& in, const std::string& widgetId, Vec2 widgetCentre) {
    std::vector<Op> ops;
    auto add = [&](Op::Kind kind, std::string name = {}, int frames = 1) {
        Op op;
        op.kind = kind;
        op.name = std::move(name);
        op.frames = frames;
        ops.push_back(std::move(op));
        return &ops.back();
    };
    switch (in.kind) {
        case Input::Kind::Click: {
            Op* op = add(widgetId.empty() ? Op::Kind::ClickAt : Op::Kind::ClickWidget, widgetId);
            op->position = Vec2(round_coord(in.position.x), round_coord(in.position.y));
            op->button = in.button;
            break;
        }
        case Input::Kind::Touch: {
            Op* op = add(widgetId.empty() ? Op::Kind::TouchAt : Op::Kind::TouchWidget, widgetId, in.hold);
            op->position =
                widgetId.empty() ? Vec2(round_coord(in.position.x), round_coord(in.position.y)) : widgetCentre;
            break;
        }
        case Input::Kind::Key: {
            std::string chord;
            for (const std::string& m : in.mods) chord += m + "+";
            chord += in.name;
            if (in.hold <= kTapFrames) {
                add(Op::Kind::TapKey, chord);
                break;
            }
            for (const std::string& m : in.mods) add(Op::Kind::KeyDown, m);
            add(Op::Kind::KeyDown, in.name);
            add(Op::Kind::Step, {}, in.hold);
            add(Op::Kind::KeyUp, in.name);
            for (auto m = in.mods.rbegin(); m != in.mods.rend(); ++m) add(Op::Kind::KeyUp, *m);
            add(Op::Kind::Step, {}, 1);
            break;
        }
        case Input::Kind::Action:
            add(Op::Kind::Press, in.name);
            add(Op::Kind::Step, {}, in.hold);
            add(Op::Kind::Release, in.name);
            add(Op::Kind::Step, {}, 1);
            break;
        case Input::Kind::Back:
            add(Op::Kind::PressBack);
            add(Op::Kind::Step, {}, 1);
            break;
    }
    return ops;
}

std::string op_js(const Op& op) {
    switch (op.kind) {
        case Op::Kind::ClickWidget:
            return "game.click(" + js_string(op.name) + (op.button == "left" ? "" : ", " + js_string(op.button)) + ");";
        case Op::Kind::ClickAt:
            return "game.click(" + position_js(op.position) + (op.button == "left" ? "" : ", " + js_string(op.button)) +
                   ");";
        case Op::Kind::TouchWidget:
            return "game.touch(" + js_string(op.name) + (op.frames > 1 ? ", " + std::to_string(op.frames) : "") + ");";
        case Op::Kind::TouchAt:
            return "game.touch(" + position_js(op.position) + (op.frames > 1 ? ", " + std::to_string(op.frames) : "") +
                   ");";
        case Op::Kind::TapKey: return "game.tapKey(" + js_string(op.name) + ");";
        case Op::Kind::KeyDown: return "game.keyDown(" + js_string(op.name) + ");";
        case Op::Kind::KeyUp: return "game.keyUp(" + js_string(op.name) + ");";
        case Op::Kind::Press: return "game.press(" + js_string(op.name) + ");";
        case Op::Kind::Release: return "game.release(" + js_string(op.name) + ");";
        case Op::Kind::Step: return "game.step(" + std::to_string(op.frames) + ");";
        case Op::Kind::PressBack: return "game.pressBack();";
    }
    return {};
}

std::string input_label(const Input& in, const std::string& widgetId) {
    auto where = [&] { return widgetId.empty() ? at_text(in.position) : js_string(widgetId); };
    switch (in.kind) {
        case Input::Kind::Click: return (in.button == "left" ? "click " : in.button + " click ") + where();
        case Input::Kind::Touch: return "touch " + where() + (in.hold > 1 ? " held " + frames_text(in.hold) : "");
        case Input::Kind::Key: {
            std::string chord;
            for (const std::string& m : in.mods) chord += m + "+";
            return "key " + chord + in.name + (in.hold > kTapFrames ? " held " + frames_text(in.hold) : "");
        }
        case Input::Kind::Action: return "action " + js_string(in.name) + " held " + frames_text(in.hold);
        case Input::Kind::Back: return "Back";
    }
    return {};
}

Json rounded(const Json& v, double scale) {
    if (v.is_number_float()) {
        const double d = v.get<double>();
        return std::isfinite(d) ? Json(std::round(d * scale) / scale) : v;
    }
    if (v.is_array()) {
        Json out = Json::array();
        for (const Json& x : v) out.push_back(rounded(x, scale));
        return out;
    }
    if (v.is_object()) {
        Json out = Json::object();
        for (auto it = v.begin(); it != v.end(); ++it) out[it.key()] = rounded(it.value(), scale);
        return out;
    }
    return v;
}

Json changed_widgets(const Json& before, const Json& now) {
    Json out = Json::array();
    if (!now.is_array()) return out;
    std::map<std::string, const Json*> old;
    if (before.is_array())
        for (const Json& w : before)
            if (w.is_object() && w.contains("id") && w["id"].is_string()) old[w["id"].get<std::string>()] = &w;
    for (const Json& w : now) {
        if (!w.is_object() || !w.contains("id") || !w["id"].is_string()) continue;
        auto it = old.find(w["id"].get<std::string>());
        if (it == old.end() || *it->second != w) out.push_back(w);
    }
    return out;
}

std::string emit_play_test(const TestSpec& spec) {
    std::string out;
    out += "// Written by play.to_test from " + comment_text(spec.source) + ".\n";
    out += "// Every step plays one recorded input, waits until the game is still (game.settle) and checks what a "
           "player\n";
    out += "// sees (game.expectSeen). The expectations are what the game showed when this file was written, not what "
           "it\n";
    out += "// should show: read them, delete what does not matter, and write it again with overwrite after you change "
           "the game.\n";
    out += "import { test, game } from \"factoria:test\";\n\n";
    out += "test(" + js_string(spec.name) + ", () => {\n";
    if (!spec.expectedErrors.empty()) {
        out += "  // The game logged these errors while this file was written, and a test fails on an error it does "
               "not expect: they\n";
        out += "  // are expected here. Delete the line when you fix the game (an expected error that never comes "
               "fails the test too).\n";
        for (const std::string& e : spec.expectedErrors) out += "  game.expectErrors(" + js_string(e) + ");\n";
    }
    out += "  game.load(" + js_string(spec.scene) + ");\n";
    out += "  " + settle_js(spec.keys) + "\n";
    Json before;  // null: the first step lists every widget
    for (std::size_t i = 0; i < spec.steps.size(); ++i) {
        const Step& s = spec.steps[i];
        const std::string label = std::to_string(i) + ": " + s.label + (s.incomplete.empty() ? "" : " (incomplete)");
        if (i > 0) {
            out += "\n  // " + comment_text(label) + "\n";
            for (const Op& op : s.ops) out += "  " + op_js(op) + "\n";
            out += "  " + settle_js(spec.keys) + "\n";
        }
        if (!s.incomplete.empty()) {
            // An incomplete observation is never a pass and never an "expected X, seen Y" mismatch that would mislead: the test
            // stops here and says what to do.
            out += "  // INCOMPLETE: " + comment_text(s.incomplete) + "\n";
            out += "  throw new Error(" +
                   js_string(
                       "play.to_test: step '" + label +
                       "' was recorded incomplete, so this test cannot check it (an incomplete "
                       "observation is never a pass). What could not be observed: " +
                       s.incomplete +
                       ". To fix it: write the test again with play.to_test and overwrite, with `keys` that game.state "
                       "has and fewer of them, or with the cause removed (a UI ui.state can list in full, a game that "
                       "settles: raise the wait or stop what never ends).") +
                   ");\n";
        } else {
            out += "  game.expectSeen(" + expected_js(s, i == 0 ? Json() : before, spec.keys) + ", " +
                   js_string(label) + ");\n";
        }
        before = s.seen;
    }
    out += "});\n";
    return out;
}

}  // namespace play_to_test

// ---------------------------------------------------------------------------------------------------- the live run

namespace {

namespace stdfs = std::filesystem;

using play_to_test::Input;
using play_to_test::Op;
using play_to_test::Step;
using play_to_test::TestSpec;

[[noreturn]] void bad(const std::string& pointer, const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", pointer + ": " + message, hint);
}

std::string error_text(const CommandResult& r) {
    if (r.error.is_object()) {
        const Json& m = r.error["message"];
        return m.is_string() ? m.get<std::string>() : r.error.dump();
    }
    return "no answer";
}

std::string js_value_of(const Json& v) { return v.dump(-1, ' ', false, Json::error_handler_t::replace); }

bool is_false(const Json& v) { return v.is_boolean() && !v.get<bool>(); }

// The headless engine that plays the recording the way the emitted test will, and looks at the game after each step.
class Live {
public:
    Live(Engine& engine, std::vector<std::string> keys) : engine_(engine), keys_(std::move(keys)) {
        dtMs_ = engine_.fixed_dt() * 1000.0;
        if (!(dtMs_ > 0.0)) dtMs_ = 1000.0 / 60.0;
        errorBase_ = error_count();
    }
    void set_error_base(std::size_t n) { errorBase_ = n; }
    std::string scene() { return engine_.world().scene_path(); }

    // The widget a click or touch at `p` hit, when the test can name it: the topmost widget there is visible and interactable, and
    // the topmost widget at its centre is the same (so game.click("id") lands on the same widget). "" = by position.
    std::string widget_at(Vec2 p, Vec2& centre) {
        const std::string id = hit(p);
        if (id.empty()) return {};
        CommandResult ui = engine_.commands().call("ui.state", Json::object());
        if (!ui.ok || !ui.result.contains("widgets") || !ui.result["widgets"].is_array()) return {};
        for (const Json& w : ui.result["widgets"]) {
            if (!w.is_object() || !w.contains("id") || w["id"] != id) continue;
            if (!w.contains("interactable") || w["interactable"] != true || is_false(w.value("visible", Json(true))))
                return {};
            if (!w.contains("rect") || !w["rect"].is_array() || w["rect"].size() != 4) return {};
            for (const Json& n : w["rect"])
                if (!n.is_number()) return {};
            const float rw = w["rect"][2].get<float>(), rh = w["rect"][3].get<float>();
            centre = Vec2(w["rect"][0].get<float>() + rw / 2.0f, w["rect"][1].get<float>() + rh / 2.0f);
            // A slider's value depends on where it is clicked, and game.click("id") clicks the centre: a click that was not near
            // the centre (along the slider's long side) is written by position, or the test would set another value.
            std::string kind = w.value("kind", std::string()) + " " + w.value("interactableKind", std::string());
            for (char& ch : kind) ch = static_cast<char>(std::tolower(static_cast<unsigned char>(ch)));
            if (kind.find("slider") != std::string::npos) {
                const float off = rw >= rh ? std::fabs(p.x - centre.x) : std::fabs(p.y - centre.y);
                if (off > 0.1f * std::max(rw, rh)) return {};
            }
            return hit(centre) == id ? id : std::string();
        }
        return {};
    }

    // Plays one call; what went wrong goes to `problems`.
    void run(const Op& op, std::vector<std::string>& problems) {
        auto entry = [&](const Json& e) { engine_.apply_input_entry(e, problems, 0); };
        auto keys = [&](const std::vector<std::string>& names, bool down) {
            Json k = Json::object();
            for (const std::string& n : names) k[n] = down;
            entry(Json::object({{"keys", k}}));
        };
        switch (op.kind) {
            case Op::Kind::ClickWidget:
            case Op::Kind::ClickAt: {
                Json a = Json::object();
                if (op.kind == Op::Kind::ClickWidget)
                    a["id"] = op.name;
                else
                    a["position"] = Json::array({op.position.x, op.position.y});
                if (op.button != "left") a["button"] = op.button;
                CommandResult r = engine_.commands().call("game.click", a);
                if (!r.ok) problems.push_back("game.click failed: " + error_text(r));
                break;
            }
            case Op::Kind::TouchWidget:
            case Op::Kind::TouchAt: {
                const Json at = Json::array({op.position.x, op.position.y});
                entry(Json::object(
                    {{"touch", Json::array({Json::object({{"id", 1}, {"position", at}, {"down", true}})})}}));
                engine_.step(op.frames);
                entry(Json::object(
                    {{"touch", Json::array({Json::object({{"id", 1}, {"position", at}, {"down", false}})})}}));
                engine_.step(1);
                break;
            }
            case Op::Kind::TapKey: {
                std::vector<std::string> parts;  // "Ctrl+Shift+Z": the modifiers, then the key
                std::size_t from = 0;
                for (std::size_t plus;
                     (plus = op.name.find('+', from)) != std::string::npos && plus + 1 < op.name.size();) {
                    parts.push_back(op.name.substr(from, plus - from));
                    from = plus + 1;
                }
                parts.push_back(op.name.substr(from));
                keys(parts, true);
                engine_.step(1);
                std::vector<std::string> up(parts.rbegin(), parts.rend());
                keys(up, false);
                engine_.step(1);
                break;
            }
            case Op::Kind::KeyDown: keys({op.name}, true); break;
            case Op::Kind::KeyUp: keys({op.name}, false); break;
            case Op::Kind::Press:
            case Op::Kind::Release:
                entry(Json::object({{"actions", Json::object({{op.name, op.kind == Op::Kind::Press}})}}));
                break;
            case Op::Kind::Step: engine_.step(op.frames); break;
            case Op::Kind::PressBack: entry(Json::object({{"back", true}})); break;
        }
    }

    // Steps until nothing moved for kSettleQuietMs of engine time (game.settle's rule: the widgets' rectangle, text, value, visible
    // and interactable, and the watched keys). "" when it did; else what kept moving after kSettleTimeoutMs.
    std::string settle() {
        const int maxFrames = std::max(1, static_cast<int>(std::floor(play_to_test::kSettleTimeoutMs / dtMs_ + 1e-9)));
        const int quietFrames = std::max(1, static_cast<int>(std::ceil(play_to_test::kSettleQuietMs / dtMs_ - 1e-9)));
        std::map<std::string, std::string> prev = snapshot();
        std::map<std::string, int> lastChange;
        int still = 0;
        for (int frame = 1; frame <= maxFrames; ++frame) {
            if (command_cancelled())
                throw CommandError("cancelled", "play.to_test was cancelled; nothing was written.",
                                   "Run it again when you want the test.");
            engine_.step(1);
            std::map<std::string, std::string> cur = snapshot();
            bool moved = false;
            for (const auto& [name, text] : cur) {
                auto it = prev.find(name);
                if (it == prev.end() || it->second != text) {
                    moved = true;
                    lastChange[name] = frame;
                }
            }
            for (const auto& [name, text] : prev)
                if (!cur.count(name)) {
                    moved = true;
                    lastChange[name] = frame;
                }
            still = moved ? 0 : still + 1;
            if (still >= quietFrames) return {};
            prev = std::move(cur);
        }
        std::vector<std::string> names;
        for (const auto& [name, frame] : lastChange)
            if (frame > maxFrames - quietFrames) names.push_back(name);
        std::string list;
        for (std::size_t i = 0; i < names.size() && i < 4; ++i) list += (i ? ", " : "") + names[i];
        if (names.size() > 4) list += " and " + std::to_string(names.size() - 4) + " more";
        return "the game was not still after " + std::to_string(play_to_test::kSettleTimeoutMs) + " ms of engine time" +
               (list.empty() ? std::string() : ": " + list + " kept changing") +
               " (game.settle in the test waits the same time and fails the same way)";
    }

    // What a player would see now, filled into `step` (the shape of game.observe); why it is incomplete goes to `reasons`.
    void observe(Step& step, std::vector<std::string>& reasons) {
        Json obs = Json::object();
        obs["scene"] = scene();
        Json widgets = Json::array();
        CommandResult ui = engine_.commands().call("ui.state", Json::object());
        if (!ui.ok) {
            step.uiIncomplete = true;
            reasons.push_back("ui.state failed: " + error_text(ui));
        } else {
            if (ui.result.contains("widgets") && ui.result["widgets"].is_array())
                for (const Json& w : ui.result["widgets"]) {
                    if (!w.is_object() || !w.contains("id")) continue;
                    Json o = Json::object();
                    o["id"] = w["id"].is_string() ? w["id"] : Json(w["id"].dump());
                    if (w.contains("text") && !w["text"].is_null()) o["text"] = w["text"];
                    if (w.contains("value") && !w["value"].is_null()) o["value"] = w["value"];
                    o["visible"] = !is_false(w.value("visible", Json(true)));
                    o["interactable"] = w.contains("interactable") && w["interactable"] == true;
                    widgets.push_back(std::move(o));
                }
            if (is_false(ui.result.value("complete", Json(true)))) {
                step.uiIncomplete = true;
                std::string why = "ui.state could not list every widget";
                if (ui.result.contains("missing") && ui.result["missing"].is_number())
                    why += " (" + ui.result["missing"].dump() + " missing)";
                if (ui.result.contains("hint") && ui.result["hint"].is_string())
                    why += ": " + ui.result["hint"].get<std::string>();
                reasons.push_back(why);
            }
        }
        obs["widgets"] = std::move(widgets);
        Json state = Json::object();
        std::vector<std::string> missing;
        bool stateComplete = true;
        read_state(state, missing, stateComplete);
        for (const std::string& k : missing) reasons.push_back("game.state has no key '" + k + "'");
        if (!stateComplete)
            reasons.push_back(
                "game.state listed only part of the entities (it caps them): ask for a narrower key than 'entities'");
        step.missingKeys = missing;
        obs["state"] = std::move(state);
        const std::size_t now = error_count();
        obs["errors"] = static_cast<std::int64_t>(now >= errorBase_ ? now - errorBase_ : now);
        step.seen = play_to_test::rounded(obs);
    }

private:
    Engine& engine_;
    std::vector<std::string> keys_;
    double dtMs_ = 16.67;
    std::size_t errorBase_ = 0;
    int tweenTicks_ =
        0;  // a value that differs at every look while a tween runs, so "a tween is running" counts as moving

    std::string hit(Vec2 p) {
        const std::string code = "(() => { const e = ui.widgetAt(" + js_value_of(Json(p.x)) + ", " +
                                 js_value_of(Json(p.y)) + "); return e ? e.id : null; })()";
        CommandResult r = engine_.commands().call("script.eval", Json::object({{"code", code}}));
        if (!r.ok || !r.result.is_object() || !r.result.contains("value") || !r.result["value"].is_string()) return {};
        return r.result["value"].get<std::string>();
    }

    // The chosen keys of game.state: a top-level name or a dotted path inside one (the lookup game.observe does).
    void read_state(Json& values, std::vector<std::string>& missing, bool& complete) {
        if (keys_.empty()) return;
        bool wantEntities = false;
        for (const std::string& k : keys_)
            wantEntities = wantEntities || k == "entities" || k.rfind("entities.", 0) == 0;
        CommandResult gs =
            engine_.commands().call("game.state", wantEntities ? Json::object() : Json::object({{"maxEntities", 0}}));
        if (!gs.ok) {
            missing = keys_;
            return;
        }
        const Json& s = gs.result;
        if (wantEntities && (is_false(s.value("complete", Json(true))) || s.value("truncated", Json(false)) == true))
            complete = false;
        for (const std::string& key : keys_) {
            const Json* cur = s.contains(key) ? &s[key] : nullptr;
            if (!cur) {
                const Json* walk = &s;
                std::size_t from = 0;
                while (walk) {
                    const std::size_t dot = key.find('.', from);
                    const std::string part =
                        key.substr(from, dot == std::string::npos ? std::string::npos : dot - from);
                    if (!walk->is_object() || !walk->contains(part)) {
                        walk = nullptr;
                        break;
                    }
                    walk = &(*walk)[part];
                    if (dot == std::string::npos) break;
                    from = dot + 1;
                }
                cur = walk;
            }
            if (cur)
                values[key] = *cur;
            else
                missing.push_back(key);
        }
    }

    std::map<std::string, std::string> snapshot() {
        std::map<std::string, std::string> things;
        Json values = Json::object();
        std::vector<std::string> missing;
        bool complete = true;
        read_state(values, missing, complete);
        for (const std::string& k : keys_)
            things["game.state key '" + k + "'"] =
                values.contains(k) ? js_value_of(play_to_test::rounded(values[k], 1000.0)) : "(absent)";
        // The tweens, as game.settle sees them: one that is still running and will end holds the game back, and the number
        // of tweens of each kind is watched like a widget field.
        CommandResult tw = engine_.commands().call(
            "script.eval",
            Json::object({{"code", "typeof fa === 'object' && fa.$tweenActivity ? fa.$tweenActivity() : null"}}));
        if (tw.ok && tw.result.is_object() && tw.result.contains("value") && tw.result["value"].is_object()) {
            const Json& act = tw.result["value"];
            if (act.value("blocking", 0) > 0) things["tween running"] = std::to_string(++tweenTicks_);
            if (act.contains("counts") && act["counts"].is_object())
                for (auto it = act["counts"].begin(); it != act["counts"].end(); ++it)
                    things["tween " + it.key()] = js_value_of(it.value());
        }
        CommandResult ui = engine_.commands().call("ui.state", Json::object());
        if (ui.ok && ui.result.contains("widgets") && ui.result["widgets"].is_array())
            for (const Json& w : ui.result["widgets"]) {
                if (!w.is_object() || !w.contains("id")) continue;
                const std::string id = w["id"].is_string() ? w["id"].get<std::string>() : w["id"].dump();
                for (const char* f : {"rect", "text", "value", "visible", "interactable"})
                    things["widget '" + id + "' " + f] =
                        w.contains(f) ? js_value_of(play_to_test::rounded(w[f], 1000.0)) : "(absent)";
            }
        return things;
    }
};

struct Generated {
    TestSpec spec;
    int byId = 0, byPosition = 0, incomplete = 0;
    bool errorsCapped = false;  // more than 8 different errors: the file expects only the first 8
    int errorsLogged = 0;       // errors the replay logged
    int stoppedAt =
        -1;  // the step where the run stopped because it was incomplete (later inputs are not played); -1 = none
};

std::string joined(const std::vector<std::string>& v) {
    std::string out;
    for (std::size_t i = 0; i < v.size(); ++i) out += (i ? "; " : "") + v[i];
    return out;
}

Generated generate(const std::string& projectDir, const std::string& scene, const play_to_test::RecordedInput& rec,
                   const std::vector<std::string>& keys, const std::string& name, const std::string& source) {
    assets_detail::ProjectRootGuard root(projectDir);
    EngineConfig cfg = tooling_detail::headless_engine_config(projectDir, scene, false, RenderMode::OnDemand);
    const std::size_t errorsBefore = error_count();
    Engine engine;
    std::string err;
    if (!engine.init(cfg, nullptr, &err))
        throw CommandError(
            "failed", "The project did not start: " + err,
            "Run 'factoria run --headless --frames 5' to see the same problem, and fix the scene or script it names.");
    Live live(engine, keys);
    live.set_error_base(errorsBefore);

    Generated g;
    g.spec.name = name;
    g.spec.source = source;
    g.spec.keys = keys;
    g.spec.scene = scene.empty() ? live.scene() : scene;
    auto finish = [&](Step& step, std::vector<std::string>& reasons) {
        const std::string still = live.settle();
        if (!still.empty()) reasons.push_back(still);
        live.observe(step, reasons);
        step.incomplete = joined(reasons);
        if (!step.incomplete.empty()) ++g.incomplete;
        g.spec.steps.push_back(std::move(step));
    };
    {
        Step first;
        first.label = "load";
        std::vector<std::string> reasons;
        finish(first, reasons);
    }
    // The emitted test throws at the first incomplete step, so what follows could never run: the run stops there instead of
    // spending up to 200 settles on a game that never gets still.
    if (g.incomplete > 0) g.stoppedAt = 0;
    for (std::size_t i = 0; i < rec.inputs.size() && g.stoppedAt < 0; ++i) {
        if (command_cancelled())
            throw CommandError("cancelled", "play.to_test was cancelled; nothing was written.",
                               "Run it again when you want the test.");
        const Input& in = rec.inputs[i];
        Step step;
        std::string id;
        Vec2 centre;
        if (in.kind == Input::Kind::Click || in.kind == Input::Kind::Touch) id = live.widget_at(in.position, centre);
        if (in.kind == Input::Kind::Click || in.kind == Input::Kind::Touch) ++(id.empty() ? g.byPosition : g.byId);
        step.label = play_to_test::input_label(in, id);
        step.ops = play_to_test::ops_for(in, id, centre);
        std::vector<std::string> reasons;
        for (const Op& op : step.ops) live.run(op, reasons);
        finish(step, reasons);
        if (g.incomplete > 0) g.stoppedAt = static_cast<int>(i) + 1;
    }
    // The errors the replay logged: the test fails on any error it does not expect, so it must say it expects these.
    const std::size_t errorsSeen = error_count() >= errorsBefore ? error_count() - errorsBefore : 0;
    if (errorsSeen > 0) {
        const auto logs = recent_logs(200, LogLevel::Error, 0);
        const std::size_t take = std::min(errorsSeen, logs.size());
        for (std::size_t i = logs.size() - take; i < logs.size(); ++i) {
            std::string line = logs[i].message.substr(0, logs[i].message.find_first_of("\r\n"));
            if (line.size() > 160) {
                std::size_t cut = 160;  // never inside a UTF-8 sequence: the text must stay a part of the real message
                while (cut > 0 && (static_cast<unsigned char>(line[cut]) & 0xC0) == 0x80) --cut;
                line.resize(cut);
            }
            if (line.empty() || std::find(g.spec.expectedErrors.begin(), g.spec.expectedErrors.end(), line) !=
                                    g.spec.expectedErrors.end())
                continue;
            if (g.spec.expectedErrors.size() < 8)
                g.spec.expectedErrors.push_back(line);
            else
                g.errorsCapped = true;
        }
        g.errorsLogged = static_cast<int>(std::min<std::size_t>(errorsSeen, 1000000));
    }
    engine.shutdown();
    return g;
}

// ------------------------------------------------------------------------------------------------ the command

// Folder names of the sessions of the project (the ones with a session.json), newest first.
std::vector<std::string> session_names(const std::string& projectDir) {
    std::vector<std::string> names;
    std::error_code ec;
    const stdfs::path dir = stdfs::path(projectDir) / kPlaySessionsDir;
    for (stdfs::directory_iterator it(fs::os_path(dir), ec), end; !ec && it != end; it.increment(ec))
        if (it->is_directory(ec) && stdfs::exists(it->path() / "session.json", ec))
            names.push_back(fs::path_to_utf8(it->path().filename()));
    std::sort(names.rbegin(), names.rend());
    return names;
}

std::string clean_stem(const std::string& s) {
    std::string out;
    for (const char c : s)
        out += (std::isalnum(static_cast<unsigned char>(c)) || c == '-' || c == '_' || c == '.') ? c : '_';
    while (!out.empty() && out.front() == '.') out.erase(out.begin());
    return out.empty() ? "recorded" : out;
}

Json read_json(const stdfs::path& p, const std::string& pointer, const std::string& what) {
    auto j = load_json_file(fs::path_to_utf8(p));
    if (!j.ok()) bad(pointer, what + " cannot be read: " + j.error().message, j.error().hint);
    return j.value();
}

Json run_play_to_test(const Json& a, const std::string& projectDir) {
    tooling_detail::require_project_dir(projectDir, "play.to_test");
    const std::string session = tooling_detail::arg_string(a, "session", false);
    const std::string input = tooling_detail::arg_string(a, "input", false);
    if (session.empty() == input.empty())
        bad(session.empty() ? "/session" : "/input",
            session.empty() ? "give exactly one of `session` and `input`, and neither was given."
                            : "give exactly one of `session` and `input`, and both were given.",
            "`session` is the name of a recorded play session (play.sessions lists them); `input` is a "
            "project-relative input "
            "replay file such as one `input.record` wrote.");
    std::vector<std::string> keys;
    if (a.contains("keys") && !a["keys"].is_null()) {
        if (!a["keys"].is_array())
            bad("/keys", "must be a list of game.state keys such as [\"score\", \"scene\"].",
                "game.state lists the keys it has; a dotted name reaches inside one.");
        for (std::size_t i = 0; i < a["keys"].size(); ++i) {
            const Json& k = a["keys"][i];
            if (!k.is_string() || k.get<std::string>().empty())
                bad("/keys/" + std::to_string(i), "must be the name of a game.state key, a non-empty string.",
                    "For example \"score\"; game.state lists the keys it has.");
            keys.push_back(k.get<std::string>());
        }
        if (keys.size() > 50)
            bad("/keys", "lists " + std::to_string(keys.size()) + " keys; at most 50.", "Watch the few that matter.");
    }
    const bool overwrite = tooling_detail::arg_bool(a, "overwrite", false);

    // Where the test goes (judged before anything is read or run).
    stdfs::path sessionDir;
    std::string base;
    if (!session.empty()) {
        if (session.find_first_of("/\\") != std::string::npos || session == "." || session == "..")
            bad("/session", "'" + session + "' is not a session name.",
                "Pass the folder name play.sessions lists, such as 20260131-142500.");
        base = session;
        sessionDir = stdfs::path(projectDir) / kPlaySessionsDir / fs::path_from_utf8(session);
    } else {
        const stdfs::path p = fs::path_from_utf8(input);
        std::string stem = fs::path_to_utf8(p.stem());
        if (stem == "input") stem = fs::path_to_utf8(p.parent_path().filename());
        base = stem;
    }
    base = clean_stem(base);
    const std::string outArg = tooling_detail::arg_string(a, "out", false);
    const std::string out = outArg.empty() ? "tests/" + base + ".test.js" : outArg;
    const stdfs::path outPath = assets_detail::project_write_file(projectDir, out);
    if (out.size() < 8 || out.compare(out.size() - 8, 8, ".test.js") != 0)
        bad("/out", "'" + out + "' does not end in .test.js, so project.test would not run it.",
            "Name it like tests/" + base + ".test.js.");
    std::error_code ec;
    if (stdfs::exists(fs::os_path(outPath), ec) && !overwrite)
        bad("/out", "'" + assets_detail::output_spelling(out) + "' already exists.",
            "Pass \"overwrite\": true to replace it (a test you edited is lost), or another `out`.");

    // What was recorded.
    std::string scene, source;
    Json recorded;
    if (!session.empty()) {
        if (!stdfs::exists(fs::os_path(sessionDir / "session.json"), ec)) {
            const std::vector<std::string> names = session_names(projectDir);
            bad("/session",
                "no session named '" + session + "' in " + std::string(kPlaySessionsDir) + ". " +
                    did_you_mean(session, names),
                names.empty() ? "Record one first: play in the editor, or run play.auto; play.sessions lists them."
                              : "play.sessions lists the sessions.");
        }
        const Json sj = read_json(sessionDir / "session.json", "/session", "the session's session.json");
        scene = session_text(sj, "scene");
        std::string file = session_text(sj, "inputFile", "input.json");
        if (file.find_first_of("/\\") != std::string::npos || file.empty()) file = "input.json";
        if (!stdfs::exists(fs::os_path(sessionDir / fs::path_from_utf8(file)), ec))
            bad("/session", "session '" + session + "' has no " + file + ".",
                "Only a session that recorded input can become a test.");
        recorded = read_json(sessionDir / fs::path_from_utf8(file), "/session", "the session's " + file);
        source = "the play session " + session;
    } else {
        const stdfs::path p = assets_detail::project_file(projectDir, input);
        if (!stdfs::exists(fs::os_path(p), ec))
            bad("/input", "'" + input + "' does not exist in the project.",
                "Pass a project-relative input replay file, such as one input.record wrote.");
        recorded = read_json(p, "/input", "the input file");
        source = "the input file " + assets_detail::output_spelling(input);
    }
    if (!recorded.is_object() || !recorded.contains("frames") || !recorded["frames"].is_object())
        bad(session.empty() ? "/input" : "/session", "the recorded input has no \"frames\" object.",
            "It is the input replay format: {\"frames\": {\"12\": {\"mouse\": {...}}}, \"timing\": [...]}.");

    std::vector<std::string> actionNames;
    {
        auto pj = load_json_file(fs::path_to_utf8(stdfs::path(projectDir) / "factoria.json"));
        if (pj.ok() && pj.value().contains("input") && pj.value()["input"].is_object() &&
            pj.value()["input"].contains("actions") && pj.value()["input"]["actions"].is_object())
            for (auto it = pj.value()["input"]["actions"].begin(); it != pj.value()["input"]["actions"].end(); ++it)
                actionNames.push_back(it.key());
    }
    const play_to_test::RecordedInput rec = play_to_test::read_recorded_input(recorded, actionNames);
    const std::string where = session.empty() ? "/input" : "/session";
    if (rec.inputs.empty())
        bad(where, "the recording has no click, tap, key, action or Back press to turn into steps.",
            "Play a few seconds with the mouse, keyboard or touch while recording, or use play.auto with a bot that "
            "presses actions." +
                (rec.skipped.empty() ? std::string() : " Left out: " + joined(rec.skipped)));
    if (rec.inputs.size() > static_cast<std::size_t>(play_to_test::kMaxSteps))
        bad(where,
            "the recording has " + std::to_string(rec.inputs.size()) + " inputs; a test takes at most " +
                std::to_string(play_to_test::kMaxSteps) + " steps.",
            "Record a shorter session of the part you want to protect: a long test is slow and breaks at the first "
            "change.");
    if (!scene.empty() && !stdfs::exists(fs::os_path(stdfs::path(projectDir) / fs::path_from_utf8(scene)), ec) &&
        !fs::is_absolute(scene))
        bad(where, "the recording started in the scene '" + scene + "', which the project no longer has.",
            "Restore the scene, or record the session again.");

    Generated g = generate(projectDir, scene, rec, keys, base, source);
    const std::string text = play_to_test::emit_play_test(g.spec);
    auto written = fs::write_text(fs::path_to_utf8(outPath), text);
    if (!written.ok())
        throw CommandError("write_failed", "Cannot write " + out + ": " + written.error().message,
                           written.error().hint);

    const std::string shown = assets_detail::output_spelling(out);
    Json result = Json::object();
    result["path"] = shown;
    result["steps"] =
        static_cast<int>(g.spec.steps.size()) - 1;  // the inputs played: fewer than recorded when it stopped
    result["recordedInputs"] = static_cast<int>(rec.inputs.size());
    result["stoppedAt"] = g.stoppedAt < 0 ? Json(nullptr) : Json(g.stoppedAt);
    result["byId"] = g.byId;
    result["byPosition"] = g.byPosition;
    result["incomplete"] = g.incomplete;
    result["scene"] = g.spec.scene;
    result["skipped"] = Json(rec.skipped);
    Json next = Json::array();
    next.push_back("Run it: factoria call project.test '{\"files\":[\"" + shown +
                   "\"]}'. It passes on the game as it is now.");
    next.push_back("Read " + shown +
                   ": each game.expectSeen is what the game showed, not what it should show. Delete the widgets and "
                   "numbers that do not matter, then change the game and run it again to see a failure name its step.");
    if (g.incomplete > 0) {
        std::string first;
        for (const Step& s : g.spec.steps)
            if (!s.incomplete.empty()) {
                first = s.label + ": " + s.incomplete;
                break;
            }
        next.push_back(std::to_string(g.incomplete) +
                       " step(s) could not be observed completely, so the test throws at the first of them (first: " +
                       first + "). Fix that and write the test again with \"overwrite\": true.");
        next.push_back(
            "The run stopped at step " + std::to_string(g.stoppedAt) + " of " + std::to_string(rec.inputs.size()) +
            " recorded inputs and wrote the steps so far plus that throw: " + "the test could not go past it, so the " +
            std::to_string(rec.inputs.size() - static_cast<std::size_t>(g.stoppedAt)) +
            " input(s) after it are not in the file.");
    }
    if (g.byPosition > 0)
        next.push_back(std::to_string(g.byPosition) + " click(s) or touch(es) replay by position (they hit no "
                                                      "interactable widget, or a slider away from its centre): "
                                                      "they break when the layout moves. Make the target a Button or "
                                                      "give it an Interactable so it replays by id.");
    if (!g.spec.expectedErrors.empty())
        next.push_back(
            "The game logged " + std::to_string(g.errorsLogged) +
            " error(s) while the recording was replayed, and a test fails on an error it does not expect, so the "
            "file has game.expectErrors(...) for them (the first line of each message). Fix the game and delete "
            "those lines, or keep them if the errors are the point of the test; an expected error that never comes "
            "fails the test too.");
    if (g.errorsCapped)
        next.push_back(
            "The game logged more than 8 different errors and the file expects only the first 8, so the test still "
            "fails on the others: fix the game, or add game.expectErrors(...) for them by hand.");
    if (!rec.skipped.empty()) next.push_back("Left out of the test: " + joined(rec.skipped) + ".");
    if (keys.empty())
        next.push_back("The test checks the scene, the widgets and the error count only; pass keys (game.state keys "
                       "such as \"score\") to "
                       "check game state too.");
    result["nextSteps"] = std::move(next);
    return result;
}

}  // namespace

void register_play_to_test_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo c;
    c.name = "play.to_test";
    c.category = "play";
    c.readOnly = false;
    c.summary = "Turn a recorded play session into a factoria:test file: each click, tap, key or action becomes a step "
                "that waits until the game is still and checks what the player sees.";
    c.description =
        "Plays a recorded session (play.sessions lists them; the editor's Play and play.auto write them) or an input "
        "replay file in a second headless engine and writes tests/<name>.test.js. At every click, tap, key press, "
        "action "
        "press or Back press it writes a step: a click or tap on an interactable widget becomes game.click(\"<widget "
        "id>\") "
        "(the topmost widget under the pointer), a click on anything else becomes game.click({ x, y }) (\"by "
        "position\", "
        "counted in byPosition: it breaks when the layout moves), keys and actions become game.tapKey / game.keyDown / "
        "game.press. After each step the test calls game.settle (waits until nothing moved for 200 ms of engine time) "
        "and "
        "game.expectSeen with what the game showed: the scene, the error count, the widgets that are new or changed "
        "since "
        "the step before (id, text, value, visible, interactable) and the game.state keys you named in `keys`. Step 0 "
        "loads the scene and lists every widget. docs/DEBUGGING.md, \"From a session to a test\"." FA_COMMAND_DETAILS
        "The test is a record of what the game did when it was written, not of "
        "what it should do: read it, drop what does not matter, and write it again with overwrite after a deliberate "
        "change. A step that could not be observed completely (a widget list ui.state could not finish, a key "
        "game.state "
        "does not have, a game that never settles) is never dropped and never passes: it stays in the test as a throw "
        "that "
        "names the step, what could not be observed and how to write it again, and is counted in `incomplete`. Holds "
        "longer than 2 frames "
        "keep the key down for as many frames; two inputs held at the same time are played one after the other; "
        "gamepad "
        "input, the clipboard and http answers are not turned into steps (`skipped` and nextSteps say "
        "so). "
        "The recorded inputs are played one after another, each followed by game.settle: the time between two inputs "
        "is NOT reproduced, so a bug that depends on how long the player waited may not reproduce. The first "
        "incomplete "
        "step stops the run (the steps so far and that throw are written; `stoppedAt` says where). A click on a Slider "
        "that is not near its centre is written by position, since game.click(\"id\") clicks the centre. Scene props "
        "the "
        "player changed are not kept. The errors the game logged during the replay become game.expectErrors lines. "
        "A recording of more than 200 inputs is refused. Refuses to overwrite an existing file unless overwrite is "
        "true. "
        "Example: {\"session\":\"20260131-142500\",\"keys\":[\"score\"]}. Returns {path, steps (the inputs played), "
        "recordedInputs, "
        "stoppedAt (null, or the step where an incomplete one stopped the run), byId, byPosition, "
        "incomplete, nextSteps, scene, skipped}." FA_COMMAND_DETAILS;
    c.inputSchema = Json::parse(R"({"type":"object","additionalProperties":false,"properties":{
        "session":{"type":"string","description":"Name of a recorded play session (the folder under .factoria/sessions/ that play.sessions lists). Give exactly one of session and input."},
        "input":{"type":"string","description":"Project-relative input replay file ({\"frames\": {...}}, what input.record or factoria run --input uses). The test starts in the project's main scene. Give exactly one of session and input."},
        "out":{"type":"string","description":"Project-relative file to write; must end in .test.js. Default: tests/<session>.test.js (tests/<file name>.test.js for an input file)."},
        "keys":{"type":"array","items":{"type":"string"},"description":"game.state keys to watch and to check after every step, such as \"score\" (a dotted name reaches inside one). Default: none; the test checks the scene, the widgets and the error count."},
        "overwrite":{"type":"boolean","default":false,"description":"Replace the file when it exists. Without it an existing file is an error, so a test you edited is never lost."}}})");
    assets_detail::mark_paths(c.inputSchema, "read", {"input"});
    assets_detail::mark_paths(c.inputSchema, "write", {"out"});
    registry.add(c, [projectDir](const Json& a) { return run_play_to_test(a, projectDir); });
    // It writes one project file (the test) and runs its own engine: it changes nothing of the game that is running.
    registry.declare_capabilities("play.to_test", capability_sets::writes_project());
}

}  // namespace fa
