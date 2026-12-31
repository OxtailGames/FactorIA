#include "devices_panel.h"

#include "editor_strings.h"

#include <algorithm>
#include <cmath>
#include <memory>

#include "fa/toolui/canvas.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "panel_parts.h"
#include "phone_model.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;
using toolui::Text;

namespace {

constexpr float kOutputHeight = 140.0f;  // of the run's output, logical units
// Of the QR code with its quiet zone, logical units: with what is beside it, it is whole in the dock of a 1024x642 window.
constexpr float kCodeSide = 200.0f;
constexpr float kBesideWidth = 200.0f;  // the least room beside the code, else what goes there is under it
constexpr int kQuietModules = 4;        // the spec's minimum of white around a code: a phone camera needs it
constexpr std::size_t kShownWarnings = 3;
constexpr std::size_t kShownNotSent = 10;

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

// What a device says as one line of text.
std::string said_by(const Json& value) { return value.is_string() ? value.get<std::string>() : value.dump(); }

// An id of a device as a key of a widget: a '/' would make it two.
std::string key_of(std::string_view prefix, std::string_view id) {
    std::string out(prefix);
    out += id;
    std::replace(out.begin(), out.end(), '/', '_');
    return out;
}

// "host:port" of an address of the server: the rest of it is the access code.
std::string host_of(const std::string& url) {
    const std::size_t scheme = url.find("://");
    const std::size_t from = scheme == std::string::npos ? 0 : scheme + 3;
    return url.substr(from, url.find('/', from) - from);
}

std::string id_of(toolui::Ui& ui, toolui::NodeIndex node) {
    return node == toolui::kNoNode ? std::string() : std::string(ui.node(node).id);
}

toolui::Layout block_layout() {
    toolui::Layout layout;
    layout.gap = toolui::Space::X4;
    layout.shrink = 0.0f;
    return layout;
}

// A wrapped line in a colour of the theme. Its id.
std::string note(toolui::Ui& ui, std::string_view key, const Text& text, toolui::ColorRole ink,
                 const Text& tooltip = {}) {
    toolui::NodeDesc desc;
    desc.kind = "label";
    desc.role = toolui::Role::Text;
    desc.text = text;
    desc.tooltip = tooltip;
    if (!tooltip.empty()) desc.input.hover = true;
    desc.look.tabular = true;
    desc.look.wrap = true;
    desc.decor.ink = ink;
    desc.layout.shrink = 0.0f;
    return id_of(ui, ui.leaf(key, desc));
}

std::string dim(toolui::Ui& ui, std::string_view key, const Text& text, const Text& tooltip = {}) {
    return note(ui, key, text, toolui::ColorRole::TextDim, tooltip);
}
std::string plain(toolui::Ui& ui, std::string_view key, const Text& text, const Text& tooltip = {}) {
    return note(ui, key, text, toolui::ColorRole::Text, tooltip);
}
std::string bad(toolui::Ui& ui, std::string_view key, const Text& text) {
    return note(ui, key, text, toolui::ColorRole::Danger);
}
std::string good(toolui::Ui& ui, std::string_view key, const Text& text) {
    return note(ui, key, text, toolui::ColorRole::Ok);
}

}  // namespace

bool DevicesPanel::press(toolui::Ui& ui, std::string name, std::string_view key, const Text& label, bool enabled,
                         const Text& reason, const Text& tip) {
    toolui::ButtonProps props;
    props.name = label;
    props.enabled = enabled;
    props.reason = reason;
    props.tooltip = tip;
    const toolui::ToggleResult button = toolui::button(ui, key, props);
    mark(std::move(name), id_of(ui, button.node));
    return button.clicked;
}

void DevicesPanel::reset() {
    joined_.clear();
    joinedRevision_ = 0;
    qr_.reset();
    qrUrl_.clear();
    showPhone_ = 0;
    outputAtEnd_ = true;
}

