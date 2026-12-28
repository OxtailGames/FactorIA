// The model of what one run of the assistant changed (ai_changes.h) and the plan that undoes it. No window, no engine.
#include <algorithm>
#include <atomic>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <memory>
#include <string>
#include <thread>
#include <vector>

#include "ai_change_store.h"
#include "ai_changes.h"
#include "doctest.h"
#include "fa/core/fs.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"

using namespace fa;
using namespace fa::editor;
namespace stdfs = std::filesystem;

namespace {

std::shared_ptr<const Json> snapshot(const World& w) { return std::make_shared<const Json>(snapshot_scene(w)); }

void load(World& w, const Json& scene) {
    const LoadReport r = load_scene(w, scene, "test");
    INFO(r.summary());
    REQUIRE(r.error_count() == 0);
}

Json scene_before() {
    return Json::parse(R"({"format":"factoria.scene/1","entities":[
        {"id":"player","name":"Player","tags":["hero"],"components":{
            "Transform":{"position":[1,2,0]},"Sprite":{"color":[1,0,0,1]}}},
        {"id":"crate","name":"Crate","components":{"Collider2D":{}},
         "children":[{"id":"label","name":"Label"}]},
        {"id":"bin","name":"Bin"}]})");
}

// The changes a run would make, on the world itself.
void run_changes(World& w) {
    const auto type = [](const char* n) -> const TypeInfo& { return *TypeRegistry::global().find(n); };
    const auto patch = [&](const char* id, const char* t, const Json& fields) {
        REQUIRE(patch_component(w, w.find_by_id(id), type(t), fields).ok());
    };
    patch("player", "Transform", Json::parse(R"({"position":[5,2,0]})"));
    patch("player", "Sprite", Json::parse(R"({"color":[0,1,0,1]})"));
    patch("player", "EntityInfo", Json::parse(R"({"name":"Hero","active":false})"));
    patch("bin", "SpriteAnimator", Json::object());
    w.destroy(w.find_by_id("crate"));
    w.flush();
    LoadReport report;
    entity_from_json(w, Json::parse(R"({"id":"coin","name":"Coin","components":{"Sprite":{}},
        "children":[{"id":"glint","name":"Glint"}]})"),
                     kNullEntity, report, "test", "", -1);
    w.set_parent(w.find_by_id("bin"), w.find_by_id("player"), false, -1);
    w.settings().gravity2D = {0.0f, -3.0f};
}

std::size_t entry(const ChangeModel& m, ChangeKind kind, const std::string& entity, const std::string& field = "") {
    for (std::size_t i = 0; i < m.changes.size(); ++i) {
        const Change& c = m.changes[i];
        if (c.kind == kind && m.groups[c.group].entity == entity && c.field == field) return i;
    }
    FAIL("no entry for " << entity << " " << field);
    return 0;
}

std::vector<std::size_t> all(const ChangeModel& m) {
    std::vector<std::size_t> out(m.changes.size());
    for (std::size_t i = 0; i < out.size(); ++i) out[i] = i;
    return out;
}

// The scene's commands on a bare world, as the editor runs them.
void apply(World& w, const std::vector<ChangeStep>& steps) {
    for (const ChangeStep& s : steps) {
        const Json& a = s.args;
        const auto id = [&](const char* key) { return w.find_by_id(a.value(key, std::string())); };
        if (s.command == "scene.spawn") {
            LoadReport report;
            const Entity e = entity_from_json(w, a["entity"], kNullEntity, report, "test", "", -1);
            REQUIRE(w.alive(e));
            REQUIRE(report.error_count() == 0);
        } else if (s.command == "scene.destroy") {
            w.destroy(id("id"));
            w.flush();
        } else if (s.command == "scene.set_parent") {
            w.set_parent(id("id"), id("parent"), false, a.value("index", -1));
        } else if (s.command == "scene.remove_component") {
            w.remove(id("id"), *TypeRegistry::global().find(a["component"].get<std::string>()));
        } else {
            REQUIRE(s.command == "scene.set_component");
            const TypeInfo& t = *TypeRegistry::global().find(a["component"].get<std::string>());
            if (t.name == "SceneSettings")
                REQUIRE(patch_settings(w, a["fields"]));
            else
                REQUIRE(patch_component(w, id("id"), t, a["fields"]).ok());
        }
    }
}

struct Made {
    World world;
    ChangeModel model;
    Made() {
        load(world, scene_before());
        ChangeSource src;
        src.checkpoint = "c1";
        src.before = snapshot(world);
        run_changes(world);
        src.after = snapshot(world);
        model = build_change_model(src);
    }
};

