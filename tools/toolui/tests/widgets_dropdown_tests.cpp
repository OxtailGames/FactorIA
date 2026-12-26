#include <string>
#include <vector>

#include "fa/toolui/widgets/menus.h"
#include "widgets_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

std::vector<DropOption> numbered(int count) {
    std::vector<DropOption> out;
    for (int i = 0; i < count; ++i) {
        DropOption option;
        option.key = "k" + std::to_string(i);
        option.name = literal_text("Option " + std::to_string(i));
        out.push_back(std::move(option));
    }
    return out;
}

struct DropStage {
    std::vector<DropOption> options;
    std::string value;
    bool mixed = false, allowNone = false, present = true;
    Stage stage{[this](Ui& ui) { declare(ui); }};

    explicit DropStage(std::vector<DropOption> what, std::string start = "") : options(std::move(what)) {
        value = std::move(start);
        stage.frame();
    }

    void declare(Ui& ui) {
        if (!present) return;
        DropDownProps props;
        props.name = literal_text("Quality");
        props.options = options;
        props.value = value;
        props.mixed = mixed;
        props.allowNone = allowNone;
        const DropDownResult r = drop_down(ui, "quality", props);
        if (r.changed) {
            value = r.value;
            mixed = false;
        }
    }

    std::string shown() { return stage.at("quality/text").text; }
    bool open() { return stage.has("quality.list"); }
    std::string row(const std::string& key) { return "quality.list/rows/o:" + key; }
};

std::vector<DropOption> three() {
    std::vector<DropOption> out = numbered(3);
    out[0].name = literal_text("Low");
    out[1].name = literal_text("Medium");
    out[1].enabled = false;
    out[1].reason = literal_text("Not on this device.");
    out[2].name = literal_text("High");
    return out;
}

}  // namespace

TEST_CASE("drop-down: it shows the value, none, missing and mixed") {
    DropStage d(three(), "k2");
    CHECK(d.shown() == "High");
    CHECK(d.stage.at("quality").role == Role::ComboBox);
    CHECK(d.stage.at("quality").value == Json("k2"));
    d.value = "";
    d.stage.frame();
    CHECK(d.shown() == "None");
    d.value = "ultra";
    d.stage.frame();
    CHECK(d.shown() == "Missing: ultra");
    d.mixed = true;
    d.stage.frame();
    CHECK(d.shown() == "Mixed");
    CHECK(d.stage.at("quality").value.is_null());
}

TEST_CASE("drop-down: Up and Down change the value without opening, as one step of Undo each") {
    DropStage d(three(), "k0");
    d.stage.focus("quality");
    edits(d.stage.ui);
    d.stage.press(UiKey::Down);  // past the one that is off
    CHECK(d.value == "k2");
    CHECK_FALSE(d.open());
    CHECK(edits(d.stage.ui) == "begin \"k0\"\ncommit \"k2\"\n");
    d.stage.press(UiKey::Down);
    CHECK(d.value == "k2");
    d.stage.press(UiKey::Up);
    CHECK(d.value == "k0");
    d.stage.press(UiKey::Up);
    CHECK(d.value == "k0");
    d.allowNone = true;
    d.stage.frame();
    d.stage.press(UiKey::Up);
    CHECK(d.value == "");
}

