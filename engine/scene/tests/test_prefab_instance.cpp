// A scene saved with PrefabSave::Keep writes the entities a prefab made as {id, prefab, only the differences}.
#include <doctest.h>

#include <chrono>
#include <filesystem>

#include "fa/core/fs.h"
#include "fa/scene/serialize.h"

using namespace fa;

namespace {

struct TempProject {
    std::filesystem::path dir, oldRoot;
    TempProject() {
        oldRoot = fs::project_root();
        dir =
            std::filesystem::temp_directory_path() /
            ("fa_test_prefab_instance_" + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()));
        std::filesystem::create_directories(dir);
        fs::set_project_root(dir);
    }
    ~TempProject() {
        fs::set_project_root(oldRoot);
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
};

const char* kPanel = R"({
  "format": "factoria.prefab/1",
  "entity": {
    "id": "panel", "name": "Panel", "tags": ["ui"],
    "components": { "Sprite": { "layer": 1 } },
    "children": [
      { "id": "title", "name": "Title", "components": { "Text": { "text": "Hello", "fontSize": 30 } } },
      { "name": "Row", "children": [ { "id": "ok", "name": "Ok", "components": { "Text": { "text": "OK" } } } ] }
    ]
  }})";

TEST_CASE("a prefab instance with a normal map on an unlit sprite is warned about once, naming the prefab") {
    TempProject tp;
    REQUIRE(
        fs::write_text(
            "prefabs/crate.prefab.json",
            R"({"format":"factoria.prefab/1","entity":{"id":"crate","components":{"Sprite":{"normalMap":"n.png"}}}})")
            .ok());
    World w;
    const Json scene =
        Json::parse(R"({"format":"factoria.scene/1","entities":[{"id":"box","prefab":"prefabs/crate.prefab.json"}]})");
    const LoadReport report = load_scene(w, scene, "scenes/p.scene.json");
    REQUIRE(report.ok());
    int n = 0;
    for (const LoadMessage& m : report.messages)
        if (m.severity == LoadMessage::Severity::Warning && m.pointer.find("Sprite/normalMap") != std::string::npos) {
            ++n;
            CHECK(m.hint.find("prefabs/crate.prefab.json") != std::string::npos);
        }
    CHECK(n == 1);
}

void write_panel() { REQUIRE(fs::write_text("prefabs/panel.prefab.json", kPanel).ok()); }

// The scene as save_scene(Keep) writes it, in the canonical text of the files.
std::string saved_text(const World& w, std::vector<PrefabExpanded>* expanded = nullptr) {
    SaveSceneOptions o;
    o.skipSpawned = true;
    o.prefabs = PrefabSave::Keep;
    o.prefabsExpanded = expanded;
    return dump_scene_json(save_scene(w, o));
}
std::string saved_entities_text(const World& w, std::vector<PrefabExpanded>* expanded = nullptr) {
    SaveSceneOptions o;
    o.prefabs = PrefabSave::Keep;
    o.prefabsExpanded = expanded;
    return dump_scene_json(save_scene(w, o)["entities"]);
}

Json saved_entity(const World& w, const char* id, std::vector<PrefabExpanded>* expanded = nullptr) {
    SaveSceneOptions o;
    o.prefabs = PrefabSave::Keep;
    o.prefabsExpanded = expanded;
    Json scene = save_scene(w, o);
    for (const Json& e : scene["entities"])
        if (e.value("id", "") == id) return e;
    return Json();
}

World* load(World& w, const std::string& text) {
    LoadReport r = load_scene(w, Json::parse(text), "scenes/main.scene.json");
    INFO(r.summary());
    REQUIRE(r.ok());
    return &w;
}

}  // namespace

