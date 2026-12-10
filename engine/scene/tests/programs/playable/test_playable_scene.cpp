// The built-in components registered for the 'playable' profile (FeatureSet::playable()) into the process registry: the 3D, terrain,
// 3D physics and video components are not registered, they are in the unavailable table, and a 2D scene still loads and runs.
// Its own executable (fa_test_scene_playable): type_slot<T> is process-global, so one process registers the components once.
// In a FA_PLAYER_PROFILE=playable tree the default profile is the same one, so the file checks the same in both.
#include <doctest.h>

#include <set>
#include <string>

#include "fa/core/features.h"
#include "fa/core/reflect.h"
#include "fa/scene/animation.h"
#include "fa/scene/component_features.h"
#include "fa/scene/components.h"
#include "fa/scene/ik3d.h"
#include "fa/scene/serialize.h"
#include "fa/scene/spring_bones.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {
void register_playable_once() {
    static const bool done = [] {
        register_builtin_components(TypeRegistry::global(), FeatureSet::playable());
        return true;
    }();
    (void)done;
}
}  // namespace

TEST_CASE("playable components: every table name is unregistered and recorded with its feature") {
    register_playable_once();
    TypeRegistry& reg = TypeRegistry::global();
    std::set<std::string> table;
    for (const ComponentFeature& c : component_features()) {
        const std::string name(c.name);
        table.insert(name);
        CHECK_MESSAGE(reg.find(name) == nullptr, name, " is registered in the playable profile");
        const auto u = reg.find_unavailable(name);
        REQUIRE_MESSAGE(u.has_value(), name, " is not in the unavailable table");
        CHECK(u->feature == c.feature);
    }
    std::set<std::string> recorded;
    for (const auto& u : reg.unavailable()) recorded.insert(u.name);
    CHECK(recorded == table);  // nothing else is recorded, nothing is missing
    // What stays: 2D, UI, audio, camera, post effects, scenes and the 2D bones.
    for (const char* keep : {"EntityInfo", "Transform", "Sprite", "Camera", "MusicPlayer", "AudioSource",
                             "SceneSettings", "PostProcess", "SpringBones2D", "RigidBody2D", "Script"})
        CHECK_MESSAGE(reg.find(keep) != nullptr, keep, " must stay in the playable profile");
    // A block left out of the table would register a 3D component the profile should not have.
    for (const std::string& n : reg.names()) {
        const bool threeD = n.size() > 2 && n.compare(n.size() - 2, 2, "3D") == 0;
        CHECK_MESSAGE(!threeD, n,
                      " is a 3D component registered in the playable profile: add it to component_features()");
    }
}

TEST_CASE("playable components: a scene with a MeshRenderer gets the teaching error and the rest loads") {
    register_playable_once();
    const char* text = R"({
      "name": "t",
      "entities": [
        { "id": "a", "components": { "Sprite": {}, "MeshRenderer": { "mesh": "cube" } } }
      ]
    })";
    World w;
    LoadReport r = load_scene(w, Json::parse(text), "levels/one.scene.json");
    CHECK(!r.ok());
    CHECK(w.entity_count() == 1);
    const std::string doc(FeatureSet::doc(Feature::Mesh3D));
    bool found = false;
    for (const auto& m : r.messages)
        if (m.to_string().find(
                "levels/one.scene.json#/entities/0/components/MeshRenderer: MeshRenderer is not in this player: "
                "the 'playable' profile has no " +
                doc) != std::string::npos)
            found = true;
    CHECK(found);
    for (const auto& m : r.messages) CHECK(m.hint.find("Did you mean") == std::string::npos);
}

TEST_CASE("playable components: a 2D scene loads and one tick runs, the 3D systems do nothing") {
    register_playable_once();
    const char* text = R"({
      "name": "t",
      "entities": [
        { "id": "cam", "components": { "Camera": {} } },
        { "id": "hero", "components": { "Sprite": {}, "SpringBones2D": {} } }
      ]
    })";
    World w;
    LoadReport r = load_scene(w, Json::parse(text), "levels/two.scene.json");
    CHECK(r.ok());
    CHECK(w.entity_count() == 2);
    CHECK(w.count<Sprite>() == 1);
    CHECK(w.entities_with<SpringBones>().empty());
    update_spring_bones(w, 1.0f / 60.0f);
    update_spring_bones2d(w, 1.0f / 60.0f);
    update_ik3d(w, 1.0f / 60.0f, GroundRaycast{});
    w.flush();
    CHECK(w.entity_count() == 2);
}

TEST_CASE("playable components: the Animator is there for 2D clips, and its glTF model says it is not in this player") {
    register_playable_once();
    CHECK(TypeRegistry::global().find("Animator") != nullptr);
    CHECK_FALSE(TypeRegistry::global().find_unavailable("Animator").has_value());
    // In a full tree the run-time profile is full(): this test sets the playable one for its length.
    struct ProfileGuard {
        FeatureSet before = player_features();
        ProfileGuard() { set_player_features(FeatureSet::playable()); }
        ~ProfileGuard() { set_player_features(before); }
    } profile;
    const char* text = R"({
      "name": "t",
      "entities": [
        { "id": "flat", "components": { "Sprite": {}, "Animator": { "clips": { "idle": "anim/idle.anim.json" }, "clip": "idle" } } },
        { "id": "rig", "components": { "Animator": { "model": "assets/models/hero.glb", "clip": "Run" } } }
      ]
    })";
    World w;
    LoadReport r = load_scene(w, Json::parse(text), "levels/anim.scene.json");
    CHECK(r.ok());
    CHECK(w.count<Animator>() == 2);
    const Entity rig = w.find_by_id("rig");
    REQUIRE(w.alive(rig));
    update_animators(w, 1.0f / 60.0f);  // no glTF is read, and the frame does not stop
    auto played = animator_play(w, rig, "Run", 0.0f);
    REQUIRE_FALSE(played.ok());
    const std::string msg = played.error().to_string();
    CHECK(msg.find("An Animator with the glTF model 'assets/models/hero.glb' is not in this player: the 'playable' "
                   "profile has no ") != std::string::npos);
    CHECK(msg.find("animate with `clips`") != std::string::npos);
    CHECK(animator_stop(w, rig).ok());
}
