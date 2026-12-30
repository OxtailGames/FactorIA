// The Settings window inside an Editor and its shell (headless, no GPU): what only the two together do.

#include <atomic>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <mutex>
#include <memory>
#include <random>
#include <string>
#include <thread>

#include "doctest.h"
#include "ai_memory_model.h"
#include "editor_internal.h"
#include "fa/ai/memory.h"
#include "fa/platform/clipboard.h"
#include "fa/editor/agent_ui.h"
#include "fa/runtime/engine.h"
#include "settings_dock.h"

namespace fa::editor {

namespace {

namespace stdfs = std::filesystem;

struct SettingsRig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    std::shared_ptr<std::atomic<bool>> release = std::make_shared<std::atomic<bool>>(false);  // lets a download end

    // `welcome`: no project is open, and the window stands alone over the start screen.
    explicit SettingsRig(bool welcome = false) {
        dir = stdfs::temp_directory_path() / ("fa_settings_editor_" + std::to_string(std::random_device{}()));
        stdfs::create_directories(dir / "scenes");
        write("factoria.json", R"({"format":"factoria.project/1","name":"S","id":"com.example.s",)"
                               R"("mainScene":"scenes/main.scene.json"})");
        write("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[]})");
        ed = std::make_unique<Editor>(EditorOptions{});
        if (welcome) {
            ed->autotest_ = true;  // never the person's own files
            ed->setupTestContext_ = setup_context();
            return;
        }
        ed->engine_ = std::make_unique<Engine>();
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.editorMode = true;
        std::string err;
        REQUIRE_MESSAGE(ed->engine_->init(c, nullptr, &err), err);
        ed->projectDir_ = dir.generic_string();
        ed->install_command_overrides();
        REQUIRE(ed->engine_->commands().call("scene.load", Json{{"path", "scenes/main.scene.json"}}).ok);
        ed->sync_scene_path();

        ed->setupTestContext_ = setup_context();
        ed->shell_ = std::make_unique<Shell>(dir / ".factoria" / "layout.json", dir / ".factoria" / "old.ini",
                                             [](std::size_t) {});
        ed->shell_->set_panel_body("settings", [this] { ed->declare_settings_panel(); }, true);
        ed->shell_->layout().reset(ed->shell_->panels());
    }
    SetupContext setup_context() const {
        SetupContext fake;  // looks at nothing of this computer, runs nothing, and a download waits for `release`
        fake.env = [](const std::string&) { return std::string(); };
        fake.home = (dir / "home").generic_string();
        fake.machineConfigPath = (dir / "export.json").generic_string();
        fake.executableDir = (dir / "no-exe").generic_string();
        fake.applicationsDir = (dir / "no-apps").generic_string();
        fake.run = [](const ProcessOptions&) -> Result<ProcessResult> { return make_error("no programs in a test"); };
        fake.download = [open = release](const DownloadRequest&) {
            while (!open->load()) std::this_thread::sleep_for(std::chrono::milliseconds(2));
            DownloadResult refused;
            refused.error = make_error("no downloads in a test");
            return refused;
        };
        fake.toolchainSearch = AndroidToolchainSearch{};
        fake.toolchainSearch->env = fake.env;
        return fake;
    }
    ~SettingsRig() {
        release->store(true);
        ed->setupJob_.wait();
        ed->shell_.reset();
        if (ed->engine_) ed->engine_->shutdown();
        ed.reset();
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }

    void write(const char* path, const std::string& text) const { std::ofstream(dir / path, std::ios::binary) << text; }
    toolui::Ui& ui() const { return ed->shell_->ui(); }
    SettingsDock& dock() const { return ed->settings_dock(); }

    void frame() {
        ed->uiFrame_ += 1;
        ed->wakes_.begin_frame(ed->time_ += 1.0 / 60.0);
        if (!ed->engine_) {
            ed->welcome_settings_step(1600, 1000, 1.0f, 0.0f);
            return;
        }
        auto flags = ed->panel_flags();
        ed->shell_->sync(flags);
        ed->shell_->begin(1600, 1000, 1.0f, 0.0f);
        ed->shell_->declare_dock();
        ed->declare_settings_dialogs();
        ed->shell_->end(flags);
        ed->update_settings_panel();
        ed->poll_platform_settings();
        if (ed->pendingFocus_) {
            ed->shell_->show_window(ed->pendingFocus_);
            ed->pendingFocus_ = nullptr;
        }
    }
    void settle() {
        for (int i = 0; i < 4; ++i) frame();
    }
    // The node of the last build that the window knows as `mark`, "" when it is not there.
    std::string node(const std::string& mark) const {
        for (const auto& [name, id] : dock().window.nodes())
            if (name == mark) return id;
        return {};
    }
    void click(const std::string& id) {
        const toolui::Node* at = ui().find(id);
        REQUIRE_MESSAGE(at, id);
        const auto r = at->rect;
        ui().feed(toolui::InputEvent::down(r.x + r.w / 2, r.y + r.h / 2));
        ui().feed(toolui::InputEvent::up(r.x + r.w / 2, r.y + r.h / 2));
        settle();
    }

