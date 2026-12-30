// The input method of the editor's text fields: what it composes and types reaches the field that has the keyboard,
// and the method follows that field. No window: the test types into the bridge's sink.
#include <string>

#include "../../toolui/tests/widgets_test_support.h"
#include "doctest.h"
#include "fa/platform/ime.h"
#include "fa/platform/input.h"
#include "text_input_bridge.h"

using namespace fa;
using namespace fa::editor;

TEST_CASE("text input bridge: the input method follows the field and types into it") {
    ime_reset_state();
    std::string title, pass;
    toolui_test::Stage stage{[&](toolui::Ui& ui) {
        toolui::TextFieldProps plain;
        plain.value = title;
        title = toolui::text_field(ui, "title", plain).value;
        toolui::TextFieldProps hidden;
        hidden.value = pass;
        hidden.password = true;
        pass = toolui::text_field(ui, "pass", hidden).value;
    }};
    {
        TextInputBridge bridge;
        double now = 0.0;
        const auto pump = [&] {
            bridge.pump(stage.ui, now += 0.1);
            stage.frame();
        };
        pump();
        CHECK_FALSE(ime_platform_state().enabled);  // no field has the keyboard

        stage.focus("title");
        stage.ui.set_caret_rect({10, 20, 1, 16});
        bridge.pump(stage.ui, now += 0.1);
        CHECK(ime_platform_state().enabled);
        CHECK(ime_platform_state().caretRect.y == 20.0f);
        CHECK(ime_platform_state().caretRect.h == 16.0f);

        bridge.sink().on_composition_update(U"ni", 2, 0);
        pump();
        CHECK(stage.ui.composition().text == "ni");
        CHECK(title.empty());  // still being composed
        bridge.sink().on_composition_commit(U"\u4f60");
        pump();
        CHECK(stage.ui.composition().text.empty());
        CHECK(title == "\xe4\xbd\xa0");
        CHECK(ime_tool_state().cancels == 0);  // the method ended it itself

        bridge.sink().on_text('a');  // the emoji picker and dictation type with nothing composed
        pump();
        CHECK(title == "\xe4\xbd\xa0"
                       "a");

        // The keyboard going elsewhere ends the composition: the field keeps it and the method is told to drop it.
        bridge.sink().on_composition_update(U"zz", 2, 0);
        pump();
        stage.focus("pass");
        pump();
        CHECK(ime_tool_state().cancels == 1);
        CHECK_FALSE(bridge.sink().composing());
        CHECK(title == "\xe4\xbd\xa0"
                       "azz");
        CHECK(stage.ui.text_input().secret);
        CHECK_FALSE(ime_platform_state().enabled);  // a password

        stage.focus("title");
        pump();
        CHECK_FALSE(stage.ui.text_input().secret);
        CHECK(ime_platform_state().enabled);

        // So does the window losing the keyboard halfway through a word.
        bridge.sink().on_composition_update(U"yy", 2, 0);
        pump();
        stage.ui.feed(toolui::InputEvent::window_focus(false, now));
        pump();
        CHECK(ime_tool_state().cancels == 2);
        CHECK(title == "yy");  // over the whole text, which the field selected when it got the keyboard
    }
    CHECK_FALSE(ime_platform_state().enabled);  // given back
    ime_reset_state();
}
