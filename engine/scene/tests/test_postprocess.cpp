// M71: SceneSettings.colorSpace / hdrOutput / paperWhiteNits and the PostProcess component: defaults, reflection and the scene file
// round trip.
#include <doctest.h>

#include <set>
#include <string>

#include "fa/core/reflect.h"
#include "fa/scene/components.h"
#include "fa/scene/postprocess.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {
template <class T>
const TypeInfo* info_of() {
    ensure_builtin_components();
    return TypeRegistry::global().of<T>();
}
}  // namespace

TEST_CASE("scene settings: the M71 fields default to today's look") {
    SceneSettings s;
    CHECK(s.colorSpace == ColorSpace::Gamma);
    CHECK(s.hdrOutput == HdrOutput::Off);
    CHECK(s.paperWhiteNits == 200.0f);
    const TypeInfo* t = info_of<SceneSettings>();
    REQUIRE(t);
    for (const char* name : {"colorSpace", "hdrOutput", "paperWhiteNits"}) {
        CAPTURE(name);
        const FieldInfo* f = t->field(name);
        REQUIRE(f);
        CHECK_FALSE(f->doc.empty());
    }
    CHECK(t->field("colorSpace")->kind == FieldKind::Enum);
    CHECK(t->field("colorSpace")->enumNames == std::vector<std::string>{"gamma", "linear"});
    CHECK(t->field("hdrOutput")->enumNames == std::vector<std::string>{"off", "auto"});
}

TEST_CASE("scene settings: a scene without the new fields loads as gamma and saves without them") {
    World w;
    const Json scene =
        Json::parse(R"({"format": "factoria.scene/1", "settings": {"gravity2D": [0, -500]}, "entities": []})");
    LoadReport report = load_scene(w, scene, "<test>");
    CHECK(report.ok());
    CHECK(w.settings().colorSpace == ColorSpace::Gamma);
    CHECK(w.settings().hdrOutput == HdrOutput::Off);
    CHECK(w.settings().paperWhiteNits == 200.0f);
    const Json saved = save_scene(w);
    CHECK_FALSE(saved["settings"].contains("colorSpace"));
    CHECK_FALSE(saved["settings"].contains("hdrOutput"));
    CHECK_FALSE(saved["settings"].contains("paperWhiteNits"));
}

TEST_CASE("scene settings: the M71 fields round trip through the scene file") {
    World w;
    w.settings().colorSpace = ColorSpace::Linear;
    w.settings().hdrOutput = HdrOutput::Auto;
    w.settings().paperWhiteNits = 350.0f;
    const Json saved = save_scene(w);
    CHECK(saved["settings"]["colorSpace"] == "linear");
    CHECK(saved["settings"]["hdrOutput"] == "auto");
    CHECK(saved["settings"]["paperWhiteNits"] == 350.0);
    World w2;
    LoadReport report = load_scene(w2, saved, "<test>");
    CHECK(report.ok());
    CHECK(w2.settings().colorSpace == ColorSpace::Linear);
    CHECK(w2.settings().hdrOutput == HdrOutput::Auto);
    CHECK(w2.settings().paperWhiteNits == 350.0f);
    CHECK(save_scene(w2) == saved);
}

TEST_CASE("scene settings: a bad colorSpace teaches the allowed names") {
    World w;
    const Json scene =
        Json::parse(R"({"format": "factoria.scene/1", "settings": {"colorSpace": "lineal"}, "entities": []})");
    LoadReport report = load_scene(w, scene, "<test>");
    CHECK_FALSE(report.ok());
    CHECK(report.summary().find("linear") != std::string::npos);
    CHECK(w.settings().colorSpace == ColorSpace::Gamma);
}

TEST_CASE("PostProcess: everything is off by default, but the view under a Water") {
    PostProcess p;
    CHECK(p.enabled);
    CHECK(p.shape == PostShape::Global);
    CHECK(p.weight == 1.0f);
    CHECK(p.priority == 0);
    const TypeInfo* t = info_of<PostProcess>();
    REQUIRE(t);
    for (const std::string_view effect : kPostEffectOrder) {
        const FieldInfo* f = t->field(std::string(effect) + "Enabled");
        CAPTURE(effect);
        REQUIRE(f);
        CHECK(f->kind == FieldKind::Bool);
        // The view under a Water is the one effect that is on: the engine draws it for a camera with or without a PostProcess, and the
        // switch turns it off for one camera.
        CHECK(*static_cast<const bool*>(f->ptr(&p)) == (effect == "underwater"));
    }
}

