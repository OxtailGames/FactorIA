// fa/scene/feel.h: the effects as data and clocks, without an engine around them.
#include <doctest.h>

#include <cmath>
#include <cstring>

#include "fa/scene/bounds.h"
#include "fa/scene/camera_query.h"
#include "fa/scene/feel.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

struct Fixture {
    World w;
    Entity cam, box;
    Fixture() {
        ensure_builtin_components();
        cam = w.create("cam", "cam");
        w.add<Camera>(cam).orthoSize = 90.0f;
        box = w.create("box", "box");
        w.get<Transform>(box)->position = {3, 4, 0};
        w.get<Transform>(box)->scale = {2, 3, 1};
        w.add<Sprite>(box);
    }
    // One step of the clocks as the engine runs them at 60 Hz.
    void frame(double dt = 1.0 / 60.0) {
        feel_begin_frame(w, dt, false);
        feel_fixed_update(w, dt * (w.feel().hit_stop_factor()));
        feel_update(w, dt, dt * w.feel().hit_stop_factor());
    }
};

}  // namespace

TEST_CASE("feel noise: a pure function, smooth, within [-1, 1], different per seed and channel") {
    for (double x = -3.0; x < 3.0; x += 0.37) {
        const float v = feel_noise(7, 0, x);
        CHECK(v == feel_noise(7, 0, x));
        CHECK(std::fabs(v) <= 1.0f);
        CHECK(std::fabs(feel_noise(7, 0, x + 0.01) - v) < 0.1f);  // continuous
    }
    int differ = 0;
    for (double x = 0; x < 5; x += 0.5) differ += feel_noise(1, 0, x) != feel_noise(2, 0, x) ? 1 : 0;
    CHECK(differ > 5);
    CHECK(feel_noise(1, 0, 2.5) != feel_noise(1, 1, 2.5));
}

TEST_CASE("shake: the same RNG state shakes the same, the RNG is not consumed, trauma decays to nothing") {
    auto run = [](std::uint64_t seed) {
        Fixture f;
        f.w.rng().reseed(seed);
        const auto before = f.w.rng().state();
        REQUIRE(feel_shake(f.w, f.cam, {0.9f, 0.5f}).ok());
        CHECK(f.w.rng().state() == before);  // seeding the noise does not change the game's random numbers
        std::vector<float> xs;
        float lastTrauma = 2.0f;
        for (int i = 0; i < 40; ++i) {
            f.frame();
            const FeelEntity* r = f.w.feel().find(f.cam);
            if (!r) break;
            REQUIRE(r->shake);
            CHECK(r->shake->trauma < lastTrauma);  // it only goes down
            lastTrauma = r->shake->trauma;
            xs.push_back(r->pose.position.x);
        }
        CHECK(f.w.feel().find(f.cam) == nullptr);  // over: no record, no pose
        CHECK(f.w.feel().pose_of(f.cam) == nullptr);
        return xs;
    };
    const auto a = run(42), b = run(42), c = run(43);
    CHECK(a == b);
    CHECK(a != c);
    CHECK(a.size() >= 25);
}

TEST_CASE("shake: stacking adds trauma up to the cap, a longer shake is kept, the offset is trauma squared") {
    Fixture f;
    REQUIRE(feel_shake(f.w, f.cam, {0.5f, 0.4f}).ok());
    REQUIRE(feel_shake(f.w, f.cam, {0.5f, 1.0f, 25.0f, 0.0f, 2.0f, 0.8f}).ok());
    const FeelShake& s = *f.w.feel().find(f.cam)->shake;
    CHECK(s.trauma == doctest::Approx(0.8f));  // 1.0 would pass the cap
    CHECK(s.remaining == doctest::Approx(1.0f));
    CHECK(s.maxOffset == doctest::Approx(90.0f * 2.0f * 0.025f));  // the default of an orthographic camera
    f.frame();
    const FeelEntity* r = f.w.feel().find(f.cam);
    const float m = r->shake->trauma * r->shake->trauma;
    CHECK(std::fabs(r->pose.position.x) <= s.maxOffset * m + 1e-4f);
    CHECK(std::fabs(r->pose.rotation.z) <= 2.0f * m + 1e-4f);
    // Errors teach.
    auto bad = feel_shake(f.w, f.cam, {-1.0f});
    CHECK_FALSE(bad.ok());
}

TEST_CASE(
    "pose: drawn_matrix is world_matrix without effects, adds the pose with them, and the Transform never changes") {
    Fixture f;
    CHECK(f.w.drawn_matrix(f.box).m[12] == f.w.world_matrix(f.box).m[12]);
    REQUIRE(feel_squash(f.w, f.box, {0.4f, 0.3f}).ok());
    f.frame();
    const Mat4 drawn = f.w.drawn_matrix(f.box);
    const Mat4 plain = f.w.world_matrix(f.box);
    CHECK(drawn.m[0] != plain.m[0]);
    const Transform* t = f.w.get<Transform>(f.box);
    CHECK(t->scale.x == 2.0f);
    CHECK(t->scale.y == 3.0f);
    for (int i = 0; i < 30; ++i) f.frame();
    CHECK(f.w.feel().find(f.box) == nullptr);
    CHECK(f.w.drawn_matrix(f.box).m[0] == plain.m[0]);  // exactly back
    CHECK(t->scale.x == 2.0f);
    CHECK(t->scale.y == 3.0f);
    CHECK(t->scale.z == 1.0f);
}

