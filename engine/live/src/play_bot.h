// play.auto on a linked device: the bot of fa/runtime/play_run.h on the game that is open. The computer writes the
// session; nothing is written here (docs/LIVE_EDITS.md, "Commands on a device").
#pragma once

#include <chrono>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {
class Engine;
class PlayRun;
}  // namespace fa

namespace fa::live {

class DeviceBot {
public:
    // Checks the arguments again (a device does not trust the computer's), restarts the scene if asked and takes the
    // first decision. An error has started nothing.
    static Result<std::unique_ptr<DeviceBot>> start(Engine& engine, const Json& args);
    ~DeviceBot();

    // Between frames. True when the run is over: `result` and `files` are made and the input is the player's again.
    bool pump(Engine& engine);
    // Nobody waits for the run any more: the input is the player's again and nothing is kept.
    void stop(Engine& engine);

    Json result;                      // as play.auto's, plus `files` [{name, bytes}]
    std::vector<std::uint8_t> files;  // session.json, input.json and the pictures, one after the other

private:
    struct Pictures;
    DeviceBot();
    void finish();

    std::unique_ptr<Pictures> pictures_;  // outlives run_, which holds it
    std::unique_ptr<PlayRun> run_;
    bool restarted_ = false;
    bool over_ = false;
    std::uint64_t frame_ = 0;
    std::uint64_t step_ = 0;
    double cpu_ = 0;
    std::chrono::steady_clock::time_point stepped_;
};

}  // namespace fa::live
