// The tree from data: the same nodes as from code, the property tables and what is said about a wrong tree.
#include <set>
#include <string>

#include "toolui_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

Json tree(const char* text) { return parse_json_lenient(text); }

}  // namespace

TEST_CASE("toolui data: a tree from data is the tree the code declares") {
    Window code;
    code.build([](Ui& ui) {
        Layout column;
        column.gap = Space::X8;
        column.padding(Space::X12);
        ui.column("panel", column, literal_text("Models"));
        ui.text("title", literal_text("Models"), [] {
            TextLook look;
            look.font = FontStep::Title;
            look.bold = true;
            return look;
        }());
        Layout row;
        row.gap = Space::X4;
        ui.row("bar", row);
        ui.spacer("push");
        ui.text("count", literal_text("3 models"));
        ui.close();
        ui.close();
    });
    Window data;
    data.build([](Ui& ui) {
        build_from_data(ui, tree(R"({"kind": "column", "id": "panel", "name": "Models",
            "props": {"gap": 8, "padding": 12}, "children": [
              {"kind": "text", "id": "title", "props": {"text": "Models", "font": "title", "bold": true}},
              {"kind": "row", "id": "bar", "props": {"gap": 4}, "children": [
                {"kind": "spacer", "id": "push"},
                {"kind": "text", "id": "count", "props": {"text": "3 models"}}]}]})"));
    });
    CHECK(data.first_error() == "");
    CHECK(registry_json(data.ui).dump() == registry_json(code.ui).dump());
    REQUIRE(data.ui.nodes().size() == code.ui.nodes().size());
    for (std::size_t i = 0; i < data.ui.nodes().size(); ++i) {
        const Node& a = data.ui.nodes()[i];
        const Node& b = code.ui.nodes()[i];
        CHECK(a.id == b.id);
        CHECK(a.kind == b.kind);
        CHECK_RECT(a.rect, b.rect.x, b.rect.y, b.rect.w, b.rect.h);
    }
}

TEST_CASE("toolui data: a wrong node is one error node in its place, with a pointer and a suggestion") {
    struct Case {
        const char* node;
        const char* pointer;
        const char* said;
    };
    const Case cases[] = {
        {R"({"kind": "colum", "id": "bad"})", "/children/1/kind", "column"},
        {R"({"kind": "row", "id": "bad", "props": {"gapp": 4}})", "/children/1/props/gapp", "gap"},
        {R"({"kind": "row", "id": "bad", "props": {"gap": 5}})", "/children/1/props/gap", "0, 2, 4, 6, 8"},
        {R"({"kind": "row", "id": "bad", "props": {"gap": "4"}})", "/children/1/props/gap", "a number"},
        {R"({"kind": "row", "id": "bad", "props": {"width": -3}})", "/children/1/props/width", "from 0 to"},
        {R"({"kind": "row", "id": "bad", "props": {"align": "centre"}})", "/children/1/props/align", "center"},
        {R"({"kind": "row", "id": "bad", "props": {"wrap": 1}})", "/children/1/props/wrap", "true or false"},
        {R"({"kind": "row", "id": "bad", "props": []})", "/children/1/props", "object"},
        {R"({"kind": "row", "id": "bad", "children": {}})", "/children/1/children", "list"},
        {R"({"kind": "text", "id": "bad", "children": []})", "/children/1/children", "no children"},
        {R"({"kind": "text", "id": "bad", "props": {"text": 4}})", "/children/1/props/text", "a text"},
        {R"({"kind": "text", "id": "bad", "props": {"text": {"es": "x"}}})", "/children/1/props/text", "\"en\""},
        {R"({"kind": "text", "id": "bad", "props": {"maxLines": 1.5}})", "/children/1/props/maxLines", "whole number"},
        {R"({"kind": "text", "id": "bad", "name": []})", "/children/1/name", "a text"},
        {R"({"kind": "text", "id": "bad", "prop": {}})", "/children/1/prop", "props"},
        {R"({"id": "bad"})", "/children/1/kind", "kind"},
    };
    for (const Case& c : cases) {
        CAPTURE(c.node);
        Window w;
        Json root = tree(R"({"kind": "column", "id": "c", "children": [
            {"kind": "text", "id": "before", "props": {"text": "before"}}, null,
            {"kind": "text", "id": "after", "props": {"text": "after"}}]})");
        root["children"][1] = tree(c.node);
        w.build([&](Ui& ui) { build_from_data(ui, root); });
        REQUIRE(w.ui.errors().size() == 1);
        const UiError& error = w.ui.errors()[0];
        CHECK(error.pointer == c.pointer);
        CHECK_MESSAGE((error.message + " " + error.hint).find(c.said) != std::string::npos, error.to_string());
        CHECK(error.window == "test");
        CHECK(error.path == "test/c/bad");
        CHECK(w.at("c/bad").role == Role::Alert);
        CHECK(w.at("c/before").text == "before");
        CHECK(w.at("c/after").text == "after");
        CHECK(w.at("c/after").rect.y > w.at("c/bad").rect.y);
    }
}