TEST_CASE("PostProcess: the gain and the gamma are multipliers, read as they are written") {
    const TypeInfo* t = info_of<PostProcess>();
    REQUIRE(t);
    PostProcess p;
    for (const char* name : {"colorGradingGain", "colorGradingGamma"}) {
        CAPTURE(std::string(name));
        const FieldInfo* f = t->field(name);
        REQUIRE(f);
        REQUIRE(field_from_json(*f, &p, Json::parse("[1.05, 1, 0.94]")).ok());
        const Color& c = *static_cast<const Color*>(f->ptr(&p));
        CHECK(c.r == doctest::Approx(1.05));
        CHECK(c.g == doctest::Approx(1.0));
        CHECK(c.b == doctest::Approx(0.94));
        CHECK(c.a == doctest::Approx(1.0));
        REQUIRE(field_from_json(*f, &p, field_to_json(*f, &p)).ok());  // what a scene file holds reads back the same
        CHECK(c.r == doctest::Approx(1.05));
        CHECK_FALSE(field_from_json(*f, &p, Json::parse("[1.05, 1]")).ok());
        CHECK_FALSE(field_from_json(*f, &p, Json::parse("[1.05, 1, \"x\"]")).ok());
    }
    // A colour keeps the 0..255 reading.
    const TypeInfo* light = info_of<Light>();
    REQUIRE(light);
    Light l;
    const FieldInfo* color = light->field("color");
    REQUIRE(color);
    REQUIRE(field_from_json(*color, &l, Json::parse("[255, 128, 0]")).ok());
    CHECK(static_cast<const Color*>(color->ptr(&l))->r == doctest::Approx(1.0));
}

TEST_CASE("PostProcess: every field is documented and belongs to the metadata or to one effect") {
    const TypeInfo* t = info_of<PostProcess>();
    REQUIRE(t);
    CHECK(t->category == "Camera");
    CHECK_FALSE(t->doc.empty());
    const std::set<std::string> meta = {"enabled",  "shape",  "size",        "blendDistance",
                                        "priority", "weight", "customPasses"};
    for (const FieldInfo& f : t->fields) {
        CAPTURE(f.name);
        CHECK_FALSE(f.doc.empty());
        if (meta.count(f.name)) {
            CHECK(post_field_effect(f.name) == -1);
        } else {
            CHECK(post_field_effect(f.name) >= 0);
        }
    }
}

TEST_CASE("PostProcess: the effect order is complete, unique and none is the prefix of another") {
    CHECK(kPostEffectOrder.size() == std::size_t(kPostEffectCount));
    std::set<std::string_view> seen;
    for (int i = 0; i < kPostEffectCount; ++i) {
        const std::string_view a = kPostEffectOrder[std::size_t(i)];
        CHECK(seen.insert(a).second);
        CHECK(post_effect_from_name(a) == PostEffect(i));
        CHECK(post_effect_name(PostEffect(i)) == a);
        for (int j = 0; j < kPostEffectCount; ++j)
            if (i != j) CHECK(kPostEffectOrder[std::size_t(j)].substr(0, a.size()) != a);
    }
    CHECK(post_effect_from_name("bloomm") == PostEffect::Count);
    CHECK(kPostEffectOrder.front() == "ssao");
    CHECK(kPostEffectOrder.back() == "colorFilter");  // the accessibility filter is the last pass
    CHECK(post_effect_is_hdr(PostEffect::Bloom));
    CHECK_FALSE(post_effect_is_hdr(PostEffect::Tonemap));
}

TEST_CASE("PostProcess: temporalAA (M76) sits after the exposure and before the depth of field, is HDR, and is off by "
          "default") {
    CHECK(post_effect_from_name("temporalAA") == PostEffect::TemporalAA);
    CHECK(int(PostEffect::TemporalAA) == int(PostEffect::Exposure) + 1);
    CHECK(int(PostEffect::TemporalAA) + 1 == int(PostEffect::DepthOfField));
    CHECK(post_effect_is_hdr(PostEffect::TemporalAA));
    const TypeInfo* t = info_of<PostProcess>();
    REQUIRE(t);
    PostProcess p;
    CHECK_FALSE(p.temporalAAEnabled);
    for (const char* name : {"temporalAAEnabled", "temporalAAFeedback", "temporalAASharpen", "temporalAAVarianceGamma",
                             "temporalAAReactiveScale", "temporalAAMipBias"}) {
        INFO(name);
        const FieldInfo* f = t->field(name);
        REQUIRE(f);
        CHECK(f->doc.size() > 30);
        CHECK(post_field_effect(name) == int(PostEffect::TemporalAA));
    }
    // An old scene file has no temporalAA key and loads with the defaults (the effect off).
    CHECK(p.temporalAAFeedback == doctest::Approx(0.9f));
    CHECK(postprocess_neutral().temporalAASharpen == 0.0f);
}

