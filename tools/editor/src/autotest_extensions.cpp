// Autotest section EX: a control the project puts in the Inspector (tools/inspector/<name>.js) and an action of its own
// (tools/actions/<name>.js) are driven by their names, by an agent through editor.ui.* and by hand, and what each
// writes is one Undo step.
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
#include "quick_field.h"
#include "shell.h"
#include "sokol_app.h"

namespace fa::editor {

namespace {

constexpr const char* kControl = R"JS(export default {
  for: "MeshRenderer",
  fields: ["roughness"],
  view(ctx) {
    return { kind: "column", id: "root", props: { gap: 6 }, children: [
      { kind: "text", id: "said", props: { text: "EX roughness " + ctx.values.roughness } },
      { kind: "button", id: "smooth", name: "Smooth" },
    ] };
  },
  on: {
    smooth(event, ctx) { ctx.set("roughness", 0.25); },
  },
};
)JS";

constexpr const char* kAction = R"JS(export default {
  title: "EX polish",
  where: ["search", "hierarchy"],
  when: { all: ["MeshRenderer"] },
  run(ctx) {
    ctx.call("scene.set_components", { component: "MeshRenderer",
      entities: ctx.selection.ids.map((id) => ({ id, fields: { metallic: 0.75 } })) });
  },
};
)JS";

constexpr const char* kInControl = "/ctl-ex_dial-MeshRenderer/tree/root/";

}  // namespace

