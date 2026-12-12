// Morph target weights animated by clips (M108): glTF weight channels, sampling, cross-fades, the Animator writing MorphWeights,
// and the `weights` channel of 3D clip files. The glTF fixtures are tiny .glb files built here.
#include <doctest.h>

#include <cmath>
#include <cstring>
#include <filesystem>
#include <functional>
#include <string>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/anim3d_gltf.h"
#include "fa/scene/animation.h"
#include "fa/scene/serialize.h"

using namespace fa;

namespace {

struct Glb {
    std::vector<std::uint8_t> bin;
    Json accessors = Json::array(), views = Json::array();

    int floats(const std::vector<float>& v, std::size_t comps, const char* type) {
        while (bin.size() % 4) bin.push_back(0);
        views.push_back({{"buffer", 0}, {"byteOffset", bin.size()}, {"byteLength", v.size() * 4}});
        const auto* p = reinterpret_cast<const std::uint8_t*>(v.data());
        bin.insert(bin.end(), p, p + v.size() * 4);
        accessors.push_back(
            {{"bufferView", views.size() - 1}, {"componentType", 5126}, {"count", v.size() / comps}, {"type", type}});
        return int(accessors.size()) - 1;
    }
    std::vector<std::uint8_t> build(Json doc) const {
        doc["asset"] = {{"version", "2.0"}};
        doc["accessors"] = accessors;
        doc["bufferViews"] = views;
        doc["buffers"] = Json::array({Json{{"byteLength", (bin.size() + 3) & ~std::size_t(3)}}});
        std::string js = doc.dump();
        while (js.size() % 4) js += ' ';
        std::vector<std::uint8_t> bytes2 = bin;
        while (bytes2.size() % 4) bytes2.push_back(0);
        auto u32 = [](std::vector<std::uint8_t>& o, std::uint32_t v) {
            for (int i = 0; i < 4; ++i) o.push_back(std::uint8_t(v >> (8 * i)));
        };
        std::vector<std::uint8_t> out;
        u32(out, 0x46546C67);
        u32(out, 2);
        u32(out, std::uint32_t(12 + 8 + js.size() + 8 + bytes2.size()));
        u32(out, std::uint32_t(js.size()));
        u32(out, 0x4E4F534A);
        out.insert(out.end(), js.begin(), js.end());
        u32(out, std::uint32_t(bytes2.size()));
        u32(out, 0x004E4942);
        out.insert(out.end(), bytes2.begin(), bytes2.end());
        return out;
    }
};

Json new_anim(const char* name) {
    return Json{{"name", name}, {"samplers", Json::array()}, {"channels", Json::array()}};
}

void add_sampler(Glb& g, Json& anim, int node, const char* path, const char* interp, const std::vector<float>& times,
                 const std::vector<float>& values, std::size_t comps, const char* type) {
    const int in = g.floats(times, 1, "SCALAR");
    const int out = g.floats(values, comps, type);
    anim["samplers"].push_back({{"input", in}, {"output", out}, {"interpolation", interp}});
    anim["channels"].push_back(
        {{"sampler", anim["samplers"].size() - 1}, {"target", {{"node", node}, {"path", path}}}});
}
void add_weights(Glb& g, Json& anim, int node, const char* interp, const std::vector<float>& times,
                 const std::vector<float>& values) {
    add_sampler(g, anim, node, "weights", interp, times, values, 1, "SCALAR");
}
void add_rotation(Glb& g, Json& anim, int node) {
    add_sampler(g, anim, node, "rotation", "LINEAR", {0, 1}, {0, 0, 0, 1, 0, 0, 0.70710678f, 0.70710678f}, 4, "VEC4");
}

// Node 0 "Root" (parent of 1), node 1 "Face": a triangle mesh with two morph targets "smile" and "blink" (when `named`).
std::vector<std::uint8_t> face_glb(const std::vector<Json>& animations, bool named = true,
                                   const std::function<void(Glb&, std::vector<Json>&)>& more = {}) {
    Glb g;
    const int pos = g.floats({1, 0, 0, 0, 1, 0, 0, 0, 0}, 3, "VEC3");
    const int d0 = g.floats({0, 0, 1, 0, 0, 1, 0, 0, 1}, 3, "VEC3");
    const int d1 = g.floats({0, 1, 0, 0, 1, 0, 0, 1, 0}, 3, "VEC3");
    Json mesh = {{"primitives",
                  Json::array({Json{{"attributes", {{"POSITION", pos}}},
                                    {"targets", Json::array({Json{{"POSITION", d0}}, Json{{"POSITION", d1}}})}}})}};
    if (named) mesh["extras"] = {{"targetNames", Json::array({"smile", "blink"})}};
    Json doc;
    doc["meshes"] = Json::array({mesh});
    doc["nodes"] =
        Json::array({Json{{"name", "Root"}, {"children", Json::array({1})}}, Json{{"name", "Face"}, {"mesh", 0}}});
    doc["scenes"] = Json::array({Json{{"nodes", Json::array({0})}}});
    std::vector<Json> anims = animations;
    if (more) more(g, anims);
    doc["animations"] = Json::array();
    for (const Json& a : anims) doc["animations"].push_back(a);
    return g.build(doc);
}

SkeletonAsset parse(const std::vector<std::uint8_t>& glb) {
    auto r = parse_skeleton(glb, "face.glb");
    const std::string err = r.ok() ? std::string() : r.error().to_string();
    INFO(err);
    REQUIRE(r.ok());
    return std::move(*r);
}

float w(const Pose& p, const char* name) {
    const float* v = p.find_weight(name);
    return v ? *v : -99.0f;
}

}  // namespace

