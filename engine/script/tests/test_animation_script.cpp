// tween() / ease and entity.animator (the Animator component's script side).
#include <doctest.h>

#include <fstream>
#include <sstream>

#include "fa_test_paths.h"
#include "test_host.h"

using namespace fa;
using namespace fa::test;

namespace {

Json ev(TestHost& h, const std::string& code) {
    auto r = h.scripts.eval(code);
    if (!r.ok()) FAIL(r.error().to_string());
    return *r;
}
std::string ev_err(TestHost& h, const std::string& code) {
    auto r = h.scripts.eval(code);
    return r.ok() ? std::string() : r.error().message;
}
double num(TestHost& h, const std::string& code) { return ev(h, code).get<double>(); }

std::string read_all(const std::string& rel) {
    std::ifstream f(std::string(FA_REPO_ROOT) + "/" + rel, std::ios::binary);
    std::stringstream ss;
    ss << f.rdbuf();
    return ss.str();
}

}  // namespace

TEST_CASE("tween: moves plain numbers with the fixed clock, easing and completion") {
    TestHost h("tween_basic");
    REQUIRE(h.start());
    ev(h, "globalThis.o = { x: 0, y: 10 }; globalThis.done = []; globalThis.t = tween(o, { x: 10, y: 0 }, { duration: "
          "1, onComplete: () => done.push('c') });"
          "t.finished.then((v) => done.push('p:' + v));");
    h.step_frames(30);
    CHECK(num(h, "o.x") == doctest::Approx(5.0).epsilon(0.02));
    CHECK(num(h, "o.y") == doctest::Approx(5.0).epsilon(0.02));
    CHECK(num(h, "t.progress") == doctest::Approx(0.5).epsilon(0.02));
    h.step_frames(40);
    CHECK(num(h, "o.x") == 10.0);  // lands exactly on the end value
    CHECK(num(h, "o.y") == 0.0);
    CHECK(ev(h, "done.join(',')").get<std::string>() == "c,p:true");
    CHECK_FALSE(ev(h, "t.active").get<bool>());
}

TEST_CASE("tween: delay, repeat and yoyo") {
    TestHost h("tween_repeat");
    REQUIRE(h.start());
    ev(h, "globalThis.o = { x: 0 }; globalThis.t = tween(o, { x: 8 }, { duration: 0.5, delay: 0.25, repeat: 1, yoyo: "
          "true });");
    h.step_frames(9);  // 0.15 s: still waiting
    CHECK(num(h, "o.x") == 0.0);
    h.step_frames(30);  // 0.65 s: 0.4 s into the first play
    CHECK(num(h, "o.x") == doctest::Approx(6.4).epsilon(0.02));
    h.step_frames(24);  // 1.05 s: 0.8 s in = 0.3 s into the backwards play
    CHECK(num(h, "o.x") == doctest::Approx(3.2).epsilon(0.03));
    h.step_frames(30);  // over: yoyo with one repeat ends back at the start
    CHECK(num(h, "o.x") == 0.0);
    CHECK_FALSE(ev(h, "t.active").get<bool>());
}

