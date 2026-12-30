// Tabs: choosing, closing, moving them by drag and by keyboard, the unsaved mark, the ones that do not fit, data and the
// registry, and what a still row of them costs.
#include <doctest.h>

#include <string>
#include <vector>

#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/tabs.h"
#include "widgets_test_support.h"

using namespace fa::toolui;
using fa::Json;
using fa::Vec2;
using toolui_test::check_same_as_data;
using toolui_test::middle;
using toolui_test::Stage;

namespace {

struct Row {
    std::vector<TabItem> items;
    std::string value;
    TabsProps props;
    TabsResult result;
    std::vector<std::string> closes, doubles, outs;
    int changes = 0, moves = 0, carried = 0;

    explicit Row(const std::vector<std::string>& keys) {
        for (const std::string& key : keys) {
            TabItem item;
            item.key = key;
            item.name = literal_text(key);
            items.push_back(item);
        }
        value = keys.front();
        props.name = literal_text("Panels");
    }
    std::string order() const {
        std::string out;
        for (const TabItem& item : items) out += item.key + " ";
        return out;
    }
    void declare(Ui& ui) {
        props.tabs = items;
        props.value = value;
        result = tabs(ui, "t", props);
        value = result.value;
        changes += result.changed ? 1 : 0;
        if (!result.closeRequested.empty()) closes.push_back(result.closeRequested);
        if (!result.doubleClicked.empty()) doubles.push_back(result.doubleClicked);
        if (!result.draggedOut.empty()) {
            outs.push_back(result.draggedOut);
            ui.start_drag(result.dragSource, {.kind = "tab", .data = result.draggedOut, .label = result.draggedOut});
            carried += ui.drag_data() ? 1 : 0;
        }
        if (!result.moved.empty()) {
            ++moves;
            for (std::size_t i = 0; i < items.size(); ++i) {
                if (items[i].key != result.moved) continue;
                const TabItem item = items[i];
                items.erase(items.begin() + std::ptrdiff_t(i));
                items.insert(items.begin() + result.movedTo, item);
                ui.invalidate();
                break;
            }
        }
    }
};

std::vector<std::string> numbered_keys(int count) {
    std::vector<std::string> out;
    for (int i = 0; i < count; ++i) out.push_back("Tab " + std::to_string(i));
    return out;
}

// The builds a host makes while nothing happens.
int settle(Stage& s) {
    int builds = 0;
    double now = s.ui.now();
    for (int i = 0; i < 50; ++i) {
        const FrameNeed need = s.ui.next_frame(now, {s.width, s.height, s.scale});
        if (need.build) {
            s.frame();
            ++builds;
            now += 1.0 / 60.0;
        } else if (need.wakeIn >= 0.0) {
            now += need.wakeIn + 1e-6;
        } else {
            break;
        }
    }
    return builds;
}

int count_tabs(const Stage& s, const std::vector<std::string>& keys) {
    int out = 0;
    for (const std::string& key : keys) out += s.ui.find("test/t/strip/tab:" + key) ? 1 : 0;
    return out;
}

// The id, after "test/", of the only node of this role and name.
std::string id_of(const Stage& s, Role role, const std::string& name) {
    const std::vector<const Node*> found = s.ui.find(role, name);
    REQUIRE_MESSAGE(found.size() == 1, "nodes named " << name << ": " << found.size());
    return std::string(found[0]->id).substr(5);
}

}  // namespace

