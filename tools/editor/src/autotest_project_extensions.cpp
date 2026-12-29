// Autotest section EZ: the editor extensions that examples/gem-roller carries in tools/, each one used on a copy of the
// example as a person or an agent would, so that a change that breaks one of them fails here. Its game window is driven
// by `factoria test` (examples/gem-roller/tests/editor_extensions.test.js).
#include <algorithm>
#include <cmath>
#include <filesystem>
#include <memory>
#include <random>
#include <string>
#include <thread>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/platform/app.h"
#include "fa/toolui/registry.h"
#include "fa/tooling/project_trust.h"
#include "project_scene.h"
#include "project_windows.h"
#include "sokol_app.h"

namespace fa::editor {

namespace {

struct EzState {
    CommandResult answer;
    std::string fixtureDir;
    std::filesystem::path copy;
    std::size_t undo = 0;
    int gems = 0;
};

}  // namespace

void Editor::at_section_EZ(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    namespace stdfs = std::filesystem;
    auto m = std::make_shared<EzState>();
    auto wait_until = [this, &step](std::function<bool()> cond, const char* what) {
        step(1, [this, cond, what] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
            atWaitWhat_ = what;
        });
    };
    // One command from another thread, as an agent's: with the capabilities an MCP client has.
    auto call = [this, &step, m, wait_until](const std::string& name, std::function<Json()> args) {
        step(1, [this, name, args, m] {
            atMarshalDone_ = false;
            atMarshalRun_ = std::make_unique<AiRun>(std::string("autotest"));
            auto proxy = make_proxy_registry(*atMarshalRun_);
            atThread_ = std::thread([this, proxy, name, sent = args(), m] {
                const CommandCapabilityScope held(capability_sets::mcp());
                m->answer = proxy->call(name, sent);
                atMarshalDone_ = true;
                app_wake("autotest");
            });
        });
        wait_until([this] { return atMarshalDone_.load(); }, "the agent's call to answer");
        step(1, [this, m, name] {
            if (atThread_.joinable()) atThread_.join();
            atMarshalRun_.reset();
            at_check(m->answer.ok, name + (m->answer.ok ? "" : ": " + m->answer.error.dump()));
        });
    };
    // The id of the toolkit's node or item that ends with `end`, "" without one.
    auto id_of = [this](const std::string& end) {
        if (!shell_) return std::string();
        std::vector<Json> open{toolui::registry_json(shell_->ui())};
        while (!open.empty()) {
            const Json next = std::move(open.back());
            open.pop_back();
            if (next.is_object()) {
                const auto id = next.find("id");
                if (id != next.end() && id->is_string() && id->get<std::string>().ends_with(end))
                    return id->get<std::string>();
            }
            if (next.is_array() || next.is_object())
                for (const Json& child : next)
                    if (child.is_structured()) open.push_back(child);
        }
        return std::string();
    };
    auto shown = [id_of](const std::string& end) { return !id_of(end).empty(); };
    // editor.ui.press or set on the node that ends with `end`.
    auto press = [call, id_of](const std::string& end) {
        call("editor.ui.press", [id_of, end] { return Json{{"id", id_of(end)}}; });
    };
    auto set = [call, id_of](const std::string& end, const Json& value) {
        call("editor.ui.set", [id_of, end, value] { return Json{{"id", id_of(end)}, {"value", value}}; });
    };
    // The vector a script property of an entity holds; zeros without one.
    auto amplitude = [this](const char* id) {
        const Entity e = engine_ ? world().find_by_id(id) : kNullEntity;
        const Script* s = e.is_null() ? nullptr : world().get<Script>(e);
        const Json v = s && s->props.is_object() ? s->props.value("amplitude", Json()) : Json();
        Vec3 out{0.0f, 0.0f, 0.0f};
        if (v.is_array() && v.size() == 3)
            out = Vec3{v[0].get<float>(), v[1].get<float>(), v[2].get<float>()};
        return out;
    };
    auto script_of = [this](const char* id) {
        const Entity e = engine_ ? world().find_by_id(id) : kNullEntity;
        const Script* s = e.is_null() ? nullptr : world().get<Script>(e);
        return s ? s->path : std::string();
    };
    auto gems = [this](bool bonus) {
        int count = 0;
        if (engine_)
            for (const Entity e : world().entities()) {
                const std::vector<std::string>& tags = world().info(e).tags;
                const bool gem = std::find(tags.begin(), tags.end(), "gem") != tags.end();
                const bool painted = std::find(tags.begin(), tags.end(), "bonus") != tags.end();
                if (gem && painted == bonus) ++count;
            }
        return count;
    };
    auto opened = [this](const std::string& dir) {
        std::error_code ec;
        return engine_ && pendingOpen_.empty() && !pendingWelcome_ && atReopenIn_ == 0 &&
               stdfs::equivalent(fs::path_from_utf8(projectDir_), fs::path_from_utf8(dir), ec);
    };

