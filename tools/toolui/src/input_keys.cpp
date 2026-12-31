// Key names, shortcuts as data and the makers of events (docs/design/TOOLUI.md, "Input").
#include <array>
#include <cstddef>

#include "clip.h"
#include "fa/core/strings.h"
#include "fa/toolui/input.h"

namespace fa::toolui {

namespace {

constexpr std::array<std::string_view, std::size_t(UiKey::Count)> kKeyNames{
    "",          "A",         "B",           "C",
    "D",         "E",         "F",           "G",
    "H",         "I",         "J",           "K",
    "L",         "M",         "N",           "O",
    "P",         "Q",         "R",           "S",
    "T",         "U",         "V",           "W",
    "X",         "Y",         "Z",           "0",
    "1",         "2",         "3",           "4",
    "5",         "6",         "7",           "8",
    "9",         "Space",     "Enter",       "Escape",
    "Tab",       "Backspace", "Insert",      "Delete",
    "Left",      "Right",     "Up",          "Down",
    "PageUp",    "PageDown",  "Home",        "End",
    "F1",        "F2",        "F3",          "F4",
    "F5",        "F6",        "F7",          "F8",
    "F9",        "F10",       "F11",         "F12",
    "Minus",     "Equal",     "LeftBracket", "RightBracket",
    "Backslash", "Semicolon", "Apostrophe",  "Comma",
    "Period",    "Slash",     "GraveAccent", "Menu"};
static_assert(kKeyNames.back() == "Menu", "a name for every key");

}  // namespace

std::string_view ui_key_name(UiKey key) {
    return std::size_t(key) < kKeyNames.size() ? kKeyNames[std::size_t(key)] : std::string_view();
}

std::optional<UiKey> ui_key_from_name(std::string_view name) {
    const std::string lower = to_lower(name);
    for (std::size_t i = 1; i < kKeyNames.size(); ++i)
        if (to_lower(kKeyNames[i]) == lower) return UiKey(i);
    if (lower == "esc") return UiKey::Escape;
    if (lower == "return") return UiKey::Enter;
    if (lower == "del") return UiKey::Delete;
    return std::nullopt;
}

bool Shortcut::matches(UiKey pressed, std::uint8_t held, bool mac) const {
    if (empty() || pressed != key) return false;
    const std::uint8_t wanted = std::uint8_t(modifiers | (primary ? (mac ? mods::kSuper : mods::kCtrl) : 0));
    return std::uint8_t(held & (mods::kShift | mods::kCtrl | mods::kAlt | mods::kSuper)) == wanted;
}

Result<Shortcut> parse_shortcut(std::string_view text) {
    const std::string whole = clipped(std::string(text), 64);
    const auto fail = [&](const std::string& why) {
        return Error{"shortcut '" + whole + "': " + why,
                     "Write the modifiers and one key with + between them, as \"Mod+Shift+Z\" (Mod is Cmd on macOS, "
                     "Ctrl elsewhere)."};
    };
    Shortcut out;
    std::string_view rest = text;
    if (rest.size() > 64) return fail("too long");
    for (;;) {
        const std::size_t plus = rest.find('+');
        const std::string part(trim(rest.substr(0, plus)));
        const std::string lower = to_lower(part);
        if (plus == std::string_view::npos) {
            const auto key = ui_key_from_name(part);
            if (!key) return fail("there is no key '" + clipped(part, 32) + "'");
            out.key = *key;
            return out;
        }
        if (lower == "mod")
            out.primary = true;
        else if (lower == "shift")
            out.modifiers |= mods::kShift;
        else if (lower == "ctrl" || lower == "control")
            out.modifiers |= mods::kCtrl;
        else if (lower == "alt" || lower == "option")
            out.modifiers |= mods::kAlt;
        else if (lower == "cmd" || lower == "command" || lower == "super" || lower == "win")
            out.modifiers |= mods::kSuper;
        else
            return fail("there is no modifier '" + clipped(part, 32) + "'");
        rest = rest.substr(plus + 1);
    }
}

std::string shortcut_label(const Shortcut& shortcut, bool mac) {
    if (shortcut.empty()) return {};
    const std::uint8_t held =
        std::uint8_t(shortcut.modifiers | (shortcut.primary ? (mac ? mods::kSuper : mods::kCtrl) : 0));
    std::string out;
    if (held & mods::kCtrl) out += "Ctrl+";
    if (held & mods::kAlt) out += mac ? "Option+" : "Alt+";
    if (held & mods::kShift) out += "Shift+";
    if (held & mods::kSuper) out += mac ? "Cmd+" : "Super+";
    out += ui_key_name(shortcut.key);
    return out;
}

InputEvent InputEvent::move(float x, float y, double time, std::uint8_t modifiers) {
    InputEvent e;
    e.x = x;
    e.y = y;
    e.time = time;
    e.modifiers = modifiers;
    return e;
}

InputEvent InputEvent::down(float x, float y, double time, PointerButton button, std::uint8_t modifiers) {
    InputEvent e = move(x, y, time);
    e.type = EventType::PointerDown;
    e.button = button;
    e.modifiers = modifiers;
    return e;
}

InputEvent InputEvent::up(float x, float y, double time, PointerButton button, std::uint8_t modifiers) {
    InputEvent e = down(x, y, time, button, modifiers);
    e.type = EventType::PointerUp;
    return e;
}

InputEvent InputEvent::leave(double time) {
    InputEvent e;
    e.type = EventType::PointerLeave;
    e.time = time;
    return e;
}

InputEvent InputEvent::cancel(double time) {
    InputEvent e = leave(time);
    e.type = EventType::PointerCancel;
    return e;
}

InputEvent InputEvent::wheel(float x, float y, float dx, float dy, bool precise, double time, std::uint8_t modifiers) {
    InputEvent e = move(x, y, time);
    e.type = EventType::Wheel;
    e.dx = dx;
    e.dy = dy;
    e.precise = precise;
    e.modifiers = modifiers;
    return e;
}

InputEvent InputEvent::pinch(float x, float y, float magnification, double time) {
    InputEvent e = move(x, y, time);
    e.type = EventType::Pinch;
    e.dy = magnification;
    return e;
}

InputEvent InputEvent::key_down(UiKey key, std::uint8_t modifiers, double time, bool repeat) {
    InputEvent e;
    e.type = EventType::KeyDown;
    e.key = key;
    e.modifiers = modifiers;
    e.time = time;
    e.repeat = repeat;
    return e;
}

InputEvent InputEvent::key_up(UiKey key, std::uint8_t modifiers, double time) {
    InputEvent e = key_down(key, modifiers, time);
    e.type = EventType::KeyUp;
    return e;
}

InputEvent InputEvent::typed(std::string text, double time) {
    InputEvent e;
    e.type = EventType::Text;
    e.text = std::move(text);
    e.time = time;
    return e;
}

InputEvent InputEvent::composition(std::string text, int caret, int selection, double time) {
    InputEvent e = typed(std::move(text), time);
    e.type = EventType::Composition;
    e.caret = caret;
    e.selection = selection;
    return e;
}

InputEvent InputEvent::commit(std::string text, double time) {
    InputEvent e = typed(std::move(text), time);
    e.type = EventType::CompositionCommit;
    return e;
}

InputEvent InputEvent::window_focus(bool focused, double time) {
    InputEvent e;
    e.type = EventType::WindowFocus;
    e.focused = focused;
    e.time = time;
    return e;
}

}  // namespace fa::toolui
