// M80.4: the fields of the retro 3D look (MeshRenderer.vertexSnap/affine/filter/colorDepth/colorDither, SceneSettings.fogMode/fogStart/
// fogEnd/retro3d*). They are reflected with a doc string, validated, saved and loaded, and their defaults keep the look of every scene
// made before: an old scene loads and saves without any of the keys, and a MeshRenderer that overrides nothing resolves to the
// scene's defaults.
#include <doctest.h>

#include <string>
#include <vector>

#include "fa/core/reflect.h"
#include "fa/scene/retro3d.h"
#include "fa/scene/serialize.h"

using namespace fa;

namespace {
const FieldInfo* field_of(const char* type, const std::string& name) {
    const TypeInfo* t = TypeRegistry::global().find(type);
    if (!t) return nullptr;
    for (const FieldInfo& f : t->fields)
        if (f.name == name) return &f;
    return nullptr;
}
const std::vector<std::string> kMeshFields = {"vertexSnap", "affine", "filter", "colorDepth", "colorDither"};
const std::vector<std::string> kSettingsFields = {"fogMode",           "fogStart",          "fogEnd",
                                                  "retro3dVertexSnap", "retro3dAffine",     "retro3dFilter",
                                                  "retro3dColorDepth", "retro3dColorDither"};
}  // namespace

TEST_CASE("retro3d fields: every field is reflected, serialised and documented") {
    for (const auto& [type, names] :
         {std::pair<const char*, const std::vector<std::string>*>{"MeshRenderer", &kMeshFields},
          {"SceneSettings", &kSettingsFields}}) {
        for (const std::string& n : *names) {
            CAPTURE(type);
            CAPTURE(n);
            const FieldInfo* f = field_of(type, n);
            REQUIRE(f != nullptr);
            CHECK(f->doc.size() > 60);
            CHECK(f->serialized);
        }
    }
    const FieldInfo* filter = field_of("MeshRenderer", "filter");
    REQUIRE(filter != nullptr);
    CHECK(filter->enumNames == std::vector<std::string>{"inherit", "linear", "nearest"});
    const FieldInfo* fog = field_of("SceneSettings", "fogMode");
    REQUIRE(fog != nullptr);
    CHECK(fog->enumNames == std::vector<std::string>{"exp2", "linear"});
}

TEST_CASE("retro3d fields: the defaults change nothing") {
    const MeshRenderer m;
    CHECK(m.vertexSnap == -1);
    CHECK(m.colorDepth == -1);
    CHECK(m.affine == Retro3dToggle::Inherit);
    CHECK(m.filter == MeshFilter::Inherit);
    CHECK(m.colorDither == Retro3dToggle::Inherit);
    CHECK(retro3d_override_key(m) == 0);
    const SceneSettings s;
    CHECK(s.fogMode == FogMode::Exp2);
    CHECK(s.retro3dVertexSnap == 0);
    CHECK_FALSE(s.retro3dAffine);
    CHECK(s.retro3dFilter == SceneFilter::Linear);
    CHECK(s.retro3dColorDepth == 0);
    CHECK_FALSE(s.retro3dColorDither);
    const Retro3dLook look = resolve_retro3d(m, s);
    CHECK(look.snap == 0);
    CHECK_FALSE(look.affine);
    CHECK_FALSE(look.nearest);
    CHECK(look.depth == 0);
    CHECK_FALSE(look.dither);
}

TEST_CASE("retro3d fields: a MeshRenderer value beats the scene's default, inherit keeps it") {
    SceneSettings s;
    s.retro3dVertexSnap = 240;
    s.retro3dAffine = true;
    s.retro3dColorDepth = 5;
    s.retro3dColorDither = true;
    MeshRenderer m;
    Retro3dLook look = resolve_retro3d(m, s);
    CHECK(look.snap == 240);
    CHECK(look.affine);
    CHECK(look.depth == 5);
    CHECK(look.dither);
    m.vertexSnap = 120;
    m.affine = Retro3dToggle::Off;
    m.colorDepth = 0;
    m.colorDither = Retro3dToggle::Off;
    look = resolve_retro3d(m, s);
    CHECK(look.snap == 120);
    CHECK_FALSE(look.affine);
    CHECK(look.depth == 0);
    CHECK_FALSE(look.dither);
}

