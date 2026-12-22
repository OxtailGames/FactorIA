// The computer's side of the live link (docs/LIVE_EDITS.md): a server that development players dial, and the watcher
// that sends them what changes in the project. It speaks fa-live/1 (fa/live/protocol.h).
//
//   - 127.0.0.1 only unless `lan`. The upgrade is refused with an `Origin` header (no web page may connect) or a `Host`
//     that is not this server's own address; then each side proves it holds the project's token, the computer first.
//   - The token is in <project>/.factoria/live-pairing.json, readable by its owner only, and stays the same across
//     restarts. It is never logged and no result holds it.
//   - Bounded: 8 connections, 4 of them unproven (10 s and 16 KB to prove themselves), 20 failed proofs a minute, 256 MB
//     of scripts, scenes and data kept in memory, 200 device log lines in 10 s. Assets are compared by hash and read
//     from disk when they are sent: 128 MB each at most, large ones in pieces.
//   - One thread does everything but compile shaders (a second one, for the materials a device lacks); status() copies
//     what the first last published.
#pragma once

#include <atomic>
#include <condition_variable>
#include <cstdint>
#include <memory>
#include <mutex>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

struct LiveOptions {
    std::string projectDir;       // folder with factoria.json (native path)
    bool lan = false;             // listen on every interface instead of 127.0.0.1 only
    int port = 0;                 // 0: the port the pairing file had when it is free, else any free one
    int scanMs = 400;             // how often the project is looked at
    int authTimeoutMs = 10000;    // how long a connection may take to prove the token (tests make it shorter)
    int logLinesPerWindow = 200;  // device log lines taken per window; the rest are dropped and counted
    int logWindowMs = 10000;
    int heartbeatMs = 10000;  // how often a linked device is sent a "ping", so that it notices a computer that is gone
    int commandStartMs = 15000;  // how long a command waits for a device to run a frame and take it
};

struct LinkedDevice {
    int id = 0;
    std::string ref, name, platform;  // ref: its id in devices.deploy, "" when it was not started that way
    bool background = false;          // the app is off the screen: it runs no frames
};

// One command sent to a linked device, shared by whoever asked and the server's thread.
struct DeviceCall {
    // Set by whoever asked, at any time: the device is told and the call is forgotten.
    std::atomic<bool> cancelled{false};

    // The server's thread writes what follows: hold `mutex`, and `wake` says it changed.
    mutable std::mutex mutex;
    std::condition_variable wake;
    bool started = false;  // the device took it, so its game runs frames
    bool done = false;
    bool ok = false;
    Json result, error;              // error: {code, message, hint, data?}, as of a local command
    std::vector<std::uint8_t> file;  // what came with the result (a picture)
    std::uint64_t announced = 0;     // the size the device said the file has; the server's thread's own
};

class LiveHost {
public:
    LiveHost();
    ~LiveHost();  // stop()
    LiveHost(const LiveHost&) = delete;
    LiveHost& operator=(const LiveHost&) = delete;

    // Writes the pairing file, listens and starts the thread. A running server is stopped first. start and stop may be
    // called from several threads: one at a time runs, so the pairing file names the server that stays.
    Result<void> start(const LiveOptions& options);
    void stop();
    bool running() const;
    // True when it runs for this project with these `lan` and `port` (0 = any).
    bool serves(const LiveOptions& options) const;
    // What the running server was started with, `port` being the one it listens on; empty when none runs.
    std::optional<LiveOptions> serving() const;
    // {running, lan, port, urls[], pairingFile, devices[], notSent[{path, reason}], restartNeeded, problems[]}
    Json status() const;
    // The devices linked now (as of the server thread's last turn).
    std::vector<LinkedDevice> linked() const;
    // Sends the command to the device with that id. A call that cannot be made is done at once, with its error.
    std::shared_ptr<DeviceCall> call(int device, const std::string& name, Json args);

private:
    struct Impl;
    std::shared_ptr<Impl> current() const;
    void stop_running();  // stop(), with control_ held
    std::mutex control_;  // start and stop, whole
    mutable std::mutex mutex_;
    std::shared_ptr<Impl> impl_;
};

// The server of this process (project.live, devices.list).
LiveHost& live_host();

// `factoria call` runs one command and ends: project.live and devices.list then say how to run them instead.
void set_live_one_shot(bool oneShot);

void register_live_commands(CommandRegistry& registry, const std::string& projectDir);

}  // namespace fa
