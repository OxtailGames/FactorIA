// The device's side of the live link: dials the computer, proves and checks the token, sends what it has, and applies
// what arrives between two frames. It never listens. Only development players link it (factoria_player_dev).
#pragma once

#include <functional>
#include <memory>
#include <string>

#include "fa/core/types.h"
#include "fa/live/pairing.h"
#include "fa/live/protocol.h"

namespace fa {
class Engine;
class WebSocketClient;
}  // namespace fa

namespace fa::live {

struct DeviceOptions {
    // Asked before every connection, so that a pairing file written again (another port) is picked up. Required.
    std::function<Result<Pairing>()> pairing;
    std::string name;      // how devices.list names this device
    std::string platform;  // "macos", "android"...
    // The connections are opened with this; empty = the platform's client (tests pass a memory one).
    std::shared_ptr<WebSocketClient> client;
    // The link is cut, and dialled again, when the computer says nothing for this long (it sends a "ping" every 10 s).
    // The time is counted between pumps and one pump counts at most `silenceStepSeconds`, so a long load or a debugger
    // stop does not cut a healthy link (tests make both shorter).
    double silenceSeconds = 60.0;
    double silenceStepSeconds = 1.0;
    // What the link keeps of the computer's files in memory, and how much of it assets cannot take (tests make both
    // smaller).
    std::uint64_t keptBytes = kMaxTotalBytes;
    std::uint64_t codeBytes = kReservedCodeBytes;
};

class DeviceLink {
public:
    explicit DeviceLink(DeviceOptions options);
    ~DeviceLink();
    DeviceLink(const DeviceLink&) = delete;
    DeviceLink& operator=(const DeviceLink&) = delete;

    // Copies every file of the project that the link may carry into the memory overlay (fa/core/fs_overlay.h). Call it
    // once, with fs's project root set, BEFORE Engine::init: the game then loads that copy whatever happens on disk, so
    // what the device tells the computer it has is what the game loaded, even when the two share the folder. Costs one
    // read of those files and their size in memory (assets are not among them); past the link's limits (10000 files,
    // 256 MB) the rest is read from below as before.
    void hold_files();

    // Once per frame, on the game thread, outside Engine::frame: connects (again, with a growing wait), reads, applies,
    // and sends the log and the script errors.
    void pump(Engine& engine);
    // The app left the screen (or came back): the computer is told, since no command can run without frames. On the
    // game thread, from the app's events.
    void set_background(bool background);
    bool linked() const;

private:
    struct Impl;
    std::unique_ptr<Impl> impl_;
};

}  // namespace fa::live
