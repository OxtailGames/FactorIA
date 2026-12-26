// The input of a player on the wire and on both ends (docs/design/NETWORK_PREDICTION.md, "Input"). A frame is what the
// game reads of the devices in one fixed step, numbered by the client's fixed step. The client sends the ones the server
// has not acknowledged in every packet; the server hands one to each of its steps. Private to fa_runtime.
#pragma once

#include <array>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/platform/input_state.h"
#include "fa/scene/net_codec.h"

namespace fa::net {

inline constexpr std::size_t kInputSlots = 64;   // frames kept on both ends
inline constexpr std::size_t kInputFrames = 32;  // most in one message
inline constexpr std::uint64_t kMaxInputSeq = 1ull << 48;
inline constexpr int kAdjustCooldown = 16;  // acks (about half a second)
inline constexpr int kViewSteps = 8;        // InputSlot::view counts in eighths of a server tick
inline constexpr std::uint64_t kMaxView = 1ull << 52;

std::uint32_t input_actions_hash(const std::vector<std::string>& actions);

// `previous` null: a frame that stands alone. A frame equal to the previous one with its edges cleared takes one bit.
void encode_input(BitWriter& out, const InputState& state, const InputState* previous);
// False on anything an encoder does not write. `actions`: how many the receiver has; `out` is then complete.
bool decode_input(BitReader& in, InputState& out, const InputState* previous, std::size_t actions);

struct InputSlot {
    std::uint64_t seq = 0;  // 0: empty
    InputState state;
    // The server time the client was drawing the others at when it took it, in 1/kViewSteps ticks; 0 = unknown.
    std::uint64_t view = 0;
};

// The server's end: a small jitter buffer that hands one frame to each step.
struct PeerInput {
    PeerInput(const Input& base, const std::vector<std::string>& names);
    Input devices;  // framed: what the entities of this player read
    std::size_t actions = 0;
    std::uint32_t hash = 0;
    std::array<InputSlot, kInputSlots> slots;
    std::uint64_t next = 0;    // the frame the next step takes
    std::uint64_t newest = 0;  // the newest received
    bool started = false;
    std::uint64_t used = 0;  // the frame the latest step took (or repeated)
    InputState current;
    InputState missed;  // presses of frames that came too late for their step: the next one has them
    std::uint64_t underruns = 0, late = 0, skipped = 0;
    std::uint64_t view = 0;  // InputSlot::view of the frame in use

    void receive(std::uint64_t seq, const InputState& state, std::uint64_t drawnAt = 0);
    void step();
    // Lets everything go and forgets the numbering: for a player that changed scene or connected again.
    void release();
};

// The client's end.
struct ClientInput {
    ClientInput(const Input& base, const std::vector<std::string>& names);
    Input devices;  // framed: what predicted entities read here, the same numbers the server gets
    std::vector<std::string> names;
    std::uint32_t hash = 0;
    std::array<InputSlot, kInputSlots> slots;
    std::uint64_t newest = 0;  // the last frame taken
    std::uint64_t acked = 0;   // the last the server says it used
    // The clock: the least margin of a window of acks (frames waiting in the server's buffer), and when a step was last
    // added or left out.
    int minMargin = 1 << 20;
    int margins = 0;
    int adjust = 0;    // steps to add (> 0) or leave out (< 0), one per frame
    int cooldown = 0;  // acks to let pass after a change
    std::uint64_t added = 0, removed = 0;

    void margin(int value);
};

}  // namespace fa::net
