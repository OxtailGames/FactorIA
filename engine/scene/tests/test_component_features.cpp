// The static name -> Feature table of the built-in components (fa/scene/component_features.h) against the full registry.
// The playable half (a registry without those components) is the executable fa_test_scene_playable.
#include <doctest.h>

#include <set>
#include <string>

#include "fa/core/reflect.h"
#include "fa/scene/component_features.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"

using namespace fa;

TEST_CASE("component features: every name of the table is a registered component, once, of a known feature") {
    if (kFeaturesFixed) return;  // a playable tree registers none of them: fa_test_scene_playable checks that half
    ensure_builtin_components();
    TypeRegistry& reg = TypeRegistry::global();
    std::set<std::string> seen;
    for (const ComponentFeature& c : component_features()) {
        const std::string name(c.name);
        CHECK_MESSAGE(reg.find(name) != nullptr, name, " is in the table but r.add never registers it");
        CHECK_MESSAGE(seen.insert(name).second, name, " is twice in the table");
        CHECK_MESSAGE(reg.find_unavailable(name) == std::nullopt, name);
        Feature f{};
        REQUIRE(component_feature_of(c.name, f));
        CHECK(f == c.feature);
    }
    CHECK(seen.size() == component_features().size());
    Feature none{};
    CHECK_FALSE(component_feature_of("Sprite", none));
    CHECK_FALSE(component_feature_of("MusicPlayer", none));
    CHECK_FALSE(component_feature_of("SpringBones2D", none));
}

TEST_CASE("component features: each feature lists the components of its block") {
    auto names_of = [](Feature f) {
        std::set<std::string> out;
        for (const ComponentFeature& c : component_features())
            if (c.feature == f) out.insert(std::string(c.name));
        return out;
    };
    CHECK(names_of(Feature::Mesh3D) ==
          std::set<std::string>{"MeshRenderer",    "Billboard",      "Light",         "Decal",           "IK3D",
                                "BoneConstraints", "BoneAttachment", "Crowd",         "MotionMatcher",   "MorphWeights",
                                "LodGroup",        "Occluder",       "OcclusionArea", "OcclusionPortal", "SpringBones",
                                "SplineMesh",      "SplineJunction", "Water",         "Shells",          "VoxelVolume",
                                "LevelGeometry",   "GeometryCache",  "FollowCamera",  "WorldCanvas"});
    CHECK(names_of(Feature::Lighting3D) ==
          std::set<std::string>{"ReflectionProbe", "LightProbeGroup", "RealtimeGI", "ProbeVolume"});
    CHECK(names_of(Feature::Terrain) ==
          std::set<std::string>{"Terrain", "Foliage", "ScatterRule", "StreamedWorld", "StreamingAnchor"});
    CHECK(names_of(Feature::Physics3D) ==
          std::set<std::string>{"RigidBody3D", "Collider3D", "Heightfield3D", "Joint3D", "CharacterController3D",
                                "NavMesh3D", "NavLink3D", "Buoyancy", "Ragdoll", "Vehicle", "Wheel", "VehicleEffects",
                                "Propeller", "Sail", "Tracks", "HoverCushion", "AeroSurface", "Rotor", "Aircraft"});
    CHECK(names_of(Feature::Video) == std::set<std::string>{"Video"});
    CHECK(names_of(Feature::XR) == std::set<std::string>{"XROrigin", "XRGrabber", "XRGrabbable", "XRSocket",
                                                         "XRMechanism", "XRLocomotion", "RealSurface", "RealRoom",
                                                         "RealPiece", "RealAnchor"});
    for (const ComponentFeature& c : component_features()) {
        const Feature f = c.feature;
        CHECK((f == Feature::Mesh3D || f == Feature::Lighting3D || f == Feature::Terrain || f == Feature::Physics3D ||
               f == Feature::Video || f == Feature::XR));
    }
}

TEST_CASE("component features: the full profile leaves nothing unavailable") {
    ensure_builtin_components();                          // registers with the default profile: full in a normal tree
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree: the other executable checks it
    CHECK(TypeRegistry::global().unavailable().empty());
}

TEST_CASE("MorphWeights: helpers read, set and find weights by name") {
    MorphWeights m;
    CHECK(morph_index(m, "smile") == -1);
    CHECK(morph_weight(m, "smile") == 0.0f);
    morph_set_weight(m, "smile", 0.5f);
    morph_set_weight(m, "blink", 1.5f);  // outside 0..1 is allowed
    CHECK(m.names == Json::array({"smile", "blink"}));
    CHECK(morph_index(m, "blink") == 1);
    CHECK(morph_weight(m, "smile") == 0.5f);
    CHECK(morph_weight(m, "blink") == 1.5f);
    morph_set_weight(m, "smile", 0.25f);
    CHECK(m.names.size() == 2);
    CHECK(morph_weight(m, "smile") == 0.25f);
    m.names.push_back(std::string("frown"));  // a name with no weight entry counts as 0
    CHECK(morph_weight(m, "frown") == 0.0f);
    morph_set_weight(m, "frown", 1.0f);
    CHECK(m.weights.size() == 3);
}

