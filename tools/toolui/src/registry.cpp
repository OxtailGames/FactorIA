#include "fa/toolui/registry.h"

#include <cmath>

namespace fa::toolui {

namespace {

// Numbers with at most four decimals, so the last digits do not depend on the machine.
Json rounded(const Json& value) {
    if (value.is_number_float()) {
        const double v = std::round(value.get<double>() * 1e4) / 1e4;
        return Json(v == 0.0 ? 0.0 : v);
    }
    if (!value.is_structured()) return value;
    Json out = value;
    for (Json& item : out) item = rounded(item);
    return out;
}

}  // namespace

Json registry_node(const Node& node) {
    Json out = Json::object();
    out["id"] = std::string(node.id);
    out["role"] = std::string(node_role_name(node.role));
    out["name"] = node.name;
    if (!node.value.is_null()) out["value"] = rounded(node.value);
    out["rect"] = {int(node.rect.x), int(node.rect.y), int(node.rect.w), int(node.rect.h)};
    out["enabled"] = node.enabled;
    if (!node.enabled) out["reason"] = node.reason;
    out["shown"] = node.visible();
    out["focused"] = node.focused;
    return out;
}

Json registry_json(const Ui& ui) {
    Json out = Json::array();
    for (const Node& node : ui.nodes())
        if (node.role != Role::None) out.push_back(registry_node(node));
    return out;
}

Json registry_find(const Ui& ui, std::string_view id) {
    const Node* node = ui.find(id);
    return node ? registry_node(*node) : Json(nullptr);
}

Json registry_find(const Ui& ui, std::string_view role, std::string_view name) {
    Json out = Json::array();
    if (const std::optional<Role> wanted = node_role_from_name(role))
        for (const Node* node : ui.find(*wanted, name)) out.push_back(registry_node(*node));
    return out;
}

}  // namespace fa::toolui
