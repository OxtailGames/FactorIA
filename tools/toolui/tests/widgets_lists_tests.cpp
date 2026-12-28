#include <algorithm>
#include <cstddef>
#include <cmath>
#include <cstdlib>
#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <set>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/perf.h"
#include "fa/platform/clipboard.h"
#include "fa/toolui/paint.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/lists.h"
#include "widgets_test_support.h"

using namespace fa::toolui;
using toolui_test::edits;
using toolui_test::Stage;

namespace {

VectorModel numbered(int n) {
    VectorModel model;
    for (int i = 0; i < n; ++i) model.items.push_back({"k" + std::to_string(i), "Row " + std::to_string(i), {}});
    return model;
}

// A list 200 wide and 240 high: ten rows of 24.
struct Listed {
    VectorModel model;
    Selection selection;
    ListProps props;
    ListResult last;
    Stage stage;

    explicit Listed(int rows, const std::function<void(ListProps&)>& set = {})
        : model(numbered(rows)), stage([this](Ui& ui) {
              ListResult r = list(ui, "l", props);
              if (r.activated || !r.remove.empty() || r.context || r.renamed || r.dropped || r.changed) last = r;
              rows_declared = r.declared;
          }) {
        props.name = literal_text("Things");
        props.model = &model;
        props.selection = &selection;
        props.layout = toolui_test::sized(200, 240);
        if (set) set(props);
        stage.frame();
        stage.frame();
    }
    std::size_t rows_declared = 0;

    static std::string row(const std::string& key) { return "l/view/rows/" + key; }
    bool shows(const std::string& key) {
        const Node* n = stage.ui.find("test/" + row(key));
        return n && n->visible();
    }
    void click(const std::string& key, std::uint8_t mods = 0) {
        const fa::Vec2 at = toolui_test::middle(stage, row(key));
        stage.ui.feed(InputEvent::move(at.x, at.y));
        stage.ui.feed(InputEvent::down(at.x, at.y, time, PointerButton::Primary, mods));
        stage.ui.feed(InputEvent::up(at.x, at.y, time, PointerButton::Primary, mods));
        time += 1.0;
        stage.frame();
        stage.frame();
    }
    void press(UiKey k, std::uint8_t mods = 0) {
        stage.press(k, mods);
        stage.frame();
    }
    std::string chosen() const {
        std::string out;
        for (const std::string& k : selection.keys) out += (out.empty() ? "" : " ") + k;
        return out;
    }
    double time = 1.0;
};

}  // namespace

TEST_CASE("list: 100,000 rows declare only the ones seen") {
    Listed l(100000);
    CHECK(l.stage.ui.errors().empty());
    CHECK(l.rows_declared <= 13);
    CHECK(l.stage.ui.nodes().size() < 60);
    CHECK(l.shows("k0"));
    CHECK_FALSE(l.shows("k100"));

    // The wheel moves it, and the number of nodes stays.
    const fa::Vec2 at = toolui_test::middle(l.stage, "l/view/rows");
    for (int i = 0; i < 50; ++i) {
        l.stage.ui.feed(InputEvent::wheel(at.x, at.y, 0, 3));
        l.stage.frame();
    }
    CHECK(l.shows("k250"));  // 50 * 3 notches * 40 = 6000 = 250 rows
    CHECK(l.rows_declared <= 13);
    CHECK(l.stage.ui.nodes().size() < 60);

    // To the end by keyboard: the last row is all of it in view.
    l.stage.focus("l");
    l.press(UiKey::End);
    CHECK(l.selection.cursor == "k99999");
    CHECK(l.shows("k99999"));
    const Node& last = l.stage.at(Listed::row("k99999"));
    const Node& rows = l.stage.at("l/view/rows");
    CHECK(last.rect.y + last.rect.h == doctest::Approx(rows.rect.y + rows.rect.h).epsilon(0.002));
    l.press(UiKey::Home);
    CHECK(l.shows("k0"));
    CHECK(l.chosen() == "k0");
}

TEST_CASE("list: with a row of the host over it, Home and Up on the first row go to it instead") {
    int left = 0;
    Listed l(5, [&](ListProps& props) { props.above = [&left] { ++left; }; });
    l.click("k2");
    l.press(UiKey::Up);
    CHECK(left == 0);
    CHECK(l.selection.cursor == "k1");
    l.press(UiKey::Up);
    l.press(UiKey::Up);
    CHECK(left == 1);
    CHECK(l.selection.cursor == "k0");
    l.press(UiKey::Home);
    CHECK(left == 2);
}

TEST_CASE("list: the pointer selects one, ranges and toggles, and the empty space clears") {
    Listed l(5);
    l.click("k1");
    CHECK(l.chosen() == "k1");
    CHECK(l.last.changed);
    l.click("k3", mods::kShift);
    CHECK(l.chosen() == "k1 k2 k3");
    l.click("k2", l.stage.mod());
    CHECK(l.chosen() == "k1 k3");
    l.click("k4", l.stage.mod());
    CHECK(l.chosen() == "k1 k3 k4");
    l.click("k0");
    CHECK(l.chosen() == "k0");
    // Below the last row.
    const Node& rows = l.stage.at("l/view/rows");
    const fa::Vec2 below{rows.rect.x + 10, rows.rect.y + rows.rect.h - 5};
    l.stage.ui.feed(InputEvent::down(below.x, below.y, l.time));
    l.stage.ui.feed(InputEvent::up(below.x, below.y, l.time));
    l.stage.frame();
    CHECK(l.chosen().empty());
}

TEST_CASE("list: single selection takes no range and no toggle") {
    Listed l(5, [](ListProps& p) { p.multiple = false; });
    l.click("k1");
    l.click("k3", mods::kShift);
    CHECK(l.chosen() == "k3");
    l.click("k4", l.stage.mod());
    CHECK(l.chosen() == "k4");
    l.stage.focus("l");
    l.press(UiKey::A, l.stage.mod());
    CHECK(l.chosen() == "k4");
}

TEST_CASE("list: the keyboard alone moves, ranges, activates, deletes and finds") {
    Listed l(30);
    l.stage.focus("l");
    l.press(UiKey::Down);
    CHECK(l.chosen() == "k0");
    l.press(UiKey::Down);
    l.press(UiKey::Down, mods::kShift);
    l.press(UiKey::Down, mods::kShift);
    CHECK(l.chosen() == "k1 k2 k3");
    l.press(UiKey::Up, mods::kShift);
    CHECK(l.chosen() == "k1 k2");
    // The cursor alone, then Space toggles.
    l.press(UiKey::Down, l.stage.mod());
    l.press(UiKey::Down, l.stage.mod());
    CHECK(l.chosen() == "k1 k2");
    CHECK(l.selection.cursor == "k4");
    l.press(UiKey::Space);
    CHECK(l.chosen() == "k1 k2 k4");
    l.press(UiKey::Enter);
    CHECK(l.last.activated == std::optional<std::string>("k4"));
    l.last = {};
    l.press(UiKey::Delete);
    CHECK(l.last.remove == std::vector<std::string>{"k1", "k2", "k4"});

    l.press(UiKey::PageDown);
    CHECK(l.selection.cursor == "k13");
    CHECK(l.shows("k13"));
    l.press(UiKey::A, l.stage.mod());
    CHECK(l.selection.keys.size() == 30);

    l.press(UiKey::Home);
    l.stage.type("row 2");
    CHECK(l.selection.cursor == "k2");
    l.stage.type("7");
    CHECK(l.selection.cursor == "k27");
    CHECK(l.shows("k27"));
}

TEST_CASE("list: the same letter goes through the rows that start with it") {
    VectorModel model({{"a", "apple", {}}, {"b", "banana", {}}, {"c", "Avocado", {}}, {"d", "cherry", {}}});
    Selection selection;
    Stage s([&](Ui& ui) { list(ui, "l", {.name = literal_text("Fruit"), .model = &model, .selection = &selection}); });
    s.focus("l");
    s.type("a");
    CHECK(selection.cursor == "a");
    s.type("a");
    CHECK(selection.cursor == "c");
    s.type("a");
    CHECK(selection.cursor == "a");
}

TEST_CASE("list: typeToFind off leaves the selection where it was") {
    VectorModel model({{"a", "apple", {}}, {"b", "banana", {}}});
    Selection selection;
    Stage s([&](Ui& ui) {
        list(ui, "l", {.name = literal_text("Fruit"), .model = &model, .selection = &selection, .typeToFind = false});
    });
    s.focus("l");
    s.type("b");
    CHECK(selection.cursor.empty());
}

TEST_CASE("list: the selection holds by key while the model is sorted, filtered and read again") {
    Listed l(200);
    l.stage.focus("l");
    for (int i = 0; i < 61; ++i) l.press(UiKey::Down);
    CHECK(l.chosen() == "k60");
    const float before = l.stage.at(Listed::row("k60")).rect.y;

    // Rows go above what is seen: what is seen stays.
    l.model.items.erase(l.model.items.begin(), l.model.items.begin() + 20);
    l.model.changed();
    l.stage.frame();
    l.stage.frame();
    CHECK(l.chosen() == "k60");
    CHECK(l.stage.at(Listed::row("k60")).rect.y == before);

    // The selected row is filtered away and comes back.
    const auto all = l.model.items;
    l.model.items = {all[0], all[1]};
    l.model.changed();
    l.stage.frame();
    l.stage.frame();
    CHECK(l.chosen() == "k60");
    CHECK(l.shows("k20"));
    l.press(UiKey::Delete);
    CHECK(l.last.remove.empty());  // none of the selected rows is there
    l.model.items = all;
    l.model.changed();
    l.stage.frame();
    CHECK(l.chosen() == "k60");

    // The cursor's row is deleted: the next move goes on from its place.
    l.press(UiKey::Up);
    l.press(UiKey::Down);
    CHECK(l.chosen() == "k60");
    l.model.items.erase(l.model.items.begin() + 40);  // k60
    l.model.changed();
    l.stage.frame();
    l.press(UiKey::Down);
    CHECK(l.chosen() == "k61");
}

TEST_CASE("list: mixed heights keep their places while scrolling") {
    struct Mixed : VectorModel {
        bool mixed_heights() const override { return true; }
        float height(std::size_t row) const override { return row % 3 == 0 ? 48.0f : 24.0f; }
    };
    Mixed model;
    model.items = numbered(1000).items;
    Stage s([&](Ui& ui) {
        list(ui, "l", {.name = literal_text("Mixed"), .model = &model, .layout = toolui_test::sized(200, 240)});
    });
    s.frame();
    CHECK(s.at("l/view/rows/k0").rect.h == 48.0f);
    CHECK(s.at("l/view/rows/k1").rect.h == 24);
    CHECK(s.at("l/view/rows/k1").rect.y - s.at("l/view/rows/k0").rect.y == 48.0f);
    const fa::Vec2 at = toolui_test::middle(s, "l/view/rows");
    float last = s.at("l/view/rows/k4").rect.y;
    // Every step moves what stays by what the wheel moved, never by more.
    for (int i = 0; i < 6; ++i) {
        s.ui.feed(InputEvent::wheel(at.x, at.y, 0, 10, true));
        s.frame();
        if (const Node* n = s.ui.find("test/l/view/rows/k4")) {
            CHECK(n->rect.y == last - 10);
            last = n->rect.y;
        }
    }
    s.focus("l");
    s.press(UiKey::End);
    s.frame();
    const Node& end = s.at("l/view/rows/k999");
    const Node& rows = s.at("l/view/rows");
    CHECK(end.rect.y + end.rect.h == doctest::Approx(rows.rect.y + rows.rect.h).epsilon(0.002));
}

TEST_CASE("list: the wheel goes on to the area around at its ends, and over the bar moves the view") {
    VectorModel model = numbered(200);
    Selection selection;
    Stage s([&](Ui& ui) {
        NodeDesc area;
        area.layout.scroll = ScrollAxis::Y;
        area.layout.height = 300.0f;
        ui.open("area", area);
        list(ui, "l",
             {.name = literal_text("Rows"),
              .model = &model,
              .selection = &selection,
              .layout = toolui_test::sized(200, 240)});
        NodeDesc tail;
        tail.layout.height = 600.0f;
        tail.layout.shrink = 0.0f;
        ui.leaf("tail", tail);
        ui.close();
    });
    s.frame();
    s.frame();
    const auto top = [&] { return s.at("area/l").rect.y; };
    const auto roll = [&](const char* id, float notches) {
        const fa::Vec2 at = toolui_test::middle(s, id);
        s.ui.feed(InputEvent::wheel(at.x, at.y, 0, notches));
        s.frame();
    };
    const float start = top();
    roll("area/l/view/bar", 2);  // over the bar: the view's rows move, not the area
    CHECK_FALSE(s.has("area/l/view/rows/k0"));
    CHECK(top() == start);
    roll("area/l/view/rows", -100);  // back to its start
    CHECK(s.has("area/l/view/rows/k0"));
    CHECK(top() == start);
    roll("area/l/view/rows", 1000);  // to its end, which takes this turn
    CHECK(s.has("area/l/view/rows/k199"));
    CHECK(top() == start);
    roll("area/l/view/rows", 1);  // at the end: the area's
    CHECK(top() < start);
}

TEST_CASE("list: the scroll bar is dragged") {
    Listed l(1000);
    const Node& bar = l.stage.at("l/view/bar");
    const Node& thumb = l.stage.at("l/view/bar/thumb");
    CHECK(thumb.rect.y == bar.rect.y);
    const fa::Vec2 from{thumb.rect.x + 2, thumb.rect.y + 2};
    l.stage.drag(from, {from.x, bar.rect.y + bar.rect.h + 50});
    l.stage.frame();
    CHECK(l.shows("k999"));
}

TEST_CASE("list: F2 renames in place, Escape gives it up, a row that goes takes the field") {
    Listed l(100, [](ListProps& p) { p.renamable = true; });
    l.click("k2");
    l.press(UiKey::F2);
    const std::string field = Listed::row("k2") + "/rename";
    REQUIRE(l.stage.has(field));
    CHECK(l.stage.ui.focus() == "test/" + field);
    l.stage.type("Door");
    l.press(UiKey::Enter);
    REQUIRE(l.last.renamed);
    CHECK(l.last.renamed->key == "k2");
    CHECK(l.last.renamed->value == "Door");
    CHECK_FALSE(l.stage.has(field));
    CHECK(l.stage.ui.focus() == "test/l");

    l.last = {};
    l.press(UiKey::F2);
    l.press(UiKey::Escape);
    CHECK_FALSE(l.stage.has(field));
    CHECK(l.stage.ui.focus() == "test/l");
    l.press(UiKey::F2);
    l.stage.type("Wall");
    l.press(UiKey::Escape);
    CHECK_FALSE(l.last.renamed);
    CHECK_FALSE(l.stage.has(field));

    // The keyboard leaves the field for another row: what was typed counts.
    l.press(UiKey::F2);
    l.stage.type("Gate");
    const fa::Vec2 other = toolui_test::middle(l.stage, l.row("k5"));
    l.stage.ui.feed(InputEvent::down(other.x, other.y, 50.0));
    l.stage.frame();
    REQUIRE(l.last.renamed);
    CHECK(l.last.renamed->value == "Gate");
    l.stage.ui.feed(InputEvent::up(other.x, other.y, 50.0));
    l.stage.frame();
    l.stage.frame();

    // The row goes away under the field.
    l.last = {};
    l.press(UiKey::F2);
    l.stage.type("Lost");
    l.model.items.erase(l.model.items.begin() + 5);
    l.model.changed();
    l.stage.frame();
    l.stage.frame();
    CHECK_FALSE(l.last.renamed);
    CHECK_FALSE(l.stage.has(Listed::row("k5") + "/rename"));
}

TEST_CASE("list: a row scrolled out while renamed gives what was typed") {
    Listed l(100, [](ListProps& p) { p.renamable = true; });
    l.click("k1");
    l.press(UiKey::F2);
    l.stage.type("Kept");
    const fa::Vec2 at = toolui_test::middle(l.stage, "l/view/rows");
    l.stage.ui.feed(InputEvent::wheel(at.x, at.y, 0, 20));
    l.stage.frame();
    REQUIRE(l.last.renamed);
    CHECK(l.last.renamed->value == "Kept");
    CHECK(l.stage.ui.focus() == "test/l");
}

TEST_CASE("list: the registry finds a row that is not on screen by its key") {
    Listed l(5000);
    const std::string id = "test/" + Listed::row("k4000");
    CHECK(l.stage.ui.find(id) == nullptr);
    const auto scrolled = registry_scroll_to(l.stage.ui, id);
    CHECK_MESSAGE(scrolled, (scrolled ? "" : scrolled.error().message));
    l.stage.frame();
    l.stage.frame();
    CHECK(l.shows("k4000"));
    CHECK(l.chosen().empty());  // shown, not selected
    CHECK(registry_press(l.stage.ui, id));
    l.stage.frame();
    CHECK(l.chosen() == "k4000");

    CHECK(registry_set(l.stage.ui, "test/l", "k10"));
    l.stage.frame();
    l.stage.frame();
    CHECK(l.chosen() == "k10");
    CHECK(l.shows("k10"));
}

