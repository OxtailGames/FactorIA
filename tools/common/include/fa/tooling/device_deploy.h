// "Run on this device" (devices.deploy, docs/LIVE_EDITS.md): the computer side of putting the development app on a phone,
// a simulator or an emulator and linking it to project.live, and the list of what is attached.
//
//   - Only the chosen device is touched. Nothing is ever uninstalled or cleared, and no emulator or simulator is started.
//   - The pairing token travels as file content (standard input, a file in the app's private folder), never as an
//     argument of a program.
//   - Every program runs with an argv list, a time limit and the caller's cancel flag.
//   - One deploy per project at a time, in this process or across processes (an OS lock on .factoria/deploy.lock, which
//     the system drops when its holder ends).
#pragma once

#include <chrono>
#include <cstdint>
#include <filesystem>
#include <functional>
#include <mutex>
#include <optional>
#include <string>
#include <thread>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/tooling/export.h"

namespace fa {

struct DeployOptions {
    // The export the app comes from: projectDir (native), engineRoot, mobileDir, headset, cancel, progress and
    // androidSearch are used; platform, format, live and outDir are set by the deploy (<project>/build/live).
    ExportOptions build;
    std::string platform;  // "android" | "ios" | "" (the one of the device)
    std::string device;    // an adb serial, a UDID, or an iOS device's name; "" = the only one attached
    bool lan = false;      // the device reaches the computer over the network (an iPhone always does)
    bool dryRun = false;   // check everything an export checks and return the steps; no device is asked for anything
    std::string adb;       // "" = $FACTORIA_ADB, else the Android SDK's, else the one on PATH
    std::string xcrun;     // "" = $FACTORIA_XCRUN, else the one on PATH
    int linkTimeoutMs = 90000;  // how long the launched app has to connect
};

// True while a deploy_to_device that is not a dry run works anywhere in this process (the Devices panel's, an AI's
// devices.deploy): whoever would stop project.live or change its `lan` under it asks this first.
bool deploy_running();

// deploy_to_device holds one while it works; deploy_running() is true while any lives. Public for tests.
class DeployRunningScope {
public:
    DeployRunningScope();
    ~DeployRunningScope();
    DeployRunningScope(const DeployRunningScope&) = delete;
    DeployRunningScope& operator=(const DeployRunningScope&) = delete;
};

// One deploy per project at a time: two would share build/live and the pairing. An OS lock (flock, LockFileEx) on the
// file deploy.lock of `folder` (<project>/.factoria): it holds between threads and between processes, and the system
// drops it when its holder ends, crash or not.
class DeployLock {
public:
    DeployLock() = default;
    DeployLock(const DeployLock&) = delete;
    DeployLock& operator=(const DeployLock&) = delete;
    ~DeployLock();
    // Makes the folder and takes the lock, without waiting. Call it once on an object.
    Result<void> take(const std::filesystem::path& folder);

private:
    std::intptr_t handle_ = -1;  // a HANDLE on Windows, a file descriptor elsewhere
};

// Starts project.live for the project when it does not run, exports the development app, builds, installs, gives it the
// pairing and launches it; returns {device, deviceName, platform, entry (the devices.list entry of the link), lan, steps[]}.
Result<Json> deploy_to_device(const DeployOptions& options);

// {devices[{id, name, platform, kind ("device" | "emulator" | "simulator"), state ("ready" | "unauthorized" | "offline" |
// "noPermissions" | "unpaired")}], problems[]}: Android devices and emulators, booted iOS simulators and paired iPhones.
// Without adb, problems[] says how to get it; without Xcode no iOS device is listed; a tool that fails says so in
// problems[]. Each query has a time limit, and the call waits for all of them.
Json attached_devices(const std::string& adb = {}, const std::string& xcrun = {}, const CancelFlag* cancel = nullptr,
                      const AndroidToolchainSearch* androidSearch = nullptr);

// What is attached, for a caller that must not wait for adb and xcrun (devices.list may run on the thread that draws
// the editor's frames): get() answers at once with the last answer of the query, and starts the query again on a thread
// of its own when that answer is older than `fresh`.
class AttachedCache {
public:
    using Query = std::function<Json(const CancelFlag*)>;  // attached_devices
    explicit AttachedCache(Query query, std::chrono::milliseconds fresh = std::chrono::seconds(5));
    ~AttachedCache();  // cancels the query that runs and waits for it
    AttachedCache(const AttachedCache&) = delete;
    AttachedCache& operator=(const AttachedCache&) = delete;

    // {devices[], problems[]} of the last answer, plus ageSeconds when it is older than `fresh`; before the first answer
    // both lists are empty and pending is true.
    Json get();

private:
    const Query query_;
    const std::chrono::milliseconds fresh_;
    std::mutex mutex_;
    std::optional<Json> answer_;
    std::chrono::steady_clock::time_point at_;
    bool running_ = false;
    CancelFlag cancel_{false};
    std::thread thread_;
};

// Stops putting `adb reverse` back for the deployed devices. Whoever stops the server for good calls it (project.live
// stop, the Devices panel, a project switch); a restart for another `lan` keeps them.
void forget_deployed_devices();

}  // namespace fa
