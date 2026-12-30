// The tree of a window of the tools' own interface (docs/design/TOOLUI.md). The code describes the whole window between
// begin() and end(), every time it is rebuilt; what has to last (scroll offsets, what a field was holding) is kept by
// the node's id, which no language changes. end() lays it out. Events go in through feed() and are routed on the nodes
// of the last build; the code reads what happened to a node when it declares the window again. No World, no GPU and no
// window: painting is built on the nodes this leaves (flags, rect, clip, layer and order).
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <unordered_map>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/render/text_layout.h"
#include "fa/toolui/canvas.h"
#include "fa/toolui/decor.h"
#include "fa/toolui/drag.h"
#include "fa/toolui/draw_list.h"
#include "fa/toolui/input.h"
#include "fa/toolui/layout.h"
#include "fa/toolui/text.h"
#include "fa/toolui/theme.h"

namespace fa {
class Clipboard;
enum class AppCursor;  // fa/platform/app.h
}  // namespace fa

namespace fa::toolui {

// What a node is, for the registry, the autotest and accessibility. None: only there to arrange others.
enum class Role : std::uint8_t {
    None,
    Window,
    Group,
    Text,
    Button,
    Toggle,
    Checkbox,
    Slider,
    TextField,
    TextArea,
    List,
    ListItem,
    Tree,
    TreeItem,
    Table,
    Row,
    Cell,
    TabList,
    Tab,
    Menu,
    MenuItem,
    ComboBox,
    Dialog,
    Tooltip,
    ScrollArea,
    Separator,
    Image,
    Link,
    Progress,
    Canvas,
    Alert,
    Radio,
    Splitter,
    Panel,
    Count
};
std::string_view node_role_name(Role role);  // "button", "textField"...
std::optional<Role> node_role_from_name(std::string_view name);

// Limits of a window's tree: past them the tree shows an error where the limit was reached and drops the rest.
inline constexpr int kMaxDepth = 64;                                // below the window
inline constexpr std::size_t kMaxNodes = 20000;                     // nodes of one build
inline constexpr std::size_t kMaxTextBytes = std::size_t(1) << 20;  // names, texts, values and reasons of one build
inline constexpr std::size_t kMaxKeyBytes = 128;                    // of one key
inline constexpr std::size_t kMaxIdBytes = 1024;                    // of a whole id
inline constexpr std::size_t kMaxErrors = 100;                      // errors listed for one build
inline constexpr std::size_t kMaxRetained = 100000;                 // ids with kept state
inline constexpr std::size_t kMaxKept = 10000;                      // of them, the ones Ui::keep() holds on to

using NodeIndex = std::uint32_t;
inline constexpr NodeIndex kNoNode = 0xFFFFFFFFu;
inline constexpr std::uint32_t kNotPainted = 0xFFFFFFFFu;

// Something wrong with a tree: it is shown where it happened and listed in Ui::errors().
struct UiError {
    std::string window;
    std::string path;     // the id of the widget
    std::string pointer;  // in the data it came from ("/children/2/props/gap"), else empty
    std::string message;
    std::string hint;

