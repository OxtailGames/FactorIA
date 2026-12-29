// What opens over the window from a list (docs/design/TOOLUI_OVERLAYS.md): menus and context menus made from the menu
// model, the drop-down and the search box. What is open is declared above everything else of the window.
#pragma once

#include <functional>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/toolui/menu_model.h"
#include "fa/toolui/widgets/common.h"

namespace fa::toolui {

// ---- Menus -------------------------------------------------------------------------------------------------------------

// What a menu said in this build.
struct MenuResult : WidgetResult {
    bool open = false;    // it is shown
    bool closed = false;  // it stopped being shown: something was chosen, Escape, a press outside
    std::string chosen;   // the stable keys down to the item chosen in this build ("file/export"), "": none
    // Left (-1) or Right (1) had nothing to do in the menu: a row of menus shows the one beside it.
    int beside = 0;
};

// A menu that the caller opens and closes: declared while it is open, not any more once it says `closed`. The action of
// a chosen item has run by the time this returns.
struct PopupMenuProps {
    Text name;  // of the menu, for the registry
    std::vector<menus::Item> items;
    Overlay where;          // next to a node, or a rectangle (the pointer)
    bool keyboard = false;  // opened from the keyboard: the first item has it
};
MenuResult popup_menu(Ui& ui, std::string_view key, const PopupMenuProps& props);

// A button that opens a menu under it.
struct MenuButtonProps {
    Text name;
    std::optional<Icon> icon;
    std::vector<menus::Item> items;
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};
MenuResult menu_button(Ui& ui, std::string_view key, const MenuButtonProps& props);

// The menu of another node, declared after it: opened by the right button on it (at the pointer), Shift+F10 or the menu
// key (at the node). The node is declared with Interaction::context. It closes when the node goes.
struct ContextMenuProps {
    std::string target;  // the id of the node it is the menu of (Ui::child_id before declaring it)
    Text name;
    std::vector<menus::Item> items;
};
MenuResult context_menu(Ui& ui, std::string_view key, const ContextMenuProps& props);

// Whether the pointer, going from `from` to `to`, is on its way to the submenu `submenu`: `to` is inside the triangle of
// `from` and the two corners of the near side of the submenu. While it is, the items it crosses do not close it.
bool menu_heading_to(Vec2 from, Vec2 to, const Rect& submenu);

// A text as it is looked for: in small letters, and the accented letters of Latin-1 without their accent.
std::string fold_for_search(std::string_view text);

// ---- The drop-down -----------------------------------------------------------------------------------------------------

struct DropOption {
    std::string key;  // its value: stable, and not shown
    Text name;
    Text group{};  // options of one group stand together: its name is over the first of them
    std::optional<Icon> icon{};
    bool enabled = true;
    Text reason{};
    Text tooltip{};
};

// From this many options on, the list has a field to search in.
inline constexpr std::size_t kSearchOptions = 10;

struct DropDownProps {
    Text name;
    std::span<const DropOption> options;  // read during the call only
    // Of the options: give another number when they change. What is worked out from them (the rows, the answer to a
    // search) is kept until then. 0: read again at every build, for a handful of them.
    std::uint64_t revision = 0;
    std::string value;       // the key of the chosen one; "": none
    bool mixed = false;      // the things edited have different values
    bool allowNone = false;  // "None" is one of the choices, with the value ""
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};
struct DropDownResult : WidgetResult {
    std::string value;  // the chosen key after this build's input
    bool open = false;  // its list is shown
};
// A box that shows the chosen option and opens the list of them. Up and Down on the closed box change the value without
// opening it. A value no option has is shown as missing.
DropDownResult drop_down(Ui& ui, std::string_view key, const DropDownProps& props);

// ---- The search box ----------------------------------------------------------------------------------------------------

struct SearchEntry {
    std::string key;  // what `chosen` says: stable, and not shown
    Text name;
    Text section{};          // entries of one section stand together under it
    Text detail{};           // what it is: searched too
    std::string shortcut{};  // as it is shown, "Ctrl+S"
    std::optional<Icon> icon{};
    bool enabled = true;
    Text reason{};
    bool marked = false;    // the row says "Open": the thing is already on screen
    bool closable = false;  // with `marked`: the mark is a button that closes it, and so is Ctrl/Cmd+W on the row
};

// How well a text answers what was typed: 0 is the best, -1 is no answer. The name is the query (0), starts with it (1),
// has every word at the start of a word (2), has every word (3), has its letters in order (4), or every word is in the
// name or the detail (5). Case and accents do not count.
int search_rank(std::string_view name, std::string_view detail, std::string_view query);

// The same ranking with the query made ready once and the names folded beforehand (fold_for_search): for many thousands
// of names, it allocates nothing per name.
class SearchQuery {
public:
    explicit SearchQuery(std::string_view query);
    bool empty() const { return words_.empty(); }
    int rank(std::string_view foldedName, std::string_view foldedDetail = {}) const;

private:
    std::string wanted_;
    std::vector<std::pair<std::size_t, std::size_t>> words_;  // where each word of `wanted_` is, and how long
};

// The entries that answer `query`, the best first and, among equals, the one used last (`recent`: keys, the last one
// first) and then the order given. Those of one section stand together, where the best of them is. With an empty query:
// the recent ones first, then every other one by section.
std::vector<std::size_t> search_order(const Strings& strings, std::span<const SearchEntry> entries,
                                      std::string_view query, std::span<const std::string> recent);

// Every action of a set of menus as entries: the key is the path of keys, the section the path of labels.
std::vector<SearchEntry> menu_search_entries(std::span<const menus::Item> items, bool mac);

struct SearchBoxProps {
    Text name;
    Text placeholder;
    std::span<const SearchEntry> entries;        // read during the call only
    std::uint64_t revision = 0;                  // of the entries, as DropDownProps::revision
    std::vector<std::string>* recent = nullptr;  // if given: what was chosen goes to its front (20 are kept)
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
    bool inlineResults = false;  // the results stand under the field where it is, always shown: a panel of its own
    // The entries are the answer already, in the order to show them: the field does not rank them, shows nothing while
    // nothing is typed, and goes back to the first row when they change unless the user moved.
    bool ranked = false;
    bool choosesDisabled = false;  // a row that is off can be chosen too: the host says why
    int visibleRows = 0;           // rows in sight at most, 0: 12
    std::uint64_t reset = 0;       // another number empties what is typed and closes the results
};
struct SearchBoxResult : WidgetResult {
    std::string query;   // what is typed in it
    std::string chosen;  // the key of the entry chosen in this build, "": none
    std::string closed;  // the key of the marked entry that was closed in this build, "": none
    bool open = false;   // the results are shown
};
// A search field with the results under it as you type. The keyboard stays in the field: Up and Down move through the
// results, Enter chooses one.
SearchBoxResult search_box(Ui& ui, std::string_view key, const SearchBoxProps& props);

// ---- Dialogs -----------------------------------------------------------------------------------------------------------

struct DialogButton {
    std::string key;  // stable: "ok", "cancel", "delete"
    Text name;
    bool primary = false;  // the main one: Enter presses it, and the platform says where it goes
    bool cancel = false;   // the way out: Escape presses it
    bool danger = false;   // destroys something: Enter does not press it, and the keyboard starts on the way out
    bool enabled = true;
    Text reason;
    Text tooltip{};
};

// A window over the window that holds the pointer and the keyboard in until it is answered. Its buttons are placed the
// way the platform does it (InputSettings::mac): the main one last on macOS, first elsewhere.
struct DialogProps {
    Text title;
    Text message;  // under the title, wrapped; none: empty
    std::vector<DialogButton> buttons;
    Layout layout;  // of the panel: its width, mostly
};
struct DialogResult : WidgetResult {
    std::string chosen;   // the key of the button pressed (Escape: of the way out) in this build, "": none
    bool submit = false;  // set by the caller between begin and end: a field was submitted, press the main button
    std::string start;    // the node the keyboard starts on when the dialog appears, "": the first field
};

// Declared while the dialog is open, last of the window, and not any more once `chosen` says how it was answered.
// Between the two goes what it holds besides the message; it scrolls when the window has no room for it.
DialogResult dialog_begin(Ui& ui, std::string_view key, const DialogProps& props);
void dialog_end(Ui& ui, const DialogProps& props, DialogResult& result);

// `body` is called with the result, to set `submit`.
template <class Body>
DialogResult dialog(Ui& ui, std::string_view key, const DialogProps& props, Body&& body) {
    DialogResult result = dialog_begin(ui, key, props);
    std::forward<Body>(body)(result);
    dialog_end(ui, props, result);
    return result;
}
inline DialogResult dialog(Ui& ui, std::string_view key, const DialogProps& props) {
    return dialog(ui, key, props, [](DialogResult&) {});
}

// The dialogs of a window, in order: one at a time, and one over another only when the one below opened it (from its
// body, or with the answer to one opened so). The host keeps one, declares it once per build after everything else and
// before tooltip_layer(), and builds again after a push() or a close() from outside a build (Ui::invalidate). Answers
// come by callback, inside declare(): never a loop that waits.
class Dialogs {
public:
    using Answer = std::function<void(const std::string& button, const std::string& typed)>;
    struct Request {
        std::string id;  // stable: "<window>/dialogs/<id>"
        DialogProps props;
        std::function<void(Ui&, DialogResult&)> body;  // more than the message
        std::optional<std::string> typed;              // a field with this text in it
        Text typedName;                                // and what the field is
        Answer answer;
    };