TEST_CASE("list: keys with slashes, long ones and hostile rows") {
    const std::string longKey(5000, 'x');
    VectorModel model({{"a/b%c", "slashed", {}}, {longKey, "long", {}}, {"", "empty key", {}}});
    Selection selection;
    Stage s([&](Ui& ui) { list(ui, "l", {.name = literal_text("Keys"), .model = &model, .selection = &selection}); });
    s.frame();
    CHECK(s.ui.errors().empty());
    s.focus("l");
    s.press(UiKey::Down);
    CHECK(selection.cursor == "a/b%c");
    s.press(UiKey::Down);
    CHECK(selection.cursor == longKey);
    CHECK(registry_scroll_to(s.ui, "test/l/view/rows/a%2Fb%25c"));
}

TEST_CASE("list: an empty one says so, and it is the same from data") {
    VectorModel empty;
    Stage s([&](Ui& ui) {
        list(ui, "l", {.name = literal_text("Nothing"), .model = &empty, .placeholder = literal_text("No items")});
    });
    CHECK(s.at("l/view/rows/placeholder").text == "No items");

    VectorModel two({{"a", "Alpha", {}}, {"b", "Beta", {}}});
    Selection one;
    one.select("b");
    one.cursor = "b";
    toolui_test::check_same_as_data(
        [&](Ui& ui) {
            list(ui, "l", {.name = literal_text("Pick"), .model = &two, .selection = &one, .multiple = false});
        },
        R"({"kind":"list","id":"l","name":"Pick",
            "props":{"items":[{"id":"a","name":"Alpha"},{"id":"b","name":"Beta"}],"value":"b"}})");
}

// ---- Trees -----------------------------------------------------------------------------------------------------------

namespace {

struct Folders : TreeModel {
    std::map<std::string, std::vector<std::string>, std::less<>> children;
    std::uint64_t changes = 0;

    void add(const std::string& parent, const std::string& key) {
        children[parent].push_back(key);
        ++changes;
    }
    std::size_t child_count(std::string_view key) const override {
        const auto it = children.find(key);
        return it == children.end() ? 0 : it->second.size();
    }
    std::string child(std::string_view key, std::size_t i) const override { return children.find(key)->second[i]; }
    std::optional<std::string> parent(std::string_view key) const override {
        for (const auto& [name, list] : children)
            for (const std::string& k : list)
                if (k == key) return name;
        return std::nullopt;
    }
    std::string text(std::string_view key) const override { return std::string(key); }
    std::uint64_t revision() const override { return changes; }
};

// art { rock, trees { oak, pine } }, code { main }, readme
Folders project() {
    Folders f;
    f.add("", "art");
    f.add("", "code");
    f.add("", "readme");
    f.add("art", "rock");
    f.add("art", "trees");
    f.add("trees", "oak");
    f.add("trees", "pine");
    f.add("code", "main");
    return f;
}

struct Treed {
    Folders model = project();
    Selection selection;
    OpenKeys open;
    TreeProps props;
    ListResult last;
    std::size_t first = 0, declared = 0;
    Stage stage;

    explicit Treed(const std::function<void(TreeProps&)>& set = {})
        : stage([this](Ui& ui) {
              ListResult r = tree(ui, "t", props);
              declared = r.declared;
              if (r.activated || !r.remove.empty() || r.context || r.renamed || r.dropped || r.changed) last = r;
          }) {
        props.name = literal_text("Files");
        props.model = &model;
        props.selection = &selection;
        props.open = &open;
        props.layout = toolui_test::sized(240, 320);
        if (set) set(props);
        build();
    }
    void build() {
        stage.frame();
        stage.frame();
    }
    static std::string row(const std::string& key) { return "t/view/rows/" + key; }
    std::string shown() {
        std::vector<std::pair<float, std::string>> at;
        const std::string under = "test/t/view/rows/";
        for (const Node& n : stage.ui.nodes())
            if (n.role == Role::TreeItem && n.id.compare(0, under.size(), under) == 0)
                at.emplace_back(n.rect.y, n.id.substr(under.size()));
        std::sort(at.begin(), at.end());
        std::string out;
        for (const auto& [y, key] : at) out += (out.empty() ? "" : " ") + key;
        return out;
    }
    void press(UiKey k, std::uint8_t mods = 0) {
        stage.press(k, mods);
        build();
    }
};

}  // namespace

TEST_CASE("tree: the keyboard opens, closes and goes to the parent") {
    Treed t;
    CHECK(t.shown() == "art code readme");
    t.stage.focus("t");
    t.press(UiKey::Down);
    CHECK(t.selection.cursor == "art");
    t.press(UiKey::Right);
    CHECK(t.shown() == "art rock trees code readme");
    CHECK(t.selection.cursor == "art");
    t.press(UiKey::Right);
    CHECK(t.selection.cursor == "rock");
    t.press(UiKey::Down);
    t.press(UiKey::Right);
    CHECK(t.shown() == "art rock trees oak pine code readme");
    t.press(UiKey::Left);
    CHECK(t.shown() == "art rock trees code readme");
    CHECK(t.selection.cursor == "trees");
    t.press(UiKey::Left);
    CHECK(t.selection.cursor == "art");
    t.press(UiKey::Left);
    CHECK(t.shown() == "art code readme");
    t.press(UiKey::Left);  // a closed root: nowhere to go
    CHECK(t.selection.cursor == "art");
}

TEST_CASE("tree: the twist opens without selecting, and each level is further right") {
    Treed t;
    toolui_test::click(t.stage, Treed::row("art") + "/twist");
    t.build();
    CHECK(t.shown() == "art rock trees code readme");
    CHECK(t.selection.keys.empty());
    CHECK(t.stage.at(Treed::row("art")).rect.y < t.stage.at(Treed::row("rock")).rect.y);
    CHECK(t.stage.at(Treed::row("rock") + "/twist").rect.x > t.stage.at(Treed::row("art") + "/twist").rect.x);
    CHECK(t.stage.at(Treed::row("art") + "/twist").name == "Collapse");
    CHECK(t.stage.at(Treed::row("code") + "/twist").name == "Expand");
}

TEST_CASE("tree: a revealed key opens its parents and is scrolled to") {
    Treed t([](TreeProps& p) { p.layout = toolui_test::sized(240, 48); });
    t.stage.ui.reveal("test/t", "pine");
    t.build();
    CHECK(t.stage.has(Treed::row("pine")));
    CHECK(t.stage.at(Treed::row("pine")).visible());
    CHECK(t.open.open("art", false));
    CHECK(t.open.open("trees", false));
    CHECK_FALSE(t.open.open("code", false));
    // The registry, too.
    CHECK(registry_scroll_to(t.stage.ui, "test/" + Treed::row("main")));
    t.build();
    CHECK(t.stage.at(Treed::row("main")).visible());
}

TEST_CASE("tree: a filter keeps the parents of what matches, and the selection holds") {
    Treed t;
    t.selection.select("readme");
    t.props.filter = "PI";
    t.build();
    CHECK(t.shown() == "art trees pine");
    CHECK_FALSE(t.stage.at(Treed::row("art") + "/twist").enabled);
    CHECK(t.selection.contains("readme"));
    // A range in what the filter shows takes only what it shows.
    toolui_test::click(t.stage, Treed::row("art"));
    t.stage.focus("t");
    t.press(UiKey::End, mods::kShift);
    CHECK(t.selection.keys.size() == 3);
    CHECK_FALSE(t.selection.contains("rock"));
    t.props.filter = "";
    t.build();
    CHECK(t.shown() == "art code readme");
    CHECK(t.selection.keys.size() == 3);  // hidden in closed nodes, still selected
    t.props.filter = "nothing like it";
    t.build();
    CHECK(t.shown().empty());
}

TEST_CASE("tree: the model changes under the selection, and a loop in it is left out") {
    Treed t;
    t.open.set("art", true, false);
    t.selection.select("rock");
    t.selection.cursor = "rock";
    t.build();
    t.model.add("art", "moss");
    t.model.add("moss", "art");  // a loop
    t.model.add("art", "rock");  // twice
    t.build();
    CHECK(t.stage.ui.errors().empty());
    CHECK(t.shown() == "art rock trees moss code readme");
    CHECK(t.selection.contains("rock"));
    t.open.set("moss", true, false);
    t.build();
    CHECK(t.shown() == "art rock trees moss code readme");
    t.model.children["art"].clear();
    ++t.model.changes;
    t.build();
    CHECK(t.shown() == "art code readme");
    CHECK(t.selection.contains("rock"));
}

TEST_CASE("tree: a hundred thousand nodes, three deep") {
    Folders f;
    for (int i = 0; i < 100; ++i) {
        const std::string a = "a" + std::to_string(i);
        f.add("", a);
        for (int j = 0; j < 1000; ++j) f.children[a].push_back(a + "." + std::to_string(j));
    }
    Selection selection;
    std::size_t declared = 0;
    bool settled = false;
    Stage s([&](Ui& ui) {
        const ListResult r = tree(ui, "t",
                                  {.name = literal_text("Many"),
                                   .model = &f,
                                   .selection = &selection,
                                   .startOpen = true,
                                   .layout = toolui_test::sized(240, 240)});
        declared = r.declared;
        settled = r.settled;
    });
    s.frame();
    CHECK(declared > 0);  // the first rows are shown while the rest are read
    while (!settled) s.frame();
    s.frame();
    CHECK(declared <= 13);
    CHECK(s.ui.nodes().size() < 80);
    s.focus("t");
    s.press(UiKey::End);
    s.frame();
    CHECK(selection.cursor == "a99.999");
    CHECK(s.has("t/view/rows/a99.999"));
}

TEST_CASE("tree: a row that takes nothing into it is dropped beside, by the half under the pointer") {
    Treed t([](TreeProps& p) {
        p.drag = [](const std::vector<std::string>& keys) {
            DragData data;
            data.kind = "item";
            data.data = keys;
            return std::optional<DragData>(std::move(data));
        };
        p.accept = [](const DragData&, const DropPlace&) { return drop_accept(); };
        p.dropsInto = [](const std::string& key) { return key == "art"; };
    });
    const auto take = [&](const std::string& from, const std::string& onto, float part) {
        const fa::Rect a = t.stage.at(Treed::row(from)).rect, b = t.stage.at(Treed::row(onto)).rect;
        const float x = a.x + a.w * 0.5f, y = a.y + a.h * 0.5f, to = b.y + b.h * part;
        t.stage.ui.feed(InputEvent::move(x, y));
        t.stage.ui.feed(InputEvent::down(x, y, 1.0));
        t.build();
        t.stage.ui.feed(InputEvent::move(x, to, 1.0));
        t.build();
        t.stage.ui.feed(InputEvent::up(x, to, 1.0));
        t.build();
    };
    take("readme", "code", 0.4f);  // the middle of a row that takes nothing
    REQUIRE(t.last.dropped);
    CHECK(t.last.dropped->place.key == "code");
    CHECK(t.last.dropped->place.side == DropSide::Before);
    t.last = {};
    take("readme", "art", 0.5f);
    REQUIRE(t.last.dropped);
    CHECK(t.last.dropped->place.key == "art");
    CHECK(t.last.dropped->place.side == DropSide::Into);
}

TEST_CASE("tree: the tail of a row has its own buttons") {
    int pressed = 0;
    Treed t([&](TreeProps& p) {
        p.tail = [&](Ui& ui, const RowInfo&) {
            NodeDesc d;
            d.kind = "button";
            d.role = Role::Button;
            d.name = literal_text("Show");
            d.decor.icon = Icon::File;
            d.input.click = true;
            d.layout.width = d.layout.height = 16.0f;
            ui.leaf("eye", d);
            if (ui.response(ui.child_id("eye")).clicked()) ++pressed;
        };
    });
    toolui_test::click(t.stage, Treed::row("code") + "/eye");
    t.build();
    CHECK(pressed == 1);
    CHECK(t.selection.keys.empty());
    CHECK(t.stage.at(Treed::row("code") + "/eye").rect.x > t.stage.at(Treed::row("code") + "/label").rect.x);
}

// ---- Tables ----------------------------------------------------------------------------------------------------------

namespace {

struct Files : TableModel {
    struct File {
        std::string name, size, kind;
    };
    std::vector<File> files{{"beta.png", "200", "image"},
                            {"Alpha.wav", "30", "sound"},
                            {"gamma.txt", "", "text"},
                            {"delta.png", "1000", "image"}};
    std::uint64_t changes = 0;

    std::size_t count() const override { return files.size(); }
    std::string key(std::size_t i) const override { return files[i].name; }
    std::optional<std::size_t> index_of(std::string_view key) const override {
        for (std::size_t i = 0; i < files.size(); ++i)
            if (files[i].name == key) return i;
        return std::nullopt;
    }
    std::string text(std::size_t i) const override { return files[i].name; }
    std::string cell(std::size_t i, std::string_view column) const override {
        return column == "name" ? files[i].name : column == "size" ? files[i].size : files[i].kind;
    }
    std::uint64_t revision() const override { return changes; }
};

struct Tabled {
    Files model;
    Selection selection;
    TableState state;
    TableProps props;
    TableResult last;
    bool laid = false;
    fa::MemoryClipboard clipboard;
    Stage stage;

    explicit Tabled(float width = 400, const std::function<void(TableProps&)>& set = {})
        : stage([this](Ui& ui) {
              TableResult r = table(ui, "t", props);
              laid = laid || r.layoutChanged;
              if (r.activated || r.renamed || r.dropped || r.changed || r.copied || r.headerContext ||
                  !r.remove.empty())
                  last = r;
          }) {
        stage.ui.set_clipboard(&clipboard);
        props.name = literal_text("Files");
        props.model = &model;
        props.columns = {{"name", literal_text("Name"), 150, 60},
                         {"size", literal_text("Size"), 80, 40},
                         {"kind", literal_text("Kind"), 100, 40}};
        props.state = &state;
        props.selection = &selection;
        props.layout = toolui_test::sized(width, 240);
        if (set) set(props);
        build();
    }
    void build() {
        stage.frame();
        stage.frame();
    }
    static std::string head(const std::string& column, bool frozen = false) {
        return std::string("t/header/") + (frozen ? "" : "~scroll/") + column;
    }
    static std::string row(const std::string& key) { return "t/view/rows/" + key; }
    static std::string cell(const std::string& key, const std::string& column, bool frozen = false) {
        return row(key) + (frozen ? "/" : "/~scroll/") + column;
    }
    // The rows from the top.
    std::string shown() {
        std::vector<std::pair<float, std::string>> at;
        const std::string under = "test/t/view/rows/";
        for (const Node& n : stage.ui.nodes())
            if (n.role == Role::Row && n.id.compare(0, under.size(), under) == 0)
                at.emplace_back(n.rect.y, n.id.substr(under.size()));
        std::sort(at.begin(), at.end());
        std::string out;
        for (const auto& [y, key] : at) out += (out.empty() ? "" : " ") + key;
        return out;
    }
    void click(const std::string& id, std::uint8_t mods = 0) {
        const fa::Vec2 at = toolui_test::middle(stage, id);
        stage.ui.feed(InputEvent::move(at.x, at.y));
        stage.ui.feed(InputEvent::down(at.x, at.y, time, PointerButton::Primary, mods));
        stage.ui.feed(InputEvent::up(at.x, at.y, time, PointerButton::Primary, mods));
        time += 1.0;
        build();
    }
    void press(UiKey k, std::uint8_t mods = 0) {
        stage.press(k, mods);
        build();
    }
    double time = 1.0;
};

}  // namespace

TEST_CASE("table: a click on a header sorts up, down and not at all") {
    Tabled t;
    CHECK(t.stage.ui.errors().empty());
    CHECK(t.shown() == "beta.png Alpha.wav gamma.txt delta.png");
    t.click(Tabled::head("name"));
    CHECK(t.laid);
    CHECK(t.shown() == "Alpha.wav beta.png delta.png gamma.txt");
    CHECK(t.stage.at(Tabled::head("name")).value == "ascending");
    t.click(Tabled::head("name"));
    CHECK(t.shown() == "gamma.txt delta.png beta.png Alpha.wav");
    t.click(Tabled::head("name"));
    CHECK(t.shown() == "beta.png Alpha.wav gamma.txt delta.png");
    CHECK(t.stage.at(Tabled::head("name")).value.is_null());
    // Numbers by value and before texts.
    t.click(Tabled::head("size"));
    CHECK(t.shown() == "Alpha.wav beta.png delta.png gamma.txt");
    // The same ones: by key.
    t.click(Tabled::head("kind"));
    CHECK(t.shown() == "beta.png delta.png Alpha.wav gamma.txt");
}

