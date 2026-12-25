// A match that runs on every machine (rollback and lockstep, docs/design/NETWORK_MATCH.md): every machine runs the whole
// game and only inputs and the game's commands travel, through the host. Private to fa_runtime.
#pragma once

#include <array>
#include <cstdint>
#include <deque>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <vector>

#include "fa/platform/input_state.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/runtime/snapshot.h"
#include "fa/scene/state_hash.h"
#include "net_internal.h"

namespace fa::net {

inline constexpr std::uint64_t kMatchHashEvery = 30;  // steps between two comparisons of the state
inline constexpr std::size_t kMatchFramesPerBlock = 64;
inline constexpr std::size_t kMatchPacketBytes = 1000;  // past this a player's block stops (one frame at least)
inline constexpr std::uint64_t kMaxMatchAhead = 600;    // frames a sender may be ahead of this machine's step
inline constexpr std::uint64_t kMaxMatchBehind = 1200;  // a machine this far behind is dropped
inline constexpr std::size_t kMaxQueuedCommands = 64;
inline constexpr std::size_t kMaxDesyncEntities = 4096;
inline constexpr std::size_t kMaxDesyncDump = 32 * 1024;
inline constexpr std::size_t kMatchCheckpoints = 3;  // kept, so a difference can be named
// The inputs since the start are kept for spectators and replays: hours of them.
inline constexpr std::size_t kMaxMatchLogBytes = 32u << 20;
inline constexpr std::size_t kMaxMatchRecordBytes = 48u * 1024;  // of one step
inline constexpr std::size_t kMatchFeedBytes = 8u * 1024;        // of a message to a spectator
inline constexpr std::size_t kMatchFeedWindow = 64u * 1024;      // sent and not acknowledged yet
inline constexpr std::size_t kMaxFeedRecords = 8192;             // of one message
inline constexpr int kMaxCatchUpSteps = 30;                      // a spectator that is behind runs these in a frame
inline constexpr std::uint64_t kWatchSlack = 6;                  // steps it keeps in hand against jitter

struct MatchCommand {
    std::string name;
    std::string args;  // JSON text
    bool operator==(const MatchCommand&) const = default;
};

struct MatchFrame {
    InputState input;
    std::vector<MatchCommand> commands;
    bool operator==(const MatchFrame&) const = default;
};

// What the project's scripts and data say to the simulation, as one number: two machines that differ here would not
// play the same game. factoria.json without what is of one machine or of a build.
std::uint64_t project_data_hash();

// How two dumps of the same entity (or, for an empty id, of what is not an entity's) differ: the first component and
// field, with what each side holds. Starts with ": ".
std::string describe_difference(const std::string& id, const Json& mine, const Json& theirs,
                                const std::string& mineName, const std::string& theirName);

// The entity handles of a match start at a generation of its own, in [this, twice this): above the handles a machine gave
// before it, and below 2^21, where a handle as a script holds it (generation * 2^32 + index in a number) stays exact. Each
// match a process hosts starts higher than the one before; the sync test uses this one, for both of its runs to give the
// same.
inline constexpr std::uint32_t kSyncSlotBase = 1u << 19;
inline bool valid_slot_base(std::uint64_t base) { return base >= kSyncSlotBase && base < 2 * kSyncSlotBase; }

// What a machine has to take the place of a host that left (NetMatch::handover), for host migration to be written on.
struct MatchHandover {
    MatchOptions options;       // as the match is played: the seed is in them
    std::uint64_t settled = 0;  // steps whose inputs are kept: the new host starts from the lowest of everybody's
    std::vector<int> players;   // who is still in
    std::size_t logBytes = 0;   // of those steps, from the start: what a spectator or a late player is sent
    bool complete = false;      // the log reaches back to the start and was not cut at its size limit
};

class NetMatch {
public:
    // `watching`: this machine is no player of it, a spectator or a recording that is played.
    NetMatch(Replication::State& s, const MatchOptions& options, bool watching = false);
    ~NetMatch();
    NetMatch(const NetMatch&) = delete;
    NetMatch& operator=(const NetMatch&) = delete;

    const MatchOptions& options() const { return options_; }
    std::uint64_t data_hash() const { return dataHash_; }
    std::uint32_t local_peer() const { return static_cast<std::uint32_t>(me_); }  // this machine's player number
    std::vector<std::uint32_t> others() const;  // the players besides the host that are in, at the step being run

    // ---- the engine's loop ----
    bool steps(int steps);  // false: the frame runs its own steps (no match yet)
    bool running() const { return phase_ == Phase::Running; }
    bool owns_scene() const { return phase_ != Phase::Waiting; }  // its loads are not the replication's
    bool replaying() const { return replaying_; }
    bool in_step() const { return inStep_; }
    bool holds_scene_change() const { return phase_ == Phase::Running && !applying_; }
    void before_step();   // what happens at this step besides input: commands, a player that left
    void scene_loaded();  // of the match's own loads

