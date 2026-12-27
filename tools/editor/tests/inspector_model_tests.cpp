// The rows of the Inspector (inspector_model.h): what they hold, what is read again and when, several entities at once
// and what the prefab marks. No window, no engine.
#include <string>
#include <vector>

#include "doctest.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"
#include "inspector_model.h"

using namespace fa;
using namespace fa::editor;

namespace {

const TypeInfo& component(const char* name) {
    const TypeInfo* t = TypeRegistry::global().find(name);
    REQUIRE(t != nullptr);
    return *t;
}

void add(World& w, Entity e, const char* name, const Json& fields = Json::object()) {
    w.add(e, component(name));
    REQUIRE(patch_component(w, e, component(name), fields).ok());
}

InspectorBlock* block_of(InspectorModel& m, std::string_view name) {
    for (InspectorBlock& b : m.blocks())
        if (b.type->name == name) return &b;
    return nullptr;
}

const InspectorRow& row_of(const World& w, InspectorModel& m, std::string_view name, std::string_view field) {
    InspectorBlock* b = block_of(m, name);
    REQUIRE(b != nullptr);
    for (InspectorRow& r : b->rows)
        if (r.field->name == field) return m.read(w, *b, r);
    FAIL("no row " << std::string(field));
    return b->rows.front();
}

}  // namespace

TEST_CASE("inspector rows: one block per component, the header apart, nothing read until it is asked for") {
    World w;
    const Entity e = w.create("Hero", "hero");
    add(w, e, "Shape2D", Json::object({{"thickness", 2.5}}));
    add(w, e, "SpriteAnimator");
    const std::vector<std::string> ids{"hero"};
    InspectorModel m;
    CHECK(m.sync(w, ids, w.scene_generation()));
    CHECK(block_of(m, "EntityInfo") == nullptr);
    REQUIRE(block_of(m, "Transform") != nullptr);
    CHECK_FALSE(block_of(m, "Transform")->removable);
    CHECK(block_of(m, "Shape2D")->removable);
    CHECK(m.reads() == 0);
    CHECK(m.header(w).name == "Hero");
    CHECK(m.header(w).id == "hero");

    const InspectorRow& thickness = row_of(w, m, "Shape2D", "thickness");
    CHECK(thickness.path == "Shape2D.thickness");
    CHECK(thickness.value == 2.5);
    CHECK(thickness.readOnly.empty());
    CHECK_FALSE(thickness.tip.empty());
    CHECK(thickness.fallback.is_number());
    CHECK(m.reads() == 1);
    (void)row_of(w, m, "Shape2D", "thickness");
    CHECK(m.reads() == 1);  // nothing changed: the value it has
}

TEST_CASE("inspector rows: a still world costs nothing, an edit reads again without making the blocks again") {
    World w;
    const Entity e = w.create("Hero", "hero");
    const Entity other = w.create("Other", "other");
    add(w, e, "Shape2D");
    add(w, other, "Shape2D");
    const std::vector<std::string> ids{"hero"};
    InspectorModel m;
    m.sync(w, ids, w.scene_generation());
    (void)row_of(w, m, "Shape2D", "thickness");
    const std::uint64_t epoch = m.epoch(), rebuilds = m.rebuilds(), reads = m.reads();

    CHECK_FALSE(m.sync(w, ids, w.scene_generation()));
    CHECK(m.epoch() == epoch);
    // Somebody else was edited.
    REQUIRE(patch_component(w, other, component("Shape2D"), Json::object({{"thickness", 7}})).ok());
    CHECK_FALSE(m.sync(w, ids, w.scene_generation()));
    CHECK(m.epoch() == epoch);
    (void)row_of(w, m, "Shape2D", "thickness");
    CHECK(m.reads() == reads);

    REQUIRE(patch_component(w, e, component("Shape2D"), Json::object({{"thickness", 3}})).ok());
    CHECK_FALSE(m.sync(w, ids, w.scene_generation()));
    CHECK(m.rebuilds() == rebuilds);
    CHECK(row_of(w, m, "Shape2D", "thickness").value == 3.0);
    CHECK(m.reads() == reads + 1);

    add(w, e, "SpriteAnimator");
    CHECK(m.sync(w, ids, w.scene_generation()));
    CHECK(block_of(m, "SpriteAnimator") != nullptr);
    w.remove(e, component("SpriteAnimator"));
    CHECK(m.sync(w, ids, w.scene_generation()));
    CHECK(block_of(m, "SpriteAnimator") == nullptr);

    w.destroy(e);
    CHECK(m.sync(w, ids, w.scene_generation()));
    CHECK(m.ids().empty());
    CHECK(m.blocks().empty());
}