void DevicesPanel::declare(toolui::Ui& ui, const DevicesViewState& view) {
    nodes_.clear();
    outputId_.clear();
    codeId_.clear();
    phoneId_.clear();
    servingId_.clear();
    toolui::Layout body = panel_filling();
    body.padding(toolui::Space::X8);
    body.gap = toolui::Space::X6;
    bodyId_ = id_of(ui, ui.scroll("body", body));
    if (!view.hasProject) {
        panel_note(ui, "noProject", "editor.devicesPanel.noProject"_k);
        ui.close();
        return;
    }
    declare_live(ui, view);
    declare_linked(ui, view);
    declare_attached(ui, view);
    declare_run(ui, view);
    toolui::separator(ui, "split");
    declare_phone(ui, view);
    ui.close();
}

void DevicesPanel::declare_live(toolui::Ui& ui, const DevicesViewState& view) {
    static const Json empty = Json::object();
    const Json& status = view.status ? *view.status : empty;
    const bool running = flag_of(status, "running");
    // The run that goes on reaches this server: it is not stopped or moved under it, whoever started it.
    const bool busy = view.deploying || view.deployElsewhere;
    const bool free = !view.changingLive && !busy;
    const Text why = view.changingLive ? Text("editor.devicesPanel.working"_k) : Text("editor.devicesPanel.busy"_k);

    ui.column("live", block_layout());
    toolui::heading(ui, "name", {.text = "editor.devicesPanel.live"_k});
    ui.row("go", panel_wrapping_row());
    if (press(ui, "dev:start", "start",
              running ? Text("editor.devicesPanel.stopLive"_k) : Text("editor.devicesPanel.startLive"_k), free, why,
              "editor.devicesPanel.liveTip"_k))
        act(DevicesAct::LiveToggle);
    toolui::CheckboxProps lan;
    lan.name = "editor.devicesPanel.lan"_k;
    lan.value = view.lan ? toolui::CheckState::On : toolui::CheckState::Off;
    lan.tooltip = "editor.devicesPanel.lanTip"_k;
    lan.enabled = free;
    lan.reason = why;
    const toolui::CheckResult box = toolui::checkbox(ui, "lan", lan);
    mark("dev:lan", id_of(ui, box.node));
    if (box.changed) act(DevicesAct::Lan, box.checked ? "1" : "0");
    ui.close();
    if (view.lan) plain(ui, "warning", "editor.devicesPanel.lanWarning"_k);
    if (view.deployElsewhere) dim(ui, "elsewhere", "editor.devicesPanel.elsewhere"_k);
    if (view.changingLive)
        dim(ui, "state", "editor.devicesPanel.working"_k);
    else if (!view.liveError.empty())
        bad(ui, "state", literal_text(view.liveError));
    else if (running)
        good(ui, "state",
             Text("editor.devicesPanel.liveOn"_k, Json{{"port", std::to_string(number_of(status, "port"))}}));
    else
        dim(ui, "state", "editor.devicesPanel.liveOff"_k);
    if (running) {
        ui.row("desktop", panel_wrapping_row());
        if (press(ui, "dev:desktop-command", "copy", "editor.devicesPanel.desktopCommand"_k, true, {},
                  "editor.devicesPanel.desktopCommandTip"_k))
            act(DevicesAct::CopyDesktopCommand);
        ui.close();
    }
    if (flag_of(status, "restartNeeded")) plain(ui, "restart", "editor.devicesPanel.restart"_k);
    if (const Json& notSent = list_of(status, "notSent"); !notSent.empty()) {
        std::string which;
        for (std::size_t i = 0; i < notSent.size() && i < kShownNotSent; ++i)
            which += (which.empty() ? "" : "\n") + text_of(notSent[i], "path") + ": " + text_of(notSent[i], "reason");
        plain(ui, "notSent", Text("editor.devicesPanel.notSent"_k, Json{{"count", std::to_string(notSent.size())}}),
              literal_text(std::move(which)));
    }
    std::size_t n = 0;
    for (const Json& p : list_of(status, "problems"))
        bad(ui, "problem" + std::to_string(n++), literal_text(said_by(p)));
    ui.close();
}