TEST_CASE("toolui tabs: a press and the arrows choose one, and the row is one stop of the keyboard") {
    Row r({"Scene", "Game", "Assets"});
    Stage s([&](Ui& ui) {
        r.declare(ui);
        ui.leaf("after", toolui_test::button());
    });
    settle(s);
    CHECK(s.at("t").role == Role::TabList);
    CHECK(s.at("t/strip/tab:Scene").role == Role::Tab);
    CHECK(s.at("t/strip/tab:Scene").value == true);
    CHECK(s.at("t").value == "Scene");

    s.click_on("t/strip/tab:Game");
    CHECK(r.value == "Game");
    CHECK(r.changes == 1);
    s.frame();
    CHECK(s.at("t/strip/tab:Game").selected);
    CHECK_FALSE(s.at("t/strip/tab:Scene").selected);

    s.press(UiKey::Right);
    CHECK(r.value == "Assets");
    s.frame();
    CHECK(s.ui.focus() == "test/t/strip/tab:Assets");
    s.press(UiKey::Right);
    CHECK(r.value == "Assets");
    s.press(UiKey::Home);
    CHECK(r.value == "Scene");
    s.press(UiKey::Tab);
    CHECK(s.ui.focus() == "test/after");
    s.press(UiKey::Tab, mods::kShift);
    CHECK(s.ui.focus() == "test/t/strip/tab:Scene");

    REQUIRE(registry_set(s.ui, "test/t", "Game").ok());
    s.frame();
    CHECK(r.value == "Game");
    CHECK(s.ui.take_edits().empty());  // choosing a tab is no edit
}

TEST_CASE("toolui tabs: closing is asked by the button, Delete and the middle button, and only of one that closes") {
    Row r({"a", "b"});
    r.items[0].closable = true;
    r.items[0].unsaved = true;
    Stage s([&](Ui& ui) { r.declare(ui); });
    settle(s);
    CHECK(s.at("t/strip/tab:a/unsaved").name == "Unsaved changes");
    CHECK_FALSE(s.has("t/strip/tab:b/unsaved"));
    CHECK(s.at("t/strip/tab:a/close").name == "Close");
    CHECK_FALSE(s.has("t/strip/tab:b/close"));

    s.click_on("t/strip/tab:b");
    s.click_on("t/strip/tab:a/close");
    CHECK(r.closes == std::vector<std::string>{"a"});
    CHECK(r.value == "b");  // the button chooses nothing

    s.focus("t/strip/tab:a");
    s.press(UiKey::Delete);
    CHECK(r.closes.size() == 2);
    s.focus("t/strip/tab:b");
    s.press(UiKey::Delete);
    CHECK(r.closes.size() == 2);

    const Vec2 at = middle(s, "t/strip/tab:a/text");
    s.ui.feed(InputEvent::move(at.x, at.y));
    s.ui.feed(InputEvent::down(at.x, at.y, 0.0, PointerButton::Middle));
    s.ui.feed(InputEvent::up(at.x, at.y, 0.0, PointerButton::Middle));
    s.frame();
    CHECK(r.closes.size() == 3);
}

TEST_CASE("toolui tabs: a drag and Shift with the arrows move one, and Escape gives the drag up") {
    Row r({"a", "b", "c"});
    r.props.reorderable = true;
    Stage s([&](Ui& ui) { r.declare(ui); });
    settle(s);

    const Vec2 a = middle(s, "t/strip/tab:a");
    const fa::Rect c = s.at("t/strip/tab:c").rect;
    s.drag(a, {c.x + c.w - 4.0f, a.y});
    CHECK(r.order() == "b c a ");
    CHECK(r.moves == 1);
    settle(s);

    const Vec2 last = middle(s, "t/strip/tab:a");
    const fa::Rect b = s.at("t/strip/tab:b").rect;
    s.drag(last, {b.x + 4.0f, last.y});
    CHECK(r.order() == "a b c ");
    settle(s);

    const Vec2 from = middle(s, "t/strip/tab:a");
    s.ui.feed(InputEvent::move(from.x, from.y, 10.0));
    s.ui.feed(InputEvent::down(from.x, from.y, 10.0));
    s.frame();
    s.ui.feed(InputEvent::move(c.x + c.w - 4.0f, from.y, 10.0));
    s.frame();
    s.frame();
    CHECK(s.at("t/strip/tab:c").decor.fraction == 1.0f);  // where it would go
    s.press(UiKey::Escape);
    s.ui.feed(InputEvent::up(c.x + c.w - 4.0f, from.y, 10.0));
    settle(s);
    CHECK(r.order() == "a b c ");
    CHECK(r.moves == 2);
    CHECK(s.at("t/strip/tab:c").decor.fraction < 0.0f);

    s.focus("t/strip/tab:a");
    s.press(UiKey::Right, mods::kShift);
    CHECK(r.order() == "b a c ");
    settle(s);
    CHECK(s.ui.focus() == "test/t/strip/tab:a");
    s.press(UiKey::End, mods::kShift);
    CHECK(r.order() == "b c a ");

    r.props.reorderable = false;
    settle(s);
    s.press(UiKey::Left, mods::kShift);
    CHECK(r.order() == "b c a ");
}