TEST_CASE("morph weights: LINEAR, STEP and CUBICSPLINE channels are parsed and sampled per target") {
    Json lin = new_anim("Lin"), stp = new_anim("Step"), cub = new_anim("Cubic");
    const std::vector<std::uint8_t> glb = face_glb({}, true, [&](Glb& g, std::vector<Json>& anims) {
        add_weights(g, lin, 1, "LINEAR", {0, 1}, {0, 1, 1, 0.5f});  // smile 0 -> 1, blink 1 -> 0.5
        add_weights(g, stp, 1, "STEP", {0, 1}, {0, 0, 1, 1});
        // CUBICSPLINE: per key (smile, blink) in tangent, value, out tangent; zero tangents: a smooth step of smile from 0 to 1.
        add_weights(g, cub, 1, "CUBICSPLINE", {0, 1}, {0, 0, 0, 1, 0, 0, 0, 0, 1, 1, 0, 0});
        anims = {lin, stp, cub};
    });
    const SkeletonAsset sk = parse(glb);
    REQUIRE(sk.clips.size() == 3);
    const AnimChannel& c = sk.clips[0].channels[0];
    CHECK(c.path == AnimPath::Weights);
    CHECK(c.width == 2);
    REQUIRE(c.targetNames.size() == 2);
    CHECK(c.targetNames[0] == "smile");
    CHECK(c.targetNames[1] == "blink");
    CHECK(sk.clips[0].duration == doctest::Approx(1.0f));
    // No rigid skin is made for a node that only has weight channels.
    CHECK(sk.skins.empty());

    Pose p = rest_pose(sk);
    sample_clip(sk, sk.clips[0], 0.5f, p);
    CHECK(w(p, "smile") == doctest::Approx(0.5f));
    CHECK(w(p, "blink") == doctest::Approx(0.75f));
    Pose s = rest_pose(sk);
    sample_clip(sk, sk.clips[1], 0.5f, s);
    CHECK(w(s, "smile") == doctest::Approx(0.0f));
    CHECK(w(s, "blink") == doctest::Approx(0.0f));
    sample_clip(sk, sk.clips[1], 1.0f, s);
    CHECK(w(s, "smile") == doctest::Approx(1.0f));
    Pose q = rest_pose(sk);
    sample_clip(sk, sk.clips[2], 0.5f, q);
    CHECK(w(q, "smile") == doctest::Approx(0.5f));  // the Hermite curve with zero tangents is 0.5 halfway
    sample_clip(sk, sk.clips[2], 0.25f, q);
    CHECK(w(q, "smile") == doctest::Approx(0.15625f));  // 3t^2 - 2t^3 at t = 0.25
    CHECK(w(q, "blink") == doctest::Approx(1.0f));
}

