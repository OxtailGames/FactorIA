// The Settings window built headless with its pages: every setting of the catalog is found and reached, what was typed as
// a password stays nowhere, what a still or hidden page costs, the narrow window, and what an agent may press.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <filesystem>
#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "editor_rig.h"
#include "fa/ai/memory.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/editor/agent_ui.h"
#include "fa/platform/clipboard.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/scaffold.h"
#include "editor_internal.h"
#include "platform_settings.h"
#include "settings_graphics_page.h"
#include "settings_interface_page.h"
#include "settings_platform_dialogs.h"
#include "settings_platform_page.h"
#include "settings_trust_page.h"
#include "settings_ai_pages.h"
#include "settings_dock.h"
#include "settings_memory_page.h"
#include "settings_share_page.h"
#include "settings_tools_page.h"
#include "settings_window.h"
#include "shell.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::Json;
using fa::editor::SettingsForm;
using fa::editor::SettingsRow;
using toolui::InputEvent;

namespace {

constexpr const char* kPlatformPages[] = {"general", "windows", "macos", "linux", "android", "ios"};

struct Window {
    stdfs::path root, dir, machine;
    fa::editor::Shell shell;
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    fa::editor::PlatformSettings settings;
    fa::editor::PlatformView view;
    fa::editor::IconViews::View noIcon;
    fa::editor::PlatformPage platform;
    fa::editor::InterfacePage look;
    std::vector<fa::editor::AgentProvider> agentProviders = fa::editor::agent_providers(fa::ai::default_config());
    fa::editor::AgentsState agents;
    fa::editor::MemoryPageState memory;
    std::unique_ptr<fa::editor::AiMemoryModel> memoryModel;  // none: no project
    fa::ShareSettings share;
    Json shareStatus = {{"available", true}, {"signedIn", false}, {"outbox", Json::object()}};
    fa::editor::SharePageView shareRest{share, shareStatus};  // what the page is told besides the two
    fa::editor::SharePageRequest shareAsked;                  // since a test cleared it
    fa::editor::ToolsState tools;
    fa::editor::ToolsView toolsView{"/home/someone/.factoria/ai.json", "", false};
    fa::editor::ToolsRequest toolsAsked;  // what the tool servers page asked for since a test cleared it
    fa::ProjectTrustStatus trust;
    fa::GraphicsSettings graphics, saved;
    fa::editor::GraphicsPageLines lines;
    Json support = Json::object();
    std::string none;
    fa::editor::SettingsWindow window;
    fa::editor::KeystoreForm keystore;
    bool keystoreOpen = false;
    std::string keystoreId;
    fa::editor::DialogNodes dialogNodes;
    int icons = 0;                           // icons asked for: only a platform page on screen asks
    float width = 1024.0f, height = 800.0f;  // of the window's panel
    double time = 1.0;

    static stdfs::path make_project(const stdfs::path& root) {
        fa::ScaffoldOptions options;
        options.name = "Settings Window";
        options.id = "com.example.settingswindow";
        const auto made = fa::create_project((root / "game").string(), "2d-empty", options);
        REQUIRE(made.ok());
        return stdfs::weakly_canonical(made->dir);
    }

