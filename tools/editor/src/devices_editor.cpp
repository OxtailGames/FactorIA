// The editor's side of the Devices panel (devices_panel.h): what it is shown, what its buttons do, and what a run, a
// device's picture or the web server of "Play on phone" answer, whether the panel is open or not.
#include <algorithm>
#include <functional>

#include "editor_internal.h"
#include "fa/platform/clipboard.h"
#include "fa/tooling/serve_web.h"
#include "log_panel.h"
#include "log_views.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

constexpr double kLinesEvery = 0.1;  // seconds between two looks at a run's output: 10 a second are enough to read

std::string text_of(const Json& object, const char* key) {
    if (!object.is_object()) return {};
    const auto it = object.find(key);
    return it != object.end() && it->is_string() ? it->get<std::string>() : std::string();
}

// The entry of `object`'s list `key` whose `member` reads `id` as text; null when there is none.
const Json* entry_of(const Json& object, const char* key, const char* member, const std::string& id) {
    if (!object.is_object()) return nullptr;
    const auto list = object.find(key);
    if (list == object.end() || !list->is_array()) return nullptr;
    for (const Json& entry : *list) {
        if (!entry.is_object()) continue;
        const auto it = entry.find(member);
        if (it == entry.end()) continue;
        if ((it->is_string() && it->get<std::string>() == id) ||
            (it->is_number_integer() && std::to_string(it->get<long long>()) == id))
            return &entry;
    }
    return nullptr;
}

bool running_of(const Json& status) {
    if (!status.is_object()) return false;
    const auto it = status.find("running");
    return it != status.end() && it->is_boolean() && it->get<bool>();
}

}  // namespace

// Project switch: what runs belongs to the project that is closing.
void Editor::reset_devices_state() {
    devices_.shutdown();
    forget_deployed_devices();
    deviceConsole_.cancel();  // before the link goes: an answer must not land in the next project
    live_host().stop();
    devicesLast_.reset();
    devicesLan_ = false;
    devicesStatus_ = Json::object();
    devicesAttached_ = Json::object();
    devicesLines_.clear();
    devicesRead_ = devicesLinesRead_ = 0;
    devicesSeen_.clear();
    devicesPanel_.reset();
}

void Editor::open_phone_window() {
    showDevices_ = true;
    open_panel("devices");
    devicesPanel_.show_phone();
    wake_in(0.0, "panels");
}

void Editor::reset_phone_state() {
    // The server of the project that is closing stops on the helper thread (stopping waits for a running export: seconds), as soon as
    // a start still running has finished; poll_phone() does it and drops the results of the old project.
    phoneStopPending_ = true;
    phoneError_.clear();
    phoneHint_.clear();
    phoneUrlIndex_ = 0;
}

void Editor::poll_phone() {
    if (phoneStopPending_) {
        if (phone_.busy()) return;
        (void)phone_.take_result();  // the old project's start or stop: nobody is waiting for it
        if (phone_.stop()) phoneStopPending_ = false;
        return;
    }
    std::optional<PhoneSession::Done> done = phone_.take_result();
    if (!done) return;
    if (done->wasStart && !done->ok) {
        phoneError_ = done->error;
        phoneHint_ = done->hint;
        notify(toolui::Text("editor.devices.say.playOnPhone"_k, Json{{"error", done->error}}), 2);
    } else {
        if (done->wasStart) {
            phoneError_.clear();
            phoneHint_.clear();
        }
        // The code is what the person waits for after a start; after a stop, the Start button that is above where it was.
        devicesPanel_.show_phone();
    }
}