TEST_CASE("morph weights: CUBICSPLINE tangents are scaled by the time between the keys") {
    Json cub = new_anim("Cubic");
    const std::vector<std::uint8_t> glb = face_glb({}, true, [&](Glb& g, std::vector<Json>& anims) {
        // Keys at 0 and 2 s. Per key: in tangent, value, out tangent, each (smile, blink).
        // Key 0: in (0,0) value (0,0) out (1,0). Key 1: in (0,1) value (0,0) out (0,0).
        add_weights(g, cub, 1, "CUBICSPLINE", {0, 2}, {0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0});
        anims = {cub};
    });
    const SkeletonAsset sk = parse(glb);
    REQUIRE(sk.clips.size() == 1);
    CHECK(sk.clips[0].duration == doctest::Approx(2.0f));
    Pose p = rest_pose(sk);
    // Hermite: p(s) = h10 * span * m0 + h11 * span * m1 with span 2 and s = t / 2. At s = 0.5: h10 = 0.125, h11 = -0.125.
    sample_clip(sk, sk.clips[0], 1.0f, p);
    CHECK(w(p, "smile") == doctest::Approx(0.25f));   // 0.125 * 2 * 1: an unscaled tangent would give 0.125
    CHECK(w(p, "blink") == doctest::Approx(-0.25f));  // -0.125 * 2 * 1
    // At s = 0.25: h10 = 0.140625, h11 = -0.046875.
    sample_clip(sk, sk.clips[0], 0.5f, p);
    CHECK(w(p, "smile") == doctest::Approx(0.28125f));
    CHECK(w(p, "blink") == doctest::Approx(-0.09375f));
    // The keys themselves give their values.
    sample_clip(sk, sk.clips[0], 0.0f, p);
    CHECK(w(p, "smile") == doctest::Approx(0.0f));
    sample_clip(sk, sk.clips[0], 2.0f, p);
    CHECK(w(p, "blink") == doctest::Approx(0.0f));
}

TEST_CASE("morph weights: a skeleton node says how many morph targets its mesh has") {
    const SkeletonAsset sk = parse(face_glb({}));
    REQUIRE(sk.nodes.size() == 2);
    const int root = sk.find_node("Root"), face = sk.find_node("Face");
    REQUIRE(root >= 0);
    REQUIRE(face >= 0);
    CHECK(sk.nodes[std::size_t(root)].morphTargets == 0);
    CHECK(sk.nodes[std::size_t(face)].morphTargets == 2);
}

TEST_CASE("morph weights: unnamed targets are target<i>") {
    Json a = new_anim("Unnamed");
    const std::vector<std::uint8_t> glb = face_glb({}, false, [&](Glb& g, std::vector<Json>& anims) {
        add_weights(g, a, 1, "LINEAR", {0, 1}, {0, 0, 1, 1});
        anims = {a};
    });
    const SkeletonAsset sk = parse(glb);
    REQUIRE(sk.clips.size() == 1);
    CHECK(sk.clips[0].channels[0].targetNames[0] == "target0");
    CHECK(sk.clips[0].channels[0].targetNames[1] == "target1");
}

TEST_CASE("morph weights: blend_poses blends driven targets and fades a target only one pose drives") {
    SkeletonAsset sk;
    sk.nodes.resize(1);
    Pose a = rest_pose(sk), b = rest_pose(sk);
    a.set_weight("smile", 1.0f);
    a.set_weight("blink", 1.0f);
    b.set_weight("smile", 0.0f);
    b.set_weight("jaw", 1.0f);
    const Pose r = blend_poses(a, b, 0.25f);
    CHECK(w(r, "smile") == doctest::Approx(0.75f));
    CHECK(w(r, "blink") == doctest::Approx(0.75f));  // only a: fades out
    CHECK(w(r, "jaw") == doctest::Approx(0.25f));    // only b: fades in
    CHECK(r.weights.size() == 3);
    const Pose again = blend_poses(a, b, 0.25f);
    CHECK(again.weights == r.weights);  // bit for bit
}

