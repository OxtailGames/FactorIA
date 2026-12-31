// What the core gives the widgets: previews, tooltips, scroll bars, groups and kinds that declare themselves.
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>

#include "fa/platform/clipboard.h"
#include "fa_test_paths.h"
#include "input_test_support.h"

using namespace fa::toolui;
using fa::Json;
using toolui_test::Window;

TEST_CASE("toolui: sizes are a part of the theme and travel through JSON") {
    const Theme theme = Theme::graphite();
    CHECK(theme.size(Size::Control) == 24.0f);
    CHECK(theme.size(Size::Bar) == 8.0f);
    Json json = theme_to_json(theme);
    CHECK(json.at("sizes").at("field") == 160.0);
    json["sizes"]["field"] = 200;
    const auto back = theme_from_json(json);
    REQUIRE_MESSAGE(back.ok(), back.error().to_string());
    CHECK(back->size(Size::Field) == 200.0f);
    json["sizes"]["feild"] = 1;
    const auto wrong = theme_from_json(json);
    REQUIRE_FALSE(wrong.ok());
    CHECK(wrong.error().to_string().find("field") != std::string::npos);
}

TEST_CASE("toolui: a preview shows a node hot, pressed or focused until the next build") {
    Window w;
    const auto two = [](Ui& ui) {
        ui.leaf("a", toolui_test::button());
        ui.leaf("b", toolui_test::button());
    };
    w.ui.begin({w.width, w.height, w.scale}, w.theme);
    w.ui.set_preview("test/a", preview::kHot | preview::kPressed);
    w.ui.set_preview("test/b", preview::kFocused);
    two(w.ui);
    w.ui.end();
    CHECK(w.at("a").hot);
    CHECK(w.at("a").pressed);
    CHECK_FALSE(w.at("a").focused);
    CHECK(w.at("b").focused);
    CHECK(w.at("b").focusVisible);
    w.build(two);
    CHECK_FALSE(w.at("a").hot);
    CHECK_FALSE(w.at("b").focused);
}

TEST_CASE("toolui: the tooltip is the reason when off, else the tooltip, else the text that was cut") {
    Window w;
    w.build([](Ui& ui) {
        NodeDesc told = toolui_test::button();
        told.tooltip = literal_text("Says more");
        ui.leaf("told", told);
        NodeDesc off = told;
        off.enabled = false;
        off.reason = literal_text("Nothing to do");
        ui.leaf("off", off);
        NodeDesc cut = toolui_test::box(40, 20);
        cut.text = literal_text("A long line that cannot fit in forty units");
        ui.leaf("cut", cut);
        ui.leaf("plain", toolui_test::box(40, 20));
    });
    const auto tip = [&](const char* id) { return w.ui.tooltip_of(fa::toolui::NodeIndex(&w.at(id) - &w.ui.node(0))); };
    CHECK(tip("told") == "Says more");
    CHECK(tip("off") == "Nothing to do");
    CHECK(tip("cut") == "A long line that cannot fit in forty units");
    CHECK(tip("plain").empty());
    CHECK(registry_node(w.at("told")).at("tooltip") == "Says more");
}

TEST_CASE("toolui: a scroll bar is dragged by its thumb and jumps to a press beside it") {
    Window w;
    const auto tall = [](Ui& ui) {
        Layout area = toolui_test::sized(100, 100);
        NodeDesc desc;
        desc.layout = area;
        desc.layout.scroll = ScrollAxis::Y;
        ui.open("s", desc);
        ui.leaf("inside", toolui_test::box(80, 400));
        ui.close();
    };
    w.build(tall);
    const fa::Rect track = scroll_track(w.at("s"), w.theme, w.scale, true);
    CHECK_RECT(track, 92, 0, 8, 100);
    const fa::Rect thumb = scroll_thumb(w.at("s"), w.theme, w.scale, true);
    CHECK_RECT(thumb, 92, 0, 8, 25);
    CHECK(scroll_track(w.at("s"), w.theme, w.scale, false).w == 0.0f);

    w.ui.feed(InputEvent::move(95, 10));
    CHECK(w.ui.feed(InputEvent::down(95, 10)).used);
    w.build(tall);
    CHECK(w.ui.scroll_offset("test/s").y == 0.0f);  // the thumb is held where it was taken
    w.ui.feed(InputEvent::move(95, 85));
    w.build(tall);
    CHECK(w.ui.scroll_offset("test/s").y == doctest::Approx(300.0f));
    w.ui.feed(InputEvent::up(95, 85));
    w.ui.feed(InputEvent::move(95, 10));
    w.build(tall);
    CHECK(w.ui.scroll_offset("test/s").y == doctest::Approx(300.0f));  // let go: nothing moves it

    w.ui.feed(InputEvent::down(95, 10, 5.0));
    w.ui.feed(InputEvent::up(95, 10, 5.0));
    w.build(tall);
    CHECK(w.ui.scroll_offset("test/s").y == doctest::Approx(0.0f));
}