struct Folder {
    stdfs::path path;  // of this process alone: two runs of the tests at once do not share it
    Folder() {
        const fa::Result<stdfs::path> made = fa::fs::make_temp_dir("fa_ai_changes_test");
        REQUIRE(made.ok());
        path = made.value();
    }
    ~Folder() {
        std::error_code ec;
        stdfs::remove_all(path, ec);
    }
    stdfs::path file(const char* name, const std::string& text) const {
        std::ofstream out(path / name, std::ios::binary);
        out << text;
        return path / name;
    }
};

}  // namespace

TEST_CASE("a run's scene changes are entries by entity, with values as read") {
    Made made;
    const ChangeModel& m = made.model;
    CHECK(!m.noScene);
    CHECK(m.omitted == 0);
    const Change& pos = m.changes[entry(m, ChangeKind::Field, "player", "position")];
    CHECK(pos.component == "Transform");
    CHECK(pos.beforeText == "1, 2, 0");
    CHECK(pos.afterText == "5, 2, 0");
    const Change& color = m.changes[entry(m, ChangeKind::Field, "player", "color")];
    CHECK(color.beforeText == "#ff0000");
    CHECK(color.afterText == "#00ff00");
    CHECK(m.changes[entry(m, ChangeKind::Field, "player", "name")].afterText == "Hero");
    CHECK(m.changes[entry(m, ChangeKind::Field, "player", "active")].afterText == "false");
    const Change& added = m.changes[entry(m, ChangeKind::EntityAdded, "coin")];
    CHECK(added.children == 1);
    const Change& removed = m.changes[entry(m, ChangeKind::EntityRemoved, "crate")];
    CHECK(removed.children == 1);
    CHECK(removed.count == 1);
    CHECK(m.changes[entry(m, ChangeKind::EntityMoved, "bin")].afterText == "Hero (player)");
    CHECK(m.changes[entry(m, ChangeKind::ComponentAdded, "bin")].component == "SpriteAnimator");
    // The child of the new entity is part of it, not an entry of its own.
    for (const Change& c : m.changes) CHECK(m.groups[c.group].entity != "glint");
    CHECK(m.groups.front().settings);
    CHECK(m.changes[0].field == "gravity2D");
    for (const ChangeGroup& g : m.groups)
        for (std::uint32_t i = g.first; i < g.first + g.count; ++i) CHECK(&m.groups[m.changes[i].group] == &g);
}

TEST_CASE("undoing every entry brings the scene back, and putting them back the run's") {
    Made made;
    World& w = made.world;
    const Json after = snapshot_scene(w);
    const ChangePlan undo = plan_change(made.model, all(made.model), false, w);
    CHECK(undo.changed.empty());
    CHECK(undo.impossible.empty());
    CHECK(undo.scene.size() == made.model.changes.size());
    apply(w, undo.steps);
    World original;
    load(original, scene_before());
    const Json want = snapshot_scene(original);
    Json got = snapshot_scene(w);
    CHECK(got["settings"] == want["settings"]);
    for (const char* id : {"player", "crate", "label", "bin"}) {
        REQUIRE(w.alive(w.find_by_id(id)));
        EntityJsonOptions o;
        o.includeChildren = false;
        CHECK(entity_to_json(w, w.find_by_id(id), o) == entity_to_json(original, original.find_by_id(id), o));
    }
    CHECK(!w.alive(w.find_by_id("coin")));
    const ChangePlan redo = plan_change(made.model, all(made.model), true, w);
    CHECK(redo.changed.empty());
    CHECK(redo.impossible.empty());
    apply(w, redo.steps);
    for (const char* id : {"player", "coin", "glint", "bin"}) CHECK(w.alive(w.find_by_id(id)));
    CHECK(!w.alive(w.find_by_id("crate")));
    CHECK(snapshot_scene(w)["settings"] == after["settings"]);
    CHECK(plan_change(made.model, all(made.model), true, w).steps.empty());  // already as asked
}

TEST_CASE("one entry is undone alone, and a value changed since is named instead of written silently") {
    Made made;
    World& w = made.world;
    const std::size_t pos = entry(made.model, ChangeKind::Field, "player", "position");
    const std::vector<std::size_t> one{pos};
    ChangePlan plan = plan_change(made.model, one, false, w);
    REQUIRE(plan.steps.size() == 1);
    CHECK(plan.steps[0].command == "scene.set_component");
    CHECK(plan.changed.empty());
    CHECK(change_name(made.model, pos) == "player / Transform.position");

    REQUIRE(patch_component(w, w.find_by_id("player"), *TypeRegistry::global().find("Transform"),
                            Json::parse(R"({"position":[9,9,0]})"))
                .ok());
    plan = plan_change(made.model, one, false, w);
    REQUIRE(plan.changed.size() == 1);
    CHECK(plan.changed[0] == pos);
    CHECK(plan.steps.size() == 1);  // the step is there for a person who says yes

    w.destroy(w.find_by_id("player"));
    w.flush();
    plan = plan_change(made.model, one, false, w);
    CHECK(plan.steps.empty());
    CHECK(plan.impossible.size() == 1);
}