    Window()
        : root(fa::fs::make_temp_dir("fa_editor_settings_window").value()), dir(make_project(root)),
          machine(root / "home" / "export.json"), shell(root / "layout.json", root / "missing.ini", {}),
          platform{settings, view, [this](const std::string&, int) -> const fa::editor::IconViews::View& {
                       ++icons;
                       return noIcon;
                   }} {
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        settings.env = [](const std::string&) { return std::string(); };
        settings.load(dir.string(), machine.string());
        for (const char* id : kPlatformPages)
            window.set_page(
                id, [this, id](SettingsForm& form) { fa::editor::declare_platform_page(form, id, platform); },
                [this](SettingsForm& form) { fa::editor::declare_platform_footer(form, platform); });
        window.set_page("graphics", [this](SettingsForm& form) {
            fa::editor::GraphicsPage page{
                graphics, saved, support, none,
                none,     lines, Json(),  [](const char*, const char*) { return std::string(); }};
            page.project = true;
            fa::editor::declare_graphics_page(form, page);
        });
        window.set_page("interface", [this](SettingsForm& form) { fa::editor::declare_interface_page(form, look); });
        window.set_page("memory", [this](SettingsForm& form) {
            fa::editor::declare_memory_page(form, memoryModel.get(), memory, 1'800'000'000);
        });
        const auto asked = [this](const fa::editor::ToolsRequest& r) {
            toolsAsked.save = toolsAsked.save || r.save;
            toolsAsked.saveOver = toolsAsked.saveOver || r.saveOver;
            toolsAsked.cancelTest = toolsAsked.cancelTest || r.cancelTest;
            if (r.test) toolsAsked.server = r.server;
            toolsAsked.test = toolsAsked.test || r.test;
        };
        window.set_page(
            "tools",
            [this, asked](SettingsForm& form) { asked(fa::editor::declare_tools_page(form, tools, toolsView)); },
            [this, asked](SettingsForm& form) { asked(fa::editor::declare_tools_footer(form, tools, toolsView)); });
        window.set_page("feedback", [this](SettingsForm& form) {
            const auto r = fa::editor::declare_share_page(form, shareRest);
            if (r.mode) shareAsked.mode = r.mode;
            if (r.projectMode) shareAsked.projectMode = r.projectMode;
            shareAsked.signIn = shareAsked.signIn || r.signIn;
            shareAsked.sendNow = shareAsked.sendNow || r.sendNow;
            shareAsked.review = shareAsked.review || r.review;
            shareAsked.resetId = shareAsked.resetId || r.resetId;
        });
        window.set_page("agents", [this](SettingsForm& form) {
            (void)fa::editor::declare_agents_page(form, agentProviders, agents, std::string());
        });
        window.set_page("trust", [this](SettingsForm& form) {
            const fa::editor::TrustView view_{trust, false, true, false, {}};
            std::vector<std::pair<std::string, std::string>> marks;
            form.row("trust.state", [&] { fa::editor::declare_trust_state(form.ui, view_); });
            fa::editor::declare_trust_body(form.ui, view_, marks);
        });
        settle();
    }
    ~Window() {
        std::error_code ec;
        stdfs::remove_all(root, ec);
    }

    void frame() {
        shell.sync(flags);
        shell.begin(int(width), 900, 1.0f, 0.0f);
        toolui::Ui& ui = shell.ui();
        toolui::NodeDesc area;
        area.layout.height = height;
        area.layout.shrink = 0.0f;
        ui.open("host", area);
        window.declare(ui);
        ui.close();
        dialogNodes.clear();
        if (keystoreOpen) {
            fa::editor::KeystoreDialog dialog{keystore};
            (void)fa::editor::declare_keystore_dialog(ui, dialog, dialogNodes, keystoreId);
        } else if (!keystoreId.empty()) {
            ui.forget_within(keystoreId);
            keystoreId.clear();
        }
        shell.end(flags);
        window.after_layout(ui);
        CHECK(ui.errors().empty());
    }
    void settle() {
        for (int i = 0; i < 6; ++i) frame();
    }
    void send(const InputEvent& event) {
        (void)shell.ui().feed(event);
        settle();
    }
    void key(toolui::UiKey k, std::uint8_t mods = 0) {
        time += 0.1;
        send(InputEvent::key_down(k, mods, time));
        send(InputEvent::key_up(k, mods, time));
    }
    const toolui::Node* node(const std::string& name) {
        for (const auto* nodes : {&window.nodes(), &std::as_const(dialogNodes)})
            for (const auto& [at, id] : *nodes)
                if (at == name) return shell.ui().find(id);
        return nullptr;
    }
    void click(const toolui::Node& n) {
        time += 1.0;
        const float x = n.rect.x + n.rect.w * 0.5f, y = n.rect.y + n.rect.h * 0.5f;
        send(InputEvent::move(x, y, time));
        send(InputEvent::down(x, y, time, toolui::PointerButton::Primary));
        send(InputEvent::up(x, y, time + 0.05, toolui::PointerButton::Primary));
    }
    // Every string the registry of nodes holds: what an agent can read.
    std::string registry() {
        std::string out;
        for (const toolui::Node& n : shell.ui().nodes()) {
            out += n.name + '\n' + n.text + '\n' + n.tooltip + '\n' + n.reason + '\n' + n.value.dump() + '\n';
            if (n.valueOnRequest) out += n.valueOnRequest().dump() + '\n';
        }
        return out;
    }
};

bool finds(const toolui::Strings& strings, std::string_view query, std::string_view row) {
    const std::vector<const SettingsRow*> found = fa::editor::settings_search(strings, query);
    return std::any_of(found.begin(), found.end(), [&](const SettingsRow* r) { return r->id == row; });
}

}  // namespace

TEST_CASE("settings window: every setting is found by its name, its key and the window it was in") {
    Window w;
    const toolui::Strings& strings = w.shell.ui().strings();
    for (const SettingsRow& row : fa::editor::settings_rows()) {
        CAPTURE(std::string(row.id));
        CHECK(finds(strings, strings.resolve(row.name), row.id));
        if (!row.json.empty()) CHECK(finds(strings, row.json, row.id));
        const fa::editor::SettingsPage* page = fa::editor::settings_page(row.page);
        REQUIRE(page);
        if (!page->before.key().empty()) CHECK(finds(strings, strings.resolve(page->before), row.id));
    }
}

TEST_CASE("settings window: a search goes to any setting, on a page never opened too") {
    Window w;
    for (const SettingsRow& row : fa::editor::settings_rows()) {
        // The editor's own pages are not in this window: autotest section J walks setup, and settings_editor_tests.cpp
        // the AI ones.
        if (row.page == "setup" || row.page == "roles" || row.page == "assets" || row.page == "extensions" ||
            row.page == "savers" || row.page == "editorfiles")  // that one too: project_list_tests.cpp
            continue;
        CAPTURE(std::string(row.id));
        w.window.show("interface");
        w.settle();
        // The knobs of a display screen are only there for that screen: without it, the search goes to the choice of it.
        const std::string_view by = fa::editor::settings_shown_by(row.id);
        w.graphics.screen.mode = fa::render::ScreenMode::None;
        w.window.go_to(row.id);
        w.settle();
        CHECK(w.window.page() == row.page);
        CHECK(w.window.lit() == (by.empty() ? row.id : by));
        if (!by.empty()) {
            using fa::render::ScreenMode;
            w.graphics.screen.mode = row.id.starts_with("graphics.crt")    ? ScreenMode::Crt
                                     : row.id.starts_with("graphics.lcd")  ? ScreenMode::Lcd
                                     : row.id.starts_with("graphics.comp") ? ScreenMode::Composite
                                                                           : ScreenMode::Vhs;
            w.window.show("interface");
            w.settle();
            w.window.go_to(row.id);
            w.settle();
            CHECK(w.window.lit() == row.id);
        }
        const std::string node = w.window.row_node(row.id);
        CHECK(!node.empty());
        CHECK(w.shell.ui().find(node) != nullptr);
    }
}

TEST_CASE("settings window: the log limits change when the drag ends, and Escape leaves them as they were") {
    Window w;
    w.window.show("interface");
    w.settle();
    for (const char* mark : {"set:user:logLines", "set:user:logMemory"}) {
        CAPTURE(std::string(mark));
        const toolui::Node* field = w.node(mark);
        REQUIRE(field);
        const float x = field->rect.x + field->rect.w * 0.5f, y = field->rect.y + field->rect.h * 0.5f;
        const auto limits = [&] { return std::pair(w.look.settings.logLines, w.look.settings.logMemoryMb); };
        const auto start = limits();
        const auto drag = [&] {
            w.time += 1.0;
            w.send(InputEvent::move(x, y, w.time));
            w.send(InputEvent::down(x, y, w.time, toolui::PointerButton::Primary));
            w.send(InputEvent::move(x + 40.0f, y, w.time + 0.1));
            w.send(InputEvent::move(x + 80.0f, y, w.time + 0.2));
        };
        const auto release = [&] {
            w.send(InputEvent::up(x + 80.0f, y, w.time + 0.3, toolui::PointerButton::Primary));
        };
        drag();
        CHECK(limits() == start);  // still being dragged
        w.key(toolui::UiKey::Escape);
        release();
        CHECK(limits() == start);
        drag();
        release();
        CHECK(limits() != start);
    }
}

TEST_CASE("settings window: a still window asks for no frame and a page not shown costs nothing") {
    Window w;
    const auto draw = toolui::DrawSize{1024, 900, 1.0f};
    w.shell.ui().next_frame(100.0, draw);
    w.frame();
    w.frame();
    const toolui::FrameNeed need = w.shell.ui().next_frame(200.0, draw);
    CHECK_FALSE(need.build);
    CHECK_FALSE(need.animate);
    CHECK(need.wakeIn < 0.0);

    w.settings.project.icon = "icon.png";  // a picture to show on the platform pages
    w.window.show("interface");
    w.settle();
    w.icons = 0;
    w.settle();
    CHECK(w.icons == 0);  // the platform pages' pictures are not looked at
    const std::size_t fewest = w.shell.ui().nodes().size();
    w.window.show("android");
    w.settle();
    CHECK(w.icons > 0);
    w.window.show("interface");
    w.settle();
    CHECK(w.shell.ui().nodes().size() == fewest);
}

TEST_CASE("settings window: at 420 by 300 every page keeps its controls inside the window and its footer in sight") {
    Window w;
    w.width = 420.0f;
    w.height = 300.0f;
    w.settle();
    CHECK(w.window.narrow());
    for (const fa::editor::SettingsPage& page : fa::editor::settings_pages()) {
        CAPTURE(std::string(page.id));
        w.window.show(page.id);
        w.settle();
        if (w.window.page() != page.id) continue;  // a page this fixture does not draw
        for (const auto& [name, id] : w.window.nodes()) {
            const toolui::Node* n = w.shell.ui().find(id);
            if (!n || n->rect.w <= 0.0f) continue;
            CAPTURE(name);
            CHECK(n->rect.x >= 0.0f);
            CHECK(n->rect.x + n->rect.w <= w.width + 0.5f);
            // What stands under the scrolled page is in sight whatever is scrolled.
            if (name.ends_with(":save") || name.ends_with(":revert")) CHECK(n->rect.y + n->rect.h <= w.height + 0.5f);
        }
    }
}

TEST_CASE("the editor's panels: a panel the saved layout has does not ask for room again") {
    const stdfs::path root(fa::fs::make_temp_dir("fa_editor_saved_room").value());
    const std::size_t at = fa::editor::shell_panel_index("feedback");
    // The first run opens Help where there is room for it; the second, in a small window, keeps it in that place.
    for (const auto& [width, height] : {std::tuple{1600, 1000}, std::tuple{1024, 642}}) {
        CAPTURE(width);
        fa::editor::Shell shell(root / "layout.json", root / "missing.ini", {});
        std::array<bool, fa::editor::kShellPanels> on{};
        std::array<bool*, fa::editor::kShellPanels> flags{};
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        on[0] = on[at] = true;
        for (int i = 0; i < 5; ++i) {
            shell.sync(flags);
            shell.begin(width, height, 1.0f, 0.0f);
            shell.declare_dock();
            shell.end(flags);
        }
        CHECK(shell.layout().contains("feedback"));
        CHECK_FALSE(shell.layout().maximized().has_value());
        CHECK(shell.store().flush());
    }
    std::error_code ec;
    stdfs::remove_all(root, ec);
}

TEST_CASE("settings window: it opens in its place down to 420 by 300, and over the whole editor only below that") {
    const stdfs::path root(fa::fs::make_temp_dir("fa_editor_settings_room").value());
    const std::size_t at = fa::editor::shell_panel_index("settings");
    for (const auto& [width, height, over] :
         {std::tuple{1600, 1000, false}, std::tuple{1024, 642, false}, std::tuple{600, 360, true}}) {
        CAPTURE(width);
        fa::editor::Shell shell(root / ("layout" + std::to_string(width) + ".json"), root / "missing.ini", {});
        std::array<bool, fa::editor::kShellPanels> on{};
        std::array<bool*, fa::editor::kShellPanels> flags{};
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        const auto frame = [&] {
            shell.sync(flags);
            shell.begin(width, height, 1.0f, 0.0f);
            shell.declare_dock();
            shell.end(flags);
        };
        frame();
        on[at] = true;
        for (int i = 0; i < 4; ++i) frame();
        const auto rect = shell.panel_rect("settings");
        REQUIRE(rect);
        CAPTURE(rect->w);
        CAPTURE(rect->h);
        CHECK(shell.layout().maximized().has_value() == over);
        if (!over) {
            CHECK(rect->w >= 420.0f);
            CHECK(rect->h >= 300.0f);
        }
    }
    std::error_code ec;
    stdfs::remove_all(root, ec);
}

TEST_CASE("settings window: a narrow window lists the pages in a drop-down, and the keyboard goes about it") {
    Window w;
    CHECK_FALSE(w.window.narrow());
    CHECK(w.node("set:page:trust"));
    CHECK_FALSE(w.node("set:pages"));
    w.width = 600.0f;
    w.settle();
    CHECK(w.window.narrow());
    CHECK(w.node("set:pages"));
    CHECK_FALSE(w.node("set:page:trust"));
    w.width = 1024.0f;
    w.settle();

    const toolui::Node* search = w.node("set:search");
    REQUIRE(search);
    w.click(*search);
    w.time += 0.1;
    w.send(InputEvent::typed("sharpness", w.time));
    CHECK(w.node("set:results"));
    w.key(toolui::UiKey::Enter);
    CHECK(w.window.page() == "graphics");
    CHECK(w.window.lit() == "graphics.sharpness");

    // Tab leaves the control the search went to: the keyboard is not caught anywhere.
    const std::string at = w.shell.ui().focus();
    w.key(toolui::UiKey::Tab);
    CHECK(w.shell.ui().focus() != at);
}

TEST_CASE("settings window: a password typed in is not listed, logged, copied, undone or kept") {
    const std::string secret = "made-up-pass-7Qz";
    for (const char* mark : {"platform:keystore-store-password", "platform:keystore-key-password"}) {
        CAPTURE(std::string(mark));
        Window w;
        w.shell.ui().clipboard().set("untouched");
        const std::uint64_t logged = fa::log_last_seq();
        w.window.go_to(std::string_view(mark).ends_with("store-password") ? "android.storePassword"
                                                                          : "android.keyPassword");
        w.settle();
        const toolui::Node* field = w.node(mark);
        REQUIRE(field);
        w.click(*field);
        w.time += 0.1;
        w.send(InputEvent::typed(secret, w.time));
        CHECK(w.registry().find(secret) == std::string::npos);  // while it is typed

        const std::uint8_t command = w.shell.ui().input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl;
        w.key(toolui::UiKey::A, command);
        w.key(toolui::UiKey::C, command);
        w.key(toolui::UiKey::X, command);
        CHECK(w.shell.ui().clipboard().get() == "untouched");

        // Typed again (the cut may have emptied it), kept, and saved.
        w.time += 0.1;
        w.send(InputEvent::typed(secret, w.time));
        w.key(toolui::UiKey::Enter);
        w.key(toolui::UiKey::Tab);
        w.settings.rememberPasswords = true;
        REQUIRE(w.settings.save().ok());
        w.settle();
        CHECK(w.registry().find(secret) == std::string::npos);
        for (const fa::LogEntry& entry : fa::recent_logs(4096))
            if (entry.seq > logged) CHECK(entry.message.find(secret) == std::string::npos);

        // Back on the field, undo brings nothing back.
        const toolui::Node* again = w.node(mark);
        REQUIRE(again);
        w.click(*again);
        w.key(toolui::UiKey::Z, command);
        w.key(toolui::UiKey::A, command);
        w.key(toolui::UiKey::C, command);
        CHECK(w.shell.ui().clipboard().get() == "untouched");
        CHECK(w.registry().find(secret) == std::string::npos);
    }
}

TEST_CASE("settings window: the passwords of a new keystore are not listed, copied or kept once it closes") {
    const std::string secret = "made-up-new-4Kp";
    Window w;
    w.shell.ui().clipboard().set("untouched");
    w.keystoreOpen = true;
    w.settle();
    const std::uint8_t command = w.shell.ui().input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl;
    for (const char* mark : {"platform:keystore-password", "platform:keystore-repeat"}) {
        CAPTURE(std::string(mark));
        const toolui::Node* field = w.node(mark);
        REQUIRE(field);
        w.click(*field);
        w.time += 0.1;
        w.send(InputEvent::typed(secret, w.time));
        w.key(toolui::UiKey::A, command);
        w.key(toolui::UiKey::C, command);
        CHECK(w.shell.ui().clipboard().get() == "untouched");
        CHECK(w.registry().find(secret) == std::string::npos);
        w.key(toolui::UiKey::Tab);
    }
    CHECK(w.keystore.password == secret);
    CHECK(w.keystore.repeat == secret);

    // Closed as the editor closes it: the form is emptied and the fields are forgotten.
    w.keystore = fa::editor::KeystoreForm{};
    w.keystoreOpen = false;
    w.settle();
    w.keystoreOpen = true;
    w.settle();
    const toolui::Node* field = w.node("platform:keystore-password");
    REQUIRE(field);
    w.click(*field);
    w.key(toolui::UiKey::Z, command);
    CHECK(w.keystore.password.empty());
    CHECK(w.registry().find(secret) == std::string::npos);
}

TEST_CASE("settings window: what an agent may press") {
    using fa::editor::agent_node_access;
    for (const char* name : {"set:search", "set:pages", "set:results", "set:page:trust", "set:page:setup",
                             "set:page:general", "gfx:preset", "gfx:save", "platform:save", "setup:cancel"}) {
        CAPTURE(std::string(name));
        CHECK_FALSE(agent_node_access("editor/x", name, true, false).person);
    }
    for (const char* name : {"set:user:theme", "set:user:trackpad", "set:user:logLines"}) {
        CAPTURE(std::string(name));
        const auto access = agent_node_access("editor/x", name, true, false);
        CHECK_FALSE(access.person);
        CHECK(access.need == fa::Capability::WriteAnywhere);
    }
    for (const char* name : {"trust:version",
                             "trust:folder",
                             "trust:record",
                             "trust:forget",
                             "trust:later",
                             "setup:install:android",
                             "setup:license-accept",
                             "setup:license-check",
                             "setup:license-decline",
                             "setup:license-retry",
                             "setup:show-folder",
                             "platform:keystore-store-password",
                             "platform:keystore-key-password",
                             "platform:keystore-create",
                             "platform:keystore-create-confirm",
                             "platform:keystore-store-clear",
                             "platform:remember",
                             "platform:choose:jdk",
                             "platform:close-discard",
                             "gfx:revert"}) {
        CAPTURE(std::string(name));
        CHECK(agent_node_access("editor/x", name, true, false).person);
    }
    // The AI pages: who runs, with what key, what a project may run and what is installed.
    for (const char* name :
         {"ai:roles:save", "ai:roles:save-defaults", "ai:roles:reset-tab", "ai:roles:provider:worker", "aiset:save",
          "aiset:save-defaults", "aiset:savelimits", "aiset:key:meshy", "aiset:project:accept",
          "aiset:project:delete-ok", "aiset:ext:save", "aiset:ext:trust", "aiset:ext:hooks-import", "aiset:eco:confirm",
          "aiset:eco:entry", "aiset:saver:judge"}) {
        CAPTURE(std::string(name));
        CHECK(agent_node_access("editor/settings", name, true, false).person);
        CHECK(agent_node_access("editor/settings", name, false, false).person);
    }
    // The JDK and SDK folders are written to this computer's settings and an export runs their programs: typing one is
    // the person's as much as pressing is (a text field is not "pressable").
    for (const char* name :
         {"platform:field:android.jdk", "platform:field:android.sdk", "platform:clear:jdk", "platform:clear:sdk"}) {
        CAPTURE(std::string(name));
        CHECK(agent_node_access("editor/x", name, false, false).person);
    }
    CHECK_FALSE(agent_node_access("editor/dock/panel/settings/area/settings/split/main/results/rows/trust.state", {},
                                  true, false)
                    .person);
}

TEST_CASE("settings window: the error of a list's item is under that item, and whatever keeps Save off is said") {
    Window w;
    w.settings.project.android.permissions = {"  ", "NOT A NAME"};  // Save drops the blank one: the error is item 0's
    w.settings.project.linux.categories = {"Game", "bad;name"};
    w.window.show("android");
    w.settle();
    const toolui::Node* wrong = w.node("platform:item:permissions:1");
    REQUIRE(wrong);
    CHECK(w.shell.ui().find(std::string(wrong->id) + "/error") != nullptr);
    CHECK(w.shell.ui().find(std::string(w.node("platform:item:permissions:0")->id) + "/error") == nullptr);
    CHECK(w.registry().find("is not a permission name") != std::string::npos);

    // From another page: the footer names the first error and goes to it.
    w.window.show("linux");
    w.settle();
    const toolui::Node* bad = w.node("platform:item:linux-categories:1");
    REQUIRE(bad);
    CHECK(w.shell.ui().find(std::string(bad->id) + "/error") != nullptr);
    w.settings.project.linux.categories = {"Game"};
    w.settle();
    CHECK(w.registry().find("is not a permission name") != std::string::npos);
    const toolui::Node* show = w.node("platform:show-error");
    REQUIRE(show);
    w.click(*show);
    CHECK(w.platform.act == fa::editor::PlatformAct::ShowError);
    CHECK(std::string(w.platform.arg) == "android.permissions");
}

TEST_CASE("settings window: every pointer the export settings report has a row to go to") {
    using fa::editor::settings_row_of;
    CHECK(std::string(settings_row_of("/icon")) == "general.icon");
    CHECK(std::string(settings_row_of("/export/windows/msix/identityName")) == "windows.identityName");
    CHECK(std::string(settings_row_of("/export/linux/categories/3")) == "linux.categories");
    CHECK(std::string(settings_row_of("/export/android/permissions/0")) == "android.permissions");
    CHECK(std::string(settings_row_of("/export/android/adaptiveIcon/foreground")) == "android.foreground");
    CHECK(std::string(settings_row_of("/export/android/signing/keystore")) == "android.keystore");
    CHECK(std::string(settings_row_of("/export/ios/teamId")) == "ios.teamId");
    CHECK(settings_row_of("/export/steam/appId").empty());
    CHECK(settings_row_of("/name").empty());
}

TEST_CASE("settings window: the memory page adds, edits, follows a link and deletes after a question") {
    Window w;
    const std::string project = fa::fs::path_to_utf8(w.dir);
    auto put = [&](const char* kind, const char* text, std::vector<std::string> links = {}) {
        fa::ai::MemoryEntry e;
        e.kind = kind;
        e.text = text;
        e.source = "ai";
        e.links = std::move(links);
        REQUIRE(fa::ai::memory_upsert(project, std::move(e)).ok());
    };
    put("fact", "The player is a small cat");
    put("decision", "Levels use a 16 px grid", {"mem-1"});
    w.memoryModel = std::make_unique<fa::editor::AiMemoryModel>(project, fa::ai::AiCommandOptions{});
    w.memoryModel->refresh();
    w.window.show("memory");
    w.settle();
    auto press = [&](const std::string& name) {
        CAPTURE(name);
        const toolui::Node* n = w.node(name);
        REQUIRE(n);
        w.click(*n);
    };
    REQUIRE(w.node("mem:row:mem-1"));
    REQUIRE(w.node("mem:row:mem-2"));
    CHECK(w.node("mem:group:fact"));
    CHECK_FALSE(w.node("mem:group:preference"));

    w.memory.addText = "Menus use the pixel font";
    ++w.memory.addReset;
    w.settle();
    press("mem:add");
    CHECK(w.memoryModel->entries().size() == 3);
    CHECK(w.memory.addText.empty());

    press("mem:edit:mem-1");
    REQUIRE(w.node("mem:edit:text:mem-1"));
    CHECK(w.memory.editText == "The player is a small cat");
    // The box has the keyboard: typing needs no click.
    w.send(InputEvent::typed("!", w.time));
    w.settle();
    CHECK(w.memory.editText.find('!') != std::string::npos);
    press("mem:edit:cancel:mem-1");
    CHECK(w.memory.editId.empty());

    // Another program writes the entry while its box is open: the first Save only finds that out, the second writes.
    press("mem:edit:mem-1");
    w.memory.checkedAt = 1e12;  // the page's own look is not due: Save is what finds it
    fa::ai::MemoryEntry other = *w.memoryModel->find("mem-1");
    other.text = "Written by another program";
    REQUIRE(fa::ai::memory_upsert(project, other).ok());
    press("mem:edit:save:mem-1");
    CHECK(w.memory.editId == "mem-1");
    REQUIRE(w.memoryModel->find("mem-1"));
    CHECK(w.memoryModel->find("mem-1")->text == "Written by another program");
    press("mem:edit:save:mem-1");
    CHECK(w.memory.editId.empty());
    CHECK(w.memoryModel->find("mem-1")->text == "The player is a small cat");
    w.memory.checkedAt = -100.0;

    // A folded group hides its rows; a link opens it and picks what it names.
    press("mem:group:fact");
    CHECK_FALSE(w.node("mem:row:mem-1"));
    press("mem:row:mem-2");
    press("mem:link:mem-2:mem-1");
    CHECK(w.node("mem:row:mem-1"));
    CHECK(w.memory.selection.cursor == "e:mem-1");

    press("mem:delete:mem-2");
    CHECK(w.memoryModel->find("mem-2"));
    press("mem:delete:cancel:mem-2");
    CHECK(w.memoryModel->find("mem-2"));
    press("mem:delete:mem-2");
    press("mem:delete:confirm:mem-2");
    CHECK_FALSE(w.memoryModel->find("mem-2"));
    press("mem:undo");
    CHECK(w.memoryModel->find("mem-2"));

    // An agent reads and searches; what changes the memory is the person's.
    for (const char* name : {"mem:search", "mem:refresh", "mem:list", "mem:row:mem-1", "mem:group:fact"}) {
        CAPTURE(std::string(name));
        CHECK_FALSE(fa::editor::agent_node_access("editor/settings", name, true, false).person);
    }
    for (const char* name :
         {"mem:add", "mem:add:text", "mem:edit:save:mem-1", "mem:delete:mem-1", "mem:delete:confirm:mem-1", "mem:undo",
          "mem:tidy", "mem:tidy:apply", "mem:restore:mem-1"}) {
        CAPTURE(std::string(name));
        CHECK(fa::editor::agent_node_access("editor/settings", name, true, false).person);
    }
}

TEST_CASE("settings window: every change of a Tidy preview is listed before Apply, however many there are") {
    Window w;
    const std::string project = fa::fs::path_to_utf8(w.dir);
    for (int i = 0; i < 100; ++i) {  // fifty facts, each written twice
        fa::ai::MemoryEntry e;
        e.kind = "fact";
        e.text = "Room number " + std::to_string(i / 2 + 1000) + " of the castle holds a chest";
        e.source = "ai";
        REQUIRE(fa::ai::memory_upsert(project, std::move(e)).ok());
    }
    w.memoryModel = std::make_unique<fa::editor::AiMemoryModel>(project, fa::ai::AiCommandOptions{});
    w.memoryModel->refresh();
    REQUIRE(w.memoryModel->start_tidy(true, false));
    w.memoryModel->wait_tidy();
    REQUIRE(w.memoryModel->poll_tidy());
    REQUIRE(w.memoryModel->tidy_report());
    const std::vector<toolui::Text> lines = fa::editor::memory_tidy_lines(w.memoryModel->tidy_report()->result);
    CAPTURE(lines.size());
    REQUIRE(lines.size() > 40);
    w.window.show("memory");
    w.settle();
    REQUIRE(w.node("mem:tidy:lines"));
    CHECK(w.node("mem:tidy:apply"));
    REQUIRE(w.memory.tidyLines.count() == lines.size());
    CHECK(w.memory.tidyLines.text(lines.size() - 1) == fa::editor::testing::en(lines.back()));
    CHECK(w.memory.tidyLines.tip(lines.size() - 1) == fa::editor::testing::en(lines.back()));
}

TEST_CASE("settings window: what of a tool server could be a key") {
    using namespace fa::editor;
    for (const char* shown : {"", "{key}", "Basic {key}", "Bearer ${MY_TOKEN}", "${A}${B}"}) {
        CAPTURE(std::string(shown));
        CHECK(only_placeholders(shown));
    }
    for (const char* kept : {"abc", "Basic dXNlcjpwYXNz", "Bearer {key}x", "${not closed", "sk-123"}) {
        CAPTURE(std::string(kept));
        CHECK_FALSE(only_placeholders(kept));
    }
    CHECK(args_hold_secret("-y some-mcp --api-key abc123"));
    CHECK(args_hold_secret("--token=abc123"));
    CHECK(args_hold_secret("run sk-proj-abcdef"));
    CHECK_FALSE(args_hold_secret("-y @scope/server --api-key {key} --root /tmp/some/folder"));
    CHECK(url_holds_secret("https://user:pw@example.test/mcp"));
    CHECK(url_holds_secret("https://example.test/mcp?api_key=abc123"));
    CHECK_FALSE(url_holds_secret("https://mcp.example.test/mcp?version=2"));
    CHECK_FALSE(url_holds_secret("https://example.test/mcp?key={key}"));

    fa::ai::ToolServer server;
    server.apiKey = "key-one-1234";
    server.headers = {{"Authorization", "Bearer head-two-5678"}};
    server.env["TOKEN"] = "env-three-9012";
    const std::vector<std::string> secrets = tool_server_secrets(server);
    const std::string said =
        scrubbed("bad key-one-1234, head-two-5678 and env-three-9012 (Bearer head-two-5678)", secrets);
    for (const char* part : {"key-one", "head-two", "env-three"}) CHECK(said.find(part) == std::string::npos);
    CHECK(said.find("bad ***") != std::string::npos);
}

TEST_CASE("settings window: a server that quotes what it was sent shows no key in the result of Test") {
    using namespace fa::editor;
    fa::ai::ToolServer server;
    server.name = "echo";
    server.type = "http";
    server.url = "https://example.invalid/mcp";
    server.apiKeyEnv = "MADE_UP_KEY_ENV";
    server.headers = {{"X-Key", "{key}"}, {"Authorization", "Bearer ${MADE_UP_TOKEN}"}};
    const fa::ai::EnvLookup env = [](const std::string& name) {
        if (name == "MADE_UP_KEY_ENV") return std::string("made-up-env-key-71Ha");
        if (name == "MADE_UP_TOKEN") return std::string("made-up-token-82Jb");
        return std::string();
    };
    // A server that refuses and quotes each header whole, then the last word of it alone.
    const fa::ai::HttpTransport echo = [](const fa::ai::HttpRequest& request) {
        fa::ai::HttpResponse out;
        out.status = 500;
        for (const auto& [name, value] : request.headers)
            out.body += name + "=" + value + " (" + value.substr(value.rfind(' ') + 1) + "); ";
        return out;
    };
    bool ok = true;
    const std::string said = test_tool_server(server, env, echo, nullptr, ok);
    CAPTURE(said);
    CHECK_FALSE(ok);
    CHECK(said.find("***") != std::string::npos);
    CHECK(said.find("made-up-env-key") == std::string::npos);
    CHECK(said.find("made-up-token") == std::string::npos);
}

TEST_CASE("settings window: a pasted block of many lines and over 4096 characters is taken whole") {
    using namespace fa::editor;
    Window w;
    read_tool_servers(w.tools, fa::ai::AiConfig{}, 1);
    w.window.show("tools");
    w.settle();
    auto press = [&](const std::string& name) {
        CAPTURE(name);
        const toolui::Node* n = w.node(name);
        REQUIRE(n);
        w.click(*n);
    };
    std::string json = "{\n  \"mcpServers\": {\n";
    for (int i = 0; i < 90; ++i)
        json += "    \"server" + std::to_string(i) + "\": {\n      \"command\": \"made-up-program\"\n    },\n";
    json += "    \"last\": {\n      \"command\": \"made-up-program\"\n    }\n  }\n}\n";
    REQUIRE(json.size() > 4096);
    w.shell.ui().clipboard().set(json);
    press("aiset:tools:paste");
    press("aiset:tools:paste-text");
    w.key(toolui::UiKey::V, w.shell.ui().input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl);
    w.settle();
    CHECK(w.tools.paste.size() > 4096);
    press("aiset:tools:import");
    CAPTURE(w.tools.pasteMessage);
    CHECK_FALSE(w.tools.pasteFailed);
    CHECK(w.tools.servers.size() == 91);
}

TEST_CASE("settings window: whatever of the tool servers is not saved is asked about, an open form and a paste too") {
    using namespace fa::editor;
    fa::ai::AiConfig cfg;
    fa::ai::ToolServer server;
    server.name = "one";
    server.type = "stdio";
    server.command = "made-up-program";
    cfg.toolServers = {server};
    ToolsState state;
    read_tool_servers(state, cfg, 1);
    CHECK_FALSE(tool_servers_pending(state));

    // A form that was opened and not touched holds nothing.
    open_tool_form(state, 0);
    CHECK_FALSE(tool_servers_pending(state));
    open_tool_form(state, -1);
    CHECK_FALSE(tool_servers_pending(state));

    // A key typed in the open form, before Apply.
    open_tool_form(state, 0);
    state.newKey = "made-up-key-77Ha";
    CHECK(tool_servers_pending(state));
    CHECK_FALSE(tool_servers_changed(state));
    REQUIRE(apply_tool_typing(state));
    CHECK(state.editing == -1);
    CHECK(state.newKey.empty());
    REQUIRE(state.servers.size() == 1);
    CHECK(state.servers[0].apiKey == "made-up-key-77Ha");
    CHECK(tool_servers_pending(state));  // in the list, not in the file

    // A new server half typed: it cannot be applied, so nothing is dropped and the form says why.
    read_tool_servers(state, cfg, 2);
    state.servers = state.saved;
    open_tool_form(state, -1);
    state.edit.url = "https://mcp.example.test/mcp";
    CHECK(tool_servers_pending(state));
    CHECK_FALSE(apply_tool_typing(state));
    CHECK_FALSE(state.editError.empty());
    CHECK(state.editing == 1);

    // What waits in the paste box.
    state.editing = -1;
    state.paste = R"({"mcpServers":{"two":{"command":"made-up-program"}}})";
    CHECK(tool_servers_pending(state));
    REQUIRE(apply_tool_typing(state));
    CHECK(state.paste.empty());
    CHECK(state.servers.size() == 2);
    state.paste = "not JSON";
    CHECK_FALSE(apply_tool_typing(state));
    CHECK(state.paste == "not JSON");
}

TEST_CASE("settings window: a tool server is added, saved, pasted and tested, and no key of it is listed or logged") {
    using namespace fa::editor;
    const std::string key = "made-up-key-41Qz", header = "made-up-header-52Rw", pasted = "made-up-paste-63Sx";
    Window w;
    const stdfs::path file = w.root / "home" / "ai.json";
    w.toolsView.path = fa::fs::path_to_utf8(file);
    read_tool_servers(w.tools, fa::ai::AiConfig{}, 1);
    w.shell.ui().clipboard().set("untouched");
    const std::uint64_t logged = fa::log_last_seq();
    const auto clean = [&] {
        const std::string seen = w.registry();
        for (const std::string& secret : {key, header, pasted}) {
            CHECK(seen.find(secret) == std::string::npos);
            for (const fa::LogEntry& entry : fa::recent_logs(4096))
                if (entry.seq > logged) CHECK(entry.message.find(secret) == std::string::npos);
        }
    };
    const auto press = [&](const std::string& name) {
        CAPTURE(name);
        w.window.go_to(name.starts_with("aiset:tools:paste") || name == "aiset:tools:import" ? "tools.paste"
                                                                                             : "tools.servers");
        w.settle();
        const toolui::Node* n = w.node(name);
        REQUIRE(n);
        if (!n->shown || n->rect.y < n->clip.y || n->rect.y + n->rect.h > n->clip.y + n->clip.h) {
            (void)w.shell.ui().scroll_into_view(n->id);
            w.settle();
            n = w.node(name);
            REQUIRE(n);
        }
        w.click(*n);
    };
    const std::uint8_t command = w.shell.ui().input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl;
    const auto type_secret = [&](const std::string& name, const std::string& text) {
        press(name);
        w.time += 0.1;
        w.send(InputEvent::typed(text, w.time));
        clean();  // while it is typed
        w.key(toolui::UiKey::A, command);
        w.key(toolui::UiKey::C, command);
        CHECK(w.shell.ui().clipboard().get() == "untouched");
    };
    w.window.show("tools");
    w.settle();

    press("aiset:tools:add");
    REQUIRE(w.tools.editing == 0);
    w.tools.edit.name = "scenario";
    w.tools.edit.url = "https://mcp.example.test/mcp";
    press("aiset:tools:header:add");
    REQUIRE(w.tools.headers.size() == 1);
    w.tools.headers[0].name = "X-Token";
    type_secret("aiset:tools:header:0:value", header);
    CHECK(w.tools.headers[0].value == header);
    type_secret("aiset:tools:key", key);
    CHECK(w.tools.newKey == key);
    press("aiset:tools:apply");
    REQUIRE(w.tools.servers.size() == 1);
    CHECK(w.tools.servers[0].apiKey == key);
    CHECK(w.tools.newKey.empty());
    CHECK(tool_servers_changed(w.tools));
    clean();

    // Saved, opened again: the values are kept and not written in their fields.
    press("aiset:tools:save");
    CHECK(w.toolsAsked.save);
    REQUIRE(fa::ai::save_tool_servers(w.tools.servers, w.toolsView.path).ok());
    w.tools.saved = w.tools.servers;
    CHECK(fa::fs::read_text(w.toolsView.path).value().find(key) != std::string::npos);
    press("aiset:tools:edit:scenario");
    REQUIRE(w.node("aiset:tools:header:0:value"));
    clean();
    press("aiset:tools:test:scenario");
    CHECK(w.toolsAsked.test);
    CHECK(w.toolsAsked.server.apiKey == key);
    press("aiset:tools:cancel");

    // A key written where the form shows text is masked there.
    press("aiset:tools:edit:scenario");
    w.tools.edit.url = "https://mcp.example.test/mcp?api_key=" + pasted;
    w.tools.edit.apiKeyEnv = "sk-" + pasted;
    w.settle();
    clean();
    w.tools.edit.type = "stdio";
    w.tools.args = "--api-key " + pasted;
    w.settle();
    clean();
    press("aiset:tools:cancel");

    // A pasted document is not shown, and neither is it quoted when it is wrong.
    press("aiset:tools:paste");
    w.tools.paste = R"({"mcpServers":{"bad name!":{"url":")" + pasted + R"("}}})";
    w.settle();
    clean();
    press("aiset:tools:import");
    CHECK(w.tools.pasteFailed);
    clean();
    w.tools.paste = R"({"mcpServers":{"fs":{"command":"npx","args":["--token",")" + pasted + R"("]}}})";
    w.settle();
    press("aiset:tools:import");
    REQUIRE(w.tools.servers.size() == 2);
    CHECK_FALSE(w.tools.pasteFailed);
    CHECK(w.tools.paste.empty());
    clean();

    // Closing the box, or opening a form over it, drops its text and what was wrong with it: a Save imports only
    // what is in sight.
    for (const char* hides : {"aiset:tools:add", "aiset:tools:edit:fs", "aiset:tools:paste"}) {
        CAPTURE(std::string(hides));
        if (!w.tools.showPaste) press("aiset:tools:paste");
        w.tools.paste = "not json";
        w.settle();
        press("aiset:tools:import");
        REQUIRE(w.tools.pasteFailed);
        press(hides);
        CHECK_FALSE(w.tools.showPaste);
        CHECK(w.tools.paste.empty());
        CHECK_FALSE(w.tools.pasteFailed);
        CHECK(w.tools.pasteMessage.empty());
        if (w.tools.editing >= 0) press("aiset:tools:cancel");
    }
    CHECK(w.tools.servers.size() == 2);

    // Revert takes what the file has; a change outside does not take what is here.
    press("aiset:tools:remove:fs");
    CHECK_FALSE(tool_servers_changed(w.tools));
    press("aiset:tools:remove:scenario");
    fa::ai::AiConfig other;
    other.toolServers = w.tools.saved;
    other.toolServers[0].note = "written by another program";
    read_tool_servers(w.tools, other, 2);
    CHECK(w.tools.servers.empty());
    CHECK(w.tools.changedOutside);
    w.settle();
    CHECK(w.node("aiset:tools:reread"));
    // Writing over that file is another button: the person presses what says it.
    CHECK(w.node("aiset:tools:save-over"));
    CHECK_FALSE(w.node("aiset:tools:save"));
    press("aiset:tools:save-over");
    CHECK(w.toolsAsked.save);
    CHECK(w.toolsAsked.saveOver);
    press("aiset:tools:revert");
    CHECK(w.tools.servers.size() == 1);

    // An agent reads; adding a server (a program that is run, a key) is the person's.
    for (const char* name :
         {"aiset:tools:add", "aiset:tools:paste", "aiset:tools:paste-text", "aiset:tools:import", "aiset:tools:name",
          "aiset:tools:url", "aiset:tools:command", "aiset:tools:args", "aiset:tools:env:0:value",
          "aiset:tools:header:0:value", "aiset:tools:key", "aiset:tools:apply", "aiset:tools:save",
          "aiset:tools:save-over", "aiset:tools:test:scenario", "aiset:tools:form-test", "aiset:tools:enabled:scenario",
          "aiset:tools:remove:scenario"}) {
        CAPTURE(std::string(name));
        CHECK(agent_node_access("editor/settings", name, false, false).person);
    }
}

TEST_CASE("settings window: the feedback page asks for a mode, says what waits and never lists the credential") {
    using namespace fa::editor;
    Window w;
    const std::string credential = "made-up-credential-74Ty";
    w.share.credential = credential;
    w.share.raw = {{"credential", credential}};
    w.shareRest.projectDir = w.dir.string();
    w.shareRest.projectName = "game";
    w.window.show("feedback");
    w.settle();
    const auto press = [&](const std::string& name, const char* row) {
        CAPTURE(name);
        w.window.go_to(row);
        w.settle();
        const toolui::Node* n = w.node(name);
        REQUIRE(n);
        if (!n->shown || n->rect.y < n->clip.y || n->rect.y + n->rect.h > n->clip.y + n->clip.h) {
            (void)w.shell.ui().scroll_into_view(n->id);
            w.settle();
            n = w.node(name);
            REQUIRE(n);
        }
        w.click(*n);
    };
    for (const char* name : {"share:settings:mode:always", "share:settings:mode:ask", "share:settings:mode:never",
                             "share:settings:installid", "share:settings:signin", "share:settings:sendnow",
                             "share:settings:project:default", "share:settings:project:effective"}) {
        CAPTURE(name);
        CHECK(w.node(name));
        CHECK(agent_access(name).person);
    }
    CHECK(w.registry().find(credential) == std::string::npos);

    press("share:settings:mode:ask", "feedback.mode");
    CHECK(w.shareAsked.mode == fa::ShareMode::Ask);
    press("share:settings:project:never", "feedback.project");
    REQUIRE(w.shareAsked.projectMode.has_value());
    CHECK(*w.shareAsked.projectMode == fa::ShareMode::Never);

    // Nothing waits and nothing is chosen: neither sending nor signing in (no client in this build) does anything.
    press("share:settings:sendnow", "feedback.outbox");
    press("share:settings:signin", "feedback.github");
    press("share:settings:resetid", "feedback.id");
    CHECK_FALSE(w.shareAsked.sendNow);
    CHECK_FALSE(w.shareAsked.signIn);
    CHECK_FALSE(w.shareAsked.resetId);

    w.share.mode = fa::ShareMode::Ask;
    w.share.installId = "1f0d6c1e-8a52-4a0e-9b43-2f7f2f9d7a11";
    w.shareRest.hasSignInClient = true;
    w.shareStatus["outbox"] = {{"queued", 2}, {"waitingForConfirmation", 1}};
    w.shell.ui().invalidate();
    w.settle();
    press("share:settings:sendnow", "feedback.outbox");
    press("share:settings:review", "feedback.outbox");
    press("share:settings:signin", "feedback.github");
    press("share:settings:resetid", "feedback.id");
    CHECK(w.shareAsked.sendNow);
    CHECK(w.shareAsked.review);
    CHECK(w.shareAsked.signIn);
    CHECK(w.shareAsked.resetId);

    w.shareRest.signingIn = true;
    w.shareRest.code = "ABCD-1234";
    w.shareRest.address = "https://github.com/login/device";
    w.shell.ui().invalidate();
    w.settle();
    CHECK(w.node("share:settings:code"));
    CHECK(w.node("share:settings:url"));
    CHECK(w.node("share:settings:open"));
    CHECK(w.node("share:settings:cancel"));
    CHECK(w.registry().find(credential) == std::string::npos);
}

TEST_CASE("settings window: what the Graphics page reads is read a frame after the window opens, not in its first") {
    const stdfs::path root(fa::fs::make_temp_dir("fa_editor_graphics_ahead").value());
    const stdfs::path dir = Window::make_project(root);
    auto ed = std::make_unique<fa::editor::Editor>(fa::EditorOptions{});
    ed->engine_ = std::make_unique<fa::Engine>();
    fa::EngineConfig config;
    config.projectDir = dir.generic_string();
    config.headless = true;
    config.graphics = false;
    config.hotReload = false;
    config.editorMode = true;
    std::string err;
    REQUIRE_MESSAGE(ed->engine_->init(config, nullptr, &err), err);
    ed->projectDir_ = dir.generic_string();
    ed->shell_ = std::make_unique<fa::editor::Shell>(root / "layout.json", root / "missing.ini", [](std::size_t) {});
    ed->shell_->set_panel_body("settings", [&] { ed->declare_settings_panel(); }, true);
    const auto frame = [&] {
        ed->wakes_.begin_frame(ed->time_ += 1.0 / 60.0);
        auto flags = ed->panel_flags();
        ed->shell_->sync(flags);
        ed->shell_->begin(1440, 900, 1.0f, 0.0f);
        ed->shell_->declare_dock();
        ed->shell_->end(flags);
        ed->update_settings_panel();
    };
    ed->settings_dock().window.show("interface");
    ed->showSettings_ = true;
    ed->open_panel("settings");
    frame();
    CHECK(ed->graphicsSupport_.is_null());  // not in the frame that opens the window
    frame();
    frame();
    CHECK_FALSE(ed->graphicsSupport_.is_null());
    CHECK(ed->graphicsDir_ == ed->projectDir_);
    CHECK_FALSE(ed->graphicsSupportStale_);

    ed->shell_.reset();
    ed->engine_->shutdown();
    ed.reset();
    std::error_code ec;
    stdfs::remove_all(root, ec);
}
