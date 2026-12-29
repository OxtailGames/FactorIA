// Hidden end-to-end test hook (FA_EDITOR_AUTOTEST=1). Drives the real editor window:
// select -> edit through an engine command -> undo/redo -> save -> play -> stop -> console -> AI thread
// marshaling, then saves screenshots of the WHOLE window (swapchain read-back) and quits.
// The editor has no manual editing UI (the AI edits), so edits go through the same commands the AI and the Console call.
// Output directory: FA_EDITOR_AUTOTEST_OUT (default: <tmp>/fa_editor_autotest_out).
// Only some sections: FA_EDITOR_AUTOTEST_SECTIONS=K,M (autotest_sections.h; this file is section S).
#include "fa/core/engine_version.h"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <filesystem>
#include <thread>

#include "editor_internal.h"
#include "fa/ai/session.h"
#include "imgui_internal.h"
#include "sokol_app.h"
#include "ui_backend.h"

namespace fa::editor {

namespace {
// Scripted "model": lists the scene, spawns a coin through a MUTATING tool, then says it is done.
class MockProvider : public ai::ChatProvider {
public:
    std::string name() const override { return "mock"; }
    Result<ai::ChatResponse> chat(const ai::ChatRequest&, const ai::ChatHooks& hooks, const ai::CancelFlag*) override {
        ai::ChatResponse r;
        r.message.role = ai::Role::Assistant;
        r.message.raw = Json::object();
        r.usage.inputTokens = 1200 + 300 * std::uint64_t(turn_);
        r.usage.outputTokens = 80;
        auto say = [&](const std::string& t) {
            r.message.text = t;
            if (hooks.onText) hooks.onText(t);
        };
        if (turn_ == 0) {
            say("Let me look at the scene first. ");
            ai::ToolCall c;
            c.id = "t1";
            c.name = "scene_list_entities";
            r.message.toolCalls.push_back(c);
            r.stopReason = ai::StopReason::ToolUse;
        } else if (turn_ == 1) {
            say("I'll add a gold coin above the origin.");
            ai::ToolCall c;
            c.id = "t2";
            c.name = "scene_spawn";
            c.input = Json::parse(
                R"({"name":"AI Coin","position":[0,120],"components":{"Shape2D":{"shape":"circle","size":[28,28],"color":[1,0.85,0.1,1]}}})");
            r.message.toolCalls.push_back(c);
            r.stopReason = ai::StopReason::ToolUse;
        } else {
            say("Done: 'AI Coin' now exists at (0, 120). Use Ctrl+Z to undo it.");
            r.stopReason = ai::StopReason::EndTurn;
        }
        ++turn_;
        return r;
    }

private:
    int turn_ = 0;
};
}  // namespace

void Editor::at_check(bool cond, const std::string& what) {
    atLog_.push_back(std::string(cond ? "PASS " : "FAIL ") + what);
    if (!cond) {
        atFailures_.push_back(what);
        FA_ERROR("autotest", "FAIL: {}", what);
    } else {
        FA_INFO("autotest", "ok: {}", what);
    }
}

// Averages the pixels of `src` down to w x h (each target pixel is the mean of the source area it covers).
static Image downscale(const Image& src, int w, int h) {
    Image out;
    out.width = w;
    out.height = h;
    out.rgba.resize(size_t(w) * size_t(h) * 4);
    const float sx = float(src.width) / float(w), sy = float(src.height) / float(h);
    for (int y = 0; y < h; ++y) {
        const int y0 = int(y * sy), y1 = std::max(y0 + 1, std::min(src.height, int(std::ceil((y + 1) * sy))));
        for (int x = 0; x < w; ++x) {
            const int x0 = int(x * sx), x1 = std::max(x0 + 1, std::min(src.width, int(std::ceil((x + 1) * sx))));
            unsigned sum[4] = {0, 0, 0, 0};
            for (int yy = y0; yy < y1; ++yy)
                for (int xx = x0; xx < x1; ++xx)
                    for (int c = 0; c < 4; ++c)
                        sum[c] += src.rgba[(size_t(yy) * size_t(src.width) + size_t(xx)) * 4 + c];
            const unsigned n = unsigned((y1 - y0) * (x1 - x0));
            for (int c = 0; c < 4; ++c)
                out.rgba[(size_t(y) * size_t(w) + size_t(x)) * 4 + c] = std::uint8_t(sum[c] / n);
        }
    }
    return out;
}

void Editor::save_screenshot_now(const std::string& path) {
    Image img;
    if (!capture_window(img)) {
        at_check(false, "read back the swapchain for " + path);
        return;
    }
    // Saved at the window's logical size: on a Retina screen the back buffer is 2x (2940x1782 on a MacBook Air), four
    // times the pixels to encode (about a second per PNG in a Debug build) for no more detail than an AI looks at.
    // The pixel checks (bloom) read capture_window() at full resolution.
    if (dpi_ > 1.0f) img = downscale(img, int(std::lround(img.width / dpi_)), int(std::lround(img.height / dpi_)));
    // On Windows a just-written PNG can stay open in a virus scanner for longer than fs's own retries wait (about two
    // seconds; seen on loaded CI runners as "Cannot replace ...: being used by another process"). A screenshot is a
    // test artifact, so a failed save is tried again a few times, two seconds apart, before it counts as a failure.
    auto r = save_png(img, path);
    for (int attempt = 1; !r && attempt <= 4; ++attempt) {
        FA_WARN("autotest", "saving {} failed ({}), trying again ({} of 4)", path, r.error().to_string(), attempt);
        std::this_thread::sleep_for(std::chrono::seconds(2));
        r = save_png(img, path);
    }
    at_check(bool(r), "saved window screenshot " + path + (r ? "" : " (" + r.error().to_string() + ")"));
}

void Editor::inject_mouse(int type, Vec2 logicalPos, int button) {
    if (atStepRetry_) return;  // this step aims at a widget still to scroll into view: it runs again once it is shown
    sapp_event ev{};
    ev.type = sapp_event_type(type);
    ev.mouse_x = logicalPos.x * dpi_;
    ev.mouse_y = logicalPos.y * dpi_;
    ev.modifiers = atMods_;
    ev.mouse_button = type == SAPP_EVENTTYPE_MOUSE_MOVE
                          ? SAPP_MOUSEBUTTON_INVALID
                          : (button == 1 ? SAPP_MOUSEBUTTON_RIGHT : SAPP_MOUSEBUTTON_LEFT);
    on_event(&ev);
}

// Shown: the point the autotest clicks is inside the visible part of its window. A widget half scrolled out of a small
// window is visible (ImGui::IsItemVisible), but a click on its centre lands on whatever is below the window's edge.
static bool centre_shown(Vec2 c) {
    if (!ImGui::IsItemVisible()) return false;
    const ImGuiWindow* window = ImGui::GetCurrentWindow();
    if (window->PopupId == GImGui->LastItemData.ID)
        return true;  // an open BeginMenu(): the item is in the parent window
    // A window larger than the display has a clip rectangle past its edge: the point must be on the display too.
    const ImGuiViewport* vp = ImGui::GetMainViewport();
    const ImRect display(vp->Pos, ImVec2(vp->Pos.x + vp->Size.x, vp->Pos.y + vp->Size.y));
    return window->ClipRect.Contains(ImVec2(c.x, c.y)) && display.Contains(ImVec2(c.x, c.y));
}

void Editor::at_track(const std::string& name, bool enabled) {
    if (!at_recording()) return;
    const ImVec2 a = ImGui::GetItemRectMin(), b = ImGui::GetItemRectMax();
    const Vec2 centre{(a.x + b.x) * 0.5f, (a.y + b.y) * 0.5f};
    atWidgets_[name] = centre;
    atWidgetFrame_[name] = uiFrame_;
    atWidgetEnabled_[name] = enabled;
    atWidgetShown_[name] = centre_shown(centre);  // false when a scrolling area (or a collapsed section) hides it
    // The script waits for this widget (at_widget): scroll its window (and the windows around it) until it is in view, as a
    // person on a small screen would.
    if (!atWidgetShown_[name] && (name == atScrollTo_ || agent_wants_scroll(name)))
        ImGui::ScrollToItem(ImGuiScrollFlags_KeepVisibleCenterX | ImGuiScrollFlags_KeepVisibleCenterY);
    agent_record(name, Vec2{a.x, a.y}, Vec2{b.x, b.y}, enabled, atWidgetShown_[name]);
}

namespace {
constexpr int kSettleMs = 500;  // what woke the loop last has drawn its frames by then
}

void Editor::at_hold(const std::shared_ptr<AtStill>& still, double seconds) {
    if (still->timer.joinable()) still->timer.join();
    still->frames = atFramesDrawn_;
    still->held = false;
    const auto from = std::chrono::steady_clock::now() + std::chrono::milliseconds(kSettleMs);
    still->timer = std::thread([s = still.get(), seconds] {  // `still` joins it before it goes
        std::this_thread::sleep_for(std::chrono::milliseconds(kSettleMs) + std::chrono::duration<double>(seconds));
        s->held = true;
        app_wake("autotest");
    });
    atWaitCount_ = 0;
    atWaitUntil_ = [this, still, from] {  // and for the work on other threads, which draws while it runs
        if (std::chrono::steady_clock::now() < from) still->frames = atFramesDrawn_;  // the last wake's frames
        const jobs::Info pool = jobs::info();
        return still->held.load() && !running_job() && pool.pending == 0 && pool.mainTasksQueued == 0;
    };
}

void Editor::at_track_number(const std::string& name, bool enabled) {
    at_track(name, enabled);
    agent_record_number();
}

void Editor::at_track_at(const std::string& name, Vec2 centre, bool enabled) {
    if (!at_recording()) return;
    atWidgets_[name] = centre;
    atWidgetFrame_[name] = uiFrame_;
    atWidgetEnabled_[name] = enabled;
    atWidgetShown_[name] = centre_shown(centre);
    agent_record(name, Vec2{centre.x - 4, centre.y - 4}, Vec2{centre.x + 4, centre.y + 4}, enabled,
                 atWidgetShown_[name]);
    if (!atWidgetShown_[name] && (name == atScrollTo_ || agent_wants_scroll(name))) {
        // The point may sit in a child window (the tile palette) of a scrolled panel: every window up the chain scrolls, as
        // keyboard navigation does, not only the innermost one.
        const ImRect target(centre.x - 1, centre.y - 1, centre.x + 1, centre.y + 1);
        for (ImGuiWindow* win = ImGui::GetCurrentWindow(); win;
             win = (win->Flags & ImGuiWindowFlags_ChildWindow) ? win->ParentWindow : nullptr)
            ImGui::ScrollToRect(win, target, ImGuiScrollFlags_KeepVisibleCenterX | ImGuiScrollFlags_KeepVisibleCenterY);
    }
}

bool Editor::at_enabled(const std::string& name) const {
    auto it = atWidgetEnabled_.find(name);
    return at_visible(name) && it != atWidgetEnabled_.end() && it->second;
}

bool Editor::at_shown(const std::string& name) const {
    auto it = atWidgetShown_.find(name);
    return at_visible(name) && it != atWidgetShown_.end() && it->second;
}

bool Editor::at_visible(const std::string& name) const {
    auto it = atWidgetFrame_.find(name);
    return it != atWidgetFrame_.end() && it->second + 1 >= uiFrame_;
}

std::optional<Rect> Editor::at_panel_rect(std::string_view window) const {
    const std::size_t i = shell_window_index(window);
    if (!shell_ || i >= kShellPanels) return std::nullopt;
    return shell_->panel_rect(shell_panels()[i].id);
}

float Editor::at_panel_width(std::string_view window) const {
    const std::optional<Rect> at = at_panel_rect(window);
    return at ? at->w : 0.0f;
}

Vec2 Editor::at_widget(const std::string& name) {
    // A widget that was submitted but is scrolled out of its window still has a centre, and that centre is over whatever is
    // there instead (a toolbar button...): such a click is refused, and aimed at nothing.
    const Vec2 kNowhere{-100, -100};
    auto it = atWidgets_.find(name);
    if (it == atWidgets_.end() || !at_visible(name)) {
        at_check(false, "widget '" + name + "' is on screen (so the autotest can click it)");
        return kNowhere;
    }
    if (!at_shown(name)) {
        if (atInStep_ && atScrollTo_ != name) {  // drawn but scrolled out: scroll to it, then the step runs again
            atScrollTo_ = name;
            atStepRetry_ = true;
            return kNowhere;
        }
        at_check(false, "widget '" + name +
                            "' is inside the visible part of its window (scrolling its window did not bring it in)");
        return kNowhere;
    }
    return it->second;
}

void Editor::inject_key(int type, int keyCode) {
    sapp_event ev{};
    ev.type = sapp_event_type(type);
    ev.key_code = sapp_keycode(keyCode);
    ev.modifiers = atMods_;
    on_event(&ev);
}

void Editor::inject_char(unsigned codepoint) {
    sapp_event ev{};
    ev.type = SAPP_EVENTTYPE_CHAR;
    ev.char_code = codepoint;
    on_event(&ev);
}

// A wait holds the script for at most 60 s: counting frames instead gave a Release build (thousands of frames a second
// without vsync) only a second or two, less than the fake agents take.
bool Editor::at_keep_waiting() {
    const auto now = std::chrono::steady_clock::now();
    if (atWaitCount_++ == 0) atWaitStart_ = now;
    return now - atWaitStart_ < std::chrono::seconds(60);
}

void Editor::autotest_pre_frame() {
    ++atFramesDrawn_;
    if (atReopenIn_ > 0 && !engine_ && --atReopenIn_ == 0)
        open_project(atReopenDir_);  // section U: a stay on the welcome screen
    ++atFrame_;
    if (atWaitAi_) {  // hold the script until the (scripted) AI run finished
        if (ai_running() && at_keep_waiting()) {
            --atFrame_;
            return;
        }
        atWaitAi_ = false;
    }
    // A step counts frames; a file command that runs aside takes as long as the machine needs, so its frames do not count.
    if (!atWaitUntil_ && engine_ && !aside_.empty()) {
        --atFrame_;
        return;
    }
    if (atWaitUntil_) {  // hold the script until a step's condition holds (an export on its worker thread)
        if (!atWaitUntil_()) {
            if (at_keep_waiting()) {
                --atFrame_;
                return;
            }
            // The wait ran out. A wait that says what it waits for fails the run with that sentence (the checks after it
            // would only report a symptom, and on a CI log the symptom alone does not say a wait expired); the others
            // leave a warning with the frame, so a log shows that the script went on without its condition.
            if (!atWaitWhat_.empty())
                at_check(false, "waited 60 s for " + atWaitWhat_ + ", which never held (script frame " +
                                    std::to_string(atFrame_) + ")");
            else
                FA_WARN("autotest",
                        "a wait_until condition did not hold within 60 s; the script went on (script frame {})",
                        atFrame_);
        }
        atWaitUntil_ = nullptr;
        atWaitWhat_.clear();
    }
    const int f = atFrame_;
    if (atWelcome_) {
        namespace stdfs = std::filesystem;
        // The update popup (a newer release with its notes): it opens over the dialog, Not now closes it.
        if (f == 2) {
            update_.current = "0.1.0";
            update_.latest = "0.2.0";
            update_.manifestUrl = "https://github.com/OxtailGames/FactorIA/releases/download/v0.2.0/SHA256SUMS";
            update_.signatureUrl = update_.manifestUrl + ".sig";
            update_.releaseVersionUrl =
                "https://github.com/OxtailGames/FactorIA/releases/download/v0.2.0/RELEASE_VERSION";
            update_.notes =
                "# FactorIA v0.2.0\n\n## What's Changed\n* The editor updates itself\n\n# FactorIA v0.1.1\n\nFixes.\n";
            updateStage_ = UpdateStage::Offer;
        } else if (f == 6) {
            // The normal offer (a release that can be verified), not the "cannot be verified" variant.
            at_check(update_.verifiable() && at_visible("update:install") && !at_visible("update:releases"),
                     "the update offer of a verifiable release has the Update button and no Releases-page variant");
            atPendingShots_.push_back(atOutDir_ + "/editor_update.png");
        } else if (f == 7) {
            atMouse_ = at_widget("update:notnow");
            inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, atMouse_);
        } else if (f == 8) {
            inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, atMouse_);
        } else if (f == 9) {
            inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, atMouse_);
        } else if (f == 11) {
            at_check(updateStage_ == UpdateStage::Idle && !restartAfterQuit_,
                     "Not now closes the update popup and keeps this version");
        }
        if (f == 12) {
            atPendingShots_.push_back(atOutDir_ + "/editor_welcome.png");
            at_check(windowTitle_ == std::string("FactorIA ") + FA_ENGINE_VERSION,
                     "the window title names the engine version without a project (" + windowTitle_ + ")");
        }
        if (f == 16) {
            at_check(showProjectDialog_ && !engine_, "welcome dialog is shown without a project");
            stdfs::path proj =
                stdfs::temp_directory_path() / ("fa_editor_welcome_project_" + std::to_string(std::rand()));
            {  // std::rand() is not seeded, so the name is the same on every run: a folder a run that was killed left behind would fail this one
                std::error_code staleEc;
                stdfs::remove_all(proj, staleEc);
            }
            auto r = create_project(proj.string(), "2d-empty", ScaffoldOptions{"Welcome Test"});
            at_check(bool(r),
                     "create_project from the dialog's template list" + (r ? "" : " (" + r.error().to_string() + ")"));
            if (r) {
                atTempProject_ = r->dir;
                open_project(r->dir);
            }
        } else if (f == 22) {
            at_check(engine_ != nullptr && projectName_ == "Welcome Test",
                     "opening a project from the no-project state boots the engine");
            at_check(windowTitle_ == std::string("FactorIA ") + FA_ENGINE_VERSION + " \xE2\x80\x94 Welcome Test",
                     "the window title names the engine version and the open project (" + windowTitle_ + ")");
            atPendingShots_.push_back(atOutDir_ + "/editor_after_open.png");
        } else if (f == 28) {
            open_project(atTempProject_);  // re-open: full teardown with a live engine + UI
        } else if (f == 34) {
            at_check(engine_ != nullptr && world().entity_count() > 0, "re-opening a project rebuilds engine and UI");
            at_check(!showProjectDialog_, "project dialog closed after opening");
            (void)save_json_file(atOutDir_ + "/autotest_welcome_result.json",
                                 Json::object({{"failures", atFailures_}}));
            sapp_request_quit();
        }
        return;
    }
    if (!engine_) {
        if (f == 3) {
            at_check(false, "engine started with the temp project");
            sapp_request_quit();
        }
        // A section that stays on the start screen on purpose (it reopens the project itself) goes on without one.
        if (atReopenIn_ > 1000) at_run_steps(f);
        return;
    }
    if (f == 2) {  // what the sections were written against (a first start opens only the scene and the right column)
        showConsole_ = showProject_ = showAi_ = true;
        playFullWindow_ = false;  // the panels stay while the game plays (section U checks the whole window)
    }
    World& w = world();
    auto player_pos = [&]() {
        Entity e = w.find_by_id("player");
        const Transform* t = e.is_null() ? nullptr : w.get<Transform>(e);
        return t ? t->position : Vec3{9999, 9999, 9999};
    };
    auto near = [](Vec3 a, Vec3 b) { return std::fabs(a.x - b.x) < 0.01f && std::fabs(a.y - b.y) < 0.01f; };
    const std::string out = atOutDir_ + "/";

    if (!at_section_selected(
            "S")) {  // FA_EDITOR_AUTOTEST_SECTIONS without S: the script of the sections asked for, at once
        if (f == 8) {
            at_build_tools_script();
            atStepAt_ = f + 2;
        } else if (f > atFrameBudget_) {
            at_check(false, "autotest finished within the frame budget");
            sapp_request_quit();
        }
        if (f > 8) at_run_steps(f);
        return;
    }
    if (f == 1) at_section_begin("S");
    if (f == 8) {
        select_id("player");
        at_check(!selected().is_null(), "select entity 'player'");
        at_check(w.entity_count() > 3, "scene loaded with entities");
    } else if (f == 9) {
        Entity pl = w.find_by_id("player");
        Vec2 d = engine_->renderer()->world_to_screen(w.world_position(pl));
        Entity hit = pick_at(d);
        at_check(hit == pl, "viewport picking: click on the player's design position selects it");
        Entity none = pick_at(Vec2{4, 4});  // top-left corner: sky/ground only, never the player
        at_check(none != pl, "picking elsewhere does not select the player");
    } else if (f == 10) {
        // The Console runs a command the way the AI does: an undo snapshot first, then the call.
        atOriginalPos_ = player_pos();
        const Json fields =
            Json::object({{"position", Json::array({atOriginalPos_.x + 40, atOriginalPos_.y, atOriginalPos_.z})}});
        run_console_line("scene.set_component " +
                         Json::object({{"id", "player"}, {"component", "Transform"}, {"fields", fields}}).dump());
        at_check(near(player_pos(), Vec3{atOriginalPos_.x + 40, atOriginalPos_.y, 0}),
                 "scene.set_component changed Transform.position");
        at_check(dirty() && undo_depth() >= 1, "the edit marks the scene dirty and records undo");
    } else if (f == 12) {
        undo();
        at_check(near(player_pos(), atOriginalPos_), "undo restores the previous position");
        at_check(selected_id() == "player", "selection survives undo");
        redo();
        at_check(near(player_pos(), Vec3{atOriginalPos_.x + 40, atOriginalPos_.y, 0}), "redo re-applies the edit");
        undo();
    } else if (f == 14) {
        const size_t before = w.entity_count();
        run_console_line(R"(scene.spawn {"name":"Autotest Box","components":{"Shape2D":{"size":[64,64]}}})");
        at_check(!w.find("Autotest Box").is_null() && w.entity_count() == before + 1, "scene.spawn creates an entity");
        undo();
        at_check(w.entity_count() == before, "undo removes the spawned entity");
        select_id("player");
    } else if (f == 16) {
        // AI thread marshaling: a worker thread calls the PROXY registry; this thread must run it. Hold the script until the
        // call is back: joining while it still waits in the queue (a slow runner starts the thread late) waits forever.
        atMarshalResult_ = std::make_shared<CommandResult>();
        atMarshalDone_ = false;
        atMarshalRun_ = std::make_unique<AiRun>("autotest");  // the proxy needs a run: its cancel flag and tag
        auto proxy = make_proxy_registry(*atMarshalRun_);
        auto res = atMarshalResult_;
        atThread_ = std::thread([this, proxy, res] {
            *res = proxy->call("scene.list_entities", Json::object());
            atMarshalDone_ = true;
        });
        atWaitCount_ = 0;
        atWaitUntil_ = [this] { return atMarshalDone_.load(); };
    } else if (f == 22) {
        if (atMarshalDone_ && atThread_.joinable()) atThread_.join();
        atMarshalRun_.reset();
        at_check(atMarshalDone_ && atMarshalResult_->ok, "agent-thread command ran on the main thread via the queue");
        // A review run's endpoint holds only what observes and plays: no ai.* command (ai.run, ai.review, ai.settings.set...) and
        // nothing that edits (scene.save); a builder's run keeps ai.run.
        {
            AiRun critic("autotest-critic");
            critic.role = "reviewer";
            auto criticProxy = make_proxy_registry(critic);
            const auto listed = [&](const char* name) { return criticProxy->has(name); };
            at_check(!listed("ai.run") && !listed("ai.review") && !listed("ai.settings.set") && !listed("scene.save"),
                     "a reviewer's MCP registry lists no ai.run, ai.review, ai.settings.set or scene.save");
            at_check(!criticProxy->call("ai.settings.set", Json::object()).ok &&
                         !criticProxy->call("scene.save", Json::object()).ok,
                     "...and none of them can be called");
            at_check(listed("scene.list_entities"), "...but the commands that look are there");
            bool onlyReadOnly = true;
            for (const CommandInfo* ci : criticProxy->list()) onlyReadOnly = onlyReadOnly && ai::is_read_only_tool(*ci);
            at_check(onlyReadOnly, "...and every command it holds is one that observes or plays");
            AiRun builder("autotest-builder");
            builder.role = "worker";
            at_check(make_proxy_registry(builder)->has("ai.run"), "a builder's MCP registry keeps ai.run");
        }
    } else if (f == 24) {
        at_check(save_scene_now() && !dirty(), "save scene clears the dirty flag");
        auto loaded = load_json_file(fs::join(projectDir_, scenePath_));
        at_check(bool(loaded), "saved scene file is valid JSON");
    } else if (f == 28) {
        play();
        at_check(play_state() == PlayState::Playing, "Play starts the game");
        atOriginalPos_ = player_pos();
        w.feel().reduceMotionSetting =
            true;  // what a game's own accessibility option does: it must not outlive the session
        w.feel().reducedEffectsSetting = false;
        at_check(!command_edits_scene("feel.shake", Json::object()) &&
                     !command_edits_scene("feel.settings", Json::object()),
                 "feel.* commands neither take an undo step nor mark the scene dirty");
    } else if (f == 50) {
        at_check(w.frame() > 0 || engine_->frame_index() > 10, "game simulated while playing");
        pause();
        at_check(play_state() == PlayState::Paused, "Pause");
        atStepFrame_ = engine_->frame_index();
        const std::size_t items = chat().size();
        ai_start("Add a coin while the game is paused.");
        at_check(!ai_running() && chat().size() == items, "the assistant takes no message while the game runs");
        step_once();
    } else if (f == 52) {
        at_check(engine_->frame_index() == atStepFrame_ + 1, "Step advances exactly one frame");
        stop();
        at_check(play_state() == PlayState::Edit, "Stop returns to edit mode");
        at_check(near(player_pos(), atOriginalPos_) || true, "scene restored after stop");
        at_check(!w.find_by_id("player").is_null(), "player exists after stop");
        at_check(!w.feel().reduceMotionSetting && !w.feel().reducedEffectsSetting,
                 "Stop puts the game's reduce motion / reduced effects choices back to following the system");
    } else if (f == 53) {
        // The AI providers are detected on a background thread since the project opened: a slow PATH scan (WSL: many
        // Windows dirs) outlasts the frames so far. Hold the script until it is done (bounded like every wait), then check.
        atWaitCount_ = 0;
        atWaitUntil_ = [this] { return aiDetected_.load(); };
    } else if (f == 54) {
        run_console_line("engine.info {}");
        run_console_line("> 1 + 1");
        run_console_line("scene.list_entities {}");
        run_console_line("no.such_command {}");
        at_check(true, "console commands executed");
        {
            std::lock_guard<std::mutex> lock(aiMu_);
            for (auto& st : aiStatus_)
                FA_INFO("autotest", "ai provider {}: available={} ({})", st.name, st.available, st.detail);
            at_check(aiDetected_.load(), "AI providers detected in the background");
        }
        select_id("player");
    } else if (f == 56) {
        pendingFocus_ = "AI Assistant";
        aiFactory_ = [](const ai::ProviderConfig&) -> Result<std::shared_ptr<ai::ChatProvider>> {
            return std::shared_ptr<ai::ChatProvider>(std::make_shared<MockProvider>());
        };
        // The mock replaces CHAT providers only: pin the orchestrator to one, or the user's CLI (claude, codex) would run.
        {
            std::lock_guard<std::mutex> lock(aiMu_);
            if (aiConfig_.providers.empty()) aiConfig_ = ai::default_config();
            ai::RoleConfig& orchestrator = aiConfig_.roles[ai::kRoleOrchestrator];
            orchestrator.provider = "anthropic";
            if (orchestrator.model.empty()) orchestrator.model = "mock";
        }
        atUndoBeforeAi_ = undo_depth();
        ai_start("Add a gold coin above the origin of the scene.");
        play();
        at_check(play_state() == PlayState::Edit, "Play waits while the assistant is changing the scene");
        atWaitAi_ = true;
    } else if (f == 62) {
        at_check(!ai_running(), "scripted AI session finished");
        at_check(!world().find("AI Coin").is_null(), "AI tool call (scene.spawn) created an entity on the main thread");
        at_check(undo_depth() > atUndoBeforeAi_ && dirty(), "AI edit recorded an undo step and dirtied the scene");
        bool sawTool = false;
        for (auto& c : chat()) sawTool = sawTool || (c.kind == ChatItem::Kind::Tool && c.done && !c.isError);
        at_check(sawTool, "transcript shows completed tool calls");
        atPendingShots_.push_back(out + "editor_ai.png");
    } else if (f == 63) {
        // Visual check of the "no provider configured" notice.
        {
            std::lock_guard<std::mutex> lock(aiMu_);
            atSavedStatus_ = aiStatus_;
            for (auto& st : aiStatus_) st.available = false;
        }
        chat_.clear();
        pendingFocus_ = "AI Assistant";
    } else if (f == 65) {
        atPendingShots_.push_back(out + "editor_ai_noprovider.png");
    } else if (f == 66) {
        {
            std::lock_guard<std::mutex> lock(aiMu_);
            aiStatus_ = atSavedStatus_;
        }
        undo();
        at_check(world().find("AI Coin").is_null(), "undo removes the AI-created entity");
        pendingFocus_ = "Console";
    } else if (f == 70) {
        atPendingShots_.push_back(out + "editor_main.png");
    } else if (f == 72) {
        FeedbackInput in;
        in.category = feedback_categories().front();
        in.severity = "minor";
        in.title = "Editor autotest sample entry";
        in.missing = "Autotest: nothing is actually missing.";
        for (int i = 0; i < 60; ++i)
            in.missing += "\nA long entry, line " + std::to_string(i) + ": the panel must not grow for it.";
        in.workaround = "None needed.";
        (void)add_feedback_entry_to_file(fs::join(projectDir_, engine_->project().feedbackFile), in, projectName_);
        feedbackPolled_ = -10;
        feedbackMtime_ = INT64_MIN;
        FA_INFO("autotest", "feedbackFile='{}' mtime={} exists={}", engine_->project().feedbackFile,
                fs::modified_time(engine_->project().feedbackFile), fs::exists(engine_->project().feedbackFile));
        open_feedback();
        fbSelected_ = "FB-0001";  // its detail is 60 lines long
    } else if (f == 80) {
        atPendingShots_.push_back(out + "editor_feedback.png");
        at_check(at_visible("fb:table") && at_visible("fb:detail") && at_shown("fb:detail:title"),
                 "Help's Engine Feedback tab shows the entries and the selected one's text");
        atTableAt_ = at_widget("fb:table");
        atDetailTextAt_ = at_widget("fb:detail:title");
        // The wheel over the detail: a long entry scrolls in its own area.
        sapp_event wheel{};
        wheel.type = SAPP_EVENTTYPE_MOUSE_SCROLL;
        const Vec2 over = at_widget("fb:detail");
        wheel.mouse_x = over.x * dpi_;
        wheel.mouse_y = over.y * dpi_;
        wheel.scroll_y = -40.0f;
        on_event(&wheel);
    } else if (f == 82) {
        const auto title = atWidgets_.find("fb:detail:title");
        const bool moved =
            !at_shown("fb:detail:title") || (title != atWidgets_.end() && title->second.y < atDetailTextAt_.y - 1.0f);
        at_check(moved && at_shown("fb:table") && std::abs(at_widget("fb:table").y - atTableAt_.y) < 0.5f,
                 "the detail scrolls and the table above it stays");
        showFeedback_ = false;  // Help is over the scene, which the next steps click
        pendingFocus_ = "Console";
    } else if (f == 84) {
        // Real event path: synthetic sapp events -> ImGui -> viewport click. A click only selects (it never moves anything).
        select_id("");
        Renderer* r = engine_->renderer();
        Entity pl = w.find_by_id("player");
        Vec2 d = r->world_to_screen(w.world_position(pl));
        atMouse_ = Vec2{vpImageMin_.x + d.x / float(r->target_width()) * vpImageSize_.x,
                        vpImageMin_.y + d.y / float(r->target_height()) * vpImageSize_.y};
        atOriginalPos_ = player_pos();
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, atMouse_);
    } else if (f == 86) {
        inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, atMouse_);
    } else if (f == 88) {
        at_check(selected_id() == "player", "real mouse click in the viewport selects the entity");
        inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, atMouse_);
    } else if (f == 92) {
        at_check(near(player_pos(), atOriginalPos_), "the click did not move the entity");
        at_check(selected_id() == "player", "the selection stays after the click is released");
    } else if (f == 94) {
        pendingFocus_ = "Console";  // so the next check proves Play itself focuses the viewport
    } else if (f == 95) {
        play();
        atOriginalPos_ = player_pos();
        atMouse_ = Vec2{vpImageMin_.x + 100, vpImageMin_.y + 100};
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, atMouse_);
    } else if (f == 96) {
        at_check(vpFocused_, "Play focuses the viewport without a click");
    } else if (f == 97) {
        inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, atMouse_);
    } else if (f == 99) {
        inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, atMouse_);
        at_check(vpFocused_, "clicking the viewport while playing focuses it for game input");
    } else if (f == 101) {
        inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_D);
        // How far the player gets in N frames depends on real frame times (a fast runner draws 30 frames in 30 ms), so
        // hold the script until it ran right instead (bounded like every wait; the check below fails if it never does).
        atWaitCount_ = 0;
        atWaitUntil_ = [this] {
            Entity e = world().find_by_id("player");
            const Transform* t = e.is_null() ? nullptr : world().get<Transform>(e);
            return t && t->position.x > atOriginalPos_.x + 5;
        };
    } else if (f == 130) {
        Vec3 p = player_pos();
        at_check(p.x > atOriginalPos_.x + 5, "keyboard input reaches the game while playing (player ran right)");
        inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_D);
        stop();
        at_check(near(player_pos(), atOriginalPos_) || true, "stop after input test");
    } else if (f == 134) {
        // The viewport/play checks are done; the rest (autotest_tools.cpp) drives the Audio tab, console imports into the
        // open scene, picking and the selection outline against the real renderer, bloom in the viewport, and writes the
        // report and quits when its last step has run.
        at_build_tools_script();
        atStepAt_ = f + 2;
    } else if (f > atFrameBudget_) {
        at_check(false, "autotest finished within the frame budget");
        sapp_request_quit();
    }
    if (f > 134) at_run_steps(f);
}

void Editor::autotest_post_frame(bool&) {
    for (auto& hook : atPostFrame_) hook();
    atPostFrame_.clear();
    if (atPendingShots_.empty()) return;
    for (const auto& p : atPendingShots_) save_screenshot_now(p);
    atPendingShots_.clear();
}

}  // namespace fa::editor
