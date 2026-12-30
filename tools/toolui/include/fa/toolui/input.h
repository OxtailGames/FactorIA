// What goes into a window of the tools' own interface and what comes out of its nodes (docs/design/TOOLUI.md, "Input"):
// the events a host feeds it (pointer, wheel, keys, typed text, the input method's composition), what each node does
// with them, what happened to a node since the last build, the steps of an edit and what a loop that draws on demand has
// to do next. Plain values: the host takes them from its window and gives the time in seconds. No window and no clock.
#pragma once

#include <cstddef>
#include <cstdint>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/toolui/layout.h"

namespace fa::toolui {

// ---- Keys and shortcuts ----------------------------------------------------------------------------------------------

// The keys the interface knows. The names are those of fa::key_name ("A", "1", "Enter", "PageUp"...), plus "Menu" (the
// context menu key), so a host maps one to the other by name.
enum class UiKey : std::uint8_t {
    None,
    A,
    B,
    C,
    D,
    E,
    F,
    G,
    H,
    I,
    J,
    K,
    L,
    M,
    N,
    O,
    P,
    Q,
    R,
    S,
    T,
    U,
    V,
    W,
    X,
    Y,
    Z,
    Num0,
    Num1,
    Num2,
    Num3,
    Num4,
    Num5,
    Num6,
    Num7,
    Num8,
    Num9,
    Space,
    Enter,
    Escape,
    Tab,
    Backspace,
    Insert,
    Delete,
    Left,
    Right,
    Up,
    Down,
    PageUp,
    PageDown,
    Home,
    End,
    F1,
    F2,
    F3,
    F4,
    F5,
    F6,
    F7,
    F8,
    F9,
    F10,
    F11,
    F12,
    Minus,
    Equal,
    LeftBracket,
    RightBracket,
    Backslash,
    Semicolon,
    Apostrophe,
    Comma,
    Period,
    Slash,
    GraveAccent,
    Menu,
    Count
};
std::string_view ui_key_name(UiKey key);  // "" for None
std::optional<UiKey> ui_key_from_name(std::string_view name);

// Modifier keys as bits, the values of fa::modifier.
namespace mods {
inline constexpr std::uint8_t kShift = 1, kCtrl = 2, kAlt = 4, kSuper = 8;
}

// A shortcut as data: "Mod+Shift+Z". "Mod" is the platform's own modifier, Cmd on macOS and Ctrl elsewhere.
struct Shortcut {
    UiKey key = UiKey::None;
    bool primary = false;        // "Mod"
    std::uint8_t modifiers = 0;  // mods:: bits besides it

    bool empty() const { return key == UiKey::None; }
    // Exactly these modifiers are held. `mac`: "Mod" is Cmd (Super), else Ctrl.
    bool matches(UiKey pressed, std::uint8_t held, bool mac) const;
    friend bool operator==(const Shortcut&, const Shortcut&) = default;
};
// The modifiers: "Mod", "Ctrl", "Shift", "Alt" (or "Option"), "Cmd" (or "Super", "Win"), then one key; any case.
Result<Shortcut> parse_shortcut(std::string_view text);
// "Cmd+Shift+Z" on macOS, "Ctrl+Shift+Z" elsewhere: what a tooltip and a menu show.
std::string shortcut_label(const Shortcut& shortcut, bool mac);

// ---- Events in ---------------------------------------------------------------------------------------------------------

enum class PointerButton : std::uint8_t { Primary, Secondary, Middle };

enum class EventType : std::uint8_t {
    PointerMove,
    PointerDown,
    PointerUp,
    PointerLeave,   // the pointer left the window
    PointerCancel,  // the system took the pointer away (a touch cancelled)
    Wheel,
    KeyDown,
    KeyUp,
    Text,               // typed characters
    Composition,        // the input method's pre-edit string; an empty one ends it
    CompositionCommit,  // the input method finished: the text is typed
    WindowFocus,        // the window gained or lost the keyboard
    SetValue,           // a value given to the node at a point (the registry's "set")
    Pinch,              // two fingers of a trackpad apart or together (InputEvent::pinch)
};

struct InputEvent {
    EventType type = EventType::PointerMove;
    double time = 0.0;         // seconds, from any origin, never going back
    float x = 0.0f, y = 0.0f;  // pixels of the framebuffer
    PointerButton button = PointerButton::Primary;
    bool touch = false;  // a finger: there is no hover once it lifts, and dragging pans a scroll area
    // Of a wheel: how far the view moves, positive to the right and DOWN (toward the end). With `precise` in logical
    // units (a trackpad, fractions kept), else in notches of the wheel.
    float dx = 0.0f, dy = 0.0f;
    bool precise = false;
    UiKey key = UiKey::None;
    std::uint8_t modifiers = 0;  // mods:: bits held
    bool repeat = false;
    std::string text;              // UTF-8
    int caret = 0, selection = 0;  // of a composition, in code points
    bool focused = true;           // of WindowFocus
    Json value;                    // of SetValue

