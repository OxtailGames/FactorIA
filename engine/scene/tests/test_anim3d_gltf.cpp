// anim3d_from_gltf: a glTF animation of a hand-built skeleton as a 3D bone clip (anim3d_gltf.h).
#include <doctest.h>

#include <cmath>
#include <cstdint>
#include <cstring>
#include <string>
#include <vector>

#include "fa/core/strings.h"
#include "fa/scene/anim3d_gltf.h"
#include "fa/scene/skeleton.h"

using namespace fa;

namespace {

SkelNode make_node(const char* name, int parent) {
    SkelNode n;
    n.name = name;
    n.parent = parent;
    return n;
}

// 0 "root" (rest translation (0,1,0)), 1 "arm" (rest: 90 degrees about Z, scale 2), 2 "hand", 3 "Armature" (no joint); skin: 0, 1, 2.
SkeletonAsset make_skeleton() {
    SkeletonAsset sk;
    sk.path = "hand.glb";
    sk.nodes = {make_node("root", 3), make_node("arm", 0), make_node("hand", 1), make_node("Armature", -1)};
    sk.nodes[0].translation = {0, 1, 0};
    sk.nodes[1].rotation = Quat::axis_angle_deg({0, 0, 1}, 90.0f);
    sk.nodes[1].scale = {2, 2, 2};
    sk.order = {3, 0, 1, 2};
    SkelSkin skin;
    skin.joints = {0, 1, 2};
    skin.inverseBind.assign(3, Mat4::identity());
    sk.skins.push_back(skin);
    return sk;
}

AnimChannel channel(int node, AnimPath path, AnimInterp interp, std::vector<float> times, std::vector<float> values) {
    AnimChannel c;
    c.node = node;
    c.path = path;
    c.interp = interp;
    c.times = std::move(times);
    c.values = std::move(values);
    return c;
}

const Anim3DTrack* find_track(const Anim3DClip& c, const char* bone, Anim3DChannel ch) {
    for (const Anim3DTrack& t : c.tracks)
        if (t.bone == bone && t.channel == ch) return &t;
    return nullptr;
}

}  // namespace

TEST_CASE("anim3d_from_gltf: values come from the source rest; steps, scales, key times and a single key are kept") {
    SkeletonAsset sk = make_skeleton();
    AnimClip a;
    a.name = "Wave";
    const Quat rest = sk.nodes[1].rotation;
    const Quat q = Quat::axis_angle_deg({0, 0, 1}, 120.0f);  // 30 degrees past the arm's rest
    a.channels.push_back(channel(1, AnimPath::Rotation, AnimInterp::Step, {0, 1, 2},
                                 {rest.x, rest.y, rest.z, rest.w, q.x, q.y, q.z, q.w, q.x, q.y, q.z, q.w}));
    a.channels.push_back(channel(0, AnimPath::Translation, AnimInterp::Linear, {0, 0.5}, {0, 1, 0, 0, 1.5, 0}));
    a.channels.push_back(channel(1, AnimPath::Scale, AnimInterp::Linear, {0, 2}, {2, 2, 2, 4, 4, 4}));
    a.channels.push_back(channel(2, AnimPath::Translation, AnimInterp::Linear, {0.25}, {0.5, 0, 0}));
    a.duration = 2.0f;
    sk.clips.push_back(a);
    const Rig3D rig = make_rig3d(sk, 0);

    auto made = anim3d_from_gltf(rig, "Wave");
    REQUIRE(made.ok());
    const Anim3DClip& c = made->clip;
    CHECK(c.quat);
    CHECK(c.duration == doctest::Approx(2.0f));
    const Anim3DTrack* rot = find_track(c, "arm", Anim3DChannel::Rotation);
    REQUIRE(rot);
    REQUIRE(rot->keys.size() == 3);
    CHECK(rot->keys[0].interp == ClipInterp::Step);
    CHECK(std::fabs(rot->keys[0].value[3]) == doctest::Approx(1.0f).epsilon(1e-4));       // at rest: identity
    CHECK(rot->keys[1].value[2] == doctest::Approx(std::sin(0.2617994f)).epsilon(1e-3));  // 30 degrees about Z
    const Anim3DTrack* tr = find_track(c, "root", Anim3DChannel::Translation);
    REQUIRE(tr);
    CHECK(tr->keys[1].t == doctest::Approx(0.5f));
    CHECK(tr->keys[1].value[1] == doctest::Approx(0.5f));  // 1.5 - the rest's 1
    const Anim3DTrack* sc = find_track(c, "arm", Anim3DChannel::Scale);
    REQUIRE(sc);
    CHECK(sc->keys[0].value[0] == doctest::Approx(1.0f));  // 2 / rest 2
    CHECK(sc->keys[1].value[0] == doctest::Approx(2.0f));
    const Anim3DTrack* one = find_track(c, "hand", Anim3DChannel::Translation);
    REQUIRE(one);
    CHECK(one->keys.size() == 1);
    CHECK(made->skippedNodes.empty());
}