TEST_CASE("squash: x * y stays 1 all along the pulse, for both axes and with a negative amount") {
    for (char axis : {'x', 'y'})
        for (float amount : {0.5f, -0.4f}) {
            Fixture f;
            REQUIRE(feel_squash(f.w, f.box, {amount, 0.3f, axis}).ok());
            for (int i = 0; i < 18; ++i) {
                f.frame();
                const FeelPose* p = f.w.feel().pose_of(f.box);
                if (!p) continue;
                CHECK(p->scale.x * p->scale.y == doctest::Approx(1.0f).epsilon(1e-4));
            }
        }
}

TEST_CASE("hit-stop: the longest wins instead of adding up, runs in real time, and is shortened by reduce motion") {
    Fixture f;
    REQUIRE(feel_hit_stop(f.w, {0.1f}).ok());
    REQUIRE(feel_hit_stop(f.w, {0.2f}).ok());
    REQUIRE(feel_hit_stop(f.w, {0.05f}).ok());
    CHECK(f.w.feel().hit_stop_remaining() == doctest::Approx(0.2f));
    CHECK(f.w.feel().hit_stop_factor() == 0.0f);
    for (int i = 0; i < 6; ++i) f.frame();
    CHECK(f.w.feel().hit_stop_remaining() == doctest::Approx(0.1f).epsilon(0.02));
    for (int i = 0; i < 8; ++i) f.frame();
    CHECK(f.w.feel().hit_stop_remaining() == 0.0f);
    CHECK(f.w.feel().hit_stop_factor() == 1.0f);
    // Slow motion and freeze overlap: the strongest.
    REQUIRE(feel_hit_stop(f.w, {0.3f, 0.25f}).ok());
    CHECK(f.w.feel().hit_stop_factor() == 0.25f);
    REQUIRE(feel_hit_stop(f.w, {0.1f, 0.0f}).ok());
    CHECK(f.w.feel().hit_stop_factor() == 0.0f);
    f.w.feel().reduceMotionSetting = true;
    f.w.feel().hitStops.clear();
    REQUIRE(feel_hit_stop(f.w, {0.2f}).ok());
    CHECK(f.w.feel().hit_stop_remaining() == doctest::Approx(0.2f * kReduceMotionHitStop));
    CHECK_FALSE(feel_hit_stop(f.w, {0.0f}).ok());
    CHECK_FALSE(feel_hit_stop(f.w, {kMaxHitStopSeconds + 1}).ok());
}

TEST_CASE("flash: fades from its strength to nothing and is not left behind; reduced effects are faint and fade") {
    Fixture f;
    REQUIRE(feel_flash(f.w, f.box, {Color{1, 0, 0, 1}, 0.2f, false, 1.0f}).ok());
    f.frame();
    auto c = f.w.feel().flash_of(f.box);
    REQUIRE(c);
    CHECK(c->a == 1.0f);  // square: full for the whole duration
    CHECK(c->r == 1.0f);
    for (int i = 0; i < 20; ++i) f.frame();
    CHECK_FALSE(f.w.feel().flash_of(f.box));
    CHECK_FALSE(f.w.feel().any_flash());
    CHECK(f.w.get<Sprite>(f.box)->color.r == 1.0f);  // the sprite's own colour was never written

    REQUIRE(feel_flash(f.w, f.box, {Color{1, 1, 1, 1}, 0.2f, true, 1.0f}).ok());
    f.frame();
    f.frame();
    const float a1 = f.w.feel().flash_of(f.box)->a;
    f.frame();
    CHECK(f.w.feel().flash_of(f.box)->a < a1);  // fading

    f.w.feel().reducedEffectsSetting = true;
    REQUIRE(feel_flash(f.w, f.box, {Color{1, 1, 1, 1}, 0.2f, false, 1.0f}).ok());
    CHECK(f.w.feel().flash_of(f.box)->a <= kReducedEffectsFlash);
    f.frame();
    f.frame();
    const float b1 = f.w.feel().flash_of(f.box)->a;
    f.frame();
    CHECK(f.w.feel().flash_of(f.box)->a < b1);  // the square wave became a fade
}

TEST_CASE(
    "reduce motion: shake and squash shrink to a quarter; the system value is followed until the game sets its own") {
    Fixture f;
    f.w.feel().systemReduceMotion = true;
    CHECK(f.w.feel().reduce_motion());
    CHECK(f.w.feel().reduced_effects());
    REQUIRE(feel_shake(f.w, f.cam, {0.8f}).ok());
    CHECK(f.w.feel().find(f.cam)->shake->trauma == doctest::Approx(0.8f * kReduceMotionShake));
    REQUIRE(feel_squash(f.w, f.box, {0.4f, 0.3f}).ok());
    CHECK(f.w.feel().find(f.box)->squash->amount == doctest::Approx(0.4f * kReduceMotionSquash));
    f.w.feel().reduceMotionSetting = false;  // the player says no, whatever the system says
    CHECK_FALSE(f.w.feel().reduce_motion());
    CHECK(f.w.feel().reduced_effects());  // the two switches are independent
    f.w.feel().reduceMotionSetting.reset();
    CHECK(f.w.feel().reduce_motion());
}