TEST_CASE("prefab instances: loading and saving an unedited scene gives the same text") {
    TempProject p;
    write_panel();
    // In the canonical form of the saver: id, prefab, name/tags/active, components, overrides, children.
    const std::string scene = R"({
      "format": "factoria.scene/1",
      "settings": { "gravity2D": [0, -980], "gravity3D": [0, -9.81, 0] },
      "entities": [
        { "id": "plain", "prefab": "prefabs/panel.prefab.json" },
        { "id": "moved", "prefab": "prefabs/panel.prefab.json", "name": "Moved", "tags": ["ui", "big"],
          "components": { "Transform": { "position": [10.0, 20.0, 0.0] }, "Sprite": { "layer": 7 } } },
        { "id": "deep", "prefab": "prefabs/panel.prefab.json",
          "overrides": { "title": { "components": { "Text": { "text": "Bye" } } },
                         "ok": { "name": "Done", "active": false } } },
        { "id": "withkid", "prefab": "prefabs/panel.prefab.json",
          "children": [ { "id": "extra", "components": { "Transform": { "position": [1.0, 2.0, 0.0] } } } ] },
        { "id": "inline", "components": { "Transform": { "position": [5.0, 5.0, 0.0] } } }
      ]})";
    World w;
    load(w, scene);
    // Two instances of one prefab: the second one's ids got a suffix; that must not show in the file.
    CHECK(w.find_by_id("title_2").is_null() == false);
    std::vector<PrefabExpanded> expanded;
    const std::string want = dump_scene_json(Json::parse(scene)["entities"]);
    CHECK(saved_entities_text(w, &expanded) == want);
    CHECK(expanded.empty());

    // Saved with the in-memory snapshot (marks) and loaded again, the origin survives.
    World w2;
    REQUIRE(load_scene(w2, snapshot_scene(w), "<snapshot>").ok());
    CHECK(saved_entities_text(w2) == want);
    CHECK(w2.info(w2.find_by_id("plain")).prefab == "prefabs/panel.prefab.json");
    CHECK(w2.info(w2.find_by_id("title_2")).fromPrefab);
    CHECK_FALSE(w2.info(w2.find_by_id("extra")).fromPrefab);
}

TEST_CASE("prefab instances: an edit saves only that override, and editing it back drops it") {
    TempProject p;
    write_panel();
    World w;
    load(w, R"({"format":"factoria.scene/1","entities":[{"id":"a","prefab":"prefabs/panel.prefab.json"}]})");
    Entity a = w.find_by_id("a");
    CHECK(saved_entity(w, "a") == Json::parse(R"({"id":"a","prefab":"prefabs/panel.prefab.json"})"));

    w.get<Sprite>(a)->layer = 9;
    w.get<Transform>(a)->position = Vec3{3, 4, 0};
    w.get<Text>(w.find_by_id("title"))->text = "Edited";
    Json edited = saved_entity(w, "a");
    CHECK(edited == Json::parse(R"({"id":"a","prefab":"prefabs/panel.prefab.json",
        "components":{"Transform":{"position":[3,4,0]},"Sprite":{"layer":9}},
        "overrides":{"title":{"components":{"Text":{"text":"Edited"}}}}})"));

    w.get<Sprite>(a)->layer = 1;  // the prefab's value again
    w.get<Transform>(a)->position = Vec3{0, 0, 0};
    w.get<Text>(w.find_by_id("title"))->text = "Hello";
    CHECK(saved_entity(w, "a") == Json::parse(R"({"id":"a","prefab":"prefabs/panel.prefab.json"})"));

    // A component the prefab does not have is written whole; a prefab file that changes still reaches the scene.
    w.add<Shape2D>(a).layer = 4;
    CHECK(saved_entity(w, "a")["components"]["Shape2D"] == Json::parse(R"({"layer":4})"));
    w.remove<Shape2D>(a);
    const std::string savedBefore = saved_text(w);
    REQUIRE(fs::write_text("prefabs/panel.prefab.json",
                           std::string(kPanel).replace(std::string(kPanel).find("\"layer\": 1"), 10, "\"layer\": 5"))
                .ok());
    World after;
    load(after, savedBefore);
    CHECK(after.get<Sprite>(after.find_by_id("a"))->layer == 5);
}