    std::string to_string() const;
};

// What a node is declared with.
// A node of its own place and size of things: not in the flow of its parent, at `at` pixels from its parent's top left, as
// large as it asks to be, with every size in it (and in what it holds, overlays apart) times `zoom`. What a canvas holds.
struct Placed {
    Vec2 at;
    float zoom = 1.0f;
};

struct NodeDesc {
    std::string_view kind = "box";
    Role role = Role::None;
    Text name;   // what it is called; with no name a node with a text takes the text
    Json value;  // what it holds now (a bool, a number, a string), null when it holds nothing
    // Instead of `value`, for one that costs something to read and that nothing draws: asked by the registry when
    // somebody reads the node. It is called between builds, so it keeps nothing that the next build may take away.
    std::function<Json()> valueOnRequest;
    Text text;  // drawn inside it
    TextLook look;
    bool enabled = true;
    Text reason;   // why it is disabled: what a tooltip shows
    Text tooltip;  // what a tooltip says about it (Ui::tooltip_of)
    // What it holds is not to be written out (a password): the registry, the events and the edits say so instead.
    bool secret = false;
    Decor decor;  // how it is painted
    bool shown = true;
    bool selected = false;
    Layout layout;
    std::optional<Overlay> overlay;
    Interaction input;      // what it does with the pointer and the keyboard
    bool fromData = false;  // what happens to it also comes out as Ui::take_events() (build_from_data sets it)
    // What it draws by itself, over its shape. end() asks for one more build when the node got another size than it.
    std::shared_ptr<const Canvas> canvas;
    std::optional<Placed> placed;
};

// A node of the last build, in the order of the declarations (a parent before its children).
struct Node {
    std::string_view id;  // "window/panel/save", valid until the next begin()
    std::string kind;
    Role role = Role::None;
    std::string name;  // in the language in use
    std::string text;  // drawn inside, in the language in use
    Json value;
    std::function<Json()> valueOnRequest;  // NodeDesc::valueOnRequest
    std::string reason;                    // why it is disabled
    std::string tooltip;
    // What name, tooltip and reason were made from, kept only while the language is not English: whoever reads the
    // tree for a program (an agent) gets the English with Strings::resolve_english. Empty for text that is not
    // translated.
    Text saidName, saidTooltip, saidReason;
    bool secret = false;  // NodeDesc::secret
    Decor decor;
    TextLook look;
    Layout layout;
    std::optional<Overlay> overlay;
    Interaction input;  // passThrough is inherited from the ancestors
    bool fromData = false;

    bool enabled = true;  // itself and every ancestor
    bool shown = true;    // not hidden, itself and every ancestor
    bool focused = false, hot = false, pressed = false, selected = false;
    bool focusVisible = false;  // focused, and by the keyboard: draw the ring

    // Pixels of the framebuffer, whole numbers. A node outside its clip is still laid out.
    Rect rect;
    Rect clip;                                               // what of it can be seen is rect ∩ clip
    std::uint8_t layer = 0;                                  // 0: the content; 1, 2...: overlays
    std::uint32_t order = kNotPainted;                       // the order on screen: a higher one is drawn above
    Vec2 contentSize;                                        // of a scroll area: its content
    Vec2 scroll;                                             // and how far it is scrolled
    std::shared_ptr<const render::UiTextLayout> textLayout;  // the text at the width it got
    float textShift = 0.0f;                                  // pixels a text with a caret is moved left to show it
    std::shared_ptr<const Canvas> canvas;                    // NodeDesc::canvas
    std::optional<Vec2> placedAt;                            // NodeDesc::placed
    float zoom = 1.0f;                                       // what its sizes are multiplied by, on top of the scale

    NodeIndex parent = kNoNode, firstChild = kNoNode, nextSibling = kNoNode;
    int depth = 0;

    // Something of it can be seen.
    bool visible() const;

    // Layout's working data (pixels).
    struct Metrics {
        int prefWidth = 0, prefHeight = 0, minWidth = 0, minHeight = 0;
        int explicitMinWidth = 0, explicitMinHeight = 0, maxWidth = 0, maxHeight = 0;
        int contentWidth = 0, contentHeight = 0;  // of the content and the padding, before the sizes asked for
        bool heightByWidth = false;               // its height depends on the width it gets (wrapping)
        int memoWidth = -1, memoHeight = 0;
        int leastWidth = -1, leastHeight = 0;  // the same for its smallest height
        NodeIndex end = 0;                     // one past the last node of its subtree
    } metrics;
};

// Why a view of many rows has no row for the key of a node (registry_scroll_to), and what was perhaps meant.
struct NoRow {
    std::string why, suggestion;
};
using RowCheck = std::function<std::optional<NoRow>(std::string_view key)>;

// Something a node shows without being a node (an item of a canvas): what the registry lists and presses.
struct NodeItem {
    std::string id;  // the whole id: the node's, "/" and the item's own part
    Role role = Role::ListItem;
    std::string name;
    Rect rect;  // pixels of the framebuffer, where it is or would be: it need not be inside the node
    bool selected = false, enabled = true;
    Json value;
    bool takesValue = false;  // registry_set gives it one (NodeItems::set)
};

// The items of a node, asked for only when somebody wants them (the registry): a build pays nothing for them.
class NodeItems {
public:
    virtual ~NodeItems() = default;
    // All of them, in the order they are painted.
    virtual void items(std::vector<NodeItem>& out) const = 0;
    virtual std::optional<NodeItem> item(std::string_view id) const = 0;
    // The id of the one a press at this pixel of the framebuffer would act on, "" for none.
    virtual std::string at(Vec2 point) const = 0;
    // Gives a `takesValue` item a value; returns why not, "": done.
    virtual std::string set(std::string_view, const Json&) const { return "it takes no value"; }
};

struct LayoutScratch;  // layout.cpp
struct InputState;     // input_state.h

// The thumb of a scroll area's bar, pixels of the framebuffer; all zero when that axis has nothing to scroll.
Rect scroll_thumb(const Node& node, const Theme& theme, float scale, bool vertical);
// The whole strip the thumb moves in.
Rect scroll_track(const Node& node, const Theme& theme, float scale, bool vertical);
// Where the text of a node is drawn, pixels of the framebuffer: its padding, centred in the height, minus textShift.
Vec2 text_origin(const Node& node, const Theme& theme, float scale);

// The text of a node of a build that has ended: what a widget with a caret or a selection needs to find the character
// under the pointer while it declares the next one.
struct PlacedText {
    std::shared_ptr<const render::UiTextLayout> layout;  // null: the node had no text, or did not ask (Decor::located)
    Vec2 origin;                                         // pixels of the framebuffer (text_origin)
};

// The tree of one window. One thread.
class Ui {
public:
    // `windowName` is the root's id and names the errors; `strings` must outlive the Ui.
    Ui(std::string windowName, const Strings& strings);
    Ui(const Ui&) = delete;
    Ui& operator=(const Ui&) = delete;

