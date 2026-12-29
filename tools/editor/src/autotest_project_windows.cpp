// Autotest section PW: a window the project makes (tools/windows/<id>.js) is opened from the list of panels, seen and
// pressed through editor.ui.*, and pressed by hand; what its press writes is one Undo step and is held to who pressed.
#include <atomic>
#include <filesystem>
#include <memory>
#include <string>
#include <system_error>
#include <thread>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/core/capability.h"
#include "fa/platform/app.h"
#include "fa/tooling/project_trust.h"
#include "project_windows.h"
#include "shell.h"
#include "sokol_app.h"

namespace fa::editor {

namespace {

constexpr const char* kSource = R"JS(export default {
  title: "PW coins",
  minSize: [240, 160],
  capabilities: ["read", "state", "writeProject", "writeAnywhere"],
  state: { said: "nothing yet" },
  view(ctx) {
    return { kind: "column", id: "root", props: { gap: 8 }, children: [
      { kind: "textField", id: "name", name: "Name", props: { value: "coin" } },
      { kind: "button", id: "add", name: "Add a coin" },
      { kind: "button", id: "out", name: "Write outside" },
      { kind: "text", id: "said", props: { text: ctx.state.said } },
    ] };
  },
  on: {
    add(event, ctx) {
      const made = ctx.call("scene.spawn", { entity: { name: ctx.values.name || "coin" } });
      ctx.state.said = "Added " + made.id;
    },
    out(event, ctx) {
      try {
        ctx.call("docs.write_reference", { out: "../pw-outside" });
        ctx.state.said = "Wrote outside";
      } catch (e) {
        ctx.state.said = "Refused outside";
      }
    },
  },
};
)JS";

constexpr const char* kPanel = "window.pw_coins";

}  // namespace

