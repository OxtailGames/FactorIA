// The tree: ids, errors, kept state, flags and limits.
#include <string>
#include <vector>

#include "fa/toolui/dock_layout.h"
#include "fa/toolui/registry.h"
#include "fa/toolui/text_editor.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/canvas.h"
#include "fa/toolui/widgets/curves.h"
#include "fa/toolui/widgets/dock.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/node_graph.h"
#include "fa/toolui/widgets/pickers.h"
#include "fa/toolui/widgets/plot.h"
#include "fa/toolui/widgets/tabs.h"
#include "fa/toolui/widgets/text.h"
#include "fa/toolui/widgets/timeline.h"
#include "toolui_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

TEST_CASE("toolui tree: an id is the path of the keys, whatever the language") {
    Window w;
    const auto declare = [](Ui& ui) {
        ui.column("panel", {}, "toolui.close"_k);
        ui.text("a/b%c", "toolui.close"_k);
        ui.close();
    };
    w.build(declare);
    CHECK(w.at("panel").name == "Close");
    CHECK(w.at("panel/a%2Fb%25c").name == "Close");
    CHECK(w.at("panel/a%2Fb%25c").role == Role::Text);
    REQUIRE(w.strings.set_language("es"));
    w.build(declare);
    CHECK(w.at("panel/a%2Fb%25c").name == "Cerrar");
    CHECK(w.ui.nodes().size() == 3);
    CHECK(w.ui.errors().empty());
}

TEST_CASE("toolui tree: a duplicate id is an error shown on the spot that names both") {
    Window w;
    w.build([](Ui& ui) {
        ui.column("list");
        ui.text("save", literal_text("Save"));
        ui.text("save", literal_text("Save as"));
        ui.column("save");
        ui.text("inside", literal_text("dropped with its container"));
        ui.close();
        ui.text("after", literal_text("still here"));
        ui.close();
    });
    REQUIRE(w.ui.errors().size() == 2);
    const UiError& error = w.ui.errors()[0];
    CHECK(error.window == "test");
    CHECK(error.path == "test/list/save");
    CHECK(error.message.find("\"Save\"") != std::string::npos);
    CHECK(error.message.find("\"Save as\"") != std::string::npos);
    CHECK_FALSE(error.hint.empty());
    CHECK(w.at("list/save").text == "Save");
    CHECK(w.at("list/save~2").role == Role::Alert);
    CHECK(w.at("list/save~2").visible());
    CHECK(w.at("list/after").text == "still here");
    CHECK(w.ui.find("test/list/save/inside") == nullptr);
    CHECK(w.ui.find("test/list/inside") == nullptr);
}

TEST_CASE("toolui tree: widgets declared in a refused container are dropped, never a crash") {
    Window w;
    TextEditor editor;
    DockLayout layout;
    PanelRegistry panels;
    const auto declare = [&](Ui& ui) {
        ui.column("twice");
        ui.close();
        ui.column("twice");  // a duplicate id: what it holds has no node around it
        CHECK(ui.scale() == 1.0f);
        CHECK(ui.child_id("x").empty());
        button(ui, "button", {});
        checkbox(ui, "checkbox", {});
        segmented(ui, "segmented", {});
        text_field(ui, "field", {});
        number_field(ui, "number", {});
        slider(ui, "slider", {});  // it measures its track at the scale of the container it is in
        vector_field(ui, "vector", {});
        section(ui, "section", {}, [] {});
        scroll_area(ui, "scroll", {}, [] {});
        splitter(ui, "splitter", {}, [] {}, [] {});
        list(ui, "list", {});
        tree(ui, "tree", {});
        table(ui, "table", {});
        grid(ui, "grid", {});
        menu_button(ui, "menu", {});
        context_menu(ui, "context", {});
        drop_down(ui, "drop", {});
        search_box(ui, "search", {});
        color_field(ui, "color", {});
        gradient_editor(ui, "gradient", {});
        tabs(ui, "tabs", {});
        text_area(ui, "area", {});
        text_editor(ui, "editor", editor, {});
        plot(ui, "plot", {});
        canvas_view(ui, "canvas", {});
        node_graph(ui, "graph", {});
        timeline_view(ui, "timeline", {});
        curve_editor(ui, "curves", {});
        dock(ui, "dock", layout, panels, {});
        dialog(ui, "dialog", {});
        popover(ui, "popover", {}, [] {});
        sheet(ui, "sheet", {}, [] {});
        toast(ui, "toast", {});
        tooltip_layer(ui, "tooltip");
        ui.close();
        ui.text("after", literal_text("still here"));
    };
    w.build(declare);
    w.build(declare);
    CHECK(w.ui.errors().size() == 1);
    CHECK(w.at("after").text == "still here");
}

