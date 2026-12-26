// Autotest section AU: an agent uses the editor through editor.ui.* alone, on a thread of its own, as an AI chat's
// commands run: it opens a panel, fills a field and reads it back (agent_ui.cpp, agent_ui_host.cpp).
#include <atomic>
#include <chrono>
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
    };
    auto agent = std::make_shared<Agent>();
    auto wait_until = [this, &step](std::function<bool()> cond) {
        step(1, [this, cond] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
        });
    };
    // One command, called from another thread; the script goes on when it has answered.
    auto call = [this, &step, wait_until, agent](const std::string& name, std::function<Json()> args) {
        step(1, [this, name, args, agent] {
            atMarshalDone_ = false;
            atMarshalRun_ = std::make_unique<AiRun>("autotest");
            auto proxy = make_proxy_registry(*atMarshalRun_);
            atThread_ = std::thread([this, proxy, name, sent = args(), agent] {
                agent->answer = proxy->call(name, sent);
                atMarshalDone_ = true;
                app_wake("autotest");
            });
        });
        wait_until([this] { return atMarshalDone_.load(); });
        step(1, [this] {
            if (atThread_.joinable()) atThread_.join();
            atMarshalRun_.reset();
        });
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
    // An agent that waits costs no frame. A still window still looks at its files now and then: that is measured first,
    // with nothing asking, and a wait of the same length may not draw more.
    struct Still {
        std::uint64_t frames = 0;
        std::uint64_t alone = 0;  // frames of 3 s with no agent
        std::atomic<bool> passed{false};
        std::thread timer;
        ~Still() {
            if (timer.joinable()) timer.join();
        }
    };
    auto still = std::make_shared<Still>();
    call("editor.ui.wait", fixed({{"id", "nothing-by-this-name"}, {"timeoutMs", 6000}}));  // what was moving settles
    step(1, [this, still] {
        atOnDemand_ = true;
        still->frames = atFramesDrawn_;
        still->timer = std::thread([s = still.get()] {  // `still` joins it before it goes
            std::this_thread::sleep_for(std::chrono::seconds(3));
            s->passed = true;
            app_wake("autotest");
        });
    });
    wait_until([still] { return still->passed.load(); });
    step(1, [this, still] {
        still->alone = atFramesDrawn_ - still->frames;
        still->frames = atFramesDrawn_;
    });
    call("editor.ui.wait", fixed({{"id", "nothing-by-this-name"}, {"timeoutMs", 3000}}));
    step(1, [this, agent, still] {
        atOnDemand_ = false;
        at_check(!agent->answer.ok && agent->answer.error.value("code", "") == "timeout",
                 "a wait for what never comes ends at its limit");
        if (!app_draws_on_demand()) return;
        const std::uint64_t drawn = atFramesDrawn_ - still->frames;
        FA_INFO("autotest", "a still window, 3 s: {} frames alone, {} with an agent waiting", still->alone, drawn);
        // The call itself takes steps of this script (it starts, it ends, this check) and the deadline one wake; a window
        // that drew while waiting would draw 180 frames.
        at_check(drawn <= still->alone + 8, "an agent that waits draws nothing of its own (" + std::to_string(drawn) +
                                                " frames against " + std::to_string(still->alone) + " without it)");
    });
}

}  // namespace fa::editor