TEST_CASE("drop-down: a short list is walked with the keys and typed into") {
    DropStage d(three(), "k2");
    d.stage.focus("quality");
    d.stage.press(UiKey::Enter);
    d.stage.frame();
    REQUIRE(d.open());
    CHECK_FALSE(d.stage.has("quality.list/search"));
    CHECK(d.stage.ui.focus() == "test/" + d.row("k2"));
    CHECK(d.stage.at(d.row("k2")).value == Json(true));
    d.stage.press(UiKey::Up);  // the one that is off is not stopped on
    CHECK(d.stage.ui.focus() == "test/" + d.row("k0"));
    d.stage.type("h");
    d.stage.frame();
    CHECK(d.stage.ui.focus() == "test/" + d.row("k2"));
    d.stage.press(UiKey::Home);
    d.stage.press(UiKey::Enter);
    d.stage.frame();
    CHECK(d.value == "k0");
    CHECK_FALSE(d.open());
    CHECK(d.stage.ui.focus() == "test/quality");

    // Escape leaves the value; a press outside does too and is used up.
    d.stage.press(UiKey::Enter);
    d.stage.frame();
    d.stage.press(UiKey::Down);
    d.stage.press(UiKey::Escape);
    CHECK_FALSE(d.open());
    CHECK(d.value == "k0");
    d.stage.click_on("quality");
    d.stage.frame();
    REQUIRE(d.open());
    d.stage.ui.feed(InputEvent::down(700.0f, 500.0f));
    d.stage.ui.feed(InputEvent::up(700.0f, 500.0f));
    d.stage.frame();
    CHECK_FALSE(d.open());
}

TEST_CASE("drop-down: a long list is searched in, and only what is seen is declared") {
    DropStage d(numbered(5000), "k4000");
    d.stage.click_on("quality");
    d.stage.frame();
    d.stage.frame();
    REQUIRE(d.open());
    CHECK(d.stage.has("quality.list/search"));
    CHECK(d.stage.ui.focus() == "test/quality.list/search");
    CHECK(d.stage.ui.nodes().size() < 200);
    REQUIRE(d.stage.has(d.row("k4000")));
    const Rect area = d.stage.at("quality.list/rows").rect;
    const Rect chosen = d.stage.at(d.row("k4000")).rect;
    CHECK(chosen.y >= area.y - 0.5f);
    CHECK(chosen.y + chosen.h <= area.y + area.h + 0.5f);

    d.stage.press(UiKey::Down);
    d.stage.press(UiKey::Enter);
    d.stage.frame();
    CHECK(d.value == "k4001");
    CHECK_FALSE(d.open());
    d.stage.frame();
    CHECK(d.stage.ui.focus() == "test/quality");

    d.stage.press(UiKey::Enter);
    d.stage.frame();
    d.stage.frame();
    d.stage.type("option 123");
    d.stage.frame();
    CHECK(d.stage.has(d.row("k123")));
    CHECK(d.stage.has(d.row("k1230")));
    d.stage.press(UiKey::Enter);
    d.stage.frame();
    CHECK(d.value == "k123");

    d.stage.press(UiKey::Enter);
    d.stage.frame();
    d.stage.frame();
    d.stage.type("zzz");
    d.stage.frame();
    CHECK(d.stage.has("quality.list/empty"));
    d.stage.press(UiKey::Enter);
    d.stage.frame();
    CHECK(d.value == "k123");
    d.stage.press(UiKey::Escape);  // the search
    d.stage.press(UiKey::Escape);  // the list
    d.stage.frame();
    CHECK_FALSE(d.open());
    CHECK(d.stage.ui.errors().empty());
}

TEST_CASE("drop-down: a press on a row of a searched list, groups, and an owner that goes") {
    std::vector<DropOption> options = numbered(12);
    for (int i = 0; i < 12; ++i) options[std::size_t(i)].group = literal_text(i < 6 ? "First" : "Second");
    DropStage d(options, "k0");
    d.stage.click_on("quality");
    d.stage.frame();
    d.stage.frame();
    REQUIRE(d.open());
    CHECK(d.stage.has("quality.list/rows/group:0"));
    CHECK(d.stage.at("quality.list/rows/group:0/name").text == "First");
    d.stage.click_on(d.row("k3"));
    d.stage.frame();
    CHECK(d.value == "k3");
    CHECK_FALSE(d.open());

    d.stage.click_on("quality");
    d.stage.frame();
    REQUIRE(d.open());
    d.present = false;
    d.stage.frame();
    CHECK_FALSE(d.open());
    d.present = true;
    d.stage.frame();
    CHECK_FALSE(d.open());
    CHECK(d.stage.ui.errors().empty());
}