TEST_CASE("toolui tabs: a strip narrower than one tab keeps the chosen one inside it") {
    Row r(numbered_keys(5));
    Stage s([&](Ui& ui) { r.declare(ui); });
    for (const float width : {90.0f, 70.0f}) {
        CAPTURE(width);
        s.width = width;
        settle(s);
        REQUIRE(s.has("t/strip/tab:Tab 1"));
        const fa::Rect tab = s.at("t/strip/tab:Tab 1").rect;
        CHECK(tab.w >= 1.0f);
        CHECK(tab.x + tab.w <= width);
    }
}

TEST_CASE("toolui tabs: the ones that do not fit are in a menu, and the chosen one is always on screen") {
    Row r(numbered_keys(30));
    Stage s([&](Ui& ui) { r.declare(ui); });
    s.width = 500;
    settle(s);
    const int fit = count_tabs(s, numbered_keys(30));
    CHECK(fit >= 3);
    CHECK(fit <= 5);
    CHECK(s.has("t/more"));
    CHECK(s.at("t/more").name == std::to_string(30 - fit) + " more");
    const fa::Rect more = s.at("t/more").rect;
    CHECK(more.x + more.w <= 500.0f);

    r.value = "Tab 20";  // chosen by the host
    s.frame();
    CHECK(s.has("t/strip/tab:Tab 20"));

    s.click_on("t/more");
    settle(s);
    REQUIRE(registry_press(s.ui, "test/t/more.menu/list/Tab 3").ok());
    settle(s);
    CHECK(r.value == "Tab 3");
    CHECK(s.has("t/strip/tab:Tab 3"));
    CHECK(count_tabs(s, numbered_keys(30)) == fit);

    // Past the end of the ones on screen the keyboard goes on.
    s.focus("t/strip/tab:Tab 3");
    for (int i = 0; i < 8; ++i) {
        s.press(UiKey::Right);
        settle(s);
    }
    CHECK(r.value == "Tab 11");
    CHECK(s.ui.focus() == "test/t/strip/tab:Tab 11");

    // A wider window shows more, with no event but the size.
    s.width = 1200;
    settle(s);
    CHECK(count_tabs(s, numbered_keys(30)) > fit);
}

TEST_CASE("toolui tabs: five thousand cost the ones on screen, and a still row asks for no frame") {
    Row r(numbered_keys(5000));
    Stage s([&](Ui& ui) { r.declare(ui); });
    CHECK(settle(s) <= 3);
    const std::uint64_t work = s.ui.work();
    s.frame();
    CHECK(s.ui.work() == work);  // the menu of the rest is not made while it is closed
    CHECK(s.ui.nodes().size() < 60);
    CHECK(settle(s) == 0);
    const FrameNeed later = s.ui.next_frame(s.ui.now() + 3600.0, {s.width, s.height, s.scale});
    CHECK_FALSE(later.build);
    CHECK_FALSE(later.draw);
    CHECK(later.wakeIn < 0.0);
}

