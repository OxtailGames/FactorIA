// Autotest section TB: the time bar of the toolbar takes a game played in the editor back (docs/REWIND.md, "In the
// editor"). Editor::at_section_TB adds its steps to the script (autotest_sections.h). It drives the bar by what it
// shows, so it runs the same with the bar in the toolbar and with the bar behind its button (a small window).
#include <algorithm>
#include <memory>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/scene/components.h"
#include "sokol_app.h"

namespace fa::editor {

using namespace at_support;

void Editor::at_section_TB(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    struct Seen {
        float x = 0;     // where the player was at the newest moment
        float back = 0;  // ... and at the moment dragged to
        std::uint64_t step = 0, mark = 0;
        bool drag = false;  // the point clicked is inside the popup: a popup has to open first
    };
    auto seen = std::make_shared<Seen>();
    const auto player_x = [this]() -> float {
        const Entity e = world().find_by_id("player");
        const Transform* t = e.is_null() ? nullptr : world().get<Transform>(e);
        return t ? t->position.x : 0.0f;
    };
    const auto wait_for = [this](std::function<bool()> ready) {
        atWaitCount_ = 0;
        atWaitUntil_ = std::move(ready);
    };
    const auto shown = [this](const std::string& name) { return at_visible(name); };
    const auto toasted = [this](const char* text) {
        return std::any_of(toasts_.begin(), toasts_.end(),
                           [text](const Toast& t) { return t.text.find(text) != std::string::npos; });
    };
    // In a small window the bar is in a popup behind its button, and so is what is only in the popup: `name` is what is
    // wanted and `opener` the button that shows it, clicked only while `name` is not on screen.
    const auto ensure = [&at, this, shown](const std::string& name, const std::string& opener) {
        auto open = std::make_shared<bool>(false);
        const auto where = [this, opener, shown] { return at_widget(shown(opener) ? opener : "toolbar:timebar"); };
        at.step(2, [this, open, name, shown, where] {
            *open = !shown(name);
            if (*open) inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, where());
        });
        at.step(2, [this, open, where] {
            if (*open) inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, where());
        });
        at.step(3, [this, open, where] {
            if (*open) inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, where());
        });
    };
    const auto tap = [&at, ensure](const std::string& name, const std::string& opener) {
        ensure(name, opener);
        at.click(name);
    };
    const auto key = [&at, this](int code) {
        at.step(2, [this, code] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, code); });
        at.step(3, [this, code] { inject_key(SAPP_EVENTTYPE_KEY_UP, code); });
    };
    // A drag along the bar from one of its points to another.
    const auto drag = [&at, this, ensure](const std::string& from, const std::string& to) {
        ensure("timebar:bar", "toolbar:timebar");
        at.step(2, [this, from] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget(from)); });
        at.step(3, [this, from] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, at_widget(from)); });
        at.step(3, [this, from, to] {
            const Vec2 a = at_widget(from), b = at_widget(to);
            inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, Vec2{(a.x + b.x) * 0.5f, (a.y + b.y) * 0.5f});
        });
        at.step(3, [this, to] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget(to)); });
        at.step(4, [this, to] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, at_widget(to)); });
    };

    // A player that walks one unit every fixed step, so that each moment of the game looks different.
    step(3, [this, project_file] {
        write_file(project_file("scripts/autotest_walker.js"),
                   "import { Behaviour } from \"factoria\";\n"
                   "export default class AutotestWalker extends Behaviour {\n"
                   "  onFixedUpdate() { this.entity.position.x += 1; }\n"
                   "}\n");
        run_console_line(
            "scene.set_component "
            "{\"id\":\"player\",\"component\":\"Script\",\"fields\":{\"path\":\"scripts/autotest_walker.js\"}}");
        select_id("player");
        at_check(timebarPrefs_.keep, "the editor keeps the past unless told not to");
    });
    step(3, [this, shown] {
        at_check(!shown("toolbar:timebar") && !shown("timebar:bar"), "no time bar while editing");
        at_check(!engine_->rewind_status()["rewind"].value("enabled", true), "no past is kept while editing");
        play();
    });
    step(2, [this, wait_for] { wait_for([this] { return timebar_.reach_seconds() >= 1.5; }); });
    step(2, [this, shown] {
        at_check(timebar_.draggable() && !timebar_.looking_back(), "while playing the bar reaches back");
        at_check(shown("timebar:bar") || shown("toolbar:timebar"), "the bar or its button is in the toolbar");
    });
    snap("editor_timebar_playing.png");

    // Keep this moment, while the game runs.
    tap("timebar:keep", "toolbar:timebar");
    step(4, [this, seen] {
        at_check(timebar_.marks().size() == 1 && timebar_.marks()[0].name == "moment 1",
                 "Keep this moment adds a mark named \"moment 1\"");
        if (!timebar_.marks().empty()) seen->mark = timebar_.marks()[0].step;
    });
    step(2, [this, seen, wait_for] { wait_for([this, seen] { return timebar_.now() >= seen->mark + 40; }); });

    // A spawn made while playing: not part of any earlier moment.
    step(2, [this] { pause(); });
    step(3, [this, seen, player_x] {
        seen->x = player_x();
        seen->step = timebar_.now();
        run_console_line("scene.spawn {\"name\":\"tb_spawned\",\"id\":\"tb_spawned\"}");
        select_id("tb_spawned");
    });
    step(3, [this] { at_check(!selected().is_null(), "an entity spawned while paused is selected"); });

    drag("timebar:newest", "timebar:oldest");
    step(2, [this, wait_for] { wait_for([this] { return timebar_.now() == timebar_.oldest(); }); });
    step(3, [this, seen, player_x] {
        seen->back = player_x();
        at_check(play_ == PlayState::Paused, "a drag leaves the game paused");
        at_check(timebar_.looking_back() && engine_->fixed_step_index() == timebar_.oldest(),
                 "a drag to the left end shows the oldest moment kept");
        at_check(seen->back < seen->x, "...with the player where it was then");
        at_check(selected().is_null() && !selection_.contains("tb_spawned"),
                 "an entity that did not exist yet is deselected");
        at_check(std::any_of(toasts_.begin(), toasts_.end(),
                             [](const Toast& t) { return t.text.find("not in this picture") != std::string::npos; }),
                 "the edit made later is said to be out of this picture");
    });
    snap("editor_timebar_back.png");

    drag("timebar:oldest", "timebar:newest");
    step(2, [this, wait_for] { wait_for([this] { return !timebar_.looking_back(); }); });
    step(3, [this, seen, player_x] {
        at_check(engine_->fixed_step_index() == seen->step && player_x() == seen->x,
                 "dragging back to the right end shows the newest moment as it was");
        at_check(!world().find_by_id("tb_spawned").is_null(), "...with the edit made on it");
    });

    key(SAPP_KEYCODE_F8);
    step(3, [this, seen] { at_check(engine_->fixed_step_index() + 1 == seen->step, "F8 shows the step before"); });
    key(SAPP_KEYCODE_F8);
    step(3, [this, seen] { at_check(engine_->fixed_step_index() + 2 == seen->step, "F8 again, one more"); });

    // The mark: a click goes there, and the newest moment stays reachable.
    tap("timebar:mark:moment 1", "toolbar:timebar");
    step(2, [this, seen, wait_for] { wait_for([this, seen] { return timebar_.now() == seen->mark; }); });
    step(3, [this, seen] {
        at_check(engine_->fixed_step_index() == seen->mark && timebar_.latest() == seen->step,
                 "a click on a mark shows its moment and keeps what came after");
    });

    // The same from the mark's right click: the menu is not the popup, and what was started in it stays.
    const auto right_click = [&at, this, ensure](const std::string& name) {
        ensure(name, "toolbar:timebar");
        at.step(2, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget(name)); });
        at.step(2, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, at_widget(name), 1); });
        at.step(3, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, at_widget(name), 1); });
    };
    right_click("timebar:mark:moment 1");
    at.click("timebar:menu-forget:moment 1");
    step(4, [this] {
        at_check(timebarForget_ == "moment 1" && timebar_.marks().size() == 1,
                 "Forget in a mark's menu asks first, and goes on asking");
    });
    at.click("timebar:menu-rename:moment 1");
    step(4, [this] {
        at_check(timebarRename_ == "moment 1", "Rename in a mark's menu opens a text box with the name");
        std::snprintf(timebarRenameText_, sizeof timebarRenameText_, "%s", "here");
    });
    at.click("timebar:menu-rename-ok");
    step(4, [this] {
        at_check(timebar_.marks().size() == 1 && timebar_.marks()[0].name == "here", "...and OK renames the mark");
    });
    key(SAPP_KEYCODE_ESCAPE);

    // Rename and forget, from the popup.
    tap("timebar:rename:here", "toolbar:timebar-moments");
    step(3, [this] {
        at_check(timebarRename_ == "here", "Rename opens a text box with the name");
        std::snprintf(timebarRenameText_, sizeof timebarRenameText_, "%s", "start");
    });
    tap("timebar:rename-ok", "toolbar:timebar-moments");
    step(4, [this] {
        at_check(timebar_.marks().size() == 1 && timebar_.marks()[0].name == "start", "the mark has its new name");
    });
    snap("editor_timebar_moments.png");
    tap("timebar:forget:start", "toolbar:timebar-moments");
    step(3, [this] { at_check(timebar_.marks().size() == 1, "Forget asks first"); });
    tap("timebar:forget:start", "toolbar:timebar-moments");
    step(4, [this] { at_check(timebar_.marks().empty(), "the second click forgets it"); });

    // Play goes on from the moment shown.
    key(SAPP_KEYCODE_ESCAPE);  // closes the popup
    step(2, [this, seen] {
        seen->step = timebar_.now();
        play();
    });
    step(2, [this, seen, wait_for] {
        wait_for([this, seen] { return engine_->fixed_step_index() >= seen->step + 10 && !timebar_.looking_back(); });
    });
    step(3, [this, seen] {
        at_check(timebar_.latest() == timebar_.now() && timebar_.now() >= seen->step + 10,
                 "Play goes on from the moment shown, and it is the newest again");
    });

    // Keep a moment, edit on the same step, go to the mark: the newest moment is one drag (or one click on the bar's
    // right end) away, with the edit.
    step(2, [this] { pause(); });
    tap("timebar:keep", "toolbar:timebar");
    step(4, [this, seen] {
        seen->step = timebar_.now();
        run_console_line("scene.spawn {\"name\":\"tb_after\",\"id\":\"tb_after\"}");
        toasts_.clear();
    });
    tap("timebar:mark:moment 1", "toolbar:timebar");
    step(2, [this, wait_for] { wait_for([this] { return timebar_.looking_back(); }); });
    step(3, [this, seen, toasted] {
        at_check(engine_->fixed_step_index() == seen->step && world().find_by_id("tb_after").is_null(),
                 "a mark kept at the newest step shows the game without what was made after it");
        at_check(timebar_.when(timebar_.now()) == "kept", "...and says it is the kept moment, not the newest");
        at_check(toasted("not in this picture"), "...and that the edit is not in it");
    });
    drag("timebar:newest", "timebar:newest");
    step(2, [this, wait_for] { wait_for([this] { return !timebar_.looking_back(); }); });
    step(3, [this] {
        at_check(!world().find_by_id("tb_after").is_null(), "the right end of the bar brings the newest moment back");
    });

    // Scripts reloaded while looking back: the past is of the old code; the game goes on from what is shown.
    key(SAPP_KEYCODE_F8);
    step(3, [this, seen] {
        at_check(timebar_.looking_back(), "F8 looks back");
        seen->step = engine_->fixed_step_index();
        toasts_.clear();
        run_console_line("script.reload {\"force\":true}");
    });
    step(4, [this, seen, toasted] {
        at_check(!timebar_.looking_back() && engine_->fixed_step_index() == seen->step,
                 "after a reload the moment shown is the game");
        at_check(toasted("reloaded") && timebar_.marks().empty(), "...one line says so, and the old moments are gone");
        play();
    });
    step(2, [this, wait_for] { wait_for([this] { return timebar_.reach_seconds() >= 0.5; }); });

    // The preference off while looking back: the newest moment comes back before the past goes.
    step(2, [this] { pause(); });
    step(3, [this, seen] { seen->step = engine_->fixed_step_index(); });
    key(SAPP_KEYCODE_F8);
    step(3, [this, seen] {
        at_check(engine_->fixed_step_index() + 1 == seen->step, "F8 looks back again");
        toasts_.clear();
    });
    click("menu:play");
    step(3, [] {});
    click("menu:play-keep-past");
    step(4, [this, seen, toasted] {
        at_check(engine_->fixed_step_index() == seen->step && !timebar_.looking_back(),
                 "turning the past off shows the newest moment again");
        at_check(toasted("Back at the newest moment"), "...and says so");
    });
    click("menu:play");
    step(3, [] {});
    click("menu:play-keep-past");
    step(2, [this] { play(); });
    step(2, [this, wait_for] { wait_for([this] { return timebar_.draggable(); }); });

    // The preference off: no past, and the bar says why. factoria.json is not touched.
    click("menu:play");
    step(3, [] {});
    click("menu:play-keep-past");
    step(4, [this] {
        at_check(!timebarPrefs_.keep, "the Play menu turns keeping the past off");
        at_check(!engine_->rewind_status()["rewind"].value("enabled", true), "...and the engine keeps none");
        at_check(timebar_.why().find("not kept") != std::string::npos, "...and the bar says why");
        at_check(play_ == PlayState::Playing, "...and the game goes on");
    });
    snap("editor_timebar_off.png");
    click("menu:play");
    step(3, [] {});
    click("menu:play-keep-past");
    step(2, [this, wait_for] { wait_for([this] { return timebar_.draggable(); }); });
    step(3, [this, project_file] {
        const Result<std::string> project = fs::read_text(project_file("factoria.json"));
        at_check(project && project.value().find("rewind") == std::string::npos,
                 "the preference is not written into factoria.json");
        stop();
    });
    step(4, [this, shown] {
        at_check(!shown("toolbar:timebar") && !shown("timebar:bar"), "Stop takes the bar away");
        at_check(!engine_->rewind_status()["rewind"].value("enabled", true), "...and the past with it");
        at_check(world().find_by_id("tb_spawned").is_null(), "...and what was spawned while playing");
        undo();  // the Script put on the player
        select_id("");
    });
}

}  // namespace fa::editor