void DevicesPanel::declare_linked(toolui::Ui& ui, const DevicesViewState& view) {
    static const Json empty = Json::object();
    const Json& linked = list_of(view.status ? *view.status : empty, "devices");
    ui.column("linked", block_layout());
    toolui::heading(ui, "name", {.text = "editor.devicesPanel.connected"_k});
    if (linked.empty()) dim(ui, "none", "editor.devicesPanel.noneConnected"_k);
    for (const Json& d : linked) {
        const std::string id = std::to_string(number_of(d, "id"));
        const std::string name = text_of(d, "name");
        ui.column("c" + id, block_layout());
        ui.row("head", panel_wrapping_row());
        toolui::label(ui, "device", {.text = literal_text(name + " (" + text_of(d, "platform") + ")")});
        const bool upToDate = text_of(d, "state") == "upToDate";
        toolui::BadgeProps badge;
        badge.text = upToDate ? Text("editor.devicesPanel.upToDate"_k) : Text("editor.devicesPanel.sending"_k);
        badge.tone = upToDate ? toolui::Tone::Success : toolui::Tone::Warning;
        toolui::badge(ui, "state", badge);
        if (press(ui, "dev:shot:" + id, "shot", "editor.devicesPanel.screenshot"_k, !view.takingShot,
                  "editor.devicesPanel.screenshotReason"_k, "editor.devicesPanel.screenshotTip"_k))
            act(DevicesAct::Shot, id);
        ui.close();
        if (const auto r = d.find("lastResult"); r != d.end() && r->is_object()) {
            std::string said = ui.strings().resolve(
                Text("editor.devicesPanel.lastChange"_k, Json{{"files", std::to_string(number_of(*r, "files"))}}));
            if (const std::string scene = text_of(*r, "scene"); !scene.empty())
                said += ui.strings().resolve(Text("editor.devicesPanel.lastScene"_k, Json{{"scene", scene}}));
            if (const std::string reason = text_of(*r, "reason"); !reason.empty()) said += ": " + reason;
            dim(ui, "last", literal_text(std::move(said)));
        }
        const Json& errors = list_of(d, "scriptErrors");
        if (!errors.empty()) bad(ui, "errors", "editor.devicesPanel.scriptErrors"_k);
        std::size_t n = 0;
        for (const Json& e : errors) {
            const std::string file = text_of(e, "file");
            const long long at = number_of(e, "line");
            const std::string where = file + ":" + std::to_string(at);
            toolui::LabelProps row;
            row.text = literal_text(where + ": " + text_of(e, "message"));
            row.link = row.wrap = true;
            row.tooltip = Text("editor.devicesPanel.errorTip"_k, Json{{"manager", view.fileManager}, {"where", where}});
            row.layout.shrink = 0.0f;
            const toolui::WidgetResult pressed = toolui::label(ui, "e" + std::to_string(n), row);
            mark("dev:error:" + id + ":" + std::to_string(n), id_of(ui, pressed.node));
            if (pressed.clicked)
                act(DevicesAct::ShowScript, file, static_cast<int>(std::clamp<long long>(at, 0, 100000000)));
            ++n;
        }
        ui.close();
    }
    ui.row("log", panel_wrapping_row());
    if (press(ui, "dev:log", "log", "editor.devicesPanel.log"_k, true, {}, "editor.devicesPanel.logTip"_k))
        act(DevicesAct::DeviceLog);
    ui.close();
    ui.close();
}

