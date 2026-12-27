// What the Hierarchy reads of a World (hierarchy_model.h): the rows of its tree, the search and the two selections. No
// window, no engine.
#include <string>
#include <vector>

#include "doctest.h"
#include "fa/scene/world.h"
#include "fa/toolui/data.h"
#include "fa/toolui/theme.h"
#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/lists.h"
#include "hierarchy_model.h"
#include "selection.h"

using namespace fa;
using namespace fa::editor;

namespace {

using Ids = std::vector<std::string>;

Ids children_of(const HierarchyTree& tree, const std::string& key) {
    Ids out;
    for (std::size_t i = 0; i < tree.child_count(key); ++i)
        if (const std::string kid = tree.child(key, i); !kid.empty()) out.push_back(kid);
    return out;
}

Ids rows_of(const HierarchySearch& search) {
    Ids out;
    for (std::size_t i = 0; i < search.count(); ++i) out.push_back(search.key(i));
    return out;
}

}  // namespace

TEST_CASE("hierarchy: the tree lists roots and children, not what the streamer draws with or what is going") {
    World w;
    const Entity house = w.create("House", "house");
    const Entity door = w.create("Door", "door");
    const Entity proxy = w.create("", "proxy");
    w.create("", "lamp");
    w.info(proxy).streamedProxy = true;
    w.set_parent(door, house);

    HierarchyTree tree;
    toolui::OpenKeys open;
    tree.look(&w, open);
    CHECK(children_of(tree, "") == Ids{"house", "lamp"});
    CHECK(children_of(tree, "house") == Ids{"door"});
    CHECK(tree.parent("door") == std::string("house"));
    CHECK(tree.parent("house") == std::string());
    CHECK_FALSE(tree.parent("proxy"));
    CHECK_FALSE(tree.parent("nothing"));
    CHECK(tree.text("house") == "House  (house)");
    CHECK(tree.text("lamp") == "lamp");
    CHECK(tree.edit_text("house") == "House");
    CHECK(tree.edit_text("lamp").empty());
    CHECK(tree.tip("house") == "id: house");
    CHECK(tree.tip("lamp").empty());

    // Roots with children open by themselves, once.
    CHECK(open.open("house", false));
    open.set("house", false, false);

    // An edit of a value is not another list; a new entity or another parent is.
    const std::uint64_t before = tree.revision();
    w.info(house).active = false;
    tree.look(&w, open);
    CHECK(tree.revision() == before);
    w.create("Tree", "tree");
    tree.look(&w, open);
    CHECK(tree.revision() != before);
    CHECK(children_of(tree, "") == Ids{"house", "lamp", "tree"});
    CHECK_FALSE(open.open("house", false));

    w.destroy(door);  // still in the world until it is flushed
    tree.look(&w, open);
    CHECK(tree.child_count("house") == 0);
    CHECK_FALSE(tree.parent("door"));

    tree.look(nullptr, open);
    CHECK(tree.child_count("") == 0);
    CHECK(tree.text("house").empty());
}

TEST_CASE("hierarchy: a held read keeps the old rows, and what is gone meanwhile has no row") {
    World w;
    const Entity first = w.create("A", "a");
    w.create("B", "b");
    HierarchyTree tree;
    toolui::OpenKeys open;
    tree.look(&w, open);
    const std::uint64_t before = tree.revision();
    w.create("C", "c");
    w.destroy_immediate(first);
    tree.look(&w, open, true);
    CHECK(tree.revision() == before);
    CHECK(tree.child_count("") == 2);
    CHECK(tree.child("", 0).empty());
    CHECK(tree.text("a").empty());
    tree.look(&w, open);
    CHECK(tree.revision() != before);
    CHECK(children_of(tree, "") == Ids{"b", "c"});

    // A search: what goes while a pass is under way is skipped; a held one starts no new pass.
    HierarchySearch search;
    search.query("item");
    for (int i = 0; i < 20; ++i) w.create("Item", "item_" + std::to_string(i));
    CHECK(search.step(w, 10));
    w.destroy_immediate(w.find_by_id("item_15"));
    while (search.step(w, 10, true)) {
    }
    CHECK(search.count() == 19);
    w.create("Item", "item_late");
    CHECK_FALSE(search.step(w, 100, true));
    CHECK(search.count() == 19);
    CHECK_FALSE(search.step(w, 100));
    CHECK(search.count() == 20);
}

