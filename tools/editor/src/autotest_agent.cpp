// Autotest section AU: an agent uses the editor through editor.ui.* alone, on a thread of its own, as an AI chat's
// commands run: it opens a panel, fills a field and reads it back (agent_ui.cpp, agent_ui_host.cpp).
#include <algorithm>
#include <atomic>
#include <chrono>
#include <cmath>
#include <ctime>
#include <filesystem>
#include <memory>
#include <string>
#include <thread>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/platform/app.h"
#include "sokol_app.h"

namespace fa::editor {

void Editor::at_section_AU(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    struct Agent {
        CommandResult answer;
        std::string search;  // the id of the Panels list's field
        std::string chat;    // the chat whose run calls; "" for none
    };
    auto agent = std::make_shared<Agent>();
    auto wait_until = [this, &step](std::function<bool()> cond) {
        step(1, [this, cond] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
        });
    };
    // One command, called from another thread: start() sends it, finish() holds the script until it has answered.
    auto start = [this, &step, agent](const std::string& name, std::function<Json()> args) {
        step(1, [this, name, args, agent] {
            atMarshalDone_ = false;
            atMarshalRun_ = std::make_unique<AiRun>(agent->chat.empty() ? std::string("autotest") : agent->chat);
            auto proxy = make_proxy_registry(*atMarshalRun_);
            atThread_ = std::thread([this, proxy, name, sent = args(), agent] {
                agent->answer = proxy->call(name, sent);
                atMarshalDone_ = true;
                app_wake("autotest");
            });
        });
    };
    auto finish = [this, &step, wait_until] {
        wait_until([this] { return atMarshalDone_.load(); });
        step(1, [this] {
            if (atThread_.joinable()) atThread_.join();
            atMarshalRun_.reset();
        });
    };
    auto call = [start, finish](const std::string& name, std::function<Json()> args) {
        start(name, std::move(args));
        finish();
    };
    auto answered = [this, &step, agent](const std::string& what) {
        step(1, [this, agent, what] {
            at_check(agent->answer.ok, what + (agent->answer.ok ? "" : ": " + agent->answer.error.dump()));
        });
    };
    auto fixed = [](Json args) { return [args = std::move(args)] { return args; }; };

    step(2, [this] { showHierarchy_ = false; });
    call("editor.ui.press", fixed({{"id", "toolbar:panels"}}));
    answered("editor.ui.press opens the list of panels");
    call("editor.ui.list", fixed(Json::object()));
    step(1, [this, agent] {
        if (agent->answer.ok)
            for (const Json& item : agent->answer.result.value("items", Json::array()))
                if (item.value("focused", false)) agent->search = item.value("id", "");
        at_check(!agent->search.empty(), "editor.ui.list shows the field of the list, with the keyboard");
    });
    call("editor.ui.type", [agent] { return Json{{"id", agent->search}, {"text", "Hierarchy\n"}}; });
    answered("editor.ui.type opens a panel by its name");
    call("editor.ui.wait", fixed({{"id", "tree:filter"}}));
    answered("editor.ui.wait sees the panel's field arrive");
    call("editor.ui.type", fixed({{"id", "tree:filter"}, {"text", "walnut 7"}}));
    answered("editor.ui.type fills a panel's field");
    call("editor.ui.list", fixed({{"id", "tree:filter"}}));
    step(1, [this, agent] {
        const Json items = agent->answer.ok ? agent->answer.result.value("items", Json::array()) : Json::array();
        at_check(items.size() == 1 && items[0].value("value", "") == "walnut 7",
                 "...and editor.ui.list reads it back: " + items.dump());
    });
    call("editor.ui.screenshot", fixed({{"panel", "hierarchy"}}));
    step(1, [this, agent] {
        at_check(agent->answer.ok && agent->answer.result.contains("$image") &&
                     agent->answer.result.value("width", 0) > 100,
                 "editor.ui.screenshot returns the panel's picture");
    });
    call("editor.ui.press", fixed({{"id", "tree:filtre"}}));
    step(1, [this, agent] {
        at_check(!agent->answer.ok && agent->answer.error.value("hint", "").find("tree:filter") != std::string::npos,
                 "a name that is not there is answered with the one meant");
    });