TEST_CASE("files are listed with their lines counted and a bounded diff") {
    Folder dir;
    std::string before, after;
    for (int i = 0; i < 400; ++i) before += "line " + std::to_string(i) + "\n";
    after = before;
    after.replace(after.find("line 10\n"), 8, "ten\n");
    after += "tail\n";
    ChangeSource src;
    src.files.push_back({"scripts/a.js", ChangeFileState::Modified, dir.file("a0", before), dir.file("a1", after)});
    src.files.push_back({"new.txt", ChangeFileState::Added, {}, dir.file("n", "one\r\ntwo\r\n")});
    src.files.push_back({"old.png", ChangeFileState::Deleted, dir.file("o", std::string("\x89PNG\0\0", 6)), {}});
    const ChangeModel m = build_change_model(src);
    CHECK(m.noScene);
    REQUIRE(m.changes.size() == 3);
    const Change& a = m.changes[0];
    CHECK(a.text);
    CHECK(a.linesAdded == 2);
    CHECK(a.linesRemoved == 1);
    CHECK(!a.linesCut);
    CHECK(a.hashAfter.size() == 64);
    CHECK(std::count_if(a.lines.begin(), a.lines.end(), [](const ChangeLine& l) { return l.op == '@'; }) == 1);
    CHECK(m.changes[1].linesAdded == 2);
    CHECK(m.changes[1].lines[0].text == "one");
    CHECK(!m.changes[2].text);
    CHECK(m.changes[2].sizeBefore == 6);
    CHECK(m.changes[2].hashAfter.empty());

    ChangeLimits small;
    small.entries = 2;
    small.diffLines = 3;
    small.textBytes = 100;
    const ChangeModel cut = build_change_model(src, small);
    CHECK(cut.changes.size() == 2);
    CHECK(cut.omitted == 1);
    CHECK(!cut.changes[0].text);  // too long to diff: its size only
    CHECK(cut.changes[0].sizeAfter == after.size());

    std::atomic<bool> stop{true};
    CHECK(build_change_model(src, {}, &stop).changes.empty());
}

TEST_CASE("a text diff handles rewrites") {
    int added = 0, removed = 0;
    std::vector<ChangeLine> lines;
    CHECK(diff_text_lines("a\nb\nc\n", "a\nx\nc\n", 50, 100, added, removed, lines));
    CHECK(added == 1);
    CHECK(removed == 1);
    REQUIRE(lines.size() == 4);
    CHECK(lines[1].op == '-');
    CHECK(lines[2].op == '+');
    std::string big0, big1;
    for (int i = 0; i < 4000; ++i) big0 += "a" + std::to_string(i) + "\n", big1 += "b" + std::to_string(i) + "\n";
    CHECK(!diff_text_lines(big0, big1, 10, 100, added, removed, lines));
    CHECK(added == 4000);
    CHECK(removed == 4000);
    CHECK(lines.size() == 10);
}

TEST_CASE("the model and its marks are kept as JSON, and what cannot be read is left out") {
    Made made;
    const Json j = change_model_json(made.model);
    const ChangeModel back = change_model_from_json(Json::parse(j.dump()));
    CHECK(change_model_json(back) == j);

    ChangeMarks marks;
    marks.set(2, ChangeMark::Undone);
    marks.set(0, ChangeMark::Kept);
    marks.safety[2] = "s1";
    const ChangeMarks read = change_marks_from_json(Json::parse(change_marks_json(marks).dump()), 3);
    CHECK(read.of(0) == ChangeMark::Kept);
    CHECK(read.of(1) == ChangeMark::None);
    CHECK(read.of(2) == ChangeMark::Undone);
    CHECK(read.safety.at(2) == "s1");
    // Entries the model does not have, and keys that are not numbers, are not read.
    CHECK(change_marks_from_json(Json::parse(R"({"marks":"kkkk","safety":{"9":"a","x":"b"}})"), 2).marks.size() == 2);
    CHECK(change_marks_from_json(Json::parse(R"({"marks":7,"safety":{"9":"a","x":"b"}})"), 2).safety.empty());
    CHECK(change_model_from_json(Json::parse(R"({"groups":[1,{"changes":[{"kind":"nope"},7]}]})")).groups.empty());
    CHECK(change_model_from_json(Json("text")).changes.empty());
}