TEST_CASE("table: the selection holds by key while it is sorted and the model changes") {
    Tabled t;
    t.click(Tabled::row("beta.png"));
    t.click(Tabled::head("name"));
    CHECK(t.selection.keys.count("beta.png") == 1);
    t.click(Tabled::row("delta.png"), mods::kShift);
    CHECK(t.selection.keys.size() == 2);  // the two next to each other in the order shown
    t.model.files.push_back({"carrot.png", "1", "image"});
    ++t.model.changes;
    t.build();
    CHECK(t.shown() == "Alpha.wav beta.png carrot.png delta.png gamma.txt");
    t.stage.focus("t");
    t.press(UiKey::Delete);
    CHECK(t.last.remove == std::vector<std::string>{"beta.png", "delta.png"});
}

TEST_CASE("table: the grip resizes, Escape gives it back, a double click fits") {
    Tabled t;
    const std::string grip = Tabled::head("name") + "/grip";
    const auto drag = [&](float by, bool escape) {
        const fa::Vec2 from = toolui_test::middle(t.stage, grip);
        t.stage.ui.feed(InputEvent::move(from.x, from.y));
        t.stage.ui.feed(InputEvent::down(from.x, from.y, t.time));
        t.stage.ui.feed(InputEvent::move(from.x + by, from.y));
        t.stage.frame();
        const float taken = t.state.width["name"];
        t.stage.frame();
        t.stage.frame();
        CHECK(t.state.width["name"] == taken);  // held still: builds with no event
        if (escape) t.stage.press(UiKey::Escape);
        t.stage.ui.feed(InputEvent::up(from.x + by, from.y, t.time));
        t.time += 1.0;
        t.build();
    };
    drag(40, false);
    CHECK(t.stage.at(Tabled::head("name")).rect.w == 190);
    CHECK(t.stage.at(Tabled::cell("beta.png", "name")).rect.w == 190);
    CHECK(t.shown() == "beta.png Alpha.wav gamma.txt delta.png");  // no sort by it
    drag(-500, false);
    CHECK(t.state.width["name"] == 60);
    drag(100, true);
    CHECK(t.state.width["name"] == 60);
    toolui_test::click(t.stage, grip);
    toolui_test::click(t.stage, grip);
    t.build();
    CHECK(t.state.width["name"] > 60.0f);
    CHECK(t.state.width["name"] < 150.0f);
    CHECK(registry_set(t.stage.ui, "test/" + grip, 222));
    t.build();
    CHECK(t.state.width["name"] == 222);
}

TEST_CASE("table: headers are moved by dragging and by the keyboard, and columns hidden") {
    Tabled t;
    const fa::Vec2 from = toolui_test::middle(t.stage, Tabled::head("kind"));
    t.stage.drag(from, {t.stage.at(Tabled::head("name")).rect.x + 5, from.y});
    t.build();
    CHECK(shown_columns(t.state, t.props.columns) == std::vector<std::string>{"kind", "name", "size"});
    CHECK(t.stage.at(Tabled::head("kind")).rect.x < t.stage.at(Tabled::head("name")).rect.x);
    CHECK(t.shown() == "beta.png Alpha.wav gamma.txt delta.png");  // the drag was no click

    t.stage.focus(Tabled::head("kind"));
    t.press(UiKey::Right, t.stage.mod());
    CHECK(shown_columns(t.state, t.props.columns) == std::vector<std::string>{"name", "kind", "size"});
    t.press(UiKey::Right, mods::kShift);
    CHECK(t.state.width["kind"] == 108);

    CHECK(set_column_hidden(t.state, t.props.columns, "size", true));
    CHECK(set_column_hidden(t.state, t.props.columns, "kind", true));
    CHECK_FALSE(set_column_hidden(t.state, t.props.columns, "name", true));
    CHECK_FALSE(set_column_hidden(t.state, t.props.columns, "none", true));
    t.build();
    CHECK_FALSE(t.stage.has(Tabled::head("size")));
    CHECK_FALSE(t.stage.has(Tabled::cell("beta.png", "kind")));
    CHECK(set_column_hidden(t.state, t.props.columns, "kind", false));
    t.build();
    CHECK(t.stage.has(Tabled::cell("beta.png", "kind")));
}

TEST_CASE("table: the frozen column stays while the others scroll sideways") {
    Tabled t(220, [](TableProps& p) { p.frozen = 1; });
    const std::string name = Tabled::cell("beta.png", "name", true);
    const float left = t.stage.at(name).rect.x;
    const float size = t.stage.at(Tabled::cell("beta.png", "size")).rect.x;
    const fa::Vec2 at = toolui_test::middle(t.stage, "t/view/rows");
    t.stage.ui.feed(InputEvent::wheel(at.x, at.y, 50, 0, true));
    t.build();
    CHECK(t.stage.at(name).rect.x == left);
    CHECK(t.stage.at(Tabled::cell("beta.png", "size")).rect.x == size - 50);
    CHECK(t.stage.at(Tabled::cell("delta.png", "size")).rect.x == size - 50);
    CHECK(t.stage.at(Tabled::head("size")).rect.x == size - 50);
    CHECK(t.stage.has("t/across/bar/thumb"));
    // The registry asks for a header that is out of sight.
    CHECK(registry_scroll_to(t.stage.ui, "test/" + Tabled::head("kind")));
    t.build();
    CHECK(t.stage.at(Tabled::head("kind")).visible());
    CHECK(t.stage.at(Tabled::head("kind")).rect.x == t.stage.at(Tabled::cell("beta.png", "kind")).rect.x);
}

TEST_CASE("table: cells are selected in a rectangle and copied with tabs") {
    Tabled t(400, [](TableProps& p) { p.cells = true; });
    t.model.files[1].kind = "so\tu\nnd";
    ++t.model.changes;
    t.build();
    t.click(Tabled::cell("beta.png", "size"));
    CHECK(t.selection.column == "size");
    CHECK(t.stage.at(Tabled::cell("beta.png", "size")).selected);
    CHECK_FALSE(t.stage.at(Tabled::cell("beta.png", "name")).selected);
    t.click(Tabled::cell("Alpha.wav", "kind"), mods::kShift);
    t.press(UiKey::C, t.stage.mod());
    CHECK(t.clipboard.get() == "200\timage\n30\tso u nd");
    CHECK(t.last.copied == std::optional<std::string>("200\timage\n30\tso u nd"));
    // By the keyboard alone.
    t.press(UiKey::Home);
    t.press(UiKey::Left);
    t.press(UiKey::Left);
    CHECK(t.selection.column == "name");
    t.press(UiKey::Right, mods::kShift);
    t.press(UiKey::Down, mods::kShift);
    t.press(UiKey::C, t.stage.mod());
    CHECK(t.clipboard.get() == "beta.png\t200\nAlpha.wav\t30");
    t.press(UiKey::A, t.stage.mod());
    t.press(UiKey::C, t.stage.mod());
    CHECK(t.clipboard.get().size() > 60);
    CHECK(t.selection.keys.size() == 4);
}

TEST_CASE("table: rows are copied whole, and F2 renames the cell of the cursor") {
    Tabled t(400, [](TableProps& p) { p.renamable = true; });
    t.click(Tabled::row("delta.png"));
    t.press(UiKey::C, t.stage.mod());
    CHECK(t.clipboard.get() == "delta.png\t1000\timage");
    t.press(UiKey::F2);
    const std::string field = Tabled::cell("delta.png", "name") + "/rename";
    REQUIRE(t.stage.has(field));
    t.stage.type("echo.png");
    t.press(UiKey::Enter);
    REQUIRE(t.last.renamed);
    CHECK(t.last.renamed->key == "delta.png");
    CHECK(t.last.renamed->column == "name");
    CHECK(t.last.renamed->value == "echo.png");
}

TEST_CASE("table: with panelKeys a button of the panel leaves the keys on the table, and a press gives them to it") {
    Files model;
    Selection selection;
    TableState state;
    for (const bool keys : {true, false}) {
        CAPTURE(keys);
        int removed = 0;
        Stage stage([&](Ui& ui) {
            NodeDesc root;
            root.input.keepsKeyboard = true;
            ui.open("panel", root);
            ButtonProps button_;
            button_.name = literal_text("Do");
            button(ui, "do", button_);
            TableProps props;
            props.name = literal_text("Files");
            props.model = &model;
            props.columns = {{"name", literal_text("Name"), 150, 60}};
            props.state = &state;
            props.selection = &selection;
            props.cells = true;
            props.panelKeys = keys;
            props.layout = toolui_test::sized(300, 200);
            const TableResult r = table(ui, "t", props);
            if (!r.remove.empty()) ++removed;
            ui.close();
        });
        InputSettings settings = stage.ui.input_settings();
        settings.pressTakesKeyboard = false;  // as the editor's shell sets it
        stage.ui.set_input_settings(settings);
        stage.frame();
        stage.frame();
        stage.click_on("panel/t/view/rows/beta.png/~scroll/name");
        stage.frame();
        CHECK((stage.ui.focus() == "test/panel/t") == keys);
        stage.click_on("panel/do");
        stage.frame();
        stage.press(UiKey::Delete);
        stage.frame();
        CHECK((removed > 0) == keys);
    }
}

TEST_CASE("table: 100,000 rows declare only the ones seen, sorted too") {
    struct Big : TableModel {
        std::size_t count() const override { return 100000; }
        std::string key(std::size_t i) const override { return std::to_string(i); }
        std::optional<std::size_t> index_of(std::string_view key) const override {
            return std::size_t(std::stoul(std::string(key)));
        }
        std::string text(std::size_t i) const override { return key(i); }
        std::string cell(std::size_t i, std::string_view column) const override {
            return column == "a" ? std::to_string(i) : std::to_string((i * 7919) % 100000);
        }
    };
    Big model;
    TableState state;
    state.sort = "b";
    Selection selection;
    std::size_t declared = 0;
    bool settled = false;
    Stage s([&](Ui& ui) {
        const TableResult r = table(ui, "t",
                                    {.name = literal_text("Big"),
                                     .model = &model,
                                     .columns = {{"a", literal_text("A"), 100}, {"b", literal_text("B"), 100}},
                                     .state = &state,
                                     .selection = &selection,
                                     .layout = toolui_test::sized(240, 240)});
        declared = r.declared;
        settled = r.settled;
    });
    s.frame();
    while (!settled) s.frame();  // the order comes after several builds
    s.frame();
    CHECK(s.ui.errors().empty());
    CHECK(declared <= 13);
    CHECK(s.ui.nodes().size() < 120);
    s.focus("t");
    s.press(UiKey::Home);
    s.frame();
    CHECK(selection.cursor == "0");
    s.press(UiKey::End);
    s.frame();
    CHECK(model.cell(std::stoul(selection.cursor), "b") == "99999");
}

// ---- Grids -----------------------------------------------------------------------------------------------------------

namespace {

struct Pictures : ThumbnailSource {
    std::set<std::string> held;  // asked for and not dropped
    int asks = 0;
    std::optional<Thumbnail> thumbnail(const std::string& key) override {
        held.insert(key);
        ++asks;
        if (key == "k1") return std::nullopt;  // still loading
        return Thumbnail{7, {64, 32}};
    }
    void dropped(const std::string& key) override { held.erase(key); }
};

struct Gridded {
    VectorModel model;
    Selection selection;
    Pictures pictures;
    GridProps props;
    ListResult last;
    std::size_t declared = 0;
    Stage stage;

    explicit Gridded(int n, const std::function<void(GridProps&)>& set = {})
        : model(numbered(n)), stage([this](Ui& ui) {
              ListResult r = grid(ui, "g", props);
              declared = r.declared;
              if (r.activated || r.renamed || r.dropped || r.changed) last = r;
          }) {
        props.name = literal_text("Assets");
        props.model = &model;
        props.selection = &selection;
        props.thumbnails = &pictures;
        props.tile = 48;
        // Tiles of 56 and 8 between them: four to a line, with the room of the bar.
        props.layout = toolui_test::sized(56 * 4 + 8 * 3 + 8, 200);
        if (set) set(props);
        build();
    }
    void build() {
        stage.frame();
        stage.frame();
    }
    static std::string tile(const std::string& key) { return "g/view/rows/" + key; }
    void press(UiKey k, std::uint8_t mods = 0) {
        stage.press(k, mods);
        build();
    }
};

}  // namespace

TEST_CASE("grid: a tile with no picture shows the model's word, and any tile says what is wrong with it") {
    struct Marked : VectorModel {
        std::string badge(std::size_t row) const override { return row < 2 ? "WAV" : ""; }
        std::string mark(std::size_t row) const override { return row == 0 ? "stale" : ""; }
    };
    Marked model;
    model.items = numbered(3).items;
    Selection selection;
    Pictures pictures;
    Stage s([&](Ui& ui) {
        GridProps props;
        props.name = literal_text("Assets");
        props.model = &model;
        props.selection = &selection;
        props.thumbnails = &pictures;
        props.tile = 48;
        props.layout = toolui_test::sized(56 * 4 + 8 * 3 + 8, 200);
        grid(ui, "g", props);
    });
    s.frame();
    s.frame();
    CHECK(s.ui.errors().empty());
    const std::string k0 = Gridded::tile("k0"), k1 = Gridded::tile("k1"), k2 = Gridded::tile("k2");
    CHECK(s.ui.find("test/" + k0 + "/picture/mark") != nullptr);
    CHECK(s.ui.find("test/" + k0 + "/picture/word") == nullptr);  // it has a picture
    CHECK(s.ui.find("test/" + k1 + "/picture/mark") == nullptr);
    CHECK(s.at(k1 + "/picture/word").text == "WAV");
    CHECK(s.at(k1 + "/picture").decor.icon == std::nullopt);
    CHECK(s.ui.find("test/" + k2 + "/picture/word") == nullptr);
}

TEST_CASE("grid: as many tiles to a line as fit, moved through by the four arrows") {
    Gridded g(10);
    CHECK(g.stage.ui.errors().empty());
    const Node& first = g.stage.at(Gridded::tile("k0"));
    CHECK(first.rect.w == 56);
    CHECK(g.stage.at(Gridded::tile("k3")).rect.y == first.rect.y);
    CHECK(g.stage.at(Gridded::tile("k4")).rect.y == first.rect.y + first.rect.h + 8);
    CHECK(g.stage.at(Gridded::tile("k4")).rect.x == first.rect.x);
    CHECK(g.stage.at(Gridded::tile("k0") + "/picture").decor.picture == 7);
    CHECK(g.stage.at(Gridded::tile("k1") + "/picture").decor.icon == Icon::File);

    g.stage.focus("g");
    g.press(UiKey::Down);
    CHECK(g.selection.cursor == "k0");
    g.press(UiKey::Right);
    g.press(UiKey::Down);
    CHECK(g.selection.cursor == "k5");
    g.press(UiKey::Down);
    CHECK(g.selection.cursor == "k9");
    g.press(UiKey::Down);
    CHECK(g.selection.cursor == "k9");
    g.press(UiKey::Left);
    g.press(UiKey::Up, mods::kShift);
    CHECK(g.selection.cursor == "k4");
    CHECK(g.selection.keys.size() == 5);               // k4..k8
    toolui_test::click(g.stage, Gridded::tile("k6"));  // on a line in sight
    g.build();
    CHECK(g.selection.keys.size() == 1);
    CHECK(g.selection.contains("k6"));
}

TEST_CASE("grid: pictures are asked for only when seen and told when they are not") {
    Gridded g(1000);
    CHECK(g.declared <= 16);
    CHECK(g.pictures.held.size() == g.declared);
    CHECK(g.pictures.held.count("k0") == 1);
    g.stage.focus("g");
    g.press(UiKey::End);
    CHECK(g.pictures.held.size() == g.declared);
    CHECK(g.pictures.held.count("k0") == 0);
    CHECK(g.pictures.held.count("k999") == 1);
    g.props.shown = false;
    g.build();
    CHECK(g.pictures.held.empty());
}

TEST_CASE("grid: the bar does not change how many fit, and a narrow one has one column") {
    Gridded few(3), many(100);
    CHECK(few.stage.at("g/view/rows").rect.w == many.stage.at("g/view/rows").rect.w);
    Gridded narrow(5, [](GridProps& p) { p.layout = toolui_test::sized(70, 200); });
    CHECK(narrow.stage.at(Gridded::tile("k1")).rect.y > narrow.stage.at(Gridded::tile("k0")).rect.y);
    narrow.stage.focus("g");
    narrow.press(UiKey::End);
    CHECK(narrow.stage.at(Gridded::tile("k4")).visible());
}

// ---- Drag and drop ---------------------------------------------------------------------------------------------------