    // The font of the texts; the embedded one until set.
    void set_font(const render::UiFont& font) { font_ = font; }
    const render::UiFont& font() const { return font_; }
    // The font of code (every character as wide as the others); the font of the texts until set.
    void set_mono_font(const render::UiFont& font) { mono_ = font; }
    const render::UiFont& mono_font() const { return mono_ ? *mono_ : font_; }
    // A text laid out as the tree lays its own, and kept with them: what a widget that draws by itself shapes with.
    std::shared_ptr<const render::UiTextLayout> shape(std::string_view utf8, const render::UiTextStyle& style,
                                                      const render::UiTextBox& box = {}) {
        return cache_.layout(utf8, style, box);
    }

    // ---- A build ------------------------------------------------------------------------------------------------------
    // Forgets the nodes of the last build (their state stays) and opens the window: a column the size of `frame`.
    void begin(const DrawSize& frame, const Theme& theme);
    // Lays out what was declared, sets the flags and forgets the state of the ids not declared for a while.
    void end();

    // A node with children, closed by close(). `key` is unique among the siblings; its id is parent id + "/" + key
    // ("/" and "%" in a key are written %2F and %25). kNoNode: the node was replaced by an error or dropped, and what is
    // declared inside it is dropped too; close() is still needed.
    NodeIndex open(std::string_view key, const NodeDesc& desc);
    void close();
    // open() with an id that does not say where the node stands: `scope` + "/" + key. For what keeps its state when it
    // is moved (a docked panel); the caller keeps the ids under `scope` unique.
    NodeIndex open_rooted(std::string_view scope, std::string_view key, const NodeDesc& desc);
    // A node with no children.
    NodeIndex leaf(std::string_view key, const NodeDesc& desc);
    // A node that shows what is wrong, in the place of a broken one.
    void error(std::string_view key, std::string message, std::string hint, std::string pointer = {});

    // Shorthands of open() and leaf().
    NodeIndex column(std::string_view key, Layout layout = {}, const Text& name = {});
    NodeIndex row(std::string_view key, Layout layout = {}, const Text& name = {});
    NodeIndex scroll(std::string_view key, Layout layout = {}, const Text& name = {});  // scrolls down when unset
    NodeIndex overlay(std::string_view key, Overlay where, Layout layout = {}, const Text& name = {});
    // A container that only adds `key` to the ids of what it holds, laid out as the one it is in: what says whose
    // widgets these are (an entity, a component, a file). Close it with close().
    NodeIndex keyed(std::string_view key);
    NodeIndex text(std::string_view key, const Text& content, const TextLook& look = {}, const Layout& layout = {});
    NodeIndex spacer(std::string_view key, float grow = 1.0f);