TEST_CASE("hierarchy: the search takes every word of name or id, a part of the world at a time") {
    World w;
    for (int i = 0; i < 25; ++i) w.create(i % 2 ? "Red Coin" : "Blue Gem", "item_" + std::to_string(i));

    HierarchySearch search;
    CHECK_FALSE(search.active());
    CHECK_FALSE(search.step(w));
    search.query("COIN _1");
    CHECK(search.active());
    CHECK_FALSE(search.done());
    CHECK(search.step(w, 10));   // more to look at
    CHECK_FALSE(search.done());  // a row that is not there yet may still come
    CHECK(rows_of(search) == Ids{"item_1"});
    CHECK(search.step(w, 10));
    CHECK_FALSE(search.step(w, 10));
    CHECK(search.done());
    CHECK(rows_of(search) == Ids{"item_1", "item_11", "item_13", "item_15", "item_17", "item_19"});
    CHECK(search.index_of("item_13") == std::size_t(2));
    CHECK_FALSE(search.index_of("item_2"));
    CHECK(search.text(0) == "Red Coin  (item_1)");
    CHECK(search.edit_text(0) == "Red Coin");

    // Nothing changed: nothing is looked at, nothing moves.
    const std::uint64_t still = search.revision();
    CHECK_FALSE(search.step(w, 10));
    CHECK(search.revision() == still);

    // The world changed: what was found stays until the new pass is whole.
    w.destroy_immediate(w.find_by_id("item_13"));
    CHECK(search.step(w, 10));
    CHECK(search.count() == 6);
    CHECK(search.step(w, 10));
    CHECK_FALSE(search.step(w, 10));
    CHECK(rows_of(search) == Ids{"item_1", "item_11", "item_15", "item_17", "item_19"});

    // The same words again change nothing; other words start over.
    const std::uint64_t kept = search.revision();
    search.query("COIN _1");
    CHECK(search.revision() == kept);
    search.query("gem item_2");
    CHECK(search.count() == 0);
    CHECK_FALSE(search.step(w, 100));
    CHECK(rows_of(search) == Ids{"item_2", "item_20", "item_22", "item_24"});
    search.query("");
    CHECK_FALSE(search.active());
    CHECK(search.count() == 0);
}

TEST_CASE("hierarchy: the editor's selection and the tree's stay the same, with one primary") {
    Selection editor;
    editor.add("c");
    editor.add("a");
    toolui::Selection view;
    hierarchy_show_selection(editor, view);
    CHECK(view.keys.size() == 2);
    CHECK(view.keys.contains("a"));
    CHECK(view.cursor == "a");
    CHECK(view.anchor == "a");

    // Ctrl+click adds one: the old ones keep their order, the new one is the primary.
    view.keys.insert("b");
    view.cursor = "b";
    hierarchy_take_selection(view, editor);
    CHECK(editor.ids() == Ids{"c", "a", "b"});
    CHECK(editor.primary() == "b");

    // Ctrl+click takes the cursor's row out: the primary before stays if it can.
    editor.add("c");
    view.keys.erase("b");
    view.cursor = "b";
    hierarchy_take_selection(view, editor);
    CHECK(editor.primary() == "c");
    CHECK(editor.size() == 2);

    view.keys = toolui::KeySet();
    view.cursor.clear();
    hierarchy_take_selection(view, editor);
    CHECK(editor.empty());
}