    // Holds every reading of the settings made aside at its first look at the environment, until it is opened.
    std::shared_ptr<std::atomic<bool>> hold_reading() const {
        auto open = std::make_shared<std::atomic<bool>>(false);
        ed->platformSettings_.env = [open, ui = std::this_thread::get_id()](const std::string&) {
            while (std::this_thread::get_id() != ui && !open->load())
                std::this_thread::sleep_for(std::chrono::milliseconds(2));
            return std::string();
        };
        return open;
    }
    bool says(const std::string& words) const {
        for (const toolui::Node& n : ui().nodes())
            if (std::string(n.text) == words) return true;
        return false;
    }
    // Frames until `done`, at most some seconds.
    template <class Done>
    bool wait(Done&& done) {
        for (int i = 0; i < 3000 && !done(); ++i) {
            std::this_thread::sleep_for(std::chrono::milliseconds(2));
            frame();
        }
        return done();
    }
};

// An ai.json of the rig's folder as the editor's own, and no provider is looked for (a program, a local server).
struct ToolsFile {
    SettingsRig& r;
    std::string path;
    static constexpr const char* kOne = R"({"mcpServers":{"mine":{"url":"https://a.example.test/mcp"}}})";
    static constexpr const char* kTheirs =
        R"({"mcpServers":{"mine":{"url":"https://a.example.test/mcp"},"theirs":{"url":"https://t.example.test/mcp"}}})";

    explicit ToolsFile(SettingsRig& rig) : r(rig), path((rig.dir / "ai.json").generic_string()) {
        write(kOne);
        auto cfg = ai::load_config(path);
        REQUIRE(cfg.ok());
        REQUIRE_FALSE(cfg->providers.empty());
        {
            std::lock_guard<std::mutex> lock(r.ed->aiMu_);
            r.ed->aiConfig_ = *cfg;
        }
        r.ed->aiDetected_ = true;
        r.ed->aiDetecting_ = true;
        REQUIRE(r.ed->ai_user_config().sourcePath == path);  // never the computer's own
    }
    ~ToolsFile() { r.ed->aiDetecting_ = false; }
    void write(const std::string& text) const { r.write("ai.json", text); }
    std::string bytes() const {
        std::ifstream in(r.dir / "ai.json", std::ios::binary);
        return std::string(std::istreambuf_iterator<char>(in), {});
    }
    // The tools page opened, and an edit of the server's note that is not saved.
    void edit() const {
        r.ed->open_settings("tools");
        r.settle();
        REQUIRE(r.dock().tools.servers.size() == 1);
        r.dock().tools.servers[0].note = "typed here";
        r.settle();
    }
    void close() const {
        r.ed->showSettings_ = false;
        r.ed->settings_panel_closed();
        r.settle();
    }
    void answer(const char* mark) const {
        for (const auto& [name, node] : r.dock().dialogNodes)
            if (name == mark) {
                r.click(node);
                return;
            }
        FAIL("no button " << mark);
    }
};

}  // namespace

TEST_CASE("settings window: tool servers are never written over an ai.json that changed or does not load") {
    SettingsRig r;
    ToolsFile f(r);
    f.edit();
    f.write(ToolsFile::kTheirs);  // another program, and the editor has not read it again
    CHECK_FALSE(r.ed->save_unsaved_tool_servers());
    CHECK(f.bytes() == ToolsFile::kTheirs);
    CHECK(r.dock().tools.changedOutside);
    CHECK_FALSE(r.ed->save_unsaved_tool_servers());  // asking again does not turn into "save anyway"
    std::string failed;
    CHECK_FALSE(r.ed->save_all_unsaved(&failed));
    CHECK(f.bytes() == ToolsFile::kTheirs);

    const std::string broken = "{\"mcpServers\":{\"a\":{\"apiKey\":\"sk-live-9\ttail\"}}}";
    f.write(broken);
    CHECK_FALSE(r.ed->save_unsaved_tool_servers());
    CHECK_FALSE(r.ed->save_tool_server_list(true));  // "Save anyway" writes over no file that does not load
    CHECK(f.bytes() == broken);
    CHECK(r.dock().tools.saveError.find("sk-live") == std::string::npos);

    f.write(ToolsFile::kTheirs);
    CHECK(r.ed->save_tool_server_list(true));
    CHECK(f.bytes().find("typed here") != std::string::npos);
    CHECK(f.bytes().find("theirs") == std::string::npos);
}

TEST_CASE("settings window: an agent cannot save the tool servers, by the question's button or by the save itself") {
    SettingsRig r;
    ToolsFile f(r);
    f.edit();
    CHECK(std::string_view(switch_save_mark(r.ed->unsaved_things())) == "switch:save-setup");
    CHECK(agent_node_access("switch:save-setup", {}, true, false).person);
    r.ed->agentPressInTest_ = true;
    std::string failed;
    CHECK_FALSE(r.ed->save_all_unsaved(&failed));
    CHECK(failed == "Tool servers have unsaved changes.");
    CHECK_FALSE(r.ed->save_unsaved_tool_servers());
    CHECK_FALSE(r.ed->save_tool_server_list(false));
    CHECK_FALSE(r.ed->save_tool_server_list(true));
    CHECK(f.bytes() == ToolsFile::kOne);
    r.ed->agentPressInTest_ = false;
    CHECK(r.ed->save_all_unsaved(nullptr));
    CHECK(f.bytes().find("typed here") != std::string::npos);
    CHECK(std::string_view(switch_save_mark(r.ed->unsaved_things())) == "switch:save");
}