namespace {

NodeDesc side_by_side() {
    NodeDesc d;
    d.layout.direction = Direction::Row;
    return d;
}

// A list whose rows are dragged, and another that takes them ("b1" does not).
struct Two {
    VectorModel from{{{"a0", "Alpha", {}}, {"a1", "Anise", {}}, {"a2", "Apple", {}}}};
    VectorModel to{{{"b0", "Box", {}}, {"b1", "Bin", {}}, {"b2", "Bag", {}}}};
    Selection chosen;
    ListProps source, target;
    std::optional<Drop> dropped;
    Stage stage;

    Two()
        : stage([this](Ui& ui) {
              ui.open("panels", side_by_side());
              list(ui, "from", source);
              const ListResult r = list(ui, "to", target);
              if (r.dropped) dropped = r.dropped;
              ui.close();
          }) {
        source.name = literal_text("From");
        source.model = &from;
        source.selection = &chosen;
        source.layout = toolui_test::sized(200, 240);
        source.drag = [](const std::vector<std::string>& keys) {
            DragData data;
            data.kind = "item";
            data.data = keys;
            return std::optional<DragData>(std::move(data));
        };
        target.name = literal_text("To");
        target.model = &to;
        target.dropInto = true;
        target.layout = toolui_test::sized(200, 240);
        target.accept = [](const DragData& data, const DropPlace& place) {
            if (data.kind != "item" && data.kind != kFilesKind) return drop_refuse(literal_text("Items only"));
            return place.key == "b1" ? drop_refuse(literal_text("Locked")) : drop_accept();
        };
        stage.frame();
        stage.frame();
    }
    static std::string a(const std::string& key) { return "panels/from/view/rows/" + key; }
    static std::string b(const std::string& key) { return "panels/to/view/rows/" + key; }
    fa::Vec2 at(const std::string& id, float part = 0.5f) {
        const fa::Rect r = stage.at(id).rect;
        return {r.x + r.w * 0.5f, r.y + r.h * part};
    }
    void press(fa::Vec2 p) {
        stage.ui.feed(InputEvent::move(p.x, p.y));
        stage.ui.feed(InputEvent::down(p.x, p.y, time));
        stage.frame();
    }
    void move(fa::Vec2 p) {
        stage.ui.feed(InputEvent::move(p.x, p.y, time));
        stage.frame();
        stage.frame();
    }
    void release(fa::Vec2 p) {
        stage.ui.feed(InputEvent::up(p.x, p.y, time));
        time += 1.0;
        stage.frame();
        stage.frame();
    }
    const Node* of_kind(const std::string& kind) {
        for (const Node& n : stage.ui.nodes())
            if (n.kind == kind) return &n;
        return nullptr;
    }
    std::string picture_says() {
        std::string out;
        for (const Node& n : stage.ui.nodes())
            if (n.id.find("~drag/") != std::string_view::npos && !n.text.empty())
                out += (out.empty() ? "" : " | ") + n.text;
        return out;
    }
    double time = 1.0;
};

}  // namespace

TEST_CASE("drag: rows go from one list between and into the rows of another") {
    Two t;
    t.press(t.at(Two::a("a0")));
    t.move(t.at(Two::b("b0"), 0.1f));
    REQUIRE(t.stage.ui.drag_data());
    CHECK(t.stage.ui.drag_data()->data == fa::Json({"a0"}));
    CHECK(t.picture_says() == "Alpha");
    t.stage.frame();
    t.stage.frame();  // held still: the row taken is the same
    REQUIRE(t.stage.ui.drag_data());
    CHECK(t.stage.ui.drag_data()->data == fa::Json({"a0"}));
    REQUIRE(t.of_kind("dropMark"));
    CHECK(t.of_kind("dropMark")->decor.skin == Skin::DropMark);
    t.move(t.at(Two::b("b2"), 0.5f));
    REQUIRE(t.of_kind("dropMark"));
    CHECK(t.of_kind("dropMark")->decor.skin == Skin::DropFrame);
    t.release(t.at(Two::b("b2"), 0.9f));
    REQUIRE(t.dropped);
    CHECK(t.dropped->place.key == "b2");
    CHECK(t.dropped->place.side == DropSide::After);
    CHECK(t.dropped->data.kind == "item");
    CHECK_FALSE(t.stage.ui.drag_data());
    CHECK_FALSE(t.of_kind("dragPicture"));
    CHECK_FALSE(t.of_kind("dropMark"));
}

TEST_CASE("drag: the selected rows go together, a refusal says why, and Escape gives up") {
    Two t;
    t.chosen.keys = {"a0", "a2"};
    t.press(t.at(Two::a("a2")));
    t.move(t.at(Two::b("b1")));
    REQUIRE(t.stage.ui.drag_data());
    CHECK(t.stage.ui.drag_data()->data == fa::Json({"a0", "a2"}));
    CHECK(t.picture_says() == "Apple +1 | Locked");
    CHECK_FALSE(t.of_kind("dropMark"));
    t.release(t.at(Two::b("b1")));
    CHECK_FALSE(t.dropped);
    CHECK_FALSE(t.stage.ui.drag_data());

    t.press(t.at(Two::a("a0")));
    t.move(t.at(Two::b("b0")));
    REQUIRE(t.stage.ui.drag_data());
    t.stage.press(UiKey::Escape);
    t.stage.frame();
    CHECK_FALSE(t.stage.ui.drag_data());
    t.release(t.at(Two::b("b0")));
    CHECK_FALSE(t.dropped);
}

TEST_CASE("drag: the models change while something is held") {
    Two t;
    t.press(t.at(Two::a("a1")));
    t.move(t.at(Two::b("b0"), 0.5f));
    // The dragged row goes away, and the rows under the pointer are others.
    t.from.items.clear();
    t.from.changed();
    t.to.items.insert(t.to.items.begin(), {"new", "New", {}});
    t.to.changed();
    t.stage.frame();
    t.stage.frame();
    CHECK(t.stage.ui.errors().empty());
    t.release(t.at(Two::b("new")));
    REQUIRE(t.dropped);
    CHECK(t.dropped->data.data == fa::Json({"a1"}));  // what it was when the drag began
    CHECK(t.dropped->place.key == "new");

    // The target empties: into the view itself.
    t.dropped.reset();
    t.from.items = {{"c", "Crate", {}}};
    t.from.changed();
    t.stage.frame();
    t.stage.frame();
    t.press(t.at(Two::a("c")));
    t.move(t.at("panels/to/view/rows"));
    t.to.items.clear();
    t.to.changed();
    t.stage.frame();
    t.release(t.at("panels/to/view/rows"));
    REQUIRE(t.dropped);
    CHECK(t.dropped->place.key.empty());
}

TEST_CASE("drag: files from the system arrive as any other drag") {
    Two t;
    const fa::Vec2 p = t.at(Two::b("b2"), 0.5f);
    t.stage.ui.drop_files({"/tmp/a.png", "/tmp/b.png"}, p.x, p.y);
    t.stage.frame();
    t.stage.frame();
    REQUIRE(t.dropped);
    CHECK(t.dropped->data.kind == kFilesKind);
    CHECK(t.dropped->data.data == fa::Json({"/tmp/a.png", "/tmp/b.png"}));
    CHECK(t.dropped->place.key == "b2");
    CHECK(t.dropped->place.side == DropSide::Into);
    CHECK_FALSE(t.stage.ui.drag_data());

    t.dropped.reset();
    const fa::Vec2 locked = t.at(Two::b("b1"));
    t.stage.ui.drop_files({"/tmp/a.png"}, locked.x, locked.y);
    t.stage.frame();
    t.stage.frame();
    CHECK_FALSE(t.dropped);
    CHECK_FALSE(t.stage.ui.drag_data());
}

TEST_CASE("drag: the edges of a long list scroll, and a closed node held over opens") {
    VectorModel many = numbered(200);
    Folders folders = project();
    Selection selection;
    OpenKeys open;
    Stage s([&](Ui& ui) {
        ui.open("panels", side_by_side());
        list(ui, "l",
             {.name = literal_text("Long"),
              .model = &many,
              .accept = [](const DragData&, const DropPlace&) { return drop_accept(); },
              .layout = toolui_test::sized(200, 240)});
        tree(ui, "t",
             {.name = literal_text("Files"),
              .model = &folders,
              .selection = &selection,
              .open = &open,
              .accept = [](const DragData&, const DropPlace&) { return drop_accept(); },
              .layout = toolui_test::sized(200, 240)});
        ui.close();
    });
    s.frame();
    const auto hold = [&](fa::Vec2 p, double time) {
        s.ui.drag_external({"item", "x", "X", {}}, p.x, p.y);
        s.ui.feed(InputEvent::move(p.x, p.y, time));
        s.frame();
    };
    const fa::Rect rows = s.at("panels/l/view/rows").rect;
    const fa::Vec2 bottom{rows.x + 20, rows.y + rows.h - 3};
    for (int i = 0; i < 40; ++i) hold(bottom, 1.0 + 0.05 * i);
    CHECK_FALSE(s.has("panels/l/view/rows/k0"));
    CHECK(s.has("panels/l/view/rows/k45"));  // two seconds at 480 a second: about forty rows
    const fa::Vec2 top{rows.x + 20, rows.y + 3};
    for (int i = 0; i < 60; ++i) hold(top, 4.0 + 0.05 * i);
    CHECK(s.has("panels/l/view/rows/k0"));

    const fa::Rect art = s.at("panels/t/view/rows/art").rect;
    const fa::Vec2 over{art.x + 40, art.y + art.h * 0.5f};
    hold(over, 10.0);
    hold(over, 10.3);
    CHECK_FALSE(open.open("art", false));
    hold(over, 10.7);
    CHECK(open.open("art", false));
    s.ui.cancel_drag();
    s.frame();
    s.frame();
    CHECK(s.has("panels/t/view/rows/rock"));
}

TEST_CASE("drag: what the ImGui panels know goes both ways") {
    DragData asset;
    asset.kind = "asset";
    asset.data = "textures/wood.png";
    const auto payload = panel_payload(asset);
    REQUIRE(payload);
    CHECK(payload->type == "FA_ASSET");
    CHECK(payload->bytes == std::string("textures/wood.png") + '\0');
    const auto back = drag_from_payload(payload->type, payload->bytes);
    REQUIRE(back);
    CHECK(back->kind == "asset");
    CHECK(back->data == "textures/wood.png");

    for (const char* kind : {"entity", "imageLayer", "vectorItem"}) {
        DragData d;
        d.kind = kind;
        d.data = fa::Json({"one", "two"});
        const auto p = panel_payload(d);
        REQUIRE(p);
        CHECK(drag_from_payload(p->type, p->bytes)->data == "one");
    }
    CHECK_FALSE(panel_payload({"item", "x", "", {}}));
    CHECK_FALSE(panel_payload({"asset", 5, "", {}}));
    CHECK_FALSE(drag_from_payload("FA_OTHER", std::string("x\0", 2)));
    CHECK_FALSE(drag_from_payload("FA_ASSET", ""));
    CHECK_FALSE(drag_from_payload("FA_ASSET", std::string(kMaxPayloadBytes + 1, 'x')));
}

TEST_CASE("table: the registry presses a cell that is neither on screen nor declared") {
    Tabled t(220, [](TableProps& p) {
        p.cells = true;
        p.layout = toolui_test::sized(220, 48);  // the header and one row
    });
    const std::string id = "test/" + Tabled::cell("delta.png", "kind");
    CHECK(t.stage.ui.find(id) == nullptr);
    CHECK(registry_scroll_to(t.stage.ui, id));  // the row first
    t.build();
    REQUIRE(t.stage.ui.find(id));
    CHECK(registry_scroll_to(t.stage.ui, id));  // and then sideways
    t.build();
    CHECK(t.stage.at(Tabled::cell("delta.png", "kind")).visible());
    CHECK(t.stage.at(Tabled::head("kind")).visible());
    const auto pressed = registry_press(t.stage.ui, id);
    CHECK_MESSAGE(pressed, (pressed ? "" : pressed.error().message));
    t.build();
    CHECK(t.selection.cursor == "delta.png");
    CHECK(t.selection.column == "kind");
}

// ---- What it costs ---------------------------------------------------------------------------------------------------

namespace {

constexpr int kMany = 100000;

// Rows that are not held anywhere: each is made when it is asked for.
struct Counted : TableModel {
    std::size_t count() const override { return kMany; }
    std::string key(std::size_t i) const override { return "k" + std::to_string(i); }
    std::optional<std::size_t> index_of(std::string_view key) const override {
        if (key.size() < 2 || key[0] != 'k') return std::nullopt;
        const unsigned long i = std::strtoul(std::string(key.substr(1)).c_str(), nullptr, 10);
        return i < kMany ? std::optional<std::size_t>(i) : std::nullopt;
    }
    std::string text(std::size_t i) const override { return "Row number " + std::to_string(i); }
    std::string cell(std::size_t i, std::string_view column) const override {
        return std::string(column) + " " + std::to_string(i);
    }
};

// A thousand folders of a hundred files.
struct Deep : TreeModel {
    std::size_t child_count(std::string_view key) const override {
        return key.empty() ? 1000 : key.find('.') == std::string_view::npos ? 100 : 0;
    }
    std::string child(std::string_view key, std::size_t i) const override {
        return key.empty() ? "d" + std::to_string(i) : std::string(key) + "." + std::to_string(i);
    }
    std::optional<std::string> parent(std::string_view key) const override {
        const std::size_t dot = key.find('.');
        return std::string(dot == std::string_view::npos ? std::string_view{} : key.substr(0, dot));
    }
    std::string text(std::string_view key) const override { return std::string(key); }
};

// The CPU a list takes on `rows` rows: the first build, then the median and the 99th percentile of a frame (built and
// painted) while the view jumps down a few screenfuls at a time.
void time_view(const char* what, const std::function<ListResult(Ui&)>& declare) {
    std::size_t declared = 0, shown = 0;
    bool settled = true;
    const double start = fa::thread_cpu_seconds();
    Stage s([&](Ui& ui) {
        const ListResult r = declare(ui);
        declared = r.declared;
        shown = r.first;
        settled = r.settled;
    });
    const double first = (fa::thread_cpu_seconds() - start) * 1000.0;
    IconAtlas icons;
    icons.attach(5);
    fa::render::UiGlyphAtlas glyphs;
    std::vector<fa::render::UiGlyphQuad> scratch;
    DrawList drawn;
    const auto painted = [&] {
        glyphs.begin_frame();
        icons.begin_frame();
        drawn.begin({s.width, s.height, s.scale}, icons.white());
        paint(s.ui, drawn, icons, glyphs, scratch);
    };
    s.frame();
    painted();
    double worst = 0.0;
    int builds = 2;
    while (!settled) {
        const double from = fa::thread_cpu_seconds();
        s.frame();
        painted();
        worst = std::max(worst, (fa::thread_cpu_seconds() - from) * 1000.0);
        ++builds;
    }
    if (builds > 2)
        MESSAGE(std::string(what) << ", 100,000 rows: settled after " << builds
                                  << " builds, the longest after the first " << worst << " ms");
    constexpr int kFrames = 300;
    std::vector<double> frames;
    for (int i = 1; i <= kFrames; ++i) {
        const double from = fa::thread_cpu_seconds();
        s.ui.set_scroll("test/x/view/rows", {0.0f, float(i) * 173.0f});
        s.frame();
        painted();
        frames.push_back((fa::thread_cpu_seconds() - from) * 1000.0);
    }
    CHECK(shown > 500);  // the frames did scroll
    std::sort(frames.begin(), frames.end());
    const double median = frames[kFrames / 2], high = frames[kFrames * 99 / 100];
    MESSAGE(std::string(what) << ", 100,000 rows: first build " << first << " ms; a frame scrolling, median " << median
                              << " ms, 99th percentile " << high << " ms, worst " << frames.back() << " ms ("
                              << declared << " rows declared)");
    CHECK(s.ui.errors().empty());
    CHECK(declared > 4);
    CHECK(declared < 80);
    CHECK(s.ui.nodes().size() < 1500);
    CHECK(first < 20000);  // safety nets far above what it takes
    CHECK(median < 100);
}

// What is done once, on an action of the user, to a list of 100,000 rows.
void time_actions() {
    const Counted rows;
    Selection selection;
    bool settled = true;
    Stage s([&](Ui& ui) {
        settled = list(ui, "x", {.name = literal_text("L"), .model = &rows, .selection = &selection}).settled;
    });
    s.focus("x");
    const auto took = [&](const char* what, const std::function<void()>& act) {
        const double from = fa::thread_cpu_seconds();
        act();
        MESSAGE(std::string(what) << ", 100,000 rows: " << (fa::thread_cpu_seconds() - from) * 1000.0 << " ms");
    };
    took("a typed letter that finds no row, the first build", [&] { s.type("z"); });
    while (!settled) took("a typed letter that finds no row, a later build", [&] { s.frame(); });
    took("selecting every row", [&] { s.press(UiKey::A, s.mod()); });
    CHECK(selection.keys.size() == kMany);
    took("a frame with every row selected", [&] { s.frame(); });
}

}  // namespace

