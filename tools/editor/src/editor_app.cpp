// Editor application shell: sokol callbacks, project/scene lifecycle, play mode, undo/redo,
// docking layout, toolbar and status bar. The main menu is in main_menu.cpp.
#include "fa/core/engine_version.h"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <set>
#include <system_error>
#include <thread>
#include <utility>
#include <filesystem>
#include <format>

#include "app_icon.h"
#include "autotest_sections.h"
#include "project_windows.h"
#include "recent_projects.h"
#include "undo_inverse.h"
#include "editor_internal.h"
#include "dialogue_panel.h"
#include "music_panel.h"
#include "sound_panel.h"
#include "log_panel.h"
#include "perf_panel.h"
#include "fa/core/build_info.h"
#include "fa/core/command.h"
#include "fa/core/crash.h"
#include "fa/core/deprecation.h"
#include "fa/core/fs.h"
#include "fa/scene/foliage.h"
#include "fa/scene/terrain.h"
#include "fa/scene/wind.h"
#include "fa/core/jobs.h"
#include "imgui_internal.h"
#include "level_model.h"
#include "sokol_app.h"
#include "fa/platform/app.h"
#include "fa/platform/local_date.h"
#include "fa/platform/sokol_entry.h"
#include "ui_backend.h"
#include "fa/tooling/feedback_fixed.h"
#include "fa/tooling/load_order.h"
#include "fa/tooling/serve_web.h"
#include "fa/tooling/setup.h"
#include "fa/tooling/project_keys.h"
#include "fa/tooling/project_trust.h"
#include "fa/tooling/shaders.h"