    static InputEvent move(float x, float y, double time = 0.0, std::uint8_t modifiers = 0);
    static InputEvent down(float x, float y, double time = 0.0, PointerButton button = PointerButton::Primary,
                           std::uint8_t modifiers = 0);
    static InputEvent up(float x, float y, double time = 0.0, PointerButton button = PointerButton::Primary,
                         std::uint8_t modifiers = 0);
    static InputEvent leave(double time = 0.0);
    static InputEvent cancel(double time = 0.0);  // EventType::PointerCancel
    static InputEvent wheel(float x, float y, float dx, float dy, bool precise = false, double time = 0.0,
                            std::uint8_t modifiers = 0);
    // `magnification` as the platform gives it for one step: 0.05 is five percent more. It goes to what takes the wheel.
    static InputEvent pinch(float x, float y, float magnification, double time = 0.0);
    static InputEvent key_down(UiKey key, std::uint8_t modifiers = 0, double time = 0.0, bool repeat = false);
    static InputEvent key_up(UiKey key, std::uint8_t modifiers = 0, double time = 0.0);
    static InputEvent typed(std::string text, double time = 0.0);
    static InputEvent composition(std::string text, int caret, int selection = 0, double time = 0.0);
    static InputEvent commit(std::string text, double time = 0.0);
    static InputEvent window_focus(bool focused, double time = 0.0);
};

// What became of an event.
struct InputResult {
    bool used = false;  // the interface took it: the host does nothing else with it
    bool host = false;  // it is for another owner, the foreign node `owner` (the game view)
    std::string owner;
    std::string left;  // the foreign node the pointer has just left, so the host can tell it
};

// ---- What a node does, and what happened to it --------------------------------------------------------------------------

// Whether Escape or a press outside closes a node (a popup, a menu, a dialog): the node gets `dismissed`.
enum class Dismiss : std::uint8_t {
    None,
    Escape,   // Escape
    Outside,  // Escape, or a press outside, which still does what it would
    Swallow,  // Escape, or a press outside, which is used up (a menu)
};
// The arrows that move the focus among the focusable nodes inside a node, which Tab then takes as one stop.
enum class FocusGroup : std::uint8_t { None, Horizontal, Vertical, Both };

// What a node does with the pointer and the keyboard. A node with none of these lets the pointer through to what it is
// inside of.
struct Interaction {
    bool click = false;     // hot, pressed, clicked, double clicked; Enter and Space press it
    bool drag = false;      // a press that moves past the threshold drags
    bool focus = false;     // the keyboard can be on it, in the order of the tree
    bool text = false;      // takes typed text and the input method (and the focus)
    bool passUndo = false;  // of a text node with nothing to undo: Mod+Z goes on to the shortcuts and the host
    bool passRedo = false;  // the same for Shift+Mod+Z (and Ctrl+Y outside macOS)
    bool arrows = false;    // takes the arrows, Home, End and the page keys itself (a slider)
    bool tabs = false;      // takes Tab itself (an editor of several lines)
    bool tabsOnly = false;  // with `tabs`: Shift+Tab is not its own, and moves the keyboard back
    bool set = false;       // takes a value from the registry
    bool context = false;   // has a context menu: the right button, Shift+F10, the menu key
    bool foreign = false;   // another owner's rectangle: what happens inside it is the host's
    bool hover = false;     // hot under the pointer (a tooltip) without doing anything
    bool wheel = false;     // takes the wheel itself (a canvas that zooms)
    // The axes of the wheel it takes then: the other goes on to what holds it.
    ScrollAxis wheelAxes = ScrollAxis::Both;
    // There is nothing more that way (up, or down): the wheel goes on to what holds it, as at the end of a scroll area.
    bool wheelAtStart = false;
    bool wheelAtEnd = false;
    bool wheelZooms = false;     // a wheel held with Ctrl or Cmd zooms it: that one it keeps at both ends
    bool motion = false;         // needs a build on every move of the pointer over it
    bool passThrough = false;    // the pointer goes through it and all it holds (a tooltip)
    bool live = false;           // its picture changes every frame (a running game view)
    bool presses = false;        // gets every press of the main button as it happens (FieldInput::Kind::Press)
    bool modal = false;          // keeps the pointer and the keyboard in while it is shown
    bool shortcutScope = false;  // the shortcuts inside it work while the focus is inside it
    // Of a panel, in a window whose presses take no keyboard (InputSettings::pressTakesKeyboard): a press inside it that
    // is not on a text field gives the keyboard to the canvas under the press (a node with `pan`); under none, it stays
    // on the panel's canvas that has it, or goes to the panel itself if the keyboard can be on it, or to its first
    // canvas. Its keys then work after a click anywhere in it.
    bool keepsKeyboard = false;
    // With keepsKeyboard above it: a node the panel's keyboard goes to, as one with `pan` (a grid edited in place).
    bool panelKeys = false;
    Dismiss dismiss = Dismiss::None;
    FocusGroup group = FocusGroup::None;
    bool groupAtSelected = false;  // Tab enters the group at its selected node, not where it was last
    // A drag that starts here is the nearest ancestor's with `drag` (a row of a list: the list's, which stays declared
    // when the row scrolls out).
    bool dragUp = false;
    Shortcut shortcut;    // presses the node from the keyboard
    bool escape = false;  // takes Escape itself while the keyboard is on it (typing a number)
    // Gets Escape and Enter while the pointer is over it or the keyboard is inside its shortcut scope (with the keyboard
    // nowhere: the pointer was last pressed inside it): a canvas with a gesture to confirm or give up. A drag to cancel,
    // a popup to close, a text being typed and, for Enter, a control the keyboard was walked to come first.
    bool confirms = false;
    bool hollow = false;  // the pointer goes through it, and not through what it holds
    bool spins = false;   // painted another way as time passes: frames are asked for while some of it can be seen
    // Its view is panned: a drag of the middle button, or of the main one while Space is held, is its own
    // (Response::panDrag), also when it begins on something inside it.
    bool pan = false;
    // The secondary button (and Ctrl with the main one on macOS) presses and drags it as the main one does (a canvas that
    // paints with a second colour): `presses` and the drag say which it was. It asks for no context menu then.
    bool secondary = false;
};

// One key or piece of text that reached a node, in the order it arrived. Press: a press of the main button on a node
// that asks for it (Interaction::presses).
struct FieldInput {
    enum class Kind : std::uint8_t { Key, Text, Commit, Press };
    Kind kind = Kind::Key;
    UiKey key = UiKey::None;
    std::uint8_t modifiers = 0;
    bool repeat = false;
    std::string text;
    int presses = 0;         // of a Press: 1, 2 (a double one), 3, in the same place and close together
    Vec2 at;                 // of a Press: logical units from the node's top left, where it was on screen
    bool secondary = false;  // of a Press: with the secondary button (Interaction::secondary)
};

// What happened to a node since the last build, and how it is now.
struct Response {
    bool hovered = false, pressed = false, focused = false;  // now
    bool focusGained = false, focusLost = false;
    bool focusResumed = false;  // it came back with give_back_focus(): a text field keeps its caret
    int clicks = 0;             // times it was pressed: pointer, Enter, Space, its shortcut
    bool doubleClicked = false;
    bool context = false;        // its context menu was asked for
    std::uint8_t modifiers = 0;  // mods:: bits held at the press of the last click, context menu or start of a drag
    bool middle = false;         // the middle button (closing a tab)
    std::uint8_t held = 0;       // of a drag: mods:: bits held at its last movement
    bool dismissed = false;      // Escape or a press outside: stop declaring it
    bool escaped = false;        // of a dismissed one: it was Escape (what it did may be given up)
    bool dragStarted = false, dragging = false, dragEnded = false, dragCancelled = false;
    Vec2 dragTotal;  // logical units from where the press began
    Vec2 dragDelta;  // logical units since the last build
    Vec2 pointer;    // logical units from the node's top left, where it was on screen
    Vec2 wheel;      // notches or logical units, as in the events, since the last build
    bool preciseWheel = false;
    std::uint8_t wheelModifiers = 0;  // mods:: bits held at the last movement of the wheel
    float pinch = 1.0f;               // the factor pinched since the last build (of a node that takes the wheel)
    bool panDrag = false;             // the drag these fields tell of pans (Interaction::pan)
    bool secondaryDrag = false;       // and this one is the secondary button's (Interaction::secondary)
    double hoveredFor = 0.0;          // seconds the pointer has been over it
    std::vector<FieldInput> input;
    std::optional<Json> setValue;

