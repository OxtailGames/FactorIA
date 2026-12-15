// M109 P11a: the Billboard component (a Sprite drawn as a lit, shadow-casting quad in a 3D scene): defaults, reflection and what the scene
// load warns about.
#include <doctest.h>

#include <string>

#include "fa/core/reflect.h"
#include "fa/scene/serialize.h"

using namespace fa;

TEST_CASE("billboard component: defaults and every field has a doc string") {
    ensure_builtin_components();
    const TypeInfo* t = TypeRegistry::global().find("Billboard");
    REQUIRE(t != nullptr);
    CHECK(!t->doc.empty());
    CHECK(t->fields.size() == 6);
    for (const FieldInfo& f : t->fields) CHECK_MESSAGE(!f.doc.empty(), f.name);
    const Billboard b;
    CHECK(b.mode == BillboardMode::Cylindrical);
    CHECK(b.alphaCutoff == doctest::Approx(0.5f));
    CHECK(b.castShadows);
    CHECK(b.receiveShadows);
    CHECK(!b.unlit);
    CHECK(b.pixelsPerUnit == doctest::Approx(100.0f));
}

TEST_CASE("billboard component: a scene saves and loads it, and warns about a Billboard that draws nothing") {
    World w;
    const Json scene = Json::parse(R"({"format":"factoria.scene/1","entities":[
      {"id":"hero","components":{"Sprite":{"texture":"hero.png"},"Billboard":{"mode":"spherical","alphaCutoff":0.25}}},
      {"id":"lonely","components":{"Billboard":{}}},
      {"id":"hud","components":{"Sprite":{"space":"screen"},"Billboard":{}}},
      {"id":"lit2d","components":{"Sprite":{"lit":true},"Billboard":{}}}]})");
    const LoadReport report = load_scene(w, scene, "billboards.scene.json");
    REQUIRE(report.ok());
    auto count = [&](const char* pointerPart, const char* who) {
        int n = 0;
        for (const LoadMessage& m : report.messages)
            if (m.severity == LoadMessage::Severity::Warning && m.pointer.find(pointerPart) != std::string::npos &&
                m.message.find(who) != std::string::npos)
                ++n;
        return n;
    };
    CHECK(count("Billboard", "'lonely'") == 1);
    CHECK(count("Sprite/space", "'hud'") == 1);
    CHECK(count("Sprite/lit", "'lit2d'") == 1);
    int hero = 0;
    for (const LoadMessage& m : report.messages)
        if (m.message.find("'hero'") != std::string::npos && m.message.find("Billboard") != std::string::npos) ++hero;
    CHECK(hero == 0);  // a Sprite with a Billboard is fine

    const Json saved = save_scene(w);
    World again;
    REQUIRE(load_scene(again, saved, "again.scene.json").ok());
    int found = 0;
    again.each<Billboard>([&](Entity, Billboard& b) {
        if (b.mode == BillboardMode::Spherical) {
            CHECK(b.alphaCutoff == doctest::Approx(0.25f));
            ++found;
        }
    });
    CHECK(found == 1);
}