TEST_CASE("hierarchy: a range enters the selection in the order shown, not by id") {
    World w;
    const Entity box = w.create("Box", "box");
    const Entity two = w.create("Two", "item_2");
    w.create("Ten", "item_10");
    w.set_parent(two, box);  // shown right after the box, before item_10, which sorts before it by id

    Selection editor;
    toolui::Selection view;
    view.keys = toolui::KeySet({"box", "item_10", "item_2"});  // as a set holds them
    view.cursor = "item_10";
    hierarchy_take_selection(view, editor, [&](Ids& added) { hierarchy_sort_as_shown(w, added); });
    CHECK(editor.ids() == Ids{"box", "item_2", "item_10"});

    Ids ids{"item_10", "gone", "item_2"};
    hierarchy_sort_as_shown(w, ids);
    CHECK(ids == Ids{"item_2", "item_10", "gone"});

    HierarchySearch found;
    found.query("item_");
    CHECK_FALSE(found.step(w));
    ids = {"item_10", "gone", "item_2"};
    found.sort_as_shown(ids);
    CHECK(ids == Ids{"item_2", "item_10", "gone"});  // the order they were made
}

TEST_CASE("hierarchy: thousands selected pass both ways, and the set answers for each") {
    const std::size_t n = kHierarchyManyKeys + 100;
    Ids ids;
    for (std::size_t i = 0; i < n; ++i) ids.push_back("e" + std::to_string(i));

    Selection editor;
    const std::uint64_t before = editor.revision();
    editor.set(ids, "e7");
    CHECK(editor.revision() != before);
    CHECK(editor.size() == n);
    CHECK(editor.contains("e0"));
    CHECK(editor.contains(ids.back()));
    CHECK_FALSE(editor.contains("f0"));
    editor.toggle("e0");  // the index behind contains() follows every change
    CHECK_FALSE(editor.contains("e0"));
    editor.add("f0");
    CHECK(editor.contains("f0"));
    editor.clear();
    CHECK_FALSE(editor.contains("f0"));

    editor.set(ids, "e7");
    toolui::Selection view;
    hierarchy_show_selection(editor, view);
    CHECK(view.keys.size() == n);
    CHECK(view.keys.contains("e42"));
    CHECK(view.cursor == "e7");
    Selection back;
    hierarchy_take_selection(view, back);
    CHECK(back.size() == n);
    CHECK(back.primary() == "e7");
    view.cursor = "gone";  // the cursor names nothing selected: the primary stays
    hierarchy_take_selection(view, back);
    CHECK(back.primary() == "e7");
    view.cursor = "e3";
    hierarchy_take_selection(view, back);
    CHECK(back.primary() == "e3");
}

TEST_CASE("hierarchy: 100,000 entities: a search looks at a fixed number at each step") {
    World w;
    for (int i = 0; i < 100000; ++i) w.create("Crate", "c" + std::to_string(i));

    HierarchyTree tree;
    toolui::OpenKeys open;
    tree.look(&w, open);
    CHECK(tree.root_count() == 100000);

    HierarchySearch search;
    search.query("c99999");
    std::size_t steps = 1;
    while (search.step(w)) ++steps;
    CHECK(steps == 100000 / HierarchySearch::kPerStep);
    CHECK(search.count() == 1);
}

TEST_CASE("hierarchy: a tree over 100,000 entities declares the rows on screen, and a still one asks for no frame") {
    World w;
    for (int i = 0; i < 100000; ++i) w.create("Crate", "c" + std::to_string(i));
    toolui::OpenKeys open;
    HierarchyTree model;
    model.look(&w, open);
    REQUIRE(model.root_count() == 100000);

    toolui::Strings strings;
    toolui::Ui ui{"test", strings};
    const toolui::Theme theme = toolui::Theme::graphite();
    toolui::Selection selection;
    double now = 0.0;
    const auto build = [&] {
        ui.begin({400, 600, 1.0f}, theme);
        toolui::TreeProps props;
        props.name = toolui::literal_text("Entities");
        props.model = &model;
        props.selection = &selection;
        props.open = &open;
        props.layout.width = 400.0f;
        props.layout.height = 600.0f;
        (void)toolui::tree(ui, "tree", props);
        ui.end();
    };
    // What the first builds leave to do (the rows of the tree are found a part at a time) ends, and then it is still.
    int builds = 0;
    while (builds < 100 && ui.next_frame(now += 5.0, {400, 600, 1.0f}).build) {
        build();
        ++builds;
    }
    CHECK(builds < 100);  // a big tree is laid out a part at each build
    CHECK(ui.errors().empty());
    CHECK(ui.find(toolui::Role::TreeItem, "Crate").size() < 60);
}