TEST_CASE(
    "morph weights: the Animator writes MorphWeights, adds it once, blends a cross-fade and keeps untouched targets") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Json face = new_anim("Face"), both = new_anim("Both"), none = new_anim("None");
    const std::vector<std::uint8_t> glb = face_glb({}, true, [&](Glb& g, std::vector<Json>& anims) {
        add_rotation(g, face, 0);
        add_weights(g, face, 1, "LINEAR", {0, 1}, {1, 0, 1, 0});  // smile stays 1, blink 0
        add_rotation(g, both, 0);
        add_weights(g, both, 1, "LINEAR", {0, 1}, {0, 0, 0, 0});  // smile 0, blink 0
        add_rotation(g, none, 0);
        anims = {face, both, none};
    });
    const std::filesystem::path dir = fa::fs::make_temp_dir_until_exit("fa_morph_animation_test").value();
    std::filesystem::create_directories(dir);
    const std::filesystem::path old = fs::project_root();
    fs::set_project_root(dir);
    ensure_builtin_components();
    REQUIRE(fs::write_bytes("face.glb", glb.data(), glb.size()).ok());
    {
        World world;
        Entity e = world.create("hero", "hero");
        world.add<MeshRenderer>(e).mesh = "face.glb";
        Animator& a = world.add<Animator>(e);
        a.clip = "None";  // a clip with no weight tracks: nothing is added
        update_animators(world, 0.0f);
        CHECK(world.get<MorphWeights>(e) == nullptr);
        // The game sets a weight; a clip that does not drive it leaves it alone.
        MorphWeights& mw = world.add<MorphWeights>(e);
        morph_set_weight(mw, "blink", 0.4f);
        update_animators(world, 0.1f);
        CHECK(morph_weight(*world.get<MorphWeights>(e), "blink") == doctest::Approx(0.4f));
        // A clip with weight tracks drives smile (and blink) by name; the component is the one that is there.
        REQUIRE(animator_play(world, e, "Face", 0.0f).ok());
        update_animators(world, 0.1f);
        MorphWeights* m = world.get<MorphWeights>(e);
        REQUIRE(m);
        CHECK(morph_weight(*m, "smile") == doctest::Approx(1.0f));
        CHECK(morph_weight(*m, "blink") == doctest::Approx(0.0f));
        // A cross-fade to a clip that drives smile to 0: halfway through the fade smile is between.
        REQUIRE(animator_play(world, e, "Both", 1.0f).ok());
        update_animators(world, 0.5f);
        const float mid = morph_weight(*world.get<MorphWeights>(e), "smile");
        CHECK(mid > 0.05f);
        CHECK(mid < 0.95f);
        // A script that puts NaN in the animator's weights cannot poison the component: a non-finite weight is written as 0.
        a.rt.pose.set_weight("smile", std::nanf(""));
        write_morph_weights(world, e, a);
        CHECK(morph_weight(*world.get<MorphWeights>(e), "smile") == 0.0f);
    }
    {
        // A fresh entity: the component is added the first time a playing clip has weight tracks.
        World world;
        Entity e = world.create("hero", "hero");
        world.add<MeshRenderer>(e).mesh = "face.glb";
        world.add<Animator>(e).clip = "Face";
        update_animators(world, 0.0f);
        MorphWeights* m = world.get<MorphWeights>(e);
        REQUIRE(m);
        CHECK(m->names.size() == 2);
        CHECK(morph_weight(*m, "smile") == doctest::Approx(1.0f));
    }
    fs::set_project_root(old);
    std::filesystem::remove_all(dir);
}

TEST_CASE("morph weights: sampling twice gives the same weights bit for bit") {
    Json a = new_anim("A");
    const std::vector<std::uint8_t> glb = face_glb({}, true, [&](Glb& g, std::vector<Json>& anims) {
        add_weights(g, a, 1, "LINEAR", {0, 0.37f, 1}, {0.1f, 0.9f, 0.33f, 0.2f, 0.7f, 0.05f});
        anims = {a};
    });
    const SkeletonAsset sk = parse(glb);
    Pose p1 = rest_pose(sk), p2 = rest_pose(sk);
    sample_clip(sk, sk.clips[0], 0.61f, p1);
    sample_clip(sk, sk.clips[0], 0.61f, p2);
    CHECK(p1.weights == p2.weights);
}