    // ---- the session ----
    void message(std::uint32_t peer, BitReader& in);  // of the host from a client, of a client from the host
    void player_left(std::uint32_t peer);             // host: its connection closed
    // A connection that was lost and not closed: whether the other end can take the match up where it left it. The host
    // for a player of a running match, a client for itself. The match waits for it as for one that lags.
    bool can_return(std::uint32_t peer) const;
    bool can_reconnect() const { return phase_ == Phase::Running && !watching_ && !over_; }
    void player_back(std::uint32_t peer);  // host: it did, and is told what it missed
    // Nothing migrates a match yet: the session ends when the host leaves. This is what a new host would need.
    MatchHandover handover() const;
    Result<void> command(std::string_view name, const Json& args);
    Json info() const;

    // ---- spectators and replays (net_match_feed.cpp) ----
    bool watching() const { return watching_; }
    bool from_file() const { return fromFile_; }
    Result<Json> replay() const;           // the match so far, as an input replay
    Result<void> load(const Json& match);  // the "match" of one, to be played
    const std::string& start_scene() const { return scene_; }
    std::uint64_t start_roster() const { return roster_; }
    bool log_full() const { return logFull_; }

private:
    friend struct MatchTestAccess;
    friend class SyncDriver;  // net.sync_test (net_sync_test.cpp)
    enum class Phase { Waiting, Starting, Running };
    enum class Sub : std::uint8_t {
        Start = 1,
        Inputs,
        Drop,
        Hash,
        DesyncAsk,
        DesyncDump,
        DesyncResult,
        Watch,
        Feed,
        FeedAck
    };

    struct Track {
        std::deque<MatchFrame> frames;  // frames[i] is the one of step base + i
        std::uint64_t base = 0;
        std::uint64_t have() const { return base + frames.size(); }
        const MatchFrame* at(std::uint64_t step) const {
            return step >= base && step < have() ? &frames[static_cast<std::size_t>(step - base)] : nullptr;
        }
        bool playing = false;
        std::uint64_t dropStep = ~std::uint64_t{0};  // from here on: neutral, and not waited for
        std::uint32_t peer = 0;                      // host: who it is
        std::uint64_t advancedUs = 0;                // when a frame of its last arrived
        std::uint64_t laggingToldUs = 0;
    };

    // The other end of a connection: on the host one per client, on a client the host.
    struct Remote {
        int player = 0;
        std::array<std::uint64_t, kMaxPlayers> acked{};  // frames of each player it has
        double rttMs = -1.0;
        double otherRttMs = 0.0;  // client: the slowest other client's trip to the host
        std::uint32_t theirSentMs = 0;
        std::uint64_t heardUs = 0;
        std::uint64_t step = 0;  // the step it was at
    };

    struct Shot {
        std::uint64_t step = 0;  // taken before this step ran
        std::unique_ptr<EngineSnapshot> snapshot;
    };

    struct Checkpoint {
        std::uint64_t step = 0;
        std::uint64_t hash = 0;
        std::vector<EntityHash> entities;
        bool sent = false;
    };

    // Host: a spectator and the steps of the log it was sent and has.
    struct Spectator {
        std::uint64_t sent = 0;
        std::uint64_t acked = 0;
        std::uint64_t delaySteps = 0;
    };

    // net_match_feed.cpp
    void record(std::uint64_t sure);  // the steps below it go into the log
    bool append(const std::string& record);
    std::size_t log_start(std::uint64_t step) const {
        return step == 0 ? 0 : logEnds_[static_cast<std::size_t>(step - 1)];
    }
    bool decode_record();  // the next step of the log, into the tracks
    void send_feed();
    void watch_message(BitReader& in);
    void feed_message(BitReader& in);
    void watch(int steps);

    // net_match.cpp
    void host_wait();
    void start_message(BitReader& in);
    std::string begin();  // why the match cannot start, "" once its scene is loaded
    void frame(int steps);
    bool roll_back();
    bool can_advance() const;
    std::uint64_t confirmed() const;  // steps below it have every input
    int time_sync(int steps);
    void adapt_delay();
    void sample();
    void run_step(bool replay);
    bool capture_due() const;
    void capture();
    void trim();
    MatchFrame used_frame(int player, std::uint64_t step) const;
    void watch_players();
    bool not_taking(int player) const;
    void drop_player(int player, std::uint64_t from);
    void disconnect_player(std::uint32_t peer, const char* why);
    void send();
    void drop_outside_change();
    void change_scene();
    void send_inputs(std::uint32_t peer, Remote& remote);
    void receive_inputs(std::uint32_t peer, Remote& remote, BitReader& in);
    void send_to(std::uint32_t peer, const BitWriter& message, Delivery delivery);
    bool host() const { return s_.role == SessionRole::Server; }
    Remote* remote_of(std::uint32_t peer);

