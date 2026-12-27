// The Devices panel (Panels > Devices, docs/EDITOR.md): project.live on and off, the linked and the attached devices with
// their last result and script errors, and "Run on this device". The logic is devices_model.h.
#include <algorithm>
#include <cmath>
#include <filesystem>

#include "editor_internal.h"
#include "log_panel.h"
#include "log_views.h"

namespace fa::editor {

namespace {

// A key of an object as text ("" when it is not there or not a string).
std::string text_of(const Json& object, const char* key) {
    if (!object.is_object()) return {};
    const auto it = object.find(key);
    return it != object.end() && it->is_string() ? it->get<std::string>() : std::string();
}

const Json& list_of(const Json& object, const char* key) {
    static const Json empty = Json::array();
    if (!object.is_object()) return empty;
    const auto it = object.find(key);
    return it != object.end() && it->is_array() ? *it : empty;
}

bool flag_of(const Json& object, const char* key) {
    if (!object.is_object()) return false;
    const auto it = object.find(key);
    return it != object.end() && it->is_boolean() && it->get<bool>();
}

long long number_of(const Json& object, const char* key) {
    if (!object.is_object()) return 0;
    const auto it = object.find(key);
    return it != object.end() && it->is_number_integer() ? it->get<long long>() : 0;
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
}

void Editor::draw_devices_panel() {
    devices_.set_shown(showDevices_ && engine_ != nullptr);
    if (std::optional<DeployOutcome> done = devices_.take_result()) {
        notify(done->ok          ? "Running on " + done->device
               : done->cancelled ? "Run on " + done->device + " cancelled"
                                 : "Run on " + done->device + " failed: " + done->error,
               done->ok          ? 0
               : done->cancelled ? 1
                                 : 2);
        devicesLast_ = std::move(done);
    }
    if (const std::optional<DeviceShot> shot = devices_.take_shot()) {
        if (!shot->error.empty()) {
            notify("No picture of " + shot->device + ": " + shot->error + (shot->hint.empty() ? "" : " " + shot->hint),
                   2);
        } else {
            const std::string why =
                devices_.show_picture ? devices_.show_picture(shot->path) : open_picture(shot->path);
            notify(why.empty() ? "Picture of " + shot->device + " saved to " + shot->path : why, why.empty() ? 0 : 1);
        }
    }
    if (!showDevices_ || !engine_) return;
    const ImGuiViewport* vp = ImGui::GetMainViewport();
    ImGui::SetNextWindowPos(ImVec2(vp->WorkPos.x + vp->WorkSize.x * 0.5f, vp->WorkPos.y + vp->WorkSize.y * 0.5f),
                            ImGuiCond_FirstUseEver, ImVec2(0.5f, 0.5f));
    if (!begin_panel("devices", "Devices")) {
        ImGui::End();
        return;
    }
    ImGui::PushTextWrapPos(0.0f);
    const Json status = devices_.status();
    const Json attached = devices_.attached();
    const bool running = flag_of(status, "running");
    const bool changing = devices_.changing_live();

    // ---- live updates
    // The run that goes on reaches this server: it is not stopped or moved under it, whoever started it (this panel, or
    // a devices.deploy of the editor's AI).
    const bool deployBusy = devices_.deploying() || deploy_running();
    ImGui::BeginDisabled(changing || deployBusy);
    if (ImGui::Button(running ? "Stop live updates" : "Start live updates")) {
        if (running)
            devices_.stop_live();
        else
            devices_.start_live(projectDir_, devicesLan_);
    }
    ImGui::EndDisabled();
    at_track("devices:start");
    ImGui::SetItemTooltip("project.live: scripts, scenes and assets you save reach the games that are connected");
    ImGui::SameLine();
    if (running) devicesLan_ = flag_of(status, "lan");
    ImGui::BeginDisabled(changing || deployBusy);
    if (ImGui::Checkbox("Network (LAN)", &devicesLan_) && running) devices_.start_live(projectDir_, devicesLan_);
    ImGui::EndDisabled();
    at_track("devices:lan");
    ImGui::SetItemTooltip("Let devices connect over Wi-Fi: an iPhone needs it, an Android phone on a cable does not");
    if (devicesLan_)
        ImGui::TextColored(kStatusWarn,
                           "Whoever holds the pairing file can read the project's files over the network, and the "
                           "traffic is not encrypted: use a network you trust.");
    if (deployBusy && !devices_.deploying()) ImGui::TextDisabled("A devices.deploy started elsewhere is running.");
    if (changing)
        ImGui::TextDisabled("Working...");
    else if (const std::string why = devices_.live_error(); !why.empty())
        ImGui::TextColored(kStatusFailed, "%s", why.c_str());
    else if (running)
        ImGui::TextColored(kStatusReady, "Live on port %lld.", number_of(status, "port"));
    else
        ImGui::TextDisabled("Off. \"Run on this device\" turns it on.");
    if (running) {
        const std::string pairing = text_of(status, "pairingFile");
        if (ImGui::SmallButton("Copy desktop command")) {
            const std::string project = fa::fs::path_to_utf8(std::filesystem::path(projectDir_));
            ImGui::SetClipboardText(("factoria_player_dev \"" + project + "\" --live \"" + pairing + "\"").c_str());
        }
        ImGui::SetItemTooltip("Runs the game in a second window of this computer, linked like a device");
    }
    if (flag_of(status, "restartNeeded"))
        ImGui::TextColored(kStatusWarn, "factoria.json changed: run the game again for it to apply.");
    if (const Json& notSent = list_of(status, "notSent"); !notSent.empty()) {
        ImGui::TextColored(kStatusWarn, "%zu changed assets do not reach a linked device.", notSent.size());
        if (ImGui::IsItemHovered() && ImGui::BeginTooltip()) {
            for (std::size_t i = 0; i < notSent.size() && i < 10; ++i)
                ImGui::TextUnformatted((text_of(notSent[i], "path") + ": " + text_of(notSent[i], "reason")).c_str());
            ImGui::EndTooltip();
        }
    }
    for (const Json& p : list_of(status, "problems"))
        ImGui::TextColored(kStatusFailed, "%s", p.is_string() ? p.get<std::string>().c_str() : p.dump().c_str());

    // ---- linked devices
    ImGui::SeparatorText("Connected");
    const Json& linked = list_of(status, "devices");
    if (linked.empty()) ImGui::TextDisabled("No game is connected.");
    int row = 0;
    for (const Json& d : linked) {
        ImGui::PushID(row++);
        const std::string state = text_of(d, "state");
        ImGui::Text("%s (%s)", text_of(d, "name").c_str(), text_of(d, "platform").c_str());
        ImGui::SameLine();
        ImGui::TextColored(state == "upToDate" ? kStatusReady : kStatusWarn, "%s",
                           state == "upToDate" ? "up to date" : "sending");
        ImGui::SameLine();
        const int id = static_cast<int>(number_of(d, "id"));
        ImGui::BeginDisabled(devices_.taking_screenshot());
        if (ImGui::SmallButton("Screenshot")) devices_.screenshot(id, text_of(d, "name"), projectDir_);
        ImGui::EndDisabled();
        at_track("devices:shot:" + std::to_string(id));
        ImGui::SetItemTooltip("Takes the picture of the game on this device and opens it");
        if (const auto r = d.find("lastResult"); r != d.end() && r->is_object()) {
            const std::string scene = text_of(*r, "scene");
            const std::string reason = text_of(*r, "reason");
            ImGui::TextDisabled("Last change: %lld files%s%s%s%s", number_of(*r, "files"),
                                scene.empty() ? "" : ", scene ", scene.c_str(), reason.empty() ? "" : ": ",
                                reason.c_str());
        }
        int line = 0;
        for (const Json& e : list_of(d, "scriptErrors")) {
            ImGui::PushID(line++);
            const std::string file = text_of(e, "file");
            const std::string where = file + ":" + std::to_string(number_of(e, "line"));
            const std::string label = where + ": " + text_of(e, "message");
            ImGui::PushStyleColor(ImGuiCol_Text, kStatusFailed);
            ImGui::Bullet();
            if (ImGui::Selectable(
                    "##error", false, 0,
                    ImVec2(0,
                           ImGui::CalcTextSize(label.c_str(), nullptr, false, ImGui::GetContentRegionAvail().x).y))) {
                ImGui::SetClipboardText(where.c_str());
                const std::string full = fa::fs::path_to_utf8(std::filesystem::path(projectDir_)) + "/" + file;
                if (std::string why = reveal_in_file_manager(full); !why.empty()) notify(why, 1);
            }
            ImGui::SetItemTooltip("Shows the script in %s and copies %s", file_manager_name(), where.c_str());
            ImGui::SameLine();
            ImGui::TextUnformatted(label.c_str());
            ImGui::PopStyleColor();
            ImGui::PopID();
        }
        ImGui::PopID();
    }
    if (ImGui::SmallButton("Device log")) {
        LogQuery query = log_panel().query();
        query.category = "device";
        log_panel().set_query(query);
        console_views().view = ConsoleView::Log;
        showConsole_ = true;
        pendingFocus_ = "Console";
    }
    at_track("devices:log");
    ImGui::SetItemTooltip("Shows the Console filtered to what the connected games log (category \"device\")");

    // ---- attached devices
    ImGui::SeparatorText("Attached to this computer");
    const Json& found = list_of(attached, "devices");
    if (!attached.contains("devices"))
        ImGui::TextDisabled("Looking...");
    else if (found.empty())
        ImGui::TextWrapped("Nothing found. Connect a phone with USB debugging on (Android) or one that trusts this "
                           "computer (iPhone), or start an emulator or a simulator.");
    row = 1000;
    for (const Json& a : found) {
        const std::string id = text_of(a, "id");
        const bool isLinked =
            std::any_of(linked.begin(), linked.end(), [&](const Json& d) { return text_of(d, "ref") == id; });
        const std::string name = text_of(a, "name"), state = text_of(a, "state"), kind = text_of(a, "kind");
        const bool needsLan = text_of(a, "platform") == "ios" && kind == "device" && !devicesLan_;
        ImGui::PushID(row++);
        ImGui::BeginDisabled(devices_.deploying() || changing || state != "ready" || needsLan);
        if (ImGui::Button(isLinked ? "Run again" : "Run on this device")) {
            DeployOptions o;
            o.build.projectDir = projectDir_;
            o.platform = text_of(a, "platform");
            o.device = id;
            o.lan = devicesLan_;
            devicesLast_.reset();
            devices_.deploy(std::move(o), name);
        }
        ImGui::EndDisabled();
        at_track("devices:run:" + id);
        if (needsLan)
            ImGui::SetItemTooltip("An iPhone reaches this computer only over the network: check Network (LAN)");
        else
            ImGui::SetItemTooltip("Builds the development app of this project, installs it on %s and launches it",
                                  name.c_str());
        ImGui::SameLine();
        const char* said = state == "ready" ? "" : state == "noPermissions" ? "no permissions" : state.c_str();
        ImGui::Text("%s (%s %s)%s%s", name.c_str(), text_of(a, "platform").c_str(), kind.c_str(),
                    state == "ready" ? "" : ": ", said);
        ImGui::PopID();
    }
    for (const Json& p : list_of(attached, "problems"))
        ImGui::TextColored(kStatusWarn, "%s", p.is_string() ? p.get<std::string>().c_str() : p.dump().c_str());

    // ---- the running or last run
    if (devices_.deploying()) {
        ImGui::SeparatorText("Running on a device");
        const int dots = int(std::fmod(time_ * 3.0, 4.0));
        ImGui::Text("Running on %s%.*s", devices_.deploying_name().c_str(), dots, "...");
        if (ImGui::Button("Cancel")) devices_.cancel_deploy();
        at_track("devices:cancel");
        ImGui::SetItemTooltip("Stops the build or the step that is running");
    } else if (devicesLast_) {
        ImGui::SeparatorText("Last run");
        if (devicesLast_->ok) {
            ImGui::TextColored(kStatusReady, "Running on %s: saved scripts, scenes and assets now reach it.",
                               devicesLast_->device.c_str());
            for (const Json& w : list_of(devicesLast_->result, "warnings"))
                ImGui::TextColored(kStatusWarn, "%s", w.is_string() ? w.get<std::string>().c_str() : w.dump().c_str());
        } else if (devicesLast_->cancelled) {
            ImGui::TextColored(kStatusWarn, "Run on %s cancelled.", devicesLast_->device.c_str());
        } else {
            ImGui::TextColored(kStatusFailed, "%s", devicesLast_->error.c_str());
            if (!devicesLast_->hint.empty()) ImGui::Text("How to fix it: %s", devicesLast_->hint.c_str());
            if (ImGui::SmallButton("Copy error"))
                ImGui::SetClipboardText((devicesLast_->error + "\n" + devicesLast_->hint).c_str());
        }
    }
    if (const std::vector<std::string> lines = devices_.lines(); !lines.empty() && ImGui::TreeNode("Output")) {
        const float h = ImGui::GetTextLineHeightWithSpacing() * 8.0f;
        if (ImGui::BeginChild("##deploylog", ImVec2(0, h), ImGuiChildFlags_Borders,
                              ImGuiWindowFlags_HorizontalScrollbar)) {
            const bool atBottom = ImGui::GetScrollY() >= ImGui::GetScrollMaxY() - 4.0f;
            for (const std::string& l : lines) ImGui::TextUnformatted(l.c_str());
            if (atBottom) ImGui::SetScrollHereY(1.0f);
        }
        ImGui::EndChild();
        ImGui::TreePop();
    }
    ImGui::PopTextWrapPos();
    ImGui::End();
}

}  // namespace fa::editor