TEST_CASE("toolui data: a node without an id or that is not an object is named by its place") {
    Window w;
    w.build([](Ui& ui) {
        build_from_data(ui, tree(R"({"kind": "column", "id": "c", "children": [7, {"kind": "text"},
            {"kind": "text", "id": "twice"}, {"kind": "text", "id": "twice"}]})"));
    });
    REQUIRE(w.ui.errors().size() == 3);
    CHECK(w.ui.errors()[0].path == "test/c/#0");
    CHECK(w.ui.errors()[1].pointer == "/children/1/id");
    CHECK(w.ui.errors()[2].message.find("duplicate id") != std::string::npos);
    CHECK(w.ui.errors()[2].path == "test/c/twice");
}

TEST_CASE("toolui data: texts by language follow the language; ids do not change") {
    Window w;
    const Json root = tree(R"({"kind": "text", "id": "t", "props": {"text": {"en": "Play", "es": "Jugar"}}})");
    w.build([&](Ui& ui) { build_from_data(ui, root); });
    CHECK(w.at("t").name == "Play");
    REQUIRE(w.strings.set_language("es"));
    w.build([&](Ui& ui) { build_from_data(ui, root); });
    CHECK(w.at("t").name == "Jugar");
}

TEST_CASE("toolui data: every kind and property is described, and the table is what validates") {
    const Json described = KindTable::core().describe();
    REQUIRE(described.size() == 6);
    for (const Json& kind : described) {
        CAPTURE(kind.value("kind", ""));
        CHECK_FALSE(kind.value("doc", "").empty());
        std::set<std::string> names;
        for (const Json& prop : kind["props"]) {
            CAPTURE(prop.value("name", ""));
            CHECK(names.insert(prop.value("name", "")).second);
            CHECK_FALSE(prop.value("doc", "").empty());
            CHECK_FALSE(prop.value("type", "").empty());
        }
        // Each default the table states is one it accepts.
        Window w;
        Json node = {{"kind", kind["kind"]}, {"id", "n"}, {"props", Json::object()}};
        for (const Json& prop : kind["props"])
            if (prop.contains("default")) node["props"][prop["name"].get<std::string>()] = prop["default"];
        w.build([&](Ui& ui) { build_from_data(ui, node); });
        CHECK(w.first_error() == "");
    }
}

TEST_CASE("toolui data: an added kind is validated and built like the others") {
    KindTable kinds = KindTable::core();
    KindSpec chip;
    chip.name = "chip";
    chip.role = Role::Button;
    chip.doc = "A test kind.";
    chip.props = {{"count", PropType::Integer, 0, 9, "", "0", "A count."}};
    chip.apply = [](const Props& props, NodeDesc& desc) {
        desc.value = props.value("count", 0);
        desc.layout.width = 20;
        desc.layout.height = 20;
    };
    kinds.add(chip);
    Window w;
    w.build([&](Ui& ui) {
        build_from_data(ui, tree(R"({"kind": "chip", "id": "c", "name": "Chip", "props": {"count": 3}})"), kinds);
    });
    CHECK(w.first_error() == "");
    CHECK(w.at("c").role == Role::Button);
    CHECK(w.at("c").value == 3);
    w.build(
        [&](Ui& ui) { build_from_data(ui, tree(R"({"kind": "chip", "id": "c", "props": {"count": 99}})"), kinds); });
    CHECK(w.at("c").role == Role::Alert);
}

