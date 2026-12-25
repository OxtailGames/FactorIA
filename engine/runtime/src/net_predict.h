// Peers' input in the game's loop, and client prediction: what happens per step on both ends
// (docs/design/NETWORK_PREDICTION.md). Private to fa_runtime.
#pragma once

#include <array>
#include <map>
#include <set>
#include <string>

#include "net_internal.h"

namespace fa::net {

// Server.
bool server_input(Replication::State& s, Peer& peer, BitReader& in);  // Msg::Input; false: hostile
void server_input_step(Replication::State& s);                        // before each fixed step
void server_input_ack(Replication::State& s, Peer& peer);             // after what a send tick sends
void server_spawn_keys(Replication::State& s, Peer& peer);            // before the structure of a send tick
void server_spawned(Replication::State& s, Entity e, Entity by);      // a behaviour of `by` made `e`

// The nearest of `e` and its parents that has Networked; null when none.
const Networked* networked_of(const World& world, Entity e);

// The client's end of one session.
class ClientPrediction {
public:
    static constexpr double kReplaySeconds = 0.5;  // older than this the server's state is taken as it is
    static constexpr float kSnapMetres = 2.0f;     // a drawn entity moved farther than this by a correction jumps
    static constexpr double kFadeSeconds = 0.1;    // the drawn error halves in about 70 ms
    static constexpr double kBudgetMs = 100.0;     // a safety net: a slower correction stops them for half a second

    explicit ClientPrediction(Replication::State& s);

    void frame_starts(double dt, int steps);  // between frames: the pending correction, then the history's note
    void scene_loaded();
    void frame_input();                               // from receive(): the frame's input is there
    void packet(std::span<const std::uint8_t> data);  // a message of the server's handled in this frame
    void replay_packets();                            // from receive() of a frame played again
    bool replaying() const { return history_.replaying(); }
    int adjust_steps(int steps);
    void before_step();
    void after_step();
    void drawn(double dt);  // the visual offset of what was corrected

    bool on_input_ack(BitReader& in);
    bool on_spawn_keys(BitReader& in);
    void spawned(Entity e, Entity by);
    // The entity made here that is the server's `netId`, or null. `gone`: it was made here and has been destroyed.
    Entity adopt(std::uint32_t netId, bool& gone);
    bool predicts(Entity e) const;  // its behaviours are predicted on this machine

    Json info() const;

private:
    struct State1 {  // of one predicted entity at one step, encoded as the server's InputAck does
        std::uint32_t netId = 0;
        std::uint32_t layout = 0;
        BitWriter body;
        std::uint8_t dimensions = 0;  // of the velocity: 0, 2 or 3
        std::array<float, 6> velocity{};
    };
    struct Record {
        std::uint64_t seq = 0;
        std::size_t count = 0;
        std::vector<State1> entities;
    };
    struct Truth {  // what the server said of one entity
        std::uint32_t netId = 0;
        std::uint32_t layout = 0;
        std::vector<std::uint8_t> present;  // per field
        std::vector<NetValue> values;
        std::uint8_t dimensions = 0;
        std::array<float, 6> velocity{};
    };
    struct TruthRecord {
        std::uint64_t seq = 0;
        std::vector<Truth> entities;
    };
    struct FrameState;

    FrameState& frame_state(HistoryFrame& f);
    void correct(std::uint64_t seq);
    std::string blocked() const;             // why nothing can be predicted in this game as it is; "" = it can
    void fall_back(const std::string& why);  // everything follows the server, and the log says so once
    void forget();                           // the history, and what its mirrors kept
    void count_mirrored();                   // ClientState::mirrorBytes, before a mirror is taken
    void write_truth(const TruthRecord& truth);
    // The server's state of step `seq` when the game cannot go back there: what was predicted since is kept.
    void carry_forward(const TruthRecord& truth, std::uint64_t seq);
    // What is not as the server says: "Component.field" of the first one, "its velocity", or empty.
    std::string differs(const Truth& truth, const State1& mine);
    void say_restless(std::uint32_t netId);
    bool read_state_of(Entity e, const Remote& r, State1& out);
    Vec3 drawn_position(Entity e) const;
    float snap_distance(Entity e) const;  // kSnapMetres in the units of `e`
    std::uint64_t max_replay() const;

    Replication::State& s_;
    FrameHistory history_;
    std::array<Record, kInputSlots> mine_;
    std::array<TruthRecord, kInputSlots> truth_;
    std::uint64_t pending_ = 0;   // the step to correct at the next frame
    std::string cause_;           // what differed the last time
    std::set<std::string> said_;  // the causes already warned about; not in the ClientState, which a replay restores
    std::string reason_;          // of the last fall back
    bool refused_ = false;        // the history could not be begun last frame
    bool starved_ = false;        // the history's cap does not reach the server's answers
    std::uint32_t mark_ = 0;      // of count_mirrored
    int unreached_ = 0;           // corrections in a row that the capped history did not reach
    std::map<std::uint64_t, Vec3> offsets_;  // by Entity::bits(): drawn - simulated, fading
    std::deque<std::uint64_t> recent_;       // the steps of the corrections of the last second
    std::uint64_t corrections_ = 0, snaps_ = 0, replayed_ = 0, backoffUntil_ = 0;
    double lastMs_ = 0;
    int margin_ = 0;
};

}  // namespace fa::net