    step(2, [this, m] {
        stop();
        showSettings_ = false;
        m->fixtureDir = projectDir_;
        // A copy: the section edits it, and the tests run in the repository.
        const stdfs::path example = stdfs::path("examples") / "gem-roller";
        m->copy = stdfs::temp_directory_path() / ("fa_ez_" + std::to_string(std::random_device{}()));
        std::error_code ec;
        stdfs::create_directories(m->copy, ec);
        for (const stdfs::directory_entry& entry : stdfs::directory_iterator(example, ec))
            if (entry.path().filename() != ".factoria")
                stdfs::copy(entry.path(), m->copy / entry.path().filename(), stdfs::copy_options::recursive, ec);
        at_check(stdfs::exists(m->copy / "tools" / "editors" / "course.js", ec),
                 "examples/gem-roller was copied (the autotest runs from the repository's folder)");
        at_check(grant_project_trust(m->copy, TrustMode::Folder).ok(), "...and the copy is trusted");
        dirty_ = false;
        open_project(fs::path_to_utf8(m->copy));
    });
    wait_until([m, opened] { return opened(fs::path_to_utf8(m->copy)); }, "the copy of gem-roller to open");
    step(4, [this] {
        showSettings_ = false;
        select_id("mover_1");
        focus_window("Inspector");
    });

    // The Inspector's control of scripts/mover.js (tools/inspector/mover.js).
    wait_until([shown] { return shown("/axes/axisZ"); }, "the control of the mover");
    step(2, [this, m, amplitude] {
        m->undo = undo_depth();
        at_check(amplitude("mover_1").x != 0.0f, "the mover moves along X");
    });
    press("/axes/axisZ");
    wait_until([amplitude] { return amplitude("mover_1").z != 0.0f; }, "Along Z");
    step(4, [this, m, amplitude] {
        at_check(amplitude("mover_1").x == 0.0f && undo_depth() == m->undo + 1,
                 "the control's button turns the way, in one Undo step");
        undo();
    });
    step(4, [this, amplitude] { at_check(amplitude("mover_1").x != 0.0f, "Undo takes it back"); });
    snap("extensions_control.png");

    // The action (tools/actions/make_mover.js), from the menu of the Hierarchy's row.
    step(2, [this] {
        select_id("plat_a");
        focus_window("Hierarchy");
    });
    step(4, [this, m, script_of] {
        m->undo = undo_depth();
        at_check(script_of("plat_a").empty(), "the platform does not move yet");
    });
    call("editor.ui.press", [] { return Json{{"id", "tree:plat_a"}, {"button", "menu"}}; });
    call("editor.ui.press", [] { return Json{{"id", "action:make_mover"}}; });
    wait_until([script_of] { return script_of("plat_a") == "scripts/mover.js"; }, "the action to run");
    step(4, [this, m] {
        at_check(undo_depth() == m->undo + 1, "one run of the action is one Undo step");
        undo();
    });
    step(4, [this, script_of] { at_check(script_of("plat_a").empty(), "Undo takes the action back"); });

    // The drawing of the path and its handle (tools/scene/mover_path.js).
    step(2, [this] {
        focus_window("###Viewport");
        select_id("mover_1");
    });
    step(4, [] {});
    click("viewport:camera-menu");
    step(3, [] {});
    click("viewport:camera-frame-selection");
    wait_until([shown] { return shown("/handle:mover_path:travel@mover_1"); }, "the handle of the mover's path");
    step(4, [this, m] { m->undo = undo_depth(); });
    snap("extensions_path.png");
    set("/handle:mover_path:travel@mover_1", 6.0);
    wait_until([amplitude] { return std::fabs(amplitude("mover_1").x - 6.0f) < 0.05f; }, "the handle's new travel");
    step(4, [this, m] {
        at_check(undo_depth() == m->undo + 1, "a move of the handle is one Undo step");
        undo();
    });