TEST_CASE("retro3d fields: an old scene loads unchanged and saves without any of the new keys") {
    World w;
    const Json scene = Json::parse(R"({"format":"factoria.scene/1","settings":{"fogDensity":0.5},
      "entities":[{"id":"box","components":{"MeshRenderer":{"mesh":"cube","metallic":0.5}}}]})");
    const LoadReport report = load_scene(w, scene, "old.scene.json");
    INFO(report.summary());
    REQUIRE(report.ok());
    const Json saved = save_scene(w);
    for (const std::string& n : kSettingsFields) CHECK_FALSE(saved["settings"].contains(n));
    for (const Json& e : saved["entities"])
        if (e["components"].contains("MeshRenderer"))
            for (const std::string& n : kMeshFields) CHECK_FALSE(e["components"]["MeshRenderer"].contains(n));
}

TEST_CASE("retro3d fields: a scene with every field saves, loads again and keeps the values") {
    World w;
    const Json scene =
        Json::parse(R"({"format":"factoria.scene/1","settings":{"fogMode":"linear","fogStart":5,"fogEnd":40,
      "retro3dVertexSnap":240,"retro3dAffine":true,"retro3dFilter":"nearest","retro3dColorDepth":5,"retro3dColorDither":true},
      "entities":[{"id":"box","components":{"MeshRenderer":{"mesh":"cube","vertexSnap":120,"affine":"off","filter":"linear",
      "colorDepth":3,"colorDither":"on"}}}]})");
    const LoadReport report = load_scene(w, scene, "retro.scene.json");
    INFO(report.summary());
    REQUIRE(report.ok());
    CHECK(w.settings().fogMode == FogMode::Linear);
    CHECK(w.settings().fogEnd == 40.0f);
    CHECK(w.settings().retro3dFilter == SceneFilter::Nearest);
    const MeshRenderer* m = w.get<MeshRenderer>(w.find("box"));
    REQUIRE(m != nullptr);
    CHECK(m->vertexSnap == 120);
    CHECK(m->affine == Retro3dToggle::Off);
    CHECK(m->filter == MeshFilter::Linear);
    CHECK(m->colorDither == Retro3dToggle::On);

    World again;
    const LoadReport report2 = load_scene(again, save_scene(w), "again.scene.json");
    REQUIRE(report2.ok());
    CHECK(save_scene(again) == save_scene(w));
    CHECK(again.settings().retro3dColorDepth == 5);
    CHECK(again.get<MeshRenderer>(again.find("box"))->colorDepth == 3);
}

TEST_CASE("retro3d fields: a value out of range or a wrong name is a teaching error and changes nothing") {
    const FieldInfo* snap = field_of("MeshRenderer", "vertexSnap");
    REQUIRE(snap != nullptr);
    MeshRenderer m;
    const Result<void> bad = field_from_json(*snap, &m, Json(9000));
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("vertexSnap") != std::string::npos);
    CHECK(m.vertexSnap == -1);
    const FieldInfo* depth = field_of("SceneSettings", "retro3dColorDepth");
    REQUIRE(depth != nullptr);
    SceneSettings s;
    CHECK_FALSE(field_from_json(*depth, &s, Json(9)).ok());
    CHECK(s.retro3dColorDepth == 0);
    CHECK(field_from_json(*depth, &s, Json(8)).ok());
    const FieldInfo* mode = field_of("SceneSettings", "fogMode");
    REQUIRE(mode != nullptr);
    const Result<void> typo = field_from_json(*mode, &s, Json("lineal"));
    REQUIRE_FALSE(typo.ok());
    CHECK((typo.error().message + " " + typo.error().hint).find("linear") != std::string::npos);
}