TEST_CASE("anim3d_from_gltf: CUBICSPLINE keeps the key values and says so; a node with no bone is listed") {
    SkeletonAsset sk = make_skeleton();
    AnimClip a;
    a.name = "Spline";
    // in tangent, value, out tangent per key: the values are 0 and 1 in x
    a.channels.push_back(channel(0, AnimPath::Translation, AnimInterp::CubicSpline, {0, 1},
                                 {0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0}));
    a.channels.push_back(channel(3, AnimPath::Translation, AnimInterp::Linear, {0, 1}, {0, 0, 0, 1, 0, 0}));
    sk.clips.push_back(a);
    const Rig3D rig = make_rig3d(sk, 0);
    auto made = anim3d_from_gltf(rig, "Spline");
    REQUIRE(made.ok());
    const Anim3DTrack* tr = find_track(made->clip, "root", Anim3DChannel::Translation);
    REQUIRE(tr);
    REQUIRE(tr->keys.size() == 2);
    CHECK(tr->keys[1].value[0] == doctest::Approx(1.0f));
    CHECK(tr->keys[1].interp == ClipInterp::Linear);
    REQUIRE(made->skippedNodes.size() == 1);
    CHECK(made->skippedNodes[0] == "Armature");
    bool said = false;
    for (const std::string& n : made->notes) said = said || n.find("CUBICSPLINE") != std::string::npos;
    CHECK(said);
}

TEST_CASE("anim3d_from_gltf: a wrong name lists the animations, an animation that touches no bone is an error") {
    SkeletonAsset sk = make_skeleton();
    AnimClip a;
    a.name = "Idle";
    a.channels.push_back(channel(3, AnimPath::Translation, AnimInterp::Linear, {0, 1}, {0, 0, 0, 1, 0, 0}));
    sk.clips.push_back(a);
    const Rig3D rig = make_rig3d(sk, 0);
    auto wrong = anim3d_from_gltf(rig, "Idel");
    REQUIRE_FALSE(wrong.ok());
    CHECK(wrong.error().hint.find("Idle") != std::string::npos);
    auto none = anim3d_from_gltf(rig, "Idle");
    REQUIRE_FALSE(none.ok());
    CHECK(none.error().message.find("no bone") != std::string::npos);
}

TEST_CASE("anim3d_from_gltf: the animation of one skeleton is carried onto another rig by node name") {
    SkeletonAsset src = make_skeleton();
    AnimClip a;
    a.name = "Wave";
    const Quat q = Quat::axis_angle_deg({0, 0, 1}, 120.0f);
    a.channels.push_back(channel(1, AnimPath::Rotation, AnimInterp::Linear, {0, 1}, {0, 0, 0, 1, q.x, q.y, q.z, q.w}));
    src.clips.push_back(a);
    SkeletonAsset dst = make_skeleton();  // the target rests differently and has no animations
    dst.nodes[1].rotation = Quat::axis_angle_deg({0, 0, 1}, -45.0f);
    const Rig3D target = make_rig3d(dst, 0);
    auto made = anim3d_from_gltf(src, target, "Wave");
    REQUIRE(made.ok());
    const Anim3DTrack* rot = find_track(made->clip, "arm", Anim3DChannel::Rotation);
    REQUIRE(rot);
    // the first key is the source's rest^-1 * identity: 90 degrees back about Z; the target's own rest does not enter the clip
    CHECK(rot->keys[0].value[2] == doctest::Approx(-std::sin(0.785398f)).epsilon(1e-3));
    CHECK_FALSE(anim3d_from_gltf(target, "Wave").ok());  // the target alone has no such animation
}

TEST_CASE("load_skeleton: bone, skin, clip and morph target names written with JSON escapes read as what they mean") {
    const std::vector<float> floats = {0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 0, 1, 0, 1};
    std::vector<std::uint8_t> bin(floats.size() * 4);
    std::memcpy(bin.data(), floats.data(), bin.size());
    const std::string gltf =
        R"({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],
        "nodes":[{"name":"arm\/l","mesh":0}],
        "meshes":[{"extras":{"targetNames":["\u7b11","b\"c"]},"weights":[0,0],"primitives":[{"attributes":{"POSITION":0},
            "targets":[{"POSITION":0},{"POSITION":0}]}]}],
        "animations":[{"name":"\u6b69\u304f","channels":[{"sampler":0,"target":{"node":0,"path":"weights"}}],
            "samplers":[{"input":1,"output":2}]}],
        "buffers":[{"byteLength":60,"uri":"data:application/octet-stream;base64,)" +
        base64_encode(bin.data(), bin.size()) + R"("}],
        "bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":36},{"buffer":0,"byteOffset":36,"byteLength":8},
                       {"buffer":0,"byteOffset":44,"byteLength":16}],
        "accessors":[{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3","min":[0,0,0],"max":[1,1,0]},
                     {"bufferView":1,"componentType":5126,"count":2,"type":"SCALAR","min":[0],"max":[1]},
                     {"bufferView":2,"componentType":5126,"count":4,"type":"SCALAR"}]})";
    const auto sk = parse_skeleton(std::vector<std::uint8_t>(gltf.begin(), gltf.end()), "names.gltf");
    REQUIRE_MESSAGE(sk.ok(), sk.error().message);
    CHECK(sk->nodes.at(0).name == "arm/l");
    REQUIRE(sk->clips.size() == 1);
    CHECK(sk->clips[0].name == "\xE6\xAD\xA9\xE3\x81\x8F");  // U+6B69 U+304F
    REQUIRE(sk->clips[0].channels.size() == 1);
    REQUIRE(sk->clips[0].channels[0].targetNames.size() == 2);
    CHECK(sk->clips[0].channels[0].targetNames[0] == "\xE7\xAC\x91");  // U+7B11
    CHECK(sk->clips[0].channels[0].targetNames[1] == "b\"c");
}