TEST_CASE("drop-down: a mouse that rests where the list opens takes nothing from the keyboard") {
    for (const int count : {3, 50}) {
        CAPTURE(count);
        DropStage d(numbered(count), "k0");
        d.stage.click_on("quality");
        d.stage.frame();
        d.stage.frame();
        const Vec2 at = middle(d.stage, d.row("k2"));
        d.stage.press(UiKey::Escape);
        d.stage.frame();
        REQUIRE_FALSE(d.open());
        d.stage.ui.feed(InputEvent::move(at.x, at.y));
        d.stage.frame();
        d.stage.focus("quality");
        d.stage.press(UiKey::Enter);
        d.stage.frame();
        d.stage.frame();
        REQUIRE(d.open());
        d.stage.press(UiKey::Enter);  // chooses what it opened on, not what the mouse lies on
        d.stage.frame();
        CHECK(d.value == "k0");
        CHECK_FALSE(d.open());
    }
}

TEST_CASE("search: what is typed to search is no edit") {
    DropStage d(numbered(50), "k0");
    d.stage.click_on("quality");
    d.stage.frame();
    d.stage.frame();
    REQUIRE(d.open());
    edits(d.stage.ui);
    d.stage.type("option 4");
    d.stage.frame();
    CHECK(edits(d.stage.ui) == "");
    d.stage.press(UiKey::Enter);
    d.stage.frame();
    CHECK(edits(d.stage.ui) == "begin \"k0\"\ncommit \"k4\"\n");

    std::vector<SearchEntry> entries(1);
    entries[0].key = "save";
    entries[0].name = literal_text("Save");
    Stage stage([&](Ui& ui) {
        SearchBoxProps props;
        props.name = literal_text("Find");
        props.entries = entries;
        search_box(ui, "find", props);
    });
    stage.focus("find");
    stage.type("sa");
    stage.frame();
    REQUIRE(stage.has("find.results"));
    stage.press(UiKey::Enter);
    stage.frame();
    stage.ui.set_focus("");
    stage.frame();
    CHECK(edits(stage.ui) == "");
}

TEST_CASE("search: an action under a menu that is off is off, and two of one name are two") {
    menus::Item off = menus::submenu("Build", {menus::action("Game", [] {})});
    off.enabled = false;
    off.reason = "Save first.";
    const std::vector<menus::Item> menu{off, menus::action("Same", [] {}), menus::action("Same", [] {})};
    const std::vector<SearchEntry> entries = menu_search_entries(menu, false);
    REQUIRE(entries.size() == 3);
    CHECK_FALSE(entries[0].enabled);
    CHECK(Strings().resolve(entries[0].reason) == "Save first.");
    CHECK(entries[1].key == "Same");
    CHECK(entries[2].key == "Same#2");
    std::string chosen;
    Stage stage([&](Ui& ui) {
        SearchBoxProps props;
        props.name = literal_text("Find");
        props.entries = entries;
        const SearchBoxResult r = search_box(ui, "find", props);
        if (!r.chosen.empty()) chosen = r.chosen;
    });
    stage.focus("find");
    stage.press(UiKey::Down);
    stage.frame();
    CHECK(stage.has("find.results/rows/o:Same"));
    CHECK(stage.has("find.results/rows/o:Same#2"));
    CHECK(stage.ui.errors().empty());
    stage.type("game");
    stage.frame();
    stage.press(UiKey::Enter);
    stage.frame();
    CHECK(chosen == "");
}

