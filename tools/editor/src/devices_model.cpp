// devices_model.h.
#include "devices_model.h"

#include <chrono>
#include <filesystem>

#include "fa/core/fs.h"
#include "fa/core/screenshot_files.h"
#include "fa/live/protocol.h"
#include "fa/platform/app.h"
#include "fa/tooling/live_host.h"

namespace fa::editor {

DevicesModel::DevicesModel()
    : query_status([] { return live_host().status(); }),
      query_attached([](const CancelFlag* cancel) { return attached_devices({}, {}, cancel); }),
      run_deploy([](const DeployOptions& o) { return deploy_to_device(o); }),
      call_screenshot([](int id) { return live_host().call(id, "game.screenshot", Json::object()); }) {}

void DevicesModel::start_threads() {
    if (statusThread_.joinable()) return;
    statusThread_ = std::thread([this] { status_loop(); });
    attachedThread_ = std::thread([this] { attached_loop(); });
    liveThread_ = std::thread([this] { live_loop(); });
}

void DevicesModel::set_shown(bool shown) {
    {
        const std::lock_guard<std::mutex> lock(mutex_);
        if (shown == shown_) return;
        shown_ = shown;
    }
    if (shown) start_threads();
    wake_.notify_all();
}

void DevicesModel::status_loop() {
    std::unique_lock<std::mutex> lock(mutex_);
    while (!quit_) {
        if (!shown_) {
            wake_.wait(lock, [this] { return quit_ || shown_; });
            continue;
        }
        lock.unlock();
        Json status = query_status();
        lock.lock();
        if (status != status_) app_wake("devices");
        status_ = std::move(status);
        wake_.wait_for(lock, std::chrono::milliseconds(250), [this] { return quit_; });
    }
}

// Apart from the status: a tool of a device can take seconds to answer.
void DevicesModel::attached_loop() {
    std::unique_lock<std::mutex> lock(mutex_);
    while (!quit_) {
        if (!shown_) {
            wake_.wait(lock, [this] { return quit_ || shown_; });
            continue;
        }
        lock.unlock();
        Json attached = query_attached(&quitFlag_);
        lock.lock();
        if (attached != attached_) app_wake("devices");
        attached_ = std::move(attached);
        wake_.wait_for(lock, std::chrono::seconds(3), [this] { return quit_; });
    }
}

void DevicesModel::live_loop() {
    std::unique_lock<std::mutex> lock(mutex_);
    while (!quit_) {
        if (!request_) {
            wake_.wait(lock, [this] { return quit_ || request_; });
            continue;
        }
        const LiveRequest r = *request_;
        request_.reset();
        lock.unlock();
        std::string error;
        if (r.stop) {
            forget_deployed_devices();
            live_host().stop();
        } else {
            LiveOptions o;
            o.projectDir = r.projectDir;
            o.lan = r.lan;
            if (const Result<void> started = live_host().start(o); !started) error = started.error().to_string();
        }
        lock.lock();
        liveError_ = error;
        changing_ = request_.has_value();
        app_wake("devices");
    }
}

Json DevicesModel::status() const {
    const std::lock_guard<std::mutex> lock(mutex_);
    return status_;
}

Json DevicesModel::attached() const {
    const std::lock_guard<std::mutex> lock(mutex_);
    return attached_;
}

void DevicesModel::start_live(const std::string& projectDir, bool lan) {
    start_threads();
    {
        const std::lock_guard<std::mutex> lock(mutex_);
        request_ = LiveRequest{false, projectDir, lan};
        changing_ = true;
        liveError_.clear();
    }
    wake_.notify_all();
}

void DevicesModel::stop_live() {
    start_threads();
    {
        const std::lock_guard<std::mutex> lock(mutex_);
        request_ = LiveRequest{true, {}, false};
        changing_ = true;
        liveError_.clear();
    }
    wake_.notify_all();
}

bool DevicesModel::changing_live() const {
    const std::lock_guard<std::mutex> lock(mutex_);
    return changing_;
}

std::string DevicesModel::live_error() const {
    const std::lock_guard<std::mutex> lock(mutex_);
    return liveError_;
}

bool DevicesModel::deploy(DeployOptions options, const std::string& deviceName) {
    if (deploying()) return false;
    if (deployThread_.joinable()) deployThread_.join();
    {
        const std::lock_guard<std::mutex> lock(mutex_);
        lines_.clear();
        result_.reset();
    }
    cancel_.store(false);
    deploying_.store(true);
    deployName_ = deviceName;
    options.build.cancel = &cancel_;
    options.build.progress = [this](const std::string& line) {
        if (line.find_first_not_of(" \t\r") == std::string::npos) return;
        const std::lock_guard<std::mutex> lock(mutex_);
        lines_.push_back(line);
        if (lines_.size() > 200) lines_.pop_front();
    };
    deployThread_ = std::thread([this, options = std::move(options), deviceName] {
        const AppWakeOnExit wake("deploy");
        DeployOutcome out;
        out.device = deviceName;
        Result<Json> r = run_deploy(options);
        if (r) {
            out.ok = true;
            out.result = std::move(r.value());
        } else {
            out.cancelled = cancel_.load();
            out.error = r.error().message;
            out.hint = r.error().hint;
        }
        {
            const std::lock_guard<std::mutex> lock(mutex_);
            result_ = std::move(out);
        }
        deploying_.store(false);
    });
    return true;
}

std::vector<std::string> DevicesModel::lines() const {
    const std::lock_guard<std::mutex> lock(mutex_);
    return {lines_.begin(), lines_.end()};
}

std::optional<DeployOutcome> DevicesModel::take_result() {
    const std::lock_guard<std::mutex> lock(mutex_);
    std::optional<DeployOutcome> out = std::move(result_);
    result_.reset();
    return out;
}

bool DevicesModel::screenshot(int id, const std::string& name, const std::string& projectDir) {
    if (shot_) return false;
    shot_ = std::make_unique<Shot>(Shot{call_screenshot(id), id, name, projectDir, std::chrono::steady_clock::now()});
    return true;
}

std::optional<DeviceShot> DevicesModel::take_shot() {
    if (!shot_) return std::nullopt;
    DeviceShot out;
    out.device = shot_->device;
    std::vector<std::uint8_t> png;
    {
        DeviceCall& call = *shot_->call;
        const std::unique_lock<std::mutex> lock(call.mutex, std::try_to_lock);
        if (!lock.owns_lock()) return std::nullopt;  // the server's thread is writing it: the next frame
        const auto waited = std::chrono::steady_clock::now() - shot_->begun;
        if (!call.done) {
            // The same two limits as game.screenshot with `device`: to start, and to answer.
            if (waited < std::chrono::seconds(call.started ? 60 : 15)) return std::nullopt;
            call.cancelled = true;
            out.error = call.started ? "The picture did not arrive in time." : "The game runs no frames.";
            out.hint = "Bring the app to the front and try again.";
        } else if (!call.ok) {
            out.error = live::string_field(call.error, "message");  // a device's words: any type may be there
            out.hint = live::string_field(call.error, "hint");
            if (out.error.empty()) out.error = "The device could not take the picture.";
        } else {
            png = std::move(call.file);
            if (png.empty()) out.error = "The device answered without a picture.";
        }
    }
    if (out.error.empty()) {
        // A kept picture of the project (the oldest ones are removed), one for each device.
        const std::filesystem::path project(shot_->projectDir);
        const std::string relative = kept_screenshot_path("device-" + std::to_string(shot_->id));
        const std::string path = fs::path_to_utf8(project / relative);
        if (const Result<void> saved = fs::write_bytes(path, png.data(), png.size()); !saved.ok()) {
            out.error = saved.error().message;
            out.hint = saved.error().hint;
        } else {
            out.path = path;
            prune_kept_screenshots(project, "keep_device-" + std::to_string(shot_->id) + ".png");
        }
    }
    shot_.reset();
    return out;
}

void DevicesModel::shutdown() {
    if (shot_) shot_->call->cancelled = true;
    shot_.reset();
    {
        const std::lock_guard<std::mutex> lock(mutex_);
        quit_ = true;
    }
    cancel_.store(true);
    quitFlag_.store(true);
    wake_.notify_all();
    for (std::thread* t : {&statusThread_, &attachedThread_, &liveThread_, &deployThread_})
        if (t->joinable()) t->join();
    const std::lock_guard<std::mutex> lock(mutex_);
    quit_ = false;
    shown_ = false;
    quitFlag_.store(false);
    request_.reset();
    changing_ = false;
    liveError_.clear();
    status_ = Json::object();
    attached_ = Json::object();
    lines_.clear();
    result_.reset();
}

}  // namespace fa::editor