namespace fa::editor {

Editor* g_editor = nullptr;

namespace {

Key map_key(sapp_keycode k) {
    if (k >= SAPP_KEYCODE_A && k <= SAPP_KEYCODE_Z) return Key(int(Key::A) + (k - SAPP_KEYCODE_A));
    if (k >= SAPP_KEYCODE_0 && k <= SAPP_KEYCODE_9) return Key(int(Key::Num0) + (k - SAPP_KEYCODE_0));
    if (k >= SAPP_KEYCODE_F1 && k <= SAPP_KEYCODE_F12) return Key(int(Key::F1) + (k - SAPP_KEYCODE_F1));
    switch (k) {
        case SAPP_KEYCODE_SPACE: return Key::Space;
        case SAPP_KEYCODE_ENTER:
        case SAPP_KEYCODE_KP_ENTER: return Key::Enter;
        case SAPP_KEYCODE_ESCAPE: return Key::Escape;
        case SAPP_KEYCODE_TAB: return Key::Tab;
        case SAPP_KEYCODE_BACKSPACE: return Key::Backspace;
        case SAPP_KEYCODE_INSERT: return Key::Insert;
        case SAPP_KEYCODE_DELETE: return Key::Delete;
        case SAPP_KEYCODE_LEFT: return Key::Left;
        case SAPP_KEYCODE_RIGHT: return Key::Right;
        case SAPP_KEYCODE_UP: return Key::Up;
        case SAPP_KEYCODE_DOWN: return Key::Down;
        case SAPP_KEYCODE_PAGE_UP: return Key::PageUp;
        case SAPP_KEYCODE_PAGE_DOWN: return Key::PageDown;
        case SAPP_KEYCODE_HOME: return Key::Home;
        case SAPP_KEYCODE_END: return Key::End;
        case SAPP_KEYCODE_LEFT_SHIFT: return Key::LeftShift;
        case SAPP_KEYCODE_RIGHT_SHIFT: return Key::RightShift;
        case SAPP_KEYCODE_LEFT_CONTROL: return Key::LeftControl;
        case SAPP_KEYCODE_RIGHT_CONTROL: return Key::RightControl;
        case SAPP_KEYCODE_LEFT_ALT: return Key::LeftAlt;
        case SAPP_KEYCODE_RIGHT_ALT: return Key::RightAlt;
        case SAPP_KEYCODE_MINUS: return Key::Minus;
        case SAPP_KEYCODE_EQUAL: return Key::Equal;
        case SAPP_KEYCODE_LEFT_BRACKET: return Key::LeftBracket;
        case SAPP_KEYCODE_RIGHT_BRACKET: return Key::RightBracket;
        case SAPP_KEYCODE_BACKSLASH: return Key::Backslash;
        case SAPP_KEYCODE_SEMICOLON: return Key::Semicolon;
        case SAPP_KEYCODE_APOSTROPHE: return Key::Apostrophe;
        case SAPP_KEYCODE_COMMA: return Key::Comma;
        case SAPP_KEYCODE_PERIOD: return Key::Period;
        case SAPP_KEYCODE_SLASH: return Key::Slash;
        case SAPP_KEYCODE_GRAVE_ACCENT: return Key::GraveAccent;
        default: return Key::Unknown;
    }
}

// The autotest types and clicks through its own events (inject_*), which go straight to on_event. The OS's input and
// focus events would get in its way: someone moving the mouse over the window moves the autotest's mouse, and another
// window taking focus makes ImGui drop the keys and characters typed in that frame.
bool autotest_ignores(const sapp_event* e) {
    switch (e->type) {
        case SAPP_EVENTTYPE_KEY_DOWN:
        case SAPP_EVENTTYPE_KEY_UP:
        case SAPP_EVENTTYPE_CHAR:
        case SAPP_EVENTTYPE_MOUSE_DOWN:
        case SAPP_EVENTTYPE_MOUSE_UP:
        case SAPP_EVENTTYPE_MOUSE_SCROLL:
        case SAPP_EVENTTYPE_MOUSE_MOVE:
        case SAPP_EVENTTYPE_MOUSE_ENTER:
        case SAPP_EVENTTYPE_MOUSE_LEAVE:
        case SAPP_EVENTTYPE_TOUCHES_BEGAN:
        case SAPP_EVENTTYPE_TOUCHES_MOVED:
        case SAPP_EVENTTYPE_TOUCHES_ENDED:
        case SAPP_EVENTTYPE_TOUCHES_CANCELLED:
        case SAPP_EVENTTYPE_FOCUSED:
        case SAPP_EVENTTYPE_UNFOCUSED: return true;
        default: return false;
    }
}

}  // namespace

Key engine_key(int sappKeycode) { return map_key(sapp_keycode(sappKeycode)); }

std::string home_dir() {
    const char* h = std::getenv("HOME");
    if (!h) h = std::getenv("USERPROFILE");
    return h ? h : "";
}

std::string lower_str(std::string s) {
    for (char& c : s) c = char(std::tolower(static_cast<unsigned char>(c)));
    return s;
}
bool contains_ci(const std::string& hay, const std::string& needle) {
    if (needle.empty()) return true;
    return lower_str(hay).find(lower_str(needle)) != std::string::npos;
}

std::string editor_window_title(std::string_view version, std::string_view projectName) {
    std::string title = "FactorIA " + std::string(version);
    if (!projectName.empty()) title += " \xE2\x80\x94 " + std::string(projectName);  // U+2014 EM DASH, UTF-8
    return title;
}

// ------------------------------------------------------------------------------------------
// MainThreadQueue
CommandResult MainThreadQueue::call(const std::string& name, const Json& args, const std::atomic<bool>* cancel,
                                    const std::string& tag) {
    auto promise = std::make_shared<std::promise<CommandResult>>();
    auto abandoned = std::make_shared<std::atomic<bool>>(false);
    std::future<CommandResult> fut = promise->get_future();
    // The calling request's own cancel (an MCP client's notifications/cancelled, fa/core/command.h) stops the wait too: a
    // job the main thread has not started is then skipped; one it already runs finishes there.
    const std::atomic<bool>* request = command_cancel_flag();
    auto fail = [&](const char* why) {
        abandoned->store(true);  // the main thread skips the job if it has not started it
        app_wake("command");     // and drops at once one that answers over several frames
        CommandResult r;
        r.ok = false;
        r.error = Json::object({{"code", "unavailable"},
                                {"message", why},
                                {"hint", "The editor is closing or the run was stopped; retry later."}});
        return r;
    };
    {
        std::lock_guard<std::mutex> lock(mu_);
        if (closed_) return fail("editor main thread is not accepting commands");
        jobs_.push_back(Job{name, tag, args, command_context(), promise, abandoned});
    }
    app_wake("command");  // an editor asleep between frames runs it now
    for (;;) {
        if (fut.wait_for(std::chrono::milliseconds(25)) == std::future_status::ready) return fut.get();
        bool closed;
        {
            std::lock_guard<std::mutex> lock(mu_);
            closed = closed_;
        }
        if (closed || (cancel && cancel->load()) || (request && request->load())) return fail("cancelled");
    }
}

std::size_t MainThreadQueue::size() {
    std::lock_guard<std::mutex> lock(mu_);
    return jobs_.size();
}

int MainThreadQueue::pump(const std::function<std::optional<CommandResult>(const std::string&, const Json&)>& run,
                          double budgetMs) {
    std::deque<Job> local;
    {
        std::lock_guard<std::mutex> lock(mu_);
        local.swap(jobs_);
    }
    const auto t0 = std::chrono::steady_clock::now();
    int ran = 0;
    while (!local.empty()) {
        Job j = std::move(local.front());
        local.pop_front();
        if (j.abandoned && j.abandoned->load())
            continue;  // its run was stopped while it waited: nobody wants the answer
        current_ = j.promise;
        currentTag_ = j.tag;
        currentAbandoned_ = j.abandoned;
        std::optional<CommandResult> r;
        {
            CommandContextScope context(
                j.context);  // a command an AI queued is still an AI's, with its set, on the main thread
            r = run(j.name, j.args);
        }
        const bool taken = !current_;
        current_.reset();
        currentTag_.clear();
        currentAbandoned_.reset();
        if (!taken) j.promise->set_value(r ? std::move(*r) : CommandResult{});
        ++ran;
        if (taken) break;  // a sliced command owns the simulation until it finishes: the others wait their turn
        if (std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count() >= budgetMs) break;
    }
    if (!local.empty()) {  // out of time: keep the rest, in order, ahead of anything queued meanwhile
        std::lock_guard<std::mutex> lock(mu_);
        if (closed_) {
            for (Job& j : local) {
                CommandResult r;
                r.error = Json::object({{"code", "unavailable"}, {"message", "editor closing"}});
                j.promise->set_value(r);
            }
        } else {
            jobs_.insert(jobs_.begin(), std::make_move_iterator(local.begin()), std::make_move_iterator(local.end()));
        }
    }
    return ran;
}

void MainThreadQueue::close() {
    std::deque<Job> local;
    {
        std::lock_guard<std::mutex> lock(mu_);
        closed_ = true;
        local.swap(jobs_);
    }
    for (Job& j : local) {
        CommandResult r;
        r.error = Json::object({{"code", "unavailable"}, {"message", "editor closing"}});
        j.promise->set_value(r);
    }
}
void MainThreadQueue::reopen() {
    std::lock_guard<std::mutex> lock(mu_);
    closed_ = false;
}

// ------------------------------------------------------------------------------------------
Editor::Editor(EditorOptions options) : options_(std::move(options)) {
    set_serve_web_blocking(
        false);  // project.serve_web runs on the UI thread here: it starts the server on a helper thread and answers "starting"
}

Editor::~Editor() {
    (void)finish_aside_writes();  // never lost (a test's editor may go without on_cleanup)
    trust_check_join();           // the project's trust check (trust_dialog.cpp)
    ai_stop("editor_closing");
    if (aiDetectThread_.joinable()) aiDetectThread_.join();
    if (aiToolTestCancel_) aiToolTestCancel_->store(true);
    if (aiToolTestThread_.joinable()) aiToolTestThread_.join();
    aiPluginJob_->cancel = true;
    if (aiPluginThread_.joinable()) aiPluginThread_.join();
    fbRetro_->cancel = true;
    if (fbRetroThread_.joinable()) fbRetroThread_.join();
    reset_ai_memory_state();  // a Tidy that is running is cancelled and joined
    if (atThread_.joinable()) atThread_.join();
    atWatchdogStop_ = true;
    if (atWatchdog_.joinable()) atWatchdog_.join();
    examples_.shutdown();  // the Examples tab's list and create: cancelled, joined
    if (updateThread_.joinable()) updateThread_.join();
    if (launcherThread_.joinable()) launcherThread_.join();
    share_.join_all();  // sign-in, flush and AI review threads (they only touch share_)
    phone_.wait();      // Play on phone's start or stop...
    // A Review pick still moving files is given time to finish (killing it could leave a sheet half answered; it takes about a second);
    // one that hangs is killed after kReviewPickShutdownSeconds, so closing never waits minutes.
    review_end_pick_for_shutdown(false);
    devices_.shutdown();      // the Devices panel's threads (a build of "Run on this device" is cancelled)...
    deviceConsole_.cancel();  // ...the Console's commands that wait for a device...
    live_host().stop();       // ...and project.live
    serve_web_shutdown();  // ...the helper thread of project.serve_web, and the server itself: no thread of it outlives the editor
    set_serve_web_blocking(
        true);  // the process-wide setting goes back to the default (a later Editor in the same process sets it again)
}

int Editor::run() {
    g_editor = this;
    const char* at = std::getenv("FA_EDITOR_AUTOTEST");
    autotest_ = at && *at && std::string(at) != "0";
    // Always called, with the autotest flag: the scripted copies and pastes never touch (or read) the user's clipboard,
    // and a normal run (a second Editor in the same process, after an autotest one) goes back to the system clipboard.
    clipboard_use_private(autotest_);
    if (autotest_)
        animateFx_ =
            false;  // captures in Edit draw SpriteFx at time 0 (deterministic); only the section of the toggle turns it on
    if (autotest_)
        set_ui_lock_wait_sec(2.0);  // a scripted click must not fail because a loaded machine held a lock past 0.3 s
    load_recent_projects();         // before any project opens, so opening one never overwrites the history
    atWelcome_ = autotest_ && std::string(at) == "welcome";  // no project: screenshot the Open/New dialog
    if (autotest_ &&
        !atWelcome_)  // FA_EDITOR_AUTOTEST_SECTIONS=K,M: only those sections (checked before a window opens)
        if (const char* sections = std::getenv("FA_EDITOR_AUTOTEST_SECTIONS"); sections && *sections) {
            auto picked = parse_autotest_sections(sections);
            if (!picked) {
                std::fprintf(stderr, "error: %s\nhint: %s\n", picked.error().message.c_str(),
                             picked.error().hint.c_str());
                return 2;
            }
            atSections_ = std::move(*picked);
        }
    AppDesc d;
    windowTitle_ = editor_window_title(FA_ENGINE_VERSION, "");
    d.title = windowTitle_;
    d.icon = editor_window_icon();
    d.dockIcon = editor_dock_icon();
    d.appName = "FactorIA";
    d.width = autotest_ ? 1600 : 1440;
    d.height = autotest_ ? 900 : 860;
    if (autotest_)  // FA_EDITOR_AUTOTEST_SIZE=1024x642: try the autotest on a small display (the macOS CI runner)
        if (const char* size = std::getenv("FA_EDITOR_AUTOTEST_SIZE")) {
            int w = 0, h = 0;
            if (std::sscanf(size, "%dx%d", &w, &h) == 2 && w > 0 && h > 0) {
                d.width = w;
                d.height = h;
            }
        }
    d.vsync = !autotest_;
    d.highDpi = true;
    probe_ = FrameProbe::from_env();
    if (probe_ && probe_->input()) wake_in(probe_->input()->start_after(), "probe");
    d.init = [this] { on_init(); };
    d.frame = [this](double dt) { on_frame(dt); };
    d.needs_frame = [this] { return needs_frame(); };
    d.watch_appearance = true;
    d.event = [](const AppEvent& e) {
        if (g_editor && e.type == AppEvent::Type::AppearanceChanged) g_editor->apply_interface();
    };
    d.cleanup = [this] { on_cleanup(); };
    d.exit_code = [this] { return atFailures_.empty() ? 0 : 1; };  // the autotest fails the process (ctest)
    sapp_desc s = to_sapp_desc(d);
    s.event_cb = [](const sapp_event* e) {
        if (!g_editor || (g_editor->autotest_active() && autotest_ignores(e))) return;
        app_note_window_event(e->type);  // the editor takes the events itself: the loop still has to know about them
        g_editor->on_event(e);
    };
    // Copy and paste: the ImGui backend (imgui_backend.cpp) pastes on sokol_app's CLIPBOARD_PASTED event (which
    // comes after the Ctrl+V key), and both need the clipboard enabled. 1 MB, not sokol's 8 KB: a pasted log or design doc must not be refused.
    s.enable_clipboard = true;
    s.clipboard_size = int(kClipboardBytes);
    sapp_run(&s);  // macOS: does not return, the platform layer exits with d.exit_code()
    return d.exit_code();
}

void Editor::on_init() {
    // The editor never reads FACTORIA_TRUSTED_PROJECTS, and what it starts (agents, `factoria mcp`, a game run) does not
    // inherit it (fa/tooling/project_trust.h): `factoria editor` dropped it already, the autotest binary drops it here.
    drop_trusted_projects_env();
    set_log_level(LogLevel::Debug);
    keep_log_history();  // before the project is opened, so that its first lines are there
    logSink_ = add_log_sink([ui = std::this_thread::get_id()](const LogEntry& e) {
        if (e.level >= LogLevel::Info && std::this_thread::get_id() != ui) app_wake("log");
    });
    set_dock_name("FactorIA");  // macOS: not "factoria", the executable's name
    std::string dir = options_.projectDir;
    if (autotest_) {
        // Window screenshots. FA_EDITOR_AUTOTEST_SHOW=1: a window to watch (macOS hides it from view and the mouse).
        const char* show = std::getenv("FA_EDITOR_AUTOTEST_SHOW");
        ui::prepare_backbuffer_readback(show && *show && std::string(show) != "0");
        namespace stdfs = std::filesystem;
        // Nobody watches an autotest: a failed MSVC Debug check prints and ends it instead of a dialog that waits for a
        // click, and the watchdog can name the call the UI thread is stuck in.
        report_runtime_checks_without_dialogs();
        watch_thread_stack();
        atWatchdog_ = std::thread([this] {
            std::uint64_t last = atHeartbeat_.load();
            auto changed = std::chrono::steady_clock::now();
            while (!atWatchdogStop_.load()) {
                std::this_thread::sleep_for(std::chrono::milliseconds(250));
                const std::uint64_t now = atHeartbeat_.load();
                if (now != last) {
                    last = now;
                    changed = std::chrono::steady_clock::now();
                } else if (std::chrono::steady_clock::now() - changed > std::chrono::seconds(60)) {
                    std::fprintf(stderr,
                                 "autotest watchdog: the editor drew no frame for 60 s (a UI or GPU call is stuck): "
                                 "ending the process "
                                 "so the window does not stay frozen\nthe UI thread's stack (innermost first):\n%s",
                                 watched_thread_stack().c_str());
                    std::fflush(stderr);
                    std::_Exit(86);
                }
            }
        });
        const char* out = std::getenv("FA_EDITOR_AUTOTEST_OUT");
        stdfs::path base = out && *out ? stdfs::path(out) : stdfs::temp_directory_path() / "fa_editor_autotest_out";
        std::error_code ec;
        stdfs::create_directories(base, ec);
        atOutDir_ = base.string();
        // The trust record (fa/tooling/project_trust.h): the sections that make a project (New project, an example) trust it as the
        // user's own, and the trust section grants: never into the user's real project-trust.json. The processes it starts (a
        // game run, `factoria`) read the same file through FACTORIA_PROJECT_TRUST_FILE.
        {
            const stdfs::path trustFile = base / "project-trust.json";
            stdfs::remove(trustFile, ec);
            // The "Not now" markers (trust_prompt_state.h) sit next to the record: a run that failed between "Not now"
            // and "Trust this project" must not leave one that breaks the next run with the same output folder.
            stdfs::remove_all(base / "editor-trust-asked", ec);
            set_project_trust_file_for_test(fs::path_to_utf8(stdfs::absolute(trustFile, ec)));  // the markers need it
            trustAutoReopen_ =
                false;  // a reopen the sections did not ask for would break their waits: section T4 turns it on
            trustRecordAsk_ = false;  // so does the question about a project not in the record: T4 turns it on
#ifdef _WIN32
            _wputenv_s(L"FACTORIA_PROJECT_TRUST_FILE", stdfs::absolute(trustFile, ec).wstring().c_str());
#else
            setenv("FACTORIA_PROJECT_TRUST_FILE", stdfs::absolute(trustFile, ec).c_str(), 1);
#endif
        }
        // The platform pages of Settings save this computer's settings: never into the user's real ~/.factoria/export.json.
        {
            const std::string machineConfig = (base / "export_config.json").string();
            stdfs::remove(machineConfig, ec);
#ifdef _WIN32
            _putenv_s("FACTORIA_EXPORT_CONFIG", machineConfig.c_str());
#else
            setenv("FACTORIA_EXPORT_CONFIG", machineConfig.c_str(), 1);
#endif
        }
        // Feedback sharing (feedback_share_ui.cpp) talks to a fake server and keeps its settings and outbox in a folder of the
        // autotest's own: never the user's ~/.factoria and never the network. The mode starts at `never`, so the consent dialog does
        // not cover the sections that add feedback entries; section E2 sets its own.
        {
            auto net = std::make_shared<ShareAutotestNet>();
            atShareNet_ = net;
            const stdfs::path shareDir = base / "share_config";
            fs::remove_tree(shareDir, ec);
            stdfs::create_directories(shareDir, ec);
            ShareEnv env;
            const std::string cfg = (shareDir / "ai.json").string();  // the config folder is its parent
            env.env = [cfg](const std::string& n) { return n == "FACTORIA_AI_CONFIG" ? cfg : std::string(); };
            env.now = [] { return std::int64_t(1760000000); };
            env.sleep = [](double) { std::this_thread::sleep_for(std::chrono::milliseconds(10)); };
            env.makeUuid = [net] {
                char text[48];
                std::snprintf(text, sizeof text, "00000000-0000-4000-8000-%012d", ++net->uuids);
                return std::string(text);
            };
            env.defaultEndpoint = "https://feedback.autotest.invalid";
            env.githubClientId = "autotest-client-id";
            env.transport = [net](const HttpRequest& rq) -> HttpResponse {
                {
                    std::lock_guard<std::mutex> lock(net->mu);
                    net->urls.push_back(rq.method + " " + rq.url);
                    if (rq.url.ends_with("/v1/reports")) net->reportBodies.push_back(rq.body);
                }
                HttpResponse rs;
                rs.ok = true;
                rs.status = 200;
                Json body = Json::object();
                if (rq.url == "https://github.com/login/device/code") {
                    body = Json::object(
                        {{"device_code", "autotest-device-code"},
                         {"user_code", "ABCD-1234"},
                         {"verification_uri", "https://github.com/login/device"},
                         // The poll naps 10 ms per `interval` (env.sleep above) and gives up after expires_in
                         // seconds of naps: with the real 900 s the code ran out after ~2 s of wall time, before
                         // the autotest (slow under a sanitizer) approved it. About 200 s of wall time at least.
                         {"expires_in", 100000},
                         {"interval", 5}});
                } else if (rq.url == "https://github.com/login/oauth/access_token") {
                    body = net->authorize
                               ? Json::object({{"access_token", "autotest-github-token"}, {"token_type", "bearer"}})
                               : Json::object({{"error", "authorization_pending"}});
                } else if (rq.url.ends_with("/v1/auth/github")) {
                    body = Json::object({{"ok", true}, {"credential", "autotest.credential"}, {"login", "octocat"}});
                } else if (rq.url.ends_with("/v1/verdicts")) {
                    // the engine developers' answers: a rejected report for each shareId the autotest listed in net->verdicts
                    Json verdicts = Json::array();
                    const Json asked = Json::parse(rq.body, nullptr, false);
                    std::lock_guard<std::mutex> lock(net->mu);
                    if (asked.is_object() && asked.contains("shareIds") && asked["shareIds"].is_array())
                        for (const Json& id : asked["shareIds"]) {
                            const std::string shareId = id.is_string() ? id.get<std::string>() : std::string();
                            const auto found = net->verdicts.find(shareId);
                            if (found != net->verdicts.end())
                                verdicts.push_back(Json::object(
                                    {{"shareId", shareId}, {"status", "rejected"}, {"reason", found->second}}));
                            else
                                verdicts.push_back(Json::object({{"shareId", shareId}, {"status", "received"}}));
                        }
                    body = Json::object({{"ok", true}, {"verdicts", verdicts}});
                } else if (rq.url.ends_with("/v1/reports") && !net->failReports) {
                    Json results = Json::array();
                    const Json sent = Json::parse(rq.body, nullptr, false);
                    int n = 0;
                    if (sent.is_object() && sent.contains("entries"))
                        for (const Json& e : sent["entries"])
                            results.push_back(Json::object({{"localId", e.value("localId", std::string())},
                                                            {"status", "accepted"},
                                                            {"shareId", "r_" + std::to_string(++n)}}));
                    body = Json::object({{"ok", true}, {"results", results}});
                } else {
                    rs.ok = false;
                    rs.status = 0;
                    rs.error = rq.url.ends_with("/v1/reports") ? "the autotest's feedback server is down"
                                                               : "the autotest reaches no address (" + rq.url + ")";
                    return rs;
                }
                rs.body = body.dump();
                return rs;
            };
            atShareEnv_ = std::make_unique<ScopedShareEnv>(env);
            (void)set_share_mode(
                share_env(),
                ShareMode::Never);  // the test harness, not a command: only a click sets the mode in the product
        }
        // Set Up This Computer installs into FACTORIA_HOME: a folder of the autotest's own, never the user's ~/.factoria. And the
        // editor's setup context cannot download or run anything, so no click of the autotest can install a thing (the one
        // exception is FA_EDITOR_AUTOTEST_REAL_CMAKE=1, a manual end-to-end check of the CMake button; ctest never sets it).
        {
            platformReadInline_ = true;
            const stdfs::path home = base / "factoria_home";
            fs::remove_tree(home, ec);
            // That home would hide the shader compiler installed in the real one (`factoria setup shaders`, as CI does):
            // hand it over through SOKOL_SHDC, so the custom material of the autotest compiles as in the user's editor.
            const std::string shdc = std::getenv("SOKOL_SHDC") ? std::string() : find_sokol_shdc(SetupContext{});
#ifdef _WIN32
            _putenv_s("FACTORIA_HOME", home.string().c_str());
            if (!shdc.empty()) _putenv_s("SOKOL_SHDC", shdc.c_str());
#else
            setenv("FACTORIA_HOME", home.string().c_str(), 1);
            if (!shdc.empty()) setenv("SOKOL_SHDC", shdc.c_str(), 1);
#endif
            const char* real = std::getenv("FA_EDITOR_AUTOTEST_REAL_CMAKE");
            if (!(real && *real && std::string(real) != "0")) {
                SetupContext world;
                world.download = [](const DownloadRequest& rq) {
                    DownloadResult r;
                    r.ok = false;
                    r.error = make_error("The editor autotest never downloads anything (" + rq.url + ").");
                    return r;
                };
                world.run = [](const ProcessOptions& o) -> Result<ProcessResult> {
                    return make_error("The editor autotest never runs programs (" +
                                      (o.argv.empty() ? std::string() : o.argv[0]) + ").");
                };
                // What the checks see does not depend on the computer they run on: no JDK, SDK, mobile libraries or Xcode of its own.
                world.executableDir = (base / "no-exe").string();
                world.applicationsDir = (base / "no-apps").string();
                AndroidToolchainSearch search;
                search.env = [](const std::string&) { return std::string(); };
                search.jdk.push_back({(home / "android" / "jdk").string(), "FactorIA"});
                search.sdk.push_back({(home / "android" / "sdk").string(), "FactorIA"});
                world.toolchainSearch = search;
                setupTestContext_ = world;
            }
        }
        // Unique per run (an unseeded std::rand() always gave the same name, and two autotests running at once, from two
        // checkouts, deleted each other's project).
        const auto stamp = std::chrono::steady_clock::now().time_since_epoch().count();
        stdfs::path proj = stdfs::temp_directory_path() / ("fa_editor_autotest_project_" + std::to_string(stamp));
        fs::remove_tree(proj, ec);
        auto r = atWelcome_
                     ? Result<ScaffoldResult>(Error{"welcome mode"})
                     : create_project(fs::path_to_utf8(proj), "2d-platformer", ScaffoldOptions{"Autotest Platformer"});
        if (atWelcome_) {
        } else if (!r) {
            atFailures_.push_back("create_project: " + r.error().to_string());
        } else {
            dir = r->dir;
            atTempProject_ = dir;
            trust_created_project(
                proj);  // the fixture is the user's own project (its platformer test asks for writeProject)
        }
    } else {
        std::string h = home_dir();
        // ImGui keeps what is its own (the columns of its tables, its floating windows). Which panels are open and the
        // switches are in the frame's layout file, taken over once from the older editor's file, which stays as it was.
        if (!h.empty()) {
            const std::filesystem::path folder = fs::path_from_utf8(h) / ".factoria";
            const std::filesystem::path old = folder / "editor_layout2.ini", now = folder / "editor_windows.ini";
            std::error_code ec;
            if (!std::filesystem::exists(now, ec) && std::filesystem::exists(old, ec))
                std::filesystem::copy_file(old, now, ec);
            oldIniPath_ = fs::path_to_utf8(old);
            iniPath_ = fs::path_to_utf8(now);
        }
        std::vector<std::string> wrong;
        read_person_interface(wrong);  // the welcome screen is drawn at the person's scale too
        for (const std::string& line : wrong) FA_WARN("editor", "{}", line);
        maximize_window();  // the game view and the AI chat use the whole screen
        launcherThread_ =
            std::thread([] {  // after an update the Dock/menu launcher still carries the old icon and version
                if (refresh_launcher()) FA_INFO("editor", "updated the FactorIA app launcher to this version");
            });
        if (!update_repo().empty()) {  // a downloaded package: offer newer releases (draw_update_popup)
            remove_update_leftovers(executable_dir());
            updateCheckAtStart_ = update_check_enabled(update_settings_file());
            if (updateCheckAtStart_) start_update_check(false);  // off: Help > Check for Updates still asks
        }
    }
    if (!dir.empty() && !fs::exists((std::filesystem::path(dir) / kProjectFileName).string())) {
        std::string root = find_project_root(dir);
        if (!root.empty()) dir = root;
    }
    set_update_status_extra("editor", [this] {  // engine.update_status: what the editor's notice says
        const std::string blocker = disk_restart_blocker();
        return Json::object(
            {{"noticeShown", disk_update_due()}, {"restartAllowed", blocker.empty()}, {"restartBlockedBy", blocker}});
    });
    boot(dir);
    if (!bootError_.empty()) {
        notify(bootError_, 2);
        showProjectDialog_ = true;
    } else if (!engine_) {
        showProjectDialog_ = true;
    }
    if (autotest_) FA_INFO("editor", "autotest mode: project {} output {}", dir, atOutDir_);
}

void Editor::on_cleanup() {
    view_camera_save();
    remove_log_sink(logSink_);
    set_log_history({});
    diskFile_.reset();
    atWatchdogStop_ = true;
    if (atWatchdog_.joinable()) atWatchdog_.join();
    set_update_status_extra("editor", nullptr);
    ai_stop(restartAfterQuit_ ? "editor_restart" : "editor_closing");
    (void)finish_aside_writes();  // cells on their way to disk, while the engine and the folder are there
    dressup_bake_settle();        // while the world and the folder it was asked in are there
    vehicle_report_settle();
    drop_sliced_job();
    queue_.close();
    deviceConsole_.cancel();
    wall_release_textures();
    drop_shell();
    release_painter_pictures();
    if (uiUp_) {
        ui::shutdown();
        uiUp_ = false;
    }
    if (engine_) {
        for (auto& [path, t] : textures_) (void)path, (void)t;
        textures_.clear();
        engine_->shutdown();
        engine_.reset();
        // The last Play's first-use order lands before the process ends (the editor is closing: one lock wait at most).
        wait_load_order_writes();
    } else if (gfxUp_) {
        ui::gfx_shutdown();
        gfxUp_ = false;
    }
    if (!atTempProject_.empty()) {
        std::error_code ec;
        fs::remove_tree(atTempProject_, ec);
    }
    if (restartAfterQuit_)
        if (auto r = start_editor_process(projectDir_); !r)
            FA_WARN("editor", "restart after the update: {}", r.error().to_string());
}

std::string Editor::recent_projects_file() const {
    const std::string h = home_dir();
    return h.empty() ? std::string() : (std::filesystem::path(h) / ".factoria" / "editor_recent.json").string();
}

void Editor::load_recent_projects() {
    if (autotest_) return;
    recentProjects_ = existing_recent_projects(read_recent_projects(recent_projects_file()));
    recentTimes_ = read_recent_times(recent_projects_file());
    wallStale_ = true;
}

void Editor::remember_recent_project(const std::string& dir) {
    if (autotest_ || recent_projects_file().empty()) return;
    recentProjects_ = existing_recent_projects(fa::editor::remember_recent_project(recent_projects_file(), dir));
    recentTimes_ = read_recent_times(recent_projects_file());
    wallStale_ = true;
}

void Editor::forget_recent_project(const std::string& dir) {
    if (autotest_ || recent_projects_file().empty()) {
        std::erase(recentProjects_, normalize_project_path(dir));
        wallStale_ = true;
        return;
    }
    recentProjects_ = existing_recent_projects(fa::editor::forget_recent_project(recent_projects_file(), dir));
    recentTimes_ = read_recent_times(recent_projects_file());
    wallStale_ = true;
}

bool Editor::open_project(const std::string& dir) {
    pendingOpen_ = dir;
    return true;
}

// What belongs to the open project and does not come with the next one: panels, documents, selection and undo.
void Editor::forget_project() {
    textures_.clear();
    imageSizes_.clear();
    timeline_ = TimelineUi{};  // its file, selection, Saved fields and ids belong to the old project's world
    table_ = TableUi{};        // its file, rows and "Used by" scan belong to the old project
    dialogue_ = DialogueUi{};  // its file and buffer belong to the old project
    worldMap_ = WorldMapUi{};  // its map, jobs and overlays too (the jobs join their threads)
    voxel_forget_panel();      // its document and stroke belong to the old project
    level_forget_panel();      // its document belongs to the old project
    anim_ = AnimUi{};
    animClips_.reset();
    anim3dView_.reset();
    hierarchy_.reset();  // its rows are the old project's
    files_.reset();      // and its pictures: the job that decodes them is told to stop
    inspector_.reset();  // its entity and file choices, and what was being edited
    if (log_) log_->forget_project();
    views_.reset();  // the validation report is the old project's: the check that runs is told to stop
    ai_compare_close();
    aiCompare_.clear();
    aiRevert_ = {};
    undo_.clear();
    redo_.clear();
    selection_.clear();
    play_ = PlayState::Edit;
    playTerrains_.clear();  // the held terrains belonged to the old engine
    playHoldsTerrain_ = false;
    dirty_ = false;
    cells_.reset();
    feedbackMtime_ = INT64_MIN;
    feedbackDoc_ = Json();
    fbView_.reset();
    helpNodes_.clear();
    drop_shell();  // the next project has its own layout
    showSettings_ = false;
    welcomeHelp_ = false;
    aiCloseAsk_ = false;
    profView_.reset();
    if (perf_) perf_->forget_project();
    reset_audio_log(audioLog_);  // a new engine has a new play log that starts at seq 1
    level_gen_reset();
    bootError_.clear();
    projectDir_.clear();
    projectName_.clear();
    scenePath_.clear();
}

bool Editor::boot(const std::string& dirIn) {
    std::string dir = dirIn;
    trust_check_join();         // a trust check of the project that closes ends first, and its answer is dropped
    view_camera_save();         // while the project it belongs to is still the open one
    write_project_cover(true);  // the game's last frame is this project's cover on the "My games" wall
    coverPending_ = false;  // a cover a save asked for was just written (or is refused): it is never the next project's
    coverWrittenAt_ = -1e9;   // the next project's first save may write its own
    wall_release_textures();  // the wall's pictures belong to the UI that is about to be torn down
    ai_stop("project_closed");
    (void)finish_aside_writes();  // cells on their way to disk land in the project they were typed in
    dressup_bake_settle();        // a bake ends, or is taken back, in the project it was asked in
    vehicle_report_settle();
    drop_sliced_job();                // a game.step or project.test in slices belongs to the engine that goes away
    reset_export_state();             // an export of the previous project finishes first
    reset_devices_state();            // and a run on a device and project.live stop
    reset_phone_state();              // and the phone server of the previous project stops
    reset_auto_play_state();          // a bot still playing the previous project is stopped
    reset_ai_memory_state();          // so is a Tidy of its memory
    reset_platform_settings_state();  // so does a keystore being created; the unsaved settings of the old project are dropped
    // Tear down: the panels' pictures, then the UI (its painter made them and owns the device they live on), then the
    // engine (owns the graphics context).
    if (engine_) {
        fx_preview_stop();  // an Inspector preview of the old project goes quiet before its world goes
        timeline_close();   // a preview of the old project puts its values back and goes quiet before the world goes
        tod_close();        // (so does the Time of day preview)
        anim_unpose();      // (the Animation panel's pose too: both remember entities and fields of the old world)
        for (auto& [path, t] : textures_) {
            (void)path;
            if (t.view || t.image) ui::destroy_texture(t.image, t.view);
        }
        image_release_textures();
        vector_release_textures();
        voxel_release_textures();
        sound_release();
        anim3d_release_textures();
        anim3d_.model.reset();
        anim3dView_.reset();
        modeler_release();  // the Model panel's children are killed, its workers joined, its document forgotten
        scenePaint_ = ScenePaintUi{};
        graph_release_textures();  // (the preview waits at most two seconds for a compile in flight)
        reset_browser_action();  // the Project panel's art action: its child process stops, its popup and result are dropped
        vehiclePanel_ = VehiclePanelState{};  // its ids, changes and report belong to the closed project
        reset_review_state();  // the review sheets' reader and its sheet of seeds stop; its pictures are freed
        music_release();
        drop_shell();                // its pictures belong to the painter that goes
        release_painter_pictures();  // last: what is let go of above only waits in the list of the retired ones
        if (uiUp_) {
            ui::shutdown();
            uiUp_ = false;
        }
        engine_->shutdown();
        engine_.reset();
    } else {
        drop_shell();
        release_painter_pictures();
        if (uiUp_) {
            ui::shutdown();
            uiUp_ = false;
        }
        if (gfxUp_) ui::gfx_shutdown();
    }
    gfxUp_ = false;
    forget_project();
    // A picture let go of only now died with its painter. The next one gives the same numbers again: freeing it later would
    // take away a picture of the project that opens.
    retiredTextures_.clear();

    if (!dir.empty()) {
        auto ps = load_project(dir);
        if (!ps) {
            bootError_ = "Cannot open project '" + dir + "': " + ps.error().to_string();
            dir.clear();
        }
    }
    if (!dir.empty()) {
        EngineConfig cfg;
        cfg.projectDir = dir;
        cfg.shaderCompiler = make_engine_shader_compiler(dir);
        apply_project_validator_key(cfg, dir);
        // What a Play reads first, per scene, goes into .factoria/cache/load-order.json for the release export's pack order,
        // written on a background thread: Stop never waits for the project's lock or the disk (fa/tooling/load_order.h).
        // `dir` is native, as cfg.projectDir is (never UTF-8 on Windows).
        cfg.loadOrderSink = [dir](const LoadOrder& order) {
            record_load_order_async(std::filesystem::path(dir), order);
        };
        {
            std::error_code ecv;
            const bool verified =
                !trustVerifiedDir_.empty() &&
                (trustVerifiedDir_ == dir || std::filesystem::equivalent(trustVerifiedDir_, dir, ecv));
            trustPluginsHeldBack_ = false;
            trustToolsAskedEarly_ = !verified;
            if (verified) {
                apply_project_trust(cfg, dir);  // a check or a grant found it trusted: its plugins load from this start
            } else {
                // Not known yet: the trust check starts after this engine does. No plugin opens meanwhile (plugins ask once,
                // at start). Once a check or a grant verified this folder, the project's tools and tests ask the record as
                // any host does, so a grant that cannot reopen yet still loads them (project_trust_changed). This function
                // answers the plugin loader and the script system alike: whether a plugin was held back is the
                // engine's to say once it started (Engine::plugins_held_back_for_trust), never a side effect here.
                cfg.projectTrusted = [this, dir] {
                    std::error_code ecq;
                    if (trustVerifiedDir_.empty() ||
                        !(trustVerifiedDir_ == dir || std::filesystem::equivalent(trustVerifiedDir_, dir, ecq)))
                        return false;
                    // Asked again on every reload of the tools and modules and on project_trust_changed: the record, the
                    // project id and the files are read each time, never answered from the last check (a tool added or
                    // edited since, `factoria trust --forget` from another terminal, a changed id all count).
                    const std::filesystem::path projectPath(dir);
                    return project_trusted(projectPath);
                };
            }
        }
        cfg.editorMode = true;
        cfg.hotReload = false;       // the editor reloads scenes and scripts itself
        cfg.hotReloadAssets = true;  // but materials, snippets and textures edited on disk show right away
        cfg.audioDevice = !autotest_;
        cfg.audioIdleCloseSeconds = 5.0;  // the device is open while something sounds or plays, not while editing
        if (autotest_) cfg.fileWatcher = atWatch_;  // off: a run's steps do not depend on a thread (at_hold)
        if (!autotest_) {  // playing in the editor is playing: the player's real date (the autotest keeps the fixed one)
            const CalendarDate today = local_calendar_date();
            cfg.date = today.iso_datetime();
            cfg.dateUtcOffsetMinutes = today.utcOffsetMinutes;
            cfg.liveClock = true;
        }
        engine_ = std::make_unique<Engine>();
        jointSynced_ = {};  // the new physics has synced nothing
        GfxEnvironment env = app_gfx_environment();
        std::string err;
        if (!engine_->init(cfg, &env, &err)) {
            bootError_ = "Engine failed to start for '" + dir + "': " + err;
            engine_->shutdown();
            engine_.reset();
            dir.clear();
        } else if (engine_->renderer()) {
            engine_->renderer()->set_editor_view(
                true);  // a linear scene is shown encoded, not as the dark linear light it holds
        }
    }
    if (!engine_) {
        if (!Renderer::context_open()) ui::gfx_setup();
        gfxUp_ = true;
    }
    ui::setup(iniPath_.empty() ? nullptr : iniPath_.c_str());
    // sokol_app hands back the last pasted text when the clipboard holds no text (a picture): ImGui would paste that
    // again, and the AI panel's Ctrl+V would never see an empty clipboard and attach the picture.
    // Both directions go through the editor's clipboard (clipboard.cpp), which is private to the process under the
    // autotest.
    ImGui::GetPlatformIO().Platform_GetClipboardTextFn = [](ImGuiContext*) {
        return clipboard_has_text() ? clipboard_get_text() : "";
    };
    ImGui::GetPlatformIO().Platform_SetClipboardTextFn = [](ImGuiContext*, const char* text) {
        clipboard_set_text(text);
    };
    uiUp_ = true;
    queue_.reopen();

    if (engine_) {
        projectDir_ = std::filesystem::absolute(dir).lexically_normal().string();
        while (projectDir_.size() > 1 && (projectDir_.back() == '/' || projectDir_.back() == '\\'))
            projectDir_.pop_back();
        fs::set_project_root(projectDir_);
        projectName_ = engine_->project().name;
        ai_project_invalidate();  // the next message and the AI windows use this project's AI settings, not the last project's
        aiRolesOpen_ = true;
        ai_settings_discard();
        // Closed engine feedback moves to ENGINE_FEEDBACK.archive.json so the file only holds what is still open.
        if (const std::string fbPath = fs::join(projectDir_, engine_->project().feedbackFile);
            fs::exists(engine_->project().feedbackFile)) {
            // First, the gaps this engine version fixed are closed (the list embedded in the binary), then archived below.
            const ShareWaitCap shortWait(
                ui_lock_wait_sec());  // both rewrite the file under a lock another program may hold: the UI thread does not wait seconds
            if (auto c = check_fixed_feedback_file(fbPath); !c)
                FA_WARN("editor", "feedback fixed check: {}", c.error().to_string());
            else if (!c->closed.empty())
                FA_INFO("editor", "{} feedback entries were fixed in this engine version", c->closed.size());
            if (auto r = archive_closed_feedback_file(fbPath); !r)
                FA_WARN("editor", "feedback archive: {}", r.error().to_string());
            else if (r->moved > 0)
                FA_INFO("editor", "moved {} closed feedback entries to the archive", r->moved);
        }
        scenePath_ = world().scene_path();
        if (scenePath_.empty()) scenePath_ = engine_->project().mainScene;
        Deprecations::global().reset_warned();  // a deprecation is warned about once per project load
        register_project_commands(*engine_, projectDir_);
        engine_->set_paused(true);
        install_command_overrides();
        // Remember the project.
        remember_recent_project(projectDir_);
        set_window_title(editor_window_title(FA_ENGINE_VERSION, projectName_));
        FA_INFO("editor", "opened project '{}' ({})", projectName_, projectDir_);
        if (!aiDetected_.load() && !aiDetecting_.load()) ai_refresh_providers();
        trustPluginsHeldBack_ = engine_->plugins_held_back_for_trust();
        if (!trustPluginsHeldBack_) trustReopenedDir_.clear();  // the reopen worked (or nothing was held back)
        trust_check_after_boot();
    } else {
        set_window_title(editor_window_title(FA_ENGINE_VERSION, ""));  // the Open or create a project dialog
        trust_ = ProjectTrustStatus{};
        trustShown_ = trustAsked_ = false;
    }
    return engine_ != nullptr;
}

// The engine's current scene path now stays on the edited scene across Play/Stop/Undo (restores use
// Engine::load_scene_json). scene.save / scene.reload are still wrapped because they also have to keep the
// editor's own state (dirty flag, undo history) in sync.
void Editor::install_command_overrides() {
    CommandRegistry& reg = engine_->commands();
    if (const CommandInfo* ci = reg.info("assets.move")) {
        CommandInfo info = *ci;
        reg.add(info, [this, plain = reg.handler("assets.move")](const Json& a) -> Json {
            if (testsRunning_) return plain(a);
            if (std::exchange(deferMove_, false)) {  // defer_asset_move: the answer comes when the job ends
                begin_files_move(a);
                return Json::object();
            }
            return run_editor_asset_move(a);
        });
    }
    if (const CommandInfo* ci = reg.info("scene.save")) {
        CommandInfo info = *ci;
        reg.add(info, [this, save = reg.handler("scene.save")](const Json& a) -> Json {
            // A test's own save is the engine's: the world is the test's.
            if (testsRunning_) return save(a);
            if (files_move_writing())  // the file it saves may be the one being rewritten
                throw CommandError("busy", "A move is still writing files.", "Save again when it has finished.");
            sync_scene_path();  // a scene loaded since the last frame is the one a save without `path` means
            // While the game runs the world is the game's, and so is the default file: the scene the game is in.
            const std::string current = command_scene_path();
            const std::string requested = a.value("path", current);
            if (requested.empty())
                throw CommandError("invalid_argument", "No current scene path.",
                                   "Pass {\"path\":\"scenes/name.scene.json\"}.");
            // The same rules as the engine's scene.save: writeProject, inside the project (an absolute path only for a caller that
            // may write anywhere), not in the managed folders (.git, .factoria/ except .factoria/tmp); the error codes are those of
            // fs::resolve_for_write. `path` is the project-relative spelling.
            const std::string path = resolve_caller_project_path(requested, "scene.save");
            const bool overOpen = is_open_scene_file(path);
            if (overOpen && importReloadPending_)
                throw CommandError(
                    "scene_file_newer",
                    "'" + scenePath_ +
                        "' was rebuilt on disk by an import earlier in this script: scene.save would write the "
                        "scene from before the import over it.",
                    "Run fa.call(\"scene.reload\", {discardUnsaved: true}) first to work on the imported scene, or "
                    "end the script: the editor then loads it.");
            if (play_ != PlayState::Edit && overOpen && !is_open_scene_file(current))
                throw CommandError("invalid_argument",
                                   "The game is in '" + current + "': scene.save would write it over '" + scenePath_ +
                                       "', the scene being edited.",
                                   "Stop the game first, or save to another path.");
            std::vector<PrefabExpanded> expanded;
            auto r = save_scene_file(world(), path, false, nullptr, &expanded);
            if (!r) throw CommandError("failed", r.error().message, r.error().hint);
            if (overOpen) {
                // Written from the running game, the file no longer holds the edited scene that Stop brings back: it is unsaved.
                dirty_ = play_ != PlayState::Edit;
                if (!dirty_) note_clean_scene();
            }
            Json out = Json::object({{"ok", true}, {"path", path}, {"entities", world().entity_count()}});
            if (!expanded.empty()) {
                Json list = Json::array();
                for (std::size_t i = 0; i < expanded.size() && i < 10; ++i)
                    list.push_back(Json::object(
                        {{"id", expanded[i].id}, {"prefab", expanded[i].prefab}, {"reason", expanded[i].reason}}));
                out["expandedPrefabs"] = Json::object({{"count", expanded.size()}, {"first", list}});
                out["prefabHint"] = "Wrote " + std::to_string(expanded.size()) +
                                    " prefab instance(s) as inline entities because a scene entry "
                                    "{\"prefab\", differences} cannot say how they differ (see `reason`); they no "
                                    "longer follow later changes of "
                                    "their prefab file. Undo that difference in the world (do not remove parts of the "
                                    "prefab from an instance) "
                                    "and save again to keep them as instances.";
            }
            return out;
        });
    }
    if (const CommandInfo* ci = reg.info("scene.reload")) {
        CommandInfo info = *ci;
        reg.add(info, [this, reload = reg.handler("scene.reload")](const Json& a) -> Json {
            // While the game runs it reloads the scene the game is in; the edited scene, its mark and undo steps wait for Stop.
            if (play_ != PlayState::Edit || testsRunning_) return reload(a);
            sync_scene_path();
            const bool dropping = check_scene_replace("scene.reload", a);
            std::string err;
            const bool ok = engine_->load_scene(scenePath_, &err);
            world().set_scene_path(scenePath_);
            // A failed load over unsaved changes keeps their mark.
            if (ok || !dropping) {
                undo_.clear();
                redo_.clear();
                dirty_ = false;
                cells_.reload(world());
                ++sceneSwaps_;
                importReloadPending_ = false;  // what an import wrote is on screen now
                note_clean_scene();
            }
            return Json::object(
                {{"ok", ok}, {"scene", scenePath_}, {"messages", err.empty() ? Json::array() : Json::array({err})}});
        });
    }
    if (const CommandInfo* ci = reg.info("scene.load")) {
        CommandInfo info = *ci;
        reg.add(info, [this, load = reg.handler("scene.load")](const Json& a) -> Json {
            if (testsRunning_) return load(a);
            sync_scene_path();
            const bool dropping = check_scene_replace("scene.load", a);
            dropAccepted_.reset();
            Json out = load(a);
            // An async load switches in a later simulated frame: it may, if the world is still what it was when asked.
            if (play_ == PlayState::Edit && out.value("async", false))
                dropAccepted_ = std::make_pair(out.value("path", std::string()), snapshot_state());
            // A load that finished (it has `ok`; not async, nor waiting for the end of a frame) replaced the world now: the editor
            // follows at once, so that what comes next in the same script is about the new scene.
            if (play_ == PlayState::Edit && out.contains("ok") && !out.value("async", false)) {
                ++sceneSwaps_;
                if (out.value("ok", false)) importReloadPending_ = false;
                if (world().scene_path() != scenePath_) {
                    sync_scene_path();
                } else if (out.value("ok", false) || !dropping) {  // the same file again: the world is what it holds
                    dirty_ = false;
                    cells_.reload(world());
                }
                note_clean_scene();
            }
            return out;
        });
    }
    // A file import over the open scene replaces the world from disk once it has written (after_command): it is refused
    // before it writes.
    for (const char* command : {"scene.import_ascii", "scene.ascii_edit"}) {
        const CommandInfo* ci = reg.info(command);
        if (!ci) continue;
        CommandInfo info = *ci;
        reg.add(info, [this, command, call = reg.handler(command)](const Json& a) -> Json {
            sync_scene_path();
            const bool overOpen = play_ == PlayState::Edit && !testsRunning_ && writes_open_scene(command, a);
            if (overOpen) check_scene_replace(command, a);
            Json out = call(a);
            // Called by a script, nothing else reads the rebuilt file: reload_imported_scene() when the outer call ends.
            if (overOpen && unsavedBeforeEdit_ && out.contains("saved")) importReloadPending_ = true;
            return out;
        });
    }
    // A scene change that waits for the end of a frame (an async load; a script's load in a frame of game.step) is asked about
    // when it is made, and followed once it is.
    engine_->set_scene_change_guard(
        [this](const std::string& path) {
            if (play_ != PlayState::Edit || testsRunning_) return true;
            const bool accepted = dropAccepted_ && fs::normalize(dropAccepted_->first) == fs::normalize(path) &&
                                  (simulating_ ? simulatingAccepted_ : snapshot_state() == dropAccepted_->second);
            if (accepted || !scene_drop_loses_work()) return true;
            notify("Did not load " + path + ": " + scenePath_ + " has unsaved changes. Save it and load again.", 1);
            FA_WARN("editor", "scene change to '{}' dropped: '{}' has unsaved changes (scene.save first)", path,
                    scenePath_);
            return false;
        },
        [this]() { follow_scene_change(); });

    // The tests load their scenes into the live world: in Edit mode the edited one is kept aside and put back.
    if (const CommandInfo* ci = reg.info("project.test")) {
        CommandInfo info = *ci;
        reg.add(info, [this, run = reg.handler("project.test")](const Json& a) -> Json {
            if (play_ != PlayState::Edit || testsRunning_) return run(a);
            sync_scene_path();
            const bool unsaved = unsavedBeforeEdit_.value_or(has_unsaved_scene());
            if (anim_.posed) {  // the state kept aside holds rest values, not a pose
                anim_unpose();
                anim_.dirtyPose = true;
            }
            cells_.update(world(), false);
            const std::string scene = scenePath_;
            const Json state = snapshot_state();
            restore_scene(state, false);  // as Play does: unsaved terrains and the loaded cells stay aside
            testsRunning_ = true;
            struct Restore {
                Editor* ed;
                const std::string& scene;
                const Json& state;
                ~Restore() {
                    ed->testsRunning_ = false;
                    ed->engine_->cancel_scene_change();  // a load a test left waiting is not the editor's
                    ed->engine_->set_paused(true);
                    ed->engine_->input().release_all();
                    ed->engine_->set_scene_path(scene);
                    ed->restore_scene(state);
                    ed->reset_feel_choices();
                }
            };
            Json out;
            {
                const Restore restore{this, scene, state};
                out = run(a);
            }
            if (unsaved && out.is_object())
                out["note"] =
                    "The tests ran on the files on disk: the unsaved edits of " + scene + " were not in them.";
            return out;
        });
    }

    // The Time of day preview of the Scene settings section (time_of_day_preview.h) for an AI: it changes the viewport, never the scene
    // file or the undo stack, so both commands are read-only.
    {
        CommandInfo info;
        info.name = "editor.timeofday.preview";
        info.category = "editor";
        info.readOnly = true;
        info.summary = "Preview the scene at an hour of its day in the editor, without changing the scene.";
        info.description =
            "Poses the sun, the moon, the sky, the ambient light, the fog and the 2D tint of the editor's viewport at "
            "`time` "
            "(hours 0..24, 6.5 = half past six in the morning), by running the scene's TimeOfDay. The scene file, its "
            "dirty mark and "
            "the undo stack are not touched, and no hour event is sent to scripts: the authored values come back with "
            "editor.timeofday.stop, before a save, a scene edit or Play. Selects the level in the Hierarchy and shows "
            "its Scene settings in the Inspector (the preview ends when they are left). Needs the editor in edit "
            "mode and a TimeOfDay in the scene. Example: editor.timeofday.preview {\"time\": 21.5}.";
        info.inputSchema = Json::parse(R"({"type":"object","required":["time"],"properties":{
            "time":{"type":"number","minimum":0,"maximum":24,"description":"The hour of the day to show, 0..24."}}})");
        reg.add(info, [this](const Json& a) -> Json {
            if (!a.contains("time") || !a["time"].is_number() || !std::isfinite(a["time"].get<double>()) ||
                a["time"].get<double>() < 0.0 || a["time"].get<double>() > 24.0)
                throw CommandError("invalid_argument", "/time must be a number from 0 to 24 (the hour of the day).",
                                   "Pass {\"time\": 6.5} for half past six in the morning.");
            std::string err;
            if (!engine_)
                throw CommandError("unavailable", "The editor has no project open, so there is no scene to preview.",
                                   "Open a project first.");
            if (!tod_preview(a["time"].get<double>(), &err))
                throw CommandError("failed", err.empty() ? "The day could not be previewed." : err,
                                   play_ != PlayState::Edit
                                       ? "Stop the game first: the preview works in edit mode only."
                                       : "Add a TimeOfDay component to an entity of the scene first.");
            open_level_section("sceneSettings");
            const TimeOfDay* tod = world().get<TimeOfDay>(todPreview_.entity());
            Json out = Json::object({{"ok", true}, {"time", std::round(todPreview_.hour() * 1000.0) / 1000.0}});
            if (tod)
                if (const Transform* sun = world().get<Transform>(tod->sun))
                    out["sunRotation"] = Json::array({std::round(double(sun->rotation.x) * 100.0) / 100.0,
                                                      std::round(double(sun->rotation.y) * 100.0) / 100.0,
                                                      std::round(double(sun->rotation.z) * 100.0) / 100.0});
            out["scene"] = "unchanged";
            return out;
        });
    }
    {
        CommandInfo info;
        info.name = "editor.timeofday.stop";
        info.category = "editor";
        info.readOnly = true;
        info.summary = "End the Time of day preview and put the scene's own values back.";
        info.description =
            "Ends editor.timeofday.preview: the sun, the moon, the sky, the ambient light, the fog and the 2D tint go "
            "back to what "
            "the scene holds, and a running \"play the day\" stops. Does nothing when there is no preview. Example: "
            "editor.timeofday.stop {}.";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{}})");
        reg.add(info, [this](const Json&) -> Json {
            const bool was = todUi_.active || todPreview_.posed();
            tod_close();
            return Json::object({{"ok", true}, {"wasPreviewing", was}});
        });
    }

    // Why the window drew: a still editor draws nothing, and this says who woke it when it does.
    {
        CommandInfo info;
        info.name = "editor.frames";
        info.category = "editor";
        info.readOnly = true;
        info.summary = "How many frames the editor's window drew, and why.";
        info.description =
            "The editor draws only when something changes. Returns {frames, causes, wakes, last, skippedTurns, "
            "onDemand, hidden}: `causes` counts the frames since the editor started by \"<cause>:<who>\" (cause: work, "
            "wake, animate, settle, deadline or always; who: command, watcher, caret, toast, files, mouse, play...), "
            "`wakes` counts who asked a sleeping window for a frame, `last` is the key of the latest frame. The call "
            "itself draws one, so compare two answers to see what a still editor does. Example: editor.frames {}.";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{}})");
        reg.add(info, [this](const Json&) -> Json { return frameRecord_.to_json(); });
    }
    agent_install();  // editor.ui.*
}

