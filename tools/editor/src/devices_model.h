// The Devices panel's logic (devices_panel.cpp draws it): what project.live and the attached devices say, read on
// threads of its own, "Run on this device" (fa::deploy_to_device) as a background job, and a linked device's picture,
// written on a thread too. The UI thread never waits for the server, a tool of a device, a build or the disk. No
// interface and no Editor, so tests and the autotest can put their own answers in place of the machine's.
#pragma once

#include <atomic>
#include <chrono>
#include <condition_variable>
#include <cstdint>
#include <deque>
#include <functional>
#include <memory>
#include <mutex>
#include <optional>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/tooling/device_deploy.h"
#include "fa/tooling/live_host.h"
#include "fa/tooling/serve_web.h"

namespace fa::editor {

struct DeployOutcome {
    std::string device;  // the name it had in the list
    bool ok = false;
    bool cancelled = false;
    std::string error, hint;  // when not ok
    Json result;              // fa::deploy_to_device's, when ok
};

// The picture asked of a linked device.
struct DeviceShot {
    std::string device;       // its name in the list
    std::string path;         // UTF-8, under .factoria/screenshots/ of the project; "" when it was not taken
    std::string error, hint;  // then why
};

class DevicesModel {
public:
    // Replaced before the first set_shown (tests); by default the machine's.
    std::function<Json()> query_status;                               // live_host().status()
    std::function<Json(const CancelFlag*)> query_attached;            // fa::attached_devices
    std::function<Result<Json>(const DeployOptions&)> run_deploy;     // fa::deploy_to_device
    std::function<std::shared_ptr<DeviceCall>(int)> call_screenshot;  // live_host().call, "game.screenshot"
    std::function<ServeWebStatus()> query_web;                        // web_server().status()
    // What opens the picture; empty = the system's viewer (the panel's choice, so the model needs no window code).
    std::function<std::string(const std::string&)> show_picture;

    DevicesModel();
    ~DevicesModel() { shutdown(); }
    DevicesModel(const DevicesModel&) = delete;
    DevicesModel& operator=(const DevicesModel&) = delete;

    // The panel calls it every frame it is shown; the lists are read only while it is.
    void set_shown(bool shown);
    Json status() const;    // devices.list's status part; {} before the first answer
    Json attached() const;  // {devices[], problems[]}; {} before the first answer

    // Starts (or restarts, for another `lan`) or stops project.live on a thread of its own.
    void start_live(const std::string& projectDir, bool lan);
    void stop_live();
    bool changing_live() const;
    std::string live_error() const;  // why the last start failed ("" = it did not)

    bool deploy(DeployOptions options, const std::string& deviceName);  // false while one runs
    bool deploying() const { return deploying_.load(); }
    std::string deploying_name() const { return deployName_; }
    void cancel_deploy() { cancel_.store(true); }
    std::vector<std::string> lines() const;  // of the running or last deploy, oldest first (at most 200)
    // Another number when status(), attached(), the live updates or the web server changed; and when lines() did.
    std::uint64_t revision() const { return revision_.load(); }
    std::uint64_t lines_revision() const { return linesRevision_.load(); }
    std::optional<DeployOutcome> take_result();

    // Asks the linked device `id` for its picture. False while one is still waited for.
    bool screenshot(int id, const std::string& name, const std::string& projectDir);
    bool taking_screenshot() const { return shot_ != nullptr; }
    // The editor calls it every frame: the picture once it arrived and was written to the project, or why there is
    // none. Never waits.
    std::optional<DeviceShot> take_shot();

    // Cancels what runs and joins the threads (project switch, quit). The model can be used again after it.
    void shutdown();

private:
    struct LiveRequest {
        bool stop = false;
        std::string projectDir;
        bool lan = false;
    };
    void start_threads();
    void status_loop();
    void attached_loop();
    void live_loop();

    mutable std::mutex mutex_;
    std::condition_variable wake_;
    std::thread statusThread_, attachedThread_, liveThread_, deployThread_;
    bool quit_ = false, shown_ = false;
    std::optional<LiveRequest> request_;
    bool changing_ = false;
    std::string liveError_;
    Json status_ = Json::object(), attached_ = Json::object();
    std::deque<std::string> lines_;
    std::optional<DeployOutcome> result_;
    std::atomic<bool> deploying_{false};
    CancelFlag cancel_{false}, quitFlag_{false};
    std::string deployName_;  // written only by the UI thread
    struct Shot {
        std::shared_ptr<DeviceCall> call;
        int id = 0;
        std::string device, projectDir;
        std::chrono::steady_clock::time_point begun;
    };
    std::unique_ptr<Shot> shot_;  // only the UI thread
    // The thread that writes the picture of shot_; `written_` is its answer once `writing_` is over.
    std::thread writer_;
    std::atomic<bool> writing_{false};
    DeviceShot written_;
    std::atomic<std::uint64_t> revision_{1}, linesRevision_{1};
};

}  // namespace fa::editor
