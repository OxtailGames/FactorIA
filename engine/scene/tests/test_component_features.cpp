// The static name -> Feature table of the built-in components (fa/scene/component_features.h) against the full registry.
// The playable half (a registry without those components) is the executable fa_test_scene_playable.
#include <doctest.h>

#include <set>
#include <string>

#include "fa/core/reflect.h"
#include "fa/scene/component_features.h"
#include "fa/scene/components.h"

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
    CHECK(names_of(Feature::Mesh3D) == std::set<std::string>{"MeshRenderer", "Light", "Decal", "IK3D", "MorphWeights",
                                                             "LodGroup", "Occluder", "OcclusionArea", "OcclusionPortal",
                                                             "SpringBones"});
    CHECK(names_of(Feature::Lighting3D) == std::set<std::string>{"ReflectionProbe", "LightProbeGroup", "RealtimeGI"});
    CHECK(names_of(Feature::Terrain) ==
          std::set<std::string>{"Terrain", "Foliage", "ScatterRule", "StreamedWorld", "StreamingAnchor"});
    CHECK(names_of(Feature::Physics3D) == std::set<std::string>{"RigidBody3D", "Collider3D", "Heightfield3D", "Joint3D",
                                                                "CharacterController3D", "NavMesh3D", "NavLink3D"});
    CHECK(names_of(Feature::Video) == std::set<std::string>{"Video"});
    for (const ComponentFeature& c : component_features()) {
        const Feature f = c.feature;
        CHECK((f == Feature::Mesh3D || f == Feature::Lighting3D || f == Feature::Terrain || f == Feature::Physics3D ||
               f == Feature::Video));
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