// ------------------------------------------------------------------------------------------
void Editor::on_event(const sapp_event* e) {
    if (e->type == SAPP_EVENTTYPE_QUIT_REQUESTED) {
        // Files being replaced (an update, a move): wait for it.
        if (updateStage_ == UpdateStage::Installing || files_move_writing()) {
            sapp_cancel_quit();
            return;
        }
        if (!autotest_ && has_unsaved_work()) {
            sapp_cancel_quit();
            showQuitDialog_ = true;
        }
        return;
    }
    if (e->type == SAPP_EVENTTYPE_FOCUSED) {
        focused_ = true;
        ++focusReturns_;      // the panels look at their files again (files_due), also where no watcher sees them
        diskPollNow_ = true;  // back to the window: was the program replaced meanwhile?
    } else if (e->type == SAPP_EVENTTYPE_UNFOCUSED) {
        focused_ = false;
        ++focusLosses_;  // a brush stroke in progress is given up
    } else if (e->type == SAPP_EVENTTYPE_KEY_DOWN || e->type == SAPP_EVENTTYPE_CHAR) {
        typedAt_ = std::chrono::steady_clock::now();
    }
    if (!uiUp_) return;
    // A press or a key may make an edit from a level or a model that is still being written aside: the write ends first.
    if (e->type == SAPP_EVENTTYPE_KEY_DOWN || e->type == SAPP_EVENTTYPE_MOUSE_DOWN ||
        e->type == SAPP_EVENTTYPE_TOUCHES_BEGAN)
        finish_document_writes();
    // While a move writes, the open scene follows it or one is undone nothing else may edit or save: presses, typing and drops are
    // left out (releases pass, so nothing stays held).
    if (files_move_writing() && (e->type == SAPP_EVENTTYPE_KEY_DOWN || e->type == SAPP_EVENTTYPE_CHAR ||
                                 e->type == SAPP_EVENTTYPE_MOUSE_DOWN || e->type == SAPP_EVENTTYPE_TOUCHES_BEGAN ||
                                 e->type == SAPP_EVENTTYPE_FILES_DROPPED || e->type == SAPP_EVENTTYPE_CLIPBOARD_PASTED))
        return;
    // A pointer that only passes over the panels leaves the scene's picture as it is.
    const bool passing = e->type == SAPP_EVENTTYPE_MOUSE_MOVE || e->type == SAPP_EVENTTYPE_MOUSE_ENTER ||
                         e->type == SAPP_EVENTTYPE_MOUSE_LEAVE || e->type == SAPP_EVENTTYPE_MOUSE_SCROLL;
    if (!passing || vpHovered_) scenePicture_.touch();
    const bool forPanels = route_event(*e);
    if (!engine_) return;
    const bool gameActive = play_ == PlayState::Playing;
    const float dpi = dpi_ > 0 ? dpi_ : 1.0f;
    auto to_design = [&](float mx, float my) {
        const float lx = mx / dpi, ly = my / dpi;
        const float tw = float(engine_->renderer() ? engine_->renderer()->target_width() : 1);
        const float th = float(engine_->renderer() ? engine_->renderer()->target_height() : 1);
        return Vec2{(lx - vpImageMin_.x) / std::max(1.0f, vpImageSize_.x) * tw,
                    (ly - vpImageMin_.y) / std::max(1.0f, vpImageSize_.y) * th};
    };
    switch (e->type) {
        case SAPP_EVENTTYPE_KEY_DOWN:
        case SAPP_EVENTTYPE_KEY_UP:
            if (gameActive && vpFocused_ && !typing() &&
                forPanels &&  // a key the toolbar took does not reach the game, its press or its release
                !(e->type == SAPP_EVENTTYPE_KEY_DOWN && e->key_repeat) &&
                e->key_code != SAPP_KEYCODE_F9) {  // F9 marks a problem (build_ui): the game does not see it
                engine_->input().on_key(map_key(e->key_code), e->type == SAPP_EVENTTYPE_KEY_DOWN);
            }
            break;
        case SAPP_EVENTTYPE_CHAR:
            if (gameActive && forPanels && vpFocused_ && !typing() && e->char_code >= 32 && e->char_code != 127)
                engine_->input().on_text(e->char_code);
            break;
        case SAPP_EVENTTYPE_MOUSE_MOVE:
            if (gameActive && (vpHovered_ || vpMouseCaptured_[0] || vpMouseCaptured_[1] || vpMouseCaptured_[2])) {
                engine_->input().on_mouse_move(to_design(e->mouse_x, e->mouse_y));
            }
            break;
        case SAPP_EVENTTYPE_MOUSE_DOWN:
        case SAPP_EVENTTYPE_MOUSE_UP: {
            int b = e->mouse_button == SAPP_MOUSEBUTTON_LEFT     ? 0
                    : e->mouse_button == SAPP_MOUSEBUTTON_RIGHT  ? 1
                    : e->mouse_button == SAPP_MOUSEBUTTON_MIDDLE ? 2
                                                                 : -1;
            if (b < 0) break;
            const MouseButton mb = b == 0 ? MouseButton::Left : b == 1 ? MouseButton::Right : MouseButton::Middle;
            if (e->type == SAPP_EVENTTYPE_MOUSE_DOWN) {
                if (gameActive && forPanels && vpHovered_) {
                    engine_->input().on_mouse_move(to_design(e->mouse_x, e->mouse_y));
                    engine_->input().on_mouse_button(mb, true);
                    vpMouseCaptured_[b] = true;
                }
            } else if (vpMouseCaptured_[b]) {
                engine_->input().on_mouse_button(mb, false);
                vpMouseCaptured_[b] = false;
            }
            break;
        }
        case SAPP_EVENTTYPE_TOUCHES_CANCELLED:  // a press given up halfway: the game's button is let go of too
            for (int b = 0; b < 3; ++b) {
                if (!vpMouseCaptured_[b]) continue;
                engine_->input().on_mouse_button(b == 0   ? MouseButton::Left
                                                 : b == 1 ? MouseButton::Right
                                                          : MouseButton::Middle,
                                                 false);
                vpMouseCaptured_[b] = false;
            }
            break;
        case SAPP_EVENTTYPE_MOUSE_SCROLL:
            if (gameActive && forPanels && vpHovered_) engine_->input().on_mouse_wheel(e->scroll_y);
            break;
        case SAPP_EVENTTYPE_UNFOCUSED:
        case SAPP_EVENTTYPE_ICONIFIED: engine_->input().release_all(); break;
        case SAPP_EVENTTYPE_FILES_DROPPED:
            ai_on_files_dropped();  // pictures dropped on the window go to the AI Assistant's message (ai_panel.cpp)
            break;
        default: break;
    }
}

