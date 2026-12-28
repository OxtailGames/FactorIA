#pragma once
// What the two files of the "Graph" view (anim_graph_panel.cpp, anim_graph_forms.cpp) share: reading the JSON of a graph
// without creating keys, and two layouts.
#include <algorithm>
#include <cmath>
#include <set>
#include <string>
#include <string_view>

#include "fa/core/json.h"
#include "fa/scene/anim_graph.h"
#include "fa/toolui/widgets/basic.h"

namespace fa::editor::animgraph {

inline const Json& get(const Json& j, const std::string& key) {
    static const Json none;
    if (!j.is_object()) return none;
    const auto it = j.find(key);
    return it == j.end() ? none : *it;
}
inline std::string text(const Json& j, const std::string& key) {
    const Json& v = get(j, key);
    return v.is_string() ? v.get<std::string>() : std::string();
}
inline float number(const Json& j, const std::string& key, float otherwise) {
    const Json& v = get(j, key);
    if (!v.is_number()) return otherwise;
    const double d = v.get<double>();
    return std::isfinite(d) ? float(std::clamp(d, -1.0e9, 1.0e9)) : otherwise;
}
inline bool flag(const Json& j, const std::string& key, bool otherwise = false) {
    const Json& v = get(j, key);
    return v.is_boolean() ? v.get<bool>() : otherwise;
}

// The parameters and triggers a condition reads.
inline void collect_names(const AnimCondition& c, std::set<std::string>& out) {
    for (const AnimCondition::Node& n : c.nodes)
        if (n.kind == AnimCondition::Kind::Term && !n.lhs.constant && !n.lhs.text.empty()) out.insert(n.lhs.text);
}

inline toolui::Layout row_layout(bool wrap = true) {
    toolui::Layout row;
    row.direction = toolui::Direction::Row;
    row.wrap = wrap;
    row.align = toolui::Align::Center;
    row.gap = toolui::Space::X6;
    row.shrink = 0.0f;
    return row;
}

inline void note_line(toolui::Ui& ui, std::string_view key, const toolui::Text& what, bool dim) {
    toolui::LabelProps p;
    p.text = what;
    p.wrap = true;
    p.dim = dim;
    p.layout.shrink = 0.0f;
    toolui::label(ui, key, p);
}

}  // namespace fa::editor::animgraph