    // ---- The result ---------------------------------------------------------------------------------------------------
    std::span<const Node> nodes() const { return {nodes_.data(), count_}; }  // [0] is the window
    const Node& node(NodeIndex i) const { return nodes_[i]; }
    // The visible nodes, lowest first: content in tree order, then each overlay in the order it was declared.
    std::span<const NodeIndex> paint_order() const { return paint_; }
    const Node* find(std::string_view id) const;
    std::vector<const Node*> find(Role role, std::string_view name) const;  // every node with both
    const std::vector<UiError>& errors() const { return errors_; }
    std::size_t error_count() const { return errorCount_; }  // also the ones past kMaxErrors
    const std::string& window() const { return window_; }
    const Strings& strings() const { return strings_; }
    const Theme& theme() const { return theme_; }  // of the build
    // Pixels per logical unit: of the window, and in a build, inside a placed node, times its zoom.
    float scale() const {  // in a container that was refused (a duplicate id) there is no node: the window's
        return stack_.empty() || stack_.back().node == kNoNode ? scale_ : scale_ * nodes_[stack_.back().node].zoom;
    }
    const DrawSize& frame_size() const { return frame_; }  // of the build, pixels
    std::uint64_t builds() const { return build_; }
    bool building() const { return building_; }

    // ---- What the widgets need ------------------------------------------------------------------------------------------
    // A scope groups what is shared by several widgets (the width of a form's name column): the id of the innermost one,
    // the window's while there is none. begin() forgets them all.
    void push_scope(std::string_view id) { scopes_.emplace_back(id); }
    void pop_scope() {
        if (!scopes_.empty()) scopes_.pop_back();
    }
    std::string_view scope() const {
        return scopes_.empty() ? std::string_view(window_) : std::string_view(scopes_.back());
    }
    // How many nodes are open and how many scopes pushed: for a host that calls code which may leave them open (a
    // drawer that throws) and closes them down to what there was.
    std::size_t depth() const { return stack_.size(); }
    std::size_t scope_depth() const { return scopes_.size(); }
    // Which way the open node lays out its children (Column while there is none).
    Direction direction() const;
    // While on, every node declared says it came from data (build_from_data).
    void set_declaring_data(bool on) { declaringData_ = on; }
    bool declaring_data() const { return declaringData_; }
    // The user's setting: false hides the name of the buttons that allow it, which then show only their icon.
    void set_button_names(bool on);
    bool button_names() const { return buttonNames_; }
    // Where the text fields copy and paste; a clipboard of this window until one is given. It must outlive the Ui.
    void set_clipboard(Clipboard* clipboard) { clipboard_ = clipboard; }
    Clipboard& clipboard();
    // Shows a node as hovered, pressed or focused (by the keyboard) without any event: for galleries and tests. Bits of
    // preview::. Holds until the next begin().
    void set_preview(std::string_view id, std::uint8_t states);
    // What a tooltip of a node says: why it is off, else its tooltip, else the whole of a text that was cut in it or in a
    // child of it. "" when there is nothing to say.
    std::string tooltip_of(NodeIndex node) const;

    // ---- What is kept from build to build, by id ------------------------------------------------------------------------
    // The state of type T of `id`, made with T{} when there is none. The reference holds until the state is forgotten:
    // when the id has not been declared nor asked for in `forget_after` builds, unless it is kept.
    template <class T>
    T& state(std::string_view id) {
        return slot<T>(id, false);
    }
    // State that does not outlive the node: a build that does not declare `id` drops it.
    template <class T>
    T& state_while_declared(std::string_view id) {
        return slot<T>(id, true);
    }
    void keep(std::string_view id, bool on = true) { touch(id).keep = on; }
    // keep() of `id` and of every id under it that has something remembered now: for what leaves the screen and comes
    // back as it was.
    void keep_within(std::string_view id);
    // What `id` and every id under it remember is dropped, as if they had never been declared, kept or not; nothing
    // declared in this build is touched. For what has a newer copy somewhere else.
    void forget_within(std::string_view id);
    bool has_state(std::string_view id) const { return retained_.find(id) != retained_.end(); }
    void set_forget_after(int after) { forgetAfter_ = after < 1 ? 1 : after; }
    std::size_t retained() const { return retained_.size(); }
    // Where `id` was in the last build that declared it; empty when unknown.
    Rect last_rect(std::string_view id) const;
    // Of a node declared with Decor::located.
    PlacedText last_text(std::string_view id) const;