TEST_CASE("settings window: closing with tool servers not saved asks; keeping, saving, and a change of project") {
    SettingsRig r;
    ToolsFile f(r);
    f.edit();
    f.close();
    REQUIRE(r.ed->aiCloseAsk_);
    f.answer("tools:close-keep");
    CHECK_FALSE(r.ed->aiCloseAsk_);
    CHECK(r.ed->showSettings_);
    CHECK(r.dock().tools.servers[0].note == "typed here");
    CHECK(f.bytes() == ToolsFile::kOne);
    f.close();
    REQUIRE(r.ed->aiCloseAsk_);
    f.answer("tools:close-save");
    CHECK_FALSE(r.ed->aiCloseAsk_);
    CHECK(r.dock().tools.servers.empty());  // and with it what was typed
    CHECK(f.bytes().find("typed here") != std::string::npos);

    // They are this computer's: another project keeps them, and its switch waits for an answer about them.
    f.write(ToolsFile::kOne);
    REQUIRE(r.ed->ai_user_config_reload().ok());
    f.edit();
    f.close();
    f.answer("tools:close-keep");
    r.ed->reset_platform_settings_state();
    CHECK(r.dock().tools.servers[0].note == "typed here");
    CHECK(std::string_view(switch_save_mark(r.ed->unsaved_things())) == "switch:save-setup");
    r.ed->forget_all_unsaved();
    CHECK(r.ed->unsaved_things().empty());
    CHECK(f.bytes() == ToolsFile::kOne);
}

TEST_CASE("settings window: a language that is not whole is not offered, and one written by hand can be left") {
    SettingsRig r;
    r.ed->systemLanguages_ = {"es-ES", "en-US"};
    r.ed->apply_interface();
    CHECK(r.ed->shell_->strings().language() == "en");
    r.ed->open_settings("interface");
    r.settle();
    CHECK(r.dock().window.row_node("interface.language").empty());
    CHECK_FALSE(r.dock().window.row_node("interface.theme").empty());

    r.ed->interface_.language = "es";
    r.ed->apply_interface();
    r.settle();
    CHECK(r.ed->shell_->strings().language() == "es");
    CHECK_FALSE(r.dock().window.row_node("interface.language").empty());
}

TEST_CASE("settings window: a search goes to any setting of the AI pages the editor draws") {
    SettingsRig r;
    ToolsFile f(r);
    r.ed->autotest_ = true;  // Claude Code is not asked what it has installed
    for (const SettingsRow& row : fa::editor::settings_rows()) {
        if (row.page != "roles" && row.page != "assets" && row.page != "extensions" && row.page != "savers") continue;
        CAPTURE(std::string(row.id));
        r.ed->open_settings("interface");
        r.settle();
        r.dock().window.go_to(row.id);
        r.settle();
        CHECK(r.dock().window.page() == row.page);
        CHECK(r.dock().window.lit() == row.id);
        const std::string node = r.dock().window.row_node(row.id);
        CHECK(!node.empty());
        CHECK(r.ui().find(node) != nullptr);
    }
    CHECK(f.bytes() == ToolsFile::kOne);  // looking writes nothing
}

TEST_CASE("settings window: closing with AI pages not saved asks and says where, and an agent saves none of them") {
    SettingsRig r;
    ToolsFile f(r);
    r.ed->autotest_ = true;  // Claude Code is not asked what it has installed
    r.ed->open_settings("roles");
    r.settle();
    CHECK(r.ed->ai_unsaved_things().empty());  // looking at a page is not a change
    r.ed->aiRolesEdit_["fast"].effort = "low";
    r.ed->open_settings("assets");
    r.settle();
    r.ed->aiSettings_.limRun += 1.0;
    r.ed->open_settings("savers");
    r.settle();
    r.ed->aiSettings_.ext.savers.loopGuard = false;
    r.settle();
    const auto things = r.ed->unsaved_things();
    REQUIRE(things.size() == 3);
    for (const UnsavedThing& thing : things) CHECK(thing.person);
    CHECK(std::string_view(switch_save_mark(things)) == "switch:save-setup");
    for (const char* mark : {"ai:roles:save",
                             "ai:roles:save-defaults",
                             "aiset:save",
                             "aiset:save-defaults",
                             "aiset:savelimits",
                             "aiset:key:openai",
                             "aiset:key-remove:openai",
                             "aiset:ext:save",
                             "aiset:ext:trust",
                             "aiset:ext:untrust",
                             "aiset:ext:hooks-import",
                             "aiset:eco:add",
                             "aiset:eco:confirm",
                             "aiset:eco:entry",
                             "aiset:saver:fact-accept:0",
                             "aiset:saver:group-accept:0",
                             "aiset:project:accept",
                             "aiset:project:delete-ok",
                             "tools:close-save",
                             "tools:close-discard"}) {
        CAPTURE(std::string(mark));
        CHECK(agent_node_access("editor/x", mark, true, false).person);
    }

    r.ed->agentPressInTest_ = true;
    std::string failed;
    CHECK_FALSE(r.ed->save_all_unsaved(&failed));
    CHECK_FALSE(r.ed->save_ai_roles(false));
    CHECK_FALSE(r.ed->save_ai_roles(true));
    CHECK_FALSE(r.ed->ai_settings_save_assets(false));
    CHECK_FALSE(r.ed->save_ai_limits());
    CHECK_FALSE(r.ed->save_ai_extensions());
    CHECK(f.bytes() == ToolsFile::kOne);
    r.ed->agentPressInTest_ = false;

    f.close();
    REQUIRE(r.ed->aiCloseAsk_);
    CHECK(r.says("Changes, or something typed, that is not saved on: Roles, Assets, Token savers."));
    f.answer("tools:close-keep");
    CHECK(r.ed->showSettings_);
    CHECK(r.dock().window.page() == "savers");  // the page in front, which holds a change
    CHECK(r.ed->ai_unsaved_things().size() == 3);

    f.close();
    f.answer("tools:close-save");
    CHECK_FALSE(r.ed->aiCloseAsk_);
    CHECK_FALSE(r.ed->showSettings_);
    CHECK(r.ed->unsaved_things().empty());
    std::ifstream project(r.ed->ai_project_settings_path(), std::ios::binary);  // where Save writes the roles
    CHECK(std::string(std::istreambuf_iterator<char>(project), {}).find("\"low\"") != std::string::npos);
    CHECK(f.bytes().find("\"loopGuard\": false") != std::string::npos);
    CHECK(f.bytes().find("mine") != std::string::npos);  // what the pages do not write is still there

    r.ed->open_settings("extensions");
    r.settle();
    r.ed->aiSettings_.ext.inherit = !r.ed->aiSettings_.ext.inherit;
    const std::string before = f.bytes();
    f.close();
    REQUIRE(r.ed->aiCloseAsk_);
    f.answer("tools:close-discard");
    CHECK(r.ed->unsaved_things().empty());
    CHECK(f.bytes() == before);
}