TEST_CASE("drop-down: from data it is the one from code") {
    const char* data = R"json({"kind": "dropDown", "id": "q", "name": "Q",
        "props": {"choices": ["low", {"id": "high", "name": "High"}], "value": "high"}})json";
    std::vector<DropOption> options(2);
    options[0].key = "low";
    options[0].name = literal_text("low");
    options[1].key = "high";
    options[1].name = literal_text("High");
    check_same_as_data(
        [&](Ui& ui) {
            DropDownProps props;
            props.name = literal_text("Q");
            props.options = options;
            props.value = "high";
            drop_down(ui, "q", props);
        },
        data);
}

TEST_CASE("search: the ranking") {
    CHECK(search_rank("Save", "", "save") == 0);
    CHECK(search_rank("Save As", "", "sav") == 1);
    CHECK(search_rank("Open Recent Scene", "", "sce ope") == 2);
    CHECK(search_rank("Autosave", "", "save") == 3);
    CHECK(search_rank("Show Grid", "", "swgd") == 4);
    CHECK(search_rank("Play", "Run the game", "game") == 5);
    CHECK(search_rank("Play", "Run the game", "stop") == -1);
    CHECK(search_rank("Play", "", "") == 0);
    CHECK(search_rank("\xC3\x81rbol", "", "arb") == 1);

    Strings strings;
    std::vector<SearchEntry> entries;
    const auto add = [&](const char* key, const char* name, const char* section) {
        SearchEntry entry;
        entry.key = key;
        entry.name = literal_text(name);
        entry.section = literal_text(section);
        entries.push_back(std::move(entry));
    };
    add("a", "Autosave", "File");
    add("b", "Save", "File");
    add("c", "Save layout", "Window");
    add("d", "Save scene", "File");
    const std::vector<std::string> recent{"d"};
    // The best first; its section stays together; among equals the one used last.
    CHECK(search_order(strings, entries, "save", recent) == std::vector<std::size_t>{1, 3, 0, 2});
    CHECK(search_order(strings, entries, "sa", recent) == std::vector<std::size_t>{3, 1, 0, 2});
    CHECK(search_order(strings, entries, "", recent) == std::vector<std::size_t>{3, 0, 1, 2});
}

TEST_CASE("search: results as you type, the keyboard stays in the field, the last used comes first") {
    std::vector<menus::Item> menu{menus::submenu("File", {menus::action("Save", [] {}), menus::action("Open", [] {})}),
                                  menus::submenu("View", {menus::action("Show Grid", [] {})})};
    const std::vector<SearchEntry> entries = menu_search_entries(menu, false);
    REQUIRE(entries.size() == 3);
    std::vector<std::string> recent;
    std::string chosen;
    Stage stage([&](Ui& ui) {
        SearchBoxProps props;
        props.name = literal_text("Search actions");
        props.entries = entries;
        props.recent = &recent;
        const SearchBoxResult r = search_box(ui, "find", props);
        if (!r.chosen.empty()) chosen = r.chosen;
    });
    const auto row = [](const std::string& key) { return "find.results/rows/o:" + key; };
    stage.focus("find");
    CHECK_FALSE(stage.has("find.results"));
    stage.type("gr");
    stage.frame();
    REQUIRE(stage.has("find.results"));
    CHECK(stage.ui.focus() == "test/find");
    CHECK(stage.has(row("View%2FShow Grid")));
    CHECK_FALSE(stage.has(row("File%2FSave")));
    stage.press(UiKey::Enter);
    stage.frame();
    CHECK(chosen == "View/Show Grid");
    CHECK(recent == std::vector<std::string>{"View/Show Grid"});
    CHECK_FALSE(stage.has("find.results"));
    CHECK(stage.at("find").value == Json(""));

    // Down shows everything, the recent one first; a press on a row chooses it.
    stage.press(UiKey::Down);
    stage.frame();
    REQUIRE(stage.has("find.results"));
    CHECK(stage.at(row("View%2FShow Grid")).rect.y < stage.at(row("File%2FSave")).rect.y);
    stage.press(UiKey::Down);
    stage.click_on(row("File%2FOpen"));
    stage.frame();
    CHECK(chosen == "File/Open");
    CHECK(recent.front() == "File/Open");
    CHECK_FALSE(stage.has("find.results"));

    // Escape: the text first, and the results go with it. A press elsewhere closes them.
    stage.focus("find");
    stage.type("sa");
    stage.frame();
    REQUIRE(stage.has("find.results"));
    stage.press(UiKey::Escape);
    stage.frame();
    CHECK_FALSE(stage.has("find.results"));
    stage.type("sa");
    stage.frame();
    REQUIRE(stage.has("find.results"));
    stage.ui.feed(InputEvent::down(700.0f, 500.0f));
    stage.ui.feed(InputEvent::up(700.0f, 500.0f));
    stage.frame();
    stage.frame();
    CHECK_FALSE(stage.has("find.results"));
    CHECK(stage.ui.errors().empty());
}