    // The scroll offset of a scroll area, logical units from the top left; end() keeps it inside the content.
    void set_scroll(std::string_view id, Vec2 offset);
    Vec2 scroll_offset(std::string_view id) const;

    // Which node the keyboard is on, the pointer is over and is held: set by the input handling, read in the flags.
    // set_focus() moves the keyboard from code: the node may be declared later in the build in progress. A node behind a
    // dialog does not get it, and during a build neither does one that the build ends up not declaring. During a build,
    // a node that takes no keys (a row, a column) gives it to the first one inside it that does.
    void set_focus(std::string_view id);
    // set_focus() for a node that had the keyboard and lent it (to a search over the window): a text field finds its
    // caret and selection where they were instead of selecting all of its text.
    void give_back_focus(std::string_view id);
    void set_hot(std::string_view id) { hot_ = id; }
    void set_pressed(std::string_view id) { pressed_ = id; }
    const std::string& focus() const { return focus_; }
    const std::string& hot() const { return hot_; }
    const std::string& pressed() const { return pressed_; }
    // How many presses there have been, and the node of the content the last one landed on, held or not: "" on nothing
    // and on an overlay (a menu, a dialog, a pop-up).
    std::uint64_t presses() const;
    const std::string& pressed_content() const;
    // During a build: a dialog that takes the keyboard gives it to this node, or to the first inside it that can have
    // it, rather than to the first of the dialog. Holds until the next begin(); it moves nothing by itself.
    void set_initial_focus(std::string_view id);

    // ---- Input (input.cpp) ----------------------------------------------------------------------------------------------
    // Routes one event on the nodes of the last build. Not between begin() and end().
    InputResult feed(const InputEvent& event);
    // A key pressed in another window of the same program (tool_windows.h): only the shortcuts that belong to no panel,
    // and nothing while a modal is up here. True: one was pressed.
    bool press_shortcut(const InputEvent& event);
    void set_input_settings(const InputSettings& settings);
    const InputSettings& input_settings() const;
    // What happened to a node since the last build (read it while declaring the window), and how it is now.
    Response response(std::string_view id) const;
    Response response(NodeIndex node) const;
    // The id `key` would get if it were declared now: to read the response before declaring the node.
    std::string child_id(std::string_view key) const;
    // The foreign node that has the keyboard, "" while the interface has it: there is always exactly one owner.
    std::string keyboard_owner() const;
    // The node an event at that point of the framebuffer would act on; kNoNode: none.
    NodeIndex target_at(float x, float y) const;
    NodeIndex node_at(float x, float y) const;  // the top-most node painted there, whether it acts or not
    bool pointer_down() const;                  // a button is held
    // The shape the pointer should have: the arrows of a splitter or a column's edge, the bar of a text field, the hand
    // of a link, forbidden over a place that refuses what is dragged, else the arrow. Nothing when the pointer is not
    // the toolkit's: it left, it is on nothing that acts, or it is on a rectangle the host draws.
    std::optional<AppCursor> cursor() const;
    // Space is held outside a text field: with the pointer over a node that is panned, the main button pans it.
    bool space_held() const;
    // The number of the last movement of the pointer, 0 once a key or a text came after it: a list follows the pointer
    // only after a movement made since it opened, so that a mouse that rests on it takes nothing from the keyboard.
    std::uint64_t pointer_stirred() const;
    // How many rows, options and entries the lists have read, in all builds: what a widget over a long list reads it
    // adds here (note_work), so that a test can count what it costs.
    void note_work(std::size_t rows) { work_ += rows; }
    std::uint64_t work() const { return work_; }
    // The dialog that keeps a node out of reach: the top-most modal the node is neither inside of nor drawn above.
    // kNoNode: none, or a build is in progress.
    NodeIndex blocking_modal(NodeIndex node) const;
    // What a press on `hit` closes (its `dismiss` is Outside or Swallow), the top-most first.
    std::vector<NodeIndex> closed_by_press(NodeIndex hit) const;
    // The next press is a gesture of its own: no double click with the one before.
    void end_gesture();
    bool focus_visible() const;
    TextInputState text_input() const;
    // Of the node that has the keyboard: where its caret is, pixels of the framebuffer (the input method's window).
    void set_caret_rect(const Rect& rect);
    Composition composition() const;  // of the node that has the keyboard; empty when there is none
    // Scrolls the areas around a node until it can be seen. False: no such node. `clippedBy`, when given, is the node that
    // will still cut all of it off after the next build (itself: it has no size; kNoNode: it will be seen).
    bool scroll_into_view(std::string_view id, NodeIndex* clippedBy = nullptr);