TEST_CASE("a huge value is not kept and cannot be undone alone") {
    ChangeSource src;
    World w;
    load(w, Json::parse(R"({"format":"factoria.scene/1","entities":[{"id":"e","name":"E"}]})"));
    src.before = snapshot(w);
    REQUIRE(patch_component(w, w.find_by_id("e"), *TypeRegistry::global().find("EntityInfo"),
                            Json::object({{"name", std::string(5000, 'x')}}))
                .ok());
    src.after = snapshot(w);
    ChangeLimits limits;
    limits.valueBytes = 1000;
    const ChangeModel m = build_change_model(src, limits);
    REQUIRE(m.changes.size() == 1);
    CHECK(m.changes[0].tooLarge);
    CHECK(m.changes[0].before.is_null());
    CHECK(m.changes[0].afterText.size() < 300);
    CHECK(plan_change(m, all(m), false, w).impossible.size() == 1);
}

TEST_CASE("models are made and read away from the caller, and marks outlive the editor") {
    Folder folder;
    const stdfs::path dir = folder.path / stdfs::path(u8"cambios \u00e1");
    Made made;
    const auto source = [&](const std::atomic<bool>&) {
        ChangeSource src;
        src.checkpoint = "20260101-000000-1";
        src.before = snapshot(made.world);
        World after;
        load(after, scene_before());
        src.after = snapshot(after);
        return src;
    };
    {
        ChangeStore store;
        store.open(dir);
        CHECK(!store.busy());
        store.build("20260101-000000-1", source);
        store.wait();
        const ChangeView view = store.get("20260101-000000-1");
        REQUIRE(view.model);
        CHECK(!view.pending);
        CHECK(!view.model->changes.empty());
        ChangeMarks marks = *view.marks;
        marks.set(0, ChangeMark::Kept);
        const std::uint64_t seen = store.revision();
        store.set_marks("20260101-000000-1", marks);
        CHECK(store.revision() > seen);
        CHECK(store.get("20260101-000000-1").marks->of(0) == ChangeMark::Kept);
        // Closed at once: what the person marked is still written.
    }
    ChangeStore again;
    again.open(dir);
    CHECK(again.get("20260101-000000-1").pending);
    again.wait();
    const ChangeView read = again.get("20260101-000000-1");
    REQUIRE(read.model);
    CHECK(read.marks->of(0) == ChangeMark::Kept);

    CHECK(again.get("20260101-000000-2").pending);
    again.wait();
    const ChangeView none = again.get("20260101-000000-2");
    CHECK(!none.pending);
    CHECK(!none.model);
    CHECK(!again.get("../outside").pending);
}

TEST_CASE("more runs on show than models are held for: they are read a few times, not for ever") {
    Folder folder;
    const auto source = [](const std::atomic<bool>&) {
        World before, after;
        before.create("player");
        ChangeSource src;
        src.scenePath = "scenes/main.scene.json";
        src.before = snapshot(before);
        src.after = snapshot(after);
        return src;
    };
    ChangeStore store;
    store.open(folder.path);
    std::vector<std::string> runs;
    for (std::size_t i = 0; i < ChangeStore::kKeptModels + 8; ++i) {
        runs.push_back("20260101-000000-" + std::to_string(i + 1));
        store.build(runs.back(), source);
    }
    store.wait();
    for (int round = 0; round < 20; ++round) {
        for (const std::string& run : runs) (void)store.get(run);
        store.wait();
    }
    const std::uint64_t settled = store.revision();
    for (int round = 0; round < 3; ++round) {
        for (const std::string& run : runs) CHECK(store.get(run).model != nullptr);
        CHECK(!store.busy());
    }
    CHECK(store.revision() == settled);
}

TEST_CASE("closing stops the model in the making, and another folder forgets it") {
    Folder folder;
    std::atomic<bool> started{false};
    const auto source = [&](const std::atomic<bool>& cancel) {
        started = true;
        // Only the store ends this; the clock is here so that a store that does not fails the test instead of hanging it.
        const auto until = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (!cancel && std::chrono::steady_clock::now() < until) std::this_thread::yield();
        CHECK_MESSAGE(cancel.load(), "the store did not cancel the model in the making");
        return ChangeSource{};
    };
    const auto wait_until_started = [&] {
        const auto until = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (!started && std::chrono::steady_clock::now() < until) std::this_thread::yield();
        REQUIRE(started.load());
    };
    {
        ChangeStore store;
        store.open(folder.path / "a");
        store.build("one", source);
        wait_until_started();
        CHECK(store.busy());
        CHECK(store.get("one").pending);
        store.open(folder.path / "b");
        store.wait();
        CHECK(store.get("one").pending);  // asked of the other folder, which has none
        store.wait();
        CHECK(!store.get("one").model);
        started = false;
        store.build("two", source);
        wait_until_started();
    }
    CHECK(!stdfs::exists(folder.path / "a" / "one.json"));
    CHECK(!stdfs::exists(folder.path / "b" / "two.json"));
}