TEST_CASE("inspector rows: while the game runs the values are read again ten times a second at most") {
    World w;
    const Entity e = w.create("Hero", "hero");
    const std::vector<std::string> ids{"hero"};
    InspectorModel m;
    m.sync(w, ids, w.scene_generation());
    m.tick(1.0, true);
    (void)row_of(w, m, "Transform", "position");
    // As physics writes it: no edit revision moves.
    static_cast<Transform*>(w.add(e, component("Transform")))->position.x = 5.0f;
    CHECK_FALSE(m.sync(w, ids, w.scene_generation()));
    const std::uint64_t reads = m.reads();
    m.tick(1.05, true);
    CHECK(row_of(w, m, "Transform", "position").value[0] == 0.0);
    CHECK(m.reads() == reads);
    m.tick(1.11, true);
    CHECK(row_of(w, m, "Transform", "position").value[0] == 5.0);
    m.tick(9.0, false);  // not running: nothing to do
    CHECK(m.reads() == reads + 1);
}

TEST_CASE("inspector rows: several entities show what they share and where they differ") {
    World w;
    const Entity a = w.create("A", "a");
    const Entity b = w.create("B", "b");
    add(w, a, "Shape2D", Json::object({{"thickness", 1}}));
    add(w, b, "Shape2D", Json::object({{"thickness", 2}}));
    add(w, a, "SpriteAnimator");
    REQUIRE(patch_component(w, b, component("Transform"), Json::parse(R"({"position":[0,4,0]})")).ok());
    const std::vector<std::string> ids{"a", "b"};
    InspectorModel m;
    m.sync(w, ids, w.scene_generation());
    CHECK(block_of(m, "SpriteAnimator") == nullptr);
    REQUIRE(m.partial().size() == 1);
    CHECK(m.partial()[0].first->name == "SpriteAnimator");
    CHECK(m.partial()[0].second == 1);
    CHECK(row_of(w, m, "Shape2D", "thickness").mix.mixed);
    CHECK_FALSE(row_of(w, m, "Shape2D", "filled").mix.mixed);
    const InspectorRow& position = row_of(w, m, "Transform", "position");
    CHECK(position.mix.mixed);
    REQUIRE(position.mix.parts.size() == 3);
    CHECK_FALSE(position.mix.parts[0]);
    CHECK(position.mix.parts[1]);
    CHECK_FALSE(position.mix.parts[2]);
    CHECK(m.header(w).mixedName);
    CHECK_FALSE(m.header(w).mixedActive);
}

TEST_CASE("inspector rows: a thousand selected are compared until the answer is known") {
    World w;
    std::vector<std::string> ids;
    for (int i = 0; i < 1000; ++i) {
        const std::string id = "e" + std::to_string(i);
        const Entity e = w.create("Crate", id);
        add(w, e, "Shape2D", Json::object({{"thickness", i}}));
        ids.push_back(id);
    }
    InspectorModel m;
    m.sync(w, ids, w.scene_generation());
    CHECK(m.reads() == 0);
    CHECK(row_of(w, m, "Shape2D", "thickness").mix.mixed);
    CHECK(m.reads() == 2);  // the second one already differs
    CHECK_FALSE(row_of(w, m, "Shape2D", "filled").mix.mixed);
    CHECK(m.reads() == 1002);
}