TEST_CASE("lists: what a hundred thousand rows cost") {
    const Counted rows;
    const Deep deep;
    OpenKeys open;
    time_view("list", [&](Ui& ui) { return list(ui, "x", {.name = literal_text("L"), .model = &rows}); });
    time_view("tree", [&](Ui& ui) {
        return tree(ui, "x", {.name = literal_text("T"), .model = &deep, .open = &open, .startOpen = true});
    });
    time_view("table", [&](Ui& ui) -> ListResult {
        return table(ui, "x",
                     {.name = literal_text("Ta"),
                      .model = &rows,
                      .columns = {{"name", literal_text("Name")},
                                  {"size", literal_text("Size")},
                                  {"kind", literal_text("Kind")},
                                  {"date", literal_text("Date")}}});
    });
    time_view("grid", [&](Ui& ui) { return grid(ui, "x", {.name = literal_text("G"), .model = &rows}); });
    TableState sorted;
    sorted.sort = "name";
    time_view("table sorted by a column", [&](Ui& ui) -> ListResult {
        return table(ui, "x",
                     {.name = literal_text("Ta"),
                      .model = &rows,
                      .columns = {{"name", literal_text("Name")}},
                      .state = &sorted});
    });
    struct Uneven : Counted {
        bool mixed_heights() const override { return true; }
        float height(std::size_t i) const override { return i % 3 == 0 ? 48.0f : 24.0f; }
    } uneven;
    time_view("list of rows of two heights",
              [&](Ui& ui) { return list(ui, "x", {.name = literal_text("L"), .model = &uneven}); });
    time_actions();
}

// ---- Still, and the same work for a model of any size ----------------------------------------------------------------

namespace {

// Rows made when they are asked for; every question about one of them is counted.
struct Tally : TableModel {
    std::size_t n = 0;
    mutable std::size_t asked = 0;

    explicit Tally(std::size_t rows) : n(rows) {}
    std::size_t count() const override { return n; }
    std::string key(std::size_t i) const override { return ++asked, "k" + std::to_string(i); }
    std::optional<std::size_t> index_of(std::string_view key) const override {
        ++asked;
        if (key.size() < 2 || key[0] != 'k') return std::nullopt;
        const unsigned long i = std::strtoul(std::string(key.substr(1)).c_str(), nullptr, 10);
        return i < n ? std::optional<std::size_t>(i) : std::nullopt;
    }
    std::string text(std::size_t i) const override { return ++asked, "Row number " + std::to_string(i); }
    std::optional<Icon> icon(std::size_t i) const override { return ++asked, TableModel::icon(i); }
    std::string cell(std::size_t i, std::string_view column) const override {
        return ++asked, std::string(column) + " " + std::to_string(i);
    }
};

struct UnevenTally : Tally {
    using Tally::Tally;
    bool mixed_heights() const override { return true; }
    float height(std::size_t i) const override { return ++asked, i % 3 == 0 ? 48.0f : 24.0f; }
};

// Folders of a hundred files, every question counted.
struct TallyTree : TreeModel {
    std::size_t folders = 0;
    mutable std::size_t asked = 0;

    explicit TallyTree(std::size_t rows) : folders(rows / 100) {}
    std::size_t child_count(std::string_view key) const override {
        ++asked;
        return key.empty() ? folders : key.find('.') == std::string_view::npos ? 100 : 0;
    }
    std::string child(std::string_view key, std::size_t i) const override {
        ++asked;
        return key.empty() ? "d" + std::to_string(i) : std::string(key) + "." + std::to_string(i);
    }
    std::optional<std::string> parent(std::string_view key) const override {
        ++asked;
        const std::size_t dot = key.find('.');
        return std::string(dot == std::string_view::npos ? std::string_view{} : key.substr(0, dot));
    }
    std::string text(std::string_view key) const override { return ++asked, std::string(key); }
};

// What one build does.
struct Work {
    std::size_t nodes = 0, declared = 0, asked = 0;
    bool operator==(const Work&) const = default;
};

// Nothing is left to do: a loop that draws on demand sleeps until the next event.
void check_still(Stage& s, double from) {
    for (int i = 0; i < 4; ++i) {
        const FrameNeed need = s.ui.next_frame(from + 10.0 * i, {s.width, s.height, s.scale});
        CHECK_FALSE(need.work);
        CHECK_FALSE(need.build);
        CHECK_FALSE(need.draw);
        CHECK(need.wakeIn < 0.0);
    }
}

// A view with the keyboard, everything selected and the cursor on its fourth row: a build while nothing of it changes,
// and the builds while it goes down a page.
std::pair<Work, Work> work_of(const std::function<ListResult(Ui&)>& declare, const std::size_t& asked) {
    std::size_t declared = 0, first = 0;
    bool settled = false;
    Stage s([&](Ui& ui) {
        const ListResult r = declare(ui);
        declared = r.declared;
        first = r.first;
        settled = r.settled;
    });
    s.frame();
    while (!settled) s.frame();  // the sort of a large table takes several builds
    s.focus("x");
    s.frame();
    const auto build = [&] {
        const std::size_t before = asked;
        s.frame();
        return Work{s.ui.nodes().size(), declared, asked - before};
    };
    const Work still = build();
    CHECK(s.ui.errors().empty());
    CHECK(s.ui.focus() == "test/x");
    check_still(s, 100.0);

    const fa::Vec2 at = toolui_test::middle(s, "x/view/rows");
    s.ui.feed(InputEvent::wheel(at.x, at.y, 0, 6));  // 6 notches of 40: the height of the view
    const Work moved = build();
    CHECK(first > 0);
    s.frame();
    check_still(s, 200.0);
    return {still, moved};
}

}  // namespace

TEST_CASE("lists: still, a view asks for no frame and does the same for a thousand rows as for a million") {
    struct Sizes {
        std::size_t rows;
        Selection all, branches;
        OpenKeys open;
    };
    const auto of = [](std::size_t rows) {
        Sizes s{rows, {}, {}, {}};
        for (std::size_t i = 0; i < rows; ++i) s.all.keys.insert(s.all.keys.end(), "k" + std::to_string(i));
        s.all.cursor = "k3";
        for (std::size_t i = 0; i < rows / 100; ++i) {
            const std::string folder = "d" + std::to_string(i);
            s.open.set(folder, true, false);
            s.branches.keys.insert(folder);
            for (int j = 0; j < 100; ++j) s.branches.keys.insert(folder + "." + std::to_string(j));
        }
        s.branches.cursor = "d0.2";
        return s;
    };
    Sizes small = of(1000), huge = of(1000000);

    const auto same = [&](const char* what, const std::function<std::pair<Work, Work>(Sizes&)>& measure) {
        INFO(std::string(what));
        const auto [still, moved] = measure(small);
        const auto [stillHuge, movedHuge] = measure(huge);
        INFO("still " << still.nodes << " nodes, " << still.declared << " rows, " << still.asked << " asked; huge "
                      << stillHuge.nodes << ", " << stillHuge.declared << ", " << stillHuge.asked);
        INFO("moved " << moved.nodes << " nodes, " << moved.declared << " rows, " << moved.asked << " asked; huge "
                      << movedHuge.nodes << ", " << movedHuge.declared << ", " << movedHuge.asked);
        CHECK(still.declared > 4);
        CHECK(still == stillHuge);
        CHECK(moved == movedHuge);
    };
    const ListProps listed{.name = literal_text("L"), .layout = toolui_test::sized(300, 240)};
    const auto listOf = [&](const ListModel& model, Selection& selection, const std::size_t& asked) {
        ListProps props = listed;
        props.model = &model;
        props.selection = &selection;
        return work_of([&](Ui& ui) { return list(ui, "x", props); }, asked);
    };
    same("list", [&](Sizes& s) {
        const Tally model(s.rows);
        return listOf(model, s.all, model.asked);
    });
    same("list of rows of two heights", [&](Sizes& s) {
        const UnevenTally model(s.rows);
        return listOf(model, s.all, model.asked);
    });
    same("tree", [&](Sizes& s) {
        const TallyTree model(s.rows);
        return work_of(
            [&](Ui& ui) {
                return tree(ui, "x",
                            {.name = literal_text("T"),
                             .model = &model,
                             .selection = &s.branches,
                             .open = &s.open,
                             .layout = toolui_test::sized(300, 240)});
            },
            model.asked);
    });
    const auto tableOf = [&](Sizes& s, TableState& state) {
        const Tally model(s.rows);
        return work_of(
            [&](Ui& ui) -> ListResult {
                return table(ui, "x",
                             {.name = literal_text("Ta"),
                              .model = &model,
                              .columns = {{"name", literal_text("Name")}, {"size", literal_text("Size")}},
                              .state = &state,
                              .selection = &s.all,
                              .layout = toolui_test::sized(300, 240)});
            },
            model.asked);
    };
    same("table", [&](Sizes& s) {
        TableState state;
        return tableOf(s, state);
    });
    same("table sorted by a column", [&](Sizes& s) {
        TableState state;
        state.sort = "size";
        return tableOf(s, state);
    });
    same("grid", [&](Sizes& s) {
        const Tally model(s.rows);
        return work_of(
            [&](Ui& ui) {
                return grid(ui, "x",
                            {.name = literal_text("G"),
                             .model = &model,
                             .selection = &s.all,
                             .tile = 48,
                             .layout = toolui_test::sized(300, 240)});
            },
            model.asked);
    });
}

TEST_CASE("lists: at rest under the pointer and after the keyboard, a view asks for no frame") {
    VectorModel model = numbered(50);
    Selection selection;
    Stage s([&](Ui& ui) { list(ui, "x", {.name = literal_text("L"), .model = &model, .selection = &selection}); });
    s.focus("x");
    s.press(UiKey::Down);
    s.press(UiKey::Down, mods::kShift);
    const fa::Vec2 at = toolui_test::middle(s, "x/view/rows/k3");
    s.ui.feed(InputEvent::move(at.x, at.y));
    s.frame();
    // Whatever waits for the pointer to rest (a tooltip) has its time, and then nothing does.
    for (int i = 1; i <= 3; ++i)
        if (s.ui.next_frame(10.0 * i, {s.width, s.height, s.scale}).build) s.frame();
    check_still(s, 100.0);
}

// ---- Renaming that ends ----------------------------------------------------------------------------------------------

TEST_CASE("list: a second rename of the same row starts over, also after a name the host refused") {
    Listed l(10, [](ListProps& p) { p.renamable = true; });
    l.click("k2");
    const std::string field = Listed::row("k2") + "/rename";
    // The host changes nothing: the name of the row is what it was.
    l.press(UiKey::F2);
    l.stage.type("Door");
    l.press(UiKey::Enter);
    REQUIRE(l.last.renamed);
    CHECK(l.last.renamed->value == "Door");
    l.last = {};
    l.press(UiKey::F2);
    CHECK(l.stage.at(field + "/box/text").text == "Row 2");
    l.stage.type("Window");  // over the whole name, which is selected
    l.press(UiKey::Enter);
    REQUIRE(l.last.renamed);
    CHECK(l.last.renamed->value == "Window");

    // The host takes it, and the next rename is of the new name.
    l.model.items[2].text = "Window";
    l.model.changed();
    l.stage.frame();
    l.last = {};
    l.press(UiKey::F2);
    CHECK(l.stage.at(field + "/box/text").text == "Window");
    l.stage.type("Gate");
    l.press(UiKey::Enter);
    REQUIRE(l.last.renamed);
    CHECK(l.last.renamed->value == "Gate");
}

TEST_CASE("list: an Escape or a row that goes cancels the edit of a rename") {
    Listed l(10, [](ListProps& p) { p.renamable = true; });
    l.click("k2");
    l.press(UiKey::F2);
    l.stage.ui.take_edits();
    l.stage.type("Door");
    l.press(UiKey::Escape);
    l.stage.frame();
    CHECK(edits(l.stage.ui) == "begin \"Row 2\"\nchange \"Door\"\ncancel \"Row 2\"\n");
    CHECK_FALSE(l.last.renamed);

    l.press(UiKey::F2);
    l.stage.type("Lost");
    l.model.items.erase(l.model.items.begin() + 2);
    l.model.changed();
    l.stage.frame();
    l.stage.frame();
    CHECK(edits(l.stage.ui) == "begin \"Row 2\"\nchange \"Lost\"\ncancel \"Row 2\"\n");
    CHECK_FALSE(l.last.renamed);
    CHECK_FALSE(l.stage.ui.editing("test/" + Listed::row("k2") + "/rename"));
}

TEST_CASE("list: a held Enter that ended a rename activates nothing") {
    Listed l(10, [](ListProps& p) { p.renamable = true; });
    l.click("k2");
    l.press(UiKey::F2);
    l.stage.type("Door");
    l.press(UiKey::Enter);
    l.last = {};
    l.stage.ui.feed(InputEvent::key_down(UiKey::Enter, 0, 0.0, true));
    l.stage.frame();
    CHECK_FALSE(l.last.activated);
    l.press(UiKey::Enter);
    CHECK(l.last.activated == "k2");
}

TEST_CASE("list: rows added or reordered during a rename keep the row in view and give nothing") {
    Listed l(100, [](ListProps& p) { p.renamable = true; });
    l.click("k5");
    l.press(UiKey::F2);
    l.stage.ui.take_edits();
    l.stage.type("Half");
    const std::string field = Listed::row("k5") + "/rename";
    const auto still_typing = [&] {
        l.stage.frame();
        l.stage.frame();
        CHECK_FALSE(l.last.renamed);
        CHECK(l.shows("k5"));
        CHECK(l.stage.has(field));
        CHECK(l.stage.ui.focus() == "test/" + field);
    };
    std::vector<VectorModel::Item> added;
    for (int i = 0; i < 30; ++i) added.push_back({"new" + std::to_string(i), "New", {}});
    l.model.items.insert(l.model.items.begin(), added.begin(), added.end());  // pushed out below
    l.model.changed();
    still_typing();
    std::reverse(l.model.items.begin(), l.model.items.end());
    l.model.changed();
    still_typing();
    l.model.items.erase(l.model.items.begin(), l.model.items.begin() + 80);  // and above
    l.model.changed();
    still_typing();
    CHECK(edits(l.stage.ui) == "begin \"Row 5\"\nchange \"Half\"\n");
    l.press(UiKey::Enter);
    REQUIRE(l.last.renamed);
    CHECK(l.last.renamed->value == "Half");
}

// ---- A callback that changes the model -------------------------------------------------------------------------------

namespace {

// Says so when it is asked for a row it does not have.
struct Strict : VectorModel {
    mutable bool outside = false;
    bool has(std::size_t row) const {
        outside = outside || row >= items.size();
        return row < items.size();
    }
    std::string key(std::size_t row) const override { return has(row) ? items[row].key : std::string("?"); }
    std::string text(std::size_t row) const override { return has(row) ? items[row].text : std::string(); }
    std::optional<Icon> icon(std::size_t row) const override { return has(row), std::nullopt; }
    void erase(const std::string& k) {
        if (const auto i = index_of(k)) items.erase(items.begin() + std::ptrdiff_t(*i));
        changed();
    }
};

struct StrictFiles : Files {
    mutable bool outside = false;
    bool has(std::size_t i) const {
        outside = outside || i >= files.size();
        return i < files.size();
    }
    std::string key(std::size_t i) const override { return has(i) ? files[i].name : std::string("?"); }
    std::string text(std::size_t i) const override { return key(i); }
    std::string cell(std::size_t i, std::string_view column) const override {
        return has(i) ? Files::cell(i, column) : std::string();
    }
    void erase(const std::string& k) {
        if (const auto i = index_of(k)) files.erase(files.begin() + std::ptrdiff_t(*i));
        ++changes;
    }
};

struct StrictFolders : Folders {
    mutable bool outside = false;
    std::string text(std::string_view key) const override {
        outside = outside || !parent(key);
        return std::string(key);
    }
    void erase(const std::string& key) {
        for (const std::string& k : std::vector<std::string>(children[key])) erase(k);
        children.erase(key);
        for (auto& [name, list] : children) list.erase(std::remove(list.begin(), list.end(), key), list.end());
        ++changes;
    }
};

bool pressed_delete(Ui& ui) { return button(ui, "del", {.name = literal_text("Delete"), .icon = Icon::Close}).clicked; }

void press_and_build(Stage& s, const std::string& id) {
    s.click_on(id);
    s.frame();
    s.frame();
}

}  // namespace