void Editor::drop_sliced_job() {
    slicedJob_ = nullptr;
    slicedTests_ = false;
    if (const std::function<void()> abort = std::exchange(slicedAbort_, nullptr)) abort();
    agent_abort("the editor closed the project");
    drop_files_move();
}

// ------------------------------------------------------------------------------------------
std::optional<CommandResult> Editor::run_queued(const std::string& name, const Json& args) {
    const auto t0 = std::chrono::steady_clock::now();
    // these have a way of their own below, which does not pass fx_preview_before_command
    if (name == "game.step" || name == "project.test" || name == "assets.move") (void)finish_aside_writes();
    auto elapsed = [&] {
        return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count();
    };
    auto finishNote = [this, name, args](const std::shared_ptr<std::promise<CommandResult>>& promise, CommandResult r) {
        after_command(name, args, r);
        promise->set_value(std::move(r));
    };
    // The answer of a command in slices whose project closes before its last slice.
    auto abort_note = [this, name](std::promise<CommandResult>& promise, const AiLockRecord& locks) {
        CommandResult gone;
        gone.error = Json::object({{"code", "project_closed"},
                                   {"message", name + " did not finish: the editor closed the project it ran on."},
                                   {"hint", "Open the project again and repeat the call."}});
        ai_give_back_locks(locks, gone);
        promise.set_value(std::move(gone));
    };

    // A window of the project is not a chat of the assistant: its tag says which event asked. It runs with what is
    // allowed now, and one that an agent pressed runs as a command of that agent's run (its folder locks, its record).
    std::string chat = queue_.current_tag();
    std::optional<CommandCapabilityScope> windowHeld;
    std::uint64_t windowStep = 0;
    if (ProjectWindows::is_call_tag(chat)) {
        if (!projectWindows_) {
            CommandResult gone;
            gone.error = Json::object({{"code", "window_closed"},
                                       {"message", "the window that asked for this is closed"},
                                       {"hint", "Open the project again."}});
            return gone;
        }
        ProjectWindows::Admitted admitted = projectWindows_->admit(chat);
        if (admitted.refused) return std::move(admitted.refused);
        const std::string tag = std::exchange(chat, std::move(admitted.chat));
        windowStep = admitted.step;
        windowHeld.emplace(admitted.caps, admitted.hint);
        if (ProjectWindows::takes(name)) {
            if (chat.empty()) return projectWindows_->run_command(tag, name, args);
            std::optional<CommandResult> done;
            agent_held(admitted.caps, chat, [&] { done = projectWindows_->run_command(tag, name, args); });
            return done;
        }
    }
    if (agent_ && name.starts_with("editor.ui.")) return agent_run(name, args);

    // limits.folderLocks: a command of an AI run (the queue tags it with the chat) that writes where another live run holds the folder
    // is refused before it runs. The person's own actions have no tag and never take or hit a lock.
    if (!chat.empty()) {
        if (std::optional<CommandResult> refused = ai_folder_lock_check(chat, name, args)) return refused;
    }

    // game.step with many frames: run it in slices of ~8 ms, one slice per UI frame. A first {frames:0} call applies
    // press/release (and reports bad input at once); the last one builds the same state summary a single call would,
    // with the new-error/warning counters measured from before the first slice.
    // game.input with `frames` slices the same way (its result is the input snapshot with frames and frame).
    const bool inputFrames = name == "game.input";
    if ((name == "game.step" || inputFrames) && args.is_object() && args.contains("frames") &&
        args["frames"].is_number_integer() && args["frames"].get<long long>() > 30 &&
        args["frames"].get<long long>() <= 100000) {
        Json first = args;
        first["frames"] = 0;
        CommandResult r = engine_->commands().call(name, first);
        if (!r.ok) {
            ai_give_back_locks(ai_take_lock_record(), r);
            return r;
        }
        auto promise = queue_.take_current();
        auto locks = std::make_shared<AiLockRecord>(ai_take_lock_record());
        auto finish = [this, locks, done = finishNote](const std::shared_ptr<std::promise<CommandResult>>& pr,
                                                       CommandResult res) {
            ai_give_back_locks(*locks, res);
            done(pr, std::move(res));
        };
        auto left = std::make_shared<int>(args["frames"].get<int>());
        const std::size_t errs0 = error_count();
        const std::uint64_t seq0 = log_last_seq();
        const int total = *left;
        slicedAbort_ = [abort_note, promise, locks] { abort_note(*promise, *locks); };
        slicedJob_ = [this, promise, left, total, inputFrames, errs0, seq0, finish]() {
            const auto s0 = std::chrono::steady_clock::now();
            while (*left > 0) {
                engine_->step(1);
                --*left;
                if (std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - s0).count() > 8.0)
                    break;
            }
            if (*left > 0) return false;
            if (inputFrames) {
                CommandResult r = engine_->commands().call("game.input", Json::object());
                if (r.ok && r.result.is_object()) {
                    r.result["frames"] = total;
                    r.result["frame"] = engine_->frame_index();
                }
                finish(promise, std::move(r));
                return true;
            }
            CommandResult r = engine_->commands().call("game.step", Json::object({{"frames", 0}}));
            if (r.ok && r.result.is_object()) {
                r.result["newLogErrors"] = error_count() - errs0;
                r.result.erase("newWarnings");
                Json logs = Json::array();
                for (const LogEntry& l : recent_logs(10, LogLevel::Warn, seq0))
                    logs.push_back(Json::object(
                        {{"level", log_level_name(l.level)}, {"category", l.category}, {"message", l.message}}));
                if (!logs.empty()) r.result["newWarnings"] = logs;
            }
            finish(promise, std::move(r));
            return true;
        };
        return std::nullopt;
    }

    // project.test: runs the engine's own test runner, which uses process-global state (log sinks and level, the
    // project file system, the live world), so a second engine on a worker thread is not safe. Instead one test file
    // runs per UI frame and the per-file reports are merged. (A single very long file still blocks for its duration.)
    if (name == "project.test") {
        std::vector<std::string> files;
        if (args.is_object() && args.contains("files") && args["files"].is_array()) {
            for (const Json& f : args["files"])
                if (f.is_string()) files.push_back(f.get<std::string>());
        } else {
            for (const auto& f : fs::list("tests", true, ".js"))
                if (f.size() >= 8 && f.compare(f.size() - 8, 8, ".test.js") == 0) files.push_back(f);
        }
        if (files.size() > 1) {
            auto promise = queue_.take_current();
            auto locks = std::make_shared<AiLockRecord>(ai_take_lock_record());
            auto finish = [this, locks, done = finishNote](const std::shared_ptr<std::promise<CommandResult>>& pr,
                                                           CommandResult res) {
                ai_give_back_locks(*locks, res);
                done(pr, std::move(res));
            };
            const std::string filter = args.is_object() ? args.value("filter", std::string()) : std::string();
            auto merged = std::make_shared<Json>(Json::object({{"passed", 0},
                                                               {"failed", 0},
                                                               {"cases", Json::array()},
                                                               {"loadErrors", Json::array()},
                                                               {"logs", Json::array()}}));
            auto summary = std::make_shared<std::string>();
            auto next = std::make_shared<std::size_t>(0);
            slicedAbort_ = [abort_note, promise, locks] { abort_note(*promise, *locks); };
            slicedTests_ = true;
            slicedJob_ = [this, promise, files, filter, merged, summary, next, finish]() {
                Json a = Json::object({{"files", Json::array({files[*next]})}});
                if (!filter.empty()) a["filter"] = filter;
                CommandResult r = engine_->commands().call("project.test", a);
                ++*next;
                if (!r.ok) {
                    finish(promise, std::move(r));
                    return true;
                }
                Json& m = *merged;
                const Json& j = r.result;
                m["passed"] = m["passed"].get<int>() + j.value("passed", 0);
                m["failed"] = m["failed"].get<int>() + j.value("failed", 0);
                if (j.contains("note")) m["note"] = j["note"];
                for (const char* k : {"cases", "loadErrors", "logs"})
                    if (j.contains(k) && j[k].is_array())
                        for (const Json& e : j[k]) m[k].push_back(e);
                const std::string s = j.value("summary", std::string());
                const auto nl = s.rfind('\n');
                if (nl != std::string::npos) *summary += s.substr(0, nl + 1);  // drop the per-file totals line
                if (*next < files.size()) return false;
                if (m["logs"].empty()) m.erase("logs");
                const bool ok = m["failed"].get<int>() == 0 && m["loadErrors"].empty();
                *summary += std::to_string(m["passed"].get<int>()) + " passed, " +
                            std::to_string(m["failed"].get<int>()) + " failed";
                if (!m["loadErrors"].empty())
                    *summary += ", " + std::to_string(m["loadErrors"].size()) + " file(s) failed to load";
                m["ok"] = ok;
                m["summary"] = *summary;
                m["files"] = files;
                CommandResult done;
                done.ok = true;
                done.result = m;
                finish(promise, std::move(done));
                return true;
            };
            return std::nullopt;
        }
    }

    // A move plans and writes on a job; the queue waits for it (frame()), and the caller for its answer.
    if (name == "assets.move" && !testsRunning_) {
        const std::string tag = chat;
        std::shared_ptr<std::atomic<bool>> abandoned = queue_.current_abandoned();
        auto promise = queue_.take_current();
        defer_asset_move(
            args,
            [this, promise, tag, name, args, windowStep](const CommandResult& r) {
                // A window's move is part of the step of the event that asked for it.
                if (windowStep && r.ok && !undo_.empty() && undo_.back().kind == UndoEntry::Kind::Command &&
                    !undo_.back().group)
                    undo_.back().group = windowStep;
                after_command(name, args, r);
                if (!tag.empty()) ai_note_command(tag, name, args, r);  // what a chat's Revert undoes
                promise->set_value(r);
            },
            ai_take_lock_record(), std::move(abandoned), true);
        return std::nullopt;
    }

    fx_preview_before_command(
        name);  // MCP and AI calls: a prefab.save or a scene.format must not write a preview's value
    const CommandInfo* info = engine_->commands().info(name);
    const bool mutating = info && !info->readOnly && command_edits_scene(name, args);
    CommandResult r;
    const std::uint64_t edits = sceneEdits_;
    if (mutating && play_ == PlayState::Edit) {
        // A command with an inverse is a Command step, any other one a snapshot; a refused call leaves no step (edit_command).
        r = edit_command("ai:" + name + ":" + std::to_string(uiFrame_), name, args, nullptr, false, false);
    } else {
        r = engine_->commands().call(name, args);
        after_command(name, args, r);
    }
    if (!chat.empty()) {
        aiSceneEdits_ += sceneEdits_ - edits;
        ai_note_command(chat, name, args, r);  // which chat's run changed what
    }
    // A sheet the AI (or an MCP client) made for the person: offered as a review sheet, without taking the focus. Any command that
    // changes the project and answers with a review sheet id (review.sheet; assets.generate_image with a count: a sheet of candidates
    // for a slot); never a pick, which answers a sheet instead of making one.
    if (r.ok && r.result.is_object() && info && !info->readOnly && name != "review.pick" && name != "assets.pick") {
        const ReviewAnnounce a = review_announce_from(r.result, args);
        if (!a.sheet.empty()) review_announce_sheet(a.sheet, a.label, a.slot, chat.empty() ? "A tool" : "The AI", chat);
    }
    if (elapsed() > 100.0) FA_WARN("editor", "command {} took {:.0f} ms on the UI thread", name, elapsed());
    return r;
}