TEST_CASE("drop-down: from data it takes groups and thousands of options, and reads them when they change") {
    Json choices = Json::array();
    for (int i = 0; i < 5000; ++i)
        choices.push_back({{"id", "k" + std::to_string(i)}, {"group", i < 10 ? "First" : "Rest"}});
    Json data = {{"kind", "dropDown"}, {"id", "q"}, {"name", "Q"}, {"props", {{"choices", choices}, {"value", "k0"}}}};
    std::uint64_t revision = 1;
    Stage stage([&](Ui& ui) { build_from_data(ui, data, KindTable::standard(), revision); });
    stage.frame();
    CHECK(stage.ui.errors().empty());
    std::uint64_t before = stage.ui.work();
    stage.frame();
    CHECK(stage.ui.work() - before <= 2);  // closed, the 5,000 are neither checked, compared nor read
    stage.click_on("q");
    stage.frame();
    stage.frame();
    REQUIRE(stage.has("q.list"));
    CHECK(stage.at("q.list/rows/group:0/name").text == "First");
    // What is written changed, and the revision says so: checked and made again.
    data["props"]["choices"][0] = {{"id", "k0"}, {"group", "Changed"}};
    ++revision;
    before = stage.ui.work();
    stage.frame();
    CHECK(stage.ui.work() - before >= 10000);
    CHECK(stage.at("q.list/rows/group:0/name").text == "Changed");
    // Without a revision it is looked into at every build, and a change in place is seen.
    revision = 0;
    stage.frame();
    before = stage.ui.work();
    stage.frame();
    CHECK(stage.ui.work() - before >= 10000);
    data["props"]["choices"][0] = {{"id", "k0"}, {"group", "Again"}};
    stage.frame();
    CHECK(stage.at("q.list/rows/group:0/name").text == "Again");

    const auto refused = [](const Json& node) {
        Window window;
        window.build([&](Ui& ui) { build_from_data(ui, node); });
        return window.first_error();
    };
    data["props"]["choices"].push_back("one too many");
    CHECK(refused(data).find("1 to 5000 options") != std::string::npos);
    // Side by side there is room for few, and no groups.
    Json radios = {{"kind", "radioGroup"}, {"id", "r"}, {"name", "R"}, {"props", {{"choices", choices}}}};
    CHECK(refused(radios).find("1 to 256 options") != std::string::npos);
    radios["props"]["choices"] = Json::array({{{"id", "a"}, {"group", "G"}}});
    CHECK(refused(radios).find("no key 'group'") != std::string::npos);
}

TEST_CASE("drop-down: a press on the row of an option that has just gone chooses nothing") {
    DropStage d(numbered(3), "k0");
    d.stage.click_on("quality");
    d.stage.frame();
    d.stage.frame();
    REQUIRE(d.open());
    const Vec2 at = middle(d.stage, d.row("k2"));
    d.stage.ui.feed(InputEvent::move(at.x, at.y));
    d.stage.frame();
    d.stage.ui.feed(InputEvent::down(at.x, at.y));
    d.stage.ui.feed(InputEvent::up(at.x, at.y));
    d.options.pop_back();  // two options: the old row of "k2" has the index that "None" would have
    d.stage.frame();
    CHECK(d.value == "k0");
}

