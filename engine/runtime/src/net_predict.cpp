#include "net_predict.h"

#include <chrono>
#include <cmath>

#include "fa/core/det_math.h"
#include "fa/scene/components.h"
#include "fa/scene/interpolation.h"
#include "fa/scene/networked.h"
#include "fa/script/script.h"

namespace fa::net {

namespace {

constexpr std::size_t kMaxProvisional = 128;
constexpr std::uint64_t kConfirmSteps = 90;  // a provisional entity the server has not named this long after goes

std::uint8_t read_velocity(const World& world, Entity e, std::array<float, 6>& out) {
    if (const RigidBody2D* b = world.get<RigidBody2D>(e)) {
        out = {b->velocity.x, b->velocity.y, b->angularVelocity, 0, 0, 0};
        return 2;
    }
    if (const RigidBody3D* b = world.get<RigidBody3D>(e)) {
        out = {b->velocity.x,        b->velocity.y,        b->velocity.z,
               b->angularVelocity.x, b->angularVelocity.y, b->angularVelocity.z};
        return 3;
    }
    return 0;
}

void write_velocity(World& world, Entity e, std::uint8_t dimensions, const std::array<float, 6>& v) {
    if (dimensions == 2) {
        if (RigidBody2D* b = world.get<RigidBody2D>(e)) {
            b->velocity = {v[0], v[1]};
            b->angularVelocity = v[2];
        }
    } else if (dimensions == 3) {
        if (RigidBody3D* b = world.get<RigidBody3D>(e)) {
            b->velocity = {v[0], v[1], v[2]};
            b->angularVelocity = {v[3], v[4], v[5]};
        }
    }
}

bool close(double a, double b, double tolerance) {
    return std::abs(a - b) <= std::max(tolerance, 1e-4 * std::max(1.0, std::abs(a)));
}

// Json values with numbers that may differ in their last digits.
bool alike(const Json& a, const Json& b, double tolerance) {
    if (a.is_number() && b.is_number()) return close(a.get<double>(), b.get<double>(), tolerance);
    if (a.is_array() && b.is_array() && a.size() == b.size()) {
        for (std::size_t i = 0; i < a.size(); ++i)
            if (!alike(a[i], b[i], tolerance)) return false;
        return true;
    }
    if (a.is_object() && b.is_object() && a.size() == b.size()) {
        for (auto it = a.begin(); it != a.end(); ++it) {
            const auto other = b.find(it.key());
            if (other == b.end() || !alike(it.value(), *other, tolerance)) return false;
        }
        return true;
    }
    return a == b;
}

Peer* peer_of(ServerState& server, std::int32_t owner) {
    if (owner <= 0) return nullptr;
    const auto it = server.peers.find(static_cast<std::uint32_t>(owner));
    return it != server.peers.end() ? &it->second : nullptr;
}

}  // namespace

const Networked* networked_of(const World& world, Entity e) {
    for (int depth = 0; depth < 64 && e != kNullEntity && world.alive(e); ++depth, e = world.parent(e))
        if (const Networked* n = world.get<Networked>(e)) return n;
    return nullptr;
}

// ---------------------------------------------------------------------------------------------------------------------
// Server.
// ---------------------------------------------------------------------------------------------------------------------

bool server_input(Replication::State& s, Peer& peer, BitReader& in) {
    const std::uint32_t hash = static_cast<std::uint32_t>(in.bits(32));
    const std::uint64_t first = in.count(kMaxInputSeq);
    const std::uint64_t n = in.count(kInputFrames);
    if (!in.ok() || first == 0 || n == 0) return false;
    if (!peer.joined) return true;
    if (peer.inputTick != s.tick) {
        peer.inputTick = s.tick;
        peer.inputs = 0;
    }
    if (++peer.inputs > 8) return true;  // each message repeats every frame not heard: dropping one loses nothing
    if (!peer.input) peer.input = std::make_shared<PeerInput>(s.game.input, s.game.input.action_names());
    PeerInput& input = *peer.input;
    if (hash != input.hash) {
        if (!s.server->warnedActions)
            FA_WARN("net",
                    "peer {} has other input actions than this server: its input is ignored (factoria.json \"input\" "
                    "has to be the same on both)",
                    peer.id);
        s.server->warnedActions = true;
        return true;
    }
    InputState frames[2];
    std::uint64_t view = 0;
    for (std::uint64_t i = 0; i < n; ++i) {
        InputState& frame = frames[i & 1];
        if (!decode_input(in, frame, i ? &frames[(i ^ 1) & 1] : nullptr, input.actions)) return false;
        // The time it drew at: usually one tick after the frame before.
        view = in.flag() ? (view ? view + kViewSteps : 0) : in.count(kMaxView);
        if (!in.ok()) return false;
        input.receive(first + i, frame, view);
    }
    return true;
}

void server_input_step(Replication::State& s) {
    for (auto& [id, peer] : s.server->peers)
        if (peer.input) peer.input->step();
}

void server_input_ack(Replication::State& s, Peer& peer) {
    if (!peer.input || !peer.input->started || peer.input->used == 0) return;
    const PeerInput& input = *peer.input;
    BitWriter out;
    out.u8(static_cast<std::uint8_t>(Msg::InputAck));
    out.varuint(input.used);
    out.varint(static_cast<std::int64_t>(input.newest) - static_cast<std::int64_t>(input.used));
    write_predicted(s, peer, out);
    s.send(s.links[peer.link], peer.remote, out, Delivery::Unreliable, kStateChannel);
}

void server_spawn_keys(Replication::State& s, Peer& peer) {
    if (peer.spawnKeys.empty()) return;
    World& world = s.world();
    ServerState& server = *s.server;
    std::vector<std::pair<std::uint32_t, SpawnKey>> told;
    std::erase_if(peer.spawnKeys, [&](const SpawnKey& k) {
        if (!world.alive(k.e)) return true;
        const auto it = server.byEntity.find(k.e.bits());
        if (it == server.byEntity.end()) return false;  // not tracked yet
        told.emplace_back(it->second, k);
        return true;
    });
    if (told.empty()) return;
    BitWriter out;
    out.u8(static_cast<std::uint8_t>(Msg::SpawnKeys));
    out.varuint(told.size());
    for (const auto& [netId, k] : told) {
        out.varuint(netId);
        out.varuint(k.seq);
        out.varuint(k.ordinal);
        out.varuint(k.spawner);
        out.str(k.what);
        if (const Networked* n = world.get<Networked>(k.e);
            n && n->predict && peer.predictedSpawns.size() < kMaxAckEntities)
            peer.predictedSpawns.push_back(netId);
    }
    s.send(s.links[peer.link], peer.remote, out, Delivery::ReliableOrdered, kWorldChannel);
}

namespace {

// What two machines must agree on to call two spawns the same one. Each kind is counted apart, so that what only one of
// them makes (behind `if (net.isServer)`) does not shift the others.
std::string spawn_kind(const World& world, Entity e) {
    const Networked* n = world.get<Networked>(e);
    const EntityInfo* info = world.get<EntityInfo>(e);
    return std::string(n && n->predict ? "+" : "-") + (info ? info->prefab : std::string());
}

}  // namespace

void server_spawned(Replication::State& s, Entity e, Entity by) {
    World& world = s.world();
    const Networked* n = networked_of(world, by);
    if (!n || !n->predict || !world.alive(e) || !world.has<Networked>(e)) return;
    Peer* peer = peer_of(*s.server, n->owner);
    if (!peer || !peer->input || peer->input->used == 0 || peer->spawnKeys.size() >= kMaxProvisional) return;
    if (peer->spawnSeq != peer->input->used) {
        peer->spawnSeq = peer->input->used;
        peer->spawnOrdinals.clear();
    }
    std::string what = spawn_kind(world, e);
    const std::uint32_t ordinal = peer->spawnOrdinals[what]++;
    peer->spawnKeys.push_back({peer->spawnSeq, ordinal, n->netId, std::move(what), e});
}

// ---------------------------------------------------------------------------------------------------------------------
// Client.
// ---------------------------------------------------------------------------------------------------------------------

struct ClientPrediction::FrameState {
    ClientState mirror;  // as it was before the frame, on the frames with a snapshot
    std::uint64_t tick = 0;
    std::vector<std::vector<std::uint8_t>> packets;  // the server's messages the frame handled, in order
    std::size_t count = 0;                           // how many of `packets` are this frame's
};

ClientPrediction::ClientPrediction(Replication::State& s) : s_(s), history_(s.game) {}

ClientPrediction::FrameState& ClientPrediction::frame_state(HistoryFrame& f) {
    if (!f.state) f.state = std::make_shared<FrameState>();
    return *static_cast<FrameState*>(f.state.get());
}

std::uint64_t ClientPrediction::max_replay() const {
    return static_cast<std::uint64_t>(std::lround(kReplaySeconds * s_.tick_rate()));
}

void ClientPrediction::frame_starts(double dt, int steps) {
    ClientState& c = *s_.client;
    World& world = s_.world();
    // What was made ahead of the server and never confirmed goes away.
    if (c.input)
        std::erase_if(c.provisional, [&](const SpawnKey& k) {
            // By the clock too: a client that owns nothing any more sends no input, and `acked` stands still.
            const bool waited = k.seq + 2 * kConfirmSteps <= s_.game.fixedStep;
            if (!waited && k.seq + kConfirmSteps > c.input->acked) return false;
            if (world.alive(k.e)) world.destroy(k.e);
            return true;
        });
    if (!c.wanted && !c.predicting) {  // nothing here asks for prediction: nothing is looked at
        forget();
        pending_ = 0;
        refused_ = c.unpredictable = false;
        return;
    }
    if (const std::string why = blocked(); !why.empty()) return fall_back(why);
    if (!c.predicting && !refused_) {
        forget();
        pending_ = 0;
        c.unpredictable = false;
        return;
    }
    if (const std::uint64_t seq = std::exchange(pending_, 0); seq != 0) correct(seq);
    if (s_.leaving || s_.game.hasPendingScene) return;  // asked for in the replay
    const int mb = s_.game.platform.network().predictionHistoryMB;
    std::size_t cap = static_cast<std::size_t>(mb > 0 ? mb : FrameHistory::kDefaultHistoryMB) << 20;
    cap -= std::min(cap, c.mirrorBytes);
    HistoryFrame* f = history_.begin(dt, steps, max_replay() + FrameHistory::kCaptureEvery, cap);
    // A refusal (a level still being generated, memory) is asked about again every frame.
    refused_ = !f;
    if (!f) return fall_back(history_.reason());
    c.unpredictable = false;
    FrameState& state = frame_state(*f);
    state.count = 0;
    if (f->shot) {
        count_mirrored();
        state.mirror = *s_.client;
        state.tick = s_.tick;
    }
}

std::string ClientPrediction::blocked() const {
    if (s_.game.platform.network().prediction == false)
        return "factoria.json sets \"network\": {\"prediction\": false}";
    if (starved_)
        return "the past steps that fit in factoria.json \"network\".\"predictionHistoryMB\" do not reach the round "
               "trip to the server: raise it";
    bool streamed = false;
    s_.world().each<StreamedWorld>([&](Entity, StreamedWorld& w) { streamed = streamed || w.enabled; });
    if (streamed) return "a streamed world cannot be taken back";
    if (!ScriptSnapshotAccess::available(s_.game.scripts))
        return "this platform copies the scripts' memory only when asked: add \"network\": {\"prediction\": true} to "
               "factoria.json";
    if (ScriptSnapshotAccess::debugger_attached(s_.game.scripts)) return "a debugger is attached: run without it";
    return {};
}

void ClientPrediction::fall_back(const std::string& why) {
    ClientState& c = *s_.client;
    World& world = s_.world();
    c.unpredictable = true;
    reason_ = why;
    forget();
    pending_ = 0;
    offsets_.clear();
    if (said_.contains(why)) return;
    for (const auto& [netId, r] : c.remotes) {
        if (r.owner != static_cast<std::int32_t>(c.localPeer) || !world.alive(r.e)) continue;
        const Networked* n = world.get<Networked>(r.e);
        if (!n || !n->predict) continue;
        said_.insert(why);
        FA_WARN("net",
                "'{}' has Networked.predict but is not predicted: {}. It follows the server like any other entity "
                "(docs/MULTIPLAYER.md)",
                world.id_of(r.e), why);
        return;
    }
}

void ClientPrediction::forget() {
    history_.clear();
    if (s_.client) s_.client->mirrorBytes = 0;
}

void ClientPrediction::count_mirrored() {
    ClientState& c = *s_.client;
    ++mark_;
    std::size_t live = 0;
    for (const auto& [netId, r] : c.remotes)
        for (const Sample& sample : r.samples)
            for (const auto& v : sample.values)
                if (v && v->seen != mark_) {
                    v->seen = mark_;
                    live += v->bytes;
                }
    c.mirrorBytes = *c.heldBytes - std::min(live, *c.heldBytes);
}

void ClientPrediction::frame_input() { history_.input_sampled(); }

void ClientPrediction::scene_loaded() {
    if (replaying()) return;  // the history ends by itself: its frames are of another scene
    forget();
    pending_ = 0;
    starved_ = refused_ = false;
    unreached_ = 0;
    offsets_.clear();
    for (Record& r : mine_) r.seq = 0;
    for (TruthRecord& r : truth_) r.seq = 0;
}

void ClientPrediction::packet(std::span<const std::uint8_t> data) {
    HistoryFrame* f = history_.current();
    if (!f || history_.replaying() || data.empty() || data[0] == static_cast<std::uint8_t>(Msg::InputAck)) return;
    FrameState& state = frame_state(*f);
    if (state.count == state.packets.size()) state.packets.emplace_back();
    state.packets[state.count++].assign(data.begin(), data.end());
}

void ClientPrediction::replay_packets() {
    HistoryFrame* f = history_.current();
    if (!f) return;
    const FrameState& state = frame_state(*f);
    for (std::size_t i = 0; i < state.count; ++i) client_message(s_, state.packets[i]);
}

int ClientPrediction::adjust_steps(int steps) {
    ClientInput* input = s_.client->input.get();
    if (!input || steps <= 0 || input->adjust == 0) return steps;
    if (input->adjust > 0) {
        --input->adjust;
        ++input->added;
        return steps + 1;
    }
    ++input->adjust;
    ++input->removed;
    return steps - 1;
}

void ClientPrediction::before_step() {
    ClientState& c = *s_.client;
    if (!c.ready || !c.owns) return;
    if (!c.input) c.input = std::make_shared<ClientInput>(s_.game.input, s_.game.input.action_names());
    ClientInput& input = *c.input;
    const std::uint64_t seq = s_.game.fixedStep + 1;
    InputSlot& slot = input.slots[seq % kInputSlots];
    if (!replaying() || slot.seq != seq) {
        if (!replaying() && input.newest >= seq) {  // the game was taken back by other means: a new numbering
            for (InputSlot& other : input.slots) other.seq = 0;
            input.acked = 0;
        }
        s_.game.input.read_state(slot.state, input.names);
        slot.view = c.viewAt > 0 ? static_cast<std::uint64_t>(std::llround(c.viewAt * kViewSteps)) : 0;
        slot.seq = seq;
        input.newest = seq;
    }
    input.devices.write_state(slot.state);
    if (replaying()) return;
    // Everything the server has not said it used, again: a lost packet costs nothing.
    const std::uint64_t oldest = std::max(input.acked + 1, seq >= kInputFrames ? seq - kInputFrames + 1 : 1);
    std::uint64_t first = seq;
    while (first > oldest && input.slots[(first - 1) % kInputSlots].seq == first - 1) --first;
    BitWriter out;
    out.u8(static_cast<std::uint8_t>(Msg::Input));
    out.bits(input.hash, 32);
    out.varuint(first);
    out.varuint(seq - first + 1);
    const InputState* previous = nullptr;
    std::uint64_t view = 0;
    for (std::uint64_t q = first; q <= seq; ++q) {
        const InputSlot& frame = input.slots[q % kInputSlots];
        encode_input(out, frame.state, previous);
        previous = &frame.state;
        const bool follows = frame.view == (view ? view + kViewSteps : 0);
        out.flag(follows);
        if (!follows) out.varuint(frame.view);
        view = frame.view;
    }
    s_.send(s_.links.front(), c.server, out, Delivery::Unreliable, kStateChannel);
}

bool ClientPrediction::read_state_of(Entity e, const Remote& r, State1& out) {
    World& world = s_.world();
    const EntityToRef refs = [&world](Entity to) {
        const Networked* n = world.get<Networked>(to);
        return n && n->netId != 0 ? NetRef{n->netId, {}} : NetRef{0, world.id_of(to)};
    };
    const DVec3 origin = world.parent(e) == kNullEntity ? world.origin() : DVec3{};
    out.netId = r.netId;
    out.layout = r.layout;
    out.body.clear();
    BitWriter value;
    std::string why;
    for (const NetField& field : r.fields) {
        value.clear();
        bool ok = false;
        if (field.script()) {
            Json json;
            if (s_.game.scripts.instance_field(e, field.name, json))
                ok = encode_script_value(value, json, field.step, &why);
        } else if (const void* component = world.get(e, *field.type)) {
            ok = encode_field(value, field, component, refs, origin, &why);
        }
        out.body.flag(ok);
        if (ok) out.body.raw(value.data(), value.bit_size());
    }
    out.dimensions = read_velocity(world, e, out.velocity);
    return true;
}

std::string ClientPrediction::differs(const Truth& truth, const State1& mine) {
    const Remote& r = s_.client->remotes.at(truth.netId);
    BitReader in(mine.body.data());
    for (std::size_t i = 0; i < r.fields.size(); ++i) {
        const bool present = in.flag();
        NetValue value;
        if (present && !decode_value(in, r.fields[i], value)) return r.fields[i].key();
        if (i >= truth.present.size() || !truth.present[i]) continue;
        if (!present) return r.fields[i].key();
        const NetValue& theirs = truth.values[i];
        const double tolerance = 1.5 * r.fields[i].step;
        if (theirs.num.size() != value.num.size()) return r.fields[i].key();
        for (std::size_t k = 0; k < value.num.size(); ++k)
            if (!close(theirs.num[k], value.num[k], tolerance)) return r.fields[i].key();
        if (theirs.integer != value.integer || theirs.text != value.text || !(theirs.ref == value.ref) ||
            !alike(theirs.json, value.json, tolerance))
            return r.fields[i].key();
    }
    if (truth.dimensions != mine.dimensions) return {};
    // The solver of a machine that joined the game later does not carry the same contact impulses: what differs by less
    // than can be seen is left alone. 2D speeds are pixels and degrees a second, 3D ones metres and radians.
    const bool flat = truth.dimensions == 2;
    for (std::size_t k = 0; k < truth.velocity.size(); ++k) {
        const bool linear = k < static_cast<std::size_t>(truth.dimensions);
        const float allowed = linear ? (flat ? 2.0f : 0.05f) : (flat ? 3.0f : 0.5f);
        if (std::abs(truth.velocity[k] - mine.velocity[k]) > allowed) return "its velocity";
    }
    return {};
}

void ClientPrediction::say_restless(std::uint32_t netId) {
    // Corrected on most of a second's acknowledgements: something that decides what is compared is not being told.
    if (recent_.size() < static_cast<std::size_t>(s_.tick_rate()) / 3) return;
    const auto it = s_.client->remotes.find(netId);
    if (it == s_.client->remotes.end() || !s_.world().alive(it->second.e)) return;
    if (!said_.insert(cause_).second) return;
    FA_WARN(
        "net",
        "prediction is corrected on almost every step: {} of '{}' is not what the server says. Something that decides "
        "it is not in Networked.fields, or is not the same on both machines (a timer or tween started at different "
        "moments, what a behaviour reads of another entity that is not predicted): replicate what it depends on, or "
        "take the field out of Networked.fields (docs/MULTIPLAYER.md)",
        cause_, s_.world().id_of(it->second.e));
}

bool ClientPrediction::on_input_ack(BitReader& in) {
    ClientState& c = *s_.client;
    const std::uint64_t used = in.count(kMaxInputSeq);
    const std::int64_t margin = std::clamp<std::int64_t>(in.varint(), -1000000, 1000000);
    const std::uint64_t n = in.count(kMaxAckEntities);
    if (!in.ok() || used == 0) return false;
    if (!c.input) return true;
    if (used > c.input->newest) {
        // Either a numbering that is gone, or this client fell behind (a stall drops steps): the server went on without
        // its frames. Then the newest it has is one of ours, and the margin says how many steps to add.
        if (margin < 0 && static_cast<std::int64_t>(used) + margin <= static_cast<std::int64_t>(c.input->newest)) {
            margin_ = static_cast<int>(std::max<std::int64_t>(margin, -100));
            c.input->margin(margin_);
        }
        return true;
    }
    if (used <= c.input->acked) return true;  // late
    c.input->acked = used;
    margin_ = static_cast<int>(std::clamp<std::int64_t>(margin, -100, 100));
    c.input->margin(margin_);
    TruthRecord& record = truth_[used % kInputSlots];
    record.seq = used;
    record.entities.resize(static_cast<std::size_t>(n));
    for (Truth& truth : record.entities) {
        truth.netId = static_cast<std::uint32_t>(in.count(0xffffffffu));
        truth.layout = static_cast<std::uint32_t>(in.count(kMaxLayouts));
        const std::uint64_t length = in.varuint();
        if (!in.ok() || length > in.remaining_bits()) return false;
        const auto it = c.remotes.find(truth.netId);
        if (it == c.remotes.end() || it->second.layout != truth.layout) {
            for (std::uint64_t left = length; left > 0;) {
                const int take = static_cast<int>(std::min<std::uint64_t>(left, 64));
                in.bits(take);
                left -= static_cast<std::uint64_t>(take);
            }
            truth.netId = 0;
        } else {
            const std::vector<NetField>& fields = it->second.fields;
            const std::size_t before = in.remaining_bits();
            truth.present.assign(fields.size(), 0);
            truth.values.resize(fields.size());
            for (std::uint8_t& present : truth.present) present = in.flag() ? 1 : 0;
            for (std::size_t i = 0; i < fields.size(); ++i) {
                truth.values[i] = NetValue{};
                if (!truth.present[i]) continue;
                if (!decode_value(in, fields[i], truth.values[i])) return false;
                if (!truth.values[i].refused.empty()) truth.present[i] = 0;
            }
            if (before - in.remaining_bits() != length) return false;
        }
        truth.dimensions = static_cast<std::uint8_t>(in.bits(2));
        if (truth.dimensions == 1) return false;
        truth.velocity = {};
        const int floats = truth.dimensions == 2 ? 3 : truth.dimensions == 3 ? 6 : 0;
        for (int k = 0; k < floats; ++k) truth.velocity[static_cast<std::size_t>(k)] = in.f32();
    }
    if (!in.ok()) return false;

    const Record& mine = mine_[used % kInputSlots];
    if (mine.seq != used) return true;
    for (const Truth& truth : record.entities) {
        if (truth.netId == 0) continue;
        for (std::size_t i = 0; i < mine.count; ++i) {
            const State1& state = mine.entities[i];
            if (state.netId != truth.netId || state.layout != truth.layout) continue;
            std::string what = differs(truth, state);
            if (what.empty()) continue;
            pending_ = pending_ == 0 ? used : std::min(pending_, used);
            cause_ = std::move(what);
            say_restless(truth.netId);
        }
    }
    return true;
}

void ClientPrediction::write_truth(const TruthRecord& record) {
    ClientState& c = *s_.client;
    World& world = s_.world();
    const RefToEntity refs = [this](const NetRef& ref, Entity& out) {
        out = find_ref_of(s_, ref);
        return out != kNullEntity || ref.null();
    };
    for (const Truth& truth : record.entities) {
        const auto it = truth.netId != 0 ? c.remotes.find(truth.netId) : c.remotes.end();
        if (it == c.remotes.end()) continue;
        const Remote& r = it->second;
        if (!r.predicted || r.layout != truth.layout || !world.alive(r.e)) continue;
        const DVec3 origin = world.parent(r.e) == kNullEntity ? world.origin() : DVec3{};
        for (std::size_t i = 0; i < r.fields.size() && i < truth.present.size(); ++i) {
            if (!truth.present[i]) continue;
            const NetField& field = r.fields[i];
            if (field.script())
                s_.game.scripts.set_instance_field(r.e, field.name, truth.values[i].json);
            else if (void* component = world.get(r.e, *field.type))
                apply_field(field, component, truth.values[i], refs, origin);
        }
        write_velocity(world, r.e, truth.dimensions, truth.velocity);
    }
}

void ClientPrediction::carry_forward(const TruthRecord& record, std::uint64_t seq) {
    // Written over the present as it is, a state a round trip old would jump everything back. The present moves instead
    // by how far the server is from what was here at that step.
    const Record& mine = mine_[seq % kInputSlots];
    if (mine.seq != seq) return write_truth(record);
    ClientState& c = *s_.client;
    TruthRecord moved = record;
    State1 here;
    for (Truth& truth : moved.entities) {
        const auto it = truth.netId != 0 ? c.remotes.find(truth.netId) : c.remotes.end();
        if (it == c.remotes.end()) continue;
        const Remote& r = it->second;
        if (!r.predicted || r.layout != truth.layout || !s_.world().alive(r.e)) continue;
        const auto end = mine.entities.begin() + static_cast<std::ptrdiff_t>(mine.count);
        const auto then = std::find_if(mine.entities.begin(), end, [&](const State1& state) {
            return state.netId == truth.netId && state.layout == truth.layout;
        });
        if (then == end || !read_state_of(r.e, r, here)) continue;
        BitReader before(then->body.data());
        BitReader after(here.body.data());
        for (std::size_t i = 0; i < r.fields.size() && i < truth.present.size(); ++i) {
            NetValue was, now;
            const bool had = before.flag(), has = after.flag();
            if ((had && !decode_value(before, r.fields[i], was)) || (has && !decode_value(after, r.fields[i], now)))
                break;
            if (!truth.present[i] || !had || !has) continue;
            NetValue& theirs = truth.values[i];
            const FieldInfo* info = r.fields[i].field;
            if (!theirs.num.empty() && theirs.num.size() == was.num.size() && theirs.num.size() == now.num.size()) {
                for (std::size_t k = 0; k < theirs.num.size(); ++k)
                    theirs.num[k] = now.num[k] + theirs.num[k] - was.num[k];
            } else if (info && info->kind == FieldKind::Int) {
                theirs.integer = now.integer + theirs.integer - was.integer;
            } else if (theirs.json.is_number() && was.json.is_number() && now.json.is_number()) {
                theirs.json = now.json.get<double>() + theirs.json.get<double>() - was.json.get<double>();
            } else if (theirs == was) {
                truth.present[i] = 0;  // the server says nothing new: what was predicted since stays
            }
        }
        for (std::size_t k = 0; k < truth.velocity.size(); ++k)
            truth.velocity[k] = here.velocity[k] + truth.velocity[k] - then->velocity[k];
    }
    write_truth(moved);
    // What was noted since was without it: compared, it would be moved a second time.
    for (Record& later : mine_)
        if (later.seq >= seq) later.seq = 0;
}

void ClientPrediction::after_step() {
    ClientState& c = *s_.client;
    if (!c.predicting) return;
    World& world = s_.world();
    const std::uint64_t seq = s_.game.fixedStep + 1;
    if (replaying() && truth_[seq % kInputSlots].seq == seq) write_truth(truth_[seq % kInputSlots]);
    Record& record = mine_[seq % kInputSlots];
    record.seq = seq;
    record.count = 0;
    for (const auto& [netId, r] : c.remotes) {
        if (!r.predicted || !world.alive(r.e) || record.count >= kMaxAckEntities) continue;
        if (record.count == record.entities.size()) record.entities.emplace_back();
        read_state_of(r.e, r, record.entities[record.count++]);
    }
}

Vec3 ClientPrediction::drawn_position(Entity e) const {
    const World& world = s_.world();
    if (const Transform* pose = s_.world().interp().pose_of(e)) return pose->position;
    if (const auto it = offsets_.find(e.bits()); it != offsets_.end())
        if (const Transform* t = world.get<Transform>(e)) return t->position + it->second;
    const Transform* t = world.get<Transform>(e);
    return t ? t->position : Vec3{};
}

float ClientPrediction::snap_distance(Entity e) const {
    // A 3D world counts metres, a 2D one pixels (physics.pixelsPerMeter of them to the metre). The entity says which it
    // is by what it has; with neither kind of component, the camera does.
    World& world = s_.world();
    if (world.get<RigidBody3D>(e) || world.get<Collider3D>(e) || world.get<MeshRenderer>(e)) return kSnapMetres;
    bool flat = world.get<RigidBody2D>(e) || world.get<Collider2D>(e) || world.get<Sprite>(e);
    if (!flat) {
        flat = true;
        world.each<Camera>([&](Entity, const Camera& camera) {
            if (camera.primary && camera.projection == Projection::Perspective) flat = false;
        });
    }
    return flat ? kSnapMetres * s_.game.project.pixelsPerMeter : kSnapMetres;
}

void ClientPrediction::correct(std::uint64_t seq) {
    ClientState& c = *s_.client;
    World& world = s_.world();
    const TruthRecord& truth = truth_[seq % kInputSlots];
    const std::uint64_t now = s_.game.fixedStep;
    if (truth.seq != seq || now < seq) return;
    // A step from before the history began (prediction just started) has nothing to be compared with: a later one will.
    if (now - seq <= max_replay() && !history_.reaches(seq - 1)) {
        // A second of them with a history cut short by its memory cap: it never will (blocked()).
        if (history_.capped() && ++unreached_ >= s_.tick_rate()) starved_ = true;
        return;
    }
    unreached_ = 0;
    ++corrections_;
    recent_.push_back(now);
    while (!recent_.empty() && recent_.front() + static_cast<std::uint64_t>(s_.tick_rate()) < now) recent_.pop_front();

    std::vector<std::pair<Entity, Vec3>> drawn;
    for (const auto& [netId, r] : c.remotes)
        if (r.predicted && world.alive(r.e)) drawn.emplace_back(r.e, drawn_position(r.e));
    const auto start = std::chrono::steady_clock::now();
    bool replayed = false;
    if (now - seq <= max_replay() && now >= backoffUntil_ && history_.reaches(seq - 1)) {
        s_.game.scripts.set_net_live(true);
        replayed = history_.replay(
            seq - 1,
            [&](HistoryFrame& f) {
                const FrameState& state = frame_state(f);
                *s_.client = state.mirror;
                s_.tick = state.tick;
                replayed_ += now - f.step;
            },
            [&](HistoryFrame& f, bool captured) {
                // A net.leave in one of them waits for the last (teardown), so that the game goes on from the present.
                if (captured) {
                    FrameState& state = frame_state(f);
                    state.mirror = *s_.client;
                    state.tick = s_.tick;
                }
                return true;
            });
        s_.game.scripts.set_net_live(false);
    }
    if (s_.leaving) return;
    if (!replayed) {
        ++snaps_;
        carry_forward(truth, seq);
    }
    lastMs_ = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count();
    if (lastMs_ > kBudgetMs) backoffUntil_ = now + static_cast<std::uint64_t>(s_.tick_rate()) / 2;

    for (const auto& [e, before] : drawn) {
        const Transform* t = world.alive(e) ? world.get<Transform>(e) : nullptr;
        const Vec3 off = t ? before - t->position : Vec3{};
        const float far2 = off.x * off.x + off.y * off.y + off.z * off.z;
        if (const float snap = t ? snap_distance(e) : 0.0f; t && far2 > 1e-8f && far2 <= snap * snap)
            offsets_[e.bits()] = off;
        else
            offsets_.erase(e.bits());
    }
}

void ClientPrediction::drawn(double dt) {
    World& world = s_.world();
    const float keep = det::exp(static_cast<float>(-std::max(0.0, dt) / kFadeSeconds));
    for (auto it = offsets_.begin(); it != offsets_.end();) {
        const Entity e = Entity::from_bits(it->first);
        Vec3& off = it->second;
        off = {off.x * keep, off.y * keep, off.z * keep};
        if (!world.alive(e) || off.x * off.x + off.y * off.y + off.z * off.z < 1e-6f) {
            it = offsets_.erase(it);
            continue;
        }
        interp_offset(world, e, off);
        ++it;
    }
}

bool ClientPrediction::on_spawn_keys(BitReader& in) {
    ClientState& c = *s_.client;
    const std::uint64_t n = in.count(kMaxProvisional);
    for (std::uint64_t i = 0; i < n && in.ok(); ++i) {
        const std::uint32_t netId = static_cast<std::uint32_t>(in.count(0xffffffffu));
        SpawnKey key;
        key.seq = in.count(kMaxInputSeq);
        key.ordinal = static_cast<std::uint32_t>(in.count(0xffffffffu));
        key.spawner = static_cast<std::uint32_t>(in.count(0xffffffffu));
        key.what = in.str(kMaxPrefabText + 1);
        if (c.spawnKeys.size() >= kMaxProvisional) c.spawnKeys.erase(c.spawnKeys.begin());
        c.spawnKeys[netId] = key;
    }
    return in.ok();
}

bool ClientPrediction::predicts(Entity e) const {
    const ClientState& c = *s_.client;
    if (!c.predicting) return false;
    const Networked* n = networked_of(s_.world(), e);
    if (!n || !n->predict || n->remote) return false;
    if (n->netId != 0) return true;
    return std::any_of(c.provisional.begin(), c.provisional.end(),
                       [&](const SpawnKey& k) { return k.e != kNullEntity && s_.world().get<Networked>(k.e) == n; });
}

void ClientPrediction::spawned(Entity e, Entity by) {
    ClientState& c = *s_.client;
    World& world = s_.world();
    if (!predicts(by) || !world.alive(e) || !world.has<Networked>(e) || c.provisional.size() >= kMaxProvisional) return;
    const std::uint64_t seq = s_.game.fixedStep + 1;
    if (c.spawnSeq != seq) {
        c.spawnSeq = seq;
        c.spawnOrdinals.clear();
    }
    const Networked* n = networked_of(world, by);
    std::string what = spawn_kind(world, e);
    const std::uint32_t ordinal = c.spawnOrdinals[what]++;
    c.provisional.push_back({seq, ordinal, n ? n->netId : 0, std::move(what), e});
}

Entity ClientPrediction::adopt(std::uint32_t netId, bool& gone) {
    gone = false;
    ClientState& c = *s_.client;
    const auto key = c.spawnKeys.find(netId);
    if (key == c.spawnKeys.end()) return kNullEntity;
    const SpawnKey wanted = key->second;
    c.spawnKeys.erase(key);
    for (auto it = c.provisional.begin(); it != c.provisional.end(); ++it) {
        if (it->seq != wanted.seq || it->ordinal != wanted.ordinal || it->spawner != wanted.spawner ||
            it->what != wanted.what)
            continue;
        const Entity e = it->e;
        c.provisional.erase(it);
        gone = !s_.world().alive(e);
        return gone ? kNullEntity : e;
    }
    return kNullEntity;
}

Json ClientPrediction::info() const {
    const ClientState& c = *s_.client;
    std::size_t entities = 0;
    for (const auto& [netId, r] : c.remotes) entities += r.predicted ? 1 : 0;
    std::size_t lately = 0;
    for (const std::uint64_t step : recent_)
        lately += step + static_cast<std::uint64_t>(s_.tick_rate()) >= s_.game.fixedStep ? 1 : 0;
    Json out = Json::object({{"entities", entities},
                             {"corrections", corrections_},
                             {"correctionsPerSecond", lately},
                             {"snapped", snaps_},
                             {"stepsReplayed", replayed_},
                             {"lastMs", std::round(lastMs_ * 100) / 100},
                             {"historyKB", history_.bytes() / 1024},
                             {"provisional", c.provisional.size()}});
    if (c.input) {
        out["inputMargin"] = margin_;
        out["stepsAdded"] = c.input->added;
        out["stepsRemoved"] = c.input->removed;
    }
    out["mirrorKB"] = c.mirrorBytes / 1024;
    if (c.unpredictable) out["reason"] = reason_;
    return out;
}

}  // namespace fa::net