TEST_CASE("tween: vectors and colors of components, chaining, cancel and pause with time.scale") {
    TestHost h("tween_components");
    REQUIRE(h.start());
    ev(h, "globalThis.e = world.spawn({ id: 'box', components: { Sprite: { color: [0, 0, 0, 1] } } });");
    ev(h, "tween(e.position, { x: 100, y: -50 }, { duration: 1 }); tween(e.get('Sprite'), { color: '#ff0000' }, { "
          "duration: 1 });");
    h.step_frames(30);
    CHECK(num(h, "e.position.x") == doctest::Approx(50.0).epsilon(0.02));
    CHECK(num(h, "e.get('Sprite').color.r") == doctest::Approx(0.5).epsilon(0.02));
    h.step_frames(40);
    CHECK(num(h, "e.position.y") == -50.0);
    CHECK(num(h, "e.get('Sprite').color.r") == 1.0);
    CHECK(num(h, "e.get('Sprite').color.a") == 1.0);  // channels the end value does not mention keep their value

    ev(h, "globalThis.L = []; globalThis.a = tween(e.position, { x: 0 }, { duration: 0.5, onComplete: () => "
          "L.push('a') });"
          "globalThis.b = a.next(e.position, { y: 0 }, { duration: 0.5, onComplete: () => L.push('b') });");
    h.step_frames(20);
    CHECK(num(h, "e.position.y") == -50.0);  // b has not started
    h.step_frames(20);
    CHECK(ev(h, "L.join(',')").get<std::string>() == "a");
    ev(h, "time.scale = 0");
    const double y = num(h, "e.position.y");
    h.step_frames(30);
    CHECK(num(h, "e.position.y") == y);  // paused with the game clock
    ev(h, "time.scale = 1");
    ev(h, "b.cancel()");
    h.step_frames(60);
    CHECK(ev(h, "L.join(',')").get<std::string>() == "a");  // a cancelled tween never completes
    CHECK_FALSE(ev(h, "b.active").get<bool>());
}

TEST_CASE("tween: a destroyed target ends its tween quietly; mistakes teach") {
    TestHost h("tween_errors");
    REQUIRE(h.start());
    ev(h, "globalThis.e = world.spawn({ id: 'box' }); globalThis.t = tween(e.position, { x: 10 }, { duration: 1 });");
    h.step_frames(5);
    ev(h, "e.destroy()");
    h.step_frames(5);
    CHECK_FALSE(ev(h, "t.active").get<bool>());
    CHECK(h.scripts.errors().empty());
    CHECK(ev_err(h, "tween({ x: 0 }, { x: 1 }, { ease: 'quadOutt' })").find("quadOut") != std::string::npos);
    CHECK(ev_err(h, "tween({ x: 0 }, { x: 1 }, { duration: -1 })").find("duration") != std::string::npos);
    CHECK(ev_err(h, "tween(0, 5, {})").find("onUpdate") != std::string::npos);
    ev(h, "globalThis.bad = tween({ posx: 0 }, { pos_x: 1 })");
    h.step_frames(2);  // the unknown property is reported when the tween starts
    CHECK_FALSE(h.scripts.errors().empty());
    CHECK(h.scripts.errors()[0].message.find("posx") != std::string::npos);
}

// KW/FB-0019: the scene's environment is animated with tween(world.settings, {...}); docs/ANIMATION.md's dawn recipe.
TEST_CASE("tween: world.settings moves the sky, ambient light and fog together (the dawn recipe)") {
    TestHost h("tween_settings");
    REQUIRE(h.start());
    ev(h, "world.settings.skyColor = '#05060f'; world.settings.ambientLight = [0.05, 0.05, 0.1, 1]; "
          "world.settings.fogDensity = 0.08;");
    CHECK(num(h, "world.settings.fogDensity") == doctest::Approx(0.08).epsilon(0.001));
    ev(h, "globalThis.dawn = tween(world.settings, { skyColor: '#ffb070', ambientLight: [0.6, 0.45, 0.4, 1], "
          "fogDensity: 0.01 },"
          " { duration: 1, ease: 'sineInOut' });");
    h.step_frames(30);  // halfway: sineInOut(0.5) = 0.5
    const double r05 = num(h, "world.settings.skyColor.r");
    CHECK(r05 > 0.1);
    CHECK(r05 < 0.95);
    CHECK(num(h, "world.settings.ambientLight.r") == doctest::Approx(0.325).epsilon(0.002));
    CHECK(num(h, "world.settings.fogDensity") == doctest::Approx(0.045).epsilon(0.002));
    h.step_frames(10);
    CHECK(num(h, "world.settings.skyColor.r") > r05);  // still moving
    h.step_frames(40);
    CHECK_FALSE(ev(h, "dawn.active").get<bool>());
    CHECK(num(h, "world.settings.skyColor.r") == doctest::Approx(1.0).epsilon(0.001));
    CHECK(num(h, "world.settings.skyColor.b") == doctest::Approx(0x70 / 255.0).epsilon(0.001));
    CHECK(num(h, "world.settings.ambientLight.r") == doctest::Approx(0.6).epsilon(0.001));
    CHECK(num(h, "world.settings.fogDensity") == doctest::Approx(0.01).epsilon(0.001));
    CHECK(num(h, "world.settings.horizonColor.a") == 1.0);  // fields the tween does not name stay as they were
}