TEST_CASE("drop-down: a short list of many groups opens on what is chosen") {
    std::vector<DropOption> options = numbered(9);
    for (int i = 0; i < 9; ++i) options[std::size_t(i)].group = literal_text("Group " + std::to_string(i));
    DropStage d(options, "k8");
    d.allowNone = true;
    d.stage.frame();
    d.stage.click_on("quality");
    d.stage.frame();
    d.stage.frame();
    REQUIRE(d.open());
    CHECK(d.stage.ui.focus() == "test/" + d.row("k8"));
    const Rect row = d.stage.at(d.row("k8")).rect, list = d.stage.at("quality.list/rows").rect;
    CHECK(row.y >= list.y - 0.5f);
    CHECK(row.y + row.h <= list.y + list.h + 0.5f);
}

TEST_CASE("search: a press on a heading leaves the keyboard in the field, and long keys stay apart") {
    const std::string start(150, 'a');
    std::vector<SearchEntry> entries(2);
    entries[0].key = start + "/first";
    entries[0].name = literal_text("First");
    entries[0].section = literal_text("Files");
    entries[1].key = start + "/second";
    entries[1].name = literal_text("Second");
    entries[1].section = literal_text("Files");
    std::string chosen;
    Stage stage([&](Ui& ui) {
        SearchBoxProps props;
        props.name = literal_text("Search files");
        props.entries = entries;
        const SearchBoxResult r = search_box(ui, "find", props);
        if (!r.chosen.empty()) chosen = r.chosen;
    });
    stage.focus("find");
    stage.press(UiKey::Down);
    stage.frame();
    REQUIRE(stage.has("find.results"));
    CHECK(stage.ui.errors().empty());
    stage.click_on("find.results/rows/group:0");
    stage.frame();
    CHECK(stage.has("find.results"));
    CHECK(stage.ui.focus() == "test/find");
    stage.press(UiKey::Down);
    stage.press(UiKey::Enter);
    stage.frame();
    CHECK(chosen == start + "/second");

    // Two rows of one key are an error of the build, not a crash.
    entries[1].key = entries[0].key;
    stage.press(UiKey::Down);
    stage.frame();
    REQUIRE(stage.has("find.results"));
    CHECK_FALSE(stage.ui.errors().empty());
}

TEST_CASE("search: a list of its own marks what is open, and closes it from the mark or with the keys") {
    std::vector<SearchEntry> entries(2);
    entries[0].key = "console";
    entries[0].name = literal_text("Console");
    entries[0].marked = entries[0].closable = true;
    entries[1].key = "files";
    entries[1].name = literal_text("Files");
    std::string chosen, closed;
    Stage stage([&](Ui& ui) {
        SearchBoxProps props;
        props.name = literal_text("Find a panel");
        props.entries = entries;
        props.inlineResults = true;
        const SearchBoxResult r = search_box(ui, "find", props);
        if (!r.chosen.empty()) chosen = r.chosen;
        if (!r.closed.empty()) closed = r.closed;
    });
    stage.frame();
    // The rows are there before anything is typed.
    REQUIRE(stage.has("find.results/rows/o:console"));
    CHECK(stage.has("find.results/rows/o:console/mark"));
    CHECK_FALSE(stage.has("find.results/rows/o:files/mark"));
    stage.click_on("find.results/rows/o:console/mark");
    stage.frame();
    CHECK(closed == "console");
    CHECK(chosen.empty());

    closed.clear();
    stage.focus("find");
    stage.press(UiKey::W, stage.mod());
    stage.frame();
    CHECK(closed == "console");
    stage.press(UiKey::Enter);
    stage.frame();
    CHECK(chosen == "console");
    CHECK(stage.ui.errors().empty());
}

