// The slim "playable" player (M89): a scene with 3D content still renders its 2D part when the profile has no 3D features.
// The renderer library is built without FA_FEATURES_FIXED, so this tests the run-time guards (`feature_on(player_features(),
// Feature::X) && ...`); the folding of the same guards in a fixed build is the web-playable link (docs/exporting/EXPORTING_PLAYABLE.md).
#include "test_util.h"

#include "fa/core/features.h"

using namespace fa;
using namespace fa::test;

namespace {

const Color kClear{0.2f, 0.2f, 0.2f, 1.0f};

// Sets the run-time profile for one test and puts the full one back, whatever the test does (the Gfx of the process is shared).
struct ProfileScope {
    explicit ProfileScope(const FeatureSet& fs) { REQUIRE(set_player_features(fs)); }
    ~ProfileScope() { set_player_features(FeatureSet::full()); }
};

// A perspective camera with a red 2D square at the left of the frame and a green lit cube at the right, a sun and a sky.
struct MixedScene {
    World world;
    Entity cube;
    MixedScene() {
        Entity cam = make(world, "cam", {0, 0, 6});
        auto& c = world.add<Camera>(cam);
        c.projection = Projection::Perspective;
        c.fov = 50;
        c.clearColor = kClear;
        Entity sq = make(world, "square", {-2.0f, 0, 3.5f});
        auto& sh = world.add<Shape2D>(sq);
        sh.shape = ShapeType::Rectangle;
        sh.size = {1.0f, 1.0f};
        sh.color = Color{1, 0, 0, 1};
        cube = make(world, "cube", {1.5f, 0, 0});
        auto& m = world.add<MeshRenderer>(cube);
        m.mesh = "cube";
        m.color = Color{0, 1, 0, 1};
        Entity sun = make(world, "sun");
        auto& light = world.add<Light>(sun);
        light.type = LightType::Directional;
    }
};

}  // namespace

TEST_CASE("playable profile: a scene with a MeshRenderer and a Sprite renders without the 3D pipeline") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MixedScene s;
    {
        ProfileScope scope(FeatureSet::playable());
        Image img = g.render(s.world);
        CHECK(img.width > 0);
        CHECK(img.height > 0);
        // The cube is a mesh: the slim player draws nothing of it, so the frame is the one of the scene without the cube.
        s.world.destroy_immediate(s.cube);
        Image without = g.render(s.world);
        CHECK(img.rgba == without.rgba);
    }
    // The full profile again, on a scene that has its cube: the cube is drawn and the renderer kept nothing of the slim frames.
    MixedScene again;
    Image full = g.render(again.world);
    CHECK(full.pixel(208, 90).g > 0.5f);
}