TEST_CASE("settings window: a provider's key typed on the Assets page is not listed, logged, copied, undone or kept") {
    const std::string secret = "sk-made-up-7Qz";
    SettingsRig r;
    ToolsFile f(r);
    r.ed->autotest_ = true;
    f.write(R"({"assets":{"model3d":{"provider":"meshy"}}})");
    REQUIRE(r.ed->ai_user_config_reload().ok());
    r.ed->open_settings("assets");
    r.settle();
    const auto registry = [&] {
        std::string out;
        for (const toolui::Node& n : r.ui().nodes()) {
            out += n.name + '\n' + n.text + '\n' + n.tooltip + '\n' + n.reason + '\n' + n.value.dump() + '\n';
            if (n.valueOnRequest) out += n.valueOnRequest().dump() + '\n';
        }
        return out;
    };
    r.ui().clipboard().set("untouched");
    const std::uint64_t logged = fa::log_last_seq();
    const std::uint8_t command = r.ui().input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl;
    const auto key = [&](toolui::UiKey k, std::uint8_t mods = 0) {
        r.ui().feed(toolui::InputEvent::key_down(k, mods));
        r.ui().feed(toolui::InputEvent::key_up(k, mods));
        r.settle();
    };
    const auto copy_all = [&] {
        key(toolui::UiKey::A, command);
        key(toolui::UiKey::C, command);
    };
    const std::string field = r.node("aiset:key:meshy");
    REQUIRE_FALSE(field.empty());
    r.dock().window.go_to("assets.keys");
    r.settle();
    r.click(r.node("aiset:key:meshy"));
    r.ui().feed(toolui::InputEvent::typed(secret, 100.0));
    r.settle();
    REQUIRE(r.ed->aiSettings_.keys["meshy"] == secret);
    CHECK(registry().find(secret) == std::string::npos);
    copy_all();
    CHECK(r.ui().clipboard().get() == "untouched");

    r.click(r.node("aiset:save"));
    CHECK(f.bytes().find(secret) != std::string::npos);  // kept where the key belongs
    CHECK(r.ed->aiSettings_.keys.empty());               // and nowhere in the editor
    CHECK(registry().find(secret) == std::string::npos);
    r.click(r.node("aiset:key:meshy"));
    key(toolui::UiKey::Z, command);
    copy_all();
    CHECK(r.ui().clipboard().get() == "untouched");
    CHECK(registry().find(secret) == std::string::npos);
    CHECK(r.ed->aiSettings_.keys.empty());
    for (const fa::LogEntry& entry : fa::recent_logs(4096))
        if (entry.seq > logged) CHECK(entry.message.find(secret) == std::string::npos);

    // Typed and dropped with the question: gone.
    r.ui().feed(toolui::InputEvent::typed("sk-other-3Kp", 200.0));
    r.settle();
    f.close();
    REQUIRE(r.ed->aiCloseAsk_);
    f.answer("tools:close-discard");
    CHECK(r.ed->aiSettings_.keys.empty());
    CHECK(f.bytes().find("sk-other") == std::string::npos);
}

TEST_CASE("settings window: a platform page reads its files aside, says so only when slow, and keeps the row asked") {
    SettingsRig r;
    const auto open = r.hold_reading();
    r.ed->open_settings("android");
    r.settle();
    r.dock().window.go_to("android.minSdk");
    r.settle();
    CHECK_FALSE(r.ed->platformSettings_.loaded());  // nothing was read on this thread
    CHECK(r.node("platform:field:android.minSdk").empty());
    CHECK(r.node("platform:save").empty());
    const std::string words = "Reading the settings...";
    r.dock().platformReadSince = std::chrono::steady_clock::now() + std::chrono::hours(1);
    r.frame();
    CHECK_FALSE(r.says(words));  // a quick reading shows no word
    r.dock().platformReadSince = std::chrono::steady_clock::now() - std::chrono::seconds(1);
    r.settle();
    r.settle();
    CHECK(r.says(words));
    open->store(true);
    REQUIRE(r.wait([&] { return r.ed->platformSettings_.loaded(); }));
    r.settle();
    CHECK_FALSE(r.says(words));
    const std::string row = r.dock().window.row_node("android.minSdk");
    REQUIRE_FALSE(row.empty());
    CHECK(r.ui().focus().rfind(row + "/", 0) == 0);  // the search still got there
}

TEST_CASE("settings window: a late reading is dropped, and the settings are checked once per change") {
    SettingsRig r;
    const auto open = r.hold_reading();
    r.ed->open_settings("android");
    r.settle();
    REQUIRE(r.dock().platformRead.valid());
    r.ed->platformSettings_.load(r.ed->projectDir_);  // read meanwhile, and edited
    r.ed->platformSettings_.project.android.versionCode = 12;
    open->store(true);
    REQUIRE(r.wait([&] { return !r.dock().platformRead.valid(); }));
    CHECK(r.ed->platformSettings_.project.android.versionCode == 12);
    r.settle();
    REQUIRE_FALSE(r.node("platform:save").empty());
    const std::size_t checked = r.ed->platformSettings_.checks();
    r.settle();
    r.settle();
    CHECK(r.ed->platformSettings_.checks() == checked);
    r.ed->platformSettings_.project.android.versionCode = 13;
    r.settle();
    CHECK(r.ed->platformSettings_.checks() == checked + 1);
}

