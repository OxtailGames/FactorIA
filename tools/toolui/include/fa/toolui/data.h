// The same tree built from data (docs/design/TOOLUI.md, "A tree from data"): a JSON node is
//   {"kind": "row", "id": "buttons", "name": "Buttons", "props": {"gap": 8}, "children": [...]}
// Each kind has one table of its properties (name, type, limits, default, doc string) that validates what is given,
// suggests the right name and is what typings and the docs page are made from. A wrong node becomes one error node in its
// place; nothing around it is touched and nothing asserts. Events out of such a tree are the input handling's.
#pragma once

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
};

class KindTable {
public:
    // The kinds of the core: row, column, scroll, overlay, text, spacer.
    static const KindTable& core();

    // Adds a kind, or replaces the one of the same name.
    void add(KindSpec kind);
    const KindSpec* find(std::string_view name) const;
    std::vector<std::string> names() const;  // in the order they were added
    // The properties every kind has: sizes, enabled, shown, selected.
    static std::span<const PropSpec> common_props();
    // [{"kind", "role", "container", "doc", "props": [{"name", "type", "doc", "min", "max", "choices", "default"}]}]
    Json describe() const;

private:
    std::vector<KindSpec> kinds_;
};

// Declares the tree in `tree` under the container that is open in `ui` (the window, or one opened with open()). What is
// wrong is in ui.errors(), and shown where it is.
void build_from_data(Ui& ui, const Json& tree, const KindTable& kinds = KindTable::core());

}  // namespace fa::toolui