TEST_CASE("MorphWeights: registered with names and weights, saved with the entity") {
    if (kFeaturesFixed) return;
    ensure_builtin_components();
    const TypeInfo* t = TypeRegistry::global().find("MorphWeights");
    REQUIRE(t != nullptr);
    CHECK(t->category == "3D");
    std::set<std::string> fields;
    for (const FieldInfo& f : t->fields) fields.insert(f.name);
    CHECK(fields == std::set<std::string>{"names", "weights"});
}

namespace {
// One entity "m" with the given MorphWeights fields, loaded into `w`.
LoadReport load_morph(World& w, const std::string& fields) {
    const std::string text =
        R"({"format":"factoria.scene/1","settings":{},"entities":[{"id":"m","components":{"MorphWeights":)" + fields +
        "}}]}";
    return load_scene(w, Json::parse(text), "morph.scene.json");
}
}  // namespace

TEST_CASE("MorphWeights: a save and a load give the same names and weights back") {
    if (kFeaturesFixed) return;
    ensure_builtin_components();
    World a;
    REQUIRE(load_morph(a, R"({"names":["smile","blink"],"weights":[0.25,1.5]})").ok());
    const Json saved = save_scene(a);
    World b;
    const LoadReport r = load_scene(b, saved, "round.scene.json");
    CHECK(r.ok());
    CHECK(r.messages.empty());
    const MorphWeights* m = b.get<MorphWeights>(b.find_by_id("m"));
    REQUIRE(m != nullptr);
    CHECK(m->names == Json::parse(R"(["smile","blink"])"));
    REQUIRE(m->weights.size() == 2);
    CHECK(m->weights[0] == doctest::Approx(0.25f));
    CHECK(m->weights[1] == doctest::Approx(1.5f));
    CHECK(save_scene(b) == saved);
}

TEST_CASE("MorphWeights: weights shorter or longer than the names load as written, a missing entry reads 0") {
    if (kFeaturesFixed) return;
    ensure_builtin_components();
    World w;
    REQUIRE(load_morph(w, R"({"names":["smile","blink","jaw"],"weights":[0.5]})").ok());
    MorphWeights* m = w.get<MorphWeights>(w.find_by_id("m"));
    REQUIRE(m != nullptr);
    CHECK(m->weights.size() == 1);  // the loader does not pad
    CHECK(morph_weight(*m, "smile") == doctest::Approx(0.5f));
    CHECK(morph_weight(*m, "jaw") == 0.0f);  // beyond the weights: 0
    morph_set_weight(*m, "jaw", 0.75f);      // writing it pads the weights up to its index
    CHECK(m->weights.size() == 3);
    CHECK(m->weights[1] == 0.0f);

    World w2;
    REQUIRE(load_morph(w2, R"({"names":["smile"],"weights":[0.5,0.6,0.7]})").ok());
    MorphWeights* m2 = w2.get<MorphWeights>(w2.find_by_id("m"));
    REQUIRE(m2 != nullptr);
    CHECK(m2->weights.size() == 3);  // the extra entries stay (they are ignored by readers that go by name)
    CHECK(morph_weight(*m2, "smile") == doctest::Approx(0.5f));
    CHECK(morph_index(*m2, "nothing") == -1);
}

TEST_CASE("MorphWeights: names that are not an array of strings load silently and read as unnamed") {
    if (kFeaturesFixed) return;
    ensure_builtin_components();
    // `names` is a free JSON field: the loader accepts any value and says nothing; the helpers ignore what is not a string.
    World w;
    const LoadReport r = load_morph(w, R"({"names":"smile","weights":[1]})");
    CHECK(r.ok());
    CHECK(r.messages.empty());
    MorphWeights* m = w.get<MorphWeights>(w.find_by_id("m"));
    REQUIRE(m != nullptr);
    CHECK(m->names == Json("smile"));
    CHECK(morph_index(*m, "smile") == -1);
    CHECK(morph_weight(*m, "smile") == 0.0f);
    morph_set_weight(*m, "smile", 0.5f);  // a write replaces the bad value with a proper array
    CHECK(m->names == Json::parse(R"(["smile"])"));
    CHECK(morph_weight(*m, "smile") == doctest::Approx(0.5f));

    World w2;
    REQUIRE(load_morph(w2, R"({"names":[3,"blink",null],"weights":[1,2,3]})").ok());
    MorphWeights* m2 = w2.get<MorphWeights>(w2.find_by_id("m"));
    REQUIRE(m2 != nullptr);
    CHECK(morph_index(*m2, "blink") == 1);  // only the strings are names; the others keep their slot
    CHECK(morph_weight(*m2, "blink") == doctest::Approx(2.0f));
    CHECK(morph_index(*m2, "3") == -1);

    // A weights value that is not an array of numbers is an error with the field named; the entity still loads.
    World w3;
    const LoadReport bad = load_morph(w3, R"({"names":["smile"],"weights":[0.5,"x"]})");
    CHECK_FALSE(bad.ok());
    CHECK(bad.summary().find("weights") != std::string::npos);
    const MorphWeights* m3 = w3.get<MorphWeights>(w3.find_by_id("m"));
    REQUIRE(m3 != nullptr);
    CHECK(m3->weights.size() == 0);  // a bad element changes nothing
}