TEST_CASE("search: an answer that comes ranked is shown as given, a row that is off can be chosen, and it empties") {
    std::vector<SearchEntry> entries(2);
    entries[0].key = "b";
    entries[0].name = literal_text("Zulu");
    entries[0].enabled = false;
    entries[0].reason = literal_text("Not now");
    entries[1].key = "a";
    entries[1].name = literal_text("Alpha");
    std::string chosen, query;
    std::uint64_t reset = 0;
    Stage stage([&](Ui& ui) {
        SearchBoxProps props;
        props.name = literal_text("Find");
        props.entries = entries;
        props.ranked = true;
        props.choosesDisabled = true;
        props.reset = reset;
        const SearchBoxResult r = search_box(ui, "find", props);
        query = r.query;
        if (!r.chosen.empty()) chosen = r.chosen;
    });
    stage.focus("find");
    stage.press(UiKey::Down);
    stage.frame();
    CHECK_FALSE(stage.has("find.results"));  // nothing typed, nothing asked
    stage.type("qq");                        // no name has it: the host is the one who ranks
    stage.frame();
    REQUIRE(stage.has("find.results/rows/o:b"));
    CHECK(stage.at("find.results/rows/o:b").rect.y < stage.at("find.results/rows/o:a").rect.y);
    stage.press(UiKey::Enter);
    stage.frame();
    CHECK(chosen == "b");

    stage.type("rr");
    stage.frame();
    REQUIRE(stage.has("find.results"));
    stage.ui.set_focus("");
    ++reset;
    stage.frame();
    stage.frame();
    CHECK_FALSE(stage.has("find.results"));
    CHECK(query.empty());
    CHECK(stage.at("find").value == Json(""));
    CHECK(stage.ui.errors().empty());
}

TEST_CASE("search: a ranked list stays where the wheel left it, until the text or the entries are others") {
    std::vector<SearchEntry> entries(40);
    for (std::size_t i = 0; i < entries.size(); ++i) {
        entries[i].key = "k" + std::to_string(i);
        entries[i].name = literal_text("Result " + std::to_string(i));
    }
    std::uint64_t revision = 1;
    std::string chosen;
    Stage stage([&](Ui& ui) {
        SearchBoxProps props;
        props.name = literal_text("Find");
        props.entries = entries;
        props.revision = revision;
        props.ranked = true;
        const SearchBoxResult r = search_box(ui, "find", props);
        if (!r.chosen.empty()) chosen = r.chosen;
    });
    stage.focus("find");
    stage.type("re");
    stage.frame();
    REQUIRE(stage.has("find.results/rows/o:k0"));
    const std::string area = "test/find.results/rows";
    CHECK(stage.ui.scroll_offset(area).y == 0.0f);
    const auto row = stage.at("find.results/rows/o:k1").rect;
    const auto wheel = [&] {
        stage.ui.feed(InputEvent::wheel(row.x + 4.0f, row.y + 4.0f, 0.0f, 100.0f));
        stage.frame();
        stage.frame();
    };
    wheel();
    const float down = stage.ui.scroll_offset(area).y;
    CHECK(down > 0.0f);
    stage.frame();
    stage.frame();
    CHECK(stage.ui.scroll_offset(area).y == down);  // the pointer is still: nothing takes the list back up
    ++revision;                                     // other entries
    stage.frame();
    stage.frame();
    CHECK(stage.ui.scroll_offset(area).y == 0.0f);
    wheel();
    CHECK(stage.ui.scroll_offset(area).y > 0.0f);
    stage.type("s");  // another text
    stage.frame();
    CHECK(stage.ui.scroll_offset(area).y == 0.0f);
    stage.press(UiKey::Enter);  // what is first is still what Enter chooses
    stage.frame();
    CHECK(chosen == "k0");
    CHECK(stage.ui.errors().empty());
}
