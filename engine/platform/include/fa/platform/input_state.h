// What a game can read of the devices in one fixed step, as data: network play sends it to the server, which answers
// input.* of the player's entities from it (docs/design/NETWORK_PREDICTION.md). Input::read_state takes one,
// Input::write_state turns an Input into those devices.
#pragma once

#include <bitset>
#include <cstdint>
#include <vector>

#include "fa/platform/input.h"

namespace fa {

struct InputState {
    static constexpr std::size_t kMaxActions = 512;
    static constexpr std::size_t kMaxFingers = 10;
    static constexpr float kUnits = 8.0f;  // the pointer travels in 1/8 of a design unit
    static constexpr std::int32_t kMaxPointer = 1 << 24;

    struct Action {
        std::uint8_t value = 0;  // 0..255 for 0..1
        bool pressed = false, released = false;
        bool operator==(const Action&) const = default;
    };
    struct Finger {
        std::uint32_t id = 0;
        std::int32_t x = 0, y = 0;  // 1 / kUnits of a design unit
        bool pressed = false;
        bool operator==(const Finger&) const = default;
    };
    using Keys = std::bitset<static_cast<std::size_t>(Key::Count)>;

    std::vector<Action> actions;  // one per action name, in the order of the names given to read_state
    Keys keys, keysPressed, keysReleased;
    std::uint8_t mouse = 0, mousePressed = 0, mouseReleased = 0;  // one bit per MouseButton
    std::int32_t x = 0, y = 0, dx = 0, dy = 0, wheel = 0;         // 1 / kUnits
    std::vector<Finger> fingers;

    // The same devices a step later: held stays held, what happened once does not happen again.
    void clear_edges();
    bool operator==(const InputState&) const = default;
};

}  // namespace fa