TEST_CASE("toolui tabs: from data they are what they are in code, and keep their order") {
    Row r({"a", "b"});
    r.items[1].closable = true;
    r.items[1].unsaved = true;
    check_same_as_data([&](Ui& ui) { r.declare(ui); },
                       R"({"id": "t", "kind": "tabs", "name": "Panels",
                           "props": {"tabs": ["a", {"id": "b", "closable": true, "unsaved": true}]}})");

    const Json tree = Json::parse(R"({"id": "t", "kind": "tabs", "name": "Panels",
                                      "props": {"tabs": ["a", "b", "c"], "reorderable": true}})");
    Stage s([&](Ui& ui) { build_from_data(ui, tree); });
    settle(s);
    s.click_on("t/strip/tab:b");
    CHECK(s.at("t").value == "b");
    s.press(UiKey::Right, mods::kShift);
    settle(s);
    CHECK(s.at("t/strip/tab:b").rect.x > s.at("t/strip/tab:c").rect.x);
    std::string told;
    for (const UiEvent& event : s.ui.take_events())
        if (event.event == "choose") told += event.value.dump() + " ";
    CHECK(told == R"("b" {"move":"b","to":2} )");

    toolui_test::Window w;
    w.build([&](Ui& ui) {
        build_from_data(ui, Json::parse(R"({"id": "t", "kind": "tabs", "name": "N",
                                            "props": {"tabs": [{"id": "a", "closeable": true}]}})"));
    });
    REQUIRE_FALSE(w.ui.errors().empty());
    CHECK(w.first_error().find("closable") != std::string::npos);
}

TEST_CASE("toolui tabs: a key with a slash, a percent or as long as a node's may be answers like any other") {
    for (const std::string& key : {std::string("scenes/main.scene"), std::string("50%"), std::string(128, 'k')}) {
        CAPTURE(key);
        Row r({"first", key, "last"});
        r.items[1].closable = true;
        r.props.reorderable = true;
        Stage s([&](Ui& ui) { r.declare(ui); });
        settle(s);
        CHECK_MESSAGE(s.ui.errors().empty(), s.first_error());
        const std::string tab = id_of(s, Role::Tab, key);

        // A name too long for its tab is told whole, and its text is a part of the tab all the same.
        const Vec2 over = middle(s, tab + "/text");
        s.ui.feed(InputEvent::move(over.x, over.y));
        s.frame();
        CHECK(s.ui.hot() == "test/" + tab);
        s.click_on(tab);
        CHECK(r.value == key);
        s.frame();
        s.press(UiKey::Left);
        CHECK(r.value == "first");
        s.press(UiKey::Right);
        settle(s);
        CHECK(r.value == key);
        CHECK(s.ui.focus() == "test/" + tab);

        s.press(UiKey::Delete);
        s.click_on(tab + "/close");
        const Vec2 at = middle(s, tab + "/text");
        s.ui.feed(InputEvent::move(at.x, at.y));
        s.ui.feed(InputEvent::down(at.x, at.y, 0.0, PointerButton::Middle));
        s.ui.feed(InputEvent::up(at.x, at.y, 0.0, PointerButton::Middle));
        s.frame();
        CHECK(r.closes == std::vector<std::string>{key, key, key});

        s.focus(tab);
        s.press(UiKey::Right, mods::kShift);
        CHECK(r.items[2].key == key);
        settle(s);
        CHECK(s.ui.focus() == "test/" + tab);
        const fa::Rect first = s.at("t/strip/tab:first").rect;
        const Vec2 from = middle(s, tab + "/text");
        s.drag(from, {first.x + 4.0f, from.y});
        CHECK(r.items[0].key == key);
    }
}

TEST_CASE("toolui tabs: any key is chosen from the menu of the rest") {
    std::vector<std::string> keys = numbered_keys(8);
    const std::vector<std::string> odd = {"a/b", "50%", std::string(128, 'k'), std::string(127, 'k') + "j"};
    keys.insert(keys.end(), odd.begin(), odd.end());
    Row r(keys);
    Stage s([&](Ui& ui) { r.declare(ui); });
    s.width = 400;
    settle(s);
    for (const std::string& key : odd) {
        CAPTURE(key);
        r.value = "Tab 0";
        settle(s);
        s.click_on("t/more");
        settle(s);
        REQUIRE(registry_press(s.ui, "test/" + id_of(s, Role::MenuItem, key)).ok());
        settle(s);
        CHECK(r.value == key);
        CHECK(s.at(id_of(s, Role::Tab, key)).selected);
    }
    CHECK_MESSAGE(s.ui.errors().empty(), s.first_error());
}