    call("editor.ui.type", fixed({{"id", "tree:filter"}, {"text", ""}, {"clear", true}}));  // the tree is left whole
    answered("...and empties it again");
    step(4, [this] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_ESCAPE); });  // out of the field: no caret blinks
    step(4, [this] { inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_ESCAPE); });
    // What a press writes belongs to the run that pressed, also while another chat's run overlaps it: the chat that
    // clicked gets the new entity and the saved scene in its Revert list, the other one nothing. Stand-in runs.
    struct Two {
        std::string a, b, sceneRel, before, project;
    };
    auto two = std::make_shared<Two>();
    auto scene_file = [this, two] { return fs::path_from_utf8(projectDir_ + "/" + two->sceneRel); };
    step(2, [this, two, agent, scene_file] {
        aiLocks_.clear();
        two->sceneRel = project_relative(scenePath_, projectDir_);
        const auto before = fs::read_text(fs::path_to_utf8(scene_file()));
        two->before = before.ok() ? before.value() : std::string();
        const auto project = fs::read_text(projectDir_ + "/factoria.json");
        two->project = project.ok() ? project.value() : std::string();
        for (std::string* id : {&two->a, &two->b}) {
            *id = chat_.add(static_cast<i64>(std::time(nullptr))).id;
            auto run = std::make_unique<AiRun>(*id);
            run->running = true;
            const long long nowMs = std::chrono::duration_cast<std::chrono::milliseconds>(
                                        std::chrono::steady_clock::now().time_since_epoch())
                                        .count();
            run->lastActivityMs = nowMs;
            run->startMs = nowMs;
            aiTouch_.begin(*id);
            ai_run_checkpoint_begin(*run, "press " + *id);
            at_check(!run->checkpointId.empty(), "a stand-in run has its checkpoint");
            aiRuns_.push_back(std::move(run));
        }
        agent->chat = two->a;
    });
    call("editor.ui.press", fixed({{"id", "tree:add"}}));
    answered("editor.ui.press adds an entity, as chat A");
    // Only now: at 1024x642 the scene's room is under 420x300, so Settings opens maximized and would cover the Hierarchy.
    step(2, [this] { open_settings("graphics"); });
    wait_until([this] { return at_visible("gfx:dynEnabled"); });
    call("editor.ui.press", fixed({{"id", "gfx:dynEnabled"}}));
    answered("editor.ui.press changes a graphics setting, as chat A");
    call("editor.ui.press", fixed({{"id", "gfx:save"}}));
    answered("editor.ui.press saves it, which the panel writes itself, as chat A");
    step(4, [this, two, agent] {
        agent->chat.clear();
        const AiRun* a = ai_run_of(two->a);
        const AiRun* b = ai_run_of(two->b);
        at_check(a && a->sceneEdited && b && !b->sceneEdited, "the edit of the scene is chat A's alone");
        at_check(aiTouch_.touched(two->a).contains(two->sceneRel) && aiTouch_.touched(two->b).empty(),
                 "...and so is the scene's file");
        at_check(aiTouch_.touched(two->a).contains("factoria.json"), "...and the file the panel wrote");
        at_check(aiLocks_.holder(lock_folder_of(two->sceneRel)) == two->a, "...whose folder A's run holds now");
    });
    step(2, [this, two, scene_file] {
        auto finish_run = [this](const std::string& id) {
            if (AiRun* run = ai_run_of(id))
                if (AiChat* chat = chat_.find(id)) ai_run_checkpoint_finish(*run, *chat);
        };
        auto reverts_scene = [this, two](const std::string& id) {
            const AiChat* chat = chat_.find(id);
            if (!chat) return false;
            for (const ChatItem& item : chat->items)
                if (item.kind == ChatItem::Kind::Run &&
                    (item.sceneChanged ||
                     std::find(item.modified.begin(), item.modified.end(), two->sceneRel) != item.modified.end()))
                    return true;
            return false;
        };
        finish_run(two->b);  // the one that did nothing ends first, while A's still runs
        finish_run(two->a);
        at_check(!reverts_scene(two->b), "Revert of chat B leaves what chat A pressed");
        at_check(reverts_scene(two->a), "Revert of chat A takes it back");
        std::erase_if(aiRuns_, [&](const auto& r) { return r->chatId == two->a || r->chatId == two->b; });
        chat_.erase(two->a);
        chat_.erase(two->b);
        aiLocks_.clear();
        at_check(fs::write_text(fs::path_to_utf8(scene_file()), two->before).ok() &&
                     fs::write_text(projectDir_ + "/factoria.json", two->project).ok(),
                 "the scene file and factoria.json are put back");
        showSettings_ = false;
        graphics_settings_reload();
        reload_scene_from_disk();
    });
    // A number is set, not typed: the field keeps its limits and its undo step as when a person gives it one.
    step(4, [this] {
        const CommandResult r = engine_->commands().call(
            "scene.spawn",
            Json::object({{"name", "AU day"}, {"components", Json::object({{"TimeOfDay", Json::object()}})}}));
        at_check(r.ok, "an entity with a TimeOfDay for Scene Settings" + (r.ok ? "" : ": " + r.error.dump()));
        open_level_section("sceneSettings");
    });
    call("editor.ui.set", fixed({{"id", "tod:speed"}, {"value", 3.5}}));
    answered("editor.ui.set gives a number field its value");
    step(2, [this] {
        at_check(std::abs(todUi_.speed - 3.5f) < 0.001f,
                 "...the one that was asked for: " + std::to_string(todUi_.speed));
        levelAt_.reset();
    });

    // An agent that waits costs no frame. The run keeps the file watcher off so that its steps do not depend on a
    // thread; a window a person opens has it on (looking at the files then takes no frame), so the project is opened
    // again with it: measured with nothing asking, then while an agent waits.
    auto still = std::make_shared<AtStill>();
    step(2, [this] {
        reload_scene_from_disk();  // what the section edited is dropped: unsaved work would be asked about first
        atWatch_ = true;
        open_project(projectDir_);
    });
    step(4, [this, still] {
        at_check(engine_ && engine_->file_watcher()[0] != '\0', "the project is open again and watches its files");
        atOnDemand_ = true;
        at_hold(still, 6.0);  // the notices of the steps above leave
    });
    // Counted by the editor itself (editor.frames): as the 2 s start, once what woke the loop has drawn its frames,
    // and as they end. The one frame in between that is not counted is the one the measure wakes to run in.
    auto before = std::make_shared<Json>();
    auto counted = [this] {
        const CommandResult r = engine_->commands().call("editor.frames", Json::object());
        return r.ok ? r.result : Json::object();
    };
    auto hold = [this, still, before, counted] {
        at_hold(still, 2.0);
        *before = counted();
        atWaitUntil_ = [this, still, before, counted, held = std::move(atWaitUntil_)] {
            const bool done = held();
            if (still->frames == atFramesDrawn_) *before = counted();  // at_hold moved its start to this frame
            return done;
        };
    };
    step(1, hold);
    auto idle = [this, before, counted](const std::string& who) {
        if (!app_draws_on_demand()) return;
        const Json after = counted();
        const std::int64_t drawn =
            after.value("frames", std::int64_t(0)) - before->value("frames", std::int64_t(0)) - 1;
        const std::string causes =
            before->value("causes", Json::object()).dump() + " -> " + after.value("causes", Json::object()).dump();
        FA_INFO("autotest", "a still window, 2 s, {}: {} frames", who, drawn);
        at_check(drawn == 0 && after.value("last", std::string()) == "wake:autotest",
                 "a still window draws nothing, " + who + " (" + std::to_string(drawn) + " frames in 2 s: " + causes +
                     ")");
    };
    step(1, [idle] { idle("nobody asking"); });
    start("editor.ui.wait", fixed({{"id", "nothing-by-this-name"}, {"timeoutMs", 8000}}));
    step(1, [this, still] { at_hold(still, 1.0); });  // the call itself arrives
    step(1, hold);
    step(1, [idle] { idle("an agent waiting"); });
    finish();
    step(1, [this, agent] {
        atOnDemand_ = false;
        atWatch_ = false;
        at_check(!agent->answer.ok && agent->answer.error.value("code", "") == "timeout",
                 "a wait for what never comes ends at its limit");
        open_project(projectDir_);
    });
}

}  // namespace fa::editor