TEST_CASE("list: a button of a row erases it while the rows are declared") {
    Strict model;
    model.items = numbered(5).items;
    Stage s([&](Ui& ui) {
        ListProps props{.name = literal_text("Things"), .model = &model};
        props.tail = [&](Ui& inner, const RowInfo& row) {
            if (pressed_delete(inner)) model.erase(row.key);
        };
        props.layout = toolui_test::sized(200, 240);
        list(ui, "l", props);
    });
    s.frame();
    press_and_build(s, Listed::row("k1") + "/del");
    CHECK(model.count() == 4);
    CHECK_FALSE(model.outside);
    CHECK_FALSE(s.has(Listed::row("k1")));
    CHECK(s.has(Listed::row("k4")));
    press_and_build(s, Listed::row("k4") + "/del");  // the last one
    CHECK(model.count() == 3);
    CHECK_FALSE(model.outside);
    CHECK(s.has(Listed::row("k3")));
    CHECK(s.ui.errors().empty());
}

TEST_CASE("tree: a button of a row erases it while the rows are declared") {
    StrictFolders model;
    static_cast<Folders&>(model) = project();
    Stage s([&](Ui& ui) {
        TreeProps props{.name = literal_text("Files"), .model = &model, .startOpen = true};
        props.tail = [&](Ui& inner, const RowInfo& row) {
            if (pressed_delete(inner)) model.erase(row.key);
        };
        props.layout = toolui_test::sized(240, 320);
        tree(ui, "t", props);
    });
    s.frame();
    press_and_build(s, Treed::row("art") + "/del");
    CHECK_FALSE(model.outside);
    CHECK_FALSE(s.has(Treed::row("oak")));
    CHECK(s.has(Treed::row("main")));
    press_and_build(s, Treed::row("readme") + "/del");  // the last one
    CHECK_FALSE(model.outside);
    CHECK_FALSE(s.has(Treed::row("readme")));
    CHECK(s.has(Treed::row("main")));
    CHECK(s.ui.errors().empty());
}

TEST_CASE("table: a button in a cell erases its row while the rows are declared") {
    StrictFiles model;
    TableState state;
    state.sort = "name";  // the rows are kept in an order of their own
    Stage s([&](Ui& ui) {
        TableProps props;
        props.name = literal_text("Files");
        props.model = &model;
        props.columns = {{"name", literal_text("Name"), 150, 60},
                         {"size", literal_text("Size"), 80, 40},
                         {"kind", literal_text("Kind"), 100, 40}};
        props.state = &state;
        props.cell = [&](Ui& inner, const CellInfo& cell) {
            if (cell.column == "name" && pressed_delete(inner)) model.erase(cell.key);
        };
        props.layout = toolui_test::sized(400, 240);
        table(ui, "t", props);
    });
    s.frame();
    press_and_build(s, Tabled::cell("Alpha.wav", "name") + "/del");
    CHECK(model.count() == 3);
    CHECK_FALSE(model.outside);
    CHECK_FALSE(s.has(Tabled::row("Alpha.wav")));
    press_and_build(s, Tabled::cell("gamma.txt", "name") + "/del");  // the last one
    CHECK(model.count() == 2);
    CHECK_FALSE(model.outside);
    CHECK(s.has(Tabled::row("delta.png")));
    CHECK(s.ui.errors().empty());
}

TEST_CASE("grid: a thumbnail source that erases a row while the tiles are declared") {
    struct Eraser : ThumbnailSource {
        Strict* model = nullptr;
        std::string erase;
        std::optional<Thumbnail> thumbnail(const std::string& key) override {
            if (key == erase) {
                model->erase(key);
                erase.clear();
            }
            return std::nullopt;
        }
    };
    Strict model;
    model.items = numbered(10).items;
    Eraser pictures;
    pictures.model = &model;
    Stage s([&](Ui& ui) {
        GridProps props;
        props.name = literal_text("Assets");
        props.model = &model;
        props.thumbnails = &pictures;
        props.tile = 48;
        props.layout = toolui_test::sized(56 * 4 + 8 * 3 + 8, 240);
        grid(ui, "g", props);
    });
    s.frame();
    for (const char* key : {"k1", "k9"}) {
        pictures.erase = key;
        s.frame();
        s.frame();
        s.frame();
        CHECK_FALSE(model.outside);
        CHECK_FALSE(s.has(Gridded::tile(key)));
        CHECK(s.has(Gridded::tile("k8")));
    }
    CHECK(model.count() == 8);
    CHECK(s.ui.errors().empty());
}

// ---- Keys that are not text, the wheel, what the registry is asked ---------------------------------------------------

TEST_CASE("list: a key that is not UTF-8 is clicked, renamed and asked for") {
    const std::string name = "caf\xe9.png";  // a file name of a Linux disk in Latin-1
    VectorModel model({{"first", "first", {}}, {name, "cafe", {}}});
    Selection selection;
    ListResult last;
    Stage s([&](Ui& ui) {
        ListResult r =
            list(ui, "l", {.name = literal_text("Keys"), .model = &model, .selection = &selection, .renamable = true});
        if (r.context || r.renamed) last = r;
    });
    s.frame();
    std::string id;
    for (const Node& n : s.ui.nodes())
        if (n.role == Role::ListItem && n.name == "cafe") id = std::string(n.id);
    REQUIRE_FALSE(id.empty());
    const Node* row = s.ui.find(id);
    REQUIRE(row);
    const fa::Vec2 at{row->rect.x + 5, row->rect.y + 5};
    s.ui.feed(InputEvent::down(at.x, at.y, 0.0, PointerButton::Secondary));
    s.ui.feed(InputEvent::up(at.x, at.y, 0.0, PointerButton::Secondary));
    s.frame();
    REQUIRE(last.context);
    CHECK(*last.context == name);
    CHECK(selection.cursor == name);
    s.press(UiKey::F2);
    s.frame();
    REQUIRE(s.ui.find(id + "/rename"));
    s.type("Bar");
    s.press(UiKey::Enter);
    REQUIRE(last.renamed);
    CHECK(last.renamed->key == name);
    CHECK(registry_scroll_to(s.ui, id));
}

TEST_CASE("views: the wheel they cannot use goes on to what holds them") {
    VectorModel few = numbered(3), many = numbered(100);
    Files files;
    int which = 0;
    Stage s([&](Ui& ui) {
        NodeDesc panel = toolui_test::box(260, 200);
        panel.layout.scroll = ScrollAxis::Both;
        ui.open("panel", panel);
        if (which == 0) {  // columns wider than the table, rows that all fit
            TableProps props;
            props.name = literal_text("Files");
            props.model = &files;
            props.columns = {{"name", literal_text("Name"), 150, 60}, {"size", literal_text("Size"), 150, 40}};
            props.layout = toolui_test::sized(200, 160);
            table(ui, "v", props);
        } else {  // rows that scroll down and nothing sideways
            ListProps props{.name = literal_text("Things"), .model = &many};
            props.layout = toolui_test::sized(200, 160);
            list(ui, "v", props);
        }
        NodeDesc rest = toolui_test::box(600, 600);
        ui.leaf("rest", rest);
        ui.close();
    });
    const auto wheel = [&](const std::string& over, float dx, float dy) {
        s.frame();
        const fa::Vec2 at = toolui_test::middle(s, over);
        s.ui.feed(InputEvent::wheel(at.x, at.y, dx, dy));
        s.frame();
        s.frame();
    };
    const auto panel = [&] { return s.ui.scroll_offset("test/panel"); };
    s.frame();
    wheel("panel/v/view/rows", 2, 0);
    CHECK(panel().x == 0);  // the table's columns took it
    wheel("panel/v/header", 0, 1);
    CHECK(panel().y > 0);
    s.ui.set_scroll("test/panel", {0, 0});
    wheel("panel/v/view/rows", 0, 1);
    CHECK(panel().y > 0);

    which = 1;
    s.ui.set_scroll("test/panel", {0, 0});
    s.frame();
    wheel("panel/v/view/rows", 0, 1);
    CHECK(panel().y == 0);  // the list's rows took it
    wheel("panel/v/view/rows", 2, 0);
    CHECK(panel().x > 0);
}

TEST_CASE("registry: a row that no view has is an error that names it") {
    Listed l(10);
    const auto none = registry_scroll_to(l.stage.ui, "test/" + Listed::row("k33"));
    REQUIRE_FALSE(none);
    CHECK(none.error().message.find("no row with the key 'k33'") != std::string::npos);
    CHECK(none.error().hint.find("k3") != std::string::npos);

    Treed t;
    const auto node = registry_scroll_to(t.stage.ui, "test/" + Treed::row("rok"));
    REQUIRE_FALSE(node);
    CHECK(node.error().message.find("no node with the key 'rok'") != std::string::npos);
    CHECK(node.error().hint.find("rock") != std::string::npos);
    t.props.filter = "oak";
    t.build();
    const auto hidden = registry_scroll_to(t.stage.ui, "test/" + Treed::row("readme"));
    REQUIRE_FALSE(hidden);
    CHECK(hidden.error().message.find("filter") != std::string::npos);

    Tabled tabled;
    CHECK_FALSE(registry_scroll_to(tabled.stage.ui, "test/" + Tabled::row("gamma.tx")));
    Gridded g(10);
    CHECK_FALSE(registry_scroll_to(g.stage.ui, "test/" + Gridded::tile("k99")));

    // The model went after the build: there is nobody to ask, and nothing is read from it.
    auto model = std::make_unique<VectorModel>(numbered(5).items);
    Stage s([&](Ui& ui) { list(ui, "l", {.name = literal_text("Gone"), .model = model.get()}); });
    model.reset();
    CHECK(registry_scroll_to(s.ui, "test/l/view/rows/k99"));
}

TEST_CASE("list: rows of a height that is no whole number of pixels stay where they are counted") {
    struct Tall : VectorModel {
        float each = 22.0f;
        bool mixed_heights() const override { return true; }
        float height(std::size_t) const override { return each; }
    };
    for (const auto& [scale, height] : {std::pair{1.25f, 22.0f}, std::pair{1.5f, 23.0f}}) {
        CAPTURE(scale);
        Tall model;
        model.items = numbered(1000).items;
        model.each = height;
        Stage s([&](Ui& ui) {
            ListProps props{.name = literal_text("Tall"), .model = &model};
            props.layout = toolui_test::sized(200, 240);
            list(ui, "l", props);
        });
        s.scale = scale;
        s.frame();
        s.frame();
        s.focus("l");
        s.press(UiKey::End);
        s.frame();
        const Node& rows = s.at("l/view/rows");
        const Node& last = s.at(Listed::row("k999"));
        CHECK(std::abs(last.rect.y + last.rect.h - rows.rect.y - rows.rect.h) <= 0.5f);
    }
}

// ---- What a change of the model in the middle of a build leaves ------------------------------------------------------

namespace {

// Types a new name in the field of a row, then has a callback of a row before it change the model once (`bump`): the
// field stays, with its text and the keyboard, and Enter gives the name.
void rename_outlives_a_cut(Stage& s, const std::string& field, bool& bump, const std::optional<Rename>& renamed) {
    REQUIRE(s.has(field));
    s.type("Door");
    bump = true;
    s.frame();  // the one that is cut
    CHECK_FALSE(bump);
    CHECK(s.has(field));
    s.frame();
    s.frame();
    CHECK_FALSE(renamed);
    CHECK(s.ui.focus() == "test/" + field);
    CHECK(s.at(field + "/box/text").text == "Door");
    s.press(UiKey::Enter);
    REQUIRE(renamed);
    CHECK(renamed->value == "Door");
    CHECK(s.ui.errors().empty());
}

}  // namespace

TEST_CASE("list: a rename outlives a build that a callback of another row cuts") {
    VectorModel model = numbered(10);
    Selection selection;
    selection.select("k5");
    selection.cursor = "k5";
    bool bump = false;
    std::optional<Rename> renamed;
    Stage s([&](Ui& ui) {
        ListProps props{.name = literal_text("Things"), .model = &model, .selection = &selection, .renamable = true};
        props.tail = [&](Ui&, const RowInfo& row) {
            if (row.key == "k2" && std::exchange(bump, false)) model.changed();
        };
        if (const ListResult r = list(ui, "l", props); r.renamed) renamed = r.renamed;
    });
    s.focus("l");
    s.press(UiKey::F2);
    rename_outlives_a_cut(s, "l/view/rows/k5/rename", bump, renamed);
}

TEST_CASE("tree: a rename outlives a build that a callback of another row cuts") {
    Folders model = project();
    Selection selection;
    selection.select("readme");
    selection.cursor = "readme";
    bool bump = false;
    std::optional<Rename> renamed;
    Stage s([&](Ui& ui) {
        TreeProps props{.name = literal_text("Project"), .model = &model, .selection = &selection, .renamable = true};
        props.tail = [&](Ui&, const RowInfo& row) {
            if (row.key == "art" && std::exchange(bump, false)) ++model.changes;
        };
        if (const ListResult r = tree(ui, "t", props); r.renamed) renamed = r.renamed;
    });
    s.focus("t");
    s.press(UiKey::F2);
    rename_outlives_a_cut(s, "t/view/rows/readme/rename", bump, renamed);
}

TEST_CASE("table: a rename outlives a build that a cell of another row, or of its own, cuts") {
    for (const bool sameRow : {false, true}) {
        CAPTURE(sameRow);
        Files model;
        Selection selection;
        bool bump = false;
        std::optional<Rename> renamed;
        Stage s([&](Ui& ui) {
            TableProps props{
                .name = literal_text("Files"),
                .model = &model,
                .columns = {{"name", literal_text("Name"), 150, 60}, {"size", literal_text("Size"), 80, 40}},
                .selection = &selection,
                .cells = true,
                .renamable = true};
            props.cell = [&](Ui&, const CellInfo& cell) {
                if (cell.key == (sameRow ? "delta.png" : "beta.png") && cell.column == "name" &&
                    std::exchange(bump, false))
                    ++model.changes;
            };
            if (const TableResult r = table(ui, "t", props); r.renamed) renamed = r.renamed;
        });
        selection.select("delta.png");
        selection.cursor = "delta.png";
        selection.column = "size";
        s.focus("t");
        s.press(UiKey::F2);
        rename_outlives_a_cut(s, Tabled::cell("delta.png", "size") + "/rename", bump, renamed);
    }
}

TEST_CASE("grid: a rename outlives a build that the thumbnail of another tile cuts, and no picture is dropped") {
    struct Bumping : Pictures {
        VectorModel* model = nullptr;
        bool bump = false;
        int drops = 0;
        std::optional<Thumbnail> thumbnail(const std::string& key) override {
            if (key == "k1" && std::exchange(bump, false)) model->changed();
            return Pictures::thumbnail(key);
        }
        void dropped(const std::string& key) override {
            ++drops;
            Pictures::dropped(key);
        }
    } pictures;
    VectorModel model = numbered(10);
    pictures.model = &model;
    Selection selection;
    selection.select("k5");
    selection.cursor = "k5";
    std::optional<Rename> renamed;
    Stage s([&](Ui& ui) {
        const ListResult r = grid(ui, "g",
                                  {.name = literal_text("Assets"),
                                   .model = &model,
                                   .selection = &selection,
                                   .thumbnails = &pictures,
                                   .renamable = true,
                                   .layout = toolui_test::sized(400, 300)});
        if (r.renamed) renamed = r.renamed;
    });
    s.focus("g");
    s.press(UiKey::F2);
    rename_outlives_a_cut(s, "g/view/rows/k5/rename", pictures.bump, renamed);
    CHECK(pictures.drops == 0);
}

TEST_CASE("list: what a drag source does to the rows does not change what the drag is called") {
    Strict model;
    model.items = numbered(5).items;
    std::string label;
    Stage s([&](Ui& ui) {
        ListProps props{.name = literal_text("Things"), .model = &model};
        props.drag = [&](const std::vector<std::string>&) -> std::optional<DragData> {
            while (!model.items.empty()) model.erase(model.items.back().key);
            return DragData{"row", {}, {}};
        };
        props.layout = toolui_test::sized(200, 240);
        list(ui, "l", props);
        if (const DragData* data = ui.drag_data()) label = data->label;
    });
    s.frame();
    const fa::Vec2 from = toolui_test::middle(s, "l/view/rows/k4");
    s.drag(from, {from.x + 40, from.y + 40});
    CHECK(model.count() == 0);
    CHECK_FALSE(model.outside);
    CHECK(label == "Row 4");
}

TEST_CASE("list: a model that changes at every build is asked for no more builds, and says so") {
    VectorModel model = numbered(8);
    bool restless = true;
    Stage s([&](Ui& ui) {
        ListProps props{.name = literal_text("Things"), .model = &model};
        props.content = [&](Ui&, const RowInfo&) {
            if (restless) model.changed();
        };
        props.layout = toolui_test::sized(200, 240);
        list(ui, "l", props);
    });
    int builds = 0;
    for (double now = 1.0; builds < 100 && s.ui.next_frame(now, {s.width, s.height, s.scale}).build; now += 1.0) {
        s.frame();
        ++builds;
    }
    CHECK(builds < 8);
    check_still(s, 200.0);
    CHECK(s.has("l/view/rows/k7"));  // with what there is
    REQUIRE(s.ui.errors().size() == 1);
    CHECK(s.first_error().find("test/l") != std::string::npos);
    CHECK(s.first_error().find("changes in every build") != std::string::npos);
    restless = false;
    s.frame();
    s.frame();
    CHECK(s.ui.errors().empty());
}

