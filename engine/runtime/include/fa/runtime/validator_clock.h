// The validator's time as a clock source (`game.today({ source: "validator" })`, docs/platform/PLATFORM_VALIDATOR.md "Signed time"): asks
// the developer's validator for a signed UTC time (POST /v1/time, the answer checked like every validator answer), then advances it with
// the device's monotonic clock, so the answer is a time the player cannot move with the device's clock. It asks again every
// kValidatorTimeRefreshMs to follow the validator's clock (a monotonic clock drifts by up to 0.05 %: 1.8 s an hour).
//
// What a read says (ValidatorTimeReading, fa/script/script.h):
//   Pending      no answer yet: the first request is made by the first read, and is in flight.
//   Unavailable  the first request failed (the validator is not configured, down, or answered something that is not this game's
//                validator): the message says what and how to fix it. The next request is made kValidatorTimeRetryMs later.
//   Ok           utcMs = the signed time + the monotonic time since the answer arrived. A later failed refresh keeps the last signed
//                time running (it stays Ok); the next try is kValidatorTimeRetryMs later.
//
// Threads: read() from the game thread only; the answer of a request arrives on any thread and is applied under a lock.
// The request never blocks a frame. The state is shared with the request, so the source may be destroyed while one is in flight.
#pragma once

#include <cstdint>
#include <functional>
#include <memory>
#include <mutex>

#include "fa/runtime/validator_client.h"
#include "fa/script/script.h"

namespace fa {

inline constexpr std::int64_t kValidatorTimeRefreshMs = 60LL * 60 * 1000;  // an hour
inline constexpr std::int64_t kValidatorTimeRetryMs = 30LL * 1000;         // after a failed request

class ValidatorTimeSource {
public:
    // `monotonicMs` is the clock the signed time advances with (default: the device's boot clock, fa/platform/boot_clock.h).
    explicit ValidatorTimeSource(std::shared_ptr<ValidatorClient> client,
                                 std::function<std::int64_t()> monotonicMs = {});
    // The state now; starts a request when none is in flight and one is due. `refreshMs` and `retryMs` replace the constants (tests).
    ValidatorTimeReading read();
    void set_intervals(std::int64_t refreshMs, std::int64_t retryMs);

private:
    struct State;
    std::shared_ptr<ValidatorClient> client_;
    std::function<std::int64_t()> monotonic_;
    std::shared_ptr<State> state_;
};

}  // namespace fa