TEST_CASE("toolui tree: kept state lasts while its id is declared, then a few builds more") {
    Window w;
    w.ui.set_forget_after(3);
    const auto with = [](Ui& ui) { ui.text("field", literal_text("x")); };
    const auto without = [](Ui&) {};
    w.build(with);
    w.ui.state<int>("test/field") = 7;
    w.ui.state<std::string>("test/field") = "seven";
    w.ui.state<int>("test/kept") = 9;
    w.ui.keep("test/kept");
    for (int i = 0; i < 5; ++i) w.build(with);
    CHECK(w.ui.state<int>("test/field") == 7);
    CHECK(w.ui.state<std::string>("test/field") == "seven");
    w.build(without);
    w.build(without);
    CHECK(w.ui.has_state("test/field"));
    w.build(without);
    CHECK_FALSE(w.ui.has_state("test/field"));
    CHECK(w.ui.state<int>("test/field") == 0);
    for (int i = 0; i < 10; ++i) w.build(without);
    CHECK(w.ui.state<int>("test/kept") == 9);
    w.ui.keep("test/kept", false);
    for (int i = 0; i < 4; ++i) w.build(without);
    CHECK_FALSE(w.ui.has_state("test/kept"));
}

TEST_CASE("toolui tree: off and hidden pass to what is inside, with the reason") {
    Window w;
    w.ui.set_focus("test/panel/b");
    w.ui.set_hot("test/panel/a");
    w.ui.set_pressed("test/panel/a");
    w.build([](Ui& ui) {
        NodeDesc off;
        off.enabled = false;
        off.reason = literal_text("No project is open.");
        ui.open("panel", off);
        ui.text("a", literal_text("a"));
        ui.text("b", literal_text("b"));
        ui.close();
        NodeDesc hidden;
        hidden.shown = false;
        ui.open("gone", hidden);
        ui.text("c", literal_text("c"));
        ui.close();
    });
    CHECK_FALSE(w.at("panel/a").enabled);
    CHECK(w.at("panel/a").reason == "No project is open.");
    CHECK(w.at("panel/a").hot);
    CHECK(w.at("panel/a").pressed);
    CHECK(w.at("panel/b").focused);
    CHECK_FALSE(w.at("panel/a").focused);
    CHECK_FALSE(w.at("gone/c").shown);
    CHECK_FALSE(w.at("gone/c").visible());
    CHECK(w.at("gone/c").order == kNotPainted);
}

TEST_CASE("toolui tree: overlays are drawn above the content, on their own layer") {
    Window w;
    w.build([](Ui& ui) {
        ui.overlay("menu", {}, sized(50, 20));
        ui.text("item", literal_text("item"));
        ui.close();
        ui.text("under", literal_text("under"));
    });
    CHECK(w.at("menu").layer == 1);
    CHECK(w.at("menu/item").layer == 1);
    CHECK(w.at("under").layer == 0);
    CHECK(w.at("menu").order > w.at("under").order);
    CHECK(w.at("menu/item").order > w.at("menu").order);
    std::uint32_t last = 0;
    for (const NodeIndex i : w.ui.paint_order()) {
        CHECK(w.ui.node(i).order >= last);
        last = w.ui.node(i).order;
    }
}

TEST_CASE("toolui tree: what is not closed, closed twice or keyed wrong is an error, never a crash") {
    Window w;
    w.build([](Ui& ui) { ui.close(); });
    CHECK(w.ui.errors().size() == 1);
    w.build([](Ui& ui) {
        ui.column("a");
        ui.column("b");
    });
    REQUIRE(w.ui.errors().size() == 1);
    CHECK(w.ui.errors()[0].message.find("2 container") != std::string::npos);
    w.build([](Ui& ui) {
        ui.text("", literal_text("no key"));
        ui.text(std::string(kMaxKeyBytes + 1, 'k'), literal_text("long key"));
        ui.error("broken", "it cannot be shown", "Fix it.", "/a/b");
        ui.text("ok", literal_text("ok"));
    });
    REQUIRE(w.ui.errors().size() == 3);
    CHECK(w.ui.errors()[2].pointer == "/a/b");
    CHECK(w.ui.errors()[2].to_string().find("(hint: Fix it.)") != std::string::npos);
    CHECK(w.at("#0").role == Role::Alert);
    CHECK(w.at("#1").role == Role::Alert);
    CHECK(w.at("broken").text == "it cannot be shown. Fix it.");
    CHECK(w.at("ok").text == "ok");
    // Outside a build nothing happens.
    CHECK(w.ui.leaf("late", {}) == kNoNode);
    w.ui.close();
    w.ui.end();
}

