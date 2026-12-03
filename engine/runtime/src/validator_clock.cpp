#include "fa/runtime/validator_clock.h"

#include <algorithm>

#include "fa/platform/boot_clock.h"

namespace fa {

struct ValidatorTimeSource::State {
    std::mutex mutex;
    bool inFlight = false;
    bool asked = false;
    bool hasBase = false;
    std::int64_t baseUtcMs = 0;      // the signed time...
    std::int64_t baseMonotonic = 0;  // ...at this monotonic time
    std::int64_t lastAskMonotonic = 0;
    std::int64_t lastFailMonotonic = 0;
    bool failed = false;  // the last request failed
    std::string failure;  // what the last failure said, as a sentence that teaches
    std::int64_t refreshMs = kValidatorTimeRefreshMs;
    std::int64_t retryMs = kValidatorTimeRetryMs;
};

ValidatorTimeSource::ValidatorTimeSource(std::shared_ptr<ValidatorClient> client,
                                         std::function<std::int64_t()> monotonicMs)
    : client_(std::move(client)), monotonic_(std::move(monotonicMs)), state_(std::make_shared<State>()) {
    if (!monotonic_) monotonic_ = [] { return boot_clock_now().monotonicMs; };
}

void ValidatorTimeSource::set_intervals(std::int64_t refreshMs, std::int64_t retryMs) {
    std::lock_guard<std::mutex> lock(state_->mutex);
    state_->refreshMs = refreshMs;
    state_->retryMs = retryMs;
}

ValidatorTimeReading ValidatorTimeSource::read() {
    const std::int64_t now = monotonic_();
    bool start = false;
    ValidatorTimeReading out;
    {
        std::lock_guard<std::mutex> lock(state_->mutex);
        State& s = *state_;
        const bool due =
            !s.asked || (s.failed ? now - s.lastFailMonotonic >= s.retryMs : now - s.lastAskMonotonic >= s.refreshMs);
        if (!s.inFlight && due) {
            s.inFlight = true;
            s.asked = true;
            s.lastAskMonotonic = now;
            start = true;
        }
        if (s.hasBase) {
            out.state = ValidatorTimeReading::State::Ok;
            out.utcMs = s.baseUtcMs + std::max<std::int64_t>(0, now - s.baseMonotonic);
        } else if (s.failed) {
            out.state = ValidatorTimeReading::State::Unavailable;
            out.message = s.failure;
        }
    }
    if (start) {
        // `done` may run before post() returns, on any thread; it holds the state, not this object.
        std::shared_ptr<State> st = state_;
        std::function<std::int64_t()> mono = monotonic_;
        const std::int64_t sentAt = now;
        client_->post("/v1/time", Json::object(), "time", [st, mono, sentAt](ValidatorResult r) {
            const std::int64_t receivedAt = mono();
            std::lock_guard<std::mutex> lock(st->mutex);
            st->inFlight = false;
            std::int64_t utc = 0;
            if (r.ok) {
                auto it = r.payload.find("utcMs");
                if (it != r.payload.end() && it->is_number_integer()) utc = it->get<std::int64_t>();
                if (utc <= 0) {
                    r.ok = false;
                    r.message = "the validator's time answer has no utcMs";
                    r.hint = "Run the validator of this version of FactorIA (factoria platform.serve_validator).";
                }
            }
            if (r.ok) {
                // The server's clock was read somewhere between the request and the answer: the middle is the best guess.
                st->baseUtcMs = utc;
                st->baseMonotonic = sentAt + std::max<std::int64_t>(0, receivedAt - sentAt) / 2;
                st->hasBase = true;
                st->failed = false;
                st->failure.clear();
            } else {
                st->failed = true;
                st->lastFailMonotonic = receivedAt;
                st->failure = r.message + (r.hint.empty() ? "" : " " + r.hint);
            }
        });
    }
    return out;  // a request that finished inside post() shows from the next read
}

}  // namespace fa