    bool clicked() const { return clicks > 0; }
};

// The pre-edit string of an input method, at the node that has the keyboard.
struct Composition {
    std::string text;
    int caret = 0, selection = 0;  // code points
};

// What the host tells the platform's input method (fa::ime_tool_set_enabled and friends).
struct TextInputState {
    bool wanted = false;        // a text node has the keyboard
    std::string id;             // that node
    Rect caret;                 // where its caret is, pixels of the framebuffer; empty until the node says
    std::uint64_t cancels = 0;  // grows when a composition was ended from here: the host cancels it
    bool secret = false;        // it is a password: the host keeps the input method off
};

// ---- Edits and events ---------------------------------------------------------------------------------------------------

// The steps of one edit, so that a drag or the typing in a field is one step of the host's Undo.
enum class EditPhase : std::uint8_t { Begin, Change, Commit, Cancel };
std::string_view edit_phase_name(EditPhase phase);  // "begin", "change", "commit", "cancel"

struct Edit {
    std::string id;
    EditPhase phase = EditPhase::Begin;
    Json value;  // Begin: before the edit; Change and Commit: the value; Cancel: the value of Begin, to put back
    bool secret = false;   // a password: `value` is for the host and is never to be written out
    std::string target{};  // what it is of: Ui::edit_target() when it began, "": not said
};

// What a node of a tree that came from data did (docs/design/TOOLUI.md, "A tree from data").
struct UiEvent {
    std::string id;
    // "press", "doubleClick", "middle", "context", "dismiss", "set", "submit", "choose", "begin", "change", "commit",
    // "cancel" or "range" (a list of a tree from data that was given its "count" needs the rows {"first", "count"})
    std::string event;
    Json value;            // of "set", "submit", "choose" and the steps of an edit, else null
    bool secret = false;   // of a password: `value` is for the host and is never to be written out
    std::string target{};  // of the steps of an edit, "submit" and "choose": Ui::edit_target(), "": not said
};
// [{"id", "event", "value" (when it has one), "target" (when said)}]; of a secret node "secret": true in the place of "value"
Json events_json(const std::vector<UiEvent>& events);

// ---- Settings and the frame loop ----------------------------------------------------------------------------------------

struct InputSettings {
#if defined(__APPLE__)
    bool mac = true;  // "Mod" is Cmd, Ctrl+click is the context menu
#else
    bool mac = false;
#endif
    double doubleClickSeconds = 0.5;
    double longPressSeconds = 0.5;  // a finger held still this long asks for the context menu
    float clickSlop = 4.0f;         // logical units a double click may move
    float dragThreshold = 4.0f;     // logical units before a press becomes a drag
    float wheelStep = 40.0f;        // logical units of one notch of the wheel
    bool reduceMotion = false;      // no animations
    // A press of the pointer on a control gives it the keyboard, and Tab reaches it either way. False, for a window whose
    // keys belong to what it shows (the editor's frame): outside menus and dialogs only a text field takes the keyboard
    // from a press; a press elsewhere leaves it with the host's node that had it, or takes it from a control that would
    // use the keys. A tab of the dock that is clicked then gives the keyboard to its panel.
    bool pressTakesKeyboard = true;
};

// What a loop that draws on demand has to do. As an fa::FrameRequest: `work` is work (a frame now, also while the window
// is hidden), `animate` is animate (what moves by itself, at the lower rate of a hidden window) and `wakeIn` is wakeIn.
// `build` and `draw` say what to do in the frame that runs; an animation builds and draws and is not work.
struct FrameNeed {
    bool build = false;    // describe the window again (and draw it)
    bool draw = false;     // draw: true with build, and alone when only the caret blinks or a view is live
    bool work = false;     // something changed: an event, invalidate(), size, scale, language or the time of wake_in()
    bool animate = false;  // something moves by itself (an animation, a live view): the display's rate
    double wakeIn = -1.0;  // seconds until the next frame is needed if nothing happens (< 0: none)
};

}  // namespace fa::toolui