TEST_CASE("toolui data: a hostile tree meets the limits") {
    SUBCASE("deep") {
        Json root = {{"kind", "text"}, {"id", "leaf"}};
        for (int i = 0; i < 500; ++i) root = {{"kind", "column"}, {"id", "c"}, {"children", Json::array({root})}};
        Window w;
        w.build([&](Ui& ui) { build_from_data(ui, root); });
        CHECK(w.ui.error_count() == 1);
        CHECK(w.first_error().find("deeper") != std::string::npos);
    }
    SUBCASE("wide") {
        Json children = Json::array();
        for (int i = 0; i < 40000; ++i) children.push_back({{"kind", "spacer"}, {"id", std::to_string(i)}});
        const Json root = {{"kind", "column"}, {"id", "c"}, {"children", std::move(children)}};
        Window w;
        w.build([&](Ui& ui) { build_from_data(ui, root); });
        CHECK(w.ui.nodes().size() == kMaxNodes);
        CHECK(w.ui.error_count() == 1);
    }
    SUBCASE("long texts") {
        const Json root = {{"kind", "text"}, {"id", "t"}, {"props", {{"text", std::string(2 << 20, 'x')}}}};
        Window w;
        w.build([&](Ui& ui) { build_from_data(ui, root); });
        CHECK(w.at("t").role == Role::Alert);
        CHECK(w.at("t").text.size() < 1024);
    }
    SUBCASE("many errors") {
        Json children = Json::array();
        for (int i = 0; i < 500; ++i) children.push_back(i);
        const Json root = {{"kind", "column"}, {"id", "c"}, {"children", std::move(children)}};
        Window w;
        w.build([&](Ui& ui) { build_from_data(ui, root); });
        CHECK(w.ui.errors().size() == kMaxErrors);
        CHECK(w.ui.error_count() == 500);
    }
}

TEST_CASE("toolui data: a kind may give a common property another type") {
    KindTable kinds = KindTable::core();
    KindSpec chip;
    chip.name = "chip";
    chip.props = {{"selected", PropType::String, 0, 0, "", "", "Which one is chosen."}};
    chip.apply = [](const Props& props, NodeDesc& desc) {
        if (props.contains("selected")) desc.value = props["selected"];
    };
    kinds.add(chip);
    Window w;
    const Json data = tree(R"({"kind": "chip", "id": "c", "props": {"selected": "left", "width": 40}})");
    CHECK_NOTHROW(w.build([&](Ui& ui) { build_from_data(ui, data, kinds); }));
    CHECK(w.ui.errors().empty());
    CHECK(w.at("c").value == "left");
    CHECK_FALSE(w.at("c").selected);
    // A spacer has a `grow` of its own: what is given still counts.
    w.build([&](Ui& ui) {
        build_from_data(ui, tree(R"({"kind": "row", "id": "r", "children": [
            {"kind": "spacer", "id": "a", "props": {"grow": 3}}, {"kind": "spacer", "id": "b"}]})"));
    });
    CHECK(w.at("r/a").rect.w == 600);
    CHECK(w.at("r/b").rect.w == 200);
}