TEST_CASE("PostProcess: the neutral stack has every effect off and a zero strength") {
    const PostProcess& n = postprocess_neutral();
    CHECK(n.bloomIntensity == 0.0f);
    CHECK(n.vignetteIntensity == 0.0f);
    CHECK(n.posterizeLevels == 256);
    CHECK(n.tonemapMode == TonemapMode::None);
    CHECK(n.colorGradingSaturation == 1.0f);
    for (const std::string_view effect : kPostEffectOrder) {
        const FieldInfo* f = info_of<PostProcess>()->field(std::string(effect) + "Enabled");
        CAPTURE(effect);
        REQUIRE(f);
        CHECK(*static_cast<const bool*>(f->ptr(&n)) == false);
    }
}

TEST_CASE("PostProcess: the scene file round trip, a default component writes nothing but the empty object") {
    World w;
    Entity cam = w.create("cam", "cam");
    w.add<Camera>(cam);
    PostProcess& p = w.add<PostProcess>(cam);
    p.bloomEnabled = true;
    p.bloomIntensity = 2.5f;
    p.tonemapEnabled = true;
    p.tonemapMode = TonemapMode::Agx;
    p.colorGradingEnabled = true;
    p.colorGradingLift = Color{0.1f, 0.0f, 0.2f, 1.0f};
    p.colorGradingCurveMaster = ArrayF32{};
    const float curve[] = {0.0f, 0.0f, 0.5f, 0.4f, 1.0f, 1.0f};
    p.colorGradingCurveMaster.assign(curve, 6);
    p.colorGradingLut = "grades/warm.cube";
    p.colorFilterEnabled = true;
    p.colorFilterMode = ColorFilter::Deuteranopia;
    p.outlineEnabled = true;
    p.outlineMode = OutlineMode::Sprite;
    p.ssaoEnabled = true;
    p.ssaoQuality = SsaoQuality::Ultra;
    p.posterizeEnabled = true;
    p.posterizeLevels = 5;
    Entity vol = w.create("vol", "vol");
    PostProcess& v = w.add<PostProcess>(vol);
    v.shape = PostShape::Sphere;
    v.size = {7, 7, 7};
    v.blendDistance = 3;
    v.priority = 2;
    v.weight = 0.5f;
    p.depthOfFieldEnabled = true;
    p.depthOfFieldTarget = vol;

    const Json saved = save_scene(w);
    const Json& pj = saved["entities"][0]["components"]["PostProcess"];
    CHECK(pj["bloomEnabled"] == true);
    CHECK(pj["tonemapMode"] == "agx");
    CHECK(pj["colorFilterMode"] == "deuteranopia");
    CHECK(pj["outlineMode"] == "sprite");
    CHECK(pj["ssaoQuality"] == "ultra");
    CHECK(pj["colorGradingCurveMaster"] == Json::parse("[0, 0, 0.5, 0.4, 1, 1]"));
    CHECK(pj["depthOfFieldTarget"] == "vol");
    CHECK_FALSE(pj.contains("sharpenEnabled"));
    CHECK(saved["entities"][1]["components"]["PostProcess"]["shape"] == "sphere");

    World w2;
    LoadReport report = load_scene(w2, saved, "<test>");
    CHECK(report.ok());
    CHECK(save_scene(w2) == saved);
    const PostProcess* q = w2.get<PostProcess>(w2.find("cam"));
    REQUIRE(q);
    CHECK(q->bloomIntensity == 2.5f);
    CHECK(q->colorGradingLut == "grades/warm.cube");
    CHECK(q->colorGradingCurveMaster.size() == 6);
    CHECK(q->depthOfFieldTarget == w2.find("vol"));
    const PostProcess* qv = w2.get<PostProcess>(w2.find("vol"));
    REQUIRE(qv);
    CHECK(qv->shape == PostShape::Sphere);
    CHECK(qv->size == Vec3{7, 7, 7});
    CHECK(qv->priority == 2);
}

TEST_CASE("PostProcess: an unknown field is refused with a suggestion") {
    World w;
    const Json scene = Json::parse(
        R"({"format": "factoria.scene/1", "entities": [{"id": "v", "components": {"PostProcess": {"bloomIntensty": 2}}}]})");
    LoadReport report = load_scene(w, scene, "<test>");
    CHECK(report.summary().find("bloomIntensity") != std::string::npos);
}