void Editor::poll_devices() {
    const bool shown = engine_ && showDevices_ && shell_ && shell_->shown("devices");
    devices_.set_shown(shown);
    if (std::optional<DeployOutcome> done = devices_.take_result()) {
        const Json args{{"device", done->device}, {"error", done->error}};
        notify(done->ok          ? toolui::Text("editor.devices.say.runningOn"_k, args)
               : done->cancelled ? toolui::Text("editor.devices.say.runCancelled"_k, args)
                                 : toolui::Text("editor.devices.say.runFailed"_k, args),
               done->ok          ? 0
               : done->cancelled ? 1
                                 : 2);
        devicesLast_ = std::move(done);
    }
    if (const std::optional<DeviceShot> shot = devices_.take_shot()) {
        if (!shot->error.empty()) {
            notify(toolui::Text("editor.devices.say.noPictureOf"_k,
                                Json{{"device", shot->device},
                                     {"error", shot->error},
                                     {"shot", (shot->hint.empty() ? "" : " " + shot->hint)}}),
                   2);
        } else {
            const std::string why =
                devices_.show_picture ? devices_.show_picture(shot->path) : open_picture(shot->path);
            notify(why.empty() ? toolui::Text("editor.devices.say.pictureSaved"_k,
                                              Json{{"device", shot->device}, {"path", shot->path}})
                               : toolui::literal_text(why),
                   why.empty() ? 0 : 1);
        }
    }
    if (devices_.taking_screenshot()) wake_in(kLinesEvery, "devices");  // the wait for it has a limit
    if (!shown) return;
    if (devices_.deploying()) wake_in(kLinesEvery, "devices");
    // The panel is built again when something it draws changed without an input of the person.
    const std::hash<std::string> hash;
    std::string seen;
    for (const std::uint64_t v :
         {devices_.revision(),
          devices_.deploying() && time_ - devicesLinesAt_ < kLinesEvery ? devicesLinesRead_ : devices_.lines_revision(),
          std::uint64_t(devices_.deploying()), std::uint64_t(deploy_running()), std::uint64_t(devices_.changing_live()),
          std::uint64_t(devices_.taking_screenshot()), std::uint64_t(has_unsaved_scene()), std::uint64_t(play_),
          std::uint64_t(phone_.busy() || phoneStopPending_), std::uint64_t(devicesLast_.has_value()),
          std::uint64_t(devices_.query_web().running), std::uint64_t(hash(phoneError_ + phoneHint_ + projectName_))})
        seen += std::to_string(v) + ' ';
    if (seen != devicesSeen_) {
        devicesSeen_ = std::move(seen);
        shell_->ui().invalidate();
    }
}

void Editor::declare_devices_panel() {
    // Read before the copies: a change while they are made is picked up by the next look.
    if (const std::uint64_t revision = devices_.revision(); revision != devicesRead_) {
        devicesRead_ = revision;
        devicesStatus_ = devices_.status();
        devicesAttached_ = devices_.attached();
    }
    if (const std::uint64_t revision = devices_.lines_revision();
        revision != devicesLinesRead_ && (!devices_.deploying() || time_ - devicesLinesAt_ >= kLinesEvery)) {
        devicesLinesRead_ = revision;
        devicesLinesAt_ = time_;
        devicesLines_ = devices_.lines();
    }
    DevicesViewState view;
    view.hasProject = engine_ != nullptr;
    view.canSaveScene = play_ == PlayState::Edit;
    view.sceneUnsaved = engine_ && has_unsaved_scene();
    view.projectName = projectName_;
    view.fileManager = file_manager_name();
    view.status = &devicesStatus_;
    view.attached = &devicesAttached_;
    view.lines = &devicesLines_;
    view.linesRevision = devicesLinesRead_;
    view.last = devicesLast_ ? &*devicesLast_ : nullptr;
    if (running_of(devicesStatus_)) {
        const auto lan = devicesStatus_.find("lan");
        devicesLan_ = lan != devicesStatus_.end() && lan->is_boolean() && lan->get<bool>();
    }
    view.lan = devicesLan_;
    view.changingLive = devices_.changing_live();
    view.deploying = devices_.deploying();
    view.deployElsewhere = !view.deploying && deploy_running();
    view.takingShot = devices_.taking_screenshot();
    view.deployingName = devices_.deploying_name();
    view.liveError = devices_.live_error();
    view.phoneBusy = phone_.busy() || phoneStopPending_;
    if (engine_ && !phoneStopPending_) view.web = devices_.query_web();  // the closing project's server is not ours
    view.phoneError = phoneError_;
    view.phoneHint = phoneHint_;
    view.urlIndex = phoneUrlIndex_;
    devicesPanel_.declare(shell_->ui(), view);
}