TEST_CASE(
    "knockback: a body-less entity slides and slows, the lock follows lockTime, clear keeps the player's choices") {
    Fixture f;
    REQUIRE(feel_knockback(f.w, f.box, {{1, 0, 0}, 10.0f, 0.2f, 5.0f}).ok());
    CHECK(f.w.feel().knocked_back(f.box));
    float x = f.w.world_position(f.box).x;
    f.frame();
    const float step1 = f.w.world_position(f.box).x - x;
    CHECK(step1 == doctest::Approx(10.0f / 60.0f).epsilon(0.01));
    x = f.w.world_position(f.box).x;
    f.frame();
    CHECK(f.w.world_position(f.box).x - x < step1);  // decaying
    for (int i = 0; i < 20; ++i) f.frame();
    CHECK_FALSE(f.w.feel().knocked_back(f.box));
    CHECK_FALSE(feel_knockback(f.w, f.box, {{0, 0, 0}}).ok());

    f.w.feel().reduceMotionSetting = true;
    REQUIRE(feel_hit_stop(f.w, {0.1f}).ok());
    f.w.clear();
    CHECK(f.w.feel().hitStops.empty());
    CHECK(f.w.feel().reduceMotionSetting == std::optional<bool>(true));
}

TEST_CASE("feel_apply_action: data in, effects out, and the mistakes name the fix") {
    Fixture f;
    CHECK(feel_apply_action(f.w, f.box, Json::parse(R"({"action":"flash","color":"#ff0000","duration":0.1})")).ok());
    CHECK(feel_apply_action(f.w, f.box, Json::parse(R"({"action":"squash","amount":0.2,"axis":"x"})")).ok());
    CHECK(feel_apply_action(f.w, f.box, Json::parse(R"({"action":"knockback","direction":[1,0]})")).ok());
    CHECK(feel_apply_action(f.w, kNullEntity, Json::parse(R"({"action":"shake","amount":0.3})"))
              .ok());  // the main camera
    CHECK(feel_apply_action(f.w, kNullEntity, Json::parse(R"({"action":"hitStop","duration":0.05})")).ok());

    auto r = feel_apply_action(f.w, f.box, Json::parse(R"({"action":"flsh"})"));
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("flash") != std::string::npos);  // did you mean
    r = feel_apply_action(f.w, f.box, Json::parse(R"({"action":"flash","duraton":0.1})"));
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("duration") != std::string::npos);
    r = feel_apply_action(f.w, f.box, Json::parse(R"({"action":"flash","duration":"long"})"));
    CHECK_FALSE(r.ok());
    r = feel_apply_action(f.w, f.box, Json::parse(R"({"action":"squash","axis":"z"})"));
    CHECK_FALSE(r.ok());
    r = feel_apply_action(f.w, f.box, Json::parse(R"({"amount":1})"));
    CHECK_FALSE(r.ok());
    // A dead target is refused, not crashed on.
    Entity gone = f.w.create("gone", "gone");
    f.w.destroy(gone);
    f.w.flush();
    CHECK_FALSE(feel_apply_action(f.w, gone, Json::parse(R"({"action":"flash"})")).ok());
}

TEST_CASE("shake without a camera is ignored, not an error: damage code does not know which scene it runs in") {
    World w;
    ensure_builtin_components();
    CHECK(feel_shake(w, kNullEntity, {0.5f}).ok());
    CHECK(feel_shake(w, kNullEntity, {0.5f}).ok());  // the second one is silent, the first said so once
    CHECK(w.feel().entities.empty());
    CHECK(w.feel().warnedNoCamera);
    CHECK(feel_apply_action(w, kNullEntity, Json::parse(R"({"action":"shake","amount":0.3})")).ok());
    // A camera that is named but dead is still the caller's mistake.
    Entity gone = w.create("gone", "gone");
    w.destroy(gone);
    w.flush();
    CHECK_FALSE(feel_shake(w, gone, {0.5f}).ok());
    w.clear();
    CHECK_FALSE(w.feel().warnedNoCamera);  // a new scene warns again
}

TEST_CASE("knockback: the default speed is 6 m/s, which is 6 times pixelsPerMeter in 2D and 6 units for a 3D entity") {
    Fixture f;
    f.w.feel().pixelsPerMeter = 100.0f;
    REQUIRE(feel_knockback(f.w, f.box, {{1, 0, 0}, std::nullopt, 0.2f, 0.0f}).ok());
    CHECK(f.w.feel().find(f.box)->knock->velocity.x == doctest::Approx(600.0f));
    Entity mesh = f.w.create("mesh", "mesh");
    f.w.add<MeshRenderer>(mesh);
    REQUIRE(feel_knockback(f.w, mesh, {{0, 0, 1}, std::nullopt, 0.2f, 0.0f}).ok());
    CHECK(f.w.feel().find(mesh)->knock->velocity.z == doctest::Approx(6.0f));
    // A speed you give is in world units, whatever the entity.
    REQUIRE(feel_knockback(f.w, f.box, {{1, 0, 0}, 40.0f, 0.2f, 0.0f}).ok());
    CHECK(f.w.feel().find(f.box)->knock->velocity.x == doctest::Approx(40.0f));
    // As data: no "speed" key is the default, a wrong type is an error.
    REQUIRE(feel_apply_action(f.w, f.box, Json::parse(R"({"action":"knockback","direction":[1,0]})")).ok());
    CHECK(f.w.feel().find(f.box)->knock->velocity.x == doctest::Approx(600.0f));
    CHECK_FALSE(
        feel_apply_action(f.w, f.box, Json::parse(R"({"action":"knockback","direction":[1,0],"speed":"fast"})")).ok());
}

TEST_CASE("gameplay never sees the pose, the pointer sees the shaken view") {
    Fixture f;
    ensure_builtin_components();
    const VisualMeasure measure;
    const Rect before = *entity_world_rect(f.w, f.box, measure);
    REQUIRE(feel_squash(f.w, f.box, {0.5f, 0.3f}).ok());
    f.frame();
    REQUIRE(f.w.feel().pose_of(f.box));
    const Rect during = *entity_world_rect(f.w, f.box, measure);  // entity.bounds(): the true rectangle
    CHECK(during.x == doctest::Approx(before.x));
    CHECK(during.w == doctest::Approx(before.w));
    CHECK(during.h == doctest::Approx(before.h));
    CHECK(visual_world_matrix(f.w, f.box).m[0] == f.w.world_matrix(f.box).m[0]);
    CHECK(drawn_visual_matrix(f.w, f.box).m[0] != f.w.world_matrix(f.box).m[0]);  // drawing does see it

    // A shaken orthographic camera: the screen point of the world origin moves with the offset and the roll, and the way back
    // lands on the same world point.
    const Vec2 design{320, 180};
    REQUIRE(feel_shake(f.w, f.cam, {1.0f, 1.0f, 25.0f, 20.0f, 30.0f}).ok());
    f.frame();
    const OrthoView v = ortho_view(f.w, design, kNullEntity, nullptr);
    const FeelPose* pose = f.w.feel().pose_of(f.cam);
    REQUIRE(pose);
    CHECK(v.position.x == doctest::Approx(pose->position.x));
    CHECK(v.roll == doctest::Approx(radians(pose->rotation.z)));
    CHECK(v.roll != 0.0f);
    const Vec3 p{30.0f, -12.0f, 0.0f};
    const Vec3 back = v.to_world(v.to_screen(p));
    CHECK(back.x == doctest::Approx(p.x).epsilon(1e-4));
    CHECK(back.y == doctest::Approx(p.y).epsilon(1e-4));
    // The roll is in the answer: without it the same point lands elsewhere.
    OrthoView flat = v;
    flat.roll = 0.0f;
    const Vec2 a = v.to_screen(p), b = flat.to_screen(p);
    CHECK((std::fabs(a.x - b.x) + std::fabs(a.y - b.y)) > 1e-3f);
}

// M91.P: without a roll the conversions skip the trigonometry; the bits must be those of the general formula
// (the view's axes turned by `roll`; the turn by 0 is cos = 1, sin = 0).
TEST_CASE("OrthoView: the conversions without a roll give the same bits as the turned formula") {
    OrthoView v;
    v.position = {12.5f, -3.25f, 0.0f};
    v.center = {160.0f, 90.0f};
    v.scale = 32.0f;
    REQUIRE(v.roll == 0.0f);
    REQUIRE(det::cos(0.0f) == 1.0f);
    REQUIRE(det::sin(0.0f) == 0.0f);
    const float xs[] = {-100.0f, -7.3f, 0.0f, 0.1f, 12.5f, 99.9f};
    for (float x : xs)
        for (float y : xs) {
            const Vec3 p{x, y, 0.0f};
            const float c = det::cos(v.roll), s = det::sin(v.roll);
            const float dx = p.x - v.position.x, dy = p.y - v.position.y;
            const Vec2 want{v.center.x + (dx * c + dy * s) * v.scale, v.center.y - (dy * c - dx * s) * v.scale};
            const Vec2 got = v.to_screen(p);
            CHECK(std::memcmp(&got, &want, sizeof(Vec2)) == 0);
            const float vx = (x - v.center.x) / v.scale, vy = -(y - v.center.y) / v.scale;
            const Vec3 wantW{v.position.x + vx * c - vy * s, v.position.y + vx * s + vy * c, 0.0f};
            const Vec3 gotW = v.to_world({x, y});
            CHECK(std::memcmp(&gotW, &wantW, sizeof(Vec3)) == 0);
        }
}

// ---- the transient screen effects (M71-C3b, fa/scene/screen_fx.h) ----

TEST_CASE("screen fx: the five actions start, are checked with teaching errors and name the fix") {
    Fixture f;
    CHECK(feel_apply_action(f.w, kNullEntity, Json::parse(R"({"action":"shockwave","screen":[0.3,0.4],"radius":0.5})"))
              .ok());
    CHECK(feel_apply_action(f.w, f.cam, Json::parse(R"({"action":"heatHaze","region":[0,0.5,1,0.5],"duration":1})"))
              .ok());
    CHECK(feel_apply_action(f.w, kNullEntity, Json::parse(R"({"action":"radialBlur","intensity":0.7,"samples":16})"))
              .ok());
    CHECK(feel_apply_action(f.w, kNullEntity, Json::parse(R"({"action":"screenFlash","color":"#ff0000"})")).ok());
    CHECK(feel_apply_action(f.w, kNullEntity, Json::parse(R"({"action":"fade","color":"#000000","direction":"out"})"))
              .ok());
    CHECK(f.w.feel().screenFx.live.size() == 5);
    // The state lists them, and a check without a world agrees with the start.
    const Json state = feel_state_json(f.w);
    REQUIRE(state.contains("screenEffects"));
    CHECK(state["screenEffects"].size() == 5);
    CHECK(feel_check_action(Json::parse(R"({"action":"shockwave","radius":0.5})")).ok());

    auto r = feel_apply_action(f.w, kNullEntity, Json::parse(R"({"action":"shockwave","radius":-1})"));
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("radius") != std::string::npos);
    r = feel_apply_action(f.w, kNullEntity, Json::parse(R"({"action":"radialBlur","samples":2})"));
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("samples") != std::string::npos);
    r = feel_apply_action(f.w, kNullEntity, Json::parse(R"({"action":"shockwave","raduis":0.5})"));
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("radius") != std::string::npos);  // did you mean
    r = feel_apply_action(f.w, kNullEntity, Json::parse(R"({"action":"fade","direction":"sideways"})"));
    CHECK_FALSE(r.ok());
    r = feel_apply_action(f.w, kNullEntity, Json::parse(R"({"action":"heatHaze","region":[0,0,1]})"));
    CHECK_FALSE(r.ok());
    r = feel_apply_action(f.w, kNullEntity, Json::parse(R"({"action":"screenFlash","duration":"long"})"));
    CHECK_FALSE(r.ok());
    // A target that is not a camera is refused, naming the fix.
    r = feel_apply_action(f.w, f.box, Json::parse(R"({"action":"shockwave"})"));
    CHECK_FALSE(r.ok());
    CHECK(f.w.feel().screenFx.live.size() == 5);  // nothing of the refused ones was started
}

TEST_CASE("screen fx: the feel clock runs them out, a hit-stop does not hold them, and they are bounded") {
    Fixture f;
    ScreenFxOptions o = screen_fx_defaults(ScreenFxKind::Flash);
    o.duration = 0.5f;
    REQUIRE(screen_fx_start(f.w, kNullEntity, o).ok());
    for (int i = 0; i < 15; ++i) f.frame();  // 0.25 s
    REQUIRE(f.w.feel().screenFx.live.size() == 1);
    CHECK(f.w.feel().screenFx.live[0].elapsed == doctest::Approx(0.25f).epsilon(0.01));
    CHECK(screen_fx_alpha(f.w.feel().screenFx.live[0]) == doctest::Approx(0.5f).epsilon(0.02));
    // A hit-stop freezes the game, not the effect: the clock is the feel clock.
    REQUIRE(feel_apply_action(f.w, kNullEntity, Json::parse(R"({"action":"hitStop","duration":0.2})")).ok());
    f.frame();
    CHECK(f.w.feel().screenFx.live[0].elapsed > 0.26f);
    for (int i = 0; i < 20; ++i) f.frame();
    CHECK(f.w.feel().screenFx.live.empty());  // over: gone by itself

    // A held fade stays until a fade in or a cancel, and a new fade replaces it instead of stacking.
    ScreenFxOptions fade = screen_fx_defaults(ScreenFxKind::Fade);
    fade.duration = 0.25f;
    REQUIRE(screen_fx_start(f.w, kNullEntity, fade).ok());
    for (int i = 0; i < 60; ++i) f.frame();
    REQUIRE(f.w.feel().screenFx.live.size() == 1);
    CHECK(screen_fx_alpha(f.w.feel().screenFx.live[0]) == doctest::Approx(1.0f));
    fade.fadeIn = true;
    REQUIRE(screen_fx_start(f.w, kNullEntity, fade).ok());
    CHECK(f.w.feel().screenFx.live.size() == 1);
    for (int i = 0; i < 30; ++i) f.frame();
    CHECK(f.w.feel().screenFx.live.empty());

    // Bounded: a thousand calls never grow the list past kMaxScreenFx, the oldest goes first.
    ScreenFxOptions w = screen_fx_defaults(ScreenFxKind::Shockwave);
    w.duration = 30.0f;
    for (int i = 0; i < 1000; ++i) {
        w.radius = 0.1f + float(i) * 0.0001f;
        REQUIRE(screen_fx_start(f.w, kNullEntity, w).ok());
    }
    REQUIRE(f.w.feel().screenFx.live.size() == kMaxScreenFx);
    CHECK(f.w.feel().screenFx.live.back().o.radius == doctest::Approx(0.1f + 999.0f * 0.0001f));
    CHECK(f.w.feel().screenFx.live.front().o.radius ==
          doctest::Approx(0.1f + (1000.0f - float(kMaxScreenFx)) * 0.0001f));
}

TEST_CASE("screen fx: cancel by camera or all, a scene clear drops them, a dead camera is refused") {
    Fixture f;
    Entity other = f.w.create("cam2", "cam2");
    f.w.add<Camera>(other);
    REQUIRE(screen_fx_start(f.w, f.cam, screen_fx_defaults(ScreenFxKind::Shockwave)).ok());
    REQUIRE(screen_fx_start(f.w, other, screen_fx_defaults(ScreenFxKind::Shockwave)).ok());
    REQUIRE(screen_fx_start(f.w, kNullEntity, screen_fx_defaults(ScreenFxKind::Flash)).ok());
    CHECK(f.w.feel().screenFx.live.size() == 3);
    feel_cancel(f.w, f.cam);  // the effects of that camera (the ones for every camera stay)
    CHECK(f.w.feel().screenFx.live.size() == 2);
    feel_cancel(f.w, kNullEntity);
    CHECK(f.w.feel().screenFx.live.empty());

    REQUIRE(screen_fx_start(f.w, kNullEntity, screen_fx_defaults(ScreenFxKind::Fade)).ok());
    f.w.feel().reduceMotionSetting = true;
    f.w.clear();
    CHECK(f.w.feel().screenFx.live.empty());  // a held fade does not outlive its scene
    CHECK(f.w.feel().reduce_motion());        // the player's choice does

    Entity gone = f.w.create("gone", "gone");
    f.w.add<Camera>(gone);
    f.w.destroy(gone);
    f.w.flush();
    CHECK_FALSE(screen_fx_start(f.w, gone, screen_fx_defaults(ScreenFxKind::Flash)).ok());
}

TEST_CASE("screen fx: the effects of a camera that is destroyed end, a held fade included") {
    Fixture f;
    Entity doomed = f.w.create("doomed", "doomed");
    f.w.add<Camera>(doomed);
    REQUIRE(screen_fx_start(f.w, doomed, screen_fx_defaults(ScreenFxKind::Fade)).ok());  // held for ever
    REQUIRE(screen_fx_start(f.w, f.cam, screen_fx_defaults(ScreenFxKind::Fade)).ok());   // another camera's
    REQUIRE(screen_fx_start(f.w, kNullEntity, screen_fx_defaults(ScreenFxKind::Flash)).ok());
    for (int i = 0; i < 60; ++i) f.frame();
    CHECK(f.w.feel().screenFx.live.size() == 2);  // the two held fades; the flash is over
    f.w.destroy(doomed);
    f.w.flush();
    f.frame();
    REQUIRE(f.w.feel().screenFx.live.size() == 1);
    CHECK(f.w.feel().screenFx.live[0].camera == f.cam);
}

TEST_CASE("screen fx: reduce motion quarters shockwave and blur, reduced effects cap and fade the flash") {
    Fixture f;
    f.w.feel().reduceMotionSetting = true;
    ScreenFxOptions o = screen_fx_defaults(ScreenFxKind::Shockwave);
    o.strength = 0.08f;
    REQUIRE(screen_fx_start(f.w, kNullEntity, o).ok());
    CHECK(f.w.feel().screenFx.live.back().o.strength == doctest::Approx(0.02f));
    o = screen_fx_defaults(ScreenFxKind::RadialBlur);
    o.intensity = 0.8f;
    REQUIRE(screen_fx_start(f.w, kNullEntity, o).ok());
    CHECK(f.w.feel().screenFx.live.back().o.intensity == doctest::Approx(0.2f));
    f.w.feel().reduceMotionSetting = false;
    f.w.feel().reducedEffectsSetting = true;
    ScreenFxOptions flash = screen_fx_defaults(ScreenFxKind::Flash);
    flash.fade = false;
    flash.strength = 1.0f;
    REQUIRE(screen_fx_start(f.w, kNullEntity, flash).ok());
    CHECK(f.w.feel().screenFx.live.back().o.strength <= 0.35f + 1e-6f);
    CHECK(f.w.feel().screenFx.live.back().o.fade);
}

// ------------------------------------------------------------------------------------------------- floating text (M105)
namespace {

Entity label(World& w, int i = 0) { return w.find_by_id("floating_text_" + std::to_string(i)); }

FloatingTextOptions ft(const char* preset, float x = 0, float y = 0) {
    FloatingTextOptions o;
    o.text = "-12";
    o.preset = preset;
    o.at = {x, y, 0};
    return o;
}

}  // namespace

TEST_CASE("floating text: rise goes up by the distance and fades out over the second half") {
    Fixture f;
    FloatingTextOptions o = ft("rise", 10, 20);
    o.distance = 50.0f;
    o.duration = 1.0f;
    o.size = 30.0f;
    o.color = Color{1, 0, 0, 1};
    REQUIRE(feel_floating_text(f.w, o).ok());
    f.frame(0.0);
    const Entity e = label(f.w);
    REQUIRE(f.w.alive(e));
    CHECK(f.w.get<Text>(e)->text == "-12");
    CHECK(f.w.get<Text>(e)->fontSize == doctest::Approx(30.0f));
    CHECK(f.w.world_position(e).y == doctest::Approx(20.0f));
    float lastY = 20.0f;
    for (int i = 0; i < 30; ++i) f.frame(1.0 / 60.0);  // 0.5 s
    CHECK(f.w.world_position(e).y > lastY);
    CHECK(f.w.world_position(e).x == doctest::Approx(10.0f));
    CHECK(f.w.get<Text>(e)->color.a == doctest::Approx(1.0f).epsilon(0.05));
    for (int i = 0; i < 15; ++i) f.frame(1.0 / 60.0);  // 0.75 s: halfway through the fade
    CHECK(f.w.get<Text>(e)->color.a == doctest::Approx(0.5f).epsilon(0.05));
    CHECK(f.w.world_position(e).y == doctest::Approx(20.0f + 50.0f * (1.0f - 0.25f * 0.25f)).epsilon(0.02));
    for (int i = 0; i < 20; ++i) f.frame(1.0 / 60.0);  // over
    CHECK_FALSE(f.w.info(e).active);                   // back in the pool, hidden
    CHECK(f.w.feel().floatingTexts.size() == 1);
}

TEST_CASE("floating text: arc is thrown to a side from the RNG, falls, and the same seed throws the same") {
    auto run = [](std::uint64_t seed) {
        Fixture f;
        f.w.rng().reseed(seed);
        FloatingTextOptions o = ft("arc");
        o.distance = 100.0f;
        REQUIRE(feel_floating_text(f.w, o).ok());
        std::vector<Vec3> path;
        f.frame(0.0);
        for (int i = 0; i < 59; ++i) {
            path.push_back(f.w.world_position(label(f.w)));
            f.frame(1.0 / 60.0);
        }
        return path;
    };
    const auto a = run(5), b = run(5);
    REQUIRE(a.size() == b.size());
    for (std::size_t i = 0; i < a.size(); ++i) CHECK(a[i] == b[i]);
    float peak = 0;
    for (const Vec3& p : a) peak = std::max(peak, p.y);
    CHECK(peak > 80.0f);              // up to about the distance
    CHECK(a.back().y < peak - 5.0f);  // and falling again
    CHECK(std::fabs(a.back().x) > 20.0f);
    bool differs = false;
    for (std::uint64_t seed = 6; seed < 12; ++seed) differs |= run(seed).back().x * a.back().x < 0.0f;
    CHECK(differs);  // another seed throws to the other side
}

TEST_CASE("floating text: critical is bigger, pops then settles, then rises") {
    Fixture f;
    FloatingTextOptions o = ft("critical");
    o.size = 20.0f;
    o.duration = 1.0f;
    REQUIRE(feel_floating_text(f.w, o).ok());
    f.frame(0.0);
    const Entity e = label(f.w);
    CHECK(f.w.get<Text>(e)->fontSize == doctest::Approx(30.0f));  // 1.5 times
    CHECK(f.w.get<Transform>(e)->scale.x == doctest::Approx(0.6f));
    for (int i = 0; i < 7; ++i) f.frame(1.0 / 60.0);  // ~0.117 s: the top of the pop
    CHECK(f.w.get<Transform>(e)->scale.x > 1.4f);
    for (int i = 0; i < 30; ++i) f.frame(1.0 / 60.0);
    CHECK(f.w.get<Transform>(e)->scale.x == doctest::Approx(1.0f));
    CHECK(f.w.world_position(e).y > 0.0f);
}

TEST_CASE("floating text: the pool is reused, never grows past the capacity, and recycles the oldest") {
    Fixture f;
    for (int i = 0; i < 3; ++i) {
        FloatingTextOptions o = ft("rise", float(i));
        o.text = std::to_string(i);
        o.capacity = 3;
        REQUIRE(feel_floating_text(f.w, o).ok());
        f.frame();
    }
    const std::size_t entities = f.w.entity_count();
    CHECK(f.w.feel().floatingTexts.size() == 3);
    FloatingTextOptions o = ft("rise", 9);
    o.text = "new";
    o.capacity = 3;
    REQUIRE(feel_floating_text(f.w, o).ok());
    f.frame();
    CHECK(f.w.entity_count() == entities);               // no entity made
    CHECK(f.w.get<Text>(label(f.w, 0))->text == "new");  // the oldest was taken
    CHECK(f.w.get<Text>(label(f.w, 1))->text == "1");
    // Expired labels come back: a second wave of three after the first ended makes no new entity either.
    for (int i = 0; i < 70; ++i) f.frame();
    for (int i = 0; i < 3; ++i) {
        FloatingTextOptions p = ft("rise");
        p.capacity = 3;
        REQUIRE(feel_floating_text(f.w, p).ok());
    }
    f.frame();
    CHECK(f.w.entity_count() == entities);
    CHECK(f.w.info(label(f.w, 2)).active);
}

TEST_CASE("floating text: time.scale 0 holds it, reduce motion turns arc and critical into a short rise") {
    {
        Fixture f;
        REQUIRE(feel_floating_text(f.w, ft("rise")).ok());
        f.frame(0.0);
        const Vec3 p = f.w.world_position(label(f.w));
        feel_update(f.w, 1.0, 0.0);  // the game clock does not advance (pause, hit-stop)
        CHECK(f.w.world_position(label(f.w)) == p);
        feel_update(f.w, 0.1, 0.1);
        CHECK(f.w.world_position(label(f.w)).y > p.y);
    }
    Fixture f;
    f.w.feel().reduceMotionSetting = true;
    f.w.rng().reseed(3);
    const auto rngBefore = f.w.rng().state();
    FloatingTextOptions o = ft("arc");
    o.duration = 2.0f;
    o.distance = 80.0f;
    REQUIRE(feel_floating_text(f.w, o).ok());
    CHECK(f.w.feel().floatingQueue.front().options.preset == "rise");
    CHECK(f.w.feel().floatingQueue.front().options.duration <= kReduceMotionFloatingSeconds);
    CHECK(f.w.feel().floatingQueue.front().options.distance == doctest::Approx(40.0f));
    CHECK(f.w.rng().state() != rngBefore);  // the arc drew its two numbers although it became a rise
    {
        Fixture g;
        g.w.rng().reseed(3);
        REQUIRE(feel_floating_text(g.w, ft("arc")).ok());
        CHECK(g.w.rng().state() == f.w.rng().state());
    }
    FloatingTextOptions c = ft("critical");
    REQUIRE(feel_floating_text(f.w, c).ok());
    f.frame(0.0);
    const Entity e = label(f.w, 1);
    CHECK(f.w.get<Transform>(e)->scale.x == doctest::Approx(1.0f));  // no pop
}

TEST_CASE(
    "floating text: screen space is a screen Text moving up (y down); errors teach; the saved scene has no pool") {
    Fixture f;
    FloatingTextOptions o = ft("rise", 100, 200);
    o.space = "screen";
    o.anchor = {0.5f, 0.0f};
    o.distance = 40.0f;
    REQUIRE(feel_floating_text(f.w, o).ok());
    f.frame(0.0);
    for (int i = 0; i < 30; ++i) f.frame();
    const Entity e = label(f.w);
    CHECK(f.w.get<Text>(e)->space == RenderSpace::Screen);
    CHECK(f.w.get<Text>(e)->anchor.x == doctest::Approx(0.5f));
    CHECK(f.w.get<Transform>(e)->position.y < 200.0f);
    const Json saved = save_scene(f.w, true);
    CHECK(save_scene(f.w, false).dump().find("floating_text") != std::string::npos);
    CHECK(saved.dump().find("floating_text") == std::string::npos);
    auto bad = feel_floating_text(f.w, ft("rize"));
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("rise") != std::string::npos);
    CHECK_FALSE(
        feel_apply_action(f.w, kNullEntity, Json::parse(R"({"action":"floatingText","text":"x","presett":"arc"})"))
            .ok());
    CHECK(feel_apply_action(
              f.w, kNullEntity,
              Json::parse(R"({"action":"floatingText","text":"+50","at":[1,2],"preset":"arc","color":"#ffcc00"})"))
              .ok());
    FloatingTextOptions none;
    CHECK_FALSE(feel_floating_text(f.w, none).ok());
}

TEST_CASE("floating text: an arc draws two numbers from the RNG in a fixed order (pinned for every compiler)") {
    Fixture f;
    f.w.rng().reseed(12345);
    REQUIRE(feel_floating_text(f.w, ft("arc")).ok());
    Rng r(12345);
    const float magnitude = r.range(0.5f, 1.0f);
    const bool left = r.chance(0.5f);
    CHECK(f.w.feel().floatingQueue.front().side == (left ? -magnitude : magnitude));
    CHECK(f.w.rng().state() == r.state());
    CHECK(f.w.feel().floatingQueue.front().side == doctest::Approx(0.664318f).epsilon(1e-4));
    CHECK(f.w.rng().state() == 12571767351769606209ull);
}

TEST_CASE("floating text: a pooled label a script destroyed or stripped of its Text is replaced, not crashed on") {
    Fixture f;
    for (int i = 0; i < 2; ++i) {
        FloatingTextOptions o = ft("rise");
        o.capacity = 2;
        REQUIRE(feel_floating_text(f.w, o).ok());
    }
    f.frame();
    f.w.destroy(label(f.w, 0));
    f.w.remove<Text>(label(f.w, 1));
    f.frame();  // the destroyed one leaves the pool
    FloatingTextOptions o = ft("rise");
    o.capacity = 2;
    o.text = "again";
    for (int i = 0; i < 3; ++i) REQUIRE(feel_floating_text(f.w, o).ok());
    f.frame();
    CHECK(f.w.feel().floatingTexts.size() <= 2);
    CHECK(f.w.get<Text>(label(f.w, 1)) != nullptr);
    CHECK(f.w.get<Text>(label(f.w, 1))->text == "again");
}

TEST_CASE("floating text: World::clear drops the queue and a full pool; shift moves live and queued labels") {
    Fixture f;
    FloatingTextOptions o = ft("rise", 100, 50);
    o.capacity = 2;
    REQUIRE(feel_floating_text(f.w, o).ok());
    f.frame(0.0);
    REQUIRE(feel_floating_text(f.w, o).ok());  // queued
    f.w.feel().shift({30, 0, 0});
    CHECK(f.w.feel().floatingTexts.front().req.options.at.x == doctest::Approx(70.0f));
    CHECK(f.w.feel().floatingQueue.front().options.at.x == doctest::Approx(70.0f));
    REQUIRE(feel_floating_text(f.w, o).ok());
    f.w.clear();
    CHECK(f.w.feel().floatingTexts.empty());
    CHECK(f.w.feel().floatingQueue.empty());
    CHECK(f.w.entity_count() == 0);
}
