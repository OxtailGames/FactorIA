// The client of a replication session: what it is told becomes entities of its own world (fa/runtime/replication.h).
// Everything here reads bytes another machine wrote.
#include <limits>
#include <utility>

#include "fa/core/build_info.h"
#include "fa/scene/components.h"
#include "net_grab.h"
#include "net_rig.h"
#include "net_internal.h"
#include "net_match.h"
#include "net_predict.h"

namespace fa::net {

namespace {

using State = Replication::State;

constexpr std::size_t kMaxSamples = 32;
constexpr std::size_t kMaxSceneText = 512;
constexpr double kNow = std::numeric_limits<double>::infinity();  // a render tick: take the newest sample

void send_to_server(State& s, const BitWriter& message, Delivery delivery, std::uint8_t channel) {
    if (s.links.empty()) return;  // between two connections
    s.send(s.links.front(), s.client->server, message, delivery, channel);
}

void stop(State& s, std::string why) {
    if (!s.leaving) s.lost(std::move(why));
}

// A file of the project, named by the other machine.
bool safe_path(const std::string& path) { return !path.empty() && net_path_problem(path).empty(); }

Entity roster_entity(State& s, std::uint32_t netId) {
    const std::vector<std::string>& ids = s.game.netRoster.ids;
    if (netId == 0 || netId > ids.size()) return kNullEntity;
    return s.world().find_by_id(ids[netId - 1]);
}

bool find_ref(State& s, const NetRef& ref, Entity& out) {
    Entity e = kNullEntity;
    if (ref.netId != 0) {
        const auto it = s.client->remotes.find(ref.netId);
        e = it != s.client->remotes.end() ? it->second.e : roster_entity(s, ref.netId);
    } else if (!ref.id.empty()) {
        e = s.world().find_by_id(ref.id);
    }
    if (e == kNullEntity || !s.world().alive(e) || s.world().pending_destroy(e)) return false;
    out = e;
    return true;
}

// Finds the entity of a remote that has none yet.
void bind(State& s, Remote& r) {
    World& world = s.world();
    // An entity found by its id is looked for again after it went: its cell was unloaded and is loaded once more.
    if (r.bound && !(r.kind == SpawnKind::ById && !world.alive(r.e))) return;
    r.bound = false;
    switch (r.kind) {
        case SpawnKind::Roster:
            r.e = roster_entity(s, r.netId);
            r.bound = true;
            break;
        case SpawnKind::ById:
            r.e = world.find_by_id(r.sceneId);  // its cell may not be loaded yet
            r.bound = r.e != kNullEntity;
            r.hidden = false;
            break;
        case SpawnKind::Part: {
            const auto root = s.client->remotes.find(r.root);
            if (root == s.client->remotes.end() || !world.alive(root->second.e)) return;
            const std::vector<Entity>& tree = root->second.tree;
            if (r.part >= tree.size())
                return stop(s, "the server named part " + std::to_string(r.part) + " of spawned entity " +
                                   std::to_string(r.root) + ", which has only " + std::to_string(tree.size()) +
                                   " entities here: the two builds' prefabs differ");
            r.e = tree[r.part];
            r.bound = true;
            break;
        }
        case SpawnKind::Prefab:
        case SpawnKind::Full: break;  // made when told
    }
    if (r.bound) r.stateDirty = r.parentDirty = true;
}

// Said once per script and field.
void say_overwritten(State& s, const Remote& r, const std::string& field) {
    const Script* script = s.world().get<Script>(r.e);
    const std::string path = script ? script->path : std::string();
    if (s.client->warnedWrites.insert(path + "#" + field).second)
        FA_WARN("net",
                "{}: this machine changed the replicated field '{}', which the server owns: the server's value is "
                "back. Change it on the server (this.call(\"name\", args) runs a method there).",
                path, field);
}

// A replicated field of a script. A value that changed here since it was last written was changed by a script of this
// machine, which the server's value replaces: that is said once per script and field. A change the server made is told
// to the behaviour (onReplicated); the first value it gets is what onStart reads. A value that is the same on both
// sides is not written again, so an array or an object keeps its identity between two changes.
void write_script_field(State& s, Remote& r, const std::string& field, const Json& value) {
    ScriptSystem& scripts = s.game.scripts;
    if (r.scriptsOf != r.e) {
        r.scriptsOf = r.e;
        r.scriptValues.clear();
    }
    const auto last = r.scriptValues.find(field);
    Json now;
    const bool written = last != r.scriptValues.end();
    if (written && scripts.instance_field(r.e, field, now)) {
        const bool untouched = now == last->second.here;
        if (untouched && value == last->second.sent) return;
        if (!untouched) say_overwritten(s, r, field);
    }
    if (!scripts.set_instance_field(r.e, field, value)) return;
    Json after;
    if (!scripts.instance_field(r.e, field, after)) return;
    if (!written) {
        r.scriptValues.emplace(field, Remote::ScriptValue{value, std::move(after)});
        return;
    }
    last->second.sent = value;
    if (after != last->second.here) {
        last->second.here = std::move(after);
        std::vector<std::string>& names = s.scriptChanged[r.e.bits()];
        if (std::find(names.begin(), names.end(), field) == names.end()) names.push_back(field);
    }
}

void write_values(State& s, Remote& r, const Sample& a, const Sample* b, double t) {
    World& world = s.world();
    const RefToEntity refs = [&s](const NetRef& ref, Entity& out) { return find_ref(s, ref, out); };
    // A child's values are local to its parent: the floating origin is only a root's business.
    const DVec3 origin = r.parent.null() && world.parent(r.e) == kNullEntity ? world.origin() : DVec3{};
    const bool inHand = s.grab && s.grab->mine(r.netId);  // where it is, is this machine's to say
    const bool rigged = s.rig && s.rig->mine(r.e);        // and so is where its headset and hands are
    for (std::size_t i = 0; i < r.fields.size() && i < a.values.size(); ++i) {
        if (!a.values[i]) continue;
        const NetField& field = r.fields[i];
        // The values are local to a parent that is not here: it stays where it was until there is one.
        if (r.orphaned && !field.script() && field.type->name == "Transform") continue;
        if (inHand && !field.script() &&
            (field.type->name == "Transform" || field.type->name == "RigidBody3D" || field.type->name == "RigidBody2D"))
            continue;
        if (rigged && !field.script() && field.type->name == "Transform" && field.name != "scale") continue;
        NetValue blended;
        const NetValue* value = &a.values[i]->value;
        if (b && i < b->values.size() && b->values[i] && b->values[i] != a.values[i]) {
            blended = blend_values(field, *value, b->values[i]->value, t);
            value = &blended;
        }
        if (field.script()) {
            write_script_field(s, r, field.name, value->json);
        } else if (void* component = world.get(r.e, *field.type)) {
            apply_field(field, component, *value, refs, origin);
        }
    }
}

// Whether this machine simulates the entity itself (Networked.predict), and what that makes of the component.
bool decide_predicted(State& s, Remote& r) {
    const ClientState& c = *s.client;
    Networked* n = s.world().get<Networked>(r.e);
    const bool mine = r.owner == static_cast<std::int32_t>(c.localPeer);
    if (n && n->predict && mine) s.client->wanted = true;
    // Simulated here, and nothing of the server's corrects it: a thing in hand, or this player's headset and hands.
    const bool inHand = (s.grab && s.grab->mine(r.netId)) || (s.rig && s.rig->mine(r.e));
    const bool predicted = !inHand && n && n->predict && !c.unpredictable && r.relevant && (mine || r.adopted);
    if (n && n->remote == (predicted || inHand)) n->remote = !(predicted || inHand);
    return predicted;
}

// Writes what the server said about one entity, as of the render tick `at`.
void apply(State& s, Remote& r, double at) {
    ClientState& c = *s.client;
    if (r.owner == static_cast<std::int32_t>(c.localPeer)) c.owns = true;
    bind(s, r);
    World& world = s.world();
    if (r.e == kNullEntity || !world.alive(r.e)) return;
    if (r.stateDirty) {
        Networked* n = world.get<Networked>(r.e);
        if (!n) n = &world.add<Networked>(r.e);
        n->netId = r.netId;
        n->remote = true;
        n->owner = r.owner;
        const EntityInfo* info = world.get<EntityInfo>(r.e);
        const bool active = r.active && r.relevant;
        if (r.relevant)
            r.hidden = false;
        else if (info && info->active)
            r.hidden = true;
        if (info && info->active != active) world.set_active(r.e, active);
        r.stateDirty = false;
    }
    if (r.parentDirty) {
        Entity parent = kNullEntity;
        const bool none = r.parent.null();
        if (none || find_ref(s, r.parent, parent)) {
            // A part with no word about its parent keeps the one its prefab gave it.
            if (world.parent(r.e) != parent && !(none && r.kind == SpawnKind::Part)) {
                // Back under the parent it had: to the place it had there, wherever that parent has gone since. What it
                // replicates of its Transform is written after this.
                const bool back = r.orphaned && !none && r.home == r.parent;
                world.set_parent(r.e, parent, r.orphaned && !none && !back);
                if (Transform* t = back ? world.get<Transform>(r.e) : nullptr) *t = r.homeLocal;
            }
            r.parentDirty = r.orphaned = false;
        }
    }
    // A predicted entity is simulated here. It starts from the newest thing the server said (one this machine made
    // starts from itself); from then on the server's values only correct it (net_predict.h).
    const bool predicted = decide_predicted(s, r);
    const bool began = predicted && !r.predicted && !r.adopted;
    r.predicted = predicted;
    if (predicted) {
        c.predicting = true;
        while (r.samples.size() > 1) r.samples.pop_front();
        if (began && !r.samples.empty()) write_values(s, r, r.samples.front(), nullptr, 0);
        return;
    }
    if (!r.relevant || r.samples.empty()) return;
    const bool newest = at == kNow || !r.interpolate || r.owner == static_cast<std::int32_t>(s.client->localPeer);
    while (r.samples.size() > 1 && (newest || r.samples[1].tick <= at)) r.samples.pop_front();
    const Sample& a = r.samples.front();
    if (r.samples.size() > 1 && at > a.tick) {
        const Sample& b = r.samples[1];
        write_values(s, r, a, &b, std::clamp((at - a.tick) / (b.tick - a.tick), 0.0, 1.0));
    } else {
        write_values(s, r, a, nullptr, 0);
    }
}

// What a decoded value takes in memory, about. `encodedBits` stands for a Json document: its bytes times eight.
std::size_t held_size(const NetValue& v, std::size_t encodedBits) {
    std::size_t size = sizeof(HeldValue) + v.num.size() * sizeof(double) + v.text.size();
    if (v.json.is_string())
        size += v.json.get_ref<const std::string&>().size();
    else if (v.json.is_structured())
        size += encodedBits;
    return size;
}

// Mask and values, as of message `seq`, sent at server tick `tick`. False when they cannot be read.
bool read_values(ClientState& c, Remote& r, BitReader& in, std::uint32_t seq, double tick) {
    const std::size_t n = r.fields.size();
    std::vector<bool> present(n);
    bool any = false;
    for (std::size_t i = 0; i < n; ++i) {
        present[i] = in.flag();
        any = any || present[i];
    }
    if (!in.ok()) return false;
    if (!any) return true;
    std::vector<NetValue> values(n);
    std::vector<std::size_t> sizes(n);  // what each takes in memory, at most about
    for (std::size_t i = 0; i < n; ++i) {
        if (!present[i]) continue;
        const std::size_t before = in.remaining_bits();
        if (!decode_value(in, r.fields[i], values[i])) return false;
        sizes[i] = held_size(values[i], before - in.remaining_bits());
    }

    if (r.samples.empty() || tick > r.samples.back().tick) {
        Sample next;
        if (r.samples.empty()) {
            next.values.resize(n);
        } else {
            next = r.samples.back();
            // After a silence the old value held until just before this one: without that it would creep.
            if (tick - next.tick > std::max(8.0, 3 * c.gap)) {
                next.tick = tick - std::max(1.0, c.gap);
                r.samples.push_back(next);
            }
        }
        next.tick = tick;
        r.samples.push_back(std::move(next));
    }
    Sample& last = r.samples.back();
    for (std::size_t i = 0; i < n; ++i) {
        if (!present[i] || seq < r.seq[i]) continue;  // something newer is here already
        r.seq[i] = seq;
        if (!values[i].refused.empty()) {
            FA_WARN("net", "entity {}: {}", r.netId, values[i].refused);
            continue;
        }
        last.values[i] = std::make_shared<const HeldValue>(std::move(values[i]), sizes[i], c.heldBytes);
    }
    while (r.samples.size() > kMaxSamples) r.samples.pop_front();
    while (r.samples.size() > 1 && c.held_here() > kMaxHeldBytes) {  // less smooth, not larger
        const Sample gone = std::move(r.samples.front());
        r.samples.pop_front();
        for (std::size_t i = 0; i < gone.values.size(); ++i)  // what a mirror keeps alive moves to its account
            if (gone.values[i] && gone.values[i].use_count() > 1 && r.samples.front().values[i] != gone.values[i])
                c.mirrorBytes += gone.values[i]->bytes;
    }
    return c.held_here() <= kMaxNewestBytes;
}

// The state part of a Spawn or an Update.
bool read_state(State& s, Remote& r, BitReader& in, std::uint32_t seq, double tick, bool& ownerChanged) {
    ClientState& c = *s.client;
    const std::uint32_t layout = static_cast<std::uint32_t>(in.count(kMaxLayouts));
    const std::int32_t owner = static_cast<std::int32_t>(in.count(0x7fffffff));
    const bool active = in.flag();
    const bool interpolate = in.flag();
    NetRef parent = read_ref(in);
    const std::uint64_t length = in.varuint();
    const auto found = c.layouts.find(layout);
    if (!in.ok() || found == c.layouts.end() || length > in.remaining_bits()) return false;
    if (r.layout != layout) {
        r.layout = layout;
        r.fields = found->second;
        r.seq.assign(r.fields.size(), 0);
        r.samples.clear();
    }
    ownerChanged = r.owner != owner;
    r.owner = owner;
    r.active = active;
    r.interpolate = interpolate;
    if (!(r.parent == parent)) r.parentDirty = true;
    r.parent = std::move(parent);
    r.stateDirty = true;
    const std::size_t before = in.remaining_bits();
    if (!read_values(c, r, in, seq, tick)) return false;
    return before - in.remaining_bits() == length;
}

// Makes the entity of a spawned tree.
Entity make_entity(State& s, SpawnKind kind, const std::string& prefab, const Json& json) {
    World& world = s.world();
    LoadReport report;
    const Entity e = kind == SpawnKind::Prefab ? instantiate_prefab_from_network(world, prefab, report, json)
                                               : entity_from_network(world, json, report);
    if (report.error_count() > 0) FA_WARN("net", "a spawned entity: {}", report.summary());
    if (e == kNullEntity) return e;
    if (EntityInfo* info = world.get<EntityInfo>(e)) info->scriptSpawned = true;  // the server's, never saved
    return e;
}

// Where the server said a spawned entity is: absolute for a root, local to its parent for a child.
void place(State& s, Entity e, const DVec3& at, bool root) {
    World& world = s.world();
    Transform* t = world.alive(e) ? world.get<Transform>(e) : nullptr;
    if (!t) return;
    const auto bounded = [](double v) { return std::clamp(v, -kMaxNetCoordinate, kMaxNetCoordinate); };
    DVec3 local{bounded(at.x), bounded(at.y), bounded(at.z)};
    if (root) local = local - world.origin();
    t->position = {static_cast<float>(local.x), static_cast<float>(local.y), static_cast<float>(local.z)};
}

bool on_spawn(State& s, BitReader& in, std::uint32_t seq, double tick) {
    ClientState& c = *s.client;
    const std::uint32_t netId = static_cast<std::uint32_t>(in.count(0xffffffffu));
    const std::uint8_t raw = in.u8();
    if (!in.ok() || netId == 0 || raw > static_cast<std::uint8_t>(SpawnKind::Part)) return false;
    if (c.remotes.size() >= kMaxRemotes && !c.remotes.count(netId)) return false;
    const SpawnKind kind = static_cast<SpawnKind>(raw);
    const bool existed = c.remotes.count(netId) != 0;
    Remote& r = c.remotes[netId];
    const bool wasAway = existed && !r.relevant;
    r.netId = netId;
    r.kind = kind;
    bool made = false;
    DVec3 at;
    switch (kind) {
        case SpawnKind::Roster: break;
        case SpawnKind::ById:
            r.sceneId = in.str(kMaxNetEntityId);
            c.goneIds.erase(r.sceneId);
            break;
        case SpawnKind::Part:
            r.root = static_cast<std::uint32_t>(in.count(0xffffffffu));
            r.part = static_cast<std::uint32_t>(in.count(kMaxRemotes));
            r.bound = false;
            break;
        case SpawnKind::Prefab:
        case SpawnKind::Full: {
            const std::string prefab = kind == SpawnKind::Prefab ? in.str(kMaxPrefabText) : std::string();
            const std::string text = in.str(kMaxSpawnJson);
            at.x = in.f64();
            at.y = in.f64();
            at.z = in.f64();
            if (!in.ok() || (kind == SpawnKind::Prefab && !safe_path(prefab))) return false;
            const Json json = parse_json_lenient(text);
            if (json.is_discarded() || !json.is_object()) return false;
            // Made here already by a predicted behaviour: that entity becomes the server's.
            bool gone = false;  // ... and destroyed here since: the server is about to say the same
            const Entity ahead = s.prediction ? s.prediction->adopt(netId, gone) : kNullEntity;
            if (r.e != kNullEntity && r.e != ahead && s.world().alive(r.e)) s.world().destroy(r.e);
            r.adopted = ahead != kNullEntity;
            r.e = r.adopted || gone ? ahead : make_entity(s, kind, prefab, json);
            r.tree.clear();
            if (r.e != kNullEntity) collect_tree(s.world(), r.e, r.tree);
            r.bound = true;
            made = !r.adopted && !gone;
            break;
        }
    }
    bool ownerChanged = false;
    if (!in.ok() || !read_state(s, r, in, seq, tick, ownerChanged)) return false;
    if (made) place(s, r.e, at, r.parent.null());
    r.relevant = true;
    r.stateDirty = r.parentDirty = true;
    apply(s, r, kNow);
    if (made || wasAway || (r.adopted && !existed))
        s.emit({NetEvent::Type::Spawned, static_cast<std::uint32_t>(r.owner), r.e, netId, {}});
    return true;
}

bool on_update(State& s, BitReader& in, std::uint32_t seq, double tick) {
    ClientState& c = *s.client;
    const std::uint32_t netId = static_cast<std::uint32_t>(in.count(0xffffffffu));
    const auto it = c.remotes.find(netId);
    Remote unknown;
    Remote& r = it != c.remotes.end() ? it->second : unknown;
    bool ownerChanged = false;
    if (!read_state(s, r, in, seq, tick, ownerChanged)) return false;
    if (it == c.remotes.end()) return true;
    apply(s, r, kNow);
    if (ownerChanged) s.emit({NetEvent::Type::Owner, static_cast<std::uint32_t>(r.owner), r.e, netId, {}});
    return true;
}

// Moves what is replicated on its own out from under `e`, which is going to be destroyed: the server speaks for each
// such entity by itself. The parts of the tree of `netId` go with it.
void keep_independent(State& s, Entity e, std::uint32_t netId) {
    World& world = s.world();
    const std::vector<Entity> children = world.children(e);  // a copy: set_parent edits the list
    for (const Entity child : children) {
        const Networked* n = world.get<Networked>(child);
        const std::uint32_t own = n ? n->netId : 0;
        const auto it = own != 0 ? s.client->remotes.find(own) : s.client->remotes.end();
        const bool known = it != s.client->remotes.end();
        const bool part = known && it->second.kind == SpawnKind::Part && it->second.root == netId;
        if (own == 0 || own == netId || part) {
            keep_independent(s, child, netId);
            continue;
        }
        if (known) {
            Remote& r = it->second;
            r.parentDirty = true;
            r.orphaned = !r.parent.null();
            r.home = r.parent;
            if (const Transform* t = world.get<Transform>(child)) r.homeLocal = *t;
        }
        world.set_parent(child, kNullEntity, true);
    }
}

// The server took a part out of its tree: from here on it stands on its own.
bool on_detach(State& s, BitReader& in) {
    const std::uint32_t netId = static_cast<std::uint32_t>(in.count(0xffffffffu));
    if (!in.ok() || netId == 0) return false;
    const auto it = s.client->remotes.find(netId);
    if (it == s.client->remotes.end()) return true;
    Remote& r = it->second;
    bind(s, r);
    r.kind = SpawnKind::Full;
    r.root = 0;
    r.parentDirty = true;
    return true;
}

bool on_despawn(State& s, BitReader& in) {
    ClientState& c = *s.client;
    const std::uint32_t netId = static_cast<std::uint32_t>(in.count(0xffffffffu));
    const bool irrelevant = in.flag();
    if (!in.ok() || netId == 0) return false;
    World& world = s.world();
    auto it = c.remotes.find(netId);
    const bool listed = netId <= s.game.netRoster.ids.size();
    const bool stays =
        it != c.remotes.end() ? it->second.kind == SpawnKind::Roster || it->second.kind == SpawnKind::ById : listed;
    if (irrelevant && stays) {
        // A scene entity is not destroyed for being far: it is switched off until it matters again.
        Remote& r = c.remotes[netId];
        r.netId = netId;
        r.relevant = false;
        r.stateDirty = true;
        r.samples.clear();
        apply(s, r, kNow);
        s.emit({NetEvent::Type::Irrelevant, 0, r.e, netId, {}});
        return true;
    }
    const Entity e = it != c.remotes.end() ? it->second.e : roster_entity(s, netId);
    if (it != c.remotes.end()) c.remotes.erase(it);
    if (e != kNullEntity && world.alive(e) && !world.pending_destroy(e)) {
        s.emit({irrelevant ? NetEvent::Type::Irrelevant : NetEvent::Type::Despawned, 0, e, netId, {}});
        if (world.alive(e)) {
            keep_independent(s, e, netId);
            world.destroy(e);
        }
    }
    return true;
}

bool on_world(State& s, BitReader& in) {
    ClientState& c = *s.client;
    const std::uint32_t seq = static_cast<std::uint32_t>(in.count(0xffffffffu));
    const double tick = static_cast<double>(in.count(1ull << 52));
    while (in.ok() && in.flag() && !s.leaving) {
        const Op op = static_cast<Op>(in.u8());
        bool ok = false;
        switch (op) {
            case Op::Layout: {
                const std::uint32_t id = static_cast<std::uint32_t>(in.count(kMaxLayouts));
                std::vector<NetField> fields;
                ok = id != 0 && decode_layout(in, fields);
                if (ok) c.layouts[id] = std::move(fields);
                break;
            }
            case Op::Spawn: ok = on_spawn(s, in, seq, tick); break;
            case Op::Update: ok = on_update(s, in, seq, tick); break;
            case Op::Despawn: ok = on_despawn(s, in); break;
            case Op::Detach: ok = on_detach(s, in); break;
            case Op::Gone: {
                const std::string id = in.str(kMaxNetEntityId);
                const bool destroyedThere = in.flag();
                ok = in.ok() && !id.empty();
                // Past the limit a server keeps none either; one that sends more is not remembered further.
                if (ok && destroyedThere && c.goneIds.size() < kMaxGoneCells) c.goneIds.emplace(id, false);
                const auto back = ok && !destroyedThere ? c.goneIds.find(id) : c.goneIds.end();
                if (back != c.goneIds.end()) {  // the server read its cell again, and it is there once more
                    const Entity e = back->second ? s.world().find_by_id(id) : kNullEntity;
                    if (e != kNullEntity) s.world().set_active(e, true);
                    c.goneIds.erase(back);
                }
                break;
            }
        }
        if (!ok) return false;
    }
    return in.ok();
}

void note_time(ClientState& c, double tick) {
    const double sample = tick - static_cast<double>(c.localTick);
    if (!c.haveOffset || std::abs(sample - c.offset) > 60) {
        c.offset = sample;
        c.haveOffset = true;
    } else {
        const double error = sample - c.offset;
        c.offset += error * 0.05;
        c.jitter += (std::abs(error) - c.jitter) * 0.1;
    }
    const std::uint64_t now = static_cast<std::uint64_t>(tick);
    if (now > c.lastPacketTick) {
        const double gap = std::min(12.0, static_cast<double>(now - c.lastPacketTick));
        c.gap += (gap - c.gap) * 0.1;
        c.lastPacketTick = now;
    }
}

// Remembers a state packet as received: the newest and the 64 before it.
void note_received(ClientState& c, std::uint32_t seq) {
    if (seq > c.ackLatest) {
        const std::uint32_t shift = seq - c.ackLatest;
        c.ackMask = shift < 64 ? c.ackMask << shift : 0;
        if (c.ackLatest != 0 && shift <= 64) c.ackMask |= 1ull << (shift - 1);
        c.ackLatest = seq;
    } else if (seq < c.ackLatest && c.ackLatest - seq <= 64) {
        c.ackMask |= 1ull << (c.ackLatest - seq - 1);
    }
    c.ackDue = true;
}

bool on_state(State& s, BitReader& in) {
    ClientState& c = *s.client;
    const std::uint32_t seq = static_cast<std::uint32_t>(in.count(0xffffffffu));
    const double tick = static_cast<double>(in.count(1ull << 52));
    if (!in.ok()) return false;
    // A value sent by itself (reliably) can arrive long after it was sent: only the newest packet tells the server's time.
    if (tick >= static_cast<double>(c.lastPacketTick)) note_time(c, tick);
    bool all = true;
    while (in.ok() && in.flag()) {
        const std::uint32_t netId = static_cast<std::uint32_t>(in.count(0xffffffffu));
        const std::uint32_t layout = static_cast<std::uint32_t>(in.count(kMaxLayouts));
        const std::uint64_t length = in.varuint();
        if (!in.ok() || length > in.remaining_bits()) return false;
        const auto it = c.remotes.find(netId);
        if (it == c.remotes.end() || it->second.layout != layout) {
            skip_bits(in, length);  // its spawn is still on the way: not acknowledged, so it comes again
            all = false;
            continue;
        }
        const std::size_t before = in.remaining_bits();
        if (!read_values(c, it->second, in, seq, tick) || before - in.remaining_bits() != length) return false;
        it->second.bits += length;
    }
    if (!in.ok()) return false;
    if (all) note_received(c, seq);
    return true;
}

void send_ready(State& s) {
    ClientState& c = *s.client;
    c.awaitingScene = false;
    if (s.game.netRoster.hash != c.rosterHash)
        return stop(s, c.looseScene
                           ? "the server's world was loaded from JSON, not from the file '" + c.scene +
                                 "' it names, and the two differ: load a scene file on the server (scene.load), or "
                                 "save its world there (scene.save) and give the clients that file"
                           : "the scene '" + c.scene + "' differs between the server and this client");
    for (std::size_t i = 0; !s.match && i < s.game.netRoster.ids.size(); ++i) {
        const Entity e = roster_entity(s, static_cast<std::uint32_t>(i + 1));
        if (e == kNullEntity) continue;
        if (Networked* n = s.world().get<Networked>(e)) {
            n->netId = static_cast<std::uint32_t>(i + 1);
            n->remote = true;  // nothing of it moves on its own while the server is being heard
        }
    }
    c.ready = true;
    BitWriter out;
    out.u8(static_cast<std::uint8_t>(Msg::Ready));
    out.varuint(c.generation);
    out.bits(s.game.netRoster.hash, 64);
    send_to_server(s, out, Delivery::ReliableOrdered, kWorldChannel);
}

// What a Welcome says of a rollback or lockstep match: how it is played, and what this machine must have the same as
// the host. False: it cannot be read. A client that is not the same is told why and leaves.
bool read_match(State& s, BitReader& in) {
    MatchOptions m;
    const std::uint8_t mode = in.u8();
    if (!in.ok() || mode > static_cast<std::uint8_t>(SessionMode::Lockstep)) return false;
    m.mode = static_cast<SessionMode>(mode);
    if (m.mode == SessionMode::Replicate) return !s.match && !s.client->spectate;
    m.players = in.u8();
    m.inputDelay = in.u8();
    m.maxRollback = in.u8();
    m.stopOnDesync = in.flag();
    const std::string version = in.str(kMaxNetName);
    const std::uint64_t data = in.bits(64);
    if (!in.ok() || m.players < 2 || m.players > kMaxPlayers || m.inputDelay > kMaxInputDelay || m.maxRollback < 1 ||
        m.maxRollback > kMaxMatchRollback)
        return false;
    if (const auto headset = headset_forbids_match(s.game)) {
        stop(s, headset->message + ". " + headset->hint);
        return true;
    }
    if (version != engine_version()) {
        stop(s, "the engines differ: the host runs " + version + " and this client " + engine_version() +
                    ", and a match needs the same one on every machine");
        return true;
    }
    s.prediction.reset();  // nothing is predicted from a server's state in a match
    if (!s.match) s.match = std::make_unique<NetMatch>(s, m, s.client->spectate);
    if (s.match->data_hash() != data)
        stop(s, "the project's scripts or data differ between the host and this client, and a match runs them on both: "
                "give both machines the same build");
    return true;
}

bool on_welcome(State& s, BitReader& in) {
    ClientState& c = *s.client;
    const std::uint32_t peer = static_cast<std::uint32_t>(in.count(0x7fffffff));
    const std::uint32_t generation = static_cast<std::uint32_t>(in.count(0xffffffffu));
    const std::string scene = in.str(kMaxSceneText);
    const std::uint64_t hash = in.bits(64);
    const double step = in.f64();
    const bool looseScene = in.flag();
    const std::uint32_t seconds = static_cast<std::uint32_t>(in.count(kMaxReconnectSeconds));
    const ResumeToken secret = seconds > 0 ? read_token(in) : ResumeToken{};
    if (!in.ok() || (!scene.empty() && !safe_path(scene))) return false;
    if (!read_match(s, in)) return false;
    const auto host = static_cast<std::uint32_t>(in.count(0x7fffffff));  // the server's own peer number
    if (!in.ok()) return false;
    if (s.leaving) return true;
    if (std::abs(step - s.game.fixedDt) > 1e-9) {
        stop(s, "the server's fixed step is not this client's: both need the same project settings");
        return true;
    }
    client_host_answered(s, host);
    // In a running match the game is here and goes on: only the inputs that are missing travel again.
    const bool resumed = c.resume.reconnecting && s.match && s.match->running();
    // Back after a lost connection: what the old one left here goes, and the world is told again from the start.
    if (c.resume.reconnecting && !resumed) client_release(s);
    c.resume.seconds = seconds;
    c.resume.token = secret;
    c.localPeer = peer;
    c.generation = generation;
    // Which rigs are this player's (network_elsewhere). A match has none of another: every machine runs the same.
    s.world().set_net_peer(s.match ? -1 : static_cast<std::int32_t>(peer));
    if (s.grab) s.grab->reset();
    if (s.rig) s.rig->reset();
    c.scene = scene;
    c.rosterHash = hash;
    c.looseScene = looseScene;
    c.welcomed = true;
    c.ready = c.joined = false;
    c.hasWorld = resumed;
    c.layouts.clear();
    c.remotes.clear();
    c.goneIds.clear();
    if (resumed) {
        c.ready = true;
        BitWriter out;
        out.u8(static_cast<std::uint8_t>(Msg::Ready));
        out.varuint(c.generation);
        out.bits(c.rosterHash, 64);
        send_to_server(s, out, Delivery::ReliableOrdered, kWorldChannel);
    } else if (scene.empty()) {
        send_ready(s);
    } else {
        c.awaitingScene = true;
        // The scene this machine is already in is loaded again with its props: the server does not send its own.
        if (s.game.currentScene == scene)
            s.engine.request_scene_reload(scene);
        else
            s.engine.request_scene_change(scene);
    }
    return true;
}

bool on_reject(State& s, BitReader& in) {
    std::string why = in.str(1024);
    const std::uint64_t count = in.count(8);
    const Schema mine = build_schema();
    for (std::uint64_t i = 0; i < count && in.ok(); ++i) {
        const std::string name = in.str(kMaxNetName);
        const std::string theirs = in.str(kMaxNetJson);
        const SchemaComponent* here = mine.find(name);
        why += "; " + name + ": " +
               (theirs.empty() ? std::string("only this client has it")
                : !here        ? std::string("only the server has it")
                               : describe_signature_difference(here->signature, theirs));
    }
    if (!in.ok()) return false;
    s.client->rejected = why;
    stop(s, why);
    return true;
}

bool on_server_call(State& s, BitReader& in) {
    std::string name, text;
    NetRef about;
    if (!read_call(in, name, text, about)) return false;
    const std::uint32_t seq = static_cast<std::uint32_t>(in.count(0xffffffffu));
    if (!in.ok()) return false;
    if (seq > s.client->resume.callsSeen) {
        s.client->resume.callsSeen = seq;
        s.client->resume.callsSeenDue = true;
    }
    Entity e = kNullEntity;
    // An unreliable call may overtake the spawn of its entity, and the game may have destroyed it here.
    if (!find_ref(s, about, e) && !about.null()) {
        FA_WARN("net", "the call '{}' is about an entity this client does not have: not run", name);
        return true;
    }
    CallEntry scratch;
    const CallEntry* entry = s.find_call(name, e, scratch);
    if (!entry) {
        scratch = script_sink(s);
        entry = &scratch;
    }
    if (text.size() > std::min(entry->spec.maxBytes, kMaxCallBytes)) return true;
    const Json args = parse_json_lenient(text);
    if (args.is_discarded()) return false;
    s.run_call(*entry, name, args, 0, e);
    return true;
}

}  // namespace

void client_connected(State& s, PeerId peer) {
    ClientState& c = *s.client;
    if (c.helloSent) return;
    c.helloSent = true;
    c.server = peer;
    const Schema schema = build_schema();
    BitWriter out;
    out.u8(static_cast<std::uint8_t>(Msg::Hello));
    out.bits(kNetMagic, 32);
    out.varuint(kNetProtocol);
    out.str(s.game.project.version.substr(0, kMaxNetName));
    out.varuint(schema.components.size());
    for (const SchemaComponent& component : schema.components) {
        out.str(component.name);
        out.bits(component.hash, 64);
    }
    client_write_secret(c, out);
    out.flag(c.spectate);
    if (c.spectate) out.varuint(c.delayMs);
    write_heir_hello(s, out);
    send_to_server(s, out, Delivery::ReliableOrdered, kWorldChannel);
}

void client_message(State& s, std::span<const std::uint8_t> data) {
    ClientState& c = *s.client;
    if (data.empty()) return stop(s, "the server sent an empty message");
    BitReader in(data);
    bool ok = false;
    switch (static_cast<Msg>(in.u8())) {
        case Msg::Welcome: ok = on_welcome(s, in); break;
        case Msg::Reject: ok = on_reject(s, in); break;
        case Msg::World:
            c.worldBytes += data.size();
            ok = !c.ready || on_world(s, in);
            break;
        case Msg::State:
            c.stateBytes += data.size();
            ok = !c.ready || on_state(s, in);
            break;
        case Msg::Joined:
            ok = true;
            if (c.ready && !c.joined) {
                c.joined = c.hasWorld = true;
                s.emit({client_joined(c), c.localPeer, kNullEntity, 0, {}});
                if (std::exchange(c.hostChanged, false))
                    s.emit({NetEvent::Type::Host, c.host, kNullEntity, 0, {}, {}, s.leftHost});
            }
            break;
        case Msg::Heirs: client_heirs(s, in, ok); break;
        case Msg::GrabRefused: ok = !s.grab || s.grab->on_refused(in); break;
        case Msg::RigPose: ok = !s.rig || s.rig->on_pose(in); break;
        case Msg::RigPlace: ok = !s.rig || s.rig->on_place(in); break;
        case Msg::ServerCall: ok = on_server_call(s, in); break;
        case Msg::InputAck: ok = !c.ready || !s.prediction || s.prediction->on_input_ack(in); break;
        case Msg::SpawnKeys: ok = !c.ready || !s.prediction || s.prediction->on_spawn_keys(in); break;
        case Msg::MatchData:
            ok = true;
            if (s.match) s.match->message(0, in);
            break;
        default: break;
    }
    if (!ok) stop(s, "the server sent something this client cannot read");
}

void client_flush(State& s) {
    ClientState& c = *s.client;
    if (c.resume.callsSeenDue && c.welcomed) {
        c.resume.callsSeenDue = false;
        BitWriter out;
        out.u8(static_cast<std::uint8_t>(Msg::CallsSeen));
        out.varuint(c.resume.callsSeen);
        send_to_server(s, out, Delivery::Unreliable, kStateChannel);
    }
    if (c.ackDue) {
        c.ackDue = false;
        BitWriter out;
        out.u8(static_cast<std::uint8_t>(Msg::Ack));
        out.varuint(c.ackLatest);
        out.bits(c.ackMask, 64);
        send_to_server(s, out, Delivery::Unreliable, kStateChannel);
    }
    // The view point is sent again now and then: the packet that carried it may have been lost.
    if (c.ready && c.hasView && (c.viewDue || s.tick % 60 == 59)) {
        c.viewDue = false;
        BitWriter out;
        out.u8(static_cast<std::uint8_t>(Msg::View));
        out.f64(c.view.x);
        out.f64(c.view.y);
        out.f64(c.view.z);
        send_to_server(s, out, Delivery::UnreliableSequenced, kStateChannel);
    }
    if (!s.links.empty()) s.links.front().transport->update(s.now());
}

void client_apply(State& s) {
    ClientState& c = *s.client;
    ++c.localTick;
    if (s.game.streamer) {  // this machine streams around itself: its camera, what it owns and where it looks
        WorldStreamer::Session session;
        session.client = true;
        session.localPeer = static_cast<std::int32_t>(c.localPeer);
        if (c.hasView) session.points.push_back(c.view);
        s.game.streamer->set_session(std::move(session));
    }
    if (!c.ready) return;
    c.owns = c.predicting = c.wanted = false;
    const double delay = std::clamp(c.gap + 2 * c.jitter + 2, 3.0, 30.0);
    const double at = c.haveOffset ? static_cast<double>(c.localTick) + c.offset - delay : kNow;
    c.viewAt = c.haveOffset ? at : 0;
    World& world = s.world();
    // A cell loaded from its file holds what the server has destroyed since: that is switched off, not destroyed, for
    // the server may read the cell again before this client does.
    if (s.game.streamer)
        for (auto& [id, hidden] : c.goneIds) {
            const Entity e = world.find_by_id(id);
            const EntityInfo* info = e != kNullEntity ? world.get<EntityInfo>(e) : nullptr;
            if (!info || !info->active || s.game.streamer->cell_of(e) == kNullEntity) continue;
            world.set_active(e, false);
            hidden = true;
        }
    for (auto& [netId, r] : c.remotes) apply(s, r, at);
    if (s.rig) s.rig->apply(at);
    // What a predicted behaviour made and the server has not named yet is simulated here too.
    c.predicting = c.predicting || !c.provisional.empty();
}

void client_scene_loaded(State& s) {
    ClientState& c = *s.client;
    c.provisional.clear();  // gone with the scene
    c.spawnKeys.clear();
    if (s.grab) s.grab->reset();
    if (s.rig) s.rig->reset();
    if (!c.welcomed) return;  // the client's own game, before the server answered
    if (c.awaitingScene && s.game.currentScene == c.scene) return send_ready(s);
    if (!c.awaitingScene) stop(s, "this client loaded another scene");
}

void client_apply_newest(State& s) {
    client_stop_predicting(s);
    s.client->unpredictable = true;  // what the server said last is the state, for the entities of this peer too
    for (auto& [netId, r] : s.client->remotes) apply(s, r, kNow);
    if (s.rig) s.rig->apply(kNow);
}

void client_stop_predicting(State& s) {
    ClientState& c = *s.client;
    World& world = s.world();
    for (const SpawnKey& made : c.provisional)
        if (world.alive(made.e)) world.destroy(made.e);
    c.provisional.clear();
    c.spawnKeys.clear();
    for (auto& [netId, r] : c.remotes) {
        if (!std::exchange(r.predicted, false)) continue;
        if (Networked* n = world.alive(r.e) ? world.get<Networked>(r.e) : nullptr) n->remote = true;
    }
    c.owns = c.predicting = c.wanted = false;
    if (s.prediction) s.prediction->scene_loaded();  // what it kept leads to no state the server will confirm
}

void client_release(State& s) {
    World& world = s.world();
    for (const SpawnKey& made : s.client->provisional)
        if (world.alive(made.e)) world.destroy(made.e);
    // What the session spawned goes; what it switched off for being out of interest comes back.
    for (const auto& [netId, r] : s.client->remotes) {
        if (!world.alive(r.e) || world.pending_destroy(r.e)) continue;
        if (r.kind == SpawnKind::Prefab || r.kind == SpawnKind::Full) {
            keep_independent(s, r.e, netId);
            world.destroy(r.e);
        } else if (r.hidden) {
            world.set_active(r.e, true);
        }
    }
    for (const auto& [id, hidden] : s.client->goneIds)
        if (const Entity e = hidden ? world.find_by_id(id) : kNullEntity; e != kNullEntity) world.set_active(e, true);
    world.each<Networked>([](Entity, Networked& n) {
        n.netId = 0;
        n.remote = false;
    });
}

Entity find_ref_of(State& s, const NetRef& ref) {
    Entity e = kNullEntity;
    find_ref(s, ref, e);
    return e;
}

Json client_info(State& s) {
    ClientState& c = *s.client;
    World& world = s.world();
    Json entities = Json::array();
    for (const auto& [netId, r] : c.remotes) {
        if (!world.alive(r.e)) continue;
        entities.push_back(Json::object({{"netId", netId},
                                         {"id", world.id_of(r.e)},
                                         {"owner", r.owner},
                                         {"relevant", r.relevant},
                                         {"bytes", (r.bits + 7) / 8}}));
    }
    const auto stats = s.links.empty() ? std::nullopt : s.links.front().transport->stats(c.server);
    Json info = Json::object({{"role", "client"},
                              {"reconnecting", c.resume.reconnecting},
                              {"tick", s.tick},
                              {"joined", c.joined},
                              {"peer", c.localPeer},
                              {"stateBytes", c.stateBytes},
                              {"worldBytes", c.worldBytes},
                              {"bufferedBytes", c.held_here()},
                              {"rttMs", stats ? std::round(stats->rttMs) : 0.0},
                              {"delayTicks", std::round(std::clamp(c.gap + 2 * c.jitter + 2, 3.0, 30.0))},
                              {"entities", std::move(entities)}});
    if (!s.links.empty())
        info["path"] =
            stats && stats->dataChannel ? std::string("webrtc") : std::string(s.links.front().transport->kind());
    if (s.prediction) info["prediction"] = s.prediction->info();
    if (c.heirs.mode != Migration::Off) info["migration"] = migration_info(c.heirs.mode, c.heirs.heirs, c.host);
    return info;
}

}  // namespace fa::net