TEST_CASE("toolui input: what a scroll area further in used of a diagonal wheel is not given again") {
    Response took;
    Stage s([&](Ui& ui) {
        const auto scroller = [](ScrollAxis axis, float width, float height) {
            NodeDesc d;
            d.layout = toolui_test::sized(width, height);
            d.layout.scroll = axis;
            d.layout.shrink = 0.0f;
            return d;
        };
        ui.open("outer", scroller(ScrollAxis::Y, 200, 200));
        NodeDesc wheel;
        wheel.layout = toolui_test::sized(200, 150);
        wheel.layout.shrink = 0.0f;
        wheel.input.wheel = true;
        wheel.input.wheelAxes = ScrollAxis::Both;
        ui.open("wheel", wheel);
        ui.open("inner", scroller(ScrollAxis::Y, 200, 100));
        ui.leaf("tall", toolui_test::box(200, 1000));
        ui.close();
        ui.close();
        ui.leaf("below", toolui_test::box(200, 1000));
        ui.close();
        const Response r = ui.response("test/outer/wheel");
        if (r.wheel.x != 0.0f || r.wheel.y != 0.0f) took = r;
    });
    s.frame();
    const fa::Vec2 at = toolui_test::middle(s, "outer/wheel/inner");
    s.ui.feed(InputEvent::wheel(at.x, at.y, 1, 1));
    s.frame();
    CHECK(s.ui.scroll_offset("test/outer/wheel/inner").y == 40.0f);
    CHECK(took.wheel.x == 1.0f);
    CHECK(took.wheel.y == 0.0f);
    CHECK(s.ui.scroll_offset("test/outer").y == 0.0f);
}

TEST_CASE("toolui lists: a list from data reads its rows when what is written changes, not at every build") {
    fa::Json items = fa::Json::array();
    for (int i = 0; i < 4999; ++i) items.push_back({{"id", "k" + std::to_string(i)}, {"name", "Row"}});
    fa::Json data = {
        {"kind", "list"}, {"id", "q"}, {"name", "Q"}, {"props", {{"items", items}, {"value", "k3"}, {"height", 200}}}};
    std::uint64_t revision = 1;
    Stage stage([&](Ui& ui) { build_from_data(ui, data, KindTable::standard(), revision); });
    stage.frame();
    const std::string wrong = stage.ui.errors().empty() ? std::string() : stage.ui.errors()[0].to_string();
    REQUIRE(wrong == "");
    std::uint64_t before = stage.ui.work();
    stage.frame();
    CHECK(stage.ui.work() - before < 200);
    data["props"]["items"].push_back("last");
    ++revision;
    before = stage.ui.work();
    stage.frame();
    CHECK(stage.ui.work() - before >= 5000);
    CHECK(stage.ui.errors().empty());
    // A list may be empty: it says so with its placeholder.
    data["props"]["items"] = fa::Json::array();
    ++revision;
    stage.frame();
    CHECK(stage.ui.errors().empty());
}

// ---- What is slow once: made over several builds ---------------------------------------------------------------------

namespace {

// A table whose second column is a scramble of the first: sorting by it moves every row.
struct Scrambled : TableModel {
    std::size_t n = kMany;
    std::uint64_t changes = 0;
    std::size_t count() const override { return n; }
    std::string key(std::size_t i) const override { return std::to_string(i); }
    std::optional<std::size_t> index_of(std::string_view key) const override {
        const std::size_t i = std::strtoul(std::string(key).c_str(), nullptr, 10);
        return i < n ? std::optional<std::size_t>(i) : std::nullopt;
    }
    std::string text(std::size_t i) const override { return key(i); }
    std::string cell(std::size_t i, std::string_view) const override { return std::to_string((i * 7919) % 100000); }
    std::uint64_t revision() const override { return changes; }

    // The keys as a sort by "b" leaves them.
    std::vector<std::string> sorted(bool down) const {
        std::vector<std::string> out;
        for (std::size_t i = 0; i < n; ++i) out.push_back(key(i));
        std::sort(out.begin(), out.end(), [&](const std::string& a, const std::string& b) {
            const long x = (std::stol(a) * 7919) % 100000, y = (std::stol(b) * 7919) % 100000;
            if (x != y) return down ? x > y : x < y;
            return a < b;
        });
        return out;
    }
};

struct Sorting {
    Scrambled model;
    TableState state;
    Selection selection;
    bool settled = false;
    std::size_t first = 0;
    Stage stage;

    Sorting()
        : stage([this](Ui& ui) {
              const TableResult r = table(ui, "t",
                                          {.name = literal_text("Many"),
                                           .model = &model,
                                           .columns = {{"b", literal_text("B"), 100}},
                                           .state = &state,
                                           .selection = &selection,
                                           .layout = toolui_test::sized(240, 240)});
              settled = r.settled;
              first = r.first;
          }) {
        stage.frame();
        stage.focus("t");
        stage.frame();
    }
    int settle() {
        int builds = 0;
        while (!settled && builds < 100000) stage.frame(), ++builds;
        CHECK(settled);
        return builds;
    }
    // Every key, as the rows are shown now.
    std::vector<std::string> shown() {
        selection.clear();
        stage.press(UiKey::A, stage.mod());
        REQUIRE(selection.keys.rows() != nullptr);
        return selection.keys.rows()->keys;
    }
};

// Folders of files that answers about a parent at once.
struct Shelves : TreeModel {
    std::size_t folders = 100, files = 1000;
    std::uint64_t changes = 0;
    std::size_t child_count(std::string_view key) const override {
        return key.empty() ? folders : key.find('.') == std::string_view::npos ? files : 0;
    }
    std::string child(std::string_view key, std::size_t i) const override {
        return key.empty() ? "d" + std::to_string(i) : std::string(key) + "." + std::to_string(i);
    }
    std::optional<std::string> parent(std::string_view key) const override {
        const std::size_t dot = key.find('.');
        return std::string(dot == std::string_view::npos ? std::string_view{} : key.substr(0, dot));
    }
    std::string text(std::string_view key) const override { return std::string(key); }
    std::uint64_t revision() const override { return changes; }
};

struct Shelved {
    Shelves model;
    OpenKeys open;
    std::string filter;
    Selection selection;
    bool settled = false;
    Stage stage;

    explicit Shelved(bool startOpen = true)
        : stage([this, startOpen](Ui& ui) {
              settled = tree(ui, "t",
                             {.name = literal_text("Shelves"),
                              .model = &model,
                              .selection = &selection,
                              .open = &open,
                              .startOpen = startOpen,
                              .filter = filter,
                              .layout = toolui_test::sized(240, 240)})
                            .settled;
          }) {}
    int settle() {
        int builds = 0;
        while (!settled && builds < 100000) stage.frame(), ++builds;
        CHECK(settled);
        stage.frame();
        return builds;
    }
    bool shows(const std::string& key) { return stage.has("t/view/rows/" + key); }
};

}  // namespace

TEST_CASE("table: a large sort takes several builds, and the old order is shown until it is whole") {
    Sorting s;
    CHECK(s.settled);
    s.state.sort = "b";
    s.stage.frame();
    CHECK_FALSE(s.settled);
    CHECK(s.stage.has("t/view/rows/0"));
    CHECK(s.stage.has("t/view/rows/1"));  // the model's order still
    CHECK(s.shown()[1] == "1");           // never a part of the new one
    CHECK_FALSE(s.settled);
    CHECK(s.settle() > 1);
    s.stage.frame();
    const std::vector<std::string> up = s.model.sorted(false);
    CHECK(s.shown() == up);

    // The other way round: the order had stays meanwhile.
    s.state.descending = true;
    s.stage.frame();
    CHECK_FALSE(s.settled);
    CHECK(s.shown() == up);
    s.settle();
    CHECK(s.shown() == s.model.sorted(true));

    // A model that changes in every build is sorted too, still a part in each: the first row ends being one of the
    // least, and the order is exact once the model rests.
    s.state.descending = false;
    s.stage.frame();
    const std::string last = s.shown().front();
    int builds = 0;
    for (; builds < 100000 && s.shown().front() == last; ++builds) {
        CHECK_FALSE(s.settled);
        s.model.n = builds % 3 == 0 ? s.model.n + 2 : s.model.n - 1;
        ++s.model.changes;
        s.stage.frame();
    }
    CHECK(builds > 3);
    CHECK(builds < 100000);
    s.settle();
    s.stage.frame();
    CHECK(s.shown() == s.model.sorted(false));
}

TEST_CASE("table: a row asked for during a long sort is in sight when the sort ends") {
    Sorting s;
    s.state.sort = "b";
    s.stage.frame();
    REQUIRE_FALSE(s.settled);
    REQUIRE(registry_scroll_to(s.stage.ui, "test/t/view/rows/20000"));
    s.stage.frame();
    CHECK(s.stage.has("t/view/rows/20000"));
    CHECK_FALSE(s.settled);
    s.settle();
    s.stage.frame();
    s.stage.frame();
    CHECK(s.stage.has("t/view/rows/20000"));
}

TEST_CASE("list: a range selected in a model that is gone is not taken for rows of the next one") {
    const Counted rows;
    Selection selection;
    const ListModel* model = &rows;
    Stage s([&](Ui& ui) { list(ui, "x", {.name = literal_text("L"), .model = model, .selection = &selection}); });
    s.focus("x");
    s.press(UiKey::A, s.mod());
    s.frame();
    REQUIRE(selection.keys.rows() != nullptr);
    CHECK(s.at("x/view/rows/k2").selected);
    // The same address, count and revision, of a model that is no more: only its life tells it.
    auto held = std::make_shared<KeySet::Rows>();
    held->model = &rows;
    held->life = Counted().watch();
    held->count = rows.count();
    held->revision = rows.revision();
    for (std::size_t i = 0; i < 5000; ++i) held->keys.push_back("other" + std::to_string(i));
    held->keys[1] = "k3";
    selection.keys = KeySet(std::move(held), {});
    s.frame();
    CHECK_FALSE(s.at("x/view/rows/k1").selected);
    CHECK(s.at("x/view/rows/k3").selected);
}

TEST_CASE("tree: one that changes in every build is still read a part in each") {
    Shelved s;
    s.settle();
    ++s.model.changes;
    s.stage.frame();
    REQUIRE_FALSE(s.settled);
    // One more file in each folder at every build: its list still ends, and shows some of what is new.
    int builds = 0;
    for (; builds < 100000 && !s.shows("d0.1000"); ++builds) {
        ++s.model.files;
        ++s.model.changes;
        s.stage.frame();
        CHECK_FALSE(s.settled);
        REQUIRE(registry_scroll_to(s.stage.ui, "test/t/view/rows/d0.999"));
    }
    CHECK(builds > 3);
    CHECK(builds < 100000);
    // Fewer nodes while it is being read: none that left is asked about.
    s.model.files = 0;
    ++s.model.changes;
    s.stage.frame();
    s.settle();
    REQUIRE(registry_scroll_to(s.stage.ui, "test/t/view/rows/d0"));
    s.stage.frame();
    CHECK(s.shows("d1"));  // the folders are together now that they are empty
    CHECK_FALSE(s.shows("d0.0"));
}

TEST_CASE("list: 100,000 rows are selected without a set of them, and behave as one") {
    const Counted rows;
    Selection selection;
    Stage s([&](Ui& ui) { list(ui, "x", {.name = literal_text("L"), .model = &rows, .selection = &selection}); });
    s.focus("x");
    s.press(UiKey::A, s.mod());
    s.frame();
    REQUIRE(selection.keys.rows() != nullptr);
    CHECK(selection.keys.plain() == nullptr);
    CHECK(selection.size() == kMany);
    CHECK(selection.contains("k0"));
    CHECK(selection.contains("k99999"));
    CHECK_FALSE(selection.contains("k100000"));
    CHECK(std::size_t(std::distance(selection.keys.begin(), selection.keys.end())) == kMany);
    CHECK(s.at("x/view/rows/k2").selected);

    Selection copy = selection;
    CHECK(copy.keys == selection.keys);
    CHECK(copy.keys.erase("k0") == 1);
    CHECK(copy.keys.erase("k0") == 0);
    CHECK(copy.keys.erase("nothing") == 0);
    CHECK(*copy.keys.begin() == "k1");
    CHECK(copy.size() == kMany - 1);
    CHECK_FALSE(copy.keys == selection.keys);
    CHECK(copy.keys.insert("other"));
    CHECK_FALSE(copy.keys.insert("other"));
    CHECK_FALSE(copy.keys.insert("k5"));
    CHECK(copy.keys.insert("k0"));
    CHECK(copy.size() == kMany + 1);
    CHECK(copy.keys.count("k0") == 1);
    copy.keys.erase("other");
    CHECK(copy.keys == selection.keys);
    CHECK(copy.keys == KeySet(std::make_shared<KeySet::Rows>(*selection.keys.rows()), {}));
    copy.clear();
    CHECK(copy.keys.empty());
    CHECK(copy.keys.begin() == copy.keys.end());

    // A toggled row and a range that adds to what there is.
    s.press(UiKey::Home);
    s.frame();
    CHECK(selection.size() == 1);
    CHECK(selection.keys.plain() != nullptr);
    s.press(UiKey::End, mods::kShift);
    s.frame();
    CHECK(selection.size() == kMany);
}

TEST_CASE("list: a typed name that is far down is found over several builds") {
    const Counted rows;
    Selection selection;
    bool settled = false;
    Stage s([&](Ui& ui) {
        settled = list(ui, "x", {.name = literal_text("L"), .model = &rows, .selection = &selection}).settled;
    });
    s.focus("x");
    s.type("Row number 99990");
    CHECK_FALSE(settled);
    for (int i = 0; i < 20 && !settled; ++i) s.frame();
    CHECK(settled);
    CHECK(selection.cursor == "k99990");

    // One that is not there ends too; a key that moves the cursor ends a search at once.
    s.press(UiKey::Home);
    s.ui.next_frame(100.0, {s.width, s.height, s.scale});
    s.type("zebra");
    for (int i = 0; i < 20 && !settled; ++i) s.frame();
    CHECK(settled);
    CHECK(selection.cursor == "k0");
    s.ui.next_frame(200.0, {s.width, s.height, s.scale});
    s.type("Row number 99991");
    CHECK_FALSE(settled);
    s.press(UiKey::Down);
    s.frame();
    CHECK(settled);
    CHECK(selection.cursor == "k1");
}

TEST_CASE("tree: a large one is read over several builds, and the old rows stay until the new are whole") {
    Shelved s;
    s.stage.frame();
    CHECK_FALSE(s.settled);
    CHECK(s.shows("d0"));  // the first rows, while the rest are read
    CHECK(s.settle() > 1);

    // A filter: the rows before it until it is done, and typing on starts again without waiting.
    s.filter = "d99.99";
    s.stage.frame();
    CHECK_FALSE(s.settled);
    CHECK(s.shows("d0.1"));
    s.filter = "d99.999";
    s.stage.frame();
    CHECK_FALSE(s.settled);
    s.settle();
    CHECK(s.shows("d99"));
    CHECK(s.shows("d99.999"));
    CHECK_FALSE(s.shows("d0"));
    s.filter.clear();
    s.stage.frame();
    s.settle();
    CHECK(s.shows("d0.1"));

    // Folders closed one after another while the list is being made: what was being made goes on, then another is.
    s.open.set("d0", false, true);
    s.stage.frame();
    CHECK_FALSE(s.settled);
    CHECK(s.shows("d0.1"));
    for (int i = 1; i <= 3; ++i) {
        CHECK_FALSE(s.settled);
        s.open.set("d" + std::to_string(i), false, true);
        s.stage.frame();
    }
    CHECK_FALSE(s.settled);
    s.settle();
    CHECK(s.shows("d2"));
    CHECK_FALSE(s.shows("d0.1"));
    CHECK(s.stage.ui.errors().empty());

    // Rows that left the model are not asked about while the old list is shown.
    s.model.folders = 50;
    ++s.model.changes;
    s.stage.frame();
    s.settle();
    CHECK(s.stage.ui.errors().empty());
}

TEST_CASE("list: two rows with one key are told once, and each is pressed where it is") {
    Listed l(5);
    l.model.items = {{"a", "First", {}}, {"b", "Second", {}}, {"a", "Third", {}}, {"c", "Fourth", {}}};
    l.model.changed();
    l.stage.frame();
    REQUIRE(l.stage.ui.errors().size() == 1);
    CHECK(l.stage.ui.errors()[0].message.find("'a'") != std::string::npos);
    CHECK(l.rows_declared == 4);
    CHECK(l.shows("a~~2"));  // the second of the two has a node of its own

    l.click("a~~2");
    CHECK(l.chosen() == "a");
    l.press(UiKey::Down);
    CHECK(l.selection.cursor == "c");  // from where it was pressed, not from the first of the two
    l.click("a~~2");
    l.press(UiKey::Up);
    CHECK(l.selection.cursor == "b");
    l.click("a~~2");
    l.click("c", mods::kShift);
    CHECK(l.chosen() == "a c");  // the range starts at the third row, so "b" is not in it
}