TEST_CASE("PostProcess: the palette fields default to a neutral, documented, ranged effect") {
    PostProcess p;
    CHECK_FALSE(p.paletteEnabled);
    CHECK(p.palette == "handheld4");
    CHECK(p.paletteDither == PaletteDither::Bayer4);
    CHECK(p.paletteDitherStrength == 1.0f);
    CHECK(p.paletteDitherScale == 1);
    CHECK(postprocess_neutral().paletteDitherStrength == 0.0f);  // the blend starts from no dither
    const TypeInfo* t = info_of<PostProcess>();
    REQUIRE(t);
    for (const char* name :
         {"paletteEnabled", "palette", "paletteDither", "paletteDitherStrength", "paletteDitherScale"}) {
        CAPTURE(name);
        const FieldInfo* f = t->field(name);
        REQUIRE(f);
        CHECK_FALSE(f->doc.empty());
        CHECK(post_field_effect(name) == int(PostEffect::Palette));
    }
    CHECK(post_effect_from_name("palette") == PostEffect::Palette);
    CHECK(t->field("paletteDither")->enumNames ==
          std::vector<std::string>{"none", "bayer2", "bayer4", "bayer8", "bayer16", "clusteredDot", "blueNoise"});
    CHECK(t->field("paletteDitherStrength")->minValue == 0.0f);
    CHECK(t->field("paletteDitherStrength")->maxValue == 1.0f);
    CHECK(t->field("paletteDitherScale")->minValue == 1.0f);
    CHECK(t->field("paletteDitherScale")->maxValue == 16.0f);
    CHECK(t->field("palette")->assetType == "palette");
}

TEST_CASE("PostProcess: the palette fields set from JSON, and an error-diffusion dither is a teaching error") {
    const TypeInfo* t = info_of<PostProcess>();
    REQUIRE(t);
    PostProcess p;
    auto ok = object_patch_from_json(
        *t, &p, Json::parse(R"({"paletteEnabled": true, "palette": "assets/x.gpl", "paletteDither": "blueNoise",
                                                     "paletteDitherStrength": 0.5, "paletteDitherScale": 4})"));
    REQUIRE_MESSAGE(ok.ok(), (ok.ok() ? std::string() : ok.error().message));
    CHECK(p.paletteEnabled);
    CHECK(p.palette == "assets/x.gpl");
    CHECK(p.paletteDither == PaletteDither::BlueNoise);
    CHECK(p.paletteDitherStrength == 0.5f);
    CHECK(p.paletteDitherScale == 4);
    for (const char* name : {"floydSteinberg", "atkinson", "sierra", "sierraLite", "burkes", "jarvis", "stucki"}) {
        CAPTURE(name);
        PostProcess q;
        Json patch = Json::object();
        patch["paletteDither"] = name;
        auto bad = object_patch_from_json(*t, &q, patch);
        REQUIRE_FALSE(bad.ok());
        CHECK(bad.error().message.find("paletteDither") != std::string::npos);
        const std::string text = bad.error().message + " " + bad.error().hint;
        CHECK(text.find("error diffusion is sequential: use it in the image tools (image.dither") != std::string::npos);
        CHECK(text.find("blueNoise") != std::string::npos);
        CHECK(q.paletteDither == PaletteDither::Bayer4);  // nothing was changed
    }
    // Any other unknown name still gets the usual suggestion.
    PostProcess r;
    auto typo = object_patch_from_json(*t, &r, Json::parse(R"({"paletteDither": "bayer44"})"));
    REQUIRE_FALSE(typo.ok());
    CHECK(typo.error().hint.find("bayer4") != std::string::npos);
    CHECK(typo.error().hint.find("image tools") == std::string::npos);
}

TEST_CASE("PostProcess: a scene with a palette look saves it and loads it back") {
    World w;
    Entity e = w.create("look", "look");
    PostProcess& p = w.add<PostProcess>(e);
    p.paletteEnabled = true;
    p.palette = "1bit";
    p.paletteDither = PaletteDither::ClusteredDot;
    p.paletteDitherScale = 2;
    const Json saved = save_scene(w);
    World back;
    LoadReport report = load_scene(back, saved, "<test>");
    CHECK(report.ok());
    const PostProcess* q = back.get<PostProcess>(back.find("look"));
    REQUIRE(q);
    CHECK(q->paletteEnabled);
    CHECK(q->palette == "1bit");
    CHECK(q->paletteDither == PaletteDither::ClusteredDot);
    CHECK(q->paletteDitherScale == 2);
}
