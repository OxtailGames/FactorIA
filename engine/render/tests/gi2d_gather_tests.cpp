// What gi2d_gather takes from the sprites: a `<bone>_art` that a CharacterAppearance layer replaces (character_rig_hidden) is not drawn,
// so it gives the 2D light neither emission nor a sprite-alpha shadow; nor does the Sprite of a dressed `frames` owner glow.
#include "test_util.h"

#include <string>

#include "fa/scene/camera_mask.h"
#include "fa/scene/character_appearance.h"
#include "frame.h"
#include "gi2d.h"
#include "render_internal.h"
#include "renderer_test_access.h"

using namespace fa;
using namespace fa::test;
using namespace fa::render;

TEST_CASE("gi2d gather: an art that a rig layer hides gives no light and no shadow") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Image img;
    img.width = 16;
    img.height = 16;
    img.rgba.assign(std::size_t(16) * 16 * 4, 255);
    const std::string picture = "assets/gi_hidden_art.png";
    REQUIRE(save_png(img, picture).ok());
    Assets assets(*renderer_gpu(g.renderer));
    World w;
    Entity cam = make(w, "cam", {0, 0, 0});
    w.add<Camera>(cam);
    auto sprite = [&](const std::string& name, float x) {
        Entity e = make(w, name.c_str(), {x, 0, 0});
        Sprite& s = w.add<Sprite>(e);
        s.texture = picture;
        s.size = {16, 16};
        s.emissive = Color{1, 0.5f, 0, 1};
        s.emissiveIntensity = 1.0f;
        w.add<ShadowCaster2D>(e);
        return e;
    };
    const Entity shown = sprite("shown", -20), hidden = sprite("hidden", 20);
    Gi2dSettings st;
    st.on = true;
    st.range = 32.0f;
    st.resolutionScale = 1.0f;
    const Gi2dGeometry geom = gi2d_geometry(Rect{-160, -90, 320, 180}, 1.0f, st);
    REQUIRE(geom.valid);
    auto gather = [&](Gi2dGather& out) {
        Frame f;
        f.assets = &assets;
        f.linear = false;
        f.mask = CameraMask::of(w, w.find("cam"));
        gi2d_gather(w, f, geom, out);
    };
    Gi2dGather both, one;
    gather(both);
    CHECK(both.emissiveSprites == 2);
    CHECK(both.spriteCasters == 2);
    // The art of a bone that a layer dresses: marked hidden in the store, as update_character_appearance does.
    character_appearance_store(w).rigMarks[hidden.index] = CharacterRigMark{hidden, 0, true};
    gather(one);
    CHECK(one.emissiveSprites == 1);
    CHECK(one.spriteCasters == 1);
    CHECK(one.emitVerts.size() * 2 == both.emitVerts.size());
    CHECK(one.occVerts.size() * 2 == both.occVerts.size());
    // The Sprite of a dressed `frames` CharacterAppearance only drives its animator (its layers glow): no light from it either. Its
    // ShadowCaster2D stays (the base sheet's silhouette is the character's).
    CharacterAppearance& ca = w.add<CharacterAppearance>(shown);
    ca.rt->dressed = true;
    Gi2dGather none;
    gather(none);
    CHECK(none.emissiveSprites == 0);
    CHECK(none.spriteCasters == 1);
}