void DevicesPanel::declare_attached(toolui::Ui& ui, const DevicesViewState& view) {
    static const Json empty = Json::object();
    const Json& attached = view.attached ? *view.attached : empty;
    const Json& linked = list_of(view.status ? *view.status : empty, "devices");
    const Json& found = list_of(attached, "devices");
    ui.column("attached", block_layout());
    toolui::heading(ui, "name", {.text = "editor.devicesPanel.attached"_k});
    if (!attached.contains("devices"))
        dim(ui, "looking", "editor.devicesPanel.looking"_k);
    else if (found.empty())
        dim(ui, "none", "editor.devicesPanel.noneAttached"_k);
    std::vector<std::string> keys;
    for (const Json& a : found) {
        const std::string id = text_of(a, "id"), name = text_of(a, "name"), state = text_of(a, "state"),
                          kind = text_of(a, "kind"), platform = text_of(a, "platform");
        const bool isLinked =
            std::any_of(linked.begin(), linked.end(), [&](const Json& d) { return text_of(d, "ref") == id; });
        const bool needsLan = platform == "ios" && kind == "device" && !view.lan;
        std::string key = key_of("d", id);
        while (std::find(keys.begin(), keys.end(), key) != keys.end()) key += '+';  // two that say the same id
        keys.push_back(key);
        ui.row(key, panel_wrapping_row());
        const bool ready = state == "ready";
        const Text reason = view.deploying      ? Text("editor.devicesPanel.busy"_k)
                            : view.changingLive ? Text("editor.devicesPanel.working"_k)
                            : !ready            ? Text("editor.devicesPanel.notReady"_k)
                                                : Text("editor.devicesPanel.needsLan"_k);
        const Text tip = needsLan ? Text("editor.devicesPanel.needsLan"_k)
                                  : Text("editor.devicesPanel.runTip"_k, Json{{"device", name}});
        if (press(ui, "dev:run:" + id, "run",
                  isLinked ? Text("editor.devicesPanel.runAgain"_k) : Text("editor.devicesPanel.run"_k),
                  !view.deploying && !view.changingLive && ready && !needsLan, reason, tip))
            act(DevicesAct::Run, id);
        std::string said = name + " (" + platform + " " + kind + ")";
        if (!ready)
            said += ": " + (state == "noPermissions"
                                ? std::string(ui.strings().resolve("editor.devicesPanel.noPermissions"_k))
                                : state);
        toolui::label(ui, "device", {.text = literal_text(std::move(said))});
        ui.close();
    }
    std::size_t n = 0;
    for (const Json& p : list_of(attached, "problems"))
        plain(ui, "problem" + std::to_string(n++), literal_text(said_by(p)));
    ui.close();
}

void DevicesPanel::declare_run(toolui::Ui& ui, const DevicesViewState& view) {
    ui.column("run", block_layout());
    if (view.deploying) {
        toolui::heading(ui, "name", {.text = "editor.devicesPanel.running"_k});
        ui.row("spinRow", panel_wrapping_row());
        toolui::busy(
            ui, "spin",
            {.name = Text("editor.devicesPanel.runningOn"_k, Json{{"device", view.deployingName}}), .showName = true});
        ui.close();
        ui.row("cancelRow", panel_wrapping_row());
        if (press(ui, "dev:cancel", "cancel", "editor.devicesPanel.cancel"_k, true, {},
                  "editor.devicesPanel.cancelTip"_k))
            act(DevicesAct::Cancel);
        ui.close();
    } else if (view.last) {
        const DeployOutcome& done = *view.last;
        toolui::heading(ui, "name", {.text = "editor.devicesPanel.lastRun"_k});
        if (done.ok) {
            good(ui, "done", Text("editor.devicesPanel.runOk"_k, Json{{"device", done.device}}));
            std::size_t n = 0;
            for (const Json& w : list_of(done.result, "warnings"))
                plain(ui, "warned" + std::to_string(n++), literal_text(said_by(w)));
        } else if (done.cancelled) {
            dim(ui, "cancelled", Text("editor.devicesPanel.runCancelled"_k, Json{{"device", done.device}}));
        } else {
            bad(ui, "failed", literal_text(done.error));
            if (!done.hint.empty())
                plain(ui, "hint", Text("editor.devicesPanel.howToFix"_k, Json{{"hint", done.hint}}));
            ui.row("after", panel_wrapping_row());
            if (press(ui, "dev:copy-error", "copy", "editor.devicesPanel.copyError"_k)) act(DevicesAct::CopyError);
            ui.close();
        }
    }
    if (view.lines && !view.lines->empty()) {
        toolui::section(ui, "output", {.name = "editor.devicesPanel.output"_k, .defaultOpen = false}, [&] {
            if (view.linesRevision != joinedRevision_ || joined_.empty()) {
                joinedRevision_ = view.linesRevision;
                joined_.clear();
                for (const std::string& l : *view.lines) joined_ += l + '\n';
                joined_.pop_back();
                outputMoved_ = true;
            }
            toolui::Layout area;
            area.height = kOutputHeight;
            area.shrink = 0.0f;
            outputId_ = id_of(ui, ui.scroll("lines", area, "editor.devicesPanel.output"_k));
            toolui::LabelProps text;
            text.text = literal_text(joined_);
            text.wrap = text.selectable = true;
            text.font = toolui::FontStep::Small;
            text.layout.shrink = 0.0f;
            toolui::label(ui, "text", text);
            ui.close();
        });
    }
    ui.close();
}

