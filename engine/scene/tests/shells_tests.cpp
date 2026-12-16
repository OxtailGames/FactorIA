// M111.5: the Shells component (fa/scene/shells.h): the layers by distance, the problems, the reflected fields and the round trip
// through a scene file. The drawing is tested in engine/render/tests/shells_render_tests.cpp.
#include <doctest.h>

#include <cmath>
#include <limits>
#include <string>

#include "fa/core/reflect.h"
#include "fa/scene/serialize.h"
#include "fa/scene/shells.h"

using namespace fa;

namespace {
bool mentions(const std::vector<WorldProblem>& v, const char* pointer, bool error) {
    for (const WorldProblem& p : v)
        if (p.pointer == pointer && p.error == error && !p.message.empty() && !p.hint.empty()) return true;
    return false;
}
}  // namespace

TEST_CASE("shells: every layer up to lodDistance, then fewer to fadeEnd, then none") {
    Shells s;
    s.layers = 16;
    s.lodDistance = 10;
    s.fadeEnd = 30;
    CHECK(shells_layers_at(s, 0) == 16);
    CHECK(shells_layers_at(s, 10) == 16);
    CHECK(shells_layers_at(s, 20) == 8);     // half way: half the layers
    CHECK(shells_layers_at(s, 29.9f) == 2);  // never below 2 while any is drawn
    CHECK(shells_layers_at(s, 30) == 0);
    CHECK(shells_layers_at(s, 1000) == 0);
    int last = 1000;
    for (float d = 0; d < 40; d += 0.5f) {  // never more layers further away
        const int n = shells_layers_at(s, d);
        CHECK(n <= last);
        last = n;
    }
}

TEST_CASE("shells: the quality scales the layers and a bad distance or quality is handled") {
    Shells s;
    s.layers = 20;
    CHECK(shells_layers_at(s, 1, 0.5f) == 10);
    CHECK(shells_layers_at(s, 1, 0.0f) == 0);
    CHECK(shells_layers_at(s, 1, 0.01f) == 2);
    CHECK(shells_layers_at(s, 1, 7.0f) == 20);  // clamped to 1
    CHECK(shells_layers_at(s, 1, std::numeric_limits<float>::quiet_NaN()) == 20);
    CHECK(shells_layers_at(s, -5) == 20);
    CHECK(shells_layers_at(s, std::numeric_limits<float>::quiet_NaN()) == 0);
    s.layers = 1000;  // a hand-edited value never draws more than the cap
    CHECK(shells_layers_at(s, 0) == kShellsMaxLayers);
    s.layers = -3;
    CHECK(shells_layers_at(s, 0) == kShellsMinLayers);
}

TEST_CASE("shells: the problems name the field and teach the fix") {
    Shells ok;
    CHECK(shells_problems(ok).empty());
    Shells bad;
    bad.lodDistance = 30;
    bad.fadeEnd = 30;
    const auto p = shells_problems(bad);
    CHECK(mentions(p, "/fadeEnd", true));
    Shells heavy;
    heavy.layers = 48;
    heavy.castShadows = true;
    CHECK(mentions(shells_problems(heavy), "/castShadows", false));
    heavy.layers = 16;
    CHECK(shells_problems(heavy).empty());
}

TEST_CASE("shells: every field is reflected with a doc string and the defaults are the documented ones") {
    ensure_builtin_components();
    const TypeInfo* t = TypeRegistry::global().find("Shells");
    if (!t) return;  // a tree built without Mesh3D leaves the component out (fa_test_scene_playable checks that half)
    CHECK(t->doc.size() > 100);
    for (const char* n : {"layers", "height", "density", "thickness", "rootColor", "tipColor", "noise", "gravity",
                          "curl", "lodDistance", "fadeEnd", "castShadows", "windStrength", "sceneWind"}) {
        const FieldInfo* f = nullptr;
        for (const FieldInfo& fi : t->fields)
            if (fi.name == n) f = &fi;
        CAPTURE(n);
        REQUIRE(f != nullptr);
        CHECK(f->doc.size() > 30);
        CHECK(f->serialized);
    }
    const Shells d;
    CHECK(d.layers == 16);
    CHECK(d.castShadows == false);
    CHECK(d.windStrength == 0.0f);
    CHECK(d.sceneWind == 1.0f);
}

TEST_CASE("shells: a scene with a Shells loads, saves and loads again with the same values") {
    ensure_builtin_components();
    if (!TypeRegistry::global().find("Shells")) return;
    World w;
    const Json scene = Json::parse(R"({"format":"factoria.scene/1","entities":[
      {"id":"rug","components":{"MeshRenderer":{"mesh":"plane"},
        "Shells":{"layers":24,"height":0.08,"density":200,"thickness":0.4,"rootColor":[0.1,0.2,0.05,1],
          "tipColor":[0.5,0.7,0.2,1],"noise":7,"gravity":[0,-0.05,0],"curl":0.3,"lodDistance":8,"fadeEnd":20,
          "castShadows":true,"windStrength":0.1,"sceneWind":0.5}}}]})");
    const LoadReport report = load_scene(w, scene, "rug.scene.json");
    INFO(report.summary());
    REQUIRE(report.ok());
    CHECK(report.messages.empty());
    const Shells* s = w.get<Shells>(w.find("rug"));
    REQUIRE(s != nullptr);
    CHECK(s->layers == 24);
    CHECK(s->height == doctest::Approx(0.08f));
    CHECK(s->noise == 7);
    CHECK(s->castShadows);
    CHECK(s->gravity.y == doctest::Approx(-0.05f));
    CHECK(s->sceneWind == doctest::Approx(0.5f));
    const Json saved = save_scene(w);
    World again;
    REQUIRE(load_scene(again, saved, "again.scene.json").ok());
    CHECK(save_scene(again) == saved);
}

TEST_CASE("shells: a fadeEnd under lodDistance is an error of the scene load with a pointer") {
    ensure_builtin_components();
    if (!TypeRegistry::global().find("Shells")) return;
    World w;
    const Json scene = Json::parse(R"({"format":"factoria.scene/1","entities":[
      {"id":"rug","components":{"MeshRenderer":{"mesh":"plane"},"Shells":{"lodDistance":20,"fadeEnd":10}}}]})");
    const LoadReport report = load_scene(w, scene, "bad.scene.json");
    bool found = false;
    for (const LoadMessage& m : report.messages)
        if (m.pointer.find("/fadeEnd") != std::string::npos && m.message.find("lodDistance") != std::string::npos)
            found = true;
    CHECK(found);
}