TEST_CASE("toolui tabs: the keyboard moves the chosen one out of sight and stays on it") {
    Row r(numbered_keys(30));
    r.props.reorderable = true;
    Stage s([&](Ui& ui) { r.declare(ui); });
    s.width = 500;
    settle(s);
    const int fit = count_tabs(s, numbered_keys(30));
    const std::string tab = "test/t/strip/tab:Tab 0";
    s.focus("t/strip/tab:Tab 0");

    s.press(UiKey::End, mods::kShift);
    settle(s);
    CHECK(r.items.back().key == "Tab 0");
    CHECK(s.has("t/strip/tab:Tab 0"));
    CHECK(s.ui.focus() == tab);
    s.press(UiKey::Home, mods::kShift);
    settle(s);
    CHECK(r.items.front().key == "Tab 0");
    CHECK(s.ui.focus() == tab);
    for (int i = 1; i <= fit + 2; ++i) {
        CAPTURE(i);
        s.press(UiKey::Right, mods::kShift);
        settle(s);
        CHECK(r.items[std::size_t(i)].key == "Tab 0");
        CHECK(s.ui.focus() == tab);
    }
    s.press(UiKey::Right);
    settle(s);
    CHECK(r.value == r.items[std::size_t(fit + 3)].key);
    CHECK(s.ui.focus() == "test/t/strip/tab:" + r.value);
}

TEST_CASE("toolui tabs: thousands that do not fit are searched for, and every one of them is reached") {
    for (const int count : {2500, 5000}) {
        CAPTURE(count);
        Row r(numbered_keys(count));
        r.items[std::size_t(count - 1)].unsaved = true;
        Stage s([&](Ui& ui) { r.declare(ui); });
        s.width = 1000;
        settle(s);
        CHECK_FALSE(s.has("t/more"));
        CHECK(s.at("t/find").name == std::to_string(count - count_tabs(s, numbered_keys(count))) + " more");
        const fa::Rect find = s.at("t/find").rect;
        CHECK(find.x + find.w <= 1000.0f);

        const auto look_for = [&](const std::string& name) {
            s.click_on("t/find");
            settle(s);
            s.type(name);
            settle(s);
            s.press(UiKey::Enter);
            settle(s);
            CHECK(r.value == name);
            CHECK(s.has("t/strip/tab:" + name));
        };
        look_for("Tab " + std::to_string(count - 1));
        look_for("Tab 0");  // what does not fit is another list now
        CHECK(s.ui.nodes().size() < 100);
        CHECK_MESSAGE(s.ui.errors().empty(), s.first_error());
    }
}