namespace {

// A model whose rows show one text and offer another to be renamed.
struct Titled : VectorModel {
    std::string edit_text(std::size_t i) const override { return "new " + items[i].key; }
    std::string tip(std::size_t i) const override { return "key " + items[i].key; }
};

}  // namespace

TEST_CASE("list: the owner asks for a rename, and the field starts with the model's text for it") {
    Titled model;
    model.items.push_back({"a", "Door (wood)", {}});
    model.items.push_back({"b", "Wall", {}});
    Selection selection;
    std::optional<std::string> ask;
    ListResult last;
    std::string field;
    Stage stage([&](Ui& ui) {
        ListProps props;
        props.name = literal_text("Things");
        props.model = &model;
        props.selection = &selection;
        props.renamable = true;
        props.rename = std::exchange(ask, std::nullopt);
        props.layout = toolui_test::sized(200, 240);
        const ListResult r = list(ui, "l", props);
        field = r.renameField;
        if (r.renamed) last = r;
    });
    stage.frame();
    CHECK(field.empty());
    // A row with a tip is still pressed as a whole.
    toolui_test::click(stage, "l/view/rows/b/label");
    stage.frame();
    CHECK(selection.keys.contains("b"));
    ask = "a";
    stage.ui.invalidate();
    stage.frame();
    stage.frame();
    CHECK(field == "test/l/view/rows/a/rename");
    CHECK(stage.ui.focus() == field);
    stage.press(UiKey::End);
    stage.type("x");  // typed after the model's text, which is what the field started with
    stage.press(UiKey::Enter);
    stage.frame();
    REQUIRE(last.renamed);
    CHECK(last.renamed->key == "a");
    CHECK(last.renamed->value == "new ax");
    CHECK(field.empty());
}

TEST_CASE("list: a click beside the rows with Shift or the command key takes nothing away") {
    Listed l(3);
    l.click("k1");
    const Node& rows = l.stage.at("l/view/rows");
    const fa::Vec2 below{rows.rect.x + 10, rows.rect.y + rows.rect.h - 5};
    for (const std::uint8_t held : {std::uint8_t(mods::kShift), l.stage.mod()}) {
        l.stage.ui.feed(InputEvent::down(below.x, below.y, l.time, PointerButton::Primary, held));
        l.stage.ui.feed(InputEvent::up(below.x, below.y, l.time, PointerButton::Primary, held));
        l.time += 1.0;
        l.stage.frame();
        CHECK(l.chosen() == "k1");
    }
}

// ---- A name with an extension, and a name that is refused -------------------------------------------------------------

namespace {

// Rows whose text is a file's name: F2 selects what comes before the extension.
class NamedFiles : public VectorModel {
public:
    std::size_t edit_select(std::size_t row) const override {
        const std::size_t dot = items[row].text.rfind('.');
        return dot == std::string::npos ? 0 : dot;
    }
};

}  // namespace

TEST_CASE("list: a rename selects the part the model says, and a refused name stays in the field") {
    NamedFiles files;
    files.items = {{"a", "wood.png", {}}, {"b", "stone.png", {}}};
    Selection selection;
    ListResult last;
    Stage s([&](Ui& ui) {
        ListProps p;
        p.name = literal_text("Files");
        p.model = &files;
        p.selection = &selection;
        p.renamable = true;
        p.renameCheck = [](const Rename& r) {
            return r.value.starts_with("bad") ? literal_text("Not that one.") : Text{};
        };
        p.layout = toolui_test::sized(200, 240);
        const ListResult r = list(ui, "l", p);
        if (r.renamed) last = r;
    });
    s.frame();
    s.frame();
    const std::string field = "l/view/rows/a/rename";
    const auto press = [&](UiKey k) {
        s.press(k);
        s.frame();
    };
    const fa::Vec2 at = toolui_test::middle(s, "l/view/rows/a");
    s.drag(at, at);
    s.frame();
    press(UiKey::F2);
    REQUIRE(s.has(field));
    s.type("oak");  // only the stem is selected: the extension stays
    CHECK_FALSE(s.has(field + "/error"));
    press(UiKey::Enter);
    REQUIRE(last.renamed);
    CHECK(last.renamed->value == "oak.png");

    last = {};
    press(UiKey::F2);
    s.type("bad");
    s.frame();
    REQUIRE(s.has(field + "/error"));
    press(UiKey::Enter);
    CHECK_FALSE(last.renamed);
    CHECK(s.has(field));  // still open, to be corrected
    press(UiKey::Escape);
    CHECK_FALSE(s.has(field));
    CHECK_FALSE(last.renamed);

    // The keyboard leaves a field whose name is refused: the rename is given up.
    press(UiKey::F2);
    s.type("bad");
    const fa::Vec2 other = toolui_test::middle(s, "l/view/rows/b");
    s.drag(other, other);
    s.frame();
    s.frame();
    CHECK_FALSE(s.has(field));
    CHECK_FALSE(last.renamed);
}

TEST_CASE("list: followEnd keeps the last row in sight until the view is scrolled back") {
    Listed l(100, [](ListProps& props) { props.followEnd = true; });
    l.stage.frame();
    CHECK(l.shows("k99"));
    CHECK_FALSE(l.shows("k0"));
    const auto add = [&l](int n) {
        for (int i = 0; i < n; ++i) {
            const std::string k = std::to_string(l.model.items.size());
            l.model.items.push_back({"k" + k, "Row " + k, {}});
        }
        l.model.changed();
        l.stage.frame();
        l.stage.frame();
    };
    add(50);
    CHECK(l.shows("k149"));
    // Scrolled back: the rows seen stay where they are.
    const fa::Vec2 at = toolui_test::middle(l.stage, "l/view/rows");
    l.stage.ui.feed(InputEvent::wheel(at.x, at.y, 0, -3));
    l.stage.frame();
    l.stage.frame();
    CHECK_FALSE(l.shows("k149"));
    REQUIRE(l.shows("k139"));
    add(50);
    CHECK(l.shows("k139"));
    CHECK_FALSE(l.shows("k199"));
    // Down to the end again: it goes on with them.
    for (int i = 0; i < 100; ++i) {
        l.stage.ui.feed(InputEvent::wheel(at.x, at.y, 0, 30));
        l.stage.frame();
    }
    CHECK(l.shows("k199"));
    add(50);
    CHECK(l.shows("k249"));
}

// ---- Spreadsheet tables ----------------------------------------------------------------------------------------------

namespace {

// `rows` by `columns` cells that are only kept when written; "c0" is not edited and "c1" is dragged.
struct Cells : TableModel {
    std::size_t rows = 0;
    std::map<std::pair<std::size_t, std::string>, std::string> written;
    mutable std::size_t asked = 0;
    std::uint64_t changes = 0;

    std::size_t count() const override { return rows; }
    std::string key(std::size_t i) const override { return "r" + std::to_string(i); }
    std::optional<std::size_t> index_of(std::string_view key) const override {
        if (key.size() < 2 || key[0] != 'r') return std::nullopt;
        const std::size_t i = std::size_t(std::strtoul(std::string(key.substr(1)).c_str(), nullptr, 10));
        return i < rows ? std::optional<std::size_t>(i) : std::nullopt;
    }
    std::string text(std::size_t i) const override { return key(i); }
    std::string cell(std::size_t i, std::string_view column) const override {
        ++asked;
        const auto it = written.find({i, std::string(column)});
        return it != written.end() ? it->second : std::to_string(i) + " " + std::string(column);
    }
    bool can_edit(std::size_t, std::string_view column) const override { return column != "c0"; }
    bool scrubs(std::size_t, std::string_view column) const override { return column == "c1"; }
    std::uint64_t revision() const override { return changes; }
};

struct Spread {
    Cells model;
    Selection selection;
    TableState state;
    TableProps props;
    std::optional<Rename> renamed;
    std::optional<TableScrub> scrubbed;
    std::optional<TableHeaderClick> header;
    std::optional<std::string> pasted, activated, copied;
    std::vector<std::string> removed;
    std::string editing;
    Stage stage;

    Spread(std::size_t rows, int columns, float width = 500)
        : stage([this](Ui& ui) {
              TableResult r = table(ui, "t", props);
              if (r.renamed) renamed = r.renamed;
              if (r.scrub) scrubbed = r.scrub;
              if (r.headerClicked) header = r.headerClicked;
              if (r.pasted) pasted = r.pasted;
              if (r.activated) activated = r.activated;
              if (r.copied) copied = r.copied;
              if (!r.remove.empty()) removed = r.remove;
              editing = r.editing;
          }) {
        model.rows = rows;
        props.name = literal_text("Sheet");
        props.model = &model;
        for (int c = 0; c < columns; ++c)
            props.columns.push_back({"c" + std::to_string(c), literal_text("C" + std::to_string(c)), 100, 40});
        props.state = &state;
        props.selection = &selection;
        props.cells = props.edit = props.renamable = true;
        props.frozen = 1;
        props.layout = toolui_test::sized(width, 240);
        build();
    }
    void build() {
        stage.frame();
        stage.frame();
    }
    static std::string cell(int row, int column) {
        return table_cell_id("t", "r" + std::to_string(row), "c" + std::to_string(column), column == 0);
    }
    void click(int row, int column, std::uint8_t mods = 0) {
        const fa::Vec2 at = toolui_test::middle(stage, cell(row, column));
        stage.ui.feed(InputEvent::move(at.x, at.y));
        stage.ui.feed(InputEvent::down(at.x, at.y, time, PointerButton::Primary, mods));
        stage.ui.feed(InputEvent::up(at.x, at.y, time, PointerButton::Primary, mods));
        time += 1.0;
        build();
    }
    void press(UiKey k, std::uint8_t mods = 0) {
        stage.press(k, mods);
        build();
    }
    void type(const std::string& text) {
        stage.type(text);
        build();
    }
    std::string cursor() const { return selection.cursor + " " + selection.column; }
    double time = 1.0;
};

}  // namespace

TEST_CASE("table: 100,000 rows by 200 columns declare what 20 by 8 declare") {
    Spread few(20, 8), large(100000, 200);
    CHECK(large.stage.ui.errors().empty());
    for (Spread* s : {&few, &large}) {
        s->stage.ui.invalidate();
        s->build();
    }
    CHECK(few.stage.ui.nodes().size() == large.stage.ui.nodes().size());
    large.model.asked = 0;
    large.stage.ui.invalidate();
    large.build();
    CHECK(large.model.asked < 200);
    CHECK_FALSE(large.stage.has(Spread::cell(0, 150)));
    // The far end is reached and the node count stays.
    CHECK(registry_scroll_to(large.stage.ui, "test/" + table_header_id("t", "c199", false)));
    large.build();
    CHECK(large.stage.has(Spread::cell(0, 199)));
    CHECK_FALSE(large.stage.has(Spread::cell(0, 2)));
    CHECK(large.stage.has(Spread::cell(0, 0)));
    CHECK(large.stage.ui.nodes().size() <= few.stage.ui.nodes().size() + 16);
    // The columns keep their places: the last one ends at the right edge of the table.
    const Node& last = large.stage.at(Spread::cell(0, 199));
    CHECK(last.rect.x + last.rect.w <= 500.5f);
    CHECK(last.rect.x + last.rect.w > 470.0f);
}

TEST_CASE("table: typing replaces a cell and Enter, Tab and the arrows go on from it") {
    Spread s(20, 8);
    s.click(2, 2);
    CHECK(s.cursor() == "r2 c2");
    s.type("4");
    CHECK_FALSE(s.editing.empty());
    s.type("2");
    s.press(UiKey::Enter);
    REQUIRE(s.renamed);
    CHECK(s.renamed->key == "r2");
    CHECK(s.renamed->column == "c2");
    CHECK(s.renamed->value == "42");
    CHECK(s.cursor() == "r3 c2");
    CHECK(s.editing.empty());
    s.renamed.reset();
    s.type("a");
    s.press(UiKey::Tab);
    REQUIRE(s.renamed);
    CHECK(s.renamed->value == "a");
    CHECK(s.cursor() == "r3 c3");
    s.type("b");
    s.press(UiKey::Tab, mods::kShift);
    CHECK(s.renamed->value == "b");
    CHECK(s.cursor() == "r3 c2");
    s.type("c");
    s.press(UiKey::Down);
    CHECK(s.cursor() == "r4 c2");
    s.type("d");
    s.press(UiKey::Left);  // typing started it: the arrows move
    CHECK(s.renamed->value == "d");
    CHECK(s.cursor() == "r4 c1");
    s.type("e");
    s.press(UiKey::Enter, mods::kShift);
    CHECK(s.cursor() == "r3 c1");
}

TEST_CASE("table: a burst of typing and Enter in one frame writes all of it") {
    Spread s(20, 8);
    s.click(1, 3);
    const std::string field = s.cell(1, 3);
    s.stage.ui.feed(InputEvent::typed("h"));
    s.stage.ui.feed(InputEvent::typed("ola"));
    toolui_test::key(s.stage, UiKey::Backspace, 0);
    toolui_test::key(s.stage, UiKey::Enter, 0);
    s.build();
    REQUIRE(s.renamed);
    CHECK(s.renamed->value == "hol");
    CHECK(s.cursor() == "r2 c3");
}

TEST_CASE("table: Enter and F2 edit the text of the cell, Escape gives up, the arrows stay in the text") {
    Spread s(20, 8);
    s.click(0, 2);
    s.press(UiKey::Enter);
    CHECK_FALSE(s.editing.empty());
    s.press(UiKey::Left);
    CHECK_FALSE(s.editing.empty());
    CHECK(s.cursor() == "r0 c2");
    s.press(UiKey::Escape);
    CHECK(s.editing.empty());
    CHECK_FALSE(s.renamed);
    s.press(UiKey::F2);
    CHECK_FALSE(s.editing.empty());
    s.press(UiKey::Escape);
    // A column that is not edited as text gives the cell to the host.
    s.click(0, 0);
    s.press(UiKey::Enter);
    CHECK(s.editing.empty());
    REQUIRE(s.activated);
    CHECK(*s.activated == "r0");
    s.type("x");
    CHECK(s.editing.empty());
    CHECK(s.cursor() == "r0 c0");
}

TEST_CASE("table: the host starts an edit and Delete is its to decide") {
    Spread s(20, 8);
    s.click(5, 2);
    s.press(UiKey::Delete);
    CHECK(s.removed == std::vector<std::string>{"r5"});
    s.props.rename = "r5";
    s.stage.ui.invalidate();
    s.stage.frame();
    s.props.rename.reset();
    s.build();
    CHECK_FALSE(s.editing.empty());
}

TEST_CASE("table: copy quotes as a spreadsheet does and paste gives the clipboard's text") {
    Spread s(20, 8);
    s.model.written[{0, "c2"}] = "a\tb";
    s.model.written[{0, "c3"}] = "say \"x\"\nmore";
    s.click(0, 2);
    s.click(0, 3, mods::kShift);
    s.press(UiKey::C, s.stage.mod());
    REQUIRE(s.copied);
    CHECK(*s.copied == "\"a\tb\"\t\"say \"\"x\"\"\nmore\"");
    s.press(UiKey::V, s.stage.mod());
    REQUIRE(s.pasted);
    CHECK(*s.pasted == *s.copied);
}

TEST_CASE("table: a header click says which column, and dragging a number cell scrubs it") {
    Spread s(20, 8);
    const fa::Vec2 head = toolui_test::middle(s.stage, table_header_id("t", "c2", false));
    s.stage.click_on(table_header_id("t", "c2", false));
    s.build();
    REQUIRE(s.header);
    CHECK(s.header->column == "c2");
    const fa::Vec2 from = toolui_test::middle(s.stage, Spread::cell(1, 1));
    s.stage.ui.feed(InputEvent::move(from.x, from.y));
    s.stage.ui.feed(InputEvent::down(from.x, from.y));
    s.stage.frame();
    s.stage.ui.feed(InputEvent::move(from.x + 30, from.y));
    s.stage.frame();
    REQUIRE(s.scrubbed);
    CHECK(s.scrubbed->key == "r1");
    CHECK(s.scrubbed->column == "c1");
    CHECK(s.scrubbed->distance == 30.0f);
    CHECK(s.scrubbed->phase == TableScrub::Phase::Move);
    s.stage.ui.feed(InputEvent::up(from.x + 30, from.y));
    s.stage.frame();
    CHECK(s.scrubbed->phase == TableScrub::Phase::End);
    CHECK(head.y < from.y);
}