TEST_CASE("toolui: Tab enters a group at its selected node when the group says so") {
    Window w;
    const auto form = [](Ui& ui) {
        ui.leaf("before", toolui_test::button());
        NodeDesc group;
        group.input.group = FocusGroup::Horizontal;
        group.input.groupAtSelected = true;
        ui.open("g", group);
        for (const char* key : {"x", "y", "z"}) {
            NodeDesc item = toolui_test::button();
            item.selected = std::string_view(key) == "y";
            ui.leaf(key, item);
        }
        ui.close();
    };
    w.build(form);
    w.ui.set_focus("test/before");
    toolui_test::key(w, UiKey::Tab);
    w.build(form);
    CHECK(w.ui.focus() == "test/g/y");
}

TEST_CASE("toolui: a kind that declares itself is built from data as the code builds it") {
    KindTable kinds = KindTable::core();
    KindSpec pair;
    pair.name = "pair";
    pair.role = Role::Group;
    pair.container = true;
    pair.doc = "Two boxes.";
    pair.declare = [](DataNode& node) {
        node.ui.open(node.key, node.common);
        node.ui.leaf("first", toolui_test::box(10, 10));
        node.all_children();
        node.ui.close();
    };
    kinds.add(pair);
    Window w;
    w.build([&](Ui& ui) {
        build_from_data(ui, Json::parse(R"({"id": "p", "kind": "pair", "props": {"tooltip": "Both"},
            "children": [{"id": "c", "kind": "spacer"}]})"),
                        kinds);
    });
    CHECK_MESSAGE(w.ui.errors().empty(), w.first_error());
    CHECK(w.at("p").fromData);
    CHECK(w.at("p").tooltip == "Both");
    CHECK(w.at("p/first").fromData);
    CHECK(w.at("p/c").fromData);
    CHECK_FALSE(w.ui.declaring_data());
}

// The tables of the pages of the widgets are the ones of the code: one that differs fails with the text to write.
TEST_CASE("toolui: the property tables in the docs of the widgets are the ones of the code") {
    std::string doc;
    for (const char* page : {"TOOLUI_WIDGETS.md", "TOOLUI_PICKERS.md"}) {
        std::ifstream in(std::filesystem::path(FA_REPO_ROOT) / "docs" / "design" / page, std::ios::binary);
        doc.append(std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>());
    }
    doc.erase(std::remove(doc.begin(), doc.end(), '\r'), doc.end());
    REQUIRE_FALSE(doc.empty());
    int widgets = 0;
    for (const std::string& name : KindTable::standard().names()) {
        if (KindTable::core().find(name)) continue;
        ++widgets;
        const KindSpec& kind = *KindTable::standard().find(name);
        std::string table = "### `" + name + "`\n\n" + kind.doc + "\n\n";
        table += "| Property | Type | Default | What it is |\n|---|---|---|---|\n";
        for (const PropSpec& prop : kind.props) {
            std::string type(prop_type_name(prop.type));
            if (prop.type == PropType::Enum) {
                type += ":";
                std::string choices(prop.choices);
                for (std::size_t from = 0; from <= choices.size();) {
                    const std::size_t bar = std::min(choices.find('|', from), choices.size());
                    type += (from == 0 ? " `" : ", `") + choices.substr(from, bar - from) + "`";
                    from = bar + 1;
                }
            }
            const std::string fallback = prop.fallback.empty() ? "none" : "`" + std::string(prop.fallback) + "`";
            table += "| `" + std::string(prop.name) + "` | " + type + " | " + fallback + " | " + std::string(prop.doc) +
                     " |\n";
        }
        CHECK_MESSAGE(doc.find(table) != std::string::npos, "TOOLUI_WIDGETS.md (or TOOLUI_PICKERS.md) must have:\n"
                                                                << table);
    }
    CHECK(widgets > 10);
}
