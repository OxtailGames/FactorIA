// Autotest section EF: a project's own file editor (tools/editors/<name>.js). A file opens on a double click in the
// Project panel, is edited by an agent and by hand, saved and undone with the keys, asks before its changes are lost,
// and New makes one.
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

constexpr const char* kEditorSource = R"JS(export default {
  title: "EF quests",
  kind: { endings: [".efquest.json"], name: "Errand", badge: "EF" },
  new: { title: "New errand", steps: [] },
  view(ctx) {
    return { kind: "column", id: "root", props: { gap: 8 }, children: [
      { kind: "text", id: "title", props: { text: "title: " + ctx.doc.title } },
      { kind: "text", id: "count", props: { text: "steps: " + ctx.doc.steps.length } },
      { kind: "button", id: "add", name: "Add step" },
    ] };
  },
  on: { add(event, ctx) { if (event.event === "press") ctx.edit("/steps/-", { text: "one" }); } },
};
)JS";

constexpr const char* kFirst = "ef_quests/wolves.efquest.json";
constexpr const char* kSecond = "ef_quests/owls.efquest.json";
constexpr const char* kMade = "ef_quests/ef_errand.efquest.json";

}  // namespace

void Editor::at_section_EF(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    namespace stdfs = std::filesystem;
    struct Agent {
        CommandResult answer;
    };
    auto agent = std::make_shared<Agent>();
    auto wait_until = [this, &step](std::function<bool()> cond) {
        step(1, [this, cond] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
        });
    };
    // One command from another thread, as an agent's: with the capabilities an MCP client has.
    auto call = [this, &step, agent, wait_until](const std::string& name, const Json& args) {
        step(1, [this, name, args, agent] {
            atMarshalDone_ = false;
            atMarshalRun_ = std::make_unique<AiRun>(std::string("autotest"));
            auto proxy = make_proxy_registry(*atMarshalRun_);
            atThread_ = std::thread([this, proxy, name, args, agent] {
                const CommandCapabilityScope held(capability_sets::mcp());
                agent->answer = proxy->call(name, args);
                atMarshalDone_ = true;
                app_wake("autotest");
            });
        });
        wait_until([this] { return atMarshalDone_.load(); });
        step(1, [this, agent, name] {
            if (atThread_.joinable()) atThread_.join();
            atMarshalRun_.reset();
            at_check(agent->answer.ok, name + (agent->answer.ok ? "" : ": " + agent->answer.error.dump()));
        });
    };
    // The node whose id ends with `end`; a file's tab is found by what is in it.
    auto find_end = [this](const std::string& end) -> const toolui::Node* {
        if (shell_)
            for (const toolui::Node& n : shell_->ui().nodes())
                if (std::string_view(n.id).ends_with(end) && n.visible()) return &n;
        return nullptr;
    };
    auto says = [find_end](const std::string& end, const std::string& what) {
        const toolui::Node* n = find_end(end);
        return n && std::string_view(n->name).find(what) != std::string_view::npos;
    };
    auto mouse = [this, &step, find_end](const std::string& end) {
        for (const int type : {SAPP_EVENTTYPE_MOUSE_MOVE, SAPP_EVENTTYPE_MOUSE_DOWN, SAPP_EVENTTYPE_MOUSE_UP})
            step(3, [this, find_end, end, type] {
                const toolui::Node* n = find_end(end);
                at_check(n != nullptr, end + " is on screen");
                if (n)
                    inject_mouse(type, Vec2{(n->rect.x + n->rect.w * 0.5f) / dpi_,
                                            (n->rect.y + n->rect.h * 0.5f) / dpi_});
            });
    };
    // Cmd or Ctrl with a letter.
    auto chord = [this, &step](int key) {
#if defined(__APPLE__)
        constexpr int kModifier = SAPP_MODIFIER_SUPER, kModifierKey = SAPP_KEYCODE_LEFT_SUPER;
#else
        constexpr int kModifier = SAPP_MODIFIER_CTRL, kModifierKey = SAPP_KEYCODE_LEFT_CONTROL;
#endif
        step(2, [this] {
            atMods_ = kModifier;
            inject_key(SAPP_EVENTTYPE_KEY_DOWN, kModifierKey);
        });
        step(3, [this, key] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, key); });
        step(3, [this, key] { inject_key(SAPP_EVENTTYPE_KEY_UP, key); });
        step(2, [this] {
            inject_key(SAPP_EVENTTYPE_KEY_UP, kModifierKey);
            atMods_ = 0;
        });
    };
    const auto at_path = [this](const char* path) { return fs::path_from_utf8(projectDir_) / fs::path_from_utf8(path); };
    const auto on_disk = [at_path](const char* path) {
        const Result<std::string> text = fs::read_text(fs::path_to_utf8(at_path(path)));
        return text.ok() ? text.value() : std::string();
    };
    const auto unsaved = [this](const char* path) { return projectWindows_ && projectWindows_->has_unsaved(path); };

    step(2, [this, at_path] {
        showSettings_ = false;
        const auto put = [this, at_path](const char* path, const char* text) {
            std::error_code ec;
            stdfs::create_directories(at_path(path).parent_path(), ec);
            at_check(fs::write_text(fs::path_to_utf8(at_path(path)), text).ok(), std::string("wrote ") + path);
        };
        put("tools/editors/ef_errand.js", kEditorSource);
        put(kFirst, "{\n  \"title\": \"Wolves\",\n  \"steps\": []\n}\n");
        put(kSecond, "{\n  \"title\": \"Owls\",\n  \"steps\": []\n}\n");
        at_check(grant_project_trust(fs::path_from_utf8(projectDir_), TrustMode::Folder).ok(), "...and is trusted");
        trustVerifiedDir_ = projectDir_;
        project_files_changed();
        if (projectWindows_) projectWindows_->look_again();
        showProject_ = true;
        focus_window("Project");
    });
    wait_until([this] { return at_visible("proj:folder:ef_quests") && at_visible("proj:new"); });
    click("proj:folder:ef_quests");
    wait_until([this] { return at_visible(std::string("proj:file:") + kFirst); });

    // An agent opens the file as a person does, with a double click.
    call("editor.ui.press", Json{{"id", std::string("proj:file:") + kFirst}, {"times", 2}});
    wait_until([says] { return says("/win/root/title", "title: Wolves"); });
    call("editor.ui.list", Json{{"panel", "edit.ef_errand"}});
    step(1, [this, agent] {
        const Json items = agent->answer.ok ? agent->answer.result.value("items", Json::array()) : Json::array();
        int found = 0;
        for (const Json& item : items) {
            const std::string id = item.value("id", "");
            if ((id.ends_with("/win/root/add") || id.ends_with("/doc/bar/save")) && !item.contains("needsPerson"))
                ++found;
        }
        at_check(found == 2, "editor.ui.list shows the tab's buttons, an agent's to press: " + items.dump());
    });
    step(1, [this, agent, find_end] {
        const toolui::Node* add = find_end("/win/root/add");
        at_check(add != nullptr, "the editor's button is on screen");
        agent->answer.result = Json{{"id", add ? std::string(add->id) : std::string()}};
    });
    step(1, [this, agent] {
        atMarshalDone_ = false;
        atMarshalRun_ = std::make_unique<AiRun>(std::string("autotest"));
        auto proxy = make_proxy_registry(*atMarshalRun_);
        atThread_ = std::thread([this, proxy, args = agent->answer.result, agent] {
            const CommandCapabilityScope held(capability_sets::mcp());
            agent->answer = proxy->call("editor.ui.press", args);
            atMarshalDone_ = true;
            app_wake("autotest");
        });
    });
    wait_until([this] { return atMarshalDone_.load(); });
    step(1, [this, agent] {
        if (atThread_.joinable()) atThread_.join();
        atMarshalRun_.reset();
        at_check(agent->answer.ok, "editor.ui.press presses the editor's button");
    });
    wait_until([says] { return says("/win/root/count", "steps: 1"); });
    step(2, [this, unsaved] { at_check(unsaved(kFirst), "the file is marked as not saved"); });

    // By hand: a press, then the keys, which the tab keeps.
    mouse("/win/root/add");
    wait_until([says] { return says("/win/root/count", "steps: 2"); });
    step(2, [this, says, find_end] {
        const toolui::Node* n = find_end("/win/root/count");
        at_check(says("/win/root/count", "steps: 2"),
                 std::string("a click of the person presses it: ") + (n ? std::string(n->name) : ""));
    });
    chord(SAPP_KEYCODE_S);
    wait_until([unsaved] { return !unsaved(kFirst); });
    step(2, [this, unsaved] { at_check(!unsaved(kFirst), "Cmd/Ctrl+S saves the tab after a click in it"); });
    step(2, [this, on_disk] {
        at_check(on_disk(kFirst).find("\"one\"") != std::string::npos, "Cmd/Ctrl+S writes the tab's file");
    });
    chord(SAPP_KEYCODE_Z);
    wait_until([says] { return says("/win/root/count", "steps: 1"); });
    step(2, [this, unsaved] { at_check(unsaved(kFirst), "Cmd/Ctrl+Z undoes in the tab, saved or not"); });
    snap("file_editor.png");

    // The close button of a tab with changes asks; Cancel keeps it, Save writes and closes.
    auto close_first = [this, &step] {
        step(3, [] {});
        for (const int type : {SAPP_EVENTTYPE_MOUSE_MOVE, SAPP_EVENTTYPE_MOUSE_DOWN, SAPP_EVENTTYPE_MOUSE_UP})
            step(3, [this, type] {
                const toolui::Node* tab = nullptr;
                for (const toolui::Node& n : shell_->ui().nodes())
                    if (n.role == toolui::Role::Tab && std::string_view(n.name).find("wolves") != std::string_view::npos)
                        tab = &n;
                const toolui::Node* shut = tab ? shell_->ui().find(std::string(tab->id) + "/close") : nullptr;
                at_check(shut != nullptr, "the file's tab has a close button");
                if (shut)
                    inject_mouse(type, Vec2{(shut->rect.x + shut->rect.w * 0.5f) / dpi_,
                                            (shut->rect.y + shut->rect.h * 0.5f) / dpi_});
            });
    };
    close_first();
    wait_until([find_end] { return find_end("/buttons/cancel") != nullptr; });
    snap("file_editor_close.png");
    mouse("/buttons/cancel");
    step(3, [this, find_end, unsaved] {
        at_check(!find_end("/buttons/cancel") && unsaved(kFirst), "Cancel keeps the tab as it was");
    });
    close_first();
    wait_until([find_end] { return find_end("/buttons/save") != nullptr; });
    mouse("/buttons/save");
    wait_until([this, unsaved] { return !unsaved(kFirst) && !projectWindows_->tab_of(kFirst); });
    step(2, [this, on_disk] {
        at_check(std::string(on_disk(kFirst)).find("\"one\"") != std::string::npos, "Save in the question writes it");
    });

    // A double click of the person's opens the other file.
    for (int i = 0; i < 2; ++i)
        for (const int type : {SAPP_EVENTTYPE_MOUSE_MOVE, SAPP_EVENTTYPE_MOUSE_DOWN, SAPP_EVENTTYPE_MOUSE_UP})
            step(1, [this, type] {
                inject_mouse(type, at_widget(std::string("proj:file:") + kSecond));
            });
    wait_until([says] { return says("/win/root/title", "title: Owls"); });

    // New in the Project panel writes the file the editor says and opens it.
    click("proj:new");
    wait_until([this] { return at_visible("proj:new:ef_errand"); });
    click("proj:new:ef_errand");
    wait_until([says] { return says("/win/root/title", "title: New errand"); });
    step(2, [this, on_disk] {
        at_check(on_disk(kMade).find("New errand") != std::string::npos, "New writes a file of the editor's kind");
    });
    snap("file_editor_new.png");

    // Put back.
    step(2, [this, at_path] {
        std::error_code ec;
        stdfs::remove_all(at_path("ef_quests"), ec);
        stdfs::remove(at_path("tools/editors/ef_errand.js"), ec);
        stdfs::remove(at_path("tools/editors"), ec);  // only when empty
        stdfs::remove(at_path("tools"), ec);
        for (const toolui::PanelDef& def : shell_->panels().all())
            if (def.id == "edit.ef_errand") (void)shell_->layout().close(shell_->panels(), def.id);
        project_files_changed();
        projectWindows_->look_again();
    });
    step(10, [] {});
}

}  // namespace fa::editor