    // ---- Drag and drop (drag.cpp) ---------------------------------------------------------------------------------------
    // From the build, when response(source).dragStarted: `data` is dragged from `source` until the button lets go of it.
    void start_drag(std::string_view source, DragData data);
    const DragData* drag_data() const;  // what is being dragged; null while nothing is
    // From the build: the node `id` takes drops. The innermost such node under the pointer hears what is over it.
    DropHover drop_target(std::string_view id);
    // The answer of the node the pointer is over: a refusal shows its reason beside the pointer.
    void drop_verdict(const DropVerdict& verdict);
    // A drag from outside the window (another window of the tools, the system): over the point, then let go or given up.
    void drag_external(DragData data, float x, float y);
    void drop_external();
    void cancel_drag();
    // Files dropped on the window by the system: a drag of kind "files" let go at the point.
    void drop_files(const std::vector<std::string>& paths, float x, float y);

    // ---- Views of many rows (drag.cpp) ----------------------------------------------------------------------------------
    // Asks the view `view` (a list, a tree, a table, a grid) to show the row of `key` at its next build.
    void reveal(std::string_view view, std::string key);
    std::optional<std::string> take_reveal(std::string_view view);
    // From a view's build: the ids under `prefix` + "/" are its rows, whether this build declares them or not.
    // `check` answers whether the view has a row for the key of a node (check_row); it is kept until the next build.
    void set_virtual_rows(std::string_view prefix, std::string_view view, RowCheck check = {});
    // Why the view `id` is a row of has no such row; none when it has it, or `id` is of no view.
    std::optional<NoRow> check_row(std::string_view id) const;
    // The view `id` is a row (or part of a row) of, and in `key` the row's key; "" when it is none.
    std::string virtual_view(std::string_view id, std::string* key) const;
    // From the build: `id` was declared for a size of `pixels`; if the layout gives it another, one more build.
    void expect_size(std::string_view id, Vec2 pixels);
    // The width of a text on one line, logical units.
    float text_width(std::string_view text, const TextLook& look);
    // The pointer, pixels of the framebuffer; none while it is outside the window.
    std::optional<Vec2> pointer() const;

    // ---- What a node holds that is not a node (registry.cpp) --------------------------------------------------------------
    // From the build: the items of the node `id`. The registry lists them after it, as children of it.
    void set_items(std::string_view id, std::shared_ptr<const NodeItems> items);
    // Of the last build; null when the node has none.
    const NodeItems* items(std::string_view id) const;

    // ---- When to build and draw (frame.cpp) -------------------------------------------------------------------------------
    // What the window shows has changed: build it again. Any thread; calls the wake-up callback.
    void invalidate();
    // Wakes the host's loop from its wait. Set it before another thread can call invalidate().
    void set_wake(std::function<void()> wake);
    // What to do now; the host does it. `now` in seconds, as of the events. A frame of another size or scale, or other
    // strings, make a build necessary; a new theme needs invalidate().
    FrameNeed next_frame(double now, const DrawSize& frame);
    double now() const;  // the latest time given to next_frame() or in an event
    // From the build: build again after this long.
    void wake_in(double seconds);
    // A value that moves to `target` in `seconds` (at most 1), kept by `id`; the first call gives `target`. With reduced
    // motion it is always `target`.
    float animate(std::string_view id, float target, double seconds);
    bool caret_visible() const;  // the blink of the caret, as of now()