TEST_CASE("anim3d: a weights track round-trips through JSON and writes weights when sampled") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    const Json doc = Json::parse(R"({
        "format": "factoria.anim3d/1", "duration": 1, "loop": false,
        "tracks": [
            {"bone": "Face", "channel": "weights", "target": "smile",
             "keys": [{"t": 0, "value": 0}, {"t": 1, "value": 1}]},
            {"bone": "Face", "channel": "weights", "target": "blink",
             "keys": [{"t": 0, "value": 1, "interp": "step"}, {"t": 1, "value": 0}]}
        ]})");
    std::vector<ClipIssue> issues;
    auto clip = parse_anim3d(doc, "face.anim.json", &issues);
    INFO((clip.ok() ? std::string() : clip.error().to_string()));
    REQUIRE(clip.ok());
    REQUIRE((*clip)->tracks.size() == 2);
    CHECK((*clip)->tracks[0].channel == Anim3DChannel::Weights);
    CHECK((*clip)->tracks[0].target == "smile");
    const Json back = anim3d_to_json(**clip);
    CHECK(back["tracks"][0]["channel"] == "weights");
    CHECK(back["tracks"][0]["target"] == "smile");
    CHECK(back["tracks"][0]["keys"][1]["value"] == 1);
    auto again = parse_anim3d(back, "face.anim.json");
    REQUIRE(again.ok());
    CHECK(anim3d_to_json(**again) == back);

    SkeletonAsset sk = parse(face_glb({}));
    const Anim3DBinding bind = bind_anim3d(**clip, sk);
    CHECK(bind.node[0] == 1);
    Pose p = rest_pose(sk);
    sample_anim3d(**clip, bind, sk, 0.25f, p);
    CHECK(w(p, "smile") == doctest::Approx(0.25f));
    CHECK(w(p, "blink") == doctest::Approx(1.0f));  // step holds
    // As a glTF-style clip (what the Animator plays): the same weights.
    const AnimClip ac = anim3d_to_anim_clip(**clip, bind, sk, "face");
    REQUIRE(ac.channels.size() == 2);
    CHECK(ac.channels[0].path == AnimPath::Weights);
    CHECK(ac.channels[0].targetNames[0] == "smile");
    Pose p2 = rest_pose(sk);
    sample_clip(sk, ac, 0.25f, p2);
    CHECK(w(p2, "smile") == doctest::Approx(0.25f));
    CHECK(w(p2, "blink") == doctest::Approx(1.0f));
}

TEST_CASE("anim3d: a weights track names its target and a target names only weights tracks") {
    auto parse_tracks = [](const char* tracks) {
        Json doc =
            Json::parse(std::string(R"({"format": "factoria.anim3d/1", "duration": 1, "tracks": )") + tracks + "}");
        std::vector<ClipIssue> issues;
        auto r = parse_anim3d(doc, "x.anim.json", &issues);
        return r.ok() ? std::string() : r.error().to_string();
    };
    const std::string noTarget =
        parse_tracks(R"([{"bone": "Face", "channel": "weights", "keys": [{"t": 0, "value": 0}]}])");
    CHECK(noTarget.find("/tracks/0/target") != std::string::npos);
    const std::string stray = parse_tracks(
        R"([{"bone": "root", "channel": "rotation", "target": "x", "keys": [{"t": 0, "value": [0,0,0]}]}])");
    CHECK(stray.find("/tracks/0/target") != std::string::npos);
    const std::string array =
        parse_tracks(R"([{"bone": "Face", "channel": "weights", "target": "a", "keys": [{"t": 0, "value": [0]}]}])");
    CHECK(array.find("/tracks/0/keys/0/value") != std::string::npos);
    const std::string dup = parse_tracks(
        R"([{"bone": "Face", "channel": "weights", "target": "a", "keys": [{"t": 0, "value": 0}]},
            {"bone": "Face", "channel": "weights", "target": "a", "keys": [{"t": 0, "value": 0}]}])");
    CHECK(dup.find("already driven") != std::string::npos);
    // Two targets on one node are not a duplicate.
    CHECK(parse_tracks(R"([{"bone": "Face", "channel": "weights", "target": "a", "keys": [{"t": 0, "value": 0}]},
                           {"bone": "Face", "channel": "weights", "target": "b", "keys": [{"t": 0, "value": 0}]}])")
              .empty());
}

