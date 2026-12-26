#include "net_input.h"

#include <algorithm>

namespace fa::net {

namespace {
constexpr std::size_t kKeyCount = InputState::Keys().size();
static_assert(kKeyCount <= 256, "a key travels in 8 bits");

std::int32_t read_pointer(BitReader& in, std::int32_t from) {
    const std::int64_t delta = in.varint();
    if (delta < -2 * static_cast<std::int64_t>(InputState::kMaxPointer) ||
        delta > 2 * static_cast<std::int64_t>(InputState::kMaxPointer)) {
        in.fail();
        return 0;
    }
    const std::int64_t v = from + delta;
    if (v < -InputState::kMaxPointer || v > InputState::kMaxPointer) in.fail();
    return static_cast<std::int32_t>(std::clamp<std::int64_t>(v, -InputState::kMaxPointer, InputState::kMaxPointer));
}
}  // namespace

std::uint32_t input_actions_hash(const std::vector<std::string>& actions) {
    std::uint32_t h = 2166136261u;
    for (const std::string& a : actions) {
        for (const char c : a) h = (h ^ static_cast<std::uint8_t>(c)) * 16777619u;
        h = (h ^ 0xffu) * 16777619u;
    }
    return h;
}

void encode_input(BitWriter& out, const InputState& state, const InputState* previous) {
    static const InputState kNothing;
    // What `state` is compared with: the step before, with what happened once no longer happening.
    InputState base = previous ? *previous : kNothing;
    base.clear_edges();
    base.actions.resize(state.actions.size());
    const bool same = previous && state == base;
    out.flag(same);
    if (same) return;
    const bool actions = state.actions != base.actions;
    out.flag(actions);
    if (actions)
        for (std::size_t i = 0; i < state.actions.size(); ++i) {
            const InputState::Action& a = state.actions[i];
            const bool differs = !(a == base.actions[i]);
            out.flag(differs);
            if (!differs) continue;
            out.flag(a.pressed);
            out.flag(a.released);
            out.flag(a.value == 0);
            if (a.value == 0) continue;
            out.flag(a.value == 255);
            if (a.value != 255) out.u8(a.value);
        }
    const InputState::Keys any = state.keys | state.keysPressed | state.keysReleased;
    const bool keys = state.keys != base.keys || state.keysPressed.any() || state.keysReleased.any();
    out.flag(keys);
    if (keys) {
        out.varuint(any.count());
        for (std::size_t k = 0; k < kKeyCount; ++k) {
            if (!any[k]) continue;
            out.u8(static_cast<std::uint8_t>(k));
            out.flag(state.keys[k]);
            out.flag(state.keysPressed[k]);
            out.flag(state.keysReleased[k]);
        }
    }
    const bool mouse = state.mouse != base.mouse || state.mousePressed || state.mouseReleased;
    out.flag(mouse);
    if (mouse) {
        out.u8(state.mouse);
        out.u8(state.mousePressed);
        out.u8(state.mouseReleased);
    }
    const bool pointer = state.x != base.x || state.y != base.y || state.dx || state.dy || state.wheel;
    out.flag(pointer);
    if (pointer) {
        out.varint(static_cast<std::int64_t>(state.x) - base.x);
        out.varint(static_cast<std::int64_t>(state.y) - base.y);
        out.varint(state.dx);
        out.varint(state.dy);
        out.varint(state.wheel);
    }
    const bool fingers = state.fingers != base.fingers;
    out.flag(fingers);
    if (fingers) {
        out.varuint(state.fingers.size());
        for (const InputState::Finger& f : state.fingers) {
            out.varuint(f.id);
            out.varint(f.x);
            out.varint(f.y);
            out.flag(f.pressed);
        }
    }
}

bool decode_input(BitReader& in, InputState& out, const InputState* previous, std::size_t actions) {
    if (actions > InputState::kMaxActions) return false;
    static const InputState kNothing;
    InputState base = previous ? *previous : kNothing;
    base.clear_edges();
    base.actions.resize(actions);
    out = base;
    if (in.flag()) return in.ok() && previous != nullptr;
    if (in.flag())
        for (std::size_t i = 0; i < actions && in.ok(); ++i) {
            if (!in.flag()) continue;
            InputState::Action& a = out.actions[i];
            a.pressed = in.flag();
            a.released = in.flag();
            if (in.flag())
                a.value = 0;
            else
                a.value = in.flag() ? std::uint8_t{255} : in.u8();
        }
    if (in.flag()) {
        out.keys.reset();
        const std::uint64_t n = in.count(kKeyCount);
        for (std::uint64_t i = 0; i < n && in.ok(); ++i) {
            const std::size_t k = in.u8();
            if (k >= kKeyCount) return false;
            out.keys[k] = in.flag();
            out.keysPressed[k] = in.flag();
            out.keysReleased[k] = in.flag();
        }
    }
    if (in.flag()) {
        out.mouse = in.u8();
        out.mousePressed = in.u8();
        out.mouseReleased = in.u8();
    }
    if (in.flag()) {
        out.x = read_pointer(in, base.x);
        out.y = read_pointer(in, base.y);
        out.dx = read_pointer(in, 0);
        out.dy = read_pointer(in, 0);
        out.wheel = read_pointer(in, 0);
    }
    if (in.flag()) {
        const std::uint64_t n = in.count(InputState::kMaxFingers);
        out.fingers.clear();
        for (std::uint64_t i = 0; i < n && in.ok(); ++i) {
            InputState::Finger f;
            f.id = static_cast<std::uint32_t>(in.count(0xffffffffu));
            f.x = read_pointer(in, 0);
            f.y = read_pointer(in, 0);
            f.pressed = in.flag();
            out.fingers.push_back(f);
        }
    }
    return in.ok();
}

PeerInput::PeerInput(const Input& base, const std::vector<std::string>& names)
    : devices(base), actions(std::min(names.size(), InputState::kMaxActions)), hash(input_actions_hash(names)) {
    devices.make_framed(names);
}

void PeerInput::receive(std::uint64_t seq, const InputState& state, std::uint64_t drawnAt) {
    if (seq == 0 || seq >= kMaxInputSeq) return;
    if (started && seq + 2 * kInputSlots < next) {  // the client numbers its steps anew
        started = false;
        newest = 0;
        for (InputSlot& s : slots) s.seq = 0;
    }
    InputSlot& slot = slots[seq % kInputSlots];
    if (slot.seq >= seq) return;  // already here, or older than what has its place
    if (started && seq < next) {
        // Too late for its step: what was pressed in it is not lost.
        ++late;
        missed.actions.resize(state.actions.size());
        for (std::size_t i = 0; i < state.actions.size(); ++i) {
            missed.actions[i].pressed = missed.actions[i].pressed || state.actions[i].pressed;
            missed.actions[i].released = missed.actions[i].released || state.actions[i].released;
        }
        missed.keysPressed |= state.keysPressed;
        missed.keysReleased |= state.keysReleased;
        missed.mousePressed |= state.mousePressed;
        missed.mouseReleased |= state.mouseReleased;
    }
    slot.seq = seq;
    slot.state = state;
    slot.view = drawnAt;
    newest = std::max(newest, seq);
}

void PeerInput::step() {
    if (newest == 0) return;
    if (!started) {
        started = true;
        next = newest > 1 ? newest - 1 : newest;  // one frame waits, against jitter
    }
    // However much a client sends, a step takes one frame: what piles up is left out, never run faster.
    if (newest > next + kInputFrames) {
        skipped += newest - 1 - next;
        next = newest - 1;
    }
    if (next > newest + kInputSlots) return release();  // it stopped sending: it starts again with what comes
    const InputSlot& slot = slots[next % kInputSlots];
    if (slot.seq == next) {
        current = slot.state;
        view = slot.view;
    } else {
        current.clear_edges();
        if (view) view += kViewSteps;  // the time it draws goes on
        ++underruns;
    }
    used = next++;
    current.actions.resize(actions);
    for (std::size_t i = 0; i < std::min(missed.actions.size(), actions); ++i) {
        current.actions[i].pressed = current.actions[i].pressed || missed.actions[i].pressed;
        current.actions[i].released = current.actions[i].released || missed.actions[i].released;
    }
    current.keysPressed |= missed.keysPressed;
    current.keysReleased |= missed.keysReleased;
    current.mousePressed |= missed.mousePressed;
    current.mouseReleased |= missed.mouseReleased;
    for (InputState::Action& a : missed.actions) a = {};
    missed.keysPressed.reset();
    missed.keysReleased.reset();
    missed.mousePressed = missed.mouseReleased = 0;
    devices.write_state(current);
}

void PeerInput::release() {
    current = InputState{};
    current.actions.resize(actions);
    missed = InputState{};
    devices.write_state(current);
    view = 0;
    used = 0;
    started = false;
    newest = 0;
    for (InputSlot& s : slots) s.seq = 0;
}

ClientInput::ClientInput(const Input& base, const std::vector<std::string>& actionNames)
    : devices(base), names(actionNames), hash(input_actions_hash(actionNames)) {
    devices.make_framed(names);
}

void ClientInput::margin(int value) {
    // What was just corrected shows up a round trip later: until then nothing more is changed.
    if (cooldown > 0) {
        --cooldown;
        return;
    }
    // Starving: the frames arrive after the step that wants them. Acted on at once; a buffer that stays long is
    // shortened after a whole window of acks says so.
    minMargin = std::min(minMargin, value);
    ++margins;
    if (value < 0 && adjust == 0 && margins >= 4) {
        adjust = std::min(8, 1 - value);
        cooldown = kAdjustCooldown;
        margins = 0;
        minMargin = 1 << 20;
    } else if (margins >= 30) {
        if (minMargin < 1)
            adjust = 1;
        else if (minMargin > 4)
            adjust = -std::min(8, minMargin - 3);  // as fast back as it went ahead
        if (adjust != 0) cooldown = kAdjustCooldown;
        margins = 0;
        minMargin = 1 << 20;
    }
}

}  // namespace fa::net
