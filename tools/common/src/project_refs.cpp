#include "project_refs.h"

namespace fa::tooling_detail {

void for_each_component_asset(const std::string& typeName, const Json& fields, const std::string& pointer,
                              const AssetFieldVisitor& visit) {
    const TypeInfo* t = TypeRegistry::global().find(typeName);
    if (!t || !fields.is_object()) return;
    for (const FieldInfo& f : t->fields) {
        if (f.kind != FieldKind::Asset) continue;
        const auto it = fields.find(f.name);
        if (it == fields.end()) continue;
        visit(pointer + "/" + f.name, f, *it);
    }
}

std::string entity_prefab_path(const Json& entity) {
    if (!entity.is_object()) return {};
    const auto it = entity.find("prefab");
    return it != entity.end() && it->is_string() ? it->get<std::string>() : std::string();
}

void for_each_entity(const Json& entity, const std::string& pointer, const EntityVisitor& visit) {
    if (!entity.is_object()) return;
    visit(pointer, entity);
    const auto ch = entity.find("children");
    if (ch == entity.end() || !ch->is_array()) return;
    int i = 0;
    for (const Json& child : *ch) for_each_entity(child, pointer + "/children/" + std::to_string(i++), visit);
}

}  // namespace fa::tooling_detail