TEST_CASE("ease: every easing starts at 0, ends at 1 and keeps its known shape") {
    TestHost h("ease");
    REQUIRE(h.start());
    CHECK(ev(h, "Object.keys(ease).every((k) => Math.abs(ease[k](0)) < 1e-9 && Math.abs(ease[k](1) - 1) < 1e-9)")
              .get<bool>());
    CHECK(num(h, "ease.quadOut(0.5)") == doctest::Approx(0.75));
    CHECK(num(h, "ease.quadInOut(0.25)") == doctest::Approx(0.125));
    CHECK(num(h, "ease.cubicIn(0.5)") == doctest::Approx(0.125));
    CHECK(num(h, "ease.sineInOut(0.5)") == doctest::Approx(0.5));
    CHECK(num(h, "ease.backOut(0.6)") > 1.0);  // overshoots
    CHECK(num(h, "ease.bounceOut(0.5)") == doctest::Approx(0.765625));
    CHECK(num(h, "Object.keys(ease).length") == 31);
    // The numbers form: tween(from, to, { onUpdate }).
    ev(h, "globalThis.v = []; tween(0, 100, { duration: 0.5, ease: 'quadIn', onUpdate: (x) => v.push(x) });");
    h.step_frames(40);
    CHECK(num(h, "v[v.length - 1]") == 100.0);
    CHECK(num(h, "v[14]") ==
          doctest::Approx(100.0 * 0.5 * 0.5).epsilon(0.03));  // frame 15 of 30 = half the time = a quarter of the way
}

TEST_CASE("entity.animator: play, parameters, events and a state machine from scripts") {
    TestHost h("anim_js");
    h.file("assets/models/rig.gltf", read_all("engine/render/tests/data/skinned_two_bone.gltf"));
    REQUIRE(h.start());
    ev(h, R"(globalThis.e = world.spawn({ id: 'hero', components: {
        MeshRenderer: { mesh: 'assets/models/rig.gltf' },
        Animator: { clip: 'Slide',
                    events: [{ clip: 'Bend', time: 0.5, name: 'half' }],
                    params: { speed: 0 },
                    states: { idle: { clip: 'Slide' }, run: { clip: 'Bend', onEnter: 'run_started' } },
                    transitions: [{ from: 'idle', to: 'run', when: 'speed > 1', fade: 0.1 }] } } });
        globalThis.L = [];
        world.on('half', (d, s) => L.push('half:' + d.id + ':' + s.id));
        e.animator.on('run_started', (d) => L.push('mine:' + d.state));
        world.on('anim.finished', (d) => L.push('fin:' + d.clip));)");
    h.step_frames(2);
    CHECK(ev(h, "e.animator.clips").dump() == R"(["Bend","Slide","Spline"])");
    CHECK(num(h, "e.animator.duration('Bend')") == 1.0);
    CHECK(ev(h, "e.animator.state").get<std::string>() == "idle");
    CHECK(num(h, "e.animator.time") > 0.0);
    CHECK(ev(h, "e.animator.get('speed')").get<int>() == 0);
    ev(h, "e.animator.set('speed', 3)");
    h.step_frames(2);
    CHECK(ev(h, "e.animator.state").get<std::string>() == "run");
    CHECK(ev(h, "e.animator.clip").get<std::string>() == "Bend");
    h.step_frames(70);  // more than one Bend loop at 60 steps per second
    const std::string log = ev(h, "L.join(',')").get<std::string>();
    CHECK(log.find("mine:run") != std::string::npos);
    CHECK(log.find("half:hero:hero") != std::string::npos);
    // play() with a bad clip name lists the clips; stop() returns to the bind pose.
    const std::string err = ev_err(h, "e.animator.play('Bnd')");
    CHECK(err.find("Bend") != std::string::npos);
    CHECK(ev_err(h, "e.animator.set('spead', 1)").find("speed") != std::string::npos);
    ev(h, "e.animator.play('Spline', 0)");
    CHECK(ev(h, "e.animator.clip").get<std::string>() == "Spline");
    ev(h, "e.animator.stop()");
    CHECK_FALSE(ev(h, "e.animator.playing").get<bool>());
    ev(h, "globalThis.cube = world.spawn({ id: 'cube', components: { MeshRenderer: {} } })");
    CHECK(ev_err(h, "cube.animator").find("Animator") != std::string::npos);
}

