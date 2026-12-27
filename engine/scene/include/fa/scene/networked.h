// The `Networked` component: which parts of an entity one machine sends to the others (docs/MULTIPLAYER.md). The session
// that sends them is fa/runtime/replication.h; the wire form of the values is fa/scene/net_codec.h.
#pragma once

#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/reflect.h"
#include "fa/core/types.h"

namespace fa {

class World;

enum class NetRelevance : std::int32_t { Distance, Team, Always, Owner };
enum class NetOwnerLeft : std::int32_t { Keep, Despawn };

struct Networked {
    Json fields =
        Json::array();  // "Transform.position", "Health", "Health.*", "Script.score"; empty = the default pair
    float rate = 20.0f;
    float priority = 1.0f;
    std::int32_t owner = 0;
    NetRelevance relevance = NetRelevance::Distance;
    float distance = 0.0f;
    std::int32_t team = 0;
    bool interpolate = true;
    bool predict = false;     // its owner's machine simulates it ahead of the server
    bool rewindHits = false;  // the server keeps where its colliders were, to judge other players' hits
    NetOwnerLeft onOwnerLeft = NetOwnerLeft::Keep;
    Json precision = Json::object();  // "Component.field" -> quantization step
    // Runtime state of the session, never saved.
    std::uint32_t netId = 0;  // the number both machines know the entity by; 0 = not in a session
    bool remote = false;      // on a client: the server drives it (its physics body is kinematic)
};

// One value that travels, resolved against the registry.
struct NetField {
    std::string component;             // "Transform"
    std::string name;                  // "position"
    const TypeInfo* type = nullptr;    // the component
    const FieldInfo* field = nullptr;  // null for an instance field of the entity's script
    float step = 0.0f;                 // quantization step of the numbers; 0 = they travel exact
    bool script() const { return field == nullptr; }
    std::string key() const { return component + "." + name; }
};

struct NetProblem {
    std::string pointer;  // below the component: "/fields/2"
    std::string message;
    std::string hint;
    bool error = true;
};

inline constexpr std::size_t kMaxNetFields = 64;  // fields one entity can replicate

// The quantization step a field travels with when Networked.precision says nothing.
float default_net_step(std::string_view component, const FieldInfo& field);
// True for a field whose numbers Networked.precision can quantize.
bool net_quantizable(FieldKind kind);
// Expands the names of `fields` (empty: Transform.position and Transform.rotation) in the order written, without
// repeats, and applies `precision`. What is wrong is added to `problems` (may be null) and left out of the result.
std::vector<NetField> resolve_net_fields(const Json& fields, const Json& precision,
                                         std::vector<NetProblem>* problems = nullptr);
// Every problem of one entity's Networked component: its names, and what the entity does not have.
std::vector<NetProblem> networked_problems(const World& world, Entity e, const Networked& net);
// What two machines that loaded the same scene agree on without sending a name, and what a session needs to tell a
// scene entity from a spawned one. Taken right after the load.
// A replica whose server says where it is (Networked::remote): physics follows it instead of moving it.
bool network_placed(World& world, Entity e);

// Whether another machine's player drives this entity: the nearest Networked of it or of its parents that names an owner
// (else the server, when one of them has a Networked) is a peer that is not this one (World::net_peer). So a hand with
// its own Networked stays with its rig's player. Never without a session. This machine's headset and input actions skip
// it.
bool network_elsewhere(const World& world, Entity e);

struct NetRoster {
    // The entities with Networked, by stable id in byte order: their net ids are 1, 2, ... on every such machine.
    // Spawned and streamed entities are left out.
    std::vector<std::string> ids;
    std::vector<std::uint64_t> sceneEntities;  // Entity::bits() of every entity of the loaded scene, ascending
    std::uint64_t hash = 0;                    // of the ids and what each one replicates
};
NetRoster collect_net_roster(World& world);

void register_networked_components(TypeRegistry& registry);

}  // namespace fa
