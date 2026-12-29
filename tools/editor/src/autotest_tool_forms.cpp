// Autotest section PF: a project tool (tools/<name>.js) has a panel with a form. It is opened by name, filled with the
// mouse and the keys, run with Mod+Enter and undone; an agent fills and runs it through editor.ui.* as well.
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
#include "shell.h"
#include "sokol_app.h"
#include "tool_forms.h"

namespace fa::editor {

namespace {

constexpr const char* kSource = R"JS(import { fa } from 'factoria';
export default {
  name: 'pf_mark',
  summary: 'Puts a named mark in the scene.',
  description: 'Spawns one entity and writes its name to made/pf_mark.txt.',
  input: { type: 'object', required: ['name'], properties: {
    name: { type: 'string', minLength: 2, description: 'What the mark is called.' },
    copies: { type: 'integer', minimum: 1, maximum: 5, default: 1, description: 'How many marks.' } } },
  capabilities: ['read', 'state', 'writeProject'],
  run(args) {
    for (let i = 0; i < args.copies; ++i) fa.call('scene.spawn', { entity: { name: args.name } });
    fa.call('fs.write', { path: 'made/pf_mark.txt', content: args.name });
    return { marked: args.name, copies: args.copies, file: 'made/pf_mark.txt' };
  },
};
)JS";

constexpr const char* kPanel = "project.pf_mark";

}  // namespace