TEST_CASE("prefab instances: what an instance cannot say is written inline and reported") {
    TempProject p;
    write_panel();
    World w;
    load(w, R"({"format":"factoria.scene/1","entities":[
        {"id":"a","prefab":"prefabs/panel.prefab.json"},{"id":"b","prefab":"prefabs/panel.prefab.json"},
        {"id":"c","prefab":"prefabs/panel.prefab.json"}]})");
    // a: a child of the prefab was removed. b: a child added under a part of the prefab. c: a component removed.
    w.destroy(w.find_by_id("title"));
    w.flush();
    Entity bkid = w.create("kid", "kid");
    w.set_parent(bkid, w.find_by_id("title_2"));
    w.remove<Text>(w.find_by_id("title_3"));
    std::vector<PrefabExpanded> expanded;
    Json scene;
    {
        SaveSceneOptions o;
        o.prefabs = PrefabSave::Keep;
        o.prefabsExpanded = &expanded;
        scene = save_scene(w, o);
    }
    REQUIRE(expanded.size() == 3);
    CHECK(expanded[0].id == "a");
    CHECK(expanded[0].reason.find("removed") != std::string::npos);
    CHECK(expanded[1].id == "b");
    CHECK(expanded[1].reason.find("added under") != std::string::npos);
    CHECK(expanded[2].id == "c");
    CHECK(expanded[2].reason.find("Text") != std::string::npos);
    // They are inline entities: no "prefab" key, the components are there, and nothing is lost on reload.
    CHECK_FALSE(scene["entities"][0].contains("prefab"));
    CHECK(scene["entities"][0]["children"].size() == 1);
    World again;
    REQUIRE(load_scene(again, scene, "x").ok());
    CHECK(again.children(again.find_by_id("b")).size() == 2);
}

TEST_CASE("prefab instances: a part whose id differs from the prefab's stays an instance unless a string elsewhere "
          "names it") {
    TempProject p;
    write_panel();
    const char* withTwo = R"({"format":"factoria.scene/1","entities":[
        {"id":"a","prefab":"prefabs/panel.prefab.json"},{"id":"b","prefab":"prefabs/panel.prefab.json"}%s]})";
    char buf[1024];
    {
        std::snprintf(buf, sizeof buf, withTwo, "");
        World w;
        load(w, buf);
        REQUIRE(w.find_by_id("title_2").is_null() == false);  // the second instance's part got the suffixed id
        std::vector<PrefabExpanded> expanded;
        Json scene = Json::parse(saved_text(w, &expanded));
        CHECK(expanded.empty());
        CHECK(scene["entities"][1]["prefab"] == "prefabs/panel.prefab.json");
    }
    {
        std::snprintf(buf, sizeof buf, withTwo, R"(,{"id":"label","components":{"Text":{"text":"title_2"}}})");
        World w;
        load(w, buf);
        std::vector<PrefabExpanded> expanded;
        Json scene = Json::parse(saved_text(w, &expanded));
        REQUIRE(expanded.size() == 1);
        CHECK(expanded[0].id == "b");
        CHECK(expanded[0].reason.find("title_2") != std::string::npos);
        CHECK(expanded[0].reason.find("string") != std::string::npos);
        CHECK_FALSE(scene["entities"][1].contains("prefab"));
        World again;
        REQUIRE(load_scene(again, scene, "x").ok());
        CHECK_FALSE(again.find_by_id("title_2").is_null());  // the id the string names still exists
    }
}

TEST_CASE("prefab instances: diff_entity_with_prefab compares an entity built by hand") {
    TempProject p;
    write_panel();
    World w;
    // The prefab's content written inline (no marks): the first children are taken to be the prefab's.
    load(w, R"({"format":"factoria.scene/1","entities":[{"id":"copy","name":"Panel","tags":["ui"],
        "components":{"Sprite":{"layer":2}},
        "children":[{"id":"title","name":"Title","components":{"Text":{"text":"Hello","fontSize":30}}},
                    {"name":"Row","children":[{"id":"ok","name":"Ok","components":{"Text":{"text":"OK"}}}]}]}]})");
    PrefabDiff d = diff_entity_with_prefab(w, w.find_by_id("copy"), "prefabs/panel.prefab.json");
    INFO(d.reason);
    REQUIRE(d.expressible);
    CHECK(d.changes == 1);  // the Sprite layer
    CHECK(d.entry ==
          Json::parse(R"({"id":"copy","prefab":"prefabs/panel.prefab.json","components":{"Sprite":{"layer":2}}})"));

    PrefabDiff none = diff_entity_with_prefab(w, w.find_by_id("copy"), "prefabs/nope.prefab.json");
    CHECK_FALSE(none.expressible);
    CHECK(none.reason.find("nope") != std::string::npos);
}

