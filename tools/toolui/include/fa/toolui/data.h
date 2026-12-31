// The same tree built from data (docs/design/TOOLUI.md, "A tree from data"): a JSON node is
//   {"kind": "row", "id": "buttons", "name": "Buttons", "props": {"gap": 8}, "children": [...]}
// Each kind has one table of its properties (name, type, limits, default, doc string) that validates what is given,
// suggests the right name and is what typings and the docs page are made from. A wrong node becomes one error node in its
// place; nothing around it is touched and nothing asserts. Events out of such a tree are the input handling's.
#pragma once

#include <cstddef>
#include <functional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/toolui/tree.h"

namespace fa::toolui {

enum class PropType : std::uint8_t {
    Bool,
    Number,
    Integer,
    String,
    Text,   // "a text", or {"en": "...", "es": "..."}
    Enum,   // one of `choices`
    Space,  // a step of the theme's spacing: 0, 2, 4, 6, 8, 12, 16 or 24
    // The options of a radio group or a segmented control: a list of "id" or {"id", "name", "icon", "enabled",
    // "reason"}.
    Choices,
    Options,   // of a drop-down: as Choices, up to 5,000 of them, each with a "group" if it likes
    Rows,      // of a list: "id" or {"id", "name", "icon"}, from none to 5,000
    Icon,      // the name of an icon
    Shortcut,  // as parse_shortcut reads it: "Mod+S"
    // The items of a menu: a list of "-" (a line) or {"id", "label", "shortcut", "icon", "enabled", "reason", "checked",
    // "tooltip", "items"}.
    MenuItems,
    Numbers,   // a list of 2 to 4 numbers or null (a mixed one), each within min and max
    Tabs,      // Options of tabs: id, name, icon, tooltip, closable, unsaved
    Color,     // "#RGB", "#RGBA", "#RRGGBB" or "#RRGGBBAA"
    Gradient,  // as fa::Gradient reads it: [[t, colour], ...]
    Series,    // of a plot: a list of {"name", "values": [numbers]}
};
std::string_view prop_type_name(PropType type);

struct PropSpec {
    std::string_view name;
    PropType type = PropType::Bool;
    double min = 0.0, max = 0.0;  // of a Number or an Integer
    std::string_view choices;     // of an Enum: "start|center|end"
    std::string_view fallback;    // the value it has when not given, as JSON; "" = none
    std::string_view doc;
};

// The validated "props" of a node.
using Props = Json;

// What a kind last made something from (DataNode::changed): keep it beside what was made.
struct DataSeen {
    bool made = false;
    std::uint64_t revision = 0;   // of the tree
    std::uint64_t texts = 0;      // Strings::generation()
    const Json* value = nullptr;  // the property, in a tree with a revision
    Json copy;                    // of its value, in a tree without one
};

// What the kind of a widget is given to declare itself.
struct DataNode {
    Ui& ui;
    std::string_view key;
    const Text& name;        // of the node's "name"
    const Props& props;      // already checked against the table
    const NodeDesc& common;  // the sizes, enabled, reason, tooltip, shown and selected asked for
    std::size_t children = 0;
    std::function<void(std::size_t)> child;  // declares child i in the node that is open
    std::uint64_t revision = 0;              // of the tree (build_from_data); 0: it may differ at every build
    // Whether what was made from the property `prop` is to be made again: its value or the language of the window is
    // not what `seen` was last given. In a tree with a revision nothing is looked into until the revision changes; in
    // one without, the value is compared. A kind with a long list asks this before it reads it.
    bool changed(DataSeen& seen, std::string_view prop) const;
    void all_children() const {
        for (std::size_t i = 0; i < children && !ui.full(); ++i) child(i);
    }
};

struct KindSpec {
    std::string name;  // "row"
    Role role = Role::None;
    bool container = false;  // it may have "children"
    // Besides common_props(). One of the same name takes a common property over: the builder then leaves it alone and
    // `apply` is the one that reads it.
    std::vector<PropSpec> props;
    std::string doc;
    // Fills the description from the props (already checked against the table) and from the node's name.
    void (*apply)(const Props& props, NodeDesc& desc) = nullptr;
    // A widget of one or several nodes declares itself with this instead: the same function the code calls, so the tree
    // is the same. A container declares its children inside it.
    void (*declare)(DataNode& node) = nullptr;
};

class KindTable {
public:
    // The kinds of the core: row, column, scroll, overlay, text, spacer.
    static const KindTable& core();
    // The core's kinds and the widgets' (docs/design/TOOLUI_WIDGETS.md): what build_from_data uses unless told.
    static const KindTable& standard();

    // Adds a kind, or replaces the one of the same name.
    void add(KindSpec kind);
    const KindSpec* find(std::string_view name) const;
    std::vector<std::string> names() const;  // in the order they were added
    // The properties every kind has: sizes, enabled, reason, tooltip, shown, selected.
    static std::span<const PropSpec> common_props();
    // [{"kind", "role", "container", "doc", "props": [{"name", "type", "doc", "min", "max", "choices", "default"}]}]
    Json describe() const;

private:
    std::vector<KindSpec> kinds_;
};

// Declares the tree in `tree` under the container that is open in `ui` (the window, or one opened with open()). What is
// wrong is in ui.errors(), and shown where it is.
// `revision`: a number that is another one whenever the content of `tree` is. Its long lists (the options of a choice,
// the items of a menu) are then checked and read once, and not looked into until the number changes. 0, for a tree made
// on the spot: at every build.
void build_from_data(Ui& ui, const Json& tree, const KindTable& kinds = KindTable::standard(),
                     std::uint64_t revision = 0);

}  // namespace fa::toolui