TEST_CASE("inspector rows: a long selection is compared by slices, once per change") {
    World w;
    std::vector<std::string> ids;
    const int count = int(kInspectorMixSlice) + 2000;
    for (int i = 0; i < count; ++i) {
        const std::string id = "e" + std::to_string(i);
        add(w, w.create("Crate", id), "Shape2D");
        ids.push_back(id);
    }
    InspectorModel m;
    m.sync(w, ids, w.scene_generation());
    m.begin_build();
    CHECK(row_of(w, m, "Shape2D", "filled").mix.mixed);  // not known yet: never shown as one value
    CHECK(m.pending());
    CHECK(m.reads() <= kInspectorMixSlice + 1);
    m.begin_build();
    CHECK_FALSE(row_of(w, m, "Shape2D", "filled").mix.mixed);
    CHECK_FALSE(m.pending());
    CHECK(m.reads() == std::uint64_t(count));
    // While a gesture writes, its changes do not start the comparison again: it does once, when it lets go.
    m.hold_mixes(true);
    for (int i = 0; i < 3; ++i) {
        m.stale();
        m.begin_build();
        (void)row_of(w, m, "Shape2D", "filled");
    }
    CHECK(m.reads() == std::uint64_t(count) + 3);  // the primary's value, and nobody else's
    m.hold_mixes(false);
    m.begin_build();
    (void)row_of(w, m, "Shape2D", "filled");
    CHECK(m.pending());
    CHECK_FALSE(row_of(w, m, "Shape2D", "filled").mix.mixed);  // the last answer stands until the next one
}

TEST_CASE("inspector rows: changes that come faster than a round of comparisons still let every row be known") {
    World w;
    std::vector<std::string> ids;
    // One row takes two whole builds: without rounds it would take all of them again after every change.
    const int count = int(2 * kInspectorMixSlice) + 1;
    for (int i = 0; i < count; ++i) {
        const std::string id = "e" + std::to_string(i);
        add(w, w.create("Crate", id), "Shape2D");
        ids.push_back(id);
    }
    InspectorModel m;
    m.sync(w, ids, w.scene_generation());
    const auto build = [&] {
        m.begin_build();
        (void)row_of(w, m, "Shape2D", "filled");
        (void)row_of(w, m, "Shape2D", "thickness");
    };
    for (int i = 0; i < 4; ++i) {
        m.stale();  // a tick of Play before each build
        build();
    }
    CHECK_FALSE(row_of(w, m, "Shape2D", "filled").mix.mixed);
    CHECK_FALSE(row_of(w, m, "Shape2D", "thickness").mix.mixed);
    // Paused: the round in hand and one more with the last values, then nothing asks for another build.
    int builds = 0;
    do {
        build();
        ++builds;
    } while (m.pending() && builds < 100);
    CHECK_FALSE(m.pending());
    CHECK(builds <= 8);
}

TEST_CASE("inspector rows: long values are summarised") {
    World w;
    const Entity e = w.create("Map", "map");
    const TypeInfo& tilemap = component("Tilemap");
    w.add(e, tilemap);
    Json tiles = Json::array();
    for (int i = 0; i < 10000; ++i) tiles.push_back(1);
    REQUIRE(patch_component(w, e, tilemap, Json::object({{"width", 100}, {"height", 100}, {"tiles", tiles}})).ok());
    const std::vector<std::string> ids{"map"};
    InspectorModel m;
    m.sync(w, ids, w.scene_generation());
    CHECK(row_of(w, m, "Tilemap", "tiles").value == Json::object({{"$elements", 10000}}));
}

TEST_CASE("inspector rows: the prefab's overrides mark the rows and their component") {
    World w;
    const Entity e = w.create("Hero", "hero");
    add(w, e, "Shape2D");
    add(w, e, "SpriteAnimator");
    const std::vector<std::string> ids{"hero"};
    InspectorModel m;
    m.sync(w, ids, w.scene_generation());
    const Json overrides = Json::parse(
        R"([{"kind":"field","entity":"hero","component":"Shape2D","field":"/thickness","value":2,"prefabValue":1},
            {"kind":"component","entity":"hero","component":"SpriteAnimator"}])");
    m.set_overrides(overrides);
    CHECK(row_of(w, m, "Shape2D", "thickness").overridden);
    CHECK(row_of(w, m, "Shape2D", "thickness").prefabValue == "1");
    CHECK_FALSE(row_of(w, m, "Shape2D", "filled").overridden);
    CHECK(block_of(m, "Shape2D")->overrides == 1);
    CHECK_FALSE(block_of(m, "Shape2D")->added);
    CHECK(block_of(m, "SpriteAnimator")->added);
    // They stay when the blocks are made again for the same entity.
    add(w, e, "Text");
    CHECK(m.sync(w, ids, w.scene_generation()));
    CHECK(row_of(w, m, "Shape2D", "thickness").overridden);
    m.set_overrides(nullptr);
    CHECK_FALSE(row_of(w, m, "Shape2D", "thickness").overridden);
    CHECK(block_of(m, "Shape2D")->overrides == 0);
}
