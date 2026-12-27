#include "fa/scene/networked.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/hash.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"

namespace fa {
namespace {

constexpr float kPositionStep = 1.0f / 512.0f;
constexpr float kAngleStep = 360.0f / 65536.0f;
constexpr float kColorStep = 1.0f / 255.0f;

// The fields of Script that are the component's own; any other name is a field of the script's instance.
bool is_script_component_field(std::string_view name) { return name == "path" || name == "props" || name == "enabled"; }

std::vector<std::string> field_names(const TypeInfo& type) {
    std::vector<std::string> names;
    for (const FieldInfo& f : type.fields)
        if (f.serialized) names.push_back(f.name);
    return names;
}

bool is_identifier(std::string_view s) {
    if (s.empty() || s.size() > 64 || (s[0] >= '0' && s[0] <= '9')) return false;
    for (const char c : s)
        if (!(c == '_' || c == '$' || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9')))
            return false;
    return true;
}

}  // namespace

bool net_quantizable(FieldKind kind) {
    switch (kind) {
        case FieldKind::Float:
        case FieldKind::Vec2:
        case FieldKind::Vec3:
        case FieldKind::Vec4:
        case FieldKind::Color:
        case FieldKind::Rect:
        case FieldKind::ArrayF32: return true;
        default: return false;
    }
}

float default_net_step(std::string_view component, const FieldInfo& field) {
    if (component == "Transform") return field.name == "rotation" ? kAngleStep : kPositionStep;
    if (field.kind == FieldKind::Color) return kColorStep;
    return 0.0f;
}

std::vector<NetField> resolve_net_fields(const Json& fields, const Json& precision, std::vector<NetProblem>* problems) {
    std::vector<NetField> out;
    auto problem = [&](std::string pointer, std::string message, std::string hint, bool error = true) {
        if (problems) problems->push_back({std::move(pointer), std::move(message), std::move(hint), error});
    };
    const TypeRegistry& registry = TypeRegistry::global();
    auto add = [&](const TypeInfo& type, const FieldInfo* field, std::string_view name) {
        for (const NetField& have : out)
            if (have.type == &type && have.name == name) return;
        NetField f;
        f.component = type.name;
        f.name = std::string(name);
        f.type = &type;
        f.field = field;
        if (field) f.step = default_net_step(type.name, *field);
        out.push_back(std::move(f));
    };

    const bool none = fields.is_null() || (fields.is_array() && fields.empty());
    if (!none && !fields.is_array()) {
        problem("/fields", "Networked.fields must be a list of names, got " + fields.dump().substr(0, 60),
                "Example: \"fields\": [\"Transform\", \"Health.value\", \"Script.score\"].");
    } else if (none) {
        if (const TypeInfo* t = registry.find("Transform")) {
            for (const char* name : {"position", "rotation"})
                if (const FieldInfo* f = t->field(name)) add(*t, f, name);
        }
    } else {
        for (std::size_t i = 0; i < fields.size(); ++i) {
            const std::string ptr = std::format("/fields/{}", i);
            if (!fields[i].is_string()) {
                problem(ptr, "Networked.fields entries are names, got " + fields[i].dump().substr(0, 60),
                        "Write \"Component\", \"Component.*\" or \"Component.field\".");
                continue;
            }
            const std::string& entry = fields[i].get_ref<const std::string&>();
            const std::size_t dot = entry.find('.');
            const std::string component = entry.substr(0, dot);
            const std::string name = dot == std::string::npos ? "*" : entry.substr(dot + 1);
            const TypeInfo* type = registry.find(component);
            if (!type) {
                problem(ptr, "Networked.fields names an unknown component '" + component + "'",
                        did_you_mean(component, registry.names(), 20));
                continue;
            }
            if (component == "Networked" || component == "EntityInfo") {
                problem(ptr, "Networked.fields cannot list " + component + ": the session sends it itself",
                        "The name, tags and active flag of an entity and its owner travel without being listed.");
                continue;
            }
            if (name == "*") {
                for (const FieldInfo& f : type->fields)
                    if (f.serialized) add(*type, &f, f.name);
                continue;
            }
            if (component == "Script" && !is_script_component_field(name)) {
                if (is_identifier(name))
                    add(*type, nullptr, name);
                else
                    problem(ptr, "'" + name + "' is not a name a script field can have",
                            "Write \"Script.score\" for this.score of the entity's script.");
                continue;
            }
            const FieldInfo* f = type->field(name);
            if (!f) {
                problem(ptr, component + " has no field '" + name + "'", did_you_mean(name, field_names(*type), 30));
                continue;
            }
            if (!f->serialized) {
                problem(ptr, entry + " is runtime state of the engine and cannot travel",
                        "Each machine computes it from the fields that do travel; list one of those: " +
                            did_you_mean(name, field_names(*type), 30));
                continue;
            }
            add(*type, f, f->name);
        }
    }
    if (out.size() > kMaxNetFields) {
        problem("/fields",
                std::format("Networked.fields expands to {} fields; one entity can replicate at most {}", out.size(),
                            kMaxNetFields),
                "Name the fields that change instead of whole components.");
        out.resize(kMaxNetFields);
    }

    if (precision.is_null()) return out;
    if (!precision.is_object()) {
        problem("/precision", "Networked.precision must be an object of \"Component.field\": step",
                "Example: \"precision\": {\"Transform.position\": 0.01}.");
        return out;
    }
    for (auto it = precision.begin(); it != precision.end(); ++it) {
        const std::string ptr = "/precision/" + it.key();
        const auto found = std::find_if(out.begin(), out.end(), [&](const NetField& f) { return f.key() == it.key(); });
        if (found == out.end()) {
            std::vector<std::string> keys;
            for (const NetField& f : out) keys.push_back(f.key());
            problem(ptr, "Networked.precision names '" + it.key() + "', which is not one of the replicated fields",
                    did_you_mean(it.key(), keys, 30));
            continue;
        }
        if (!it->is_number() || !(it->get<double>() >= 0.0) || !(it->get<double>() <= 1e6)) {
            problem(ptr, "Networked.precision of '" + it.key() + "' must be a step from 0 (exact) to 1000000",
                    "Example: 0.01 sends the value rounded to hundredths.");
            continue;
        }
        if (found->field && !net_quantizable(found->field->kind)) {
            problem(ptr, "'" + it.key() + "' is not a number with decimals, so a step has no effect",
                    "Remove it from precision.", false);
            continue;
        }
        found->step = static_cast<float>(it->get<double>());
    }
    return out;
}

std::vector<NetProblem> networked_problems(const World& world, Entity e, const Networked& net) {
    std::vector<NetProblem> problems;
    const std::vector<NetField> fields = resolve_net_fields(net.fields, net.precision, &problems);
    std::vector<const TypeInfo*> missing;
    for (const NetField& f : fields) {
        if (world.get(e, *f.type)) continue;
        if (std::find(missing.begin(), missing.end(), f.type) != missing.end()) continue;
        missing.push_back(f.type);
        problems.push_back({"/fields",
                            "Networked replicates " + f.key() + " but the entity has no " + f.component + " component",
                            "Add " + f.component + " to the entity, or remove the name from fields.", false});
    }
    return problems;
}

bool network_placed(World& world, Entity e) {
    const Networked* n = world.get<Networked>(e);
    return n && n->remote;
}

bool network_elsewhere(const World& world, Entity e) {
    const std::int32_t self = world.net_peer();
    if (self < 0) return false;
    bool shared = false;
    for (Entity p = e; p != kNullEntity && world.alive(p); p = world.parent(p))
        if (const Networked* n = world.get<Networked>(p)) {
            if (n->owner > 0) return n->owner != self;
            shared = true;
        }
    return shared && self != 0;
}

NetRoster collect_net_roster(World& world) {
    NetRoster out;
    world.each<EntityInfo>([&](Entity e, EntityInfo& info) {
        out.sceneEntities.push_back(e.bits());
        if (info.scriptSpawned || info.streamedCell || info.streamedProxy) return;
        if (world.get<Networked>(e)) out.ids.push_back(info.id);
    });
    std::sort(out.sceneEntities.begin(), out.sceneEntities.end());
    std::sort(out.ids.begin(), out.ids.end());
    std::string text;
    for (const std::string& id : out.ids) {
        const Networked* n = world.get<Networked>(world.find_by_id(id));
        text += id;
        text += '\n';
        if (n) text += n->fields.dump() + n->precision.dump() + "\n";
    }
    Sha256 sha;
    sha.update(text.data(), text.size());
    const auto digest = sha.finish();
    for (std::size_t i = 0; i < 8; ++i) out.hash = (out.hash << 8) | digest[i];
    return out;
}

void register_networked_components(TypeRegistry& r) {
    r.add<Networked>("Networked",
                     "Replicates the entity in a multiplayer session (docs/MULTIPLAYER.md): the server owns its state "
                     "and sends the "
                     "fields listed here to the clients. Without a session it does nothing.",
                     "Gameplay")
        .field(
            "fields", &Networked::fields,
            "What travels: a list of \"Component.field\", a whole component (\"Health\" or \"Health.*\") or a field of "
            "the entity's script instance (\"Script.score\"). Empty (default) = Transform.position and "
            "Transform.rotation.")
        .elements("string")
        .field("rate", &Networked::rate, "1..120: how many times a second its changes are sent at most. Default 20.")
        .range(1, 120)
        .field("priority", &Networked::priority,
               "0.01..100: its share when the send budget does not fit everything; priority x time waiting x closeness "
               "decides who goes first. Default 1.")
        .range(0.01f, 100)
        .field(
            "owner", &Networked::owner,
            "The peer that controls it: 0 (default) = the server. A client always receives what it owns, and only its "
            "owner may make the remote calls on it that are limited to the owner.")
        .range(0, 65535)
        .enum_field("relevance", &Networked::relevance, {"distance", "team", "always", "owner"},
                    "Which clients get it: distance (default; near the client's own entities or its view point), team "
                    "(clients of the same `team`), always, or owner (only its owner).")
        .field("distance", &Networked::distance,
               "Relevance distance in world units for relevance \"distance\"; 0 (default) = the session's radius.")
        .range(0, 10000000)
        .field("team", &Networked::team, "The team for relevance \"team\".")
        .range(0, 65535)
        .field(
            "interpolate", &Networked::interpolate,
            "true (default): a client that does not own it moves it smoothly between the states it received, a little "
            "behind the server. false: it takes each state as it arrives.")
        .enum_field(
            "onOwnerLeft", &Networked::onOwnerLeft, {"keep", "despawn"},
            "What the server does with it when its owner leaves for good (not while a lost connection may still "
            "come back): keep (default; it stays and becomes the server's, owner 0) or despawn (destroyed).")
        .field(
            "predict", &Networked::predict,
            "true: the machine of its owner runs this entity (its scripts and physics) without waiting for the server "
            "and is corrected when the server disagrees. For the character or vehicle a player controls, and what "
            "that spawns and the player must see at once; false (default) for everything else (docs/MULTIPLAYER.md, "
            "\"Your own character without delay\").")
        .field(
            "rewindHits", &Networked::rewindHits,
            "true: the server keeps where the colliders of this entity and of its children (hitboxes, bones) were for "
            "the last 0.4 s, and a raycast, shape cast or overlap made by a behaviour of another player's entity "
            "sees them where that player's machine drew them. For what players aim at; false (default) otherwise "
            "(docs/MULTIPLAYER.md, \"Who judges a hit\").")
        .field(
            "precision", &Networked::precision,
            "Quantization steps by field, e.g. {\"Transform.position\": 0.01}; 0 = exact. Defaults: position and scale "
            "1/512, rotation 360/65536 degrees, colors 1/255, other numbers exact.");
}

}  // namespace fa
