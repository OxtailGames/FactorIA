// The game's side of "scores with a proof" (docs/platform/PLATFORM_VALIDATOR.md, "Scores"): the gate of PlatformServices that
// judges platform.leaderboards.submit(board, score, {proof}) calls, in the two shapes the engine has.
//
//   make_validator_score_gate   POSTs the score to the developer's validator (POST /v1/score) with the build's version, the run's
//                               seed and, for {proof: "replay"}, the run's input recording (zlib, then base64url), and turns the
//                               signed answer into a verdict.
//   ScoreCaptureGate            what a headless run (the validator's own child, `factoria run --headless`) uses instead: it
//                               answers every score "accepted, not verified" and keeps what was submitted, so the run's report can
//                               list it (report["scores"], docs/platform/PLATFORM_VALIDATOR.md, "Scores").
//
// The request body of /v1/score (on top of v, gameId and nonce, docs/platform/PLATFORM_VALIDATOR.md, "Scores"):
//   store, boardId, storeBoardId, score (whole number), proof ("replay" | "limits"), level?, timeMs?, order, period, periodKey,
//   playerId?, frame (the engine frame submit was called in), build {version}, seed,
//   recording?  {encoding: "zlib+base64url", frames, bytes (the JSON's length before zlib), data}  (replay only)
// and the answer is the signed payload {kind: "score", accepted: true, boardId, score, proof, verified, forwarded, store, best?...}
// or a signed error ({kind: "error", code, message, hint, retryable}).
#pragma once

#include <cstdint>
#include <functional>
#include <memory>
#include <mutex>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/runtime/validator_client.h"
#include "fa/services/platform.h"

namespace fa {

// The longest run a replay proof covers, in engine frames (30 minutes at 60 Hz). The engine stops recording a run past it and
// {proof: "replay"} then rejects "failed" at once ("play a shorter run, or use limits"); the validator refuses a longer one too.
inline constexpr std::size_t kScoreMaxFrames = 108000;
// The most a /v1/score request body may hold (the compressed recording is most of it). An idle or steady run compresses to a few
// hundred KB; a recording past this is refused by the client before sending.
inline constexpr std::size_t kScoreMaxBodyBytes = 4 * 1024 * 1024;
// How long the game waits for the answer of /v1/score (the validator plays the run again: its own wall limit is 30 s by default).
inline constexpr int kScoreTimeoutMs = 120000;
// What the recording's JSON may unpack to on the server (checked before allocating there).
inline constexpr std::size_t kScoreMaxRecordingBytes = 64u * 1024 * 1024;

// What the engine knows about the run that a score needs. Filled on the game thread, inside ScoreGate::submit.
struct ScoreEvidence {
    bool ok = false;
    std::string error;    // !ok: why (the verdict's message), e.g. the run was too long or the recording was restarted
    std::string version;  // the project's version: the build the validator runs again
    std::uint64_t seed = 1;  // the run's seed (`--seed`)
    Json recording;          // the input replay of the run so far (replay proofs only)
    std::size_t frames = 0;  // frames in `recording`
};
using ScoreEvidenceFn = std::function<ScoreEvidence(const ScoreGateRequest& request)>;

// The gate that asks the validator through `client`. `evidence` is called for every score, on the thread that calls submit().
std::shared_ptr<ScoreGate> make_validator_score_gate(std::shared_ptr<ValidatorClient> client, ScoreEvidenceFn evidence);

// The gate of a headless run: accepts everything (verified = false) and remembers it.
class ScoreCaptureGate final : public ScoreGate {
public:
    void submit(ScoreGateRequest request, std::function<void(ScoreGateVerdict)> done) override;
    // [{boardId, score, proof, level?, timeMs?, frame, playerId?}] in submit order.
    Json list() const;

private:
    mutable std::mutex mutex_;
    std::vector<ScoreGateRequest> seen_;
};

// The text a recording travels as: JSON, compact, then zlib, then base64url. Empty when `recording` does not fit
// kScoreMaxBodyBytes (`why` says so).
std::string pack_score_recording(const Json& recording, std::size_t* jsonBytes, std::string* why);

}  // namespace fa
