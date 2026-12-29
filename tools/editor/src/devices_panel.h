// The Devices panel on the tools' toolkit (docs/editor/EDITOR_SETUP.md, "Devices" and "Play on Phone"): project.live on
// and off, the linked and the attached devices with their last result and script errors, "Run on this device", and the
// web server that plays the project in a phone's browser. The logic is devices_model.h and phone_model.h; what needs the
// editor (the models, the clipboard, other windows) comes back as the one act of a build.
#pragma once

#include <cstddef>
#include <cstdint>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "devices_model.h"
#include "fa/toolui/tree.h"
#include "fa/tooling/qr.h"
#include "fa/tooling/serve_web.h"

namespace fa::editor {

Json devices_panel_strings();  // the texts of the panel (devices_strings.cpp)

enum class DevicesAct : std::uint8_t {
    None,
    LiveToggle,
    Lan,                 // `arg`: "1" or "0"
    CopyDesktopCommand,  // the player of this computer, linked like a device
    ShowScript,          // `arg`: the script, relative to the project; `line`
    Shot,                // `arg`: the linked device's number
    DeviceLog,
    Run,  // `arg`: the attached device's id
    Cancel,
    CopyError,
    SaveScene,
    PhoneStart,
    PhoneStop,
    PhoneSetup,    // Set Up This Computer
    PhoneAddress,  // `line`: which of the addresses
    PhoneCopy,
    PhoneOpen,
};

// What the editor knows: the models' answers as it last read them, and its own state.
struct DevicesViewState {
    bool hasProject = false;
    bool canSaveScene = true;  // the game is not running
    bool sceneUnsaved = false;
    std::string projectName;
    std::string fileManager;

    const Json* status = nullptr;    // DevicesModel::status()
    const Json* attached = nullptr;  // DevicesModel::attached()
    const std::vector<std::string>* lines = nullptr;
    std::uint64_t linesRevision = 0;  // another one when `lines` changed
    const DeployOutcome* last = nullptr;
    bool lan = false;
    bool changingLive = false;
    bool deploying = false;
    bool deployElsewhere = false;  // a devices.deploy that the panel did not start
    bool takingShot = false;
    std::string deployingName, liveError;

    bool phoneBusy = false;
    ServeWebStatus web;
    std::string phoneError, phoneHint;
    std::size_t urlIndex = 0;
};

class DevicesPanel {
public:
    void declare(toolui::Ui& ui, const DevicesViewState& view);
    // After the frame: what the output follows, and the scroll to the phone part.
    void after_layout(toolui::Ui& ui);
    void show_phone() { showPhone_ = 2; }  // File > Play on Phone: that part is scrolled into sight
    // Project switch: nothing of the old one is kept.
    void reset();

    // What the last build asked of the editor (None once taken).
    DevicesAct take_act() { return std::exchange(act_, DevicesAct::None); }
    const std::string& arg() const { return arg_; }
    int line() const { return line_; }

    // The controls of the last build by the names tools click them by.
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }

    // The code on screen and the address it says; none while no server runs or there is no address.
    const std::optional<QrCode>& qr() const { return qr_; }
    const std::string& qr_url() const { return qrUrl_; }

private:
    void declare_live(toolui::Ui& ui, const DevicesViewState& view);
    void declare_linked(toolui::Ui& ui, const DevicesViewState& view);
    void declare_attached(toolui::Ui& ui, const DevicesViewState& view);
    void declare_run(toolui::Ui& ui, const DevicesViewState& view);
    void declare_phone(toolui::Ui& ui, const DevicesViewState& view);
    void declare_server_button(toolui::Ui& ui, const DevicesViewState& view);
    void declare_serving(toolui::Ui& ui, const DevicesViewState& view);
    void declare_code(toolui::Ui& ui);
    // A button known to tools as `name`, by `key` among its siblings.
    bool press(toolui::Ui& ui, std::string name, std::string_view key, const toolui::Text& label, bool enabled = true,
               const toolui::Text& reason = {}, const toolui::Text& tip = {});
    void mark(std::string name, std::string_view id) { nodes_.emplace_back(std::move(name), std::string(id)); }
    void act(DevicesAct what, std::string arg = {}, int line = 0) {
        act_ = what;
        arg_ = std::move(arg);
        line_ = line;
    }

    std::vector<std::pair<std::string, std::string>> nodes_;
    DevicesAct act_ = DevicesAct::None;
    std::string arg_;
    int line_ = 0;

    std::string joined_;  // the output's lines as one text, made when they change
    std::uint64_t joinedRevision_ = 0;
    std::string outputId_, codeId_, bodyId_, phoneId_, servingId_;
    bool outputAtEnd_ = true, outputMoved_ = false;
    int showPhone_ = 0;  // builds left to scroll to the phone part

    std::optional<QrCode> qr_;
    std::string qrUrl_;
};

}  // namespace fa::editor
