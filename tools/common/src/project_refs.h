// The one walk over what a scene or prefab document names: the Asset-kind fields of each component (reflected: FieldKind::Asset
// with an assetType, and the materials by slot of GeometryCache.materials) and the prefab an entity instantiates. project.validate checks what it finds; project.graph records it as
// edges. Private to tools/common.
#pragma once

#include <functional>
#include <string>

#include "fa/core/json.h"
#include "fa/core/reflect.h"

namespace fa::tooling_detail {

// Called for every Asset field `fields` (a component object as written) holds, in the order the component declares them. `pointer`
// is the JSON pointer of the field ("/entities/0/components/Sprite/texture"). `value` is the field as written (not always a string).
// After the fields, each entry of GeometryCache.materials is visited as its `material` field is.
using AssetFieldVisitor = std::function<void(const std::string& pointer, const FieldInfo& field, const Json& value)>;
void for_each_component_asset(const std::string& typeName, const Json& fields, const std::string& pointer,
                              const AssetFieldVisitor& visit);

// The prefab file an entity instantiates (its "prefab" key), "" when it is not an instance.
std::string entity_prefab_path(const Json& entity);

// Calls `visit(pointer, entity)` for `entity` and every descendant ("children"), parents first. `pointer` starts as given.
using EntityVisitor = std::function<void(const std::string& pointer, const Json& entity)>;
// Nesting deeper than `maxDepth` is not visited and sets *tooDeep (when given).
void for_each_entity(const Json& entity, const std::string& pointer, const EntityVisitor& visit, int maxDepth = 64,
                     bool* tooDeep = nullptr);

}  // namespace fa::tooling_detail
