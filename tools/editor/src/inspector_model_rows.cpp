// The rows of the Inspector (inspector_model.h): no UI, no window.
#include <algorithm>
#include <cmath>
#include <format>

#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"
#include "inspector_model.h"

namespace fa::editor {

namespace {

// As the value is written to JSON (four decimals), so that what reads the same is not "mixed".
double shown_number(float v) { return std::floor(double(v) * 10000.0 + 0.5); }

int float_parts(FieldKind k) {
    switch (k) {
        case FieldKind::Float: return 1;
        case FieldKind::Vec2: return 2;
        case FieldKind::Vec3: return 3;
        case FieldKind::Vec4:
        case FieldKind::Color:
        case FieldKind::Rect: return 4;
        default: return 0;
    }
}

template <class T>
bool equal_at(const void* a, const void* b) {
    return *static_cast<const T*>(a) == *static_cast<const T*>(b);
}

bool equal_field(FieldKind k, const void* a, const void* b) {
    switch (k) {
        case FieldKind::Bool: return equal_at<bool>(a, b);
        case FieldKind::Int:
        case FieldKind::Enum: return equal_at<std::int32_t>(a, b);
        case FieldKind::String:
        case FieldKind::Asset: return equal_at<std::string>(a, b);
        case FieldKind::Entity: return equal_at<Entity>(a, b);
        case FieldKind::Json: return equal_at<Json>(a, b);
        case FieldKind::ArrayI32: return equal_at<TypedArray<std::int32_t>>(a, b);
        case FieldKind::ArrayF32: return equal_at<TypedArray<float>>(a, b);
        case FieldKind::ArrayU8: return equal_at<TypedArray<std::uint8_t>>(a, b);
        default: return true;  // numbers: float_parts()
    }
}

// Compares the field of `other` with the primary's, number by number for vectors. True once nothing else can change.
bool add_to_mix(const FieldInfo& f, const void* primary, const void* other, FieldMix& mix) {
    const int parts = float_parts(f.kind);
    if (parts == 0) {
        if (!equal_field(f.kind, f.ptr(primary), f.ptr(other))) mix.mixed = true;
        return mix.mixed;
    }
    const float* a = static_cast<const float*>(f.ptr(primary));
    const float* b = static_cast<const float*>(f.ptr(other));
    bool all = parts > 1;
    for (int i = 0; i < parts; ++i) {
        if (shown_number(a[i]) != shown_number(b[i])) {
            mix.mixed = true;
            if (parts > 1) mix.parts[std::size_t(i)] = true;
        }
        if (parts > 1) all = all && mix.parts[std::size_t(i)];
    }
    return parts > 1 ? all : mix.mixed;
}

std::string row_tip(const FieldInfo& f) {
    std::string tip = f.doc;
    if (field_has_range(f)) {
        auto number = [](float v) { return Json(std::round(double(v) * 10000.0) / 10000.0).dump(); };
        tip += "\nRange: " + number(f.minValue) + " to " + number(f.maxValue);
    }
    return tip;
}

template <class T>
Json elements(const void* at) {
    return Json::object({{"$elements", static_cast<const TypedArray<T>*>(at)->size()}});
}

}  // namespace

Json inspector_field_value(const World& world, Entity e, const TypeInfo& type, const FieldInfo& f) {
    const void* object = world.get(e, type);
    if (!object) return nullptr;
    const void* at = f.ptr(object);
    switch (f.kind) {
        case FieldKind::Entity: {
            const Entity to = *static_cast<const Entity*>(at);
            return !to.is_null() && world.alive(to) ? Json(world.id_of(to)) : Json(nullptr);
        }
        case FieldKind::ArrayI32: return elements<std::int32_t>(at);
        case FieldKind::ArrayF32: return elements<float>(at);
        case FieldKind::ArrayU8: return elements<std::uint8_t>(at);
        case FieldKind::Json: {
            const Json& j = *static_cast<const Json*>(at);
            if (j.is_structured() && j.size() > kInspectorValueElements)
                return Json::object({{j.is_array() ? "$elements" : "$keys", j.size()}});
            return j;
        }
        default: break;
    }
    // What a hand of capsules or a running counter put there is not what the scene says: ask as a file would be written.
    if ((f.name == "mesh" && type.name == "MeshRenderer") || (f.name == "text" && type.name == "Text")) {
        Json all = component_to_json(world, e, type, true, false, 1);
        if (auto it = all.find(f.name); it != all.end()) return std::move(*it);
    }
    return field_to_json(f, object);
}

void InspectorModel::clear() {
    ids_.clear();
    asked_.clear();
    entities_.clear();
    types_.clear();
    blocks_.clear();
    partial_.clear();
    header_ = {};
    target_.clear();
    overrides_ = nullptr;
    ++epoch_;
}

bool InspectorModel::sync(const World& world, std::span<const std::string> ids, std::uint64_t generation) {
    const bool sameAsked =
        generation == generation_ && std::equal(ids.begin(), ids.end(), asked_.begin(), asked_.end());
    const std::uint64_t revision = world.revision(), list = world.list_revision();
    if (sameAsked && revision == revision_ && list == list_) return false;
    revision_ = revision;
    list_ = list;

    std::vector<Entity> found;
    std::vector<std::string> kept;
    found.reserve(ids.size());
    kept.reserve(ids.size());
    std::uint64_t newest = 0;
    for (const std::string& id : ids) {
        const Entity e = world.find_by_id(id);
        if (e.is_null()) continue;
        found.push_back(e);
        kept.push_back(id);
        newest = std::max(newest, world.entity_revision(e));
    }
    const bool sameEntities = sameAsked && found == entities_;
    if (sameEntities && newest <= seen_) return false;  // somebody else was edited
    seen_ = newest;
    stale();

    std::vector<std::vector<const TypeInfo*>> types;
    types.reserve(found.size());
    for (const Entity e : found) types.push_back(world.components_of(e));
    const bool same = sameEntities && types == types_;
    generation_ = generation;
    asked_.assign(ids.begin(), ids.end());
    if (same) return false;
    if (kept != ids_) overrides_ = nullptr;
    ids_ = std::move(kept);
    entities_ = std::move(found);
    types_ = std::move(types);
    rebuild(world);
    return true;
}

void InspectorModel::tick(double now, bool live) {
    if (!live || (now - tickedAt_ < 0.1 && now >= tickedAt_)) return;
    tickedAt_ = now;
    stale();
}

void InspectorModel::rebuild(const World& world) {
    ++rebuilds_;
    blocks_.clear();
    partial_.clear();
    header_ = {};
    target_.clear();
    if (entities_.empty()) return;
    std::uint64_t mixed = 14695981039346656037ull;  // FNV-1a of the ids and the handles
    const auto hash = [&mixed](std::uint8_t byte) { mixed = (mixed ^ byte) * 1099511628211ull; };
    for (std::size_t i = 0; i < entities_.size(); ++i) {
        for (const char ch : ids_[i]) hash(std::uint8_t(ch));
        for (int shift = 0; shift < 64; shift += 8) hash(std::uint8_t(entities_[i].bits() >> shift));
    }
    target_ = std::format("{}:{}:{:x}", generation_, entities_.size(), mixed);

    // The components of any of them, the primary's first, with how many have each.
    std::vector<std::pair<const TypeInfo*, std::size_t>> counts;
    for (const auto& list : types_)
        for (const TypeInfo* t : list) {
            auto it = std::find_if(counts.begin(), counts.end(), [t](const auto& c) { return c.first == t; });
            if (it == counts.end())
                counts.emplace_back(t, 1);
            else
                ++it->second;
        }
    const bool several = entities_.size() > 1;
    for (const auto& [type, have] : counts) {
        if (type->name == "EntityInfo") continue;  // the header
        if (have != entities_.size()) {
            partial_.emplace_back(type, int(have));
            continue;
        }
        InspectorBlock block;
        block.type = type;
        block.removable = type->name != "Transform";
        const DefaultObject fresh(*type);
        for (const FieldInfo& f : type->fields) {
            if (!inspector_shows(f)) continue;
            InspectorRow row;
            row.field = &f;
            row.path = type->name + "." + f.name;
            row.tip = row_tip(f);
            if (f.readOnly)
                row.readOnly = "Read only: the engine keeps this value.";
            else if (several && !material_field_of_params(f.name).empty())
                row.readOnly = "Material params: select one entity to edit them.";
            if (!is_array_kind(f.kind) && f.kind != FieldKind::Entity) row.fallback = field_to_json(f, fresh.get());
            block.rows.push_back(std::move(row));
        }
        mark(block);
        blocks_.push_back(std::move(block));
    }
}

const InspectorRow& InspectorModel::read(const World& world, const InspectorBlock& block, InspectorRow& row) {
    if (entities_.empty()) return row;
    const TypeInfo& type = *block.type;
    if (row.readAt != epoch_) {
        row.readAt = epoch_;
        if (!world.get(entities_.front(), type)) return row;  // gone since the last sync()
        ++reads_;
        row.value = inspector_field_value(world, entities_.front(), type, *row.field);
    }
    if (entities_.size() > 1 && row.mixAt < round_) compare(world, type, row);
    return row;
}

void InspectorModel::compare(const World& world, const TypeInfo& type, InspectorRow& row) {
    const FieldInfo& f = *row.field;
    const void* primary = world.get(entities_.front(), type);
    if (!primary) return;
    if (row.comparing != round_) {
        row.comparing = round_;
        row.compared = 1;
        row.found = {};
        if (const int parts = float_parts(f.kind); parts > 1) row.found.parts.assign(std::size_t(parts), false);
        if (row.mixAt == 0) {  // not known yet: never shown as one value
            row.mix.mixed = true;
            row.mix.parts.assign(row.found.parts.size(), true);
        }
    }
    while (row.compared < entities_.size() && slice_ > 0) {
        const void* other = world.get(entities_[row.compared], type);
        ++row.compared;
        --slice_;
        ++reads_;
        if (other && add_to_mix(f, primary, other, row.found)) row.compared = entities_.size();
    }
    if (row.compared < entities_.size()) {
        pending_ = unfinished_ = true;
        return;
    }
    row.mix = row.found;
    row.mixAt = row.comparing;
    row.comparing = 0;
    if (row.mixAt != mixEpoch_) pending_ = true;  // edited during the round: once more in the next one
}

void InspectorModel::hold_mixes(bool hold) {
    held_ = hold;
    if (!hold && changedWhileHeld_) ++mixEpoch_;
    if (!hold) changedWhileHeld_ = false;
}

void InspectorModel::written(std::string_view component, std::string_view field, std::uint32_t parts) {
    for (InspectorBlock& block : blocks_) {
        if (block.type->name != component) continue;
        for (InspectorRow& row : block.rows) {
            if (row.field->name != field) continue;
            for (std::size_t i = 0; i < row.mix.parts.size(); ++i)
                if (parts == 0 || (parts & (1u << i)) != 0) row.mix.parts[i] = false;
            row.mix.mixed = std::find(row.mix.parts.begin(), row.mix.parts.end(), true) != row.mix.parts.end();
            row.comparing = 0;
            row.mixAt = mixEpoch_;
        }
    }
}

const InspectorHeader& InspectorModel::header(const World& world) {
    InspectorHeader& h = header_;
    if (entities_.empty() || !world.alive(entities_.front())) return h;
    const EntityInfo& info = world.info(entities_.front());
    if (h.readAt != epoch_) {
        h.readAt = epoch_;
        h.id = info.id;
        h.name = info.name;
        h.tags = info.tags;
        h.active = info.active;
        const Entity parent = world.parent(entities_.front());
        h.parent = parent.is_null() ? std::string() : std::string(world.id_of(parent));
    }
    if (h.mixAt == mixEpoch_) return h;
    h.mixAt = mixEpoch_;
    h.mixedName = h.mixedActive = h.mixedTags = false;
    for (std::size_t i = 1; i < entities_.size(); ++i) {
        if (!world.alive(entities_[i])) continue;
        const EntityInfo& other = world.info(entities_[i]);
        h.mixedName = h.mixedName || other.name != info.name;
        h.mixedActive = h.mixedActive || other.active != info.active;
        h.mixedTags = h.mixedTags || other.tags != info.tags;
    }
    return h;
}

void InspectorModel::set_overrides(Json overrides) {
    if (overrides == overrides_) return;
    overrides_ = std::move(overrides);
    for (InspectorBlock& block : blocks_) mark(block);
}

void InspectorModel::mark(InspectorBlock& block) const {
    const bool usable = overrides_.is_array() && ids_.size() == 1;
    const std::string& component = block.type->name;
    block.added = usable && prefab_component_added(overrides_, ids_.front(), component);
    block.overrides = usable ? prefab_component_override_count(overrides_, ids_.front(), component) : 0;
    for (InspectorRow& row : block.rows) {
        const Json* entry =
            usable ? prefab_field_override(overrides_, ids_.front(), component, row.field->name) : nullptr;
        row.overridden = entry != nullptr;
        row.prefabValue.clear();
        if (entry) {
            if (auto it = entry->find("prefabValue"); it != entry->end()) row.prefabValue = it->dump();
        }
    }
}

}  // namespace fa::editor
