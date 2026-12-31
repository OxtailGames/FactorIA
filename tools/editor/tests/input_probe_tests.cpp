// The events scripts/editor-baseline --input times (input_probe.h): on the editor's frame each scenario finds what it
// acts on, and the tab really moves.
#include <doctest.h>

#include <sokol_app.h>

#include <array>
#include <filesystem>
#include <string>

#include "input_probe.h"
#include "shell.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using toolui::InputEvent;

TEST_CASE("input probe: its four scenarios act on the editor's frame, and the tab moves and comes back") {
    const stdfs::path dir = stdfs::temp_directory_path() / "fa_input_probe";
    stdfs::remove_all(dir);
    stdfs::create_directories(dir);
    fa::editor::Shell shell(dir / "layout.json", dir / "missing.ini", {});
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
    on[0] = on[1] = on[2] = true;  // what a new project opens
    shell.sync(flags);
    const auto frame = [&shell, &flags] {
        shell.begin(1440, 860, 1.0f, 0.0f);
        shell.declare_dock();
        shell.end(flags);
    };
    frame();
    frame();
    const auto together = [&shell] {
        return shell.layout().group_of("inspector") == shell.layout().group_of("hierarchy");
    };
    REQUIRE_FALSE(together());

    fa::editor::InputProbe probe(0.0);
    sapp_event ev{};
    int drops = 0, moved = 0, events = 0;
    while (events < 5000 && probe.next(shell.ui(), ev)) {
        ++events;
        probe.event_begins();
        if (ev.type == SAPP_EVENTTYPE_MOUSE_MOVE)
            (void)shell.ui().feed(InputEvent::move(ev.mouse_x, ev.mouse_y));
        else if (ev.type == SAPP_EVENTTYPE_MOUSE_DOWN)
            (void)shell.ui().feed(InputEvent::down(ev.mouse_x, ev.mouse_y));
        else if (ev.type == SAPP_EVENTTYPE_MOUSE_UP)
            (void)shell.ui().feed(InputEvent::up(ev.mouse_x, ev.mouse_y));
        else if (ev.type == SAPP_EVENTTYPE_MOUSE_SCROLL)
            (void)shell.ui().feed(InputEvent::wheel(ev.mouse_x, ev.mouse_y, 0.0f, -ev.scroll_y));
        probe.event_ends();
        probe.frame_begins();
        const bool before = together();
        frame();
        frame();  // what the drop changed is on screen
        probe.frame_ends();
        if (before != together()) ++moved;
        if (ev.type == SAPP_EVENTTYPE_MOUSE_UP) ++drops;
    }
    CHECK(events < 5000);
    CHECK(probe.take_finished());
    CHECK_FALSE(probe.take_finished());
    const fa::Json out = probe.results();
    CHECK(out.at("done") == true);
    for (const char* name : {"pointerOverPanel", "splitterDrag", "tabMove", "hierarchyScroll"}) {
        const fa::Json& scenario = out.at("scenarios").at(name);
        CAPTURE(name);
        CAPTURE(scenario.dump());
        REQUIRE_FALSE(scenario.contains("skipped"));
        CHECK(scenario.at("events").get<int>() >= 200);
    }
    CHECK(drops == 9);  // one of the splitter, eight of the tab
    CHECK(moved == 8);  // into the Hierarchy's group and back, four times
    CHECK_FALSE(together());
    stdfs::remove_all(dir);
}