TEST_CASE("prefab instances: an instance added as a child of an instance stays an instance") {
    TempProject p;
    write_panel();
    // Canonical form: the added children are instances of their own (one with a Transform and an override).
    const std::string scene = R"({
      "format": "factoria.scene/1",
      "settings": { "gravity2D": [0, -980], "gravity3D": [0, -9.81, 0] },
      "entities": [
        { "id": "host", "prefab": "prefabs/panel.prefab.json",
          "children": [
            { "id": "inner", "prefab": "prefabs/panel.prefab.json",
              "components": { "Transform": { "position": [4.0, 5.0, 0.0] } },
              "overrides": { "title": { "components": { "Text": { "text": "Inner" } } } } },
            { "id": "bare", "prefab": "prefabs/panel.prefab.json" } ] },
        { "id": "other", "prefab": "prefabs/panel.prefab.json" }
      ]})";
    World w;
    load(w, scene);
    CHECK(w.children(w.find_by_id("host")).size() == 4);  // title, Row, inner, bare
    std::vector<PrefabExpanded> expanded;
    const std::string want = dump_scene_json(Json::parse(scene)["entities"]);
    CHECK(saved_entities_text(w, &expanded) == want);
    CHECK(expanded.empty());

    // The marks of the in-memory snapshot keep it too.
    World w2;
    REQUIRE(load_scene(w2, snapshot_scene(w), "<snapshot>").ok());
    CHECK(saved_entities_text(w2, &expanded) == want);
    CHECK(expanded.empty());
    CHECK_FALSE(w2.info(w2.find_by_id("inner")).fromPrefab);

    // An edit inside the added instance and one in the host are both kept, each at its own level.
    w.get<Sprite>(w.find_by_id("inner"))->layer = 8;
    w.get<Text>(w.find_by_id("title"))->text = "Host title";
    Json host = saved_entity(w, "host", &expanded);
    CHECK(expanded.empty());
    CHECK(host["overrides"]["title"]["components"]["Text"]["text"] == "Host title");
    CHECK(host["children"][0]["components"]["Sprite"]["layer"] == 8);
    CHECK(host["children"][0]["prefab"] == "prefabs/panel.prefab.json");
}

