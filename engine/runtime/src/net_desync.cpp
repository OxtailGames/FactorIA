// The machines of a match tell each other what state they are in, and when two differ, name the step, the entity and
// the first field (docs/design/NETWORK_MATCH.md, "Desyncs").
#include <algorithm>
#include <unordered_map>
#include <unordered_set>

#include "fa/scene/particle_store.h"
#include "fa/scene/serialize.h"
#include "net_match.h"
#include "resimulation.h"

namespace fa::net {

namespace {

constexpr std::size_t kCheckpointsKept = 16;  // hashes; only the last kMatchCheckpoints have a snapshot
constexpr std::size_t kMaxTheirSteps = 64;
constexpr std::size_t kMaxResultText = 4096;
constexpr std::uint64_t kAnswerUs = 5'000'000;
constexpr std::uint64_t kEndUs = 500'000;

std::string cut(std::string text, std::size_t size) {
    if (text.size() > size) text.resize(size);
    return text;
}

std::string shown(const Json* v) {
    if (!v) return "nothing";
    std::string text = v->dump(-1, ' ', false, Json::error_handler_t::replace);
    if (text.size() > 120) text = text.substr(0, 117) + "...";
    return text;
}

// The first place two values differ: its path of keys, and what each side holds there.
bool first_difference(const Json* a, const Json* b, std::string& path, const Json*& left, const Json*& right) {
    if (a && b && *a == *b) return false;
    if (a && b && a->is_object() && b->is_object()) {
        std::vector<std::string> keys;
        for (const auto& [key, value] : a->items()) keys.push_back(key);
        for (const auto& [key, value] : b->items())
            if (!a->contains(key)) keys.push_back(key);
        std::sort(keys.begin(), keys.end());
        for (const std::string& key : keys) {
            const auto ia = a->find(key);
            const auto ib = b->find(key);
            std::string at = path.empty() ? key : path + "." + key;
            if (first_difference(ia == a->end() ? nullptr : &*ia, ib == b->end() ? nullptr : &*ib, at, left, right)) {
                path = std::move(at);
                return true;
            }
        }
        return false;
    }
    left = a;
    right = b;
    return true;
}

}  // namespace

std::string describe_difference(const std::string& id, const Json& mine, const Json& theirs,
                                const std::string& mineName, const std::string& theirName) {
    const std::string subject = id.empty() ? std::string("the world") : "entity '" + id + "'";
    std::string path;
    const Json* left = nullptr;
    const Json* right = nullptr;
    if (!mine.is_object() || !theirs.is_object() || !first_difference(&mine, &theirs, path, left, right))
        return ": " + subject + " differs on " + theirName + " in what a dump does not show";
    if (path == "entity") return ": " + subject + " exists on " + (left ? mineName : theirName) + " only";
    if (path.starts_with("entity.")) path.erase(0, 7);
    if (path.starts_with("components.")) {
        path.erase(0, 11);
        const std::size_t dot = path.find('.');
        path = dot == std::string::npos ? "component " + path
                                        : "component " + path.substr(0, dot) + " field " + path.substr(dot + 1);
    }
    return ": " + subject + " " + path + ": " + shown(left) + " on " + mineName + ", " + shown(right) + " on " +
           theirName;
}

NetMatch::Checkpoint* NetMatch::checkpoint_at(std::uint64_t step) {
    for (Checkpoint& c : checkpoints_)
        if (c.step == step) return &c;
    return nullptr;
}

void NetMatch::checkpoint(std::uint64_t step) {
    StateHashOptions options;
    options.includeRuntime = false;  // caches and timers of one machine are not compared
    options.perEntity = true;
    options.portable = &I_.world;
    StateHash hash = world_state_hash(I_.world, options);
    Checkpoint* c = checkpoint_at(step);
    if (!c) {
        checkpoints_.emplace_back();
        if (checkpoints_.size() > kCheckpointsKept) checkpoints_.pop_front();
        c = &checkpoints_.back();
        c->step = step;
    }
    c->hash = hash.hash;
    c->entities = std::move(hash.perEntity);
}

void NetMatch::compare_hashes() {
    const std::uint64_t all = confirmed();
    if (!host()) {
        for (Checkpoint& c : checkpoints_) {
            if (c.sent || c.step > all || c.step >= step_) continue;
            c.sent = true;
            BitWriter out;
            out.u8(static_cast<std::uint8_t>(Msg::Match));
            out.u8(static_cast<std::uint8_t>(Sub::Hash));
            out.varuint(c.step);
            out.bits(c.hash, 64);
            send_to(0, out, Delivery::ReliableOrdered);
        }
        return;
    }
    if (askedStep_ && s_.now() - askedUs_ > kAnswerUs && desync_.empty()) {
        const std::string text = "the state differs at step " + std::to_string(*askedStep_);
        send_result(*askedStep_, text);
        desynced(*askedStep_, text);
        return;
    }
    for (auto it = theirHashes_.begin(); it != theirHashes_.end();) {
        const std::uint64_t step = it->first;
        if (step > all || step >= step_) break;
        if (const Checkpoint* c = checkpoint_at(step); c && !askedStep_ && desync_.empty()) {
            for (const auto& [peer, hash] : it->second) {
                if (hash == c->hash) continue;
                askedStep_ = step;
                askedPeer_ = peer;
                askedUs_ = s_.now();
                BitWriter out;
                out.u8(static_cast<std::uint8_t>(Msg::MatchData));
                out.u8(static_cast<std::uint8_t>(Sub::DesyncAsk));
                out.varuint(step);
                const std::size_t n = std::min(c->entities.size(), kMaxDesyncEntities);
                out.varuint(n);
                for (std::size_t i = 0; i < n; ++i) {
                    out.str(cut(c->entities[i].id, kMaxNetEntityId));
                    out.bits(c->entities[i].hash, 64);
                }
                send_to(peer, out, Delivery::ReliableOrdered);
                break;
            }
        }
        it = theirHashes_.erase(it);
    }
}

void NetMatch::hash_message(std::uint32_t peer, BitReader& in) {
    const std::uint64_t step = in.count(kMaxInputSeq);
    const std::uint64_t hash = in.bits(64);
    if (!host() || !in.ok() || step % kMatchHashEvery != 0 || step > step_ + kMaxMatchAhead) return;
    theirHashes_[step][peer] = hash;
    while (theirHashes_.size() > kMaxTheirSteps) theirHashes_.erase(theirHashes_.begin());
}

// The entity (or, for an empty id, what is not an entity's) as it was before `step` ran.
Json NetMatch::dump_entity(std::uint64_t step, const std::string& id) {
    const auto shot = std::find_if(shots_.begin(), shots_.end(), [step](const Shot& s) { return s.step == step; });
    if (shot == shots_.end()) return nullptr;
    EngineSnapshot now;
    const bool inFrame = std::exchange(I_.inFrame, false);
    std::swap(I_.input, *framed_);
    Json out;
    if (I_.self->capture(now)) {
        const Resimulation quiet(I_);
        RestoreOptions restore;
        restore.keepRecording = true;
        I_.audio.set_replaying(true);
        if (I_.self->restore(*shot->snapshot, restore)) {
            if (id.empty()) {
                out = Json::object({{"random generator", state_hash_hex(I_.world.rng().state())},
                                    {"clock", I_.world.time()},
                                    {"particles", I_.world.particles().particle_count()}});
            } else if (const Entity e = I_.world.find_by_id(id); I_.world.alive(e)) {
                EntityJsonOptions options;
                options.includeChildren = false;
                options.includeDefaults = true;
                out = Json::object({{"entity", entity_to_json(I_.world, e, options)}});
            } else {
                out = Json::object();
            }
        }
        if (const Result<void> back = I_.self->restore(now, restore); !back)
            FA_ERROR("net", "comparing with another machine, the game could not be put back: {}", back.error().message);
    }
    std::swap(I_.input, *framed_);
    I_.inFrame = inFrame;
    return out;
}

void NetMatch::desync_ask(BitReader& in) {
    const std::uint64_t step = in.count(kMaxInputSeq);
    const std::uint64_t n = in.count(kMaxDesyncEntities);
    std::vector<std::pair<std::string, std::uint64_t>> theirs;
    for (std::uint64_t i = 0; in.ok() && i < n; ++i) {
        std::string id = in.str(kMaxNetEntityId);
        const std::uint64_t hash = in.bits(64);
        theirs.emplace_back(std::move(id), hash);
    }
    if (host() || !in.ok()) return;
    std::string differs;
    if (const Checkpoint* c = checkpoint_at(step)) {
        std::unordered_map<std::string, std::uint64_t> mine;
        for (const EntityHash& e : c->entities) mine.emplace(cut(e.id, kMaxNetEntityId), e.hash);
        for (const auto& [id, hash] : theirs) {
            const auto it = mine.find(id);
            if (it != mine.end() && it->second == hash) continue;
            differs = id;
            break;
        }
        if (differs
                .empty()) {  // every one of the host's is the same here: the first this machine has and the host lacks
            std::unordered_set<std::string> known;
            for (const auto& [id, hash] : theirs) known.insert(id);
            for (const EntityHash& e : c->entities) {
                const std::string id = cut(e.id, kMaxNetEntityId);
                if (known.contains(id)) continue;
                differs = id;
                break;
            }
        }
    }
    const Json dump = dump_entity(step, differs);
    std::string text = dump.dump(-1, ' ', false, Json::error_handler_t::replace);
    if (text.size() > kMaxDesyncDump) text = "null";
    BitWriter out;
    out.u8(static_cast<std::uint8_t>(Msg::Match));
    out.u8(static_cast<std::uint8_t>(Sub::DesyncDump));
    out.varuint(step);
    out.str(cut(differs, kMaxNetEntityId));
    out.str(text);
    send_to(0, out, Delivery::ReliableOrdered);
}

void NetMatch::desync_dump(std::uint32_t peer, BitReader& in) {
    const std::uint64_t step = in.count(kMaxInputSeq);
    const std::string id = in.str(kMaxNetEntityId);
    const std::string text = in.str(kMaxDesyncDump);
    if (!host() || !in.ok() || !askedStep_ || *askedStep_ != step || askedPeer_ != peer || !desync_.empty()) return;
    const Remote* remote = remote_of(peer);
    const std::string them = "player " + std::to_string(remote ? remote->player : 0);
    const Json theirs = Json::parse(text, nullptr, false);
    const Json mine = dump_entity(step, id);
    const std::string what = cut("the state differs at step " + std::to_string(step) +
                                     describe_difference(id, mine, theirs, "the host", them),
                                 kMaxResultText);
    send_result(step, what);
    desynced(step, what);
}

void NetMatch::send_result(std::uint64_t step, const std::string& text) {
    BitWriter out;
    out.u8(static_cast<std::uint8_t>(Msg::MatchData));
    out.u8(static_cast<std::uint8_t>(Sub::DesyncResult));
    out.varuint(step);
    out.str(text);
    for (const auto& [id, remote] : remotes_) send_to(id, out, Delivery::ReliableOrdered);
}

void NetMatch::desync_result(BitReader& in) {
    const std::uint64_t step = in.count(kMaxInputSeq);
    const std::string text = in.str(kMaxResultText);
    if (!host() && in.ok() && desync_.empty()) desynced(step, text);
}

void NetMatch::desynced(std::uint64_t step, const std::string& text) {
    if (!desync_.empty()) return;
    desync_ = text;
    desyncStep_ = step;
    askedStep_.reset();
    FA_ERROR("net", "the machines of the match do not agree: {}", text);
    s_.emit({NetEvent::Type::Desync, static_cast<std::uint32_t>(me_), kNullEntity, 0, text});
    flush_scripts(s_);
    if (options_.stopOnDesync) {
        over_ = true;
        // The host waits longer: its message is on the way to the others.
        endUs_ = s_.now() + (host() ? 2 * kEndUs : kEndUs);
    }
}

}  // namespace fa::net
