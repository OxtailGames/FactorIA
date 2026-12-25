#include <algorithm>
#include <map>
#include <set>
#include <string>
#include <vector>

#include "fa/platform/clipboard.h"
#include "fa/toolui/widgets/lists.h"
#include "widgets_test_support.h"

using namespace fa::toolui;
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
    CHECK(s.at("l/view/rows/k0").rect.h == 48);
    CHECK(s.at("l/view/rows/k1").rect.h == 24);
    CHECK(s.at("l/view/rows/k1").rect.y - s.at("l/view/rows/k0").rect.y == 48);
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
    l.click("k5");
    REQUIRE(l.last.renamed);
    CHECK(l.last.renamed->value == "Gate");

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
    Stage s([&](Ui& ui) {
        declared = tree(ui, "t",
                        {.name = literal_text("Many"), .model = &f, .selection = &selection, .startOpen = true,
                         .layout = toolui_test::sized(240, 240)})
                       .declared;
    });
    s.frame();
    s.frame();
    CHECK(declared <= 13);
    CHECK(s.ui.nodes().size() < 80);
    s.focus("t");
    s.press(UiKey::End);
    s.frame();
    CHECK(selection.cursor == "a99.999");
    CHECK(s.has("t/view/rows/a99.999"));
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
    CHECK(t.stage.at(Treed::row("code") + "/eye").rect.x > t.stage.at(Treed::row("code") + "/body").rect.x);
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
              if (r.activated || r.renamed || r.dropped || r.changed || r.copied || r.headerContext || !r.remove.empty())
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
    CHECK(t.state.width["name"] > 60);
    CHECK(t.state.width["name"] < 150);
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
    Stage s([&](Ui& ui) {
        declared = table(ui, "t",
                         {.name = literal_text("Big"), .model = &model,
                          .columns = {{"a", literal_text("A"), 100}, {"b", literal_text("B"), 100}}, .state = &state,
                          .selection = &selection, .layout = toolui_test::sized(240, 240)})
                       .declared;
    });
    s.frame();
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
    CHECK(g.selection.keys.size() == 5);  // k4..k8
    toolui_test::click(g.stage, Gridded::tile("k6"));  // on a line in sight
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