    // The brush (tools/scene/gem_brush.js): from above, a stroke over the first platform.
    step(2, [this] {
        select_id("plat_start");
        focus_window("###Viewport");
    });
    click("viewport:camera-menu");
    step(3, [] {});
    click("viewport:camera-Top");
    step(3, [] {});
    click("viewport:camera-menu");
    step(3, [] {});
    click("viewport:camera-frame-selection");
    wait_until([shown] { return shown("/brush-gem_brush"); }, "the brush's button");
    press("/brush-gem_brush");
    wait_until([shown] { return shown("/brush:gem_brush"); }, "the armed brush");
    step(4, [this, m, gems] {
        m->undo = undo_depth();
        m->gems = gems(true);
    });
    set("/brush:gem_brush", Json::parse("[[-2.5,0.5,0],[2.5,0.5,0]]"));
    wait_until([m, gems] { return gems(true) >= m->gems + 2; }, "the stroke's gems");
    snap("extensions_brush.png");
    step(4, [this, m] {
        at_check(undo_depth() == m->undo + 1, "a stroke is one Undo step");
        inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_ESCAPE);
        inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_ESCAPE);
    });
    // The painted gems stay: the game counts them.

    // The file editor (tools/editors/course.js): a change of the rules, saved, is what the game then does.
    step(2, [this] {
        showProject_ = true;
        focus_window("Project");
    });
    wait_until([this] { return at_visible("proj:folder:data"); }, "the data folder");
    click("proj:folder:data");
    wait_until([this] { return at_visible("proj:file:data/main.course.json"); }, "the course's file");
    call("editor.ui.press", [] { return Json{{"id", "proj:file:data/main.course.json"}, {"times", 2}}; });
    wait_until([shown] { return shown("/gemCountRow/gemCount"); }, "the editor of the course");
    set("/gemCountRow/gemCount", 3);
    wait_until([this] { return projectWindows_ && projectWindows_->has_unsaved("data/main.course.json"); },
               "the change in the tab");
    snap("extensions_editor.png");
    press("/doc/bar/save");
    wait_until([this] { return projectWindows_ && !projectWindows_->has_unsaved("data/main.course.json"); },
               "the file to be saved");
    step(2, [this] {
        const Result<std::string> text =
            fs::read_text(fs::path_to_utf8(fs::path_from_utf8(projectDir_) / "data" / "main.course.json"));
        at_check(text.ok() && text.value().find("\"count\": 3") != std::string::npos, "the editor writes the file");
        play();
    });
    wait_until([this, gems] { return play_ == PlayState::Playing && gems(false) == 3; },
               "the game to scatter the three gems the file now asks for");
    step(2, [this, m, gems] { at_check(gems(true) >= m->gems + 2, "...besides the painted ones"); });
    step(2, [this] { stop(); });
    wait_until([this] { return play_ == PlayState::Edit; }, "Stop");

    // At rest, with them all open, they draw nothing. As in section EY: the run keeps the file watcher off, a window a
    // person opens has it on, so the copy is opened again with it for this measure.
    auto still = std::make_shared<AtStill>();
    step(2, [this] {
        dirty_ = false;
        atWatch_ = true;
        open_project(projectDir_);
    });
    wait_until([this] {
        if (!engine_ || !pendingOpen_.empty() || atReopenIn_ != 0 || !shell_) return false;
        const std::shared_ptr<const FileKinds> kinds = file_kinds();
        const FileKind* kind = kind_of_file(*kinds, "data/main.course.json");
        return shell_->panels().find("window.course") != nullptr && kind && kind->open;
    }, "the extensions to load again");
    step(4, [this] {
        showSettings_ = false;
        open_panel("window.course");
        at_check(open_project_file("data/main.course.json",
                                   file_type_of(*file_kinds(), "data/main.course.json")),
                 "the course's editor opens again");
    });
    wait_until([shown] { return shown("/gemCountRow/gemCount"); }, "the editor of the course again");
    step(4, [this] {
        focus_window("Inspector");
        focus_window("###Viewport");
        viewCam_.free = false;  // the game's camera sees the mover and its path
        select_id("mover_1");
    });
    wait_until([shown] { return shown("/axes/axisZ") && shown("/handle:mover_path:travel@mover_1"); },
               "the control and the drawing again");
    step(4, [this, id_of] { shell_->ui().scroll_into_view(id_of("/axes/axisZ")); });
    step(2, [this, still] {
        at_check(engine_->file_watcher()[0] != '\0', "the copy watches its files");
        atOnDemand_ = true;
        at_hold(still, 11.0);  // the notices leave, and the caret of a field stops blinking
    });
    step(1, [this, still] { at_hold(still, 2.0); });
    step(8, [this, still] {
        const std::uint64_t drawn = atFramesDrawn_ - still->frames;
        atOnDemand_ = false;
        atWatch_ = false;
        if (app_draws_on_demand()) {
            FA_INFO("autotest", "a window with every extension open, 2 s: {} frames", drawn);
            at_check(drawn <= 2, "the extensions draw nothing at rest (" + std::to_string(drawn) + " frames in 2 s)");
        }
    });
    snap("extensions_rest.png");

    step(2, [this, m] {
        dirty_ = false;
        open_project(m->fixtureDir);
    });
    wait_until([m, opened] { return opened(m->fixtureDir); }, "the fixture project to open again");
    step(4, [m] {
        std::error_code ignored;
        std::filesystem::remove_all(m->copy, ignored);
    });
}

}  // namespace fa::editor