TEST_CASE("entity.animator: keyframed 2D clips, sample, layers and their errors from scripts") {
    TestHost h("anim_2d_js");
    h.file("anim/swing.anim.json", R"({"format":"factoria.anim/1","duration":1,"loop":true,
        "tracks":[{"path":"body","component":"Transform","field":"rotation.z","keys":[{"t":0,"value":0},{"t":1,"value":90}]}]})");
    h.file("anim/point.anim.json", R"({"format":"factoria.anim/1","duration":1,"loop":true,
        "tracks":[{"path":"body","component":"Transform","field":"position.x","keys":[{"t":0,"value":8}]}]})");
    REQUIRE(h.start());
    ev(h, R"(globalThis.e = world.spawn({ id: 'hero', name: 'hero', components: { Animator: {
            clips: { swing: 'anim/swing.anim.json', point: 'anim/point.anim.json' },
            layers: [{ name: 'p', clip: 'point', weight: 0 }] } } });
        globalThis.body = world.spawn({ id: 'body', name: 'body' }, { parent: e });)");
    CHECK(ev(h, "e.animator.clips").dump() == R"(["swing","point"])");
    CHECK(num(h, "e.animator.duration('swing')") == 1.0);
    ev(h, "e.animator.sample('swing', 0.5)");
    CHECK(num(h, "body.get('Transform').rotation.z") == doctest::Approx(45.0));
    CHECK_FALSE(ev(h, "e.animator.playing").get<bool>());
    ev(h, "e.animator.play('swing', 0)");
    h.step_frames(30);
    CHECK(num(h, "body.get('Transform').rotation.z") == doctest::Approx(45.0).epsilon(0.05));
    CHECK(num(h, "body.position.x") == 0.0);
    ev(h, "e.animator.setLayerWeight('p', 1)");
    h.step_frames(2);
    CHECK(num(h, "body.position.x") == 8.0);
    CHECK(ev_err(h, "e.animator.setLayerWeight('q', 1)").find("p") != std::string::npos);
    CHECK(ev_err(h, "e.animator.sample('swin', 0)").find("swing") != std::string::npos);
    CHECK(ev_err(h, "e.animator.playLayer('p', 'pointt')").find("point") != std::string::npos);
    ev(h, "e.animator.playLayer('p', 'swing', 0)");
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("entity.animator: layers of a glTF Animator from scripts: weights, one-shot clips and their errors") {
    TestHost h("anim_3d_layers_js");
    h.file("assets/models/rig.gltf", read_all("engine/render/tests/data/skinned_two_bone.gltf"));
    REQUIRE(h.start());
    ev(h, R"(globalThis.hero = world.spawn({ id: 'hero', components: { MeshRenderer: { mesh: 'assets/models/rig.gltf' },
            Animator: { clip: 'Slide', layers: [{ name: 'arms', mask: { bones: ['Tip'] } }] } } });
        globalThis.ended = 0;
        world.on('anim.finished', (d) => { if (d.layer === 'arms') ended++; });)");
    h.step_frames(1);
    ev(h, "hero.animator.playLayer('arms', 'Bend', { fade: 0, fadeOut: 0, once: true })");
    h.step_frames(90);  // past the end of Bend (1 s): the layer is empty again
    CHECK(num(h, "ended") == 1.0);
    CHECK(num(h, "hero.animator.boneTransform('Tip').rotation.z") == doctest::Approx(0.0).epsilon(0.001));
    ev(h, "hero.animator.playLayer('arms', 'Bend', 0)");
    h.step_frames(30);
    CHECK(num(h, "hero.animator.boneTransform('Tip').rotation.z") > 20.0);
    ev(h, "hero.animator.setLayerWeight('arms', 0)");
    h.step_frames(1);
    CHECK(num(h, "hero.animator.boneTransform('Tip').rotation.z") == doctest::Approx(0.0).epsilon(0.001));
    ev(h, "hero.animator.setLayerWeight('arms', 1, { fade: 1 })");
    h.step_frames(1);  // smoothed only because it was asked
    const double early = num(h, "hero.animator.boneTransform('Tip').rotation.z");
    CHECK(early < 10.0);
    CHECK(ev_err(h, "hero.animator.setLayerWeight('legs', 1)").find("arms") != std::string::npos);
    CHECK(ev_err(h, "hero.animator.playLayer('arms', 'Bnd')").find("Bend") != std::string::npos);
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("entity.animator.boneTransform and BoneAttachment from scripts, and letting go of what is held") {
    TestHost h("anim_bone_js");
    h.file("assets/models/rig.gltf", read_all("engine/render/tests/data/skinned_two_bone.gltf"));
    REQUIRE(h.start());
    ev(h, R"(globalThis.hero = world.spawn({ id: 'hero', components: { MeshRenderer: { mesh: 'assets/models/rig.gltf' },
            Animator: { clip: 'Bend', loop: false } } });
        globalThis.sword = world.spawn({ id: 'sword', components: { BoneAttachment: { bone: 'Tip', offset: [0, 1, 0] } } },
            { parent: hero });)");
    h.step_frames(90);  // past the end of Bend: the Tip stays turned 90 degrees
    CHECK(num(h, "hero.animator.boneTransform('Tip').position.y") == doctest::Approx(1.0));
    CHECK(num(h, "hero.animator.boneTransform('Tip').rotation.z") == doctest::Approx(90.0).epsilon(0.001));
    CHECK(num(h, "hero.animator.boneTransform('Tip').scale.x") == doctest::Approx(1.0));
    CHECK(num(h, "sword.worldPosition.x") == doctest::Approx(-1.0).epsilon(0.001));
    CHECK(num(h, "sword.worldPosition.y") == doctest::Approx(1.0).epsilon(0.001));
    CHECK(ev_err(h, "hero.animator.boneTransform('Tpi')").find("Tip") != std::string::npos);

    // The two lines of the docs, on a child of the character and on a thing that names it with `target` (no parent).
    ev(h, R"(globalThis.ring = world.spawn({ id: 'ring', components: { BoneAttachment: { target: 'hero', bone: 'Tip',
            offset: [0, 2, 0], rotation: [0, 0, 45], scale: [3, 1, 1] } } });
        for (const held of [sword, ring]) {  // a child along each axis: where they are tells the turn and size of the thing
            world.spawn({ id: held.id + '_x', components: { Transform: { position: [1, 0, 0] } } }, { parent: held });
            world.spawn({ id: held.id + '_y', components: { Transform: { position: [0, 1, 0] } } }, { parent: held });
        })");
    h.step_frames(2);
    for (const char* name : {"sword", "ring"}) {
        INFO(name);
        const std::string e = name;
        const auto world_place = [&] {
            return ev(h,
                      "['" + e + "', '" + e + "_x', '" + e +
                          "_y'].flatMap((id) => { const p = world.find(id).worldPosition; return [p.x, p.y, p.z]; })");
        };
        const Json held = world_place();
        const double turn = e == "sword" ? 90.0 : 135.0, size = e == "sword" ? 1.0 : 3.0;
        ev(h, e + ".get('BoneAttachment').enabled = false; " + e + ".setParent(null, true);");
        h.step_frames(2);
        const Json loose = world_place();
        REQUIRE(loose.size() == held.size());
        for (std::size_t i = 0; i < held.size(); ++i)
            CHECK(loose[i].get<double>() == doctest::Approx(held[i].get<double>()).epsilon(0.001));
        CHECK(num(h, e + ".get('Transform').rotation.z") == doctest::Approx(turn).epsilon(0.001));
        CHECK(num(h, e + ".get('Transform').scale.x") == doctest::Approx(size).epsilon(0.001));
    }
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("entity.animator.aim: the two parameters of an aim offset from a world point, limited and smoothed") {
    TestHost h("anim_aim_js");
    h.file("assets/models/rig.gltf", read_all("engine/render/tests/data/skinned_two_bone.gltf"));
    REQUIRE(h.start());
    ev(h, R"(globalThis.hero = world.spawn({ id: 'hero', components: { MeshRenderer: { mesh: 'assets/models/rig.gltf' },
            Animator: { clip: 'Slide', params: { aimYaw: 0, aimPitch: 0 } } } });
        globalThis.at = (x, y, z, o) => hero.animator.aim({ x, y, z }, { from: 'Tip', speed: 0, ...o });
        globalThis.tip = hero.animator.boneTransform('Tip').position;)");
    h.step_frames(1);
    const double up = num(h, "tip.y");
    ev(h, "globalThis.y = " + std::to_string(up));
    CHECK(num(h, "at(5, y, 5).yaw") == doctest::Approx(45.0).epsilon(0.001));
    CHECK(num(h, "hero.animator.get('aimYaw')") == doctest::Approx(45.0).epsilon(0.001));
    CHECK(num(h, "hero.animator.get('aimPitch')") == doctest::Approx(0.0).epsilon(0.001));
    CHECK(num(h, "at(0, y + 5, 5).pitch") == doctest::Approx(45.0).epsilon(0.001));
    CHECK(num(h, "at(-5, y, 0).yaw") == doctest::Approx(-90.0).epsilon(0.001));
    CHECK(num(h, "at(0, y + 50, 1).pitch") == 60.0);  // the default limit
    CHECK(num(h, "at(5, y, 5, { yaw: [-10, 20] }).yaw") == 20.0);
    // Right behind, it stays on the side it is turned to instead of swinging across.
    CHECK(num(h, "at(-0.01, y, -5).yaw") == 90.0);
    ev(h, "hero.animator.set('aimYaw', -20)");
    CHECK(num(h, "at(0.01, y, -5).yaw") == -90.0);
    // Behind but clearly to one side (140 degrees), it turns to the side the point is on.
    ev(h, "hero.animator.set('aimYaw', -5)");
    CHECK(num(h, "at(6.43, y, -7.66).yaw") == 90.0);
    ev(h, "hero.animator.set('aimYaw', 5)");
    CHECK(num(h, "at(-6.43, y, -7.66).yaw") == -90.0);
    // One fixed step of `speed` degrees per second a call.
    ev(h, "hero.animator.set('aimYaw', 0)");
    CHECK(num(h, "at(5, y, 5, { speed: 60 }).yaw") == doctest::Approx(1.0).epsilon(0.001));
    CHECK(num(h, "at(5, y, 5, { speed: 60 }).yaw") == doctest::Approx(2.0).epsilon(0.001));
    // The angles are in the character's own frame.
    ev(h, "hero.get('Transform').rotation.y = 90");
    CHECK(num(h, "at(5, y, 0).yaw") == doctest::Approx(0.0).epsilon(0.001));
    CHECK(ev_err(h, "at(1, 1, 1, { yawn: 5 })").find("yaw") != std::string::npos);
    CHECK(ev_err(h, "at(1, 1, 1, { from: 'Tipp' })").find("Tip") != std::string::npos);
    CHECK(ev_err(h, "at(1, 1, 1, { params: ['aimYaw', 'aimPich'] })").find("aimPich") != std::string::npos);
    CHECK(ev_err(h, "at(1, 1, 1, { speed: -1 })").find("speed") != std::string::npos);
    CHECK(ev_err(h, "hero.animator.aim(3)").find("point") != std::string::npos);
    CHECK(h.scripts.errors().empty());
}