// After the frame: what the panel asked for, and its widgets by name for the autotest and agents.
void Editor::update_devices_panel() {
    if (!shell_) return;
    run_devices_act();
    if (!shell_->shown("devices")) return;
    devicesPanel_.after_layout(shell_->ui());
    if (!at_recording() || shell_->stage()) return;
    for (const auto& [name, node] : devicesPanel_.nodes())
        if (shell_->ui().find(node)) at_track_node(name, node);
}

void Editor::run_devices_act() {
    const DevicesAct act = devicesPanel_.take_act();
    if (act == DevicesAct::None || !engine_) return;
    (void)finish_aside_writes();  // a run or a build packs what was typed
    const std::string arg = devicesPanel_.arg();
    auto shown = [this](const std::string& why) {
        if (!why.empty()) notify(toolui::literal_text(why), 1);
    };
    switch (act) {
        case DevicesAct::None: break;
        case DevicesAct::LiveToggle:
            if (running_of(devicesStatus_))
                devices_.stop_live();
            else
                devices_.start_live(projectDir_, devicesLan_);
            break;
        case DevicesAct::Lan:
            devicesLan_ = arg == "1";
            if (running_of(devicesStatus_)) devices_.start_live(projectDir_, devicesLan_);
            break;
        case DevicesAct::CopyDesktopCommand:
            shell_->ui().clipboard().set("factoria_player_dev \"" + projectDir_ + "\" --live \"" +
                                         text_of(devicesStatus_, "pairingFile") + "\"");
            break;
        case DevicesAct::ShowScript:
            shell_->ui().clipboard().set(arg + ":" + std::to_string(devicesPanel_.line()));
            shown(reveal_in_file_manager(projectDir_ + "/" + arg));
            break;
        case DevicesAct::Shot: {
            const Json status = devices_.status();
            if (const Json* d = entry_of(status, "devices", "id", arg)) {
                const auto id = d->find("id");
                devices_.screenshot(id->get<int>(), text_of(*d, "name"), projectDir_);
            } else {
                notify("editor.devices.say.thatDeviceIsNotConnected"_k, 1);
            }
            break;
        }
        case DevicesAct::DeviceLog: {
            LogQuery query = log_panel().query();
            query.category = "device";
            log_panel().set_query(query);
            console_views().view = ConsoleView::Log;
            showConsole_ = true;
            pendingFocus_ = "Console";
            break;
        }
        case DevicesAct::Run: {
            const Json attached = devices_.attached();
            if (const Json* a = entry_of(attached, "devices", "id", arg)) {
                DeployOptions o;
                o.build.projectDir = projectDir_;
                o.platform = text_of(*a, "platform");
                o.device = arg;
                o.lan = devicesLan_;
                devicesLast_.reset();
                devices_.deploy(std::move(o), text_of(*a, "name"));
            } else {
                notify("editor.devices.say.thatDeviceIsNotAttached"_k, 1);
            }
            break;
        }
        case DevicesAct::Cancel: devices_.cancel_deploy(); break;
        case DevicesAct::CopyError:
            if (devicesLast_) shell_->ui().clipboard().set(devicesLast_->error + "\n" + devicesLast_->hint);
            break;
        case DevicesAct::SaveScene: save_scene_now(); break;
        case DevicesAct::PhoneStart: {
            ServeWebOptions o;
            o.projectDir = projectDir_;
            o.lan = true;
            o.playerBinary = phonePlayer_;
            o.allowPlayerMismatch = phoneAllowMismatch_;
            phoneError_.clear();
            phoneHint_.clear();
            phone_.start(o);
            break;
        }
        case DevicesAct::PhoneStop: phone_.stop(); break;
        case DevicesAct::PhoneSetup: open_setup_window(); break;
        case DevicesAct::PhoneAddress:
            phoneUrlIndex_ = static_cast<std::size_t>(std::max(0, devicesPanel_.line()));
            break;
        case DevicesAct::PhoneCopy:
            shell_->ui().clipboard().set(phone_qr_url(devices_.query_web(), phoneUrlIndex_));
            break;
        case DevicesAct::PhoneOpen: shown(open_url(devices_.query_web().localUrl)); break;
    }
    devicesSeen_.clear();  // the next look builds the panel again
    shell_->ui().invalidate();
}

}  // namespace fa::editor