void DevicesPanel::declare_phone(toolui::Ui& ui, const DevicesViewState& view) {
    phoneId_ = id_of(ui, ui.column("phone", block_layout()));
    toolui::heading(ui, "name", {.text = "editor.devicesPanel.phone"_k});
    dim(ui, "intro", Text("editor.devicesPanel.phoneIntro"_k, Json{{"project", view.projectName}}));
    if (view.sceneUnsaved) {
        plain(ui, "unsaved", "editor.devicesPanel.unsavedScene"_k);
        ui.row("save", panel_wrapping_row());
        if (press(ui, "dev:phone:save-scene", "scene", "editor.devicesPanel.saveScene"_k, view.canSaveScene,
                  "editor.devicesPanel.saveSceneReason"_k))
            act(DevicesAct::SaveScene);
        ui.close();
    }
    if (!view.web.running) declare_server_button(ui, view);
    if (!view.phoneError.empty()) {
        bad(ui, "error", literal_text(view.phoneError));
        if (!view.phoneHint.empty()) plain(ui, "errorHint", literal_text(view.phoneHint));
        // The web player is not installed: the Set up this computer page installs it.
        if (view.phoneHint.find("setup players") != std::string::npos) {
            ui.row("setupRow", panel_wrapping_row());
            if (press(ui, "dev:phone:setup", "setup", "editor.devicesPanel.setup"_k, true, {},
                      "editor.devicesPanel.setupTip"_k))
                act(DevicesAct::PhoneSetup);
            ui.close();
        }
    }
    if (view.web.running)
        declare_serving(ui, view);
    else {
        qr_.reset();
        qrUrl_.clear();
    }
    const toolui::SectionResult help = toolui::section(ui, "help", {.name = "editor.devicesPanel.help"_k}, [&] {
        std::size_t n = 0;
        for (const std::string& line : phone_help_lines()) {
            // Tooling's own lines, which the command line prints in English too.
            const std::string id = std::to_string(n++);
            const toolui::Text about = described(ui.strings(), "phoneHelp", id, line);
            plain(ui, "help" + id, literal_text("- " + ui.strings().resolve(about)));
        }
    });
    mark("dev:phone:help", id_of(ui, help.node));
    ui.close();
}

// Start, or Stop once it serves, and what the server is at.
void DevicesPanel::declare_server_button(toolui::Ui& ui, const DevicesViewState& view) {
    ui.row("go", panel_wrapping_row());
    if (!view.web.running) {
        if (press(ui, "dev:phone:start", "start", "editor.devicesPanel.start"_k, !view.phoneBusy,
                  "editor.devicesPanel.working"_k, "editor.devicesPanel.startTip"_k))
            act(DevicesAct::PhoneStart);
    } else if (press(ui, "dev:phone:stop", "stop", "editor.devicesPanel.stop"_k, !view.phoneBusy,
                     "editor.devicesPanel.working"_k, "editor.devicesPanel.stopTip"_k)) {
        act(DevicesAct::PhoneStop);
    }
    if (view.phoneBusy)
        toolui::busy(
            ui, "busy",
            {.name = view.web.running ? Text("editor.devicesPanel.stopping"_k) : Text("editor.devicesPanel.starting"_k),
             .showName = true});
    ui.close();
}