TEST_CASE("prefab instances: PrefabDiff::list names every difference one by one, with the prefab's own value") {
    TempProject p;
    write_panel();
    World w;
    load(w, R"({"format":"factoria.scene/1","entities":[{"id":"a","prefab":"prefabs/panel.prefab.json"}]})");
    Entity a = w.find_by_id("a");
    Entity title = w.find_by_id("title");
    Entity ok = w.find_by_id("ok");
    CHECK(prefab_instance_root(w, a) == a);
    CHECK(prefab_instance_root(w, title) == a);
    CHECK(prefab_instance_root(w, ok) == a);
    CHECK(diff_entity_with_prefab(w, a, "prefabs/panel.prefab.json").list.empty());

    w.get<Sprite>(a)->layer = 9;
    w.get<Transform>(a)->position = Vec3{3, 4, 0};
    w.get<Text>(title)->text = "Edited";
    w.info(ok).name = "Done";
    w.add<Shape2D>(ok).layer = 4;
    Entity extra = w.create("extra");
    w.set_parent(extra, a);
    CHECK(prefab_instance_root(w, extra).is_null());  // added under the instance: not a part of the prefab

    PrefabDiffOptions opts;
    opts.useMarks = true;
    const PrefabDiff d = diff_entity_with_prefab(w, a, "prefabs/panel.prefab.json", opts);
    REQUIRE(d.expressible);
    CHECK(d.changes == d.list.size());
    REQUIRE(d.list.size() == 6);
    auto find = [&](Entity e, const char* component, const char* field) -> const PrefabChange* {
        for (const PrefabChange& c : d.list)
            if (c.entity == e && c.component == component && c.field == field) return &c;
        return nullptr;
    };
    const PrefabChange* layer = find(a, "Sprite", "/layer");
    REQUIRE(layer);
    CHECK(layer->value == 9);
    CHECK(layer->prefabValue == 1);
    CHECK(layer->fileValue == 9);
    CHECK(layer->nodePath.empty());
    CHECK_FALSE(layer->placement);
    const PrefabChange* pos = find(a, "Transform", "/position");
    REQUIRE(pos);
    CHECK(pos->placement);
    const PrefabChange* text = find(title, "Text", "/text");
    REQUIRE(text);
    CHECK(text->prefabValue == "Hello");
    CHECK(text->nodePath == std::vector<std::size_t>{0});
    const PrefabChange* name = find(ok, "EntityInfo", "/name");
    REQUIRE(name);
    CHECK(name->prefabValue == "Ok");
    CHECK(name->nodePath == std::vector<std::size_t>{1, 0});
    bool sawComponent = false, sawChild = false;
    for (const PrefabChange& c : d.list) {
        if (c.kind == PrefabChange::Kind::Component) {
            sawComponent = true;
            CHECK(c.component == "Shape2D");
            CHECK(c.entity == ok);
        }
        if (c.kind == PrefabChange::Kind::Child) {
            sawChild = true;
            CHECK(c.entity == extra);
        }
    }
    CHECK(sawComponent);
    CHECK(sawChild);

    // A component the instance lost cannot be said in a scene file, but it is listed (to give back or delete from the file).
    w.remove(a, *TypeRegistry::global().find("Sprite"));
    const PrefabDiff lost = diff_entity_with_prefab(w, a, "prefabs/panel.prefab.json", opts);
    CHECK_FALSE(lost.expressible);
    CHECK(lost.listable);
    CHECK(lost.reason.find("Sprite") != std::string::npos);
    const PrefabChange* removed = nullptr;
    for (const PrefabChange& c : lost.list)
        if (c.kind == PrefabChange::Kind::RemovedComponent) removed = &c;
    REQUIRE(removed != nullptr);
    CHECK(removed->entity == a);
    CHECK(removed->component == "Sprite");
    CHECK(removed->prefabValue["layer"] == 1);
    CHECK(removed->nodeInFile);
    CHECK(removed->fileError.empty());
    CHECK(lost.list.size() > 1);  // the other differences are listed too
    std::size_t lostChildren = 0;
    for (const PrefabChange& c : lost.list)
        if (c.kind == PrefabChange::Kind::Child) {
            ++lostChildren;
            CHECK(c.entity == extra);  // an added child is listed next to the removed component
        }
    CHECK(lostChildren == 1);

    // What a prefab cannot say and the list cannot hold either lists nothing: a removed child.
    w.destroy(title);
    w.flush();
    const PrefabDiff gone = diff_entity_with_prefab(w, a, "prefabs/panel.prefab.json", opts);
    CHECK_FALSE(gone.expressible);
    CHECK_FALSE(gone.listable);
    CHECK(gone.list.empty());
}

