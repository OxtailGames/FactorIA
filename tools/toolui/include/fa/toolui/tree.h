// The tree of a window of the tools' own interface (docs/design/TOOLUI.md). The code describes the whole window between
// begin() and end(), every time it is rebuilt; what has to last (scroll offsets, what a field was holding) is kept by
// the node's id, which no language changes. end() lays it out. No World, no GPU and no input: the input, the dirty
// model and painting are built on the nodes this leaves (flags, rect, clip, layer and order).
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/render/text_layout.h"
#include "fa/toolui/draw_list.h"
#include "fa/toolui/layout.h"
#include "fa/toolui/text.h"
#include "fa/toolui/theme.h"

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
struct NodeDesc {
    std::string_view kind = "box";
    Role role = Role::None;
    Text name;   // what it is called; with no name a node with a text takes the text
    Json value;  // what it holds now (a bool, a number, a string), null when it holds nothing
    Text text;   // drawn inside it
    TextLook look;
    bool enabled = true;
    Text reason;  // why it is disabled: what a tooltip shows
    bool shown = true;
    bool selected = false;
    Layout layout;
    std::optional<Overlay> overlay;
};

// A node of the last build, in the order of the declarations (a parent before its children).
struct Node {
    std::string_view id;  // "window/panel/save", valid until the next begin()
    std::string kind;
    Role role = Role::None;
    std::string name;  // in the language in use
    std::string text;  // drawn inside, in the language in use
    Json value;
    std::string reason;  // why it is disabled
    TextLook look;
    Layout layout;
    std::optional<Overlay> overlay;

    bool enabled = true;  // itself and every ancestor
    bool shown = true;    // not hidden, itself and every ancestor
    bool focused = false, hot = false, pressed = false, selected = false;

    // Pixels of the framebuffer, whole numbers. A node outside its clip is still laid out.
    Rect rect;
    Rect clip;                                               // what of it can be seen is rect ∩ clip
    std::uint8_t layer = 0;                                  // 0: the content; 1, 2...: overlays
    std::uint32_t order = kNotPainted;                       // the order on screen: a higher one is drawn above
    Vec2 contentSize;                                        // of a scroll area: its content
    Vec2 scroll;                                             // and how far it is scrolled
    std::shared_ptr<const render::UiTextLayout> textLayout;  // the text at the width it got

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

struct LayoutScratch;  // layout.cpp

// The tree of one window. One thread.
class Ui {
public:
    // `windowName` is the root's id and names the errors; `strings` must outlive the Ui.
    Ui(std::string windowName, const Strings& strings);
    Ui(const Ui&) = delete;
    Ui& operator=(const Ui&) = delete;

    // The font of the texts; the embedded one until set.
    void set_font(const render::UiFont& font) { font_ = font; }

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
    // A node with no children.
    NodeIndex leaf(std::string_view key, const NodeDesc& desc);
    // A node that shows what is wrong, in the place of a broken one.
    void error(std::string_view key, std::string message, std::string hint, std::string pointer = {});

    // Shorthands of open() and leaf().
    NodeIndex column(std::string_view key, Layout layout = {}, const Text& name = {});
    NodeIndex row(std::string_view key, Layout layout = {}, const Text& name = {});
    NodeIndex scroll(std::string_view key, Layout layout = {}, const Text& name = {});  // scrolls down when unset
    NodeIndex overlay(std::string_view key, Overlay where, Layout layout = {}, const Text& name = {});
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
    float scale() const { return scale_; }
    std::uint64_t builds() const { return build_; }
    bool building() const { return building_; }

    // ---- What is kept from build to build, by id ------------------------------------------------------------------------
    // The state of type T of `id`, made with T{} when there is none. The reference holds until the state is forgotten:
    // when the id has not been declared nor asked for in `forget_after` builds, unless it is kept.
    template <class T>
    T& state(std::string_view id) {
        Entry& entry = touch(id);
        const void* type = &kTypeTag<T>;
        for (const Slot& slot : entry.slots)
            if (slot.type == type) return *static_cast<T*>(slot.data.get());
        entry.slots.push_back({type, std::make_shared<T>()});
        return *static_cast<T*>(entry.slots.back().data.get());
    }
    void keep(std::string_view id, bool on = true) { touch(id).keep = on; }
    bool has_state(std::string_view id) const { return retained_.find(id) != retained_.end(); }
    void set_forget_after(int after) { forgetAfter_ = after < 1 ? 1 : after; }
    std::size_t retained() const { return retained_.size(); }
    // Where `id` was in the last build that declared it; empty when unknown.
    Rect last_rect(std::string_view id) const;

    // The scroll offset of a scroll area, logical units from the top left; end() keeps it inside the content.
    void set_scroll(std::string_view id, Vec2 offset);
    Vec2 scroll_offset(std::string_view id) const;

    // Which node the keyboard is on, the pointer is over and is held: set by the input handling, read in the flags.
    void set_focus(std::string_view id) { focus_ = id; }
    void set_hot(std::string_view id) { hot_ = id; }
    void set_pressed(std::string_view id) { pressed_ = id; }
    const std::string& focus() const { return focus_; }
    const std::string& hot() const { return hot_; }
    const std::string& pressed() const { return pressed_; }

    // Whether nothing else fits in this build (a limit was reached).
    bool full() const { return nodesFull_; }

private:
    template <class T>
    inline static char kTypeTag = 0;

    struct Slot {
        const void* type;
        std::shared_ptr<void> data;
    };
    struct Entry {
        std::uint64_t declared = 0, touched = 0;  // build numbers
        NodeIndex node = kNoNode;
        bool keep = false;
        Rect lastRect;
        Vec2 scroll;  // logical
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

    Entry& touch(std::string_view id);
    NodeIndex declare(std::string_view key, const NodeDesc& desc);
    NodeIndex add_node(std::string_view id, Entry& entry, const NodeDesc& desc);
    void add_error(std::string path, std::string pointer, std::string message, std::string hint);
    // An error node under the open node, with an id made from `key`.
    void place_error(std::string_view key, const std::string& message);
    void lay_out();  // layout.cpp

    std::string window_;
    const Strings& strings_;
    render::UiFont font_;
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
    std::unordered_map<std::string, Entry, Hash, std::equal_to<>> retained_;
    std::string path_;  // reused
    std::vector<UiError> errors_;
    std::size_t errorCount_ = 0;
    std::size_t textBytes_ = 0;
    bool nodesFull_ = false, textFull_ = false;
    std::uint64_t build_ = 0;
    int forgetAfter_ = 8;
    std::string focus_, hot_, pressed_;
};

}  // namespace fa::toolui