    // ---- Edits and events (edits.cpp) -----------------------------------------------------------------------------------
    // A widget reports the steps of an edit, so that the host makes one Undo step of them. begin() during an edit and
    // change() or commit() without one do nothing; an edit whose node is no longer declared is committed.
    void edit_begin(std::string_view id, const Json& before);
    void edit_change(std::string_view id, const Json& value);
    void edit_commit(std::string_view id, const Json& value);
    void edit_cancel(std::string_view id);  // carries the value before the edit, for the host to put back
    // The host itself took another value in the middle of the edit: it carries `now`, so nothing goes back over it.
    void edit_cancel(std::string_view id, const Json& now);
    void edit_set(std::string_view id, const Json& before, const Json& value);  // one step: begin and commit
    bool editing(std::string_view id) const;
    // What the values declared from here on are of (an entity, a file), until the close() of the container that is
    // open; "": nothing said. An edit keeps the one it began with (Edit::target), and a widget declared with another
    // one gives up what was being done in it: the host that moves to another object cancels the edit of the first.
    void edit_target(std::string_view target);
    std::string_view edit_target() const {
        return targetsUsed_ ? std::string_view(targets_[targetsUsed_ - 1].second) : std::string_view();
    }
    // For a widget that edits, before it reads its response: true in the build where it is declared with another target
    // than the last time. By then the open edits of `id` and of what it holds are cancelled, and what was done on them
    // since the last build is dropped; the widget drops what it keeps of the edit.
    bool edit_retarget(std::string_view id);
    // Enter in a field: the event "submit" of a node from data (it is no step of an edit).
    void note_submit(std::string_view id, const Json& value);
    // For a widget that reports edits before it declares its node: NodeDesc::secret, ahead of it.
    void set_secret(std::string_view id, bool secret) { touch(id).secret = secret; }
    // Something was chosen in a list or a menu that a node from data opened: its event "choose".
    void note_choice(std::string_view id, const Json& value);
    // A list of a tree from data that holds only some of its rows needs these: its event "range".
    void note_range(std::string_view id, std::size_t first, std::size_t count);
    std::vector<Edit> take_edits();
    // What the nodes of a tree from data did, in the order it happened.
    std::vector<UiEvent> take_events();

    // Whether nothing else fits in this build (a limit was reached).
    bool full() const { return nodesFull_; }

private:
    template <class T>
    inline static char kTypeTag = 0;

    struct Slot {
        const void* type;
        std::shared_ptr<void> data;
        bool whileDeclared = false;
    };
    struct Entry {
        std::uint64_t declared = 0, touched = 0;  // build numbers
        NodeIndex node = kNoNode;
        bool keep = false;
        bool fromData = false, foreign = false, secret = false;
        Rect lastRect;
        float lastZoom = 1.0f;   // Node::zoom
        Vec2 scroll;             // logical
        float textShift = 0.0f;  // of a text with a caret, pixels
        PlacedText placed;
        std::string target;  // of the widget, as edit_retarget() saw it
        std::vector<Slot> slots;
    };
    struct Hash {
        using is_transparent = void;
        std::size_t operator()(std::string_view s) const { return std::hash<std::string_view>{}(s); }
    };
    struct Open {
        NodeIndex node = kNoNode;  // kNoNode: what is declared inside is dropped
        NodeIndex lastChild = kNoNode;
        std::uint32_t children = 0;  // declared, for the ids of broken ones
    };