TEST_CASE("toolui tabs: a double press is told, and one dragged out of the row is the host's") {
    Row r({"a", "b", "c"});
    r.props.reorderable = true;
    r.props.detachable = true;
    Stage s([&](Ui& ui) { r.declare(ui); });
    settle(s);
    s.click_on("t/strip/tab:b");
    CHECK(r.doubles.empty());
    s.click_on("t/strip/tab:b");
    CHECK(r.doubles == std::vector<std::string>{"b"});

    // Along the row, and a little off it, it is moved.
    const Vec2 a = middle(s, "t/strip/tab:a");
    const fa::Rect c = s.at("t/strip/tab:c").rect;
    s.drag(a, {c.x + c.w - 4.0f, a.y + 8.0f});
    CHECK(r.order() == "b c a ");
    CHECK(r.outs.empty());
    settle(s);

    const Vec2 b = middle(s, "t/strip/tab:b");
    s.ui.feed(InputEvent::move(b.x, b.y, 10.0));
    s.ui.feed(InputEvent::down(b.x, b.y, 10.0));
    s.frame();
    s.ui.feed(InputEvent::move(b.x, b.y + 200.0f, 10.0));
    s.frame();
    CHECK(r.outs == std::vector<std::string>{"b"});
    CHECK(r.carried == 1);
    s.frame();
    REQUIRE(s.ui.drag_data() != nullptr);
    CHECK(s.ui.drag_data()->data == "b");
    s.ui.feed(InputEvent::move(c.x + 4.0f, b.y, 10.0));  // back over the row: it is not moved by the row any more
    s.frame();
    s.ui.feed(InputEvent::up(c.x + 4.0f, b.y, 10.0));
    settle(s);
    CHECK(r.order() == "b c a ");
    CHECK(r.outs.size() == 1);
    CHECK(s.ui.drag_data() == nullptr);

    // One that is not moved along the row leaves it all the same.
    r.props.reorderable = false;
    settle(s);
    const Vec2 only = middle(s, "t/strip/tab:c");
    s.drag(only, {only.x, only.y + 200.0f});
    CHECK(r.outs == std::vector<std::string>{"b", "c"});
    CHECK(r.order() == "b c a ");
    s.ui.feed(InputEvent::up(only.x, only.y + 200.0f));
    settle(s);

    // Without it a drag away is the row's own.
    r.props.reorderable = true;
    r.props.detachable = false;
    settle(s);
    const Vec2 from = middle(s, "t/strip/tab:b");
    s.drag(from, {from.x, from.y + 200.0f});
    CHECK(r.outs.size() == 2);
}

TEST_CASE("toolui tabs: from data the chosen one that leaves hands over to its neighbour, and the order stays") {
    Json tree = Json::parse(R"({"id": "t", "kind": "tabs", "name": "Panels",
                                "props": {"tabs": ["a", "b", "c"], "reorderable": true}})");
    std::uint64_t revision = 1;
    Stage s([&](Ui& ui) { build_from_data(ui, tree, KindTable::standard(), revision); });
    settle(s);
    std::string told;
    const auto hear = [&] {
        told.clear();
        for (const UiEvent& event : s.ui.take_events())
            if (event.event == "choose") told += event.value.dump() + " ";
    };
    const auto give = [&](const char* tabs) {
        tree["props"]["tabs"] = Json::parse(tabs);
        ++revision;
        s.frame();  // as a host that changed its data
        settle(s);
        hear();
    };
    s.click_on("t/strip/tab:b");
    s.press(UiKey::Left);  // chooses "a"
    s.press(UiKey::Right, mods::kShift);
    settle(s);
    hear();
    CHECK(s.at("t/strip/tab:a").rect.x > s.at("t/strip/tab:b").rect.x);

    give(R"(["a", "b", "c"])");  // the same again: the user's order
    CHECK(s.at("t/strip/tab:a").rect.x > s.at("t/strip/tab:b").rect.x);
    CHECK(told.empty());

    s.click_on("t/strip/tab:b");
    hear();
    give(R"(["a", "c"])");  // "b" was first in the row: "a" is there now
    CHECK(s.at("t").value == "a");
    CHECK(told == R"("a" )");
    s.click_on("t/strip/tab:c");
    hear();
    give(R"(["a"])");
    CHECK(s.at("t").value == "a");
    CHECK(told == R"("a" )");
    give("[]");
    CHECK_MESSAGE(s.ui.errors().empty(), s.first_error());
    CHECK_FALSE(s.has("t/strip/tab:a"));
    give(R"(["d", "e"])");
    CHECK(s.at("t").value == "d");
}

