// "Run on this device" (devices.deploy, docs/LIVE_EDITS.md): the computer side of putting the development app on a phone,
// a simulator or an emulator and linking it to project.live, and the list of what is attached.
//
//   - Only the chosen device is touched. Nothing is ever uninstalled or cleared, and no emulator or simulator is started.
//   - The pairing token travels as file content (standard input, a file in the app's private folder), never as an
//     argument of a program.
//   - Every program runs with an argv list, a time limit and the caller's cancel flag.
#pragma once

#include <string>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/tooling/export.h"

namespace fa {

struct DeployOptions {
    // The export the app comes from: projectDir (native), engineRoot, mobileDir, cancel, progress and androidSearch are
    // used; platform, format, live and outDir are set by the deploy (<project>/build/live).
    ExportOptions build;
    std::string platform;  // "android" | "ios" | "" (the one of the device)
    std::string device;    // an adb serial, a UDID, or an iOS device's name; "" = the only one attached
    bool lan = false;      // the device reaches the computer over the network (an iPhone always does)
    bool dryRun = false;   // check everything an export checks and return the steps; no device is asked for anything
    std::string adb;       // "" = $FACTORIA_ADB, else the Android SDK's, else the one on PATH
    std::string xcrun;     // "" = $FACTORIA_XCRUN, else the one on PATH
    int linkTimeoutMs = 90000;  // how long the launched app has to connect
};

// Starts project.live for the project when it does not run, exports the development app, builds, installs, gives it the
// pairing and launches it; returns {device, deviceName, platform, entry (the devices.list entry of the link), lan, steps[]}.
Result<Json> deploy_to_device(const DeployOptions& options);

// {devices[{id, name, platform, kind ("device" | "emulator" | "simulator"), state ("ready" | "unauthorized" | "offline" |
// "unpaired")}], problems[]}: Android devices and emulators, booted iOS simulators and paired iPhones. A tool that is
// not installed lists nothing; one that fails says so in problems[]. Each query has a time limit.
Json attached_devices(const std::string& adb = {}, const std::string& xcrun = {}, const CancelFlag* cancel = nullptr);

// Stops putting `adb reverse` back for the deployed devices (the server's own stop does it too).
void forget_deployed_devices();

}  // namespace fa