    // False when a dialog with that id is already open or waiting. From an answer, the new one comes next, before those
    // that were waiting; from a body, it opens over that dialog.
    bool push(Request request);
    void message(std::string id, Text title, Text message, std::function<void()> done = {});
    void confirm(std::string id, Text title, Text message, Text action, std::function<void(bool yes)> answer,
                 bool danger = false);
    void prompt(std::string id, Text title, Text name, std::string value,
                std::function<void(std::optional<std::string> typed)> answer);

    // Takes one away without an answer (what it was about is gone), and whatever it had opened over itself.
    void close(std::string_view id);
    bool open() const { return !stack_.empty(); }
    std::size_t waiting() const { return queue_.size(); }

    void declare(Ui& ui, std::string_view key = "dialogs");

private:
    struct Shown {
        Request request;
        bool closed = false;
        bool again = false;  // asked again by the answer to it
    };
    bool has(std::string_view id) const;

    std::vector<std::shared_ptr<Shown>> stack_;  // open, the top one last
    std::vector<Request> queue_, children_;      // waiting; opened by the body being declared
    bool inBody_ = false, answering_ = false;
    std::size_t next_ = 0;  // where in the queue the next one pushed by an answer goes
};

// ---- Popover and sheet --------------------------------------------------------------------------------------------------

struct PopoverResult : WidgetResult {
    bool closed = false;  // it asks to be closed (Escape, a press outside, its X, its anchor gone): stop declaring it
};

// Any content next to a widget, declared while it is open and after its anchor. It takes the keyboard when it appears
// and gives it back when it goes. A press outside closes it and still reaches what it was on.
struct PopoverProps {
    Text name;
    std::string anchor;  // the id of the widget it belongs to
    Side side = Side::Below;
    Align align = Align::Start;
    Layout layout;
    // At this rectangle (pixels of the framebuffer: where the pointer was) instead of next to the anchor, which still
    // says whose it is.
    std::optional<Rect> at;
};
PopoverResult popover_begin(Ui& ui, std::string_view key, const PopoverProps& props);
void popover_end(Ui& ui, const PopoverResult& result);
template <class Content>
PopoverResult popover(Ui& ui, std::string_view key, const PopoverProps& props, Content&& content) {
    const PopoverResult result = popover_begin(ui, key, props);
    if (result.node != kNoNode) std::forward<Content>(content)();
    popover_end(ui, result);
    return result;
}

// A panel along one side of another, over it: the settings of the scene over the scene. It has a title and an X, its
// content scrolls, what it does not cover keeps working, and Escape closes it.
struct SheetProps {
    Text name;                // its title
    std::string over;         // the id of the panel it lies over
    Side side = Side::Right;  // of that panel: Right, Left, Below (its bottom) or Above
    float size = 0.0f;        // its width (Right, Left) or height, logical units; 0: twice the size of a field
};
PopoverResult sheet_begin(Ui& ui, std::string_view key, const SheetProps& props);
void sheet_end(Ui& ui, const PopoverResult& result);
template <class Content>
PopoverResult sheet(Ui& ui, std::string_view key, const SheetProps& props, Content&& content) {
    const PopoverResult result = sheet_begin(ui, key, props);
    if (result.node != kNoNode) std::forward<Content>(content)();
    sheet_end(ui, result);
    return result;
}

// ---- Tooltips ----------------------------------------------------------------------------------------------------------

inline constexpr double kTooltipDelay = 0.5;  // seconds of rest on a thing before it is explained
inline constexpr double kTooltipWarm = 0.3;   // after one has gone, the next thing is explained at once for this long

// The explanation of what the pointer rests on, or of what has the keyboard: its name and its shortcut, and why it is
// off, or its tooltip, or the whole of a text that was cut. Declared once, after everything else of the window. None is
// shown while a button of the pointer is held, nor again on a thing that was just pressed, and it never covers it.
void tooltip_layer(Ui& ui, std::string_view key = "tooltip");

}  // namespace fa::toolui