TEST_CASE("settings window: the setup log follows the newest line after its list is full") {
    SettingsRig r;
    SetupInstallOptions cmake;
    cmake.component = "cmake";
    cmake.force = true;  // on Linux and Windows it installs nothing otherwise, and the job would be over at once
    REQUIRE(r.ed->setupJob_.start(cmake, r.ed->make_setup_context()));  // stays in its download until the test ends
    r.ed->setupJob_.add_line("starting");  // the log shows once it has a line, and the job's own thread may be late
    r.ed->open_settings("setup");
    r.settle();
    const std::string log = r.node("setup:log");
    REQUIRE_FALSE(log.empty());
    r.click(log + "/header");

    std::string area;
    for (const toolui::Node& n : r.ui().nodes()) {
        const std::string id(n.id);
        if (id.rfind(log + "/", 0) == 0 && id.size() > 6 && id.compare(id.size() - 6, 6, "/lines") == 0) area = id;
    }
    REQUIRE_FALSE(area.empty());
    // How far the newest line is below what is shown, in pixels.
    const auto below = [&] {
        const toolui::Node* content = r.ui().find(area + "/content");
        const toolui::Node* outer = r.ui().find(area);
        REQUIRE(content);
        REQUIRE(outer);
        return content->rect.h - outer->rect.h - r.ui().scroll_offset(area).y;
    };
    for (std::size_t i = 0; i < SetupJob::kMaxLines + 10; ++i) r.ed->setupJob_.add_line("line " + std::to_string(i));
    r.settle();
    CHECK(below() <= 4.0f);
    for (int i = 0; i < 8; ++i) {  // the list stays at its limit; these take several rows each
        std::string words;
        for (int k = 0; k < 60; ++k) words += "unpacking ";
        r.ed->setupJob_.add_line(words);
        r.settle();
    }
    CHECK(r.ed->setupJob_.recent_lines().size() == SetupJob::kMaxLines);
    CHECK(below() <= 4.0f);
}

TEST_CASE("settings window: the license dialog lays out only the lines in sight, and Escape still declines") {
    SettingsRig r;
    std::string text;
    for (int i = 1; i <= 2000; ++i) text += "clause " + std::to_string(i) + "\r\n";
    r.ed->setupPending_.component = "android";
    r.ed->setupLicenseOpen_ = true;
    r.ed->setupLicense_.set(SetupLicenseLoad::State::Ready, {{"license", "The license", text}});
    r.ed->open_settings("setup");
    r.settle();
    const std::string shown = [&] {
        for (const auto& [name, id] : r.dock().dialogNodes)
            if (name == "setup:license-text") return id;
        return std::string();
    }();
    REQUIRE(r.ui().find(shown));
    CHECK(r.ui().nodes().size() < 200);  // not one for each line of the text
    CHECK(r.dock().license.buffer().line_count() == 2001);
    r.click(shown);
    CHECK(r.ed->setupLicenseOpen_);
    r.ui().feed(toolui::InputEvent::key_down(toolui::UiKey::Escape));
    r.ui().feed(toolui::InputEvent::key_up(toolui::UiKey::Escape));
    r.settle();
    CHECK_FALSE(r.ed->setupLicenseOpen_);
}

TEST_CASE("settings window: the Memory page reads the file aside, asks for frames until it has it and then stops") {
    SettingsRig r;
    for (int i = 0; i < 40; ++i) {
        ai::MemoryEntry e;
        e.kind = "fact";
        e.text = "Entry " + std::to_string(i);
        e.source = "user";
        REQUIRE(ai::memory_upsert(r.dir.generic_string(), e).ok());
    }
    r.ed->open_settings("memory");
    for (int i = 0; i < 10 && !r.ed->aiMemory_; ++i) r.frame();
    REQUIRE(r.ed->aiMemory_);
    toolui::Ui& ui = r.ed->shell_->ui();
    const auto wake_in = [&] { return ui.next_frame(ui.now(), {1600, 1000, 1.0f}).wakeIn; };
    // The answer is taken by a later build, never by the one that asked for it.
    CHECK(r.ed->aiMemory_->reading());
    CHECK(wake_in() >= 0.0);
    CHECK(wake_in() <= 0.05);
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(20);
    while (r.ed->aiMemory_->reading() && std::chrono::steady_clock::now() < deadline) {
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
        r.frame();
    }
    r.settle();
    CHECK_FALSE(r.ed->aiMemory_->reading());
    CHECK(r.ed->aiMemory_->entries().size() == 40);
    CHECK_FALSE(r.node("mem:list").empty());
    CHECK(r.node("mem:empty").empty());
    CHECK((wake_in() < 0.0 || wake_in() > 0.05));  // what is left is the look at the file once a second
}

namespace {

// The rig with an ai.json of its own (ToolsFile), an Assets, a limits, a savers and an extensions change not saved.
void dirty_ai_pages(SettingsRig& r) {
    r.ed->open_settings("extensions");
    r.settle();
    r.ed->open_settings("assets");
    r.settle();
    REQUIRE(r.ed->aiSettings_.loaded);
    r.ed->aiSettings_.sources.onlyListed = !r.ed->aiSettings_.sources.onlyListed;
    r.ed->aiSettings_.limRun = 7;
    r.ed->aiSettings_.ext.savers.loopGuard = false;
}

ai::AiConfig file_of(const ToolsFile& file) {
    auto cfg = ai::load_config(file.path);
    REQUIRE(cfg.ok());
    return *cfg;
}

}  // namespace