    std::uint64_t work_ = 0;
    Entry& touch(std::string_view id);
    template <class T>
    T& slot(std::string_view id, bool whileDeclared) {
        Entry& entry = touch(id);
        const void* type = &kTypeTag<T>;
        for (const Slot& held : entry.slots)
            if (held.type == type) return *static_cast<T*>(held.data.get());
        entry.slots.push_back({type, std::make_shared<T>(), whileDeclared});
        return *static_cast<T*>(entry.slots.back().data.get());
    }
    NodeIndex declare(std::string_view key, const NodeDesc& desc, std::string_view scope = {});
    NodeIndex add_node(std::string_view id, Entry& entry, const NodeDesc& desc);
    void add_error(std::string path, std::string pointer, std::string message, std::string hint);
    // An error node under the open node, with an id made from `key`.
    void place_error(std::string_view key, const std::string& message);
    void lay_out();  // layout.cpp
    // drag.cpp: around a build and at the end of a press.
    void forget_pointer();
    void drag_begin();
    void drag_picture();
    void drag_end();
    void drag_released(bool cancelled);
    void place_carets();  // the shift of the texts with a caret and the input method's rectangle
    void forget_kept(std::size_t count);
    std::uint8_t preview_of(std::string_view id) const;
    // input.cpp: around a build, and the pieces of the routing.
    void begin_input();
    void end_input();
    void move_focus(const std::string& id, bool byKeyboard);
    void feed_held();  // the click that waited for a text field to tell what was typed in it
    void move_hot(const std::string& id);
    void pointer_event(const InputEvent& event, InputResult& out);
    void wheel_event(const InputEvent& event, InputResult& out);
    void key_event(const InputEvent& event, InputResult& out);
    void text_event(const InputEvent& event, InputResult& out);
    void set_event(const InputEvent& event, InputResult& out);
    void release(bool cancelled);
    void finger_held();  // asks for the context menu under a finger that has been still for long enough
    void retarget_input(std::string_view id);
    void deliver(const InputEvent& event, FieldInput::Kind kind,
                 const std::string* to = nullptr);        // nullptr: the focus
    NodeIndex confirm_claimant(NodeIndex focused) const;  // the node of Interaction::confirms Escape and Enter go to
    NodeIndex focused_node() const;
    NodeIndex dialog_focus(NodeIndex modal) const;  // where a dialog that takes the keyboard puts it
    void end_composition();                         // drops it
    void confirm_composition();                     // types it into the field that has the keyboard, then ends it
    bool focus_blocked() const;                     // the node with the keyboard is behind a dialog
    void outside_press(NodeIndex hit, bool& swallowed);
    NodeIndex group_of(NodeIndex node) const;
    bool cycle_focus(bool back);
    bool group_key(NodeIndex focused, UiKey key);
    bool run_shortcut(const InputEvent& event, NodeIndex focused);
    bool dismiss_top(NodeIndex above = kNoNode);  // `above`: only an overlay drawn over that node
    NodeIndex top_at(Vec2 point) const;
    NodeIndex target_of(NodeIndex hit) const;
    NodeIndex pan_area(NodeIndex hit) const;  // the nearest from `hit` up that is panned (Interaction::pan)
    NodeIndex top_modal() const;
    bool allowed(NodeIndex node, NodeIndex modal) const;
    bool can_focus(NodeIndex node, NodeIndex modal) const;
    NodeIndex panel_keys(NodeIndex hit, NodeIndex modal) const;
    bool scroll_by(NodeIndex area, Vec2& logical);  // what it takes is set to 0
    bool press_bar(NodeIndex hit, Vec2 pointer);    // a press on a scroll bar; false: there is none there
    void drag_bar(Vec2 pointer);
    void note(const Node& node, const char* event, const Json& value = nullptr);

    std::string window_;
    const Strings& strings_;
    render::UiFont font_;
    std::optional<render::UiFont> mono_;
    render::UiTextCache cache_;
    Theme theme_;
    DrawSize frame_;
    float scale_ = 1.0f;
    bool building_ = false;

    std::vector<Node> nodes_;  // reused: count_ of them are this build's
    std::size_t count_ = 0;
    std::vector<Entry*> entries_;  // the retained entry of each node
    std::vector<NodeIndex> paint_;
    std::shared_ptr<LayoutScratch> scratch_;  // layout's working memory, kept between builds
    std::vector<Open> stack_;
    // The targets of the open containers: the depth each was said at. The strings are reused.
    std::vector<std::pair<std::size_t, std::string>> targets_;
    std::size_t targetsUsed_ = 0;
    std::unordered_map<std::string, Entry, Hash, std::equal_to<>> retained_;
    std::string path_;  // reused
    std::vector<UiError> errors_;
    std::size_t errorCount_ = 0;
    std::size_t textBytes_ = 0;
    bool nodesFull_ = false, textFull_ = false;
    std::uint64_t build_ = 0;
    int forgetAfter_ = 8;
    std::string focus_, hot_, pressed_;
    std::vector<std::string> scopes_;
    std::vector<std::string> initialFocus_;  // of this build
    std::vector<std::pair<std::string, std::uint8_t>> previews_;
    bool declaringData_ = false, buttonNames_ = true;
    Clipboard* clipboard_ = nullptr;
    std::shared_ptr<Clipboard> ownClipboard_;
    std::shared_ptr<InputState> io_;
};

}  // namespace fa::toolui
