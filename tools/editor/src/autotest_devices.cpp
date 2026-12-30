// Editor autotest, section DV: the Devices panel. The server is the real one (this computer only); the linked device,
// the attached ones and "Run on this device" are put in by the test, so no tool of a device is run.
#include <atomic>
#include <chrono>
#include <filesystem>
#include <memory>
#include <optional>
#include <thread>

#include "autotest_common.h"
#include "editor_internal.h"
#include "log_panel.h"

namespace fa::editor {

void Editor::at_section_DV(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    // What the fake run was asked for; written on the model's thread, read after its result is taken.
    static std::string askedFor;
    // Keeps the fake run going until the test lets it end (or the panel cancels it).
    static std::atomic<bool> hold{false};
    // The picture the panel asked to open.
    static std::string opened;
    // Stands for a devices.deploy that runs in this process and is not the panel's.
    static std::optional<DeployRunningScope> otherDeploy;
    step(1, [this] {
        hold = false;
        otherDeploy.reset();
        opened.clear();
        devices_.shutdown();
        // The device's answer: a PNG's first bytes are enough, nothing here draws it.
        devices_.call_screenshot = [](int) {
            auto call = std::make_shared<DeviceCall>();
            call->started = call->done = call->ok = true;
            call->file = {0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A};
            return call;
        };
        devices_.show_picture = [](const std::string& path) {
            opened = path;
            return std::string();
        };
        devices_.query_status = [] {
            Json status = live_host().status();
            status["devices"] = Json::array(
                {{{"id", 1},
                  {"name", "Test phone"},
                  {"platform", "android"},
                  {"state", "upToDate"},
                  {"ref", "emulator-5554"},
                  {"lastResult", {{"seq", 1}, {"files", {"scripts/player.js"}}, {"scene", ""}, {"reason", ""}}},
                  {"scriptErrors", {{{"file", "scripts/player.js"}, {"line", 3}, {"message", "x is not defined"}}}}}});
            return status;
        };
        devices_.query_attached = [](const CancelFlag*) {
            return Json{
                {"devices",
                 {{{"id", "emulator-5554"},
                   {"name", "Pixel"},
                   {"platform", "android"},
                   {"kind", "emulator"},
                   {"state", "ready"}},
                  {{"id", "P-1"}, {"name", "iPhone"}, {"platform", "ios"}, {"kind", "device"}, {"state", "ready"}}}},
                {"problems", Json::array()}};
        };
        devices_.run_deploy = [](const DeployOptions& o) -> Result<Json> {
            askedFor = o.platform + " " + o.device;
            o.build.progress("deploy: a step of the test");
            while (hold && !(o.build.cancel && o.build.cancel->load()))
                std::this_thread::sleep_for(std::chrono::milliseconds(5));
            return make_error("deploy: the test's failure", "the test's hint");
        };
    });
    open_panel_by_name("Devices");
    step(4, [this] {
        at_check(showDevices_, "Panels > Devices shows the Devices panel");
        pendingFocus_ = "Devices";
        atWaitCount_ = 0;
        atWaitUntil_ = [this] { return devices_.attached().contains("devices") && !devices_.status().empty(); };
    });
    step(3, [this] {
        at_check(at_visible("dev:start"), "the panel offers Start live updates");
        at_check(at_visible("dev:run:emulator-5554"), "an attached device offers Run on this device");
    });
    snap("editor_devices.png");
    click("dev:start");
    step(2, [this] {
        atWaitCount_ = 0;
        // The panel's own status too: it is read a moment later, and the rows it adds move the buttons under them.
        atWaitUntil_ = [this] {
            return !devices_.changing_live() && live_host().running() && devices_.status().value("running", false);
        };
    });
    step(3, [this] {
        at_check(live_host().running(), "Start live updates starts project.live (" + devices_.live_error() + ")");
    });
    click("dev:run:emulator-5554");
    step(2, [this] {
        atWaitCount_ = 0;
        atWaitUntil_ = [this] { return !devices_.deploying() && devicesLast_.has_value(); };
    });
    step(3, [this] {
        at_check(devicesLast_ && !devicesLast_->ok && devicesLast_->hint == "the test's hint",
                 "a failed run keeps its error and how to fix it");
        at_check(askedFor == "android emulator-5554", "Run on this device asks for that device (" + askedFor + ")");
    });
    snap("editor_devices_failed.png");
    click("dev:shot:1");
    step(2, [this] {  // the picture is written by a thread
        atWaitCount_ = 0;
        atWaitUntil_ = [this] { return !opened.empty() && !devices_.taking_screenshot(); };
    });
    step(3, [this] {
        std::error_code ec;
        at_check(!opened.empty() && std::filesystem::is_regular_file(fa::fs::path_from_utf8(opened), ec),
                 "Screenshot writes the device's picture and opens it (" + opened + ")");
    });
    click("dev:log");
    step(3, [this] {
        at_check(showConsole_ && log_panel().query().category == "device",
                 "Device log shows the Console filtered to the devices");
        log_panel().set_query({});
        pendingFocus_ = "Devices";
    });
    step(3, [] { hold = true; });
    click("dev:run:emulator-5554");
    step(2, [this] {
        atWaitCount_ = 0;
        atWaitUntil_ = [this] { return devices_.deploying(); };
    });
    step(3, [] {});
    click("dev:start");  // disabled while the run goes on
    step(3, [this] {
        at_check(devices_.deploying() && !devices_.changing_live() && live_host().running(),
                 "Stop live updates waits while a run is going on");
        hold = false;
        atWaitCount_ = 0;
        atWaitUntil_ = [this] { return !devices_.deploying(); };
    });
    step(3, [] { otherDeploy.emplace(); });  // a devices.deploy that this panel did not start
    click("dev:start");
    step(3, [this] {
        at_check(!devices_.deploying() && !devices_.changing_live() && live_host().running(),
                 "Stop live updates waits for a deploy started elsewhere too");
        otherDeploy.reset();
    });
    step(3, [] {});
    click("dev:start");  // now "Stop live updates"
    step(2, [this] {
        atWaitCount_ = 0;
        atWaitUntil_ = [this] { return !devices_.changing_live() && !live_host().running(); };
    });
    step(2, [this] {
        at_check(!live_host().running(), "Stop live updates stops project.live");
        showDevices_ = false;
        reset_devices_state();
    });
}

}  // namespace fa::editor