void DevicesPanel::declare_serving(toolui::Ui& ui, const DevicesViewState& view) {
    const ServeWebStatus& web = view.web;
    const std::size_t index = web.lanUrls.empty() ? 0 : std::min(view.urlIndex, web.lanUrls.size() - 1);
    const std::string url = phone_qr_url(web, index);
    if (url != qrUrl_) {  // encoded once per address
        qrUrl_ = url;
        qr_.reset();
        if (!url.empty()) {
            auto code = qr_encode(url, QrEcc::Medium);
            if (code.ok()) qr_ = std::move(*code);
        }
    }
    // The code beside the rest where the panel is wide, above it where it is not.
    toolui::Layout around = panel_wrapping_row();
    around.align = toolui::Align::Start;
    around.gap = toolui::Space::X8;
    servingId_ = id_of(ui, ui.row("serving", around));
    if (qr_) declare_code(ui);
    toolui::Layout beside = block_layout();
    beside.width = kBesideWidth;
    beside.grow = beside.shrink = 1.0f;
    beside.minWidth = 0.0f;
    ui.column("beside", beside);
    const toolui::ColorRole ink = web.state == "failed"      ? toolui::ColorRole::Danger
                                  : web.state == "exporting" ? toolui::ColorRole::TextDim
                                                             : toolui::ColorRole::Ok;
    mark("dev:phone:state", note(ui, "state", literal_text(phone_state_line(web)), ink));
    if (web.state == "failed" && !web.hint.empty()) plain(ui, "failedHint", literal_text(web.hint));
    declare_server_button(ui, view);  // beside the code, where Stop is at hand with it
    if (web.lanUrls.size() > 1) {
        std::vector<toolui::DropOption> options;
        options.reserve(web.lanUrls.size());
        for (std::size_t i = 0; i < web.lanUrls.size(); ++i)
            options.push_back({.key = std::to_string(i), .name = literal_text(host_of(web.lanUrls[i]))});
        toolui::DropDownProps props;
        props.name = "editor.devicesPanel.network"_k;
        props.options = options;
        props.value = std::to_string(index);
        props.tooltip = "editor.devicesPanel.networkTip"_k;
        const toolui::DropDownResult chosen = toolui::drop_down(ui, "address", props);
        mark("dev:phone:address", id_of(ui, chosen.node));
        if (chosen.changed)
            for (std::size_t i = 0; i < web.lanUrls.size(); ++i)
                if (chosen.value == std::to_string(i)) act(DevicesAct::PhoneAddress, {}, static_cast<int>(i));
    }
    if (qr_) {
        // The address carries the access code of the server: for the person's eyes, not an agent's.
        toolui::NodeDesc address;
        address.kind = "label";
        address.role = toolui::Role::Text;
        address.name = "editor.devicesPanel.address"_k;
        address.text = literal_text(url);
        address.secret = true;
        address.look.wrap = true;
        address.layout.shrink = 0.0f;
        mark("dev:phone:url", id_of(ui, ui.leaf("url", address)));
    } else {
        mark("dev:phone:no-lan", plain(ui, "noLan", "editor.devicesPanel.noLan"_k));
    }
    ui.row("open", panel_wrapping_row());
    if (qr_ && press(ui, "dev:phone:copy", "copy", "editor.devicesPanel.copyAddress"_k, true, {},
                     "editor.devicesPanel.copyAddressTip"_k))
        act(DevicesAct::PhoneCopy);
    if (press(ui, "dev:phone:open", "open", "editor.devicesPanel.openHere"_k, true, {},
              "editor.devicesPanel.openHereTip"_k))
        act(DevicesAct::PhoneOpen);
    ui.close();
    // After the address and its buttons, which a long list of warnings must not push away: a few lines, the rest folded.
    for (std::size_t i = 0; i < web.warnings.size() && i < kShownWarnings; ++i)
        plain(ui, "warning" + std::to_string(i), literal_text(web.warnings[i]));
    if (web.warnings.size() > kShownWarnings) {
        std::string rest;
        for (std::size_t i = kShownWarnings; i < web.warnings.size(); ++i)
            rest += (rest.empty() ? "" : "\n") + web.warnings[i];
        mark("dev:phone:warnings_folded",
             plain(ui, "more", "editor.devicesPanel.moreWarnings"_k, literal_text(std::move(rest))));
    }
    mark("dev:phone:stats",
         dim(ui, "stats",
             Text("editor.devicesPanel.stats"_k,
                  Json{{"files", std::to_string(web.requests)}, {"lines", std::to_string(web.phoneLogLines)}})));
    ui.close();
    ui.close();
}

