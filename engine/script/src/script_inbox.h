// What reaches the scripts from outside the simulation, in one record per fixed step, so that a game taken back to an
// earlier step (fa/script/snapshot.h) is handed the same things at the same steps:
//   deliveries: what arrives on its own (answers and events of the platform, background load progress, WebSocket events,
//     finished storage writes, the multiplayer session's events and calls, the share of work of a generation), stamped
//     with the fixed steps done when it arrived;
//   calls: what a script asked the outside and was told at once (platform requests, storage, WebSocket sends...). A replay
//     that asks the same at the same step is answered from the record, and nothing is done a second time.
// Kept outside the script heap, never rewound, bounded in bytes and entries. It records from the first capture on: a
// game that never takes one pays nothing. Plain C++, no JavaScript.
#pragma once

#include <cstddef>
#include <cstdint>
#include <deque>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/platform/websocket.h"

namespace fa {

enum class InboxKind : std::uint8_t { Platform, Preload, WebSocket, StorageDone, Generate, Net };

struct InboxDelivery {
    InboxKind kind = InboxKind::Platform;
    Json data;  // Platform {answers, events}, Preload, StorageDone and Net the list, Generate the time budget in ms
    std::vector<std::pair<int, WebSocketEvent>> socket;  // WebSocket: (connection id, event)
};

// The id a request is answered under, one space per kind of delivery.
constexpr std::uint64_t inbox_request(InboxKind kind, std::uint64_t id) {
    return ((static_cast<std::uint64_t>(kind) + 1) << 56) | id;
}

class ScriptInbox {
public:
    static constexpr std::size_t kMaxBytes = 32u << 20;
    static constexpr std::size_t kMaxEntries = 65536;  // of each sort

    // A point of the record: what a capture keeps and a restore goes back to.
    struct Mark {
        std::uint64_t step = 0;      // fixed steps done
        std::uint64_t ordinal = 0;   // calls made since the last of them
        std::uint64_t delivery = 0;  // the next delivery to hand over
    };

    bool active() const { return active_; }
    void activate() { active_ = true; }
    void clear();  // forgets everything and stops recording

    // A fixed step starts. When it is the first step past everything that had happened before a restore, the replay is
    // over: returns the requests the discarded future made that the replay did not make again.
    std::vector<std::uint64_t> begin_step();
    std::uint64_t step() const { return step_; }
    bool replaying() const { return replaying_; }

    void push(InboxDelivery delivery);  // arrived now
    bool take_due(InboxDelivery& out);  // the next one whose step has come, in the order of arrival

    // The answer this call had at this step, when a replay makes it again. nullptr: perform it, then record_call().
    const std::string* replayed_call(std::uint64_t key);
    void record_call(std::uint64_t key, std::string result, std::uint64_t request = 0);
    // What a call that is performed every time answered (the voice a sound took, which voices had ended): observe() it
    // when the step runs, observed() gives it back to the same call of a step played again. Kept apart from the calls
    // above: the oldest are dropped without making any capture unrestorable (the new answer then stands).
    void observe(std::uint64_t key, std::string result);
    const std::string* observed(std::uint64_t key);
    static constexpr std::size_t kMaxObserved = 65536;
    static constexpr std::size_t kMaxObservedBytes = 4u << 20;
    // Made after the restored point and not made again (yet): what answers it belongs to a future that was discarded.
    bool abandoned_request(std::uint64_t request) const;

    Mark mark() const { return {step_, ordinal_, cursor_}; }
    bool can_rewind(const Mark& mark) const;  // false once part of what follows `mark` was dropped
    void rewind(const Mark& mark);
    void forget_before(const Mark& mark);  // nothing older than `mark` will be restored

    std::size_t bytes() const { return bytes_; }
    void set_limits(std::size_t bytes, std::size_t entries);  // tests

private:
    struct Delivery {
        std::uint64_t step = 0;
        std::size_t cost = 0;
        InboxDelivery what;
    };
    struct Call {
        std::uint64_t step = 0, ordinal = 0, key = 0, request = 0;
        std::uint32_t used = 0;  // the replay pass that made it last
        std::string result;
    };
    struct Observation {
        std::uint64_t step = 0, ordinal = 0, key = 0;
        std::string result;
    };
    bool before_mark(const Call& c) const {
        return c.step < mark_.step || (c.step == mark_.step && c.ordinal < mark_.ordinal);
    }
    void enforce_limits();
    void drop_delivery();
    void drop_call();

    bool active_ = false;
    bool replaying_ = false;
    std::uint64_t step_ = 0, present_ = 0, ordinal_ = 0;
    std::uint32_t pass_ = 0;  // one more at each restore
    Mark mark_;               // of the last restore

    std::deque<Delivery> deliveries_;
    std::uint64_t firstDelivery_ = 0, cursor_ = 0;  // sequence numbers
    std::deque<Call> calls_;
    std::uint64_t firstCall_ = 0;
    std::unordered_map<std::uint64_t, std::deque<std::uint64_t>> byKey_;
    std::unordered_map<std::uint64_t, std::uint64_t> byRequest_;
    std::deque<Observation> observations_;  // in the order of (step, ordinal)
    std::size_t observedBytes_ = 0;

    std::size_t bytes_ = 0, maxBytes_ = kMaxBytes, maxEntries_ = kMaxEntries;
    std::uint64_t lostDelivery_ = 0;  // deliveries before this one are gone
    bool lostCalls_ = false;
    std::uint64_t lostStep_ = 0, lostOrdinal_ = 0;  // the latest call that is gone
};

}  // namespace fa