TEST_CASE("settings window: saving one AI page keeps what the others have not saved, and Save all writes all") {
    SettingsRig r;
    ToolsFile file(r);
    dirty_ai_pages(r);
    const bool onlyListed = r.ed->aiSettings_.sources.onlyListed;
    REQUIRE(r.ed->ai_unsaved_things().size() == 2);  // assets (with the limits) and the savers

    SUBCASE("Assets") {
        REQUIRE(r.ed->ai_settings_save_assets(false));
        CHECK(r.ed->ai_extensions_pending());
        CHECK_FALSE(r.ed->aiSettings_.ext.savers.loopGuard);
        CHECK(r.ed->ai_limits_edited());
        CHECK(r.ed->aiSettings_.limRun == 7);
    }
    SUBCASE("deleting the project's AI file") {
        r.ed->ai_project_delete_file();
        CHECK(r.ed->ai_extensions_pending());
        CHECK(r.ed->ai_limits_edited());
    }
    SUBCASE("the savers") {
        REQUIRE(r.ed->save_ai_extensions());
        CHECK(r.ed->aiSettings_.sources.onlyListed == onlyListed);
        CHECK(r.ed->ai_settings_dirty(r.ed->aiSettings_.base));
        CHECK(r.ed->aiSettings_.limRun == 7);
        CHECK(r.ed->ai_limits_edited());
    }
    SUBCASE("the limits") {
        REQUIRE(r.ed->save_ai_limits());
        CHECK(r.ed->ai_settings_dirty(r.ed->aiSettings_.base));
        CHECK(r.ed->ai_extensions_pending());
    }
    SUBCASE("all of them, from the question of closing or quitting") {
        REQUIRE(r.ed->save_ai_drafts());
        CHECK(r.ed->ai_unsaved_things().empty());
        CHECK(file_of(file).limits.maxAssetCostPerRunUsd == 7);
        CHECK_FALSE(file_of(file).savers.loopGuard);
        CHECK(r.ed->ai_window_config().assetSources.onlyListed == onlyListed);
    }
}

TEST_CASE("settings window: an AI page is not saved over a file that changed outside unless the person says so") {
    SettingsRig r;
    ToolsFile file(r);
    const auto press = [&](const char* mark) {
        r.settle();
        const std::string node = r.node(mark);
        REQUIRE_MESSAGE(!node.empty(), mark);
        r.ui().scroll_into_view(node);
        r.settle();
        r.click(node);
    };
    const std::size_t toasts = r.ed->toasts_.size();

    SUBCASE("savers: Save anyway keeps what the other program added") {
        r.ed->open_settings("savers");
        r.settle();
        r.ed->aiSettings_.ext.savers.loopGuard = false;
        const std::string theirs = R"({"extensions":{"skills":{"theirs":{"path":"~/skills/t"}}},)"
                                   R"("savers":{"projectFacts":false}})";
        file.write(theirs);
        CHECK_FALSE(r.ed->save_ai_drafts());
        CHECK(file.bytes() == theirs);
        CHECK(r.ed->toasts_.size() > toasts);  // said where the person is
        CHECK(file_of(file).savers.loopGuard);
        press("aiset:ext:save-over");
        CHECK_FALSE(file_of(file).savers.loopGuard);
        CHECK(file_of(file).extensions.entries.size() == 1);
        CHECK(r.node("aiset:ext:save-over").empty());
    }
    SUBCASE("savers: an extension another program added is no conflict, and stays") {
        r.ed->open_settings("savers");
        r.settle();
        r.ed->aiSettings_.ext.savers.loopGuard = false;
        file.write(R"({"extensions":{"skills":{"theirs":{"path":"~/skills/t"}}}})");
        REQUIRE(r.ed->save_ai_drafts());
        CHECK_FALSE(file_of(file).savers.loopGuard);
        CHECK(file_of(file).extensions.entries.size() == 1);
    }
    SUBCASE("limits: read the file again") {
        r.ed->open_settings("assets");
        r.settle();
        r.ed->aiSettings_.limRun = 7;
        file.write(R"({"limits":{"askAboveUsd":3}})");
        CHECK_FALSE(r.ed->save_ai_limits());
        CHECK(file_of(file).limits.maxAssetCostPerRunUsd == 0);
        press("aiset:limits-reread");
        CHECK(r.ed->aiSettings_.limAsk == 3);
        CHECK(r.ed->aiSettings_.limRun == 0);
        CHECK_FALSE(r.ed->ai_limits_edited());
    }
    SUBCASE("roles") {
        r.ed->open_settings("roles");
        r.settle();
        r.ed->aiRolesEdit_["worker"].model = "mine";
        const std::string theirs = R"({"roles":{"worker":{"provider":"claude-code","model":"theirs"}}})";
        file.write(theirs);
        // Without the project's file in between: these are the person's defaults.
        CHECK_FALSE(r.ed->save_ai_roles(true));
        CHECK(file.bytes() == theirs);
        CHECK(r.ed->aiRolesOutside_);
    }
}