// Ctrl+S and File > Save: the document panel that has the keyboard saves its own file, any other focus saves the scene.
void Editor::save_focused_document() {
    if (image_focused())
        image_save();  // the Image panel has the keyboard: it saves its document, not the scene
    else if (vector_focused())
        vector_save();
    else if (graph_focused())
        graph_save();
    else if (showSound_ && sound_.panel->focused() && shell_ && shell_->shown("sound"))
        sound_save();
    else if (showMusic_ && music_.panel->focused() && shell_ && shell_->shown("music"))
        music_save();
    else if (showModeler_ && modeler_.focused)
        modeler_save();
    else if (showDialogue_ && dialogue_.panel->focused() && shell_ && shell_->shown("dialogue"))
        dialogue_save(dialogue_.writeIds);
    else
        save_scene_now();
}

namespace {

// An effect of the sprite that moves with the clock, so the edit view has to draw it again and again.
bool sprite_fx_moves(const SpriteFx& fx, bool windy) {
    const bool wave = (fx.waveAmplitude.x != 0.0f || fx.waveAmplitude.y != 0.0f) && fx.waveSpeed != 0.0f;
    const bool sway = (fx.windStrength != 0.0f || (windy && fx.sceneWind > 0.0f)) && fx.windSpeed != 0.0f;
    return (fx.glitchAmount > 0.0f && fx.glitchSpeed != 0.0f) || wave ||
           (fx.wobbleAmount != 0.0f && fx.wobbleSpeed != 0.0f) || fx.hologramAmount > 0.0f || sway;
}

bool any_input_held() {
    if (ImGui::IsAnyMouseDown()) return true;
    for (int k = ImGuiKey_NamedKey_BEGIN; k < ImGuiKey_NamedKey_END; ++k)
        if (ImGui::IsKeyDown(ImGuiKey(k))) return true;
    return false;
}

}  // namespace

bool Editor::draws_on_demand() const { return autotest_ ? atOnDemand_ : drawOnDemand_; }

// Work on another thread wakes the loop when it ends; while it runs, the screen follows its progress 10 times a second.
const char* Editor::running_job() {
    const std::pair<bool, const char*> jobs[] = {
        {export_.job.running(), "export"},
        {setupJob_.running(), "set up"},
        {devices_.deploying(), "deploy"},
        {devices_.changing_live(), "devices"},
        {devices_.taking_screenshot(), "device picture"},  // also how its 15 and 60 s limits are seen
        {phone_.busy(), "phone"},
        {aiMemory_ && aiMemory_->tidy_running(), "ai memory"},
        {level_check_running(), "level check"},
        {updateStage_ == UpdateStage::Installing, "update install"},
        {autoPlay_.running(), "auto play"},
        {levelGenUi_.session.running(), "level generation"},
        {keystoreJob_.running(), "keystore"},
        {setupStatus_.refreshing(), "set up check"},
        {reviewPickJob_.running(), "review pick"},
        {reviewSeedsJob_.running(), "review seeds"},
        {modelerCompareJob_.running(), "model compare"},
        {modelerVariantsJob_.running(), "model variants"},
        {modelerTreeJob_.running(), "model tree"},
        {modeler_command_busy(), "model command"},
        {browserJob_.running(), "project browser"},
        {files_busy(), "project files"},
        {voxelBakeJob_.running(), "voxel bake"},
        {graph_preview_busy(), "material preview"},
        {deviceConsole_.running() > 0, "device console"},
    };
    for (const auto& [running, name] : jobs)
        if (running) return name;
    return nullptr;
}

FrameRequest Editor::needs_frame() {
    check_inspector_layout();
    if (!draws_on_demand()) {
        // The toolkit's clock is told the time all the same: a submenu that opens on hover and a tooltip count with it.
        if (shell_) (void)shell_->ui().next_frame(clock_now(), {sapp_width(), sapp_height(), dpi_ > 0 ? dpi_ : 1.0f});
        FrameRequest every;
        every.always = true;
        return every;
    }
    EditorActivity a;
    a.waiting = queue_.size() > 0 || bool(slicedJob_) || stepPending_ > 0 || coverPending_ ||
                ((!pendingOpen_.empty() || pendingWelcome_) && !has_unsaved_work());
    if (a.waiting) a.waitingFor = queue_.size() > 0 ? "command" : "editor";
    // The autotest's script advances a step a frame: it asks for them, except while it waits (its section about drawing on
    // demand counts what a waiting editor draws).
    if (autotest_ && !atWaitUntil_ && !atWaitAi_) {
        a.waiting = true;
        a.waitingFor = "autotest";
    }
    a.playing = play_ == PlayState::Playing;
    if (uiUp_) {
        a.held = any_input_held();
    }
    a.job = running_job();
    const jobs::Info pool = jobs::info();  // imports, bakes, streaming: their results arrive on a frame
    if (pool.mainTasksQueued > 0) {
        a.waiting = true;
        a.waitingFor = "jobs";
    }
    if (pool.pending > 0 && !a.job) a.job = "jobs";
    a.jobEnded = jobRan_ && !a.job;
    jobRan_ = a.job != nullptr;
    a.moving = animating_;
    if (a.moving) a.movingBy = "panel";
    double interfaceIn = -1.0;
    if (shell_) {
        const toolui::DrawSize size{sapp_width(), sapp_height(), dpi_ > 0 ? dpi_ : 1.0f};
        const toolui::FrameNeed need = shell_->ui().next_frame(clock_now(), size);
        if (need.animate) {
            a.moving = true;
            a.movingBy = "interface";
        }
        interfaceIn = need.wakeIn;
    }
    if (fxPreview_.kind != FxPreview::Kind::None && in_view()) {
        a.moving = true;
        a.movingBy = "preview";
    }
    // What the renderer spreads over frames (histories, probes, samples) finishes after the last change, in a window that
    // can be seen; it has an end (Renderer::still_work).
    if (scenePicture_.settling() && play_ != PlayState::Playing && !app_window_hidden()) {
        a.moving = true;
        a.movingBy = "scene";
    }
    if (uiUp_ && focused_) {
        const ImGuiContext& g = *ImGui::GetCurrentContext();
        if (g.IO.WantTextInput && g.IO.ConfigInputTextCursorBlink && g.ActiveId != 0 &&
            g.InputTextState.ID == g.ActiveId) {
            const double idle = std::chrono::duration<double>(std::chrono::steady_clock::now() - typedAt_).count();
            a.caretIn = caret_change_in(double(g.InputTextState.CursorAnim), idle);
        }
    }
    const double now = clock_now();  // the deadlines count from here
    if (const auto [at, owner] = wakes_.next(); owner) {
        a.wakeIn = std::max(0.0, at - now);
        a.wakeOwner = owner;
    }
    auto sooner = [&](double seconds, const char* owner) {
        if (a.wakeIn >= 0.0 && seconds >= a.wakeIn) return;
        a.wakeIn = seconds;
        a.wakeOwner = owner;
    };
    if (interfaceIn >= 0.0) sooner(interfaceIn, "interface");  // a tooltip to show, a value to commit
    // Its text and its commands wake the loop; this is the run's clock, and the one streamed text is read on.
    if (ai_running()) sooner(ai_streaming() ? 0.001 * AiRun::kStreamMs : 0.5, "ai");
    if (!playAfterOpen_.empty()) sooner(0.05, "play after open");
    if (echoAt_ >= 0.0) sooner(std::max(0.0, echoAt_ - now), "files");
    for (const Toast& t : toasts_) {
        const double in = std::max(0.0, t.expires - now);
        a.toastIn = a.toastIn < 0.0 ? in : std::min(a.toastIn, in);
    }
    return frame_request(a);
}

double Editor::clock_now() const {
    if (lastFrameAt_ == std::chrono::steady_clock::time_point{}) return time_;
    return time_ + std::chrono::duration<double>(std::chrono::steady_clock::now() - lastFrameAt_).count();
}

bool Editor::in_view() const { return focused_ && !app_window_hidden(); }

std::uint64_t Editor::files_revision() const {
    return (engine_ ? engine_->files_revision() : 0) + (focusReturns_ << 40);
}

bool Editor::files_due(double& at, std::uint64_t& seen, double seconds) {
    const std::uint64_t revision = files_revision();
    const FilesDue look =
        files_look(time_ - at, revision != seen, engine_ && engine_->file_watcher()[0] != '\0', seconds);
    if (look.wakeIn >= 0.0) wake_in(look.wakeIn, "files");
    if (!look.due) return false;
    at = time_;
    seen = revision;
    return true;
}

FrameStep Editor::next_frame_step(double dt) {
    const auto now = std::chrono::steady_clock::now();
    const bool first = lastFrameAt_ == std::chrono::steady_clock::time_point{};
    const double real = std::chrono::duration<double>(now - std::exchange(lastFrameAt_, now)).count();
    return frame_step(dt, first ? -1.0 : real, draws_on_demand() && app_draws_on_demand());
}

void Editor::note_motion() {
    if (!engine_) return;
    if (animateFx_ && play_ == PlayState::Edit && !world().feel().reduce_motion()) {
        const bool windy = !scene_wind_field(world().settings(), 0.0).calm();
        world().each<SpriteFx>([&](Entity, SpriteFx& fx) {
            if (sprite_fx_moves(fx, windy)) keep_previewing();
        });
    }
    if (audio_view_shown() && !engine_->audio().active_voices().empty())
        keep_previewing();  // a sound plays in the editor
}

SceneKey Editor::scene_key() const {
    SceneKey k;
    if (!engine_) return k;
    const World& w = engine_->world();
    k.world = w.revision();
    k.entities = w.entity_count();
    k.generation = w.scene_generation();
    k.files = files_revision();
    k.draws = engine_->draw_count();
    for (const std::uint64_t bit : tilemapHiddenBits_) k.hidden += (bit + 1) * 0x9E3779B97F4A7C15ull;  // in any order
    if (const Renderer* r = engine_->renderer()) {
        k.width = r->target_width();
        k.height = r->target_height();
    }
    k.view = int(viewport_view_effective(viewportView_, play_ == PlayState::Edit));
    k.fxClock = animateFx_ && play_ == PlayState::Edit;
    if (play_ == PlayState::Edit && viewCam_.free) {
        const ViewCamera v = viewCam_.camera.view();
        const double flags = (v.orthographic ? 1 : 0) + (viewCam_.hud ? 2 : 0) + 4.0 * double(viewCam_.cut);
        k.camera = {v.position.x, v.position.y, v.position.z, v.rotation.x, v.rotation.y, v.rotation.z,
                    v.rotation.w, v.fov,        v.halfHeight, v.nearPlane,  v.farPlane,   flags + 8.0};
    }
    return k;
}

void Editor::on_frame(double dt) {
    if (probe_) probe_->begin_frame();
    const AppFrameCause cause = app_frame_cause();
    frameRecord_.note(cause);
    const FrameStep step = next_frame_step(dt);
    const bool movedBefore = std::exchange(animating_, false);  // something moved by itself in the last frame
    if (wake_draws_scene(cause.cause, cause.owner)) scenePicture_.touch();
    if (echoAt_ >= 0.0 && time_ >= echoAt_) echoAt_ = -1.0;
    // Everything the UI thread does in a frame (the panels, the share tick, the commands it runs for the AI and MCP) waits at most
    // 0.3 s for a feedback lock another program holds; the caller shows "busy, try again" and the next tick retries.
    const ShareWaitCap uiWait(ui_lock_wait_sec());
    atHeartbeat_.fetch_add(1, std::memory_order_relaxed);  // the autotest's watchdog sees the editor alive
    time_ += step.clock;
    wakes_.begin_frame(time_);
    poll_disk_update();
    poll_files();
    poll_browser_action();
    poll_voxel_bake();
    // The rate while it draws: the dt after a sleep (draw on demand) says how long nothing happened, not how fast it goes.
    if (const std::uint64_t skipped = app_skipped_turns(); skipped != skippedTurns_)
        skippedTurns_ = skipped;
    else if (dt > 0)
        fps_ = fps_ * 0.9 + (1.0 / dt) * 0.1;
    if ((!pendingOpen_.empty() || pendingWelcome_) && !has_unsaved_work() &&
        !files_move_writing()) {  // else draw_project_switch_ask() asks
        std::string dir = std::move(pendingOpen_);
        pendingOpen_.clear();
        pendingWelcome_ = false;
        boot(dir);
        if (!bootError_.empty()) {
            dlgError_ = bootError_;
            showProjectDialog_ = true;
        } else {
            showProjectDialog_ = !engine_;
            dlgError_.clear();
        }
        Renderer::commit_context();
        return;  // fresh GPU state; start rendering next frame
    }
    if (coverPending_) {  // a save in the last frame: the capture commits the GPU frame, so it runs here and not inside the ImGui build
        coverPending_ = false;
        if (play_ == PlayState::Edit) write_project_cover(false);
    }
    answer_eyedropper();  // reading the scene's picture commits the GPU frame too
    if (!playAfterOpen_.empty()) poll_play_after_open();
    dpi_ = sapp_dpi_scale() * float(interface_.scale);
    if (autotest_) autotest_pre_frame();
    agent_reap();  // a stopped run types nothing more
    ai_settings_changed_elsewhere();
    if (engine_) {
        // The Win32 message loop only runs between frames: a long AI command inside this frame makes Windows treat the
        // window as hung. So queued commands share a ~10 ms budget per frame, and the two known long ones are sliced.
        if (slicedJob_) {
            if (slicedJob_()) {
                slicedJob_ = nullptr;
                slicedAbort_ = nullptr;
                slicedTests_ = false;
            }
        } else if (!files_move_running() &&  // what a move rewrites is written by no one else meanwhile
                   queue_.pump([this](const std::string& name, const Json& args) { return run_queued(name, args); },
                               10.0) > 0) {
            scenePicture_.touch();
        }
        // Imports, bakes and streaming end on a frame.
        if (const jobs::Info pool = jobs::info(); pool.pending > 0 || pool.mainTasksQueued > 0) scenePicture_.touch();
        const bool slicing = bool(slicedJob_);
        sync_scene_path();
        timebar_host();
        if (!slicing) timebar_apply();
        if (!slicing && (stepPending_ > 0 || play_ == PlayState::Playing)) timebar_.resumed();
        if (play_ == PlayState::Edit) {
            cells_.refresh(world());
            cells_.update(world(),
                          ImGui::IsMouseDown(ImGuiMouseButton_Left));  // a drag is checked when the button is up
        }
        ai_drain_events();
        console_poll_device();
        update_log_panel();
        update_perf_panel();
        update_reports_panel();
        update_sound_panel();
        update_timeline_panel();
        poll_aside_writes();  // a document written on a thread has its answer (aside_writes.cpp)
        update_table_panel();
        update_particle_panel();
        update_music_panel();
        update_animation_panel();
        update_ai_panel();
        update_image_panel();
        update_voxel_panel();
        update_level_panel();
        update_vector_panel();
        update_graph_panel();
        update_modeler_panel();
        ai_asset_notify_other_chats();
        ai_review_tick();
        const std::uint64_t frameBefore = engine_->frame_index();
        // Play keeps the audio device open through its silences; the edit view opens it for a sound and lets it go.
        engine_->audio().hold_device(play_ != PlayState::Edit);
        fx_preview_tick(dt);  // an Inspector preview (UiMotion, Text reveal) moves on before this frame is drawn
        if (Renderer* r =
                engine_->renderer())  // SpriteFx's wave, wobble, glitch, hologram and wind move in the edit view too
            r->set_fx_clock(animateFx_ && play_ == PlayState::Edit ? time_ : -1.0);
        view_camera_sync();  // the free camera's view, or none: what the frame below draws
        if (stepPending_ > 0) {
            --stepPending_;
            engine_->step(1);
            sync_scene_path();
        } else if (slicing) {
            // a sliced game.step/project.test owns the simulation: extra frames would change its result
        } else {
            // The viewport's debug view (View button > Viewport view) holds for this frame only: a capture outside it is the lit picture.
            const ViewportViewScope viewScope(engine_->renderer(),
                                              viewport_view_effective(viewportView_, play_ == PlayState::Edit));
            // The layers the Tilemap tool hides (its eye toggle): this frame's viewport only, never Play or a capture.
            tilemapHiddenBits_ = tilemap_hidden_bits(world(), tilemap_.hidden, play_ == PlayState::Edit);
            const TilemapHideScope hideScope(engine_->renderer(), tilemapHiddenBits_);
            // The viewport keeps its picture while nothing it shows can have changed (frame_policy.h, ScenePicture).
            const bool moving = play_ == PlayState::Playing || movedBefore || any_input_held() ||
                                fxPreview_.kind != FxPreview::Kind::None;
            const bool draws = scenePicture_.wants(scene_key(), moving, play_ == PlayState::Paused);
            engine_->keep_picture(!draws);
            engine_->frame(dt);
            engine_->keep_picture(false);
            if (draws) {
                const Renderer* r = engine_->renderer();
                scenePicture_.drawn(scene_key(), r ? r->still_work().frames() : 0);
            }
            sync_scene_path();  // a command of the next frame must not see the scene from before a change this one made
            if (play_ == PlayState::Playing) session_frame(dt, frameBefore);
        }
        profile_tick(frameBefore);
        timebar_read();
        note_motion();
    }
    timebarDragging_ = false;  // the UI below says again if the bar is still held

    const int fbW = sapp_width(), fbH = sapp_height();
    const auto interfaceStart = std::chrono::steady_clock::now();
    // A dialog that opens and Play that starts take a drag over the scene away.
    const bool dialog =
        ImGui::GetTopMostPopupModal() != nullptr || (shell_ && shell_->ui().blocking_modal(0) != toolui::kNoNode);
    const bool playing = play_ == PlayState::Playing;
    if ((dialog && !sceneDialog_) || (playing && !scenePlaying_)) sceneInput_.abandon();
    sceneDialog_ = dialog;
    scenePlaying_ = playing;
    sceneInput_.next(float(step.ui));
    if (sceneInput_.pending()) wake_in(0.0, "scene");
    ui::new_frame(fbW, fbH, step.ui, dpi_, shell_ ? shell_->router().cursor(shell_->ui()) : std::nullopt);
    ++uiFrame_;
    free_retired_textures();
    const bool overView = vpHovered_;
    agent_build_ui();
    if (vpHovered_ != overView) scenePicture_.touch();  // what a tool shows under the pointer comes or goes
    if (shell_ && ui::painter()) {
        std::string error;
        ui::flush([this, &error](std::span<const render::UiDrawList> lists) -> const render::UiFrame& {
            return shell_->compose(lists, *ui::painter(), &error);
        });
        if (!error.empty()) FA_WARN("editor", "{}", error);
    } else {
        ui::flush();
    }
    // Panels keep what they read from files for a second or two: after a change, one more frame once those are old.
    if (const std::uint64_t revision = files_revision(); revision != echoSeen_) {
        echoSeen_ = revision;
        echoAt_ = time_ + 2.1;
    }

    // The window pass: the editor's UI (ImGui, its own GPU client) draws into it; the game's picture is a texture in the UI.
    const auto acquireStart = std::chrono::steady_clock::now();
    const std::chrono::duration<double, std::milli> built = acquireStart - interfaceStart;
    const GfxSwapchain swapchain = app_gfx_swapchain();
    if (probe_ && probe_->input()) {
        const auto waited = std::chrono::steady_clock::now() - acquireStart;
        probe_->input()->waited(std::chrono::duration<double, std::milli>(waited).count());
    }
    ui::note_window_swapchain(swapchain);
    // The toolkit paints no background of its own: the window is cleared to it.
    const Color background =
        shell_ ? shell_->theme().color(toolui::ColorRole::Surface) : Color{0.08f, 0.085f, 0.095f, 1.0f};
    const auto passStart = std::chrono::steady_clock::now();
    Renderer::begin_window_pass(swapchain, background);
    ui::draw(swapchain);
    Renderer::end_window_pass();
    Renderer::commit_context();
    // The wait for the window's picture is not the interface's work: it is left out.
    const std::chrono::duration<double, std::milli> passed = std::chrono::steady_clock::now() - passStart;
    profile_interface(built.count() + passed.count());
    if (engine_ && engine_->renderer()) engine_->renderer()->note_commit();

    // After the commit, before this callback returns: window screenshots read the frame just drawn (ui::read_backbuffer).
    bool wantShot = false;
    if (autotest_) autotest_post_frame(wantShot);
    agent_after_frame();
    if (probe_) probe_->end_frame(frameRecord_);
    if (probe_ && probe_->input() && shell_) feed_probe_input(*probe_->input());
}

