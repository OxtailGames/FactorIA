// Where a saved tool window is opened again (tool_window.h). The windows themselves are of each system.
#include <doctest.h>

#include <limits>
#include <vector>

#include "fa/platform/tool_window.h"

namespace {

fa::ToolMonitor screen(const char* name, fa::DesktopRect bounds, float unitsPerLogical = 1.0f, bool primary = false) {
    fa::ToolMonitor m;
    m.name = name;
    m.bounds = bounds;
    m.work = {bounds.x, bounds.y + 30, bounds.width, bounds.height - 70};
    m.scale = unitsPerLogical;
    m.unitsPerLogical = unitsPerLogical;
    m.primary = primary;
    return m;
}

bool inside(const fa::DesktopRect& window, const fa::DesktopRect& area) {
    return window.x >= area.x && window.y >= area.y && window.x + window.width <= area.x + area.width &&
           window.y + window.height <= area.y + area.height;
}

}  // namespace

TEST_CASE("a tool window whose title bar is on a monitor opens where it was") {
    const std::vector<fa::ToolMonitor> two = {screen("Left", {0, 0, 1920, 1080}, 1.0f, true),
                                              screen("Right", {1920, 0, 2560, 1440})};
    const fa::DesktopRect onRight{2200, 200, 800, 600};
    CHECK(fa::tool_window_place(onRight, "Right", 1.0f, two) == onRight);
    // Across the two, mostly off the bottom: its bar can still be held.
    const fa::DesktopRect low{1800, 1000, 800, 600};
    CHECK(fa::tool_window_place(low, "Left", 1.0f, two) == low);
}

TEST_CASE("a tool window of a monitor that is gone comes back to a visible place") {
    const std::vector<fa::ToolMonitor> one = {screen("Left", {0, 0, 1920, 1080}, 1.0f, true)};
    const fa::DesktopRect gone{2200, 200, 800, 600};
    const fa::DesktopRect back = fa::tool_window_place(gone, "Right", 1.0f, one);
    CHECK(inside(back, one[0].work));
    CHECK(back.width == 800);
    CHECK(back.height == 600);
    // Under the menu bar: the title bar would be out of reach.
    const fa::DesktopRect above{100, -400, 800, 600};
    CHECK(inside(fa::tool_window_place(above, "Left", 1.0f, one), one[0].work));
}

TEST_CASE("a tool window goes to the monitor of its name, else to the primary one") {
    const std::vector<fa::ToolMonitor> two = {screen("Side", {-1280, 0, 1280, 1024}),
                                              screen("Main", {0, 0, 1920, 1080}, 1.0f, true)};
    const fa::DesktopRect gone{9000, 9000, 400, 300};
    CHECK(inside(fa::tool_window_place(gone, "Side", 1.0f, two), two[0].work));
    CHECK(inside(fa::tool_window_place(gone, "Elsewhere", 1.0f, two), two[1].work));
}

TEST_CASE("a saved size follows the units of the monitor it lands on and never outgrows it") {
    // Saved at 200 % on a system whose desktop counts pixels, opened at 100 %.
    const std::vector<fa::ToolMonitor> one = {screen("Small", {0, 0, 1024, 768}, 1.0f, true)};
    const fa::DesktopRect saved{5000, 100, 1600, 1000};
    const fa::DesktopRect back = fa::tool_window_place(saved, "Big", 2.0f, one);
    CHECK(back.width == 800);
    CHECK(back.height == 500);
    const fa::DesktopRect huge{5000, 100, 100000, 100000};
    CHECK(inside(fa::tool_window_place(huge, "Big", 1.0f, one), one[0].work));
    // A file that says nothing about the size.
    const fa::DesktopRect empty = fa::tool_window_place({0, 0, 0, 0}, "", 1.0f, one);
    CHECK(empty.width > 0);
    CHECK(empty.height > 0);
    CHECK(inside(empty, one[0].work));
}

TEST_CASE("a saved size no device could draw is cut down, also when its title bar can be held") {
    const std::vector<fa::ToolMonitor> two = {screen("Left", {0, 0, 1920, 1080}, 1.0f, true),
                                              screen("Right", {1920, 0, 2560, 1440})};
    const fa::DesktopRect huge{100, 100, 1 << 24, 1 << 24};
    const fa::DesktopRect cut = fa::tool_window_place(huge, "Left", 1.0f, two);
    CHECK(cut.x == 100);
    CHECK(cut.width == 4480);
    CHECK(cut.height == 1370);  // of the two work areas
    // A desktop of monitors wider than any surface.
    const std::vector<fa::ToolMonitor> wall = {screen("A", {0, 0, 20000, 30000}, 1.0f, true)};
    const fa::DesktopRect most = fa::tool_window_place(huge, "A", 1.0f, wall);
    CHECK(most.width == 16384);
    CHECK(most.height == 16384);
    for (const float units : {std::numeric_limits<float>::quiet_NaN(), std::numeric_limits<float>::infinity(), -2.0f}) {
        const fa::DesktopRect back = fa::tool_window_place({9000, 9000, -500, -1}, "Left", units, two);
        CHECK(inside(back, two[0].work));
        CHECK(back.width > 0);
        CHECK(back.height > 0);
    }
}

TEST_CASE("without monitors a saved window is left as it is") {
    const fa::DesktopRect saved{1, 2, 3, 4};
    CHECK(fa::tool_window_place(saved, "Any", 1.0f, {}) == saved);
}

TEST_CASE("there is no other window without the app's own, and why is said") {
    std::string why;
    CHECK(fa::make_tool_window_system(&why) == nullptr);
    CHECK_FALSE(why.empty());
}