void Editor::at_section_EX(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    namespace stdfs = std::filesystem;
    struct Agent {
        CommandResult answer;
        std::string box;
        std::size_t undo = 0;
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
    // The node of the screen whose id ends so; nothing when none does.
    auto found = [this](const std::string& end) -> std::string {
        if (shell_)
            for (const toolui::Node& node : shell_->ui().nodes())
                if (std::string_view(node.id).ends_with(end)) return std::string(node.id);
        return {};
    };
    auto says = [this, found](const std::string& what) {
        const std::string id = found(std::string(kInControl) + "said");
        const toolui::Node* node = id.empty() ? nullptr : shell_->ui().find(id);
        return node && node->name.find(what) != std::string::npos;
    };
    const auto mesh = [this, agent] {
        const Entity e = engine_ ? world().find_by_id(agent->box) : kNullEntity;
        const MeshRenderer* m = e == kNullEntity ? nullptr : world().get<MeshRenderer>(e);
        return m ? *m : MeshRenderer{};
    };
    const auto folder = [this](const char* kind) { return fs::path_from_utf8(projectDir_) / "tools" / kind; };

    step(2, [this, folder, agent] {
        showSettings_ = false;
        at_check(fs::write_text(fs::path_to_utf8(folder("inspector") / "ex_dial.js"), kControl).ok(),
                 "the project has a control file");
        at_check(fs::write_text(fs::path_to_utf8(folder("actions") / "ex_polish.js"), kAction).ok(),
                 "...and an action file");
        at_check(grant_project_trust(fs::path_from_utf8(projectDir_), TrustMode::Folder).ok(), "...and is trusted");
        trustVerifiedDir_ = projectDir_;
        project_files_changed();
        if (projectWindows_) projectWindows_->look_again();
        const CommandResult made = engine_->commands().call(
            "scene.spawn",
            Json{{"entity",
                  {{"name", "EX box"},
                   {"components", {{"Transform", Json::object()}, {"MeshRenderer", {{"roughness", 0.5}}}}}}}});
        at_check(made.ok, "a box with a MeshRenderer is made");
        agent->box = made.ok ? made.result.value("id", "") : "";
        if (!agent->box.empty()) select_ids({agent->box}, agent->box);
    });
    wait_until([says] { return says("EX roughness 0.5"); });
    step(2, [this, says] { at_check(says("EX roughness 0.5"), "the project's control stands in the Inspector"); });

    // An agent: the control is listed under the Inspector and pressed by its id.
    call("editor.ui.list", fixed({{"panel", "inspector"}, {"limit", 500}}));
    step(1, [this, agent, found] {
        const std::string smooth = found(std::string(kInControl) + "smooth");
        bool listed = false;
        if (agent->answer.ok)
            for (const Json& item : agent->answer.result.value("items", Json::array()))
                if (item.value("id", "") == smooth) listed = !item.contains("needsPerson");
        at_check(listed, "editor.ui.list shows the control's button, an agent's to use");
        agent->undo = undo_.size();
    });
    call("editor.ui.press", [found] { return Json{{"id", found(std::string(kInControl) + "smooth")}}; });
    answered("editor.ui.press presses the control's button");
    wait_until([mesh] { return mesh().roughness == 0.25f; });
    step(4, [this, agent, mesh] {
        at_check(mesh().roughness == 0.25f && undo_.size() == agent->undo + 1, "the press is one Undo step");
    });
    call("editor.ui.screenshot", fixed({{"panel", "inspector"}}));
    answered("editor.ui.screenshot returns the Inspector with the control");
    snap("project_control.png");
    step(2, [this] { undo(); });
    step(2, [this, mesh] { at_check(mesh().roughness == 0.5f, "Undo takes it back"); });

    // The action, by its name in the menu of the entity's row, by an agent.
    step(2, [this, agent] { agent->undo = undo_.size(); });
    call("editor.ui.press", [agent] { return Json{{"id", "tree:" + agent->box}, {"button", "menu"}}; });
    answered("editor.ui.press opens the menu of the box's row");
    call("editor.ui.press", fixed({{"id", "action:ex_polish"}}));
    answered("editor.ui.press runs the project's action by its name");
    wait_until([mesh] { return mesh().metallic == 0.75f; });
    step(4, [this, agent, mesh] {
        at_check(mesh().metallic == 0.75f && undo_.size() == agent->undo + 1, "the run is one Undo step");
        undo();
    });
    step(2, [this, mesh] { at_check(mesh().metallic != 0.75f, "Undo takes it back"); });

    // By hand, found by its words in the field at the bottom.
    step(4, [this] {
        atMods_ = menu::kApple ? SAPP_MODIFIER_SUPER : SAPP_MODIFIER_CTRL;
        inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_K);
        inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_K);
        atMods_ = 0;
        inject_key(SAPP_EVENTTYPE_KEY_UP, menu::kApple ? SAPP_KEYCODE_LEFT_SUPER : SAPP_KEYCODE_LEFT_CONTROL);
    });
    step(8, [this] {
        for (char c : std::string("EX polish")) inject_char(unsigned(static_cast<unsigned char>(c)));
    });
    step(8, [] {});
    snap("project_action.png");
    step(4, [this] {
        inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_ENTER);
        inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_ENTER);
    });
    wait_until([mesh] { return mesh().metallic == 0.75f; });
    step(4, [this, mesh] {
        at_check(mesh().metallic == 0.75f, "the person runs it from the search field");
        undo();
    });

    // The files go away and the Inspector is as before.
    step(2, [this, folder] {
        std::error_code ec;
        stdfs::remove(folder("inspector") / "ex_dial.js", ec);
        stdfs::remove(folder("actions") / "ex_polish.js", ec);
        stdfs::remove(folder("inspector"), ec);  // only when empty
        stdfs::remove(folder("actions"), ec);
        stdfs::remove(fs::path_from_utf8(projectDir_) / "tools", ec);
        project_files_changed();
        if (projectWindows_) projectWindows_->look_again();
    });
    wait_until([found] { return found(std::string(kInControl) + "said").empty(); });
    step(2, [this, found] {
        at_check(found(std::string(kInControl) + "said").empty() && !found("/c-MeshRenderer/roughness").empty(),
                 "without its file the plain field is back");
    });
}

}  // namespace fa::editor