// FA_EDITOR_PROBE_INPUT: the next of its events, handled as one of the window's and drawn by a frame of its own.
void Editor::feed_probe_input(InputProbe& input) {
    sapp_event ev{};
    if (input.next(shell_->ui(), ev)) {
        input.event_begins();
        on_event(&ev);
        input.event_ends();
        app_note_event("input");
    } else if (input.take_finished()) {
        probe_->write(frameRecord_);
    }
}

// ------------------------------------------------------------------------------------------
// Scene / play mode
Json Editor::snapshot_state() {
    fx_preview_stop();  // a Text reveal preview wrote revealElapsed into the world: the snapshot holds the scene's own value
    timeline_unpose();  // a scrub preview is not part of the scene: the snapshot holds rest values
    tod_unpose();       // the same for the Time of day preview
    timeline_.preview.dirty = true;
    Json s = snapshot_scene(world());
    if (cells_.loaded_count() > 0 && !cells_.suspended()) s["$cells"] = cells_.capture(world());
    return s;
}

void Editor::restore_scene(const Json& snapshot, bool withCells) {
    if (!engine_) return;
    tilemap_.rulesChecked =
        false;  // a restored world can give an entity the revision it had before: check its rules again
    // The cells loaded for editing (cell_edit.h): the snapshot's own, else what is loaded now, else their files. Without `withCells`
    // (Play) they are forgotten for now: the world is replaced and the game streams by distance.
    Json snapCells, keep;
    const bool hasCells = snapshot.is_object() && snapshot.contains("$cells");
    if (hasCells) snapCells = snapshot["$cells"];
    if (withCells) keep = cells_.capture(world());
    // Straight from the in-memory snapshot: no temp file, and the engine's current scene path (engine.info,
    // game.state, scene.save, scene.reload) keeps pointing at the scene being edited.
    // The terrains' samples, holes and splat maps are not in a scene snapshot, and loading a scene forgets every terrain in memory:
    // an undo of an unrelated edit, Play and Stop would silently take back the strokes the user has not saved yet (and the history
    // their Ctrl+Z needs). The terrains with edits or history are held across the load and given back to the entities that come
    // back with the same id and the same heightmap file.
    std::vector<HeldTerrain> kept;
    if (withCells && playHoldsTerrain_) {
        // Stop: the terrains as they were when Play began (the game's own copies, whatever it did to them, are dropped).
        kept = std::move(playTerrains_);
        playTerrains_.clear();
        playHoldsTerrain_ = false;
    } else {
        for (Entity e : world().terrain().entities()) {
            const Terrain3D* t = world().alive(e) ? world().get<Terrain3D>(e) : nullptr;
            const std::shared_ptr<TerrainHeights> h = t ? world().terrain().find(e) : nullptr;
            if (h && (h->any_unsaved() || h->undo_depth() > 0 || h->redo_depth() > 0))
                kept.push_back({world().id_of(e), t->heightmap, h});
        }
        if (!withCells) {  // Play starts: the editor's terrains stay aside untouched, the game edits copies
            playTerrains_ = kept;
            playHoldsTerrain_ = true;
            for (HeldTerrain& k : kept) k.heights = k.heights->clone();
        }
    }
    std::string err;
    bool ok;
    if (hasCells) {
        Json scene = snapshot;
        scene.erase("$cells");
        ok = engine_->load_scene_json(scene, "editor snapshot", &err);
    } else {
        ok = engine_->load_scene_json(snapshot, "editor snapshot", &err);
    }
    if (!ok) notify("Scene restore failed: " + err, 2);
    if (withCells)
        cells_.restore(world(), snapCells, keep);
    else
        cells_.suspend();
    // After the cells: a Terrain3D inside a loaded cell is made again by cells_.restore, so its entity exists only now.
    for (HeldTerrain& k : kept) {
        const Entity e = world().find_by_id(k.id);
        const Terrain3D* t = e.is_null() ? nullptr : world().get<Terrain3D>(e);
        if (t && t->heightmap == k.heightmap) world().terrain().adopt(e, k.heightmap, std::move(k.heights));
    }
}

// The game's accessibility choices for the game feel effects (feel.reduceMotion / feel.reducedEffects) belong to one Play session: a
// game that set them must not leave the editor, which follows the system again, with them, and the next session starts clean.
void Editor::reset_feel_choices() {
    if (!engine_) return;
    world().feel().reduceMotionSetting.reset();
    world().feel().reducedEffectsSetting.reset();
}

bool Editor::command_edits_scene(const std::string& name, const Json& args) const {
    if (command_runs_on_device(name, args)) return false;  // a linked game changes; nothing here
    if (name == "prefab.save" || name == "scene.format" || name == "scene.ascii_edit" || name == "fs.delete" ||
        name == "assets.move")
        return false;                               // files only
    if (name == "project.test") return false;       // puts the edited scene back (install_command_overrides)
    if (name == "vehicle.telemetry") return false;  // records what the game does; the scene is not written
    if (name.rfind("anim.", 0) == 0 && name != "anim.pose" && name != "anim.check" && name != "anim.filmstrip" &&
        name != "anim.exposure")
        return false;  // clip files only
    if (name.rfind("timeline.", 0) == 0 && name != "timeline.play" && name != "timeline.seek" &&
        name != "timeline.stop" && name != "timeline.state")
        return false;  // timeline files only (create, set, add_*, set_*, remove_*, move_keys, restore, check): the Timeline panel keeps its own undo steps
    if (name.rfind("dialogue.", 0) == 0 && name != "dialogue.start" && name != "dialogue.advance" &&
        name != "dialogue.choose" && name != "dialogue.stop" && name != "dialogue.state" && name != "dialogue.set" &&
        name != "dialogue.snapshot" && name != "dialogue.resume")
        return false;  // dialogue files only (create, set_node, add_node, remove_node, rename_node, fix_ids, restore, check...): the Dialogue panel keeps its own undo steps
    if (name.rfind("image.", 0) == 0)
        return false;  // image documents are files; the Image panel keeps its own undo steps
    if (name.rfind("model.paint.", 0) == 0)
        return false;  // paints a model document's pictures and bakes its .glb: files only
    if (name.rfind("voxel.", 0) == 0)
        return false;  // voxel documents are files (the runtime voxel.* commands of a VoxelVolume are not registered by the editor build yet)
    if (name ==
        "level.kit_fit") {  // it declares State, but only apply "scene" touches the scene: a report is no Undo step
        const bool scene = args.is_object() && args.contains("apply") && args["apply"].is_string() &&
                           args["apply"].get<std::string>() == "scene";
        return scene;
    }
    if (name.rfind("level.", 0) ==
        0)  // a level.* command edits the scene only when it declares State (level.assemble, level.title)
        return level_command_edits_scene(engine_ ? engine_->commands().info(name) : nullptr);
    if (name.rfind("vector.", 0) == 0) return false;  // drawings are files; the Vector panel keeps its own undo steps
    if (name.rfind("feel.", 0) == 0)
        return false;  // game feel effects are a moment of the running game, not part of the scene
    if (name.rfind("animator.", 0) == 0) {
        // The content commands work on a graph file (`graph`) or on an Animator (`entity`); only the second is in the scene.
        // set, trigger, scrub and state work on the running game, get only reads.
        if (name == "animator.set" || name == "animator.trigger" || name == "animator.scrub" ||
            name == "animator.state" || name == "animator.get")
            return false;
        if (!args.is_object()) return false;
        if (args.contains("dryRun") && args["dryRun"].is_boolean() && args["dryRun"].get<bool>()) return false;
        if (name == "animator.restore")
            return args.contains("entities") && args["entities"].is_array() && !args["entities"].empty();
        return args.contains("entity");
    }
    if (name == "scene.import_ascii" && args.is_object() && args.contains("path"))
        return false;  // file mode: the world is not touched
    if (name == "ui.reset_layout_positions" && args.is_object() && args.value("dryRun", false))
        return false;  // only lists what it would reset
    if (name == "ragdoll.create" && args.is_object() && args.contains("dryRun") && args["dryRun"].is_boolean() &&
        args["dryRun"].get<bool>())
        return false;  // only says what it would make
    return true;
}

void Editor::after_command(const std::string& name, const Json& args, const CommandResult& r) {
    if (command_runs_on_device(name, args)) return;  // what follows reads this computer's world and files
    if (engine_ && name.rfind("foliage.", 0) == 0) note_foliage_result(args, r);  // also a refusal: stale_history
    if (!r.ok || !engine_) return;
    if (play_ != PlayState::Edit && name.rfind("play.", 0) != 0 && command_edits_scene(name, args)) {
        if (const CommandInfo* ci = engine_->commands().info(name); ci && !ci->readOnly) timebar_.edited();
    }
    // A tile edit (a stroke of the Tilemap tool, the Console, the AI, an Undo or a Redo) changes what the rules of a map read: the
    // rule layers run once now, so their output layers are dressed in this frame, not when the game plays.
    if (play_ == PlayState::Edit && tilemap_command_runs_rules(name, args)) {
        tilemap_.rulesChecked = false;  // tile writes do not move entity_revision: the panel checks the rules again
        if (const CommandInfo* ci = engine_->commands().info(name); ci && !ci->readOnly) engine_->update_tile_rules();
    }
    if (play_ == PlayState::Edit && command_edits_scene(name, args)) {
        if (const CommandInfo* ci = engine_->commands().info(name); ci && !ci->readOnly) {
            // Of a call that names its entities in a list, each one (many: every cell is checked, as for a big selection).
            if (name == "scene.set_components" && args.is_object() && args.contains("entities") &&
                args["entities"].is_array() && cells_.loaded_count() != 0) {
                if (args["entities"].size() > 64)
                    cells_.note_edit(world());
                else
                    for (const Json& item : args["entities"])
                        if (item.is_object() && item.contains("id") && item["id"].is_string())
                            note_cells_edit(item["id"].get<std::string>());
            }
            note_cells_edit(args.is_object() && args.contains("id") && args["id"].is_string()
                                ? args["id"].get<std::string>()
                                : std::string());
        }
    }
    // The review sheets are read again (a sheet made, picked or cleaned up by the AI, the Console or the view itself).
    if (name.rfind("review.", 0) == 0 || name == "assets.pick") {
        review_.listDirty = true;
        review_.sheetDirty = true;
    }
    // The Level generator section reads its sample's Tilemap again (it never does it on a timer).
    if (const CommandInfo* ci = engine_->commands().info(name); ci && !ci->readOnly) levelGenUi_.sampleStale = true;
    // A clip file changed (the Console, the AI or the panel): the pose on screen is out of date.
    if (name.rfind("anim.", 0) == 0 && command_edits_scene(name, args) == false && name != "anim.check" &&
        name != "anim.filmstrip" && name != "anim.exposure")
        anim_.dirtyPose = true;
    // A model or a picture changed (the Console, the AI, a panel): the paint tool reads it again.
    if (modeler_.paint && (name.rfind("model.", 0) == 0 || name.rfind("image.", 0) == 0))
        if (const CommandInfo* ci = engine_->commands().info(name); ci && !ci->readOnly) modeler_.paint->invalidate();
    // Commands that write or delete project files: the Project panel reads the folder again (it never walks the disk per frame).
    // vfx.play and vfx.stop change the running game only (they write no file), and a game plays many of them: no rescan for those.
    if (const CommandInfo* ci = engine_->commands().info(name); ci && !ci->readOnly && name != "vfx.play" &&
                                                                name != "vfx.stop" && name != "animator.set" &&
                                                                name != "animator.trigger")
        for (const char* prefix :
             {"fs.", "assets.", "prefab.", "material.", "image.", "vector.", "sfx.", "vfx.", "audio.", "review.pick",
              "scene.save", "scene.format", "scene.import_ascii", "scene.ascii_edit", "model.paint.", "animator."})
            if (name.rfind(prefix, 0) == 0) {
                project_files_changed();
                break;
            }
    // A file-mode import (scene.import_ascii with `path`, or scene.ascii_edit rebuilding its level) returns `path` and, unless
    // it was a dry run, `saved`: the scene file it wrote.
    const Json& res = r.result;
    const bool fileImport = (name == "scene.import_ascii" || name == "scene.ascii_edit") && res.is_object() &&
                            res.contains("path") && res.contains("saved") && res["saved"].is_string();
    if (!fileImport) return;
    // The scene file that is open was rebuilt on disk (hot reload is off in the editor): load it so the viewport shows it.
    if (!is_open_scene_file(res["saved"].get<std::string>())) return;
    importReloadPending_ = false;
    if (play_ != PlayState::Edit) {
        notify(scenePath_ + " was rebuilt on disk while the game runs. Stop, then Reload the scene to see it.", 1);
        return;
    }
    reload_scene_from_disk(true);  // keepUndo: nothing the user had on screen is lost
    select_id("");
}

std::string Editor::command_scene_path() {
    if (play_ != PlayState::Edit && engine_ && !world().scene_path().empty()) return world().scene_path();
    return scenePath_;
}

bool Editor::is_open_scene_file(const std::string& path) const {
    // A question about the file, not the text: "./scenes/a.scene.json", a link and another case are the same scene.
    auto a = fs::resolve_for_write(path, fs::WriteRoot::Project, true, fs::ManagedFolders::Allow);
    auto b = fs::resolve_for_write(scenePath_, fs::WriteRoot::Project, true, fs::ManagedFolders::Allow);
    if (!a.ok() || !b.ok()) return path == scenePath_;
    std::error_code ec;
    return fs::project_spelling(*a) == fs::project_spelling(*b) || std::filesystem::equivalent(*a, *b, ec);
}

bool Editor::writes_open_scene(const std::string& command, const Json& args) const {
    if (!args.is_object()) return false;
    auto flag = [](const Json& j, const char* key, bool fallback) {
        return j.contains(key) && j[key].is_boolean() ? j[key].get<bool>() : fallback;
    };
    if (flag(args, "dryRun", false)) return false;
    Json spec = args;  // the arguments of the import
    if (command == "scene.ascii_edit") {
        // They are in the level file; what is wrong with it is the command's to report.
        if (!flag(args, "rebuild", true) || !args.contains("file") || !args["file"].is_string()) return false;
        auto level = load_json_file(args["file"].get<std::string>());
        if (!level.ok() || !level.value().is_object()) return false;
        spec = level.value();
    }
    return !flag(spec, "dryRun", false) && spec.contains("path") && spec["path"].is_string() &&
           is_open_scene_file(spec["path"].get<std::string>());
}

void Editor::note_clean_scene() {
    dropAccepted_.reset();
    if (unsavedBeforeEdit_) cleanState_ = snapshot_state();  // inside an edit: settle_clean_state compares when it ends
}

void Editor::begin_call_state() {
    cleanState_.reset();
    callStartState_.reset();
    importReloadPending_ = false;
    if (play_ == PlayState::Edit && !*unsavedBeforeEdit_) callStartState_ = snapshot_state();
}

bool Editor::scene_drop_loses_work() {
    if (!unsavedBeforeEdit_) return has_unsaved_scene();
    if (has_unsaved_terrain() || cells_.any_dirty()) return true;
    if (simulating_) return !cleanState_ && *unsavedBeforeEdit_;  // cleanState_: these frames already changed scene
    const std::optional<Json>& clean = cleanState_ ? cleanState_ : callStartState_;
    return !clean || snapshot_state() != *clean;
}

void Editor::follow_scene_change() {
    if (play_ != PlayState::Edit || testsRunning_) return;
    ++sceneSwaps_;
    importReloadPending_ = false;  // the scene now open was read after any import of this call
    if (world().scene_path() != scenePath_) {
        sync_scene_path();
    } else {  // the same file again
        undo_.clear();
        redo_.clear();
        dirty_ = false;
        cells_.reload(world());
    }
    note_clean_scene();
}

void Editor::end_scripted_scene_change(CommandResult& r) {
    if (play_ != PlayState::Edit || !engine_) return;
    const std::optional<std::string> next = engine_->pending_scene_change();
    if (!next) return;
    if (!scene_drop_loses_work()) {
        engine_->apply_scene_change_now();
        return;
    }
    engine_->cancel_scene_change();
    const bool reload = is_open_scene_file(*next);
    const std::string message = "The scene '" + scenePath_ + "' has unsaved changes: " +
                                (reload ? std::string("reloading it") : "loading '" + *next + "'") +
                                " from a script would drop them.";
    std::string hint = "Save first (fa.call(\"scene.save\") before the load, or Ctrl+S), or drop them with ";
    hint += reload ? std::string("fa.call(\"scene.reload\", {discardUnsaved: true}).")
                   : "fa.call(\"scene.load\", {path: \"" + *next + "\", discardUnsaved: true}).";
    if (cells_.any_dirty()) hint += " Changed cells are written by the editor's Save, not by scene.save.";
    if (r.ok) {
        r.ok = false;
        r.result = Json();
        r.error = Json::object({{"code", "unsaved_changes"}, {"message", message}, {"hint", hint}});
    }
    FA_WARN("editor", "{} {}", message, hint);
}

void Editor::reload_imported_scene() {
    if (!importReloadPending_) return;
    importReloadPending_ = false;
    if (play_ != PlayState::Edit) return;
    ++sceneSwaps_;
    cleanState_.reset();           // the file is newer than any load or save the call made before
    reload_scene_from_disk(true);  // keepUndo: nothing the user had on screen is lost
    select_id("");
}