TEST_CASE("toolui tree: thousands of errors are counted, the first hundred shown") {
    Window w;
    w.build([](Ui& ui) {
        for (int i = 0; i < 15000; ++i) ui.leaf("same", box(1, 1));
        ui.leaf("other", box(1, 1));
    });
    CHECK(w.ui.error_count() == 14999);
    CHECK(w.ui.errors().size() == kMaxErrors);
    CHECK(w.ui.nodes().size() == kMaxErrors + 3);  // the window, the first "same", "other" and the errors
}

TEST_CASE("toolui tree: past the depth limit there is one error where it was reached") {
    Window w;
    w.build([](Ui& ui) {
        for (int i = 0; i < kMaxDepth + 10; ++i) ui.column("d");
        for (int i = 0; i < kMaxDepth + 10; ++i) ui.close();
        ui.text("after", literal_text("after"));
    });
    CHECK(w.ui.error_count() == 1);
    CHECK(w.first_error().find("deeper than 64") != std::string::npos);
    CHECK(w.at("after").text == "after");
    int deepest = 0;
    for (const Node& n : w.ui.nodes()) deepest = std::max(deepest, n.depth);
    CHECK(deepest == kMaxDepth + 1);  // the error node stands under the last level
}

TEST_CASE("toolui tree: past the node limit the rest is dropped with one error") {
    Window w;
    w.build([](Ui& ui) {
        for (int i = 0; i < int(kMaxNodes) + 5000; ++i) ui.leaf(std::to_string(i), box(1, 1));
    });
    CHECK(w.ui.nodes().size() == kMaxNodes);
    CHECK(w.ui.full());
    CHECK(w.ui.error_count() == 1);
    CHECK(w.first_error().find("20000 nodes") != std::string::npos);
    w.build([](Ui& ui) { ui.leaf("one", box(1, 1)); });
    CHECK_FALSE(w.ui.full());
    CHECK(w.ui.errors().empty());
}

TEST_CASE("toolui tree: past the text limit there is an error, not a copy of the text") {
    Window w;
    w.build([](Ui& ui) {
        ui.text("big", literal_text(std::string(kMaxTextBytes + 1, 'a')));
        NodeDesc held;
        held.value = {{"rows", std::string(kMaxTextBytes + 1, 'b')}};
        ui.leaf("value", held);
        ui.text("small", literal_text("small"));
    });
    CHECK(w.at("big").role == Role::Alert);
    CHECK(w.at("small").text == "small");
    CHECK(w.ui.error_count() == 1);
    CHECK(w.first_error().find("bytes of text") != std::string::npos);
}

TEST_CASE("toolui tree: values are kept as JSON that can always be written") {
    Window w;
    w.build([](Ui& ui) {
        NodeDesc d;
        d.value = {{"a", std::numeric_limits<double>::infinity()}, {"b", std::string("\xff")}, {"c", {{{{{{1}}}}}}}};
        ui.leaf("v", d);
    });
    CHECK(w.at("v").value["a"].is_null());
    CHECK_NOTHROW(w.at("v").value.dump());
}

TEST_CASE("toolui tree: a text that is too long only once translated is taken out, its siblings stay linked") {
    Window w;
    REQUIRE(w.strings.set_language("pseudo"));
    const std::string big(800000, 'x');
    w.build([&](Ui& ui) {
        ui.leaf("a", box(1, 1));
        ui.leaf("b", box(1, 1));
        for (const char* key : {"c", "d"}) ui.text(key, Text::localized(Json{{"en", big}}));
        ui.leaf("e", box(1, 1));
    });
    std::vector<std::string> children;
    for (NodeIndex c = w.ui.node(0).firstChild; c != kNoNode; c = w.ui.node(c).nextSibling)
        children.emplace_back(w.ui.node(c).id);
    CHECK(children == std::vector<std::string>{"test/a", "test/b", "test/c", "test/e"});
    CHECK(w.ui.node(w.ui.node(0).firstChild).id == "test/a");
    CHECK(w.ui.error_count() == 1);
}