void Editor::at_section_PF(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    namespace stdfs = std::filesystem;
    struct Seen {
        CommandResult answer;
        std::size_t undo = 0, entities = 0;
    };
    auto seen = std::make_shared<Seen>();
    auto wait_until = [this, &step](std::function<bool()> cond) {
        step(1, [this, cond] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
        });
    };
    // One command from another thread, as an agent's: with the capabilities an MCP client has.
    auto call = [this, &step, seen, wait_until](const std::string& name, std::function<Json()> args) {
        step(1, [this, name, args, seen] {
            atMarshalDone_ = false;
            atMarshalRun_ = std::make_unique<AiRun>(std::string("autotest"));
            auto proxy = make_proxy_registry(*atMarshalRun_);
            atThread_ = std::thread([this, proxy, name, sent = args(), seen] {
                const CommandCapabilityScope held(capability_sets::mcp());
                seen->answer = proxy->call(name, sent);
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
    auto answered = [this, &step, seen](const std::string& what) {
        step(1, [this, seen, what] {
            at_check(seen->answer.ok, what + (seen->answer.ok ? "" : ": " + seen->answer.error.dump()));
        });
    };
    // The node of the form at `what` ("" id: not declared yet).
    const auto node_id = [this](const char* what) {
        return toolForms_ ? toolForms_->node("pf_mark", what) : std::string();
    };
    const auto node = [this, node_id](const char* what) -> const toolui::Node* {
        const std::string id = node_id(what);
        return id.empty() || !shell_ ? nullptr : shell_->ui().find(id);
    };
    // Move, press and release on that node, once it was scrolled into view.
    auto press = [this, &step, node_id, node](const char* what) {
        step(4, [this, node_id, what] { shell_->reveal(node_id(what)); });
        for (const int type : {SAPP_EVENTTYPE_MOUSE_MOVE, SAPP_EVENTTYPE_MOUSE_DOWN, SAPP_EVENTTYPE_MOUSE_UP})
            step(4, [this, node, what, type] {
                const toolui::Node* n = node(what);
                at_check(n != nullptr, std::string("the form's ") + what + " is on screen");
                if (n)
                    inject_mouse(type, Vec2{(n->rect.x + n->rect.w * 0.5f) / dpi_,
                                            (n->rect.y + n->rect.h * 0.5f) / dpi_});
            });
    };
    const auto marked = [this] { return fs::path_from_utf8(projectDir_) / "made" / "pf_mark.txt"; };
    const auto written = [marked] {
        const auto text = fs::read_text(fs::path_to_utf8(marked()));
        return text.ok() ? text.value() : std::string();
    };

    step(2, [this] {
        showSettings_ = false;
        const stdfs::path file = fs::path_from_utf8(projectDir_) / "tools" / "pf_mark.js";
        at_check(fs::write_text(fs::path_to_utf8(file), kSource).ok(), "the project has a tool");
        at_check(grant_project_trust(fs::path_from_utf8(projectDir_), TrustMode::Folder).ok(), "...and is trusted");
        trustVerifiedDir_ = projectDir_;
        project_files_changed();
        if (toolForms_) toolForms_->look_again();
    });
    wait_until([this] { return shell_ && shell_->panels().find(kPanel); });
    open_panel_by_name("Pf mark");
    wait_until([node] { return node("/name") != nullptr; });
    step(4, [this, seen] {
        seen->undo = undo_.size();
        seen->entities = engine_->world().entity_count();
    });

    // By hand: a click in the box, the name typed, a click beside the fields, and Mod+Enter.
    press("/name");
    step(2, [this] {
        for (const char c : std::string("gold")) inject_char(unsigned(static_cast<unsigned char>(c)));
    });
    press("summary");
    step(4, [this] {
#if defined(__APPLE__)
        constexpr int kModifierKey = SAPP_KEYCODE_LEFT_SUPER;
        atMods_ = SAPP_MODIFIER_SUPER;
#else
        constexpr int kModifierKey = SAPP_KEYCODE_LEFT_CONTROL;
        atMods_ = SAPP_MODIFIER_CTRL;
#endif
        inject_key(SAPP_EVENTTYPE_KEY_DOWN, kModifierKey);
        inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_ENTER);
        inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_ENTER);
        atMods_ = 0;
        inject_key(SAPP_EVENTTYPE_KEY_UP, kModifierKey);
    });
    wait_until([written] { return written() == "gold"; });
    step(4, [this, seen, node, written] {
        at_check(written() == "gold", "Mod+Enter runs the tool with what was typed");
        at_check(engine_->world().entity_count() == seen->entities + 1, "...and made its mark");
        at_check(node("outcome") != nullptr, "the panel says what came back");
    });
    snap("tool_form.png");
    step(4, [this] { undo(); });
    step(4, [this, seen, marked] {
        std::error_code ec;
        at_check(engine_->world().entity_count() == seen->entities && !stdfs::exists(marked(), ec) &&
                     undo_.size() == seen->undo,
                 "the run is one step: one Undo takes back the scene and the file");
    });

    // An agent: fills a box nobody typed in, presses Run, takes the picture.
    call("editor.ui.set", [node_id] { return Json{{"id", node_id("/copies")}, {"value", 3}}; });
    answered("editor.ui.set gives the form a number");
    call("editor.ui.press", [node_id] { return Json{{"id", node_id("run")}}; });
    answered("editor.ui.press presses Run");
    wait_until([written] { return written() == "gold"; });
    step(4, [this, seen] {
        at_check(engine_->world().entity_count() == seen->entities + 3, "the agent's run made the three marks");
    });
    call("editor.ui.screenshot", [] { return Json{{"panel", kPanel}}; });
    step(1, [this, seen] {
        at_check(seen->answer.ok && seen->answer.result.contains("$image") &&
                     seen->answer.result.value("width", 0) > 100,
                 "editor.ui.screenshot returns the form's picture");
    });
    step(4, [this] { undo(); });

    // Everything is put back.
    step(4, [this] {
        (void)shell_->layout().close(shell_->panels(), kPanel);
        std::error_code ec;
        const stdfs::path root = fs::path_from_utf8(projectDir_);
        stdfs::remove(root / "tools" / "pf_mark.js", ec);
        stdfs::remove(root / "tools", ec);  // only when empty
        stdfs::remove(root / "made", ec);
        project_files_changed();
        if (toolForms_) toolForms_->look_again();
    });
}

}  // namespace fa::editor
