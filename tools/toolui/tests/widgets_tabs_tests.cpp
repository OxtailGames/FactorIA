// Tabs: choosing, closing, moving them by drag and by keyboard, the unsaved mark, the ones that do not fit, data and the
// registry, and what a still row of them costs.
#include <doctest.h>

#include <string>
#include <vector>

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
    std::vector<std::string> closes;
    int changes = 0, moves = 0;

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