    // net_desync.cpp
    void checkpoint(std::uint64_t step);
    void compare_hashes();
    void hash_message(std::uint32_t peer, BitReader& in);
    void desync_ask(BitReader& in);
    void desync_dump(std::uint32_t peer, BitReader& in);
    void desync_result(BitReader& in);
    void desynced(std::uint64_t step, const std::string& text);
    void send_result(std::uint64_t step, const std::string& text);
    Json dump_entity(std::uint64_t step, const std::string& id);  // null: the step's snapshot is gone
    Checkpoint* checkpoint_at(std::uint64_t step);

    Replication::State& s_;
    Engine::Impl& I_;
    MatchOptions options_;
    std::uint64_t dataHash_ = 0;
    Phase phase_ = Phase::Waiting;
    int me_ = 0;
    int delay_ = 0;           // steps between an input being taken and it being played
    std::uint64_t step_ = 0;  // the next step to run
    std::array<Track, kMaxPlayers> tracks_;
    std::map<std::uint32_t, Remote> remotes_;                            // host: by peer id; client: one, key 0
    std::map<std::uint64_t, std::array<MatchFrame, kMaxPlayers>> used_;  // by step, from the confirmed ones on
    const std::array<MatchFrame, kMaxPlayers>* current_ = nullptr;       // of the step being run
    std::uint64_t firstWrong_ = ~std::uint64_t{0};                       // a step run on a guess that was wrong
    std::deque<Shot> shots_;
    std::unique_ptr<EngineSnapshot> spare_;
    bool noSnapshots_ = false;       // the game cannot be taken back: it waits for every input, as lockstep does
    std::unique_ptr<Input> framed_;  // what the game reads; this machine's devices stay in the engine's
    std::vector<std::string> actions_;
    std::vector<MatchCommand> queued_;  // asked for, not yet in a frame
    std::uint64_t holdStep_ = 0;        // a scene change waits for every input below it
    bool applying_ = false;             // the match's own scene load
    bool replaying_ = false;
    bool inStep_ = false;
    int cooldown_ = 0;
    std::uint64_t delayChangedUs_ = 0;
    bool began_ = false;           // begin() changed the game: the destructor puts it back
    double scaleBefore_ = 1.0;     // time.scale as the game had it: a match's starts at 1
    std::map<int, Entity> grabs_;  // Engine::Impl::to_match_space
    std::uint64_t stalledSinceUs_ = 0;
    // Desyncs.
    std::deque<Checkpoint> checkpoints_;
    std::map<std::uint64_t, std::map<std::uint32_t, std::uint64_t>> theirHashes_;  // host: by step, by peer
    std::optional<std::uint64_t> askedStep_;                                       // host: a dump is on its way
    std::uint32_t askedPeer_ = 0;
    std::uint64_t askedUs_ = 0;
    std::string desync_;
    std::uint64_t desyncStep_ = 0;
    bool over_ = false;        // no more steps: the session ends at endUs_
    std::uint64_t endUs_ = 0;  // late enough for the last message to leave
    // What it costs (net.info).
    std::uint64_t rollbacks_ = 0, replayedSteps_ = 0, stalls_ = 0, skipped_ = 0, extra_ = 0;
    std::uint64_t longestRollback_ = 0;
    double restoreMs_ = 0, replayMs_ = 0, stepMs_ = 0, captureMs_ = 0;
    std::size_t sparseAbove_ = 1500;  // entities above which a snapshot is taken every fourth step (the tests lower it)
    bool warnedBudget_ = false;
    // The log: one record per step from step 0, each as BitWriter::str writes it.
    std::string log_;
    std::vector<std::uint32_t> logEnds_;
    bool logFull_ = false;
    std::array<InputState, kMaxPlayers> logPrevious_;  // what the next record is a difference from
    std::string scene_;                                // the match starts in it
    std::uint64_t roster_ = 0;
    std::map<std::uint32_t, Spectator> spectators_;  // host: by peer id
    bool watching_ = false;
    bool fromFile_ = false;
    StorageMode storage_ = StorageMode::Persistent;     // watching: what it was, given back with the match
    std::uint32_t slotBase_ = kSyncSlotBase;            // where the match's entity handles start
    std::uint64_t decoded_ = 0;                         // watching: steps of the log that are in the tracks
    std::map<std::uint64_t, std::uint64_t> fedHashes_;  // watching: the match's state before those steps
};

}  // namespace fa::net
