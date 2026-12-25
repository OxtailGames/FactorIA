// Who watches a match instead of playing it (docs/design/NETWORK_MATCH.md, "Spectators and replays"): every machine keeps
// the inputs of each step since the start, a spectator is sent them and runs the game from the beginning, and a replay
// file is the same bytes.
#include <algorithm>
#include <charconv>
#include <cmath>

#include "fa/core/build_info.h"
#include "fa/core/strings.h"
#include "fa/platform/speech.h"
#include "fa/runtime/internal/rewind.h"
#include "net_input.h"
#include "net_match.h"

namespace fa::net {

namespace {

constexpr std::uint64_t kNeverDropped = ~std::uint64_t{0};

std::string hex(std::uint64_t value) { return state_hash_hex(value); }

// A record of the log as bytes: BitReader::str is for text and repairs what is not UTF-8, which a record is not.
std::string read_record(BitReader& in) {
    const std::uint64_t n = in.count(kMaxMatchRecordBytes);
    if (!in.ok() || n * 8 > in.remaining_bits()) {
        in.fail();
        return {};
    }
    std::string bytes(static_cast<std::size_t>(n), '\0');
    for (char& c : bytes) c = static_cast<char>(in.u8());
    return bytes;
}

}  // namespace

// ---------------------------------------------------------------------------------------------------------------------
// The log. A record: who leaves at this step, the state's hash when it is one that is compared, and each player's frame.
// ---------------------------------------------------------------------------------------------------------------------

bool NetMatch::append(const std::string& record) {
    BitWriter entry;
    entry.str(record);
    if (logFull_ || entry.byte_size() > kMaxMatchLogBytes - log_.size()) {
        logFull_ = true;
        return false;
    }
    log_.append(entry.data().begin(), entry.data().end());
    logEnds_.push_back(static_cast<std::uint32_t>(log_.size()));
    return true;
}

void NetMatch::record(std::uint64_t sure) {
    while (!logFull_ && logEnds_.size() < sure) {
        const std::uint64_t step = logEnds_.size();
        BitWriter out;
        std::uint8_t left = 0;
        for (int p = 0; p < options_.players; ++p)
            if (tracks_[static_cast<std::size_t>(p)].dropStep == step)
                left = static_cast<std::uint8_t>(left | (1u << p));
        out.u8(left);
        const Checkpoint* c = step % kMatchHashEvery == 0 ? checkpoint_at(step) : nullptr;
        out.flag(c != nullptr);
        if (c) out.bits(c->hash, 64);
        for (int p = 0; p < options_.players; ++p) {
            MatchFrame f = used_frame(p, step);
            InputState& previous = logPrevious_[static_cast<std::size_t>(p)];
            encode_input(out, f.input, step == 0 ? nullptr : &previous);
            out.varuint(f.commands.size());
            for (const MatchCommand& command : f.commands) {
                out.str(command.name);
                out.str(command.args);
            }
            previous = std::move(f.input);
        }
        if (!append(std::string(out.data().begin(), out.data().end())))
            FA_WARN("net", "the match is too long to keep: it cannot be watched or saved past step {}", step);
    }
}

bool NetMatch::decode_record() {
    const std::size_t start = log_start(decoded_);
    const auto* bytes = reinterpret_cast<const std::uint8_t*>(log_.data());
    BitReader entry(std::span<const std::uint8_t>(bytes + start, log_start(decoded_ + 1) - start));
    const std::string record = read_record(entry);
    BitReader in(std::span<const std::uint8_t>(reinterpret_cast<const std::uint8_t*>(record.data()), record.size()));
    const std::uint8_t left = in.u8();
    const bool compared = in.flag();
    const std::uint64_t hash = compared ? in.bits(64) : 0;
    std::array<MatchFrame, kMaxPlayers> frames;
    for (int p = 0; p < options_.players && in.ok(); ++p) {
        MatchFrame& f = frames[static_cast<std::size_t>(p)];
        InputState& previous = logPrevious_[static_cast<std::size_t>(p)];
        if (!decode_input(in, f.input, decoded_ == 0 ? nullptr : &previous, actions_.size())) return false;
        const std::uint64_t commands = in.count(kMaxCommandsPerStep);
        for (std::uint64_t c = 0; in.ok() && c < commands; ++c) {
            MatchCommand command;
            command.name = in.str(kMaxCommandName);
            command.args = in.str(kMaxCommandBytes);
            f.commands.push_back(std::move(command));
        }
        previous = f.input;
    }
    if (!entry.ok() || !in.ok() || (left & 1u) != 0 || (left >> options_.players) != 0) return false;
    for (int p = 0; p < options_.players; ++p) {
        Track& t = tracks_[static_cast<std::size_t>(p)];
        if (((left >> p) & 1u) != 0 && t.dropStep == kNeverDropped) t.dropStep = decoded_;
        t.frames.push_back(std::move(frames[static_cast<std::size_t>(p)]));
    }
    if (compared) fedHashes_[decoded_] = hash;
    ++decoded_;
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// The host and its spectators.
// ---------------------------------------------------------------------------------------------------------------------

void NetMatch::send_feed() {
    if (!host()) return;
    for (const auto& [id, peer] : s_.server->peers) {
        if (!peer.watching || !peer.ready || peer.closing) continue;
        const auto [it, fresh] = spectators_.try_emplace(id);
        Spectator& w = it->second;
        if (fresh) {
            const double seconds = std::max(options_.spectatorDelay, peer.watchDelayMs / 1000.0);
            w.delaySteps = static_cast<std::uint64_t>(std::llround(seconds / I_.fixedDt));
            // It is in, as a player would be told (net.join resolves); no script of the host hears it come.
            BitWriter joined;
            joined.u8(static_cast<std::uint8_t>(Msg::Joined));
            send_to(id, joined, Delivery::ReliableOrdered);
            BitWriter out;
            out.u8(static_cast<std::uint8_t>(Msg::MatchData));
            out.u8(static_cast<std::uint8_t>(Sub::Watch));
            out.bits(options_.seed, 64);
            out.u8(static_cast<std::uint8_t>(options_.players));
            out.u8(static_cast<std::uint8_t>(options_.inputDelay));
            out.u8(static_cast<std::uint8_t>(options_.maxRollback));
            out.bits(slotBase_, 32);
            send_to(id, out, Delivery::ReliableOrdered);
        }
        const std::uint64_t old = step_ - std::min(step_, w.delaySteps);  // what is as old as was asked for
        const std::uint64_t end = std::min<std::uint64_t>(logEnds_.size(), old);
        while (w.sent < end && log_start(w.sent) - log_start(w.acked) < kMatchFeedWindow) {
            std::uint64_t to = w.sent + 1;
            while (to < end && to - w.sent < kMaxFeedRecords &&
                   log_start(to + 1) - log_start(w.sent) <= kMatchFeedBytes)
                ++to;
            BitWriter out;
            out.u8(static_cast<std::uint8_t>(Msg::MatchData));
            out.u8(static_cast<std::uint8_t>(Sub::Feed));
            out.varuint(w.sent);
            out.varuint(to - w.sent);
            const std::size_t size = log_start(to) - log_start(w.sent);
            out.raw(std::span<const std::uint8_t>(
                        reinterpret_cast<const std::uint8_t*>(log_.data()) + log_start(w.sent), size),
                    size * 8);
            send_to(id, out, Delivery::ReliableOrdered);
            w.sent = to;
        }
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// Watching.
// ---------------------------------------------------------------------------------------------------------------------

void NetMatch::watch_message(BitReader& in) {
    const std::uint64_t seed = in.bits(64);
    const int players = in.u8();
    const int delay = in.u8();
    const int rollback = in.u8();
    const auto slotBase = static_cast<std::uint32_t>(in.bits(32));
    if (!in.ok() || !valid_slot_base(slotBase) || players < 2 || players > kMaxPlayers || delay > kMaxInputDelay ||
        rollback < 1 || rollback > kMaxMatchRollback)
        return s_.lost("the host's match cannot be read");
    options_.seed = seed;
    slotBase_ = slotBase;
    options_.players = players;
    options_.inputDelay = delay_ = delay;
    options_.maxRollback = rollback;
    me_ = players;  // the number of no player
    for (int p = 0; p < players; ++p) tracks_[static_cast<std::size_t>(p)].playing = true;
    noSnapshots_ = true;  // only settled steps are run
    phase_ = Phase::Starting;
}

void NetMatch::feed_message(BitReader& in) {
    const std::uint64_t first = in.count(kMaxInputSeq);
    const std::uint64_t n = in.count(kMaxFeedRecords);
    if (!in.ok() || first != logEnds_.size()) return s_.lost("the host sent a part of the match out of place");
    for (std::uint64_t i = 0; i < n; ++i) {
        const std::string entry = read_record(in);
        if (!in.ok() || !append(entry)) return s_.lost("the host sent a part of the match that cannot be kept");
    }
    BitWriter out;
    out.u8(static_cast<std::uint8_t>(Msg::Match));
    out.u8(static_cast<std::uint8_t>(Sub::FeedAck));
    out.varuint(logEnds_.size());
    send_to(0, out, Delivery::ReliableOrdered);
}

void NetMatch::watch(int count) {
    if (over_) {
        if (!fromFile_ && s_.now() >= endUs_) s_.lost("the match stopped here: " + desync_);
        return;
    }
    drop_outside_change();
    const std::uint64_t logged = logEnds_.size();
    const std::uint64_t behind = logged - std::min(logged, step_);
    // A live match is caught up with, in silence; a recording is played as it was.
    int wanted = count;
    const bool behindLive = !fromFile_ && behind > static_cast<std::uint64_t>(std::max(0, count)) + kWatchSlack;
    if (behindLive) wanted = static_cast<int>(std::min<std::uint64_t>(behind - kWatchSlack, kMaxCatchUpSteps));
    if (behindLive) {
        I_.audio.set_replaying(true);
        I_.self->speech().set_replaying(true);
    }
    for (int i = 0; i < wanted && !over_ && !s_.leaving; ++i) {
        while (decoded_ <= step_ && decoded_ < logged) {
            if (decode_record()) continue;
            desynced(decoded_, "the inputs of step " + std::to_string(decoded_) + " cannot be read");
            break;
        }
        if (holdStep_ != 0 && step_ >= holdStep_) {
            if (confirmed() < holdStep_) break;
            change_scene();
        }
        if (over_ || !can_advance()) break;
        const std::uint64_t ran = step_;
        run_step(false);
        const auto theirs = fedHashes_.find(ran);
        if (theirs == fedHashes_.end()) continue;
        const Checkpoint* mine = checkpoint_at(ran);
        if (mine && mine->hash != theirs->second)
            desynced(ran, "the state before step " + std::to_string(ran) + " is " + hex(mine->hash) + " here and was " +
                              hex(theirs->second) + " in the match");
        fedHashes_.erase(theirs);
    }
    if (behindLive) {
        I_.self->speech().set_replaying(false);
        I_.audio.set_replaying(false);
        I_.input.stop_all_rumble();
    }
    trim();
}

// ---------------------------------------------------------------------------------------------------------------------
// The replay file.
// ---------------------------------------------------------------------------------------------------------------------

Result<Json> NetMatch::replay() const {
    if (phase_ != Phase::Running)
        return Error{"the match has not started, so there is nothing to save", "Save it once game.on('netStart') ran."};
    Json match = Json::object({{"format", 1},
                               {"engine", engine_version()},
                               {"data", hex(dataHash_)},
                               {"scene", scene_},
                               {"seed", std::to_string(options_.seed)},
                               {"slotBase", slotBase_},
                               {"mode", options_.mode == SessionMode::Rollback ? "rollback" : "lockstep"},
                               {"players", options_.players},
                               {"inputDelay", options_.inputDelay},
                               {"fixedDt", I_.fixedDt},
                               {"actions", actions_},
                               {"steps", static_cast<std::uint64_t>(logEnds_.size())},
                               {"records", base64_encode(log_.data(), log_.size())}});
    if (logFull_) match["truncated"] = true;
    return Json::object({{"frames", Json::object()}, {"match", std::move(match)}});
}

Result<void> NetMatch::load(const Json& match) {
    const auto bad = [](const std::string& what) {
        return Error{"the replay's match " + what, "Save the match again with net.replay_save."};
    };
    const auto text = [&](const char* key) {
        const auto it = match.find(key);
        return it != match.end() && it->is_string() ? it->get<std::string>() : std::string();
    };
    const auto whole = [&](const char* key, std::int64_t low, std::int64_t high) {
        const auto it = match.find(key);
        if (it == match.end() || !it->is_number_integer()) return std::int64_t{-1};
        const std::int64_t v = it->get<std::int64_t>();
        return v >= low && v <= high ? v : std::int64_t{-1};
    };
    if (!match.is_object() || whole("format", 1, 1) != 1) return bad("is not one this engine reads (/match/format)");
    if (text("engine") != engine_version())
        return Error{"the match was recorded with engine " + text("engine") + " and this one is " + engine_version(),
                     "A match is only its players' inputs: play it with the engine that recorded it."};
    if (text("data") != hex(dataHash_))
        return Error{"the project's scripts or data changed since the match was recorded",
                     "A match is only its players' inputs: play it with the build of the game that recorded it."};
    const auto dt = match.find("fixedDt");
    if (dt == match.end() || !dt->is_number() || std::abs(dt->get<double>() - I_.fixedDt) > 1e-9)
        return bad("has another fixed step than the project (/match/fixedDt)");
    const auto actions = match.find("actions");
    if (actions == match.end() || *actions != Json(actions_))
        return bad("has other input actions than the project (/match/actions)");
    const std::string scene = text("scene");
    if (scene.empty() || !net_path_problem(scene).empty()) return bad("names no scene of the project (/match/scene)");
    const std::string seed = text("seed");
    std::uint64_t value = 0;
    const auto parsed = std::from_chars(seed.data(), seed.data() + seed.size(), value);
    if (parsed.ec != std::errc{} || parsed.ptr != seed.data() + seed.size())
        return bad("has a seed that is not a number (/match/seed)");
    const std::int64_t slotBase = whole("slotBase", kSyncSlotBase, 2 * kSyncSlotBase - 1);
    if (slotBase < 0) return bad("has no handles to start from (/match/slotBase)");
    const std::string mode = text("mode");
    if (mode != "rollback" && mode != "lockstep") return bad("has no mode (/match/mode)");
    const std::int64_t players = whole("players", 2, kMaxPlayers);
    const std::int64_t delay = whole("inputDelay", 0, kMaxInputDelay);
    if (players < 0 || delay < 0) return bad("has no players or delay (/match/players, /match/inputDelay)");
    const auto records = match.find("records");
    if (records == match.end() || !records->is_string() ||
        records->get_ref<const std::string&>().size() > kMaxMatchLogBytes / 3 * 4 + 8)
        return bad("has no inputs, or more than a match keeps (/match/records)");
    const std::vector<unsigned char> bytes = base64_decode(records->get_ref<const std::string&>());
    BitReader in(std::span<const std::uint8_t>(bytes.data(), bytes.size()));
    while (in.remaining_bits() > 0) {
        const std::string entry = read_record(in);
        if (!in.ok() || !append(entry)) return bad("has inputs that cannot be read (/match/records)");
    }
    if (whole("steps", 0, static_cast<std::int64_t>(kMaxMatchLogBytes)) != static_cast<std::int64_t>(logEnds_.size()))
        return bad("has " + std::to_string(logEnds_.size()) + " steps of inputs, not what it says (/match/steps)");
    options_.mode = mode == "rollback" ? SessionMode::Rollback : SessionMode::Lockstep;
    options_.seed = value;
    slotBase_ = static_cast<std::uint32_t>(slotBase);
    options_.players = static_cast<int>(players);
    options_.inputDelay = delay_ = static_cast<int>(delay);
    options_.stopOnDesync = true;
    me_ = options_.players;
    for (int p = 0; p < options_.players; ++p) tracks_[static_cast<std::size_t>(p)].playing = true;
    noSnapshots_ = true;
    fromFile_ = true;
    I_.currentScene = scene;
    I_.sceneFromJson = false;
    phase_ = Phase::Starting;
    return {};
}

}  // namespace fa::net
