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
    // A material per slot of the cache: {"<slot>": "<file>.material.json"}.
    if (typeName != "GeometryCache") return;
    const auto map = fields.find("materials");
    const FieldInfo* material = t->field("material");
    if (map == fields.end() || !map->is_object() || !material) return;
    for (const auto& [slot, value] : map->items()) {
        std::string key;  // escaped as a JSON pointer does
        for (const char ch : slot)
            if (ch == '~')
                key += "~0";
            else if (ch == '/')
                key += "~1";
            else
                key += ch;
        visit(pointer + "/materials/" + key, *material, value);
    }
}

std::string entity_prefab_path(const Json& entity) {
    if (!entity.is_object()) return {};
    const auto it = entity.find("prefab");
    return it != entity.end() && it->is_string() ? it->get<std::string>() : std::string();
}

namespace {
void walk_entity(const Json& entity, const std::string& pointer, const EntityVisitor& visit, int depth, int maxDepth,
                 bool* tooDeep) {
    if (!entity.is_object()) return;
    if (depth > maxDepth) {
        if (tooDeep) *tooDeep = true;
        return;
    }
    visit(pointer, entity);
    const auto ch = entity.find("children");
    if (ch == entity.end() || !ch->is_array()) return;
    int i = 0;
    for (const Json& child : *ch)
        walk_entity(child, pointer + "/children/" + std::to_string(i++), visit, depth + 1, maxDepth, tooDeep);
}
}  // namespace

void for_each_entity(const Json& entity, const std::string& pointer, const EntityVisitor& visit, int maxDepth,
                     bool* tooDeep) {
    walk_entity(entity, pointer, visit, 0, maxDepth, tooDeep);
}

}  // namespace fa::tooling_detail