void Editor::settle_clean_state() {
    if (!cleanState_) return;
    Json clean = std::move(*cleanState_);
    cleanState_.reset();
    if (play_ != PlayState::Edit || snapshot_state() == clean) return;
    // A script loaded or saved the scene and went on changing it: that is unsaved, and Undo takes it back.
    undo_.push_back(UndoEntry::snapshot(std::move(clean)));
    redo_.clear();
    lastEditKey_.clear();
    lastEditKind_ = UndoEntry::Kind::Snapshot;
    note_scene_edit();
    note_cells_edit();
}

void Editor::sync_scene_path() {
    // Commands (scene.load from the console or the AI) may switch scenes behind our back. While the game runs, the scene it is
    // in is its own matter: the edited scene, its path, mark, undo steps and cells wait for Stop.
    if (!engine_ || play_ != PlayState::Edit) return;
    const std::string p = world().scene_path();
    if (p.empty() || p == scenePath_) return;
    scenePath_ = p;
    undo_.clear();
    redo_.clear();
    dirty_ = false;
    cells_.reset();
}

bool Editor::open_scene(const std::string& path) {
    if (!engine_) return false;
    if (play_ != PlayState::Edit) stop();
    std::string err;
    if (!engine_->load_scene(path, &err)) {
        notify("Cannot open scene '" + path + "': " + err, 2);
        return false;
    }
    scenePath_ = path;
    world().set_scene_path(path);
    undo_.clear();
    redo_.clear();
    selection_.clear();
    dirty_ = false;
    cells_.reset();
    notify("Opened " + path);
    return true;
}

bool Editor::save_scene_now() {
    (void)finish_aside_writes();  // "saved" covers what was typed in a table
    if (!engine_) return false;
    if (play_ != PlayState::Edit) {
        notify("Stop the game before saving (play-mode changes are temporary).", 1);
        return false;
    }
    if (files_move_writing()) {
        notify("A move is still writing files: save when it has finished.", 1);
        return false;
    }
    fx_preview_stop();
    timeline_unpose();  // the file holds rest values, never a scrub preview
    tod_unpose();       // nor a Time of day preview
    timeline_.preview.dirty = true;
    // An edit the editor could not attribute (or one whose check still waits) has not reached the dirty marks yet: look at every loaded
    // cell now, so the choices below see what the save will find (as play() does).
    if (cells_.loaded_count() > 0) {
        cells_.note_edit(world());
        cells_.update(world(), false);
    }
    std::vector<PrefabExpanded> expanded;
    // The scene's own file is written only when the scene itself changed: a session that edited one cell writes that cell's file
    // (and the index when its bounds changed) and leaves the rest of the project's files alone.
    if (dirty_ || !cells_.any_dirty() || has_unsaved_terrain()) {
        auto r = save_scene_file(world(), scenePath_, false, nullptr, &expanded);
        if (!r) {
            notify("Save failed: " + r.error().to_string(), 2);
            return false;
        }
        dirty_ = false;
        notify("Saved " + scenePath_);
    }
    if (cells_.any_dirty() && !cells_save(false, 0, 0)) {
        project_files_changed();
        return false;
    }
    project_files_changed();
    if (!expanded.empty()) {
        std::string ids;
        for (std::size_t i = 0; i < expanded.size() && i < 3; ++i) ids += (i ? ", " : "") + expanded[i].id;
        if (expanded.size() > 3) ids += ", ...";
        notify(std::to_string(expanded.size()) + " prefab instance(s) were saved as inline entities (" + ids + "; " +
                   expanded.front().id + ": " + expanded.front().reason + "); they no longer follow their prefab file.",
               1);
    }
    coverPending_ =
        true;  // the saved scene as the tile of the "My games" wall (at most once a minute): written at the start of the next frame, not inside this one's UI build
    return true;
}

void Editor::reload_scene_from_disk(bool keepUndo, bool keepHistory) {
    if (!engine_) return;
    if (play_ != PlayState::Edit) stop();
    // What is on screen now; with keepUndo it becomes the first Ctrl+Z step, so nothing is lost silently.
    Json before;
    if (keepUndo) before = snapshot_state();
    std::string err;
    if (!engine_->load_scene(scenePath_, &err)) {
        notify("Reload failed: " + err, 2);
        return;
    }
    world().set_scene_path(scenePath_);
    if (!keepUndo || !keepHistory) undo_.clear();  // the older steps go back to `before`, and on from there
    redo_.clear();
    if (keepUndo) undo_.push_back(std::move(before));
    dirty_ = false;
    cells_.reload(
        world());  // the loaded cells are read again from their files too (a dirty scene or cell was asked about first)
    notify("Reloaded " + scenePath_);
}

// The assistant edits the scene in edit mode only: what it changed after Play would be thrown away at Stop. So Play
// (and Step, which starts the game too) waits while ANY chat's run is going, and the AI panel sends nothing while the game
// runs. The note names the chats that are working (ai_editing_note).
bool Editor::ai_blocks_play() {
    if (play_ == PlayState::Edit && slicedTests_) {  // each file of the tests takes the live world and puts it back
        notify("The project's tests are running: play when they end.", 1);
        return true;
    }
    if (play_ != PlayState::Edit || !ai_running()) return false;
    notify(ai_editing_note(), 1);
    return true;
}

bool Editor::typing() const {
    return (ImGui::GetCurrentContext() && ImGui::GetIO().WantTextInput) || (shell_ && shell_->ui().text_input().wanted);
}

void Editor::play() {
    if (!engine_ || play_ == PlayState::Playing) return;
    if (ai_blocks_play()) return;
    if (files_move_writing()) {
        notify("A move is still writing files: press Play when it has finished.", 1);
        return;
    }
    (void)finish_aside_writes();  // the game reads what was typed
    if (play_ == PlayState::Edit) {
        sync_scene_path();  // a scene the edit view has just loaded is the one the game starts from, and Stop returns to
        give_up_scene_drags();  // before the snapshot: a drag in the middle is not what Play starts from
        fx_preview_stop();
        timeline_unpose();  // the cells and the snapshot read the scene's own values, not the preview's
        tod_close();        // the game runs its own clock: the Time of day preview ends
        cells_.update(world(), false);
        playSnapshot_ = snapshot_state();
        engine_->begin_load_trace();  // the session's loading section and first-use order start with the scene's load
        restore_scene(playSnapshot_,
                      false);  // fresh instantiate: scripts and physics start clean; the game streams its cells
        engine_->set_play_world(
            true);  // a command that writes scene data (lightmap.bake_status apply) skips it: Stop throws it away
        reset_feel_choices();
        engine_->input()
            .discard_pending_edges();  // nothing advanced the views while editing: old taps are not the first step's
        session_begin();
        timebar_.reset();
        timebarSelected_ = selection_.ids();
    }
    run_.skipNext = true;
    engine_->set_paused(false);
    play_ = PlayState::Playing;
    // Keys reach the game only while the viewport is focused: focus it now (draw_viewport), unless the user types elsewhere.
    vpFocusNext_ = !typing();
    if (vpFocusNext_ && shell_) shell_->keys_to_view();
}

void Editor::pause() {
    if (!engine_ || play_ != PlayState::Playing) return;
    engine_->set_paused(true);
    play_ = PlayState::Paused;
    engine_->input().release_all();
}

void Editor::step_once() {
    if (!engine_) return;
    if (ai_blocks_play()) return;
    scenePicture_.touch();
    if (play_ == PlayState::Edit) {
        fx_preview_stop();
        timeline_unpose();
        tod_close();
        cells_.update(world(), false);
        playSnapshot_ = snapshot_state();
        engine_->begin_load_trace();
        restore_scene(playSnapshot_, false);
        engine_->set_play_world(true);
        reset_feel_choices();
        engine_->input().discard_pending_edges();
        play_ = PlayState::Paused;
        session_begin();
        timebar_.reset();
        timebarSelected_ = selection_.ids();
    } else if (play_ == PlayState::Playing) {
        pause();
    }
    // Engine::step renders; run it INSTEAD of engine.frame() next frame (sokol allows one render per frame).
    ++stepPending_;
}

void Editor::stop(bool tellWaiting) {
    if (!engine_ || play_ == PlayState::Edit) return;
    write_project_cover(true);  // the last frame of the game, before the scene is put back
    mark_finish(true);          // a note being typed is kept
    session_end();
    engine_->end_load_trace();  // a no-op after session_end; the editor's own reads after Stop are never recorded
    engine_->set_paused(true);
    engine_->input().release_all();
    play_ = PlayState::Edit;
    stepPending_ = 0;
    engine_->set_play_world(false);
    engine_->set_scene_path(scenePath_);  // the game may have changed scene: the edited one is current again
    restore_scene(playSnapshot_);         // the cells loaded for editing come back from the snapshot
    playSnapshot_ = Json();
    timebar_.reset();
    timebarJumped_ = false;
    reset_feel_choices();
    if (tellWaiting) tell_waiting_vehicle_changes();
}

// ------------------------------------------------------------------------------------------
// Selection and edits
Entity Editor::selected() {
    if (!engine_ || selection_.primary().empty()) return kNullEntity;
    Entity e = world().find_by_id(selection_.primary());
    if (e.is_null() || !world().alive(e)) return kNullEntity;
    return e;
}

void Editor::select(Entity e) { selection_.replace((e.is_null() || !engine_) ? std::string() : world().id_of(e)); }

const Selection& Editor::selection() {
    // Only in Edit: the game may destroy a selected entity (or load another scene) while it runs, and on Stop the scene comes
    // back as it was, with the selection the user made. Pruning in Play/Pause would drop those ids for good. The readers skip an
    // id that is gone (selected() is null when the primary is).
    if (engine_ && play_ == PlayState::Edit) {
        World& w = world();
        selection_.prune([&w](const std::string& id) {
            const Entity e = w.find_by_id(id);
            return !e.is_null() && w.alive(e);
        });
    }
    return selection_;
}

std::vector<std::string> Editor::selection_roots() {
    if (!engine_) return {};
    const Selection& sel = selection();  // Edit: drops what no longer exists
    World& w = world();
    std::vector<std::string> alive;  // in Play/Pause the set is not pruned: leave out what the game destroyed
    for (const std::string& id : sel.ids()) {
        const Entity e = w.find_by_id(id);
        if (!e.is_null() && w.alive(e)) alive.push_back(id);
    }
    std::vector<std::string> ids = without_selected_descendants(alive, [&w](const std::string& id) {
        const Entity e = w.find_by_id(id);
        const Entity p = e.is_null() ? kNullEntity : w.parent(e);
        return p.is_null() ? std::string() : w.id_of(p);
    });
    if (ids.size() < 2) return ids;
    // The order the Hierarchy shows: a depth-first walk of the scene, keeping the selected ones. A selected entity's children are
    // not walked: none of them is in `ids`.
    const std::set<std::string> wanted(ids.begin(), ids.end());
    std::vector<std::string> ordered;
    std::vector<Entity> stack;
    const std::vector<Entity> roots = w.roots();
    stack.assign(roots.rbegin(), roots.rend());
    while (!stack.empty() && ordered.size() < ids.size()) {
        const Entity e = stack.back();
        stack.pop_back();
        if (!w.alive(e)) continue;
        const std::string id = w.id_of(e);
        if (wanted.count(id)) {
            ordered.push_back(id);
            continue;
        }
        const std::vector<Entity> kids = w.children(e);
        stack.insert(stack.end(), kids.rbegin(), kids.rend());
    }
    return ordered;
}

void Editor::note_cells_edit(const std::string& extraId) {
    if (!engine_ || cells_.loaded_count() == 0) return;
    constexpr std::size_t kMaxNamed = 64;  // a bigger selection: check every cell instead
    const std::vector<std::string>& ids = selection_peek().ids();
    bool named = false,
         unknown = false;  // unknown: an id that no longer names a live entity (deleted by the AI, the Console, MCP)
    if (ids.size() <= kMaxNamed) {
        for (const std::string& id : ids) {
            const Entity e = world().find_by_id(id);
            if (e.is_null() || !world().alive(e)) continue;
            cells_.note_edit(world(), e);
            named = true;
        }
        if (!extraId.empty()) {
            const Entity e = world().find_by_id(extraId);
            if (!e.is_null() && world().alive(e)) {
                cells_.note_edit(world(), e);
                named = true;
            } else {
                unknown =
                    true;  // which cell it was in is not known: check every cell, as CellEdit::note_edit does for a dead entity
            }
        }
    }
    if (!named || unknown) cells_.note_edit(world());
}

bool Editor::begin_edit(const std::string& key) {
    if (play_ != PlayState::Edit || !engine_) return false;
    const bool coalesce =
        lastEditKind_ == UndoEntry::Kind::Snapshot && edit_coalesces(key, lastEditKey_, time_, lastEditTime_);
    lastEditTime_ = time_;
    lastEditKey_ = key;
    lastEditKind_ = UndoEntry::Kind::Snapshot;
    note_scene_edit();
    note_cells_edit();
    if (coalesce) return false;
    undo_.push_back(UndoEntry::snapshot(snapshot_state()));  // the stack drops the oldest beyond its caps
    redo_.clear();
    return true;
}

bool Editor::push_command_entry(const std::string& key, std::vector<UndoCommand> forward,
                                std::vector<UndoCommand> inverse, CoalesceMode mode) {
    if (play_ != PlayState::Edit || !engine_) return false;
    const bool coalesce =
        lastEditKind_ == UndoEntry::Kind::Command && edit_coalesces(key, lastEditKey_, time_, lastEditTime_);
    lastEditTime_ = time_;
    lastEditKey_ = key;
    lastEditKind_ = UndoEntry::Kind::Command;
    note_scene_edit();
    note_cells_edit();
    std::set<std::string> terrainIds;  // a terrain edit: its history may have let go of the steps of the oldest entries
    for (const UndoCommand& c : inverse)
        if (c.cmd == "terrain.undo" && c.args.is_object() && c.args.contains("entity") && c.args["entity"].is_string())
            terrainIds.insert(c.args["entity"].get<std::string>());
    for (const std::string& id : terrainIds) {  // the steps are numbered now, right after the terrain made them
        const Entity te = world().find_by_id(id);
        const std::shared_ptr<TerrainHeights> h = te.is_null() ? nullptr : world().terrain().find(te);
        if (h) number_terrain_steps(forward, inverse, id, std::uint64_t(h->history_lost()) + h->undo_depth());
    }
    if (undo_.push_command(std::move(forward), std::move(inverse), coalesce, mode)) redo_.clear();
    for (const std::string& id : terrainIds) drop_terrain_entries_past_history(id);
    return true;
}

// The terrain keeps its last kTerrainHistorySteps edits (and a byte budget). The calls of the undo list that name a step it let go
// (their number, UndoCommand::step, is at most its history_lost() counter) are taken out, where they could only answer "nothing to
// undo" in front of older entries that still work, with a toast. A step is judged by its number alone: not by how many entries the
// list holds (it trims its own, and a terrain.undo run by hand leaves an entry whose step is gone) and not by the terrain's depth.
void Editor::drop_terrain_entries_past_history(const std::string& id) {
    const Entity e = world().find_by_id(id);
    const std::shared_ptr<TerrainHeights> h = e.is_null() ? nullptr : world().terrain().find(e);
    if (!h || h->history_lost() == 0) return;
    const TerrainDrop dropped = drop_terrain_steps(undo_, id, h->history_lost());
    if (dropped.steps > 0)
        notify(std::format(
                   "The terrain keeps its last {} steps / {} MB of edits: {} older terrain edit{} can no longer be "
                   "undone and {} taken out of the undo list.",
                   kTerrainHistorySteps, kTerrainHistoryBytes >> 20, dropped.steps, dropped.steps == 1 ? "" : "s",
                   dropped.steps == 1 ? "was" : "were"),
               1);
}

// Takes the foliage commands of `id` that `all` / `historyId` / `lost` pick (undo_inverse.h) out of both lists, with a toast that
// starts with `why` when an undo row went (no toast when `why` is empty).
void Editor::drop_foliage_rows(const std::string& id, bool all, std::uint64_t historyId, std::uint64_t lost,
                               const std::string& why) {
    FoliageDrop d;
    for (UndoStack* s : {&undo_, &redo_}) {
        const FoliageDrop part = all ? drop_foliage_all(*s, id) : drop_foliage_steps(*s, id, historyId, lost);
        d.steps += part.steps;
        d.entries += part.entries;
    }
    if (d.steps > 0 && !why.empty())
        notify(std::format("{} {} foliage edit{} of '{}' can no longer be undone and {} taken out of the undo list.",
                           why, d.steps, d.steps == 1 ? "" : "s", id, d.steps == 1 ? "was" : "were"),
               1);
}

// Every foliage command passes here (the viewport tool, the Console, the AI and the undo rows themselves). The foliage history
// lives in memory and forgets: its oldest steps go beyond kFoliageHistorySteps / kFoliageHistoryBytes, all of it when the file or
// the fields changed outside the foliage commands (historyReset, stale_history) or when the total budget needs room
// (historiesEvicted). The undo rows of a step that is gone can only answer "nothing_to_undo", so they leave the lists: each
// foliage.undo / foliage.redo of a row carries its history's id and its absolute step number (finish_undo_plan), and only those
// numbered `historyLost` or less go. Counting lost steps against the oldest rows instead would drop rows that still work (the
// editor's own list trims too, and a continued stroke is one step).
void Editor::note_foliage_result(const Json& args, const CommandResult& r) {
    const std::string id = args.is_object() && args.contains("entity") && args["entity"].is_string()
                               ? args["entity"].get<std::string>()
                               : std::string();
    const std::string cleared =
        "The foliage history of this entity was cleared (its file or fields changed outside the foliage commands):";
    if (!r.ok) {
        if (!id.empty() && r.error.is_object() && r.error.contains("code") && r.error["code"] == "stale_history")
            drop_foliage_rows(id, true, 0, 0, cleared);
        return;
    }
    const Json& res = r.result;
    if (!res.is_object()) return;
    if (res.contains("historiesEvicted") && res["historiesEvicted"].is_array())
        for (const Json& other : res["historiesEvicted"])
            if (other.is_string())
                drop_foliage_rows(other.get<std::string>(), true, 0, 0,
                                  std::format("All foliage histories together keep {} MB, so the history of this "
                                              "entity was cleared:",
                                              kFoliageHistoryTotalBytes >> 20));
    const auto number = [&](const char* key) -> std::uint64_t {
        return res.contains(key) && res[key].is_number_unsigned() ? res[key].get<std::uint64_t>() : 0;
    };
    // The foliage entity of these rows was deleted (and the engine dropped its history): the rows can only fail, even after an Undo of
    // the delete brings the entity back. They go without a word: the delete is what the user did.
    if (res.contains("historiesPruned") && res["historiesPruned"].is_array())
        for (const Json& gone : res["historiesPruned"])
            if (gone.is_string()) drop_foliage_rows(gone.get<std::string>(), true, 0, 0, std::string());
    const std::uint64_t historyId = number("historyId");
    if (id.empty() || historyId == 0) return;  // a dryRun, or a call that changed nothing
    if (res.contains("historyReset"))
        drop_foliage_rows(id, true, 0, 0, cleared);
    else
        drop_foliage_rows(id, false, historyId, number("historyLost"),
                          std::format("A Foliage keeps its last {} edits / {} MB in memory:", kFoliageHistorySteps,
                                      kFoliageHistoryBytes >> 20));
}