TEST_CASE("settings window: a value typed and changed by another program is not written over after a later re-read") {
    SettingsRig r;
    ToolsFile file(r);
    const auto theirs_limit = R"({"limits":{"maxAssetCostUsd":{"perRun":3}}})";

    SUBCASE("limits: saving the token savers reads the file again and keeps asking") {
        r.ed->open_settings("assets");
        r.settle();
        r.ed->aiSettings_.limRun = 7;
        file.write(theirs_limit);
        r.ed->aiSettings_.ext.savers.loopGuard = false;
        REQUIRE(r.ed->save_ai_extensions());  // another page, which reads ai.json again
        CHECK(r.ed->aiSettings_.limRun == 7);
        CHECK(r.ed->aiSettings_.limOutside);
        CHECK_FALSE(r.ed->save_ai_limits());
        CHECK(file_of(file).limits.maxAssetCostPerRunUsd == 3);
        CHECK(r.ed->save_ai_limits(true));
        CHECK(file_of(file).limits.maxAssetCostPerRunUsd == 7);
        CHECK_FALSE(r.ed->aiSettings_.limOutside);
    }
    SUBCASE("limits: another value of theirs is no collision") {
        r.ed->open_settings("assets");
        r.settle();
        r.ed->aiSettings_.limDay = 7;
        file.write(theirs_limit);
        r.ed->aiSettings_.ext.savers.loopGuard = false;
        REQUIRE(r.ed->save_ai_extensions());
        CHECK_FALSE(r.ed->aiSettings_.limOutside);
        CHECK(r.ed->save_ai_limits());
        CHECK(file_of(file).limits.maxAssetCostPerRunUsd == 3);
        CHECK(file_of(file).limits.maxAssetCostPerDayUsd == 7);
    }
    SUBCASE("sites") {
        r.ed->open_settings("assets");
        r.settle();
        r.ed->aiSettings_.sources.images = {{"https://mine.example.test", ""}};
        file.write(R"({"assetSources":{"images":[{"url":"https://theirs.example.test"}]}})");
        r.ed->aiSettings_.ext.savers.loopGuard = false;
        REQUIRE(r.ed->save_ai_extensions());
        CHECK(r.ed->aiSettings_.assetsOutside);
        CHECK_FALSE(r.ed->ai_settings_save_assets(false));
        CHECK(file_of(file).assetSources.images.front().url == "https://theirs.example.test");
        r.settle();
        CHECK_FALSE(r.node("aiset:save-over").empty());
    }
}

TEST_CASE("settings window: the project's AI settings are not written over a file another writer changed") {
    SettingsRig r;
    ToolsFile file(r);
    const std::string project = fa::fs::path_to_utf8(r.dir);
    // A second editor on this computer: it saves the file and accepts it.
    const auto other = [&](const char* overrides) {
        REQUIRE(ai::save_project_settings(project, Json::parse(overrides), file.path, ai::system_env(), true));
    };
    const std::string at = (r.dir / ".factoria" / "ai" / "settings.json").generic_string();
    const auto bytes = [&] { return fa::fs::read_text(at).value_or(std::string()); };

    SUBCASE("assets") {
        r.ed->open_settings("assets");
        r.settle();
        r.ed->aiSettings_.sources.images = {{"https://mine.example.test", ""}};
        other(R"({"limits":{"maxTurns":9}})");
        const std::string theirs = bytes();
        CHECK_FALSE(r.ed->ai_settings_save_assets(false));
        CHECK(bytes() == theirs);
        CHECK(r.ed->aiSettings_.assetsOutside);
        CHECK(r.ed->aiSettings_.sources.images.size() == 1);  // what was typed stays
        CHECK(r.ed->ai_settings_save_assets(false, true));
        const Json now = Json::parse(bytes());
        CHECK(now.value("limits", Json::object()).value("maxTurns", 0) == 9);  // theirs stays
        CHECK(now.contains("assetSources"));
    }
    SUBCASE("roles") {
        r.ed->open_settings("roles");
        r.settle();
        r.ed->aiRolesEdit_["worker"].model = "mine";
        other(R"({"limits":{"maxTurns":9}})");
        const std::string theirs = bytes();
        CHECK_FALSE(r.ed->save_ai_roles(false));
        CHECK(bytes() == theirs);
        CHECK(r.ed->aiRolesOutside_);
        CHECK(r.ed->save_ai_roles(false, true));
        const Json now = Json::parse(bytes());
        CHECK(now.value("limits", Json::object()).value("maxTurns", 0) == 9);
        CHECK(now.value("roles", Json::object()).value("worker", Json::object()).value("model", "") == "mine");
    }
    SUBCASE("a reset of the editor's own is not a change from outside") {
        other(R"({"limits":{"maxTurns":9},"assetSources":{"images":[{"url":"https://a.example.test"}]}})");
        r.ed->open_settings("assets");
        r.settle();
        r.ed->aiSettings_.sources.audio = {{"https://mine.example.test", ""}};
        REQUIRE(r.ed->ai_project_reset("/limits"));
        CHECK(r.ed->ai_settings_save_assets(false));
    }
}

TEST_CASE("settings window: a plugin installed with Settings closed is in the editor's config") {
    SettingsRig r;
    ToolsFile file(r);
    (void)r.ed->settings_dock();
    REQUIRE_FALSE(r.ed->aiSettings_.loaded);
    file.write(R"({"extensions":{"skills":{"installed":{"path":"~/skills/i"}}}})");
    {
        std::lock_guard<std::mutex> lock(r.ed->aiPluginJob_->mu);
        r.ed->aiPluginJob_->finished = true;
        r.ed->aiPluginJob_->ok = true;
    }
    r.frame();
    CHECK(r.ed->ai_user_config().extensions.entries.size() == 1);
}

TEST_CASE("settings window: a look at a project's extensions begun before Trust does not take the trust back") {
    SettingsRig r;
    ToolsFile file(r);
    stdfs::create_directories(r.dir / ".factoria");
    r.write(".factoria/extensions.json", R"({"skills":{"mine":{"path":"skills/m"}}})");
    r.ed->open_settings("extensions");
    r.settle();
    auto& x = r.ed->aiSettings_.ext;
    REQUIRE(r.wait([&] { return r.dock().extHave && !r.dock().extLook.running(); }));
    REQUIRE_FALSE(x.projectTrusted);
    x.statusAt = -10;
    r.ed->look_at_ai_extensions();  // asked while the project is not trusted
    REQUIRE(ai::trust_project_extensions(ai::extensions_trust_path(r.ed->aiSettings_.path), r.ed->projectDir_,
                                         x.projectHash, x.claudeHash)
                .ok());
    x.projectTrusted = true;
    ++r.ed->aiTrustGen_;  // what the button does
    REQUIRE(r.wait([&] { return x.statusAt >= 0 && !r.dock().extLook.running() && !r.dock().extLook.ready(); }));
    r.settle();
    CHECK(x.projectTrusted);
}

TEST_CASE("settings window: with no project it stands alone, its project pages greyed, and saves a key") {
    const std::string secret = "sk-made-up-9Wd";
    SettingsRig r(true);
    ToolsFile f(r);
    f.write(R"({"assets":{"model3d":{"provider":"meshy"}}})");
    REQUIRE(r.ed->ai_user_config_reload().ok());
    r.ed->open_settings("general");
    r.settle();
    CHECK(r.dock().window.page() == "roles");  // a project's page is not where it opens

    for (const char* mark : {"platform:tab:general", "set:page:trust"}) {
        const std::string id = r.node(mark);
        if (id.empty()) continue;
        const toolui::Node* at = r.ui().find(id);
        REQUIRE(at);
        CHECK_FALSE(at->enabled);
        CHECK(std::string_view(at->reason) == "Open a project first.");
    }
    REQUIRE_FALSE(r.node("platform:tab:general").empty());

    // Every other page is declared with no engine to ask.
    for (const char* page : {"savers", "tools", "extensions", "agents", "setup", "feedback", "roles"}) {
        r.ed->open_settings(page);
        r.settle();
        CHECK(r.dock().window.page() == page);
    }
    // A search reaches a project's row, and its page says why it has none.
    r.dock().window.go_to("graphics.sharpness");
    r.settle();
    CHECK(r.says("Open a project first."));

    r.ed->open_settings("interface");
    r.settle();
    const toolui::Node* names = r.ui().find(r.node("settings:names"));
    REQUIRE(names);
    CHECK_FALSE(names->enabled);
    const toolui::Node* theme = r.ui().find(r.node("set:user:theme"));
    REQUIRE(theme);
    CHECK(theme->enabled);

    r.ed->open_settings("assets");
    r.settle();
    r.dock().window.go_to("assets.keys");
    r.settle();
    r.click(r.node("aiset:key:meshy"));
    r.ui().feed(toolui::InputEvent::typed(secret, 100.0));
    r.settle();
    REQUIRE(r.ed->aiSettings_.keys["meshy"] == secret);
    r.click(r.node("aiset:save"));
    CHECK(f.bytes().find(secret) != std::string::npos);
    CHECK(r.ed->aiSettings_.keys.empty());
    CHECK_FALSE(stdfs::exists(r.dir / ".factoria"));  // no layout and no project file was made

    r.click("editor/alone/header/back");
    CHECK_FALSE(r.ed->showSettings_);
    CHECK_FALSE(r.ed->welcome_settings_open());  // the toolkit's window stays: it is the start screen's
    r.settle();
    CHECK_FALSE(r.ui().find("editor/alone/header/back"));
}

TEST_CASE("settings window: on the start screen a draft not saved is asked about and holds off a project") {
    SettingsRig r(true);
    ToolsFile f(r);
    f.edit();
    CHECK(r.ed->has_unsaved_work());  // what the switch to another project waits for
    CHECK(std::string_view(switch_save_mark(r.ed->unsaved_things())) == "switch:save-setup");

    r.click("editor/alone/header/back");
    REQUIRE(r.ed->aiCloseAsk_);
    REQUIRE(r.ed->shell_);
    f.answer("tools:close-keep");
    CHECK(r.ed->showSettings_);
    CHECK(r.dock().tools.servers[0].note == "typed here");

    std::string failed;
    CHECK(r.ed->save_all_unsaved(&failed));  // the question's "Save and open"
    CHECK(f.bytes().find("typed here") != std::string::npos);
    CHECK_FALSE(r.ed->has_unsaved_work());

    f.write(ToolsFile::kOne);
    REQUIRE(r.ed->ai_user_config_reload().ok());
    r.settle();
    f.edit();
    r.click("editor/alone/header/back");
    f.answer("tools:close-discard");
    r.settle();
    CHECK_FALSE(r.ed->has_unsaved_work());
    CHECK_FALSE(r.ed->welcome_settings_open());
    r.settle();
    CHECK_FALSE(r.ui().find("editor/alone/header/back"));
    CHECK(f.bytes() == ToolsFile::kOne);
}

TEST_CASE("settings window: the field on the start screen offers only what needs no project") {
    SettingsRig r(true);
    ToolsFile f(r);
    r.ed->welcomeAsk_ = true;  // Cmd/Ctrl+K there
    r.ed->open_welcome_settings();
    r.settle();
    REQUIRE(r.ed->quick_);
    CHECK(r.ed->quick_->focused(r.ui()));
    bool settings = false, aiSettings = false;
    for (const QuickFixed& item : r.ed->quick_fixed()) {
        if (item.kind == QuickKind::Panel) {
            CHECK(item.key == "settings");
            settings = true;
        }
        if (item.name == "AI Settings...") aiSettings = item.enabled;
    }
    CHECK(settings);
    CHECK(aiSettings);
}

}  // namespace fa::editor
