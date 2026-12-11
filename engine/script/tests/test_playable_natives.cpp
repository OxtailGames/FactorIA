// The script natives of a profile without Physics3D or Mesh3D (M89): the player installs a stub under each cut native's name that
// throws the teaching error, so a script gets "physics.raycast3d() is not in this player ..." and not a TypeError on `undefined`;
// the 2D natives next to them keep working. The script library is built without FA_FEATURES_FIXED, so this runs the run-time guard
// of install_natives(); the folding of the same guard in a fixed build is the web-playable link.
#include <doctest.h>

#include <set>
#include <string>

#include "fa/core/features.h"
#include "fa/core/reflect.h"
#include "fa/script/native_features.h"
#include "test_host.h"

using namespace fa;
using namespace fa::test;

namespace {
// Sets the run-time profile for one test and puts the full one back, whatever the test does.
struct ProfileScope {
    explicit ProfileScope(const FeatureSet& fs) { REQUIRE(set_player_features(fs)); }
    ~ProfileScope() { set_player_features(FeatureSet::full()); }
};

std::string eval_error(TestHost& h, const char* code) {
    auto r = h.scripts.eval(code);
    return r.ok() ? std::string() : r.error().message;
}
}  // namespace

TEST_CASE("script natives by feature: the list names each cut native once, with its feature and its API") {
    std::set<std::string> seen;
    for (const ScriptNativeFeature& row : script_native_features()) {
        CHECK(seen.insert(std::string(row.native)).second);
        CHECK(!row.api.empty());
        CHECK((row.feature == Feature::Physics3D || row.feature == Feature::Mesh3D));
    }
    for (const char* name :
         {"raycast3d", "raycast3dAll", "shapeCast3d", "overlapSphere", "moveCharacter", "navFindPath", "navFindPaths",
          "navBake", "meshCreate", "meshUpdate", "meshDestroy", "meshInfo", "meshList", "meshSave"})
        CHECK_MESSAGE(seen.count(name) == 1, name, " is missing from script_native_features()");
    // What stays in every profile: the 2D twins.
    for (const char* name : {"raycast2d", "raycast2dAll", "shapeCast2d", "overlapCircle", "overlapBox", "isTouching"})
        CHECK_MESSAGE(seen.count(name) == 0, name, " must not be a feature native");
}

TEST_CASE("script natives by feature: the playable profile throws the teaching error, the 2D natives work") {
    TestHost h("playable_natives");  // registers the components under the full profile, once
    ProfileScope scope(FeatureSet::playable());
    REQUIRE(h.start());
    for (const char* call : {"physics.raycast3d([0, 10, 0], [0, -1, 0])", "physics.raycast([0, 10, 0], [0, -1, 0])",
                             "physics.raycast3dAll([0, 10, 0], [0, -1, 0])", "physics.overlapSphere([0, 0, 0], 5)",
                             "physics.shapeCast({ type: 'sphere', radius: 1 }, [0, 5, 0], [0, -5, 0])",
                             "physics.moveCharacter(world.spawn({ id: 'c' }), [1, 0, 0])", "nav.bake()",
                             "nav.findPath([0, 0, 0], [5, 0, 5])", "mesh.create({ positions: [0,0,0, 1,0,0, 0,1,0] })",
                             "mesh.list()", "mesh.exists('m')"}) {
        const std::string e = eval_error(h, call);
        INFO(call, " -> ", e);
        CHECK(e.find("is not in this player") != std::string::npos);
        CHECK(e.find("the 'playable' profile has no ") != std::string::npos);
        CHECK(e.find("Export with the full web player") != std::string::npos);
        CHECK(e.find("TypeError") == std::string::npos);
    }
    // The error names the call of the game, so the game knows what to remove.
    CHECK(eval_error(h, "nav.bake()").find("nav.bake() is not in this player") != std::string::npos);
    CHECK(eval_error(h, "physics.raycast3d([0, 10, 0], [0, -1, 0])").find("3D physics") != std::string::npos);
    CHECK(eval_error(h, "mesh.list()").find("3D meshes") != std::string::npos);

    // 2D physics next to them.
    auto r = h.scripts.eval("physics.raycast([0, 0], [10, 0])");
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(r.value().is_null());
    CHECK(eval_error(h, "physics.overlapCircle([0, 0], 5)").empty());
    CHECK(eval_error(h, "physics.overlapBox([0, 0, 4, 4])").empty());
}

TEST_CASE("script natives by feature: the full profile keeps the real natives") {
    TestHost h("full_natives");
    REQUIRE(h.start());
    CHECK(eval_error(h, "physics.raycast3d([0, 10, 0], [0, -1, 0])").empty());
    CHECK(eval_error(h, "physics.overlapSphere([0, 0, 0], 5)").empty());
    CHECK(eval_error(h, "mesh.list()").empty());
}

TEST_CASE(
    "script natives by feature: has() of a component the profile left out is false, an unknown name still teaches") {
    TestHost h("playable_has_cut");
    TypeRegistry::global().mark_unavailable("FaCutByProfile", Feature::Mesh3D);
    REQUIRE(h.start());
    auto cut = h.scripts.eval("world.spawn({ id: 'e1' }).has('FaCutByProfile')");
    REQUIRE(cut.ok());
    CHECK(cut.value() == Json(false));
    // The engine's own isTouching asks for RigidBody3D and Collider3D: no error in any profile.
    CHECK(eval_error(h, "world.find('e1').isTouching([0, -1, 0])").empty());
    const std::string typo = eval_error(h, "world.find('e1').has('Transfrom')");
    CHECK(typo.find("unknown component 'Transfrom'") != std::string::npos);
    TypeRegistry::global().unmark_unavailable("FaCutByProfile");
}

TEST_CASE(
    "script natives by feature: get, add and set of a component the profile left out say it is not in this player") {
    TestHost h("playable_get_cut");
    TypeRegistry::global().mark_unavailable("FaCutByProfile2", Feature::Mesh3D);
    REQUIRE(h.start());
    for (const char* call :
         {"world.spawn({ id: 'e2' }).get('FaCutByProfile2')", "world.find('e2').add('FaCutByProfile2', {})",
          "world.find('e2').set('FaCutByProfile2', { a: 1 })", "world.find('e2').remove('FaCutByProfile2')"}) {
        const std::string e = eval_error(h, call);
        INFO(call, " -> ", e);
        CHECK(e.find("FaCutByProfile2 is not in this player: the 'playable' profile has no ") != std::string::npos);
        CHECK(e.find("Did you mean") == std::string::npos);
        CHECK(e.find("unknown component") == std::string::npos);
    }
    // A misspelling of a component the player has still gets did-you-mean.
    CHECK(eval_error(h, "world.find('e2').get('Transfrom')")
              .find("unknown component 'Transfrom'; did you mean 'Transform'") != std::string::npos);
    TypeRegistry::global().unmark_unavailable("FaCutByProfile2");
}