TEST_CASE("toolui data: every error of a hostile tree is valid UTF-8 and points at the whole key") {
    // One byte and then two-byte letters, so that a cut at an even count of bytes falls inside a letter.
    std::string accents = "x";
    for (int i = 0; i < 100; ++i) accents += "é";
    const std::string broken = std::string("\xC3\x28\xFF") + accents;
    Json children = Json::array();
    children.push_back({{"kind", accents}, {"id", "a"}});
    children.push_back({{"kind", "text"}, {"id", "b"}, {accents, 1}});
    children.push_back({{"kind", "text"}, {"id", "c"}, {"props", {{accents + "/~", 1}}}});
    children.push_back({{"kind", "text"}, {"id", "d"}, {"props", {{"font", accents}}}});
    children.push_back({{"kind", broken}, {"id", broken.substr(0, 100)}});
    children.push_back({{"kind", "text"}, {"id", "e"}, {"props", {{broken, 1}}}});
    children.push_back({{"kind", "text"}, {"id", "f"}, {broken, 1}});
    children.push_back({{"kind", "text"}, {"id", "f"}, {"name", broken}});
    children.push_back({{"kind", "text"}, {"id", "f"}, {"name", broken}});
    Window w;
    w.build([&](Ui& ui) {
        build_from_data(ui, Json{{"kind", "column"}, {"id", "root"}, {"children", children}});
        ui.error(broken, broken, broken, broken);
    });
    REQUIRE(w.ui.errors().size() >= 9);
    for (const UiError& error : w.ui.errors()) {
        CAPTURE(error.pointer);
        const Json out = {{"window", error.window},   {"path", error.path}, {"pointer", error.pointer},
                          {"message", error.message}, {"hint", error.hint}, {"text", error.to_string()}};
        CHECK_NOTHROW(out.dump());
    }
    CHECK_NOTHROW(registry_json(w.ui).dump());
    CHECK(w.ui.errors()[1].pointer == "/children/1/" + accents);
    CHECK(w.ui.errors()[2].pointer == "/children/2/props/" + accents + "~1~0");
}

TEST_CASE("toolui data: a list given its count asks for the rows in sight and no more") {
    Window w;
    w.height = 240;
    Json root = tree(R"({"kind": "column", "id": "c", "children": [
        {"kind": "list", "id": "rows", "name": "Rows",
         "props": {"count": 100000, "items": [], "width": 200, "height": 240}}]})");
    int revision = 1;
    const auto frame = [&] { w.build([&](Ui& ui) { build_from_data(ui, root, KindTable::standard(), revision); }); };
    const auto ranges = [&] {
        std::vector<Json> out;
        for (const UiEvent& event : w.ui.take_events())
            if (event.event == "range" && event.id == "test/c/rows") out.push_back(event.value);
        return out;
    };
    std::vector<Json> asked;
    for (int i = 0; i < 3; ++i) {  // events are those of the build before: read after each
        frame();
        for (Json& value : ranges()) asked.push_back(std::move(value));
    }
    REQUIRE(asked.size() == 1);
    CHECK(asked[0].value("first", -1) == 0);
    CHECK(asked[0].value("count", -1) >= 10);
    CHECK(asked[0].value("count", -1) <= 1000);
    frame();
    CHECK(ranges().empty());  // the same rows are not asked for again
    CHECK(w.ui.nodes().size() < 60);

    Json items = Json::array();
    const int given = asked[0].value("count", 0);
    for (int i = 0; i < given; ++i) items.push_back("name " + std::to_string(i));
    root["children"][0]["props"]["items"] = items;
    root["children"][0]["props"]["first"] = 0;
    revision = 2;
    frame();
    frame();
    CHECK(ranges().empty());  // what is in sight is held
    CHECK(w.first_error() == "");

    // A host with fewer rows than were asked for is asked once, not for ever.
    root["children"][0]["props"]["count"] = 50'000;
    root["children"][0]["props"]["items"] = Json::array();
    revision = 3;
    std::vector<Json> again;
    for (int i = 0; i < 3; ++i) {
        frame();
        for (Json& value : ranges()) again.push_back(std::move(value));
    }
    REQUIRE(again.size() == 1);
    for (int answer = 0; answer < 3; ++answer) {
        root["children"][0]["props"]["items"] = Json::array({"only", "these"});
        root["children"][0]["props"]["first"] = again[0].value("first", 0);
        ++revision;
        frame();
        frame();
        CHECK(ranges().empty());
    }
}