void Editor::at_section_PW(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    namespace stdfs = std::filesystem;
    struct Agent {
        CommandResult answer;
        std::string add, out, said;
        std::size_t undo = 0, entities = 0;
    };
    auto agent = std::make_shared<Agent>();
    auto wait_until = [this, &step](std::function<bool()> cond) {
        step(1, [this, cond] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
        });
    };
    // One command from another thread, as an agent's: with the capabilities an MCP client has.
    auto call = [this, &step, agent, wait_until](const std::string& name, std::function<Json()> args) {
        step(1, [this, name, args, agent] {
            atMarshalDone_ = false;
            atMarshalRun_ = std::make_unique<AiRun>(std::string("autotest"));
            auto proxy = make_proxy_registry(*atMarshalRun_);
            atThread_ = std::thread([this, proxy, name, sent = args(), agent] {
                const CommandCapabilityScope held(capability_sets::mcp());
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
    // The text the window says, read from the screen.
    auto says = [this](const std::string& what) {
        const toolui::Node* node =
            shell_ ? shell_->ui().find(std::string("editor/dock/panel/") + kPanel + "/area/win/root/said") : nullptr;
        return node && node->name.find(what) != std::string::npos;
    };
    const auto file = [this] { return fs::path_from_utf8(projectDir_) / "tools" / "windows" / "pw_coins.js"; };
    const auto button = [](const char* id) {
        return std::string("editor/dock/panel/") + kPanel + "/area/win/root/" + id;
    };

    step(2, [this, file] {
        showSettings_ = false;
        at_check(fs::write_text(fs::path_to_utf8(file()), kSource).ok(), "the project has a window file");
        at_check(grant_project_trust(fs::path_from_utf8(projectDir_), TrustMode::Folder).ok(), "...and is trusted");
        trustVerifiedDir_ = projectDir_;
        project_files_changed();
        if (projectWindows_) projectWindows_->look_again();
    });
    wait_until([this] { return shell_ && shell_->panels().find(kPanel); });
    call("editor.ui.press", fixed({{"id", "toolbar:panels"}}));
    answered("the list of panels opens");
    step(2, [agent] { agent->answer = {}; });
    call("editor.ui.list", fixed(Json::object()));
    step(1, [agent] {
        if (agent->answer.ok)
            for (const Json& item : agent->answer.result.value("items", Json::array()))
                if (item.value("focused", false)) agent->said = item.value("id", "");
    });
    call("editor.ui.type", [agent] { return Json{{"id", agent->said}, {"text", "PW coins\n"}}; });
    answered("a project's window is opened from the list by its title");
    wait_until([says] { return says("nothing yet"); });
    call("editor.ui.list", fixed({{"panel", kPanel}}));
    step(1, [this, agent, button] {
        const Json items = agent->answer.ok ? agent->answer.result.value("items", Json::array()) : Json::array();
        int found = 0;
        for (const Json& item : items) {
            const std::string id = item.value("id", "");
            if ((id == button("add") || id == button("name")) && !item.value("needsPerson", false)) ++found;
        }
        at_check(found == 2, "editor.ui.list shows the window's field and button, an agent's to use: " + items.dump());
    });
    call("editor.ui.type", fixed({{"id", button("name")}, {"text", "doubloon"}, {"clear", true}}));
    answered("editor.ui.type fills the window's field");
    step(4, [this, agent] {
        agent->undo = undo_.size();
        agent->entities = engine_->world().entity_count();
    });
    call("editor.ui.press", fixed({{"id", button("add")}}));
    answered("editor.ui.press presses the window's button");
    wait_until([says] { return says("Added "); });
    step(4, [this, agent] {
        at_check(engine_->world().entity_count() == agent->entities + 1 && undo_.size() == agent->undo + 1,
                 "the press added one entity as one Undo step");
        undo();
    });
    step(2, [this, agent] {
        at_check(engine_->world().entity_count() == agent->entities, "Undo takes it back");
    });
    call("editor.ui.press", fixed({{"id", button("out")}}));
    answered("editor.ui.press presses the other button");
    wait_until([says] { return says("outside"); });
    step(2, [this, says] {
        at_check(says("Refused outside"), "what an agent presses may do no more than the agent");
    });
    call("editor.ui.screenshot", fixed({{"panel", kPanel}}));
    step(1, [this, agent] {
        at_check(agent->answer.ok && agent->answer.result.contains("$image") &&
                     agent->answer.result.value("width", 0) > 100,
                 "editor.ui.screenshot returns the window's picture");
    });

    // By hand: the pointer and the keyboard.
    step(2, [this, agent] { agent->entities = engine_->world().entity_count(); });
    for (const int type : {SAPP_EVENTTYPE_MOUSE_MOVE, SAPP_EVENTTYPE_MOUSE_DOWN, SAPP_EVENTTYPE_MOUSE_UP})
        step(4, [this, button, type] {
            const toolui::Node* node = shell_->ui().find(button("add"));
            at_check(node != nullptr, "the window's button is on screen");
            if (node)
                inject_mouse(type, Vec2{(node->rect.x + node->rect.w * 0.5f) / dpi_,
                                        (node->rect.y + node->rect.h * 0.5f) / dpi_});
        });
    wait_until([this, agent] { return engine_->world().entity_count() == agent->entities + 1; });
    step(2, [this, agent] {
        at_check(engine_->world().entity_count() == agent->entities + 1, "a click of the person presses it too");
        undo();
    });
    snap("project_window.png");

    // The file goes away, and the panel says so; then everything is put back.
    step(2, [this, file] {
        std::error_code ec;
        stdfs::remove(file(), ec);
        project_files_changed();
        projectWindows_->look_again();
    });
    wait_until([this] {
        return shell_->ui().find(std::string("editor/dock/panel/") + kPanel + "/area/win/missing") != nullptr;
    });
    step(2, [this] {
        at_check(shell_->ui().find(std::string("editor/dock/panel/") + kPanel + "/area/win/missing") != nullptr,
                 "a window whose file goes away says so in its place");
        (void)shell_->layout().close(shell_->panels(), kPanel);
        std::error_code ec;
        stdfs::remove(fs::path_from_utf8(projectDir_) / "tools" / "windows", ec);  // only when empty
        stdfs::remove(fs::path_from_utf8(projectDir_) / "tools", ec);
        project_files_changed();
    });
}

}  // namespace fa::editor