// Runs the commands of a Command entry in order. A list of several commands that fails midway is run back: the scene is
// put to what it was before the first one (a transient snapshot, never stored), so a step is applied whole or not at
// all, and the error names the command that failed. A list of one command needs no snapshot: a refused command changes
// nothing.
bool Editor::run_undo_commands(const UndoCommands& cmds, bool forward) {
    Json before;
    if (cmds.size() > 1) before = snapshot_state();
    for (const UndoCommand& c : cmds) {
        const CommandResult r = engine_->commands().call(c.cmd, c.args);
        after_command(c.cmd, c.args, r);
        if (r.ok) continue;
        if (!before.is_null()) restore_scene(before);
        notify("Could not " + std::string(forward ? "redo" : "undo") + " the edit: " + c.cmd + ": " +
                   command_error_text(r.error) + (before.is_null() ? "" : " (the scene was put back as it was)"),
               2);
        return false;
    }
    return true;
}

// Undo (forward false) or redo (forward true) of the newest entry of `from`; the entry moves to the other stack.
void Editor::step_history(bool forward) {
    UndoStack& from = forward ? redo_ : undo_;
    UndoStack& to = forward ? undo_ : redo_;
    // So is a table's; a refused one is told, and this press undoes nothing.
    if (!finish_aside_writes()) return;
    // A paint write still on its thread is finished first: its entry is the newest one.
    if (modeler_.paint && modeler_.paint->writing()) {
        modeler_.paint->finish_write();
        if (const auto out = modeler_.paint->take_outcome()) model_paint_outcome(*out);
    }
    if (play_ != PlayState::Edit || from.empty() || !engine_) return;
    if (filesMove_) {
        notify("A move is still running: try again when it has finished.", 1);
        return;
    }
    if (modeler_baking() && (from.back().is_special("$modeler") || from.back().is_special("$modelpaint"))) {
        notify("The model is being saved: try again when that is done.", 1);
        return;
    }
    if (dressup_baking()) {
        notify("The character is being baked: try again when that is done.", 1);
        return;
    }
    levelGenUi_.sampleStale = true;  // the Level generator section reads its sample again
    tilemap_.rulesChecked = false;   // tile writes do not move entity_revision: the panel checks the rules again
    // A step of a document panel (clip file, image, drawing, sound, effect, song, model): the panel undoes it and pushes
    // the entry on the other stack itself.
    using Apply = void (Editor::*)(const Json&, bool);
    struct Special {
        const char* key;
        Apply apply;
    };
    static const Special kSpecials[] = {
        {"$clip", &Editor::anim_apply_clip_undo},          // anim_panel.cpp
        {"$clip3d", &Editor::anim3d_apply_undo},           // anim3d_editor.cpp
        {"$rig2d", &Editor::rig2d_apply_undo},             // bone_autorig.cpp
        {"$kit", &Editor::kit_apply_undo},                 // dressup_edit.cpp
        {"$image", &Editor::image_apply_undo},             // image_editor.cpp
        {"$vector", &Editor::vector_apply_undo},           // vector_editor.cpp
        {"$sound", &Editor::sound_apply_undo},             // sound_editor.cpp
        {"$particle", &Editor::particle_apply_undo},       // particle_editor.cpp
        {"$graph", &Editor::graph_apply_undo},             // material_graph_editor.cpp
        {"$music", &Editor::music_apply_undo},             // music_editor.cpp
        {"$modeler", &Editor::modeler_apply_undo},         // modeler_editor.cpp
        {"$modelpaint", &Editor::model_paint_apply_undo},  // model_paint_panel.cpp
        {"$timeline", &Editor::timeline_apply_undo},       // timeline_panel.cpp
        {"$table", &Editor::table_apply_undo},             // table_editor.cpp
        {"$dialogue", &Editor::dialogue_apply_undo},       // dialogue_editor.cpp
        {"$worldmap", &Editor::worldmap_apply_undo},       // world_map_panel.cpp
        {"$voxel", &Editor::voxel_apply_undo},             // voxel_panel.cpp
        {"$level", &Editor::level_apply_undo},             // level_panel.cpp
        {"$animgraph", &Editor::anim_graph_apply_undo},    // anim_graph_panel.cpp
        // The files a project's window wrote (project_windows.cpp).
        {"$windowFiles", &Editor::window_files_apply_undo},
    };
    if (from.back().kind == UndoEntry::Kind::Special) {
        for (const Special& sp : kSpecials) {
            if (!from.back().is_special(sp.key)) continue;
            const UndoEntry entry = from.take_back();
            lastEditKey_.clear();
            (this->*sp.apply)(entry.data, forward);
            return;
        }
    }
    if (from.back().kind == UndoEntry::Kind::Command) {  // forward and inverse command lists (M98.7e)
        UndoEntry entry = from.take_back();
        lastEditKey_.clear();
        // The pose holds rest values (boneRest, savedClip) taken before this step: put them back first, so the step changes
        // the rest values the panel then poses again (the snapshot path got this from the new scene generation).
        if (anim_.posed) anim_unpose();
        anim_.dirtyPose = true;
        fx_preview_stop();
        timeline_unpose();
        timeline_.preview.dirty = true;
        tod_unpose();
        // An entry that cannot be applied is dropped (after the scene was put back): it would block every older step.
        // A step that only wrote a file (a prefab saved from the Project panel) leaves the scene as saved as it was.
        const bool fileOnly = entry.forward.size() == 1 && entry.forward[0].cmd == "prefab.save";
        if (entry.forward.size() == 1 && entry.forward[0].cmd == "assets.move")  // on a job, like every move
            return step_asset_move(std::move(entry), forward);
        const bool ok = run_undo_commands(forward ? entry.forward : entry.inverse, forward);
        if (ok) to.push_back(std::move(entry));
        if (fileOnly) {
            project_files_changed();
            return;
        }
        note_scene_edit();
        cells_.note_edit(world());
        return;
    }
    to.push_back(UndoEntry::snapshot(snapshot_state()));
    UndoEntry s = from.take_back();
    to.back().aiMarks = s.aiMarks;
    to.back().group = s.group;
    restore_scene(s.data);
    if (s.aiMarks) ai_change_marks_follow(*s.aiMarks, forward);
    if (play_ == PlayState::Edit && engine_)
        engine_->update_tile_rules();  // the restored maps' output layers are dressed in this frame
    note_scene_edit();
    cells_.note_edit(world());
    lastEditKey_.clear();
}

// One step of the person: an entry, or all those one event of a window made (UndoEntry::group).
void Editor::step_group(bool forward) {
    // Refused with a sentence; the step whose move runs still has the rest of its entries to take (waitingGroup_).
    if (filesMove_) return step_history(forward);
    UndoStack& from = forward ? redo_ : undo_;
    const std::uint64_t group = from.empty() ? 0 : from.back().group;
    waitingGroup_ = 0;
    step_history(forward);
    step_rest_of_group(group, forward);
}

void Editor::step_rest_of_group(std::uint64_t group, bool forward) {
    UndoStack& from = forward ? redo_ : undo_;
    while (group && !from.empty() && from.back().group == group) {
        if (filesMove_) {  // a move goes on over later frames: the older entries of the step wait for it
            waitingGroup_ = group;
            return;
        }
        const std::size_t before = from.size();
        step_history(forward);
        if (from.size() >= before) break;  // refused (Play, a move that runs): the rest stays
    }
}

void Editor::undo() { step_group(false); }

void Editor::redo() { step_group(true); }

void Editor::set_window_title(const std::string& title) {
    windowTitle_ = title;
    app_set_title(title);
}

void Editor::notify(const std::string& text, int level) {
    const double seconds = level >= 2 ? 6.0 : 3.5;
    add_toast(Toast{text, level, time_ + seconds, seconds});
    if (level >= 2)
        FA_ERROR("editor", "{}", text);
    else if (level == 1)
        FA_WARN("editor", "{}", text);
    else
        FA_INFO("editor", "{}", text);
}

void Editor::notify_action(const std::string& text, const std::string& label, std::function<void()> action,
                           const std::string& id) {
    Toast t{text, 0, time_ + 8.0, 8.0};
    t.actionLabel = label;
    t.action = std::move(action);
    t.actionId = id;
    add_toast(std::move(t));
    FA_INFO("editor", "{}", text);
}

void Editor::add_toast(Toast toast) {
    constexpr std::size_t kMostKept = 50;  // what "N more" counts at most; the log has every one of them
    if (!toasts_.empty()) {
        Toast& last = toasts_.back();
        if (last.text == toast.text && last.level == toast.level && last.actionLabel == toast.actionLabel &&
            last.actionId == toast.actionId) {
            toast.count = last.count + 1;
            last = std::move(toast);  // its time starts again, and the button does what the last one would
            return;
        }
    }
    toasts_.push_back(std::move(toast));
    if (toasts_.size() > kMostKept) toasts_.erase(toasts_.begin());
}

void Editor::open_screenshots_folder() {
    const std::string dir = projectDir_ + "/.factoria/screenshots";
    std::error_code ec;
    std::filesystem::create_directories(dir, ec);
    if (std::string why = open_in_file_manager(dir); !why.empty()) notify(why, 1);
}

// ------------------------------------------------------------------------------------------
// Layout and top-level UI
void Editor::build_ui() {
    ImGuiIO& io = ImGui::GetIO();
    poll_export();
    poll_devices();
    poll_phone();
    poll_auto_play();
    poll_review();
    modeler_poll_tree();      // the Model panel's New tree row (tree.create)
    modeler_poll_variants();  // section M6: the Model panel's Variants run (model.variants, then review.sheet)
    modeler_poll_compare();   // section M6: the Model panel's comparison with a reference picture
    modeler_poll_command();   // ...and its Save and Check
    poll_platform_settings();
    poll_setup();
    trust_check_poll();
    lightmap_poll();  // every frame, the panel open or not: a finished bake is handed to the scene at once
    draw_main_menu();

    if (!engine_) welcome_keys();

    // F1 is Help, also while typing: it types nothing.
    if (ImGui::IsKeyPressed(ImGuiKey_F1, false)) open_help({});

    // Keyboard shortcuts (not while typing).
    if (engine_ && !typing() && panelFieldReturning_ == 0) {
        // With the system menu bar (macOS) Cmd+S, Z and Shift+Z are key equivalents of its Save, Undo and Redo items: the menu takes
        // the key, and handling it here too would act twice.
        const bool ctrl = io.KeyCtrl && !nativeMenu_;
        if (ctrl && ImGui::IsKeyPressed(ImGuiKey_S, false)) save_focused_document();
        if (ctrl && shell_ && ImGui::IsKeyPressed(ImGuiKey_Comma, false)) open_interface_settings();
        if (ctrl && !io.KeyShift && ImGui::IsKeyPressed(ImGuiKey_Z, false)) undo();
        if ((ctrl && ImGui::IsKeyPressed(ImGuiKey_Y, false)) ||
            (ctrl && io.KeyShift && ImGui::IsKeyPressed(ImGuiKey_Z, false)))
            redo();
        // Copy, Cut and Paste of entities, while the Hierarchy or the Viewport has the keyboard (the other panels keep these keys).
        // The native menu on macOS binds none of them (it would take the key from the Animation panel too), so the key is
        // always seen here, with Cmd as io.KeyCtrl.
        if (io.KeyCtrl && !io.KeyShift && !io.KeyAlt && entity_clipboard_keys_active()) {
            if (ImGui::IsKeyPressed(ImGuiKey_C, false)) entity_copy();
            if (ImGui::IsKeyPressed(ImGuiKey_X, false)) entity_cut();
            if (ImGui::IsKeyPressed(ImGuiKey_V, false)) entity_paste();
        }
        if (ImGui::IsKeyPressed(ImGuiKey_F5, false)) {
            if (play_ == PlayState::Edit && io.KeyShift)
                play_from_viewport_centre();  // Shift+F5: Play with the player at the surface in the middle of the viewport
            else if (play_ == PlayState::Edit)
                play();
            else
                stop();
        }
        if (ImGui::IsKeyPressed(ImGuiKey_F6, false)) {
            if (play_ == PlayState::Playing)
                pause();
            else
                play();
        }
        if (ImGui::IsKeyPressed(ImGuiKey_F8, false)) timebar_step_back();
        if (ImGui::IsKeyPressed(ImGuiKey_F10, false)) step_once();
        if (ImGui::IsKeyPressed(ImGuiKey_F9, false)) mark_problem();
    }

    // The frame: the toolbar, the dock that says where each panel goes, the status line (shell.h).
    if (engine_ && !shell_) build_shell();
    if (!engine_) {
        menuTop_ = std::max(menuTop_, ImGui::GetMainViewport()->WorkPos.y);
        welcome_settings_step(sapp_width(), sapp_height(), dpi_ > 0 ? dpi_ : 1.0f, menuTop_);
    }
    std::array<bool*, kShellPanels> flags{};
    std::array<bool, kShellPanels> before{};
    if (shell_ && engine_) {
        flags = panel_flags();
        if (resetLayout_) {
            shell_->layout().reset(shell_->panels());
            for (std::size_t i = 0; i < kShellPanels; ++i) *flags[i] = shell_->layout().contains(shell_panels()[i].id);
            resetLayout_ = false;
        }
        shell_->sync(flags);
        if (projectWindows_) projectWindows_->frame();
        if (toolForms_) toolForms_->frame();
        carry_panel_drag();
        const bool full = full_play();
        // Below the menu bar of the window, which is ImGui's (macOS draws its own above the window).
        if (!full) menuTop_ = std::max(menuTop_, ImGui::GetMainViewport()->WorkPos.y);
        shell_->begin(sapp_width(), sapp_height(), dpi_ > 0 ? dpi_ : 1.0f, full ? 0.0f : menuTop_);
        if (full) {
            shell_->declare_stage();
            declare_play_overlay();
            if (!stageShown_) shell_->ui().set_focus(Shell::kStage);  // the keys are the game's
        } else {
            sync_inspector();
            declare_toolbar();
            shell_->declare_dock();
            declare_status_bar();
            declare_hierarchy_dialog();
            declare_files_dialogs();
            declare_inspector_dialogs();
        }
        declare_recipe_notice();  // over the game too: a saved source is noticed while playing full-window
        declare_ai_revert_dialog();
        declare_review_pick_dialog();
        declare_settings_dialogs();
        if (projectWindows_) projectWindows_->declare_dialogs();
        shell_->end(flags);
        if (projectWindows_) projectWindows_->events();
        if (toolForms_) toolForms_->events();
        stageShown_ = full;
        quick_pick(std::exchange(quickPick_, {}));
        if (full != full_play())
            wake_in(0.0, "panels");  // Play or Stop was pressed: the next frame has the other shape
        for (const char* mode : {"select", "move", "rotate", "scale"})
            at_track_node(std::string("toolbar:gizmo:") + mode, std::string("editor/toolbar/") + mode);
        track_view_header();
        track_hierarchy();
        track_files();
        track_inspector();
        track_log();
        track_sound();
        track_timeline();
        track_table();
        track_perf();
        track_reports();
        track_particle();
        track_dialogue();
        track_music();
        track_animation();
        track_ai();
        answer_ai_revert();
        answer_review();
        track_image();
        track_voxel();
        track_level();
        track_vector();
        track_graph();
        track_modeler();
        at_track_node("ask:field", "editor/status/ask");
        update_settings_panel();
        update_export_panel();
        update_devices_panel();
        update_help_panel();
        for (const char* what : {"panels", "export", "more"})
            at_track_node(std::string("toolbar:") + what, std::string("editor/toolbar/") + what);
        for (const char* what : {"play", "pause", "stop"})
            at_track_node(std::string("play:") + what, std::string("editor/playbar/") + what);
        for (std::size_t i = 0; i < kShellPanels; ++i) before[i] = *flags[i];
        draw_timebar_window();
    }

    if (engine_) {
        // The panels below only peek at the selection (selection_peek()). An AI command or an undo may have deleted entities
        // since the last frame: drop them once here, so no panel counts a dead id and a dead primary hands over to a live one.
        selection();
        for (std::size_t i = 0; i < kShellPanels; ++i)
            if (!*flags[i]) panel_closed(i);
        cancel_strokes_on_focus_loss();
        if (showViewport_) draw_viewport();
        scene_paint_tick();  // (before the Model panel: it says who has the brush)
        update_tool_sections();
        update_level_sections();
        update_postfx_section();
        update_cells_section();
        update_level_gen_section();
        worldmap_update();  // also while the panel is closed: a stroke in flight and the workers' results are taken
        if (pendingFocus_) {
            if (shell_) shell_->show_window(pendingFocus_);
            ImGui::SetWindowFocus(pendingFocus_);
            pendingFocus_ = nullptr;
        }
        if (shell_) {
            shell_->after_panels();
            save_shell();
            for (std::size_t i = 0; i < kShellPanels; ++i) {
                if (*flags[i] !=
                    before[i]) {  // a panel opened or closed itself or another: the dock takes it next frame
                    wake_in(0.0, "panels");
                    break;
                }
            }
        }
    }
    draw_project_dialog();
    draw_toasts();
    draw_mark_popup();
    feedback_share_tick();
    draw_update_popup();
    draw_share_consent();
    draw_send_window();
    draw_disk_update_notice();
    if (panelFieldReturning_ > 0) {
        --panelFieldReturning_;
        wake_in(0.0, "panels");
    }

    // Unsaved changes dialogs.
    draw_quit_ask();
    draw_project_switch_ask();
    if (!pendingScene_.empty()) ImGui::OpenPopup("Unsaved changes##open");
    if (ImGui::BeginPopupModal("Unsaved changes##open", nullptr, ImGuiWindowFlags_AlwaysAutoResize)) {
        ImGui::Text("Scene '%s' has unsaved changes.", scenePath_.c_str());
        auto close = [&] {
            pendingScene_.clear();
            ImGui::CloseCurrentPopup();
        };
        if (ImGui::Button("Save, then open")) {
            std::string p = pendingScene_;
            if (save_scene_now()) open_scene(p);
            close();
        }
        ImGui::SameLine();
        if (ImGui::Button("Discard changes")) {
            std::string p = pendingScene_;
            dirty_ = false;
            open_scene(p);
            close();
        }
        ImGui::SameLine();
        if (ImGui::Button("Cancel")) close();
        ImGui::EndPopup();
    }
    if (showReloadConfirm_) ImGui::OpenPopup("Reload scene##confirm");
    if (ImGui::BeginPopupModal("Reload scene##confirm", nullptr, ImGuiWindowFlags_AlwaysAutoResize)) {
        ImGui::TextUnformatted("Discard unsaved changes and reload the scene from disk?");
        if (ImGui::Button("Reload")) {
            reload_scene_from_disk();
            showReloadConfirm_ = false;
            ImGui::CloseCurrentPopup();
        }
        ImGui::SameLine();
        if (ImGui::Button("Cancel")) {
            showReloadConfirm_ = false;
            ImGui::CloseCurrentPopup();
        }
        ImGui::EndPopup();
    }
}

}  // namespace fa::editor

namespace fa {
int run_editor(const EditorOptions& options) {
    editor::Editor ed(options);
    return ed.run();
}
}  // namespace fa