TEST_CASE("anim3d_from_gltf: weight channels become one weights track per target on the mesh node") {
    Json a = new_anim("Talk");
    const std::vector<std::uint8_t> glb = face_glb({}, true, [&](Glb& g, std::vector<Json>& anims) {
        add_weights(g, a, 1, "LINEAR", {0, 1}, {0, 1, 1, 0});
        add_rotation(g, a, 0);
        anims = {a};
    });
    SkeletonAsset sk = parse(glb);
    Rig3D rig;  // no bones: the rotation of the root is skipped, the weights tracks are not bones and stay
    rig.skeleton = &sk;
    auto made = anim3d_from_gltf(sk, rig, "Talk");
    INFO((made.ok() ? std::string() : made.error().to_string()));
    REQUIRE(made.ok());
    REQUIRE(made->clip.tracks.size() == 2);
    CHECK(made->clip.tracks[0].channel == Anim3DChannel::Weights);
    CHECK(made->clip.tracks[0].bone == "Face");
    CHECK(made->clip.tracks[0].target == "smile");
    CHECK(made->clip.tracks[1].target == "blink");
    CHECK(made->clip.tracks[0].keys[1].value[0] == doctest::Approx(1.0f));
    CHECK(made->clip.tracks[1].keys[1].value[0] == doctest::Approx(0.0f));
}