TEST_CASE("toolui tabs: a menu is asked for by the right button and by the keyboard, and each tab says where it is") {
    Row r({"a", "b"});
    r.props.menu = true;
    std::vector<std::string> asked;
    std::string target;
    Stage s([&](Ui& ui) {
        r.declare(ui);
        if (!r.result.menuAsked.empty()) {
            asked.push_back(r.result.menuAsked);
            target = r.result.menuTarget;
        }
        if (target.empty()) return;
        fa::toolui::context_menu(
            ui, "menu", {.target = target, .name = literal_text("Tab"), .items = {{.label = "Close", .key = "x"}}});
    });
    settle(s);
    REQUIRE(r.result.places.size() == 2);
    CHECK(r.result.places[1].key == "b");
    CHECK(r.result.places[1].id == "test/t/strip/tab:b");
    CHECK(r.result.places[1].rect.x == s.at("t/strip/tab:b").rect.x);
    CHECK(r.result.places[1].rect.w == s.at("t/strip/tab:b").rect.w);

    const Vec2 b = middle(s, "t/strip/tab:b");
    s.ui.feed(InputEvent::move(b.x, b.y));
    s.ui.feed(InputEvent::down(b.x, b.y, 0.0, PointerButton::Secondary));
    s.ui.feed(InputEvent::up(b.x, b.y, 0.0, PointerButton::Secondary));
    s.frame();
    s.frame();
    CHECK(asked == std::vector<std::string>{"b"});
    CHECK(target == "test/t/strip/tab:b");
    CHECK(r.value == "a");  // asking for a menu chooses nothing
    CHECK(s.has("menu"));

    for (const bool menuKey : {false, true}) {
        s.press(UiKey::Escape);
        settle(s);
        CHECK_FALSE(s.has("menu"));
        asked.clear();
        s.focus("t/strip/tab:a");
        if (menuKey)
            s.press(UiKey::Menu);
        else
            s.press(UiKey::F10, mods::kShift);
        settle(s);
        CHECK(asked == std::vector<std::string>{"a"});
        CHECK(s.has("menu"));
    }
}

TEST_CASE("toolui tabs: a tab shown by another row of the same scope keeps the keyboard") {
    std::vector<TabItem> left{{.key = "a", .name = literal_text("a")}, {.key = "b", .name = literal_text("b")}};
    std::vector<TabItem> right{{.key = "c", .name = literal_text("c")}};
    Stage s([&](Ui& ui) {
        tabs(ui, "left", {.name = literal_text("Left"), .tabs = left, .value = "a", .tabScope = "test/panels"});
        tabs(ui, "right", {.name = literal_text("Right"), .tabs = right, .value = "c", .tabScope = "test/panels"});
    });
    settle(s);
    s.ui.set_focus("test/panels/tab:b");
    s.frame();
    REQUIRE(s.ui.focus() == "test/panels/tab:b");
    right.push_back(left.back());
    left.pop_back();
    s.ui.invalidate();
    settle(s);
    CHECK(s.ui.focus() == "test/panels/tab:b");
    CHECK(s.ui.errors().empty());
    const Vec2 moved = middle(s, "panels/tab:b"), first = middle(s, "panels/tab:c");
    CHECK(moved.x > first.x);
}

TEST_CASE("toolui tabs: from data a double press, a menu and a drag out are told") {
    const Json tree = Json::parse(R"({"id": "t", "kind": "tabs", "name": "Panels",
                                      "props": {"tabs": ["a", "b"], "menu": true, "detachable": true}})");
    Stage s([&](Ui& ui) { build_from_data(ui, tree); });
    settle(s);
    s.click_on("t/strip/tab:b");
    s.click_on("t/strip/tab:b");
    const Vec2 b = middle(s, "t/strip/tab:b");
    s.ui.feed(InputEvent::down(b.x, b.y, 20.0, PointerButton::Secondary));
    s.ui.feed(InputEvent::up(b.x, b.y, 20.0, PointerButton::Secondary));
    s.frame();
    settle(s);
    s.drag(middle(s, "t/strip/tab:a"), {b.x, b.y + 200.0f});
    std::string told;
    for (const UiEvent& event : s.ui.take_events())
        if (event.event == "choose") told += event.value.dump() + "\n";
    CHECK(told == "\"b\"\n"
                  "{\"doubleClick\":\"b\"}\n"
                  "{\"menu\":\"b\",\"source\":\"test/t/strip/tab:b\"}\n"
                  "{\"dragOut\":\"a\",\"source\":\"test/t/strip/tab:a\"}\n");
}
