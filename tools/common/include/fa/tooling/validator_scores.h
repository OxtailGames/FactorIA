// POST /v1/score: scores with a proof (docs/platform/PLATFORM_VALIDATOR.md, "Scores"). The game's platform.leaderboards.submit with
// {proof: "replay"} sends the score, the board, the build's version, the run's seed and the run's input recording
// (fa/runtime/score_gate.h has the request); this service
//   1. finds the build in validator.json "scores"."builds" (version -> a folder with the exported project: ITS copy, never files
//      from the request) and reads the board's declaration from that copy's factoria.json (proof, limits),
//   2. refuses what the declared limits make impossible (a score above maxScore, a run shorter than minTimeMs) without any replay,
//   3. for a replay: unpacks the recording (bounded), runs `factoria run <build> --headless --frames N --input F --seed S --json` in
//      a child process of its own (wall-clock and CPU limits, a memory cap on Linux, at most `maxConcurrent` replays and Steam
//      forwards at a time: more is
//      "busy", retryable) and accepts only when the run's own report lists a submit of EXACTLY this board, score, level, time and
//      frame,
//   4. puts an accepted score on the store's board through the store's server-side API where there is one (Steam's
//      SetLeaderboardScore, with the publisher key from the environment); for a store with none the answer says forwarded:false and
//      the game submits after the signed accept.
// Nothing here runs in the server's own process but the checks and the HTTP call to the store: the replay is a child.
//
// The "scores" section of validator.json:
//   { "scores": { "builds": { "1.0.0": "../builds/1.0.0" },        // version -> folder (relative to validator.json)
//                 "factoria": "/usr/local/bin/factoria",           // the child program (default: this program)
//                 "maxConcurrent": 2, "wallSeconds": 30, "cpuSeconds": 30, "memoryMB": 8192, "maxFrames": 108000,
//                 "steam": { "appId": "480", "keyEnv": "STEAM_PUBLISHER_KEY", "baseUrl": "https://partner.steam-api.com",
//                            "boards": { "High score": 1234 } } } }
#pragma once

#include <atomic>
#include <chrono>
#include <filesystem>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/process.h"
#include "fa/core/types.h"
#include "fa/platform/http.h"
#include "fa/tooling/export_settings.h"
#include "fa/tooling/validator_core.h"
#include "fa/tooling/validator_routes.h"

namespace fa {

// The connections the server answers at the same time (validator_server.cpp). A replay holds one of them for up to
// `wallSeconds` and a Steam forward for up to 40 s, so the two together take at most kScoresMaxConcurrent of them:
// /v1/purchase and /v1/health always find a free worker.
inline constexpr int kValidatorServerWorkers = 8;
inline constexpr int kScoresMaxConcurrent = kValidatorServerWorkers - 2;

struct ValidatorScoresSettings {
    std::map<std::string, std::filesystem::path> builds;  // version -> the project folder the child runs
    std::string factoria;                                 // the child program, UTF-8; "" = this program
    int maxConcurrent =
        2;  // /v1/score requests at a time that run a child or call Steam (1..kScoresMaxConcurrent); more is "busy"
    int wallSeconds = 30;    // a child that runs longer is killed (1..600)
    int cpuSeconds = 30;     // POSIX: the child's CPU limit (ulimit -t), 0 = none
    int memoryMB = 8192;     // Linux: the child's address-space limit (ulimit -v), 0 = none
    int maxFrames = 108000;  // the longest recording replayed
    struct Steam {
        bool enabled = false;
        std::string appId;
        std::string keyEnv = "STEAM_PUBLISHER_KEY";  // the environment variable that holds the publisher key
        std::string baseUrl = "https://partner.steam-api.com";
        std::map<std::string, long long> boards;  // the store's board name -> its numeric id (else looked up by name)
    } steam;
};

class ValidatorScores {
public:
    // Reads the section. `baseDir` is validator.json's folder (relative build folders start there), `gameId` the game this
    // validator serves (every build's factoria.json must carry it), `dataDir` where the recordings of the children are written
    // (a "scores" folder, emptied after each run). The error names `source`, the JSON pointer and how to fix it.
    static Result<std::unique_ptr<ValidatorScores>> create(const Json& section, const std::string& source,
                                                           const std::filesystem::path& baseDir,
                                                           const std::string& gameId, const std::string& dataDir,
                                                           ExportEnvLookup env);
    ~ValidatorScores();

    ValidatorResponse handle(const ValidatorRequest& request, ValidatorContext& ctx);

    // The HTTP client of the store calls (default: the system's). Tests give a fake.
    void set_http_client(std::shared_ptr<HttpClient> http);
    const ValidatorScoresSettings& settings() const { return settings_; }
    int running() const { return running_.load(); }  // requests now that hold a slot (a replay, a Steam forward)
    // The server is stopping: the children that run are ended at once and the next request answers a retryable 503.
    void cancel() { cancel_.store(true); }

    // A one-line description for the start-up log.
    std::string describe() const;

private:
    ValidatorScores() = default;
    struct Parsed;
    struct Replay;
    ValidatorResponse refuse_or_forward(const ValidatorRequest& request, ValidatorContext& ctx, const Parsed& p,
                                        bool verified);
    struct Forwarded {
        bool ok = false;
        bool retryable = false;
        int httpStatus = 502;
        std::string code, message, hint;
        Json info = Json::object();
    };
    Forwarded forward_to_steam(const Parsed& p);
    std::shared_ptr<HttpClient> http();

    ValidatorScoresSettings settings_;
    std::string gameId_, dataDir_;
    ExportEnvLookup env_;
    std::atomic<int> running_{0};
    std::atomic<std::uint64_t> counter_{0};
    CancelFlag cancel_{
        false};  // set by cancel() and the destructor: run_process kills the children (ProcessOptions::cancel)
    std::mutex mutex_;
    std::shared_ptr<HttpClient> http_;
    // Steam's boards, read with GetLeaderboardsForGame (guarded by mutex_): every name with its id, and when that was read, so a
    // name Steam does not have costs one lookup per 30 s, not one per request.
    std::map<std::string, long long> steamIds_;
    std::vector<std::string> steamNames_;
    std::chrono::steady_clock::time_point steamListedAt_{};
    bool steamListed_ = false;
};

void register_score_route(ValidatorRoutes& routes);

}  // namespace fa
