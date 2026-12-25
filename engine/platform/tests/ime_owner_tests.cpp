// The IME's two clients (fa/platform/ime.h): a tool that attaches owns the platform's input method, and the game's calls are
// only recorded until it detaches. No window: what the platform was told is read back with ime_platform_state().
#include <doctest.h>

#include <string>

#include "fa/platform/ime.h"
#include "fa/platform/input.h"

using namespace fa;

namespace {

struct Heard final : InputObserver {
    int compositions = 0;
    std::u32string text;
    void observe_text(std::uint32_t c) override { text.push_back(char32_t(c)); }
    void observe_composition() override { ++compositions; }
};

}  // namespace

TEST_CASE("ime owner: an attached tool is the one the platform follows") {
    ime_reset_state();
    Input sink;

    ime_tool_set_enabled(true);  // no tool attached: nothing
    CHECK_FALSE(ime_tool_state().enabled);
    ime_set_enabled(true);
    ime_set_caret_rect(Rect{1, 2, 3, 4});
    CHECK(ime_platform_state().enabled);
    CHECK(ime_platform_state().caretRect.x == 1.0f);

    ime_tool_attach(&sink);
    CHECK_FALSE(ime_platform_state().enabled);  // the game's composition is over
    CHECK(ime_state().enabled);                 // and what it asked for is still known

    ime_set_caret_rect(Rect{5, 6, 7, 8});
    CHECK(ime_state().caretRect.x == 5.0f);
    CHECK_FALSE(ime_platform_state().enabled);

    ime_tool_set_caret_rect(Rect{9, 9, 9, 9});  // not enabled yet: ignored
    CHECK_FALSE(ime_tool_state().enabled);
    ime_tool_set_enabled(true);
    ime_tool_set_caret_rect(Rect{10, 20, 1, 16});
    CHECK(ime_platform_state().enabled);
    CHECK(ime_platform_state().caretRect.x == 10.0f);

    ime_set_enabled(false);  // the game's field loses the focus: the tool's stays
    ime_cancel();
    CHECK(ime_platform_state().enabled);
    CHECK(ime_platform_state().cancels == 0);
    ime_tool_cancel();
    CHECK(ime_platform_state().cancels == 1);

    ime_tool_attach(nullptr);
    CHECK_FALSE(ime_platform_state().enabled);
    ime_set_enabled(true);
    CHECK(ime_platform_state().enabled);  // the game's calls reach the platform again
    ime_set_enabled(false);
    ime_reset_state();
}

TEST_CASE("ime owner: an observer on the sink hears what is composed and typed") {
    Input sink;
    Heard heard;
    sink.set_observer(&heard);

    sink.on_composition_cancel();  // nothing to end
    CHECK(heard.compositions == 0);
    sink.on_composition_update(U"ni", 2, 0);
    CHECK(heard.compositions == 1);
    sink.on_composition_commit(U"\u4f60");
    CHECK(heard.compositions == 2);
    CHECK(heard.text == U"\u4f60");
    sink.on_text(U'a');
    CHECK(heard.text == U"\u4f60a");
    CHECK(sink.text_input() == U"\u4f60a");
    sink.set_observer(nullptr);
}
