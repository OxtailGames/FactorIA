#include "fa/runtime/score_gate.h"

#include "fa/core/compress.h"
#include "fa/core/pubkey.h"

namespace fa {

std::string pack_score_recording(const Json& recording, std::size_t* jsonBytes, std::string* why) {
    const std::string text = recording.dump(-1, ' ', false, Json::error_handler_t::replace);
    if (jsonBytes) *jsonBytes = text.size();
    const std::string packed = zlib_compress(text);
    // base64url is 4 characters per 3 bytes; the body holds the other fields too (a few hundred bytes).
    const std::size_t encoded = (packed.size() + 2) / 3 * 4;
    if (encoded + 4096 > kScoreMaxBodyBytes) {
        if (why)
            *why = "the run's input recording is " + std::to_string(encoded / 1024) +
                   " KB packed; a request holds at most " + std::to_string(kScoreMaxBodyBytes / 1024) + " KB";
        return {};
    }
    return crypto::base64url_encode(
        crypto::ByteView(reinterpret_cast<const std::uint8_t*>(packed.data()), packed.size()));
}

void ScoreCaptureGate::submit(ScoreGateRequest request, std::function<void(ScoreGateVerdict)> done) {
    {
        std::lock_guard<std::mutex> lock(mutex_);
        seen_.push_back(std::move(request));
    }
    ScoreGateVerdict v;
    v.outcome = ScoreGateVerdict::Outcome::Accepted;
    v.verified = false;  // nobody checked it: this run IS the check
    done(std::move(v));
}

Json ScoreCaptureGate::list() const {
    std::lock_guard<std::mutex> lock(mutex_);
    Json out = Json::array();
    for (const ScoreGateRequest& r : seen_) {
        Json e = Json::object({{"boardId", r.boardId}, {"score", r.score}, {"proof", r.proof}, {"frame", r.frame}});
        if (!r.level.empty()) e["level"] = r.level;
        if (r.timeMs) e["timeMs"] = *r.timeMs;
        if (!r.playerId.empty()) e["playerId"] = r.playerId;
        out.push_back(std::move(e));
    }
    return out;
}

namespace {

class ValidatorScoreGate final : public ScoreGate {
public:
    ValidatorScoreGate(std::shared_ptr<ValidatorClient> client, ScoreEvidenceFn evidence)
        : client_(std::move(client)), evidence_(std::move(evidence)) {}

    void submit(ScoreGateRequest request, std::function<void(ScoreGateVerdict)> done) override {
        using Outcome = ScoreGateVerdict::Outcome;
        const auto finish = [&done](Outcome outcome, std::string code, std::string message) {
            ScoreGateVerdict v;
            v.outcome = outcome;
            v.code = std::move(code);
            v.message = std::move(message);
            done(std::move(v));
        };
        std::string why;
        if (!client_ || !client_->configured(&why)) {
            finish(Outcome::Pending, "not_configured", "the score validator is not set up: " + why);
            return;
        }
        ScoreEvidence ev = evidence_ ? evidence_(request) : ScoreEvidence{};
        if (!ev.ok) {
            // The run itself cannot be proved (too long, the recording was restarted): asking later changes nothing.
            finish(Outcome::Refused, "no_recording", ev.error.empty() ? "the run has no input recording" : ev.error);
            return;
        }
        Json fields = Json::object({{"store", request.store},
                                    {"boardId", request.boardId},
                                    {"storeBoardId", request.storeBoardId},
                                    {"score", request.score},
                                    {"proof", request.proof},
                                    {"order", request.order},
                                    {"period", request.period},
                                    {"periodKey", request.periodKey},
                                    {"frame", request.frame},
                                    {"build", Json::object({{"version", ev.version}})},
                                    {"seed", ev.seed}});
        if (!request.level.empty()) fields["level"] = request.level;
        if (request.timeMs) fields["timeMs"] = *request.timeMs;
        if (!request.playerId.empty()) fields["playerId"] = request.playerId;
        if (!request.ticket.empty()) {
            fields["ticket"] = request.ticket;
            if (!request.identity.empty()) fields["identity"] = request.identity;
        }
        if (request.proof == "replay") {
            std::size_t jsonBytes = 0;
            std::string tooBig;
            std::string data = pack_score_recording(ev.recording, &jsonBytes, &tooBig);
            if (data.empty()) {
                finish(Outcome::Refused, "recording_too_large", tooBig);
                return;
            }
            fields["recording"] = Json::object({{"encoding", "zlib+base64url"},
                                                {"frames", ev.frames},
                                                {"bytes", jsonBytes},
                                                {"data", std::move(data)}});
        }
        ValidatorClient::PostLimits limits;
        limits.maxBodyBytes = kScoreMaxBodyBytes;
        limits.timeoutMs = kScoreTimeoutMs;
        client_->post(
            "/v1/score", std::move(fields), "score",
            [done = std::move(done), request = std::move(request)](ValidatorResult r) {
                ScoreGateVerdict v;
                if (r.ok) {
                    const Json& p = r.payload;
                    // The accept must be for this very score: a valid answer to another one proves nothing.
                    if (p.value("boardId", std::string()) != request.boardId || !p.contains("score") ||
                        !p["score"].is_number_integer() || p["score"].get<long long>() != request.score ||
                        !p.value("accepted", false)) {
                        v.outcome = Outcome::Pending;
                        v.code = "bad_answer";
                        v.message = "the validator's answer is not an accept of " + std::to_string(request.score) +
                                    " on " + request.boardId;
                    } else {
                        v.outcome = Outcome::Accepted;
                        v.forwarded = p.value("forwarded", false);
                        v.verified = p.value("verified", false);  // an answer that does not say is not a verified one
                        v.info = p;
                    }
                } else if (r.failure == ValidatorFailure::Refused && !r.retryable) {
                    v.outcome = Outcome::Refused;
                    v.code = r.code;
                    v.message = r.message;
                } else {
                    v.outcome = Outcome::Pending;
                    v.code = r.code;
                    v.message = r.message;
                }
                done(std::move(v));
            },
            limits);
    }

private:
    std::shared_ptr<ValidatorClient> client_;
    ScoreEvidenceFn evidence_;
};

}  // namespace

std::shared_ptr<ScoreGate> make_validator_score_gate(std::shared_ptr<ValidatorClient> client,
                                                     ScoreEvidenceFn evidence) {
    return std::make_shared<ValidatorScoreGate>(std::move(client), std::move(evidence));
}

}  // namespace fa