TEST_CASE("prefab instances: what the simulation wrote is saved with the scene and left out of a prefab diff") {
    TempProject p;
    REQUIRE(fs::write_text("prefabs/door.prefab.json",
                           R"({"format":"factoria.prefab/1","entity":{"id":"door","components":{"Joint3D":{}},
            "children":[{"id":"knob"}]}})")
                .ok());
    World w;
    load(w, R"({"format":"factoria.scene/1","entities":[{"id":"door","prefab":"prefabs/door.prefab.json"}]})");
    const Entity door = w.find_by_id("door");
    const Entity knob = w.find_by_id("knob");
    REQUIRE_FALSE(knob.is_null());
    const float record[] = {1.0f, 2.0f};
    w.get<Joint3D>(door)->reference.assign(record, 2);
    w.add<Joint3D>(knob).reference.assign(record, 2);  // a component the prefab does not have
    w.get<Joint3D>(knob)->referenceBody = door;

    const Json saved = save_scene(w, [] {
        SaveSceneOptions o;
        o.prefabs = PrefabSave::Keep;
        return o;
    }())["entities"][0];
    CHECK(saved["components"]["Joint3D"]["reference"] == Json::array({1.0, 2.0}));
    CHECK(saved["overrides"]["knob"]["components"]["Joint3D"]["reference"] == Json::array({1.0, 2.0}));
    CHECK(saved["overrides"]["knob"]["components"]["Joint3D"].contains("referenceBody"));

    PrefabDiffOptions o;
    o.useMarks = true;
    o.skipSimulationState = true;
    const PrefabDiff d = diff_entity_with_prefab(w, door, "prefabs/door.prefab.json", o);
    REQUIRE(d.listable);
    REQUIRE(d.list.size() == 1);  // the added component, and not the reference of the one the prefab has
    CHECK(d.list[0].component == "Joint3D");
    CHECK_FALSE(d.list[0].value.contains("reference"));
    CHECK_FALSE(d.list[0].fileValue.contains("reference"));
    CHECK_FALSE(d.list[0].fileValue.contains("referenceBody"));
}

TEST_CASE("a Joint2D inside a prefab joins the entity of its own instance") {
    TempProject tp;
    REQUIRE(fs::write_text("prefabs/rope.prefab.json", R"({"format":"factoria.prefab/1","entity":{"id":"head",
        "children":[{"id":"tail","components":{"Joint2D":{"connected":"head"}}}]}})")
                .ok());
    World w;
    load(w, R"({"format":"factoria.scene/1","entities":[{"id":"a","prefab":"prefabs/rope.prefab.json"},
        {"id":"b","prefab":"prefabs/rope.prefab.json"}]})");
    for (const char* id : {"a", "b"}) {
        const Entity root = w.find_by_id(id);
        CHECK(w.get<Joint2D>(w.children(root).at(0))->connected == root);
    }
}

TEST_CASE("the joints inside a prefab join the entities of their own instance") {
    TempProject tp;
    // "tail" is jointed to "head", a child to the root; a second instance finds both ids taken.
    REQUIRE(fs::write_text("prefabs/rope.prefab.json", R"({"format":"factoria.prefab/1","entity":{"id":"head",
        "children":[{"id":"tail","components":{"Joint3D":{"connected":"head"}}}]}})")
                .ok());
    REQUIRE(fs::write_text("prefabs/pair.prefab.json", R"({"format":"factoria.prefab/1","entity":{"id":"pair",
        "children":[{"id":"rope","prefab":"prefabs/rope.prefab.json"},
                    {"id":"hook","components":{"Joint3D":{"connected":"rope"}}}]}})")
                .ok());
    const Json scene = Json::parse(R"({"format":"factoria.scene/1","entities":[
        {"id":"a","prefab":"prefabs/rope.prefab.json"},
        {"id":"b","prefab":"prefabs/rope.prefab.json"},
        {"id":"c","prefab":"prefabs/pair.prefab.json"},
        {"id":"d","prefab":"prefabs/pair.prefab.json"},
        {"id":"e","prefab":"prefabs/rope.prefab.json",
         "overrides":{"tail":{"components":{"Joint3D":{"connected":"a"}}}}}]})");
    World w;
    const LoadReport report = load_scene(w, scene, "scenes/p.scene.json");
    REQUIRE(report.ok());
    // The entity the joint of the descendant at `path` (child indices) of the root `id` is connected to.
    const auto connected = [&](const char* id, std::initializer_list<int> path) {
        Entity e = w.find_by_id(id);
        for (const int i : path) e = w.children(e).at(std::size_t(i));
        const Json joint = component_to_json(w, e, *TypeRegistry::global().find("Joint3D"), false, false);
        return joint.value("connected", std::string());
    };
    CHECK(connected("a", {0}) == "a");
    CHECK(connected("b", {0}) == "b");
    CHECK(connected("e", {0}) == "a");  // an override names an entity of the scene
    // A nested prefab: the outer file names its root, the inner one its own.
    for (const char* id : {"c", "d"}) {
        const Entity rope = w.children(w.find_by_id(id)).at(0);
        CHECK(connected(id, {0, 0}) == w.id_of(rope));
        CHECK(connected(id, {1}) == w.id_of(rope));
    }
    CHECK(connected("c", {1}) != connected("d", {1}));
    // Saved and loaded again, the instances write no overrides for what the prefab file already says.
    const std::string saved = saved_text(w);
    CHECK(saved.find("\"connected\": \"b\"") == std::string::npos);
    World again;
    REQUIRE(load_scene(again, Json::parse(saved), "scenes/p.scene.json").ok());
    CHECK(saved_text(again) == saved);
}