// The code as boxes of a canvas: black on white whatever the theme, with whole pixels per module so no edge blurs.
void DevicesPanel::declare_code(toolui::Ui& ui) {
    const float wanted = std::round(kCodeSide * ui.scale());
    float side = wanted;
    // The size the node got last time, when the layout rounded it another way.
    if (const toolui::Node* before = codeId_.empty() ? nullptr : ui.find(codeId_))
        if (before->rect.w > 0.0f) side = before->rect.w;
    const int modules = qr_->size + 2 * kQuietModules;
    const float px = std::max(1.0f, std::floor(side / static_cast<float>(modules)));
    const float origin = std::floor((side - px * static_cast<float>(modules)) * 0.5f);

    auto canvas = std::make_shared<toolui::Canvas>();
    canvas->width = canvas->height = side;
    canvas->under.push_back({Rect{0.0f, 0.0f, side, side}, Color::white(), 0.0f});
    for (int y = 0; y < qr_->size; ++y) {
        for (int x = 0; x < qr_->size;) {  // a run of dark modules is one box
            if (!qr_->dark(x, y)) {
                ++x;
                continue;
            }
            int end = x;
            while (end < qr_->size && qr_->dark(end, y)) ++end;
            canvas->over.push_back(
                {Rect{origin + px * static_cast<float>(x + kQuietModules),
                      origin + px * static_cast<float>(y + kQuietModules), px * static_cast<float>(end - x), px},
                 Color::hex(0x000000), 0.0f});
            x = end;
        }
    }
    toolui::NodeDesc desc;
    desc.kind = "qr";
    desc.role = toolui::Role::Text;
    desc.name = "editor.devicesPanel.code"_k;
    desc.tooltip = "editor.devicesPanel.codeTip"_k;
    desc.input.hover = true;
    desc.secret = true;
    desc.canvas = std::move(canvas);
    desc.layout.width = desc.layout.height = kCodeSide;
    desc.layout.shrink = 0.0f;
    codeId_ = id_of(ui, ui.leaf("code", desc));
    mark("dev:phone:qr", codeId_);
}

void DevicesPanel::after_layout(toolui::Ui& ui) {
    if (!outputId_.empty()) {
        if (const toolui::Node* area = ui.find(outputId_)) {
            // It follows the last line, unless the user scrolled up to read.
            if (outputMoved_ && outputAtEnd_) {
                ui.set_scroll(outputId_, {0.0f, float(1 << 20)});  // the end: kept inside the content
                ui.invalidate();                                   // laid out again before the next look at where it is
                outputMoved_ = false;
            } else {
                outputAtEnd_ = area->scroll.y + area->rect.h >= area->contentSize.y - 4.0f;
            }
        }
    }
    if (showPhone_ > 0 && !phoneId_.empty() && !bodyId_.empty()) {
        const toolui::Node* body = ui.find(bodyId_);
        // The code and what goes with it once it serves; until then the part's heading.
        const toolui::Node* phone = ui.find(servingId_.empty() ? phoneId_ : servingId_);
        if (body && phone && body->rect.h > 0.0f) {
            // Where the node is, is pixels; a scroll offset is logical units.
            const float down = std::max(0.0f, body->scroll.y + phone->rect.y - body->rect.y);
            ui.set_scroll(bodyId_, {0.0f, down / ui.scale()});
            ui.invalidate();
            --showPhone_;
        }
    }
}

}  // namespace fa::editor
