// A scene patch applied to a running world: what it names changes, what the game changed and it does not name stays.
#include <doctest.h>

#include "fa/live/scene_patch.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"

using namespace fa;
using namespace fa::live;

namespace {

const char* kScene = R"JSON({ "format": "factoria.scene/1", "entities": [
  { "id": "hero", "name": "Hero", "components": { "Sprite": { "size": [8, 8] } } },
  { "id": "wall", "components": { "Sprite": {}, "Tint": {} } },
  { "id": "old", "children": [ { "id": "kid" } ] }
] })JSON";

void load(World& world) { REQUIRE(load_scene(world, Json::parse(kScene), "<test>").ok()); }

}  // namespace

TEST_CASE("live patch: fields, components, spawns, moves and removals, and the rest keeps its value") {
    World world;
    load(world);
    const Entity hero = world.find_by_id("hero");
    world.get<Transform>(hero)->position = {123, 45, 0};     // the game moved it
    const Entity bullet = world.create("Bullet", "bullet");  // and spawned something

    const PatchOutcome o = apply_scene_patch(world, Json::parse(R"JSON({
      "spawn": [
        { "parent": null, "entity": { "id": "door", "components": { "Sprite": {} } } },
        { "parent": "door", "entity": { "id": "knob", "components": { "Sprite": {} } } } ],
      "change": [
        { "id": "hero", "name": "Heroine", "tags": ["player"], "set": { "Sprite": { "size": [16, 16] } } },
        { "id": "wall", "active": false, "remove": ["Tint"], "set": { "Collider2D": {} } },
        { "id": "kid", "parent": "door", "index": 0 } ],
      "destroy": ["old"],
      "settings": { "gravity2D": [0, -100] }
    })JSON"));
    CHECK_MESSAGE(o.notes.empty(), (o.notes.empty() ? "" : o.notes[0]));
    CHECK(o.spawned == 2);
    CHECK(o.changed == 3);
    CHECK(o.destroyed == 1);

    CHECK(world.find_by_id("hero") == hero);
    CHECK(world.get<Transform>(hero)->position.x == doctest::Approx(123));
    CHECK(world.info(hero).name == "Heroine");
    CHECK(world.info(hero).tags == std::vector<std::string>{"player"});
    CHECK(world.get<Sprite>(hero)->size.x == doctest::Approx(16));
    const Entity wall = world.find_by_id("wall");
    CHECK_FALSE(world.info(wall).active);
    CHECK(world.get<Tint>(wall) == nullptr);
    CHECK(world.get<Collider2D>(wall) != nullptr);
    const Entity door = world.find_by_id("door");
    REQUIRE(door != kNullEntity);
    CHECK(world.parent(world.find_by_id("knob")) == door);
    CHECK(world.parent(world.find_by_id("kid")) == door);
    CHECK(world.children(door).front() == world.find_by_id("kid"));
    CHECK(world.find_by_id("old") == kNullEntity);
    CHECK(world.alive(bullet));
    CHECK(world.settings().gravity2D.y == doctest::Approx(-100));
}

TEST_CASE("live patch: what the game destroyed or took is a note, and the rest applies") {
    World world;
    load(world);
    world.destroy(world.find_by_id("wall"));
    world.flush();
    world.create("Mine", "door");

    const PatchOutcome o = apply_scene_patch(world, Json::parse(R"JSON({
      "spawn": [ { "parent": "wall", "entity": { "id": "lamp" } }, { "entity": { "id": "door" } } ],
      "change": [ { "id": "wall", "name": "W" },
                  { "id": "hero", "set": { "Sprite": { "size": [2, 2] }, "Nothing": { "a": 1 } } } ],
      "destroy": ["gone", "old"]
    })JSON"));
    CHECK(o.spawned == 0);
    CHECK(o.changed == 1);
    CHECK(o.destroyed == 1);
    CHECK(o.notes.size() == 4);
    CHECK(world.get<Sprite>(world.find_by_id("hero"))->size.x == doctest::Approx(2));

    // Junk of the wrong types does nothing.
    const PatchOutcome junk = apply_scene_patch(
        world,
        Json::parse(R"({"spawn": [1, {"entity": 2}], "change": [3, {"id": 4}], "destroy": [5], "settings": 6})"));
    CHECK(junk.spawned == 0);
    CHECK(junk.changed == 0);
    CHECK(junk.destroyed == 0);
}