TEST_CASE("morph weights: a target that no clip drives any more goes to 0 once, then the game owns it") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Json face = new_anim("Face"), none = new_anim("None"), once = new_anim("Once");
    const std::vector<std::uint8_t> glb = face_glb({}, true, [&](Glb& g, std::vector<Json>& anims) {
        add_rotation(g, face, 0);
        add_weights(g, face, 1, "LINEAR", {0, 1}, {1, 1, 1, 1});  // smile 1, blink 1
        add_rotation(g, none, 0);
        add_rotation(g, once, 0);
        add_weights(g, once, 1, "LINEAR", {0, 0.5f}, {0.5f, 0, 0.5f, 0});
        anims = {face, none, once};
    });
    const std::filesystem::path dir = fa::fs::make_temp_dir_until_exit("fa_morph_release_test").value();
    std::filesystem::create_directories(dir);
    const std::filesystem::path old = fs::project_root();
    fs::set_project_root(dir);
    ensure_builtin_components();
    REQUIRE(fs::write_bytes("face.glb", glb.data(), glb.size()).ok());
    auto smile = [](World& world, Entity e) { return morph_weight(*world.get<MorphWeights>(e), "smile"); };
    auto fresh = [&](World& world, const char* clip) {
        Entity e = world.create("hero", "hero");
        world.add<MeshRenderer>(e).mesh = "face.glb";
        world.add<Animator>(e).clip = clip;
        update_animators(world, 0.0f);
        return e;
    };
    {  // a cross-fade to a clip that does not drive smile: 0 once it ends, and then the game's value stays
        World world;
        const Entity e = fresh(world, "Face");
        CHECK(smile(world, e) == doctest::Approx(1.0f));
        REQUIRE(animator_play(world, e, "None", 0.2f).ok());
        for (int i = 0; i < 30; ++i) update_animators(world, 1.0f / 60.0f);
        CHECK(smile(world, e) == 0.0f);
        morph_set_weight(*world.get<MorphWeights>(e), "smile", 0.7f);
        update_animators(world, 0.1f);
        CHECK(smile(world, e) == doctest::Approx(0.7f));
    }
    {  // another clip with no fade
        World world;
        const Entity e = fresh(world, "Face");
        REQUIRE(animator_play(world, e, "None", 0.0f).ok());
        update_animators(world, 0.1f);
        CHECK(smile(world, e) == 0.0f);
    }
    {  // stop
        World world;
        const Entity e = fresh(world, "Face");
        REQUIRE(animator_stop(world, e).ok());
        CHECK(smile(world, e) == 0.0f);
    }
    {  // a clip that does not loop holds its last key
        World world;
        Entity e = world.create("hero", "hero");
        world.add<MeshRenderer>(e).mesh = "face.glb";
        Animator& an = world.add<Animator>(e);
        an.clip = "Once";
        an.loop = false;
        update_animators(world, 0.0f);
        for (int i = 0; i < 70; ++i) update_animators(world, 1.0f / 60.0f);
        CHECK(smile(world, e) == doctest::Approx(0.5f));
        CHECK_FALSE(world.get<Animator>(e)->playing);
    }
    {  // the game removed MorphWeights: a release has nothing to write into and does not add the component back
        World world;
        const Entity e = fresh(world, "Face");
        REQUIRE(world.get<MorphWeights>(e) != nullptr);
        world.remove<MorphWeights>(e);
        REQUIRE(animator_play(world, e, "None", 0.0f).ok());
        update_animators(world, 0.1f);
        CHECK(world.get<MorphWeights>(e) == nullptr);
        REQUIRE(animator_stop(world, e).ok());
        CHECK(world.get<MorphWeights>(e) == nullptr);
        // A clip that drives weights again adds it back, as for any entity without one.
        REQUIRE(animator_play(world, e, "Face", 0.0f).ok());
        update_animators(world, 0.1f);
        REQUIRE(world.get<MorphWeights>(e) != nullptr);
        CHECK(smile(world, e) == doctest::Approx(1.0f));
    }
    {  // a clip that drives a released target again takes it back, and releases it again
        World world;
        const Entity e = fresh(world, "Face");
        REQUIRE(animator_play(world, e, "None", 0.0f).ok());
        update_animators(world, 0.1f);
        CHECK(smile(world, e) == 0.0f);  // released
        morph_set_weight(*world.get<MorphWeights>(e), "smile", 0.7f);
        update_animators(world, 0.1f);
        CHECK(smile(world, e) == doctest::Approx(0.7f));  // the game owns it
        REQUIRE(animator_play(world, e, "Face", 0.0f).ok());
        update_animators(world, 0.1f);
        CHECK(smile(world, e) == doctest::Approx(1.0f));  // the clip drives it again
        morph_set_weight(*world.get<MorphWeights>(e), "smile", 0.3f);
        update_animators(world, 0.1f);
        CHECK(smile(world, e) == doctest::Approx(1.0f));  // and overwrites the game's value every step
        REQUIRE(animator_play(world, e, "None", 0.0f).ok());
        update_animators(world, 0.1f);
        CHECK(smile(world, e) == 0.0f);  // released once more
        morph_set_weight(*world.get<MorphWeights>(e), "smile", 0.4f);
        update_animators(world, 0.1f);
        CHECK(smile(world, e) == doctest::Approx(0.4f));
    }
    fs::set_project_root(old);
    std::filesystem::remove_all(dir);
}

TEST_CASE(
    "anim3d: a weights track passes the rig check on any node of the model and names the nodes when it is wrong") {
    Json a = new_anim("Talk");
    const std::vector<std::uint8_t> glb = face_glb({}, true, [&](Glb& g, std::vector<Json>& anims) {
        add_weights(g, a, 1, "LINEAR", {0, 1}, {0, 1, 1, 0});
        anims = {a};
    });
    const SkeletonAsset sk = parse(glb);
    Rig3D rig;
    rig.skeleton = &sk;
    Anim3DClip clip;
    clip.duration = 1.0f;
    Anim3DTrack t;
    t.bone = "Face";
    t.channel = Anim3DChannel::Weights;
    t.target = "smile";
    ClipKey k0, k1;
    k1.t = 1.0f;
    k1.value = {1, 0, 0, 0};
    t.keys = {k0, k1};
    clip.tracks.push_back(t);
    CHECK(check_anim3d_rig(clip, rig).empty());
    clip.tracks[0].bone = "Fce";
    const auto issues = check_anim3d_rig(clip, rig);
    REQUIRE(issues.size() == 1);
    CHECK(issues[0].pointer == "/tracks/0/bone");
    CHECK(issues[0].hint.find("Face") != std::string::npos);
}