TEST_CASE("prefab: JSON from another machine opens and names nothing outside the project") {
    TempProject project;
    write_panel();
    // A prefab file that exists, but beside the project and not in it.
    const std::string outside = fs::path_to_utf8(project.dir) + "_outside.prefab.json";
    REQUIRE(fs::write_text(outside, R"({"format":"factoria.prefab/1","entity":{"id":"secret"}})").ok());
    // The same JSON from a file of the project opens it; from another machine it does not.
    {
        World world;
        LoadReport report;
        entity_from_json(world, Json{{"prefab", outside}}, kNullEntity, report);
        CHECK_FALSE(world.find_by_id("secret").is_null());
    }
    for (const Json& json :
         {Json{{"prefab", outside}}, Json{{"id", "a"}, {"children", Json::array({Json{{"prefab", outside}}})}},
          Json{{"prefab", "prefabs/panel.prefab.json"}, {"children", Json::array({Json{{"prefab", outside}}})}}}) {
        World world;
        LoadReport report;
        entity_from_network(world, json, report);
        CHECK_MESSAGE(report.error_count() == 1, report.summary());
        CHECK(report.summary().find("from another machine") != std::string::npos);
        CHECK(world.find_by_id("secret").is_null());
    }
    {
        World world;
        LoadReport report;
        instantiate_prefab_from_network(world, outside, report, Json::object());
        CHECK(report.error_count() == 1);
        CHECK(world.find_by_id("secret").is_null());
    }
    {
        World world;
        LoadReport report;
        const Entity e = entity_from_network(
            world,
            Json{{"$prefab", "../x.prefab.json"},
                 {"components",
                  {{"Sprite", {{"texture", "../../secret.png"}, {"normalMap", "assets/ok.png"}}},
                   {"Script", {{"path", "/tmp/evil.js"}}},
                   {"AudioSource", {{"clip", "C:/a.wav"}}},
                   {"MeshRenderer", {{"mesh", "//host/share/a.glb"}, {"materials", {{"Hair", "../m.json"}}}}},
                   {"Text", {{"text", "see http://example.org"}}}}}},
            report);
        // Two of the five are the MeshRenderer's paths; a playable has no 3D meshes and says that instead, once.
        CHECK_MESSAGE(report.error_count() == (World::type_of_or_null<MeshRenderer>() ? 5 : 4), report.summary());
        CHECK(world.get<Sprite>(e)->texture.empty());
        CHECK(world.get<Sprite>(e)->normalMap == "assets/ok.png");
        CHECK(world.get<Script>(e)->path.empty());
        CHECK(world.get<AudioSource>(e)->clip.empty());
        CHECK(world.get<Text>(e)->text == "see http://example.org");
        CHECK(world.get<EntityInfo>(e)->prefab.empty());
    }
    std::error_code ec;
    std::filesystem::remove(fs::path_from_utf8(outside), ec);
}
