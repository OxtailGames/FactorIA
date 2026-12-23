// The VMD importer (assets_vmd.cpp, mmd_vmd.cpp, mmd_motion.cpp). Models and motions are built by the writers of
// mmd_writers.h: no file made by a real program is part of these tests. The expected numbers are worked out by hand.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <string>
#include <vector>

#include "asset_test_helpers.h"
#include "fa/core/fs.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/anim_clip.h"
#include "fa/scene/ik3d.h"
#include "fa/scene/serialize.h"
#include "fa/scene/skeleton.h"
#include "fa/scene/world.h"
#include "mmd_motion.h"
#include "mmd_vmd.h"
#include "mmd_writers.h"

using namespace fa;
using namespace fa::testing;

namespace {

constexpr float kDegree = 0.01745329252f;

// A turn in the file's space, the axis being X, Y or Z.
Quat turned(int axis, float degrees) {
    const float s = std::sin(degrees * kDegree * 0.5f), c = std::cos(degrees * kDegree * 0.5f);
    return {axis == 0 ? s : 0.0f, axis == 1 ? s : 0.0f, axis == 2 ? s : 0.0f, c};
}

// The model imported to assets/models/hero.glb.
void import_model(AssetsProject& p, const mmd::Model& model = mmd_character()) {
    const std::filesystem::path source = std::filesystem::path(p.tmp.path) / "model" / "hero.pmx";
    std::filesystem::create_directories(source.parent_path());
    write_all(source, write_pmx(model));
    p.ok("assets.import",
         Json::object({{"source", fs::path_to_utf8(source)}, {"path", "assets/models/hero.glb"}, {"overwrite", true}}));
}

Json motion_args(AssetsProject& p, const std::string& bytes) {
    const std::filesystem::path source = std::filesystem::path(p.tmp.path) / "walk.vmd";
    write_all(source, bytes);
    return Json::object(
        {{"source", fs::path_to_utf8(source)}, {"model", "assets/models/hero.glb"}, {"overwrite", true}});
}

Json import_motion(AssetsProject& p, const VmdFile& file) {
    return p.ok("assets.import", motion_args(p, write_vmd(file)));
}

Json read_document(const AssetsProject& p, const std::string& rel) {
    return parse_json(read_all(p.file(rel)), rel).value();
}

// The clip of the last motion, checked by the engine's own reader.
Json clip_of(const AssetsProject& p) {
    const Json clip = read_document(p, "assets/anim/walk.anim.json");
    const auto parsed = parse_anim3d(clip, "walk.anim.json");
    REQUIRE_MESSAGE(parsed.ok(), (parsed.ok() ? std::string() : parsed.error().message));
    return clip;
}

const Json* track(const Json& clip, const std::string& bone, const std::string& channel) {
    for (const Json& t : clip["tracks"])
        if (t["bone"] == bone && t["channel"] == channel) return &t;
    return nullptr;
}

std::vector<float> numbers(const Json& value) {
    if (value.is_number()) return {value.get<float>()};
    std::vector<float> out;
    for (const Json& v : value) out.push_back(v.get<float>());
    return out;
}

// What the track gives at a frame, between its keys as the engine reads them.
std::vector<float> at_frame(const Json* t, int frame) {
    REQUIRE(t);
    const Json& keys = (*t)["keys"];
    const float time = float(frame) / 30.0f;
    std::size_t i = 0;
    while (i + 1 < keys.size() && keys[i + 1]["t"].get<float>() <= time + 1e-4f) ++i;
    const std::vector<float> a = numbers(keys[i]["value"]);
    if (i + 1 >= keys.size() || time <= keys[i]["t"].get<float>()) return a;
    const std::vector<float> b = numbers(keys[i + 1]["value"]);
    const float w = (time - keys[i]["t"].get<float>()) / (keys[i + 1]["t"].get<float>() - keys[i]["t"].get<float>());
    if (a.size() == 4) {
        const Quat q = slerp(Quat{a[0], a[1], a[2], a[3]}, Quat{b[0], b[1], b[2], b[3]}, w);
        return {q.x, q.y, q.z, q.w};
    }
    std::vector<float> out;
    for (std::size_t k = 0; k < a.size(); ++k) out.push_back(a[k] + (b[k] - a[k]) * w);
    return out;
}

// Degrees about `axis` of the rotation a bone has at a frame (0 when it has no track), which must be about that axis.
float degrees_at(const Json& clip, const std::string& bone, int axis, int frame) {
    const Json* t = track(clip, bone, "rotation");
    if (!t) return 0.0f;
    const std::vector<float> q = at_frame(t, frame);
    for (int other = 0; other < 3; ++other)
        if (other != axis) CHECK(std::abs(q[std::size_t(other)]) < 0.002f);
    return 2.0f * std::atan2(q[std::size_t(axis)], q[3]) / kDegree;
}

std::shared_ptr<const SkeletonAsset> skeleton_of(const AssetsProject& p) {
    const std::string bytes = read_all(p.file("assets/models/hero.glb"));
    auto parsed = parse_skeleton(std::vector<std::uint8_t>(bytes.begin(), bytes.end()), "hero.glb");
    REQUIRE(parsed.ok());
    return std::make_shared<const SkeletonAsset>(std::move(*parsed));
}

Pose rest_pose(const SkeletonAsset& s) {
    Pose pose;
    for (const SkelNode& n : s.nodes) {
        pose.translation.push_back(n.translation);
        pose.rotation.push_back(n.rotation);
        pose.scale.push_back(n.scale);
    }
    return pose;
}

Vec3 position_of(const SkeletonAsset& s, const Pose& pose, const std::string& name) {
    int node = s.find_node(name);
    REQUIRE(node >= 0);
    Vec3 out{};
    for (; node >= 0; node = s.nodes[std::size_t(node)].parent)
        out = pose.translation[std::size_t(node)] + pose.rotation[std::size_t(node)].rotate(out);
    return out;
}

// The rest pose with the clip's frame on it.
Pose posed(const SkeletonAsset& s, const Json& clip, int frame) {
    Pose pose = rest_pose(s);
    for (const Json& t : clip["tracks"]) {
        const int node = s.find_node(t["bone"].get<std::string>());
        REQUIRE(node >= 0);
        if (t["channel"] == "rotation") {
            const std::vector<float> q = at_frame(&t, frame);
            pose.rotation[std::size_t(node)] = pose.rotation[std::size_t(node)] * Quat{q[0], q[1], q[2], q[3]};
        } else if (t["channel"] == "translation") {
            const std::vector<float> v = at_frame(&t, frame);
            pose.translation[std::size_t(node)] += Vec3{v[0], v[1], v[2]};
        }
    }
    return pose;
}

bool said(const Json& warnings, const std::string& part) {
    return std::any_of(warnings.begin(), warnings.end(),
                       [&](const Json& w) { return w.get<std::string>().find(part) != std::string::npos; });
}

}  // namespace

TEST_CASE("mmd motion: keys ease along their curves, Z mirrored, and morphs follow theirs") {
    AssetsProject p;
    import_model(p);
    VmdFile f;
    f.bones = {{"上半身", 0},   {"上半身", 30, {}, turned(1, 90)}, {"首", 0}, {"首", 30, {}, turned(0, 30)},
               {"センター", 0}, {"センター", 30, {2, 4, 6}}};
    // An ease in: at half time the curve with both X control points at the end has gone 0.11012 of the way.
    f.bones[1].curve[3] = {127, 0, 127, 127};
    f.morphs = {{"まばたき", 0, 0.0f}, {"まばたき", 15, 1.0f}, {"あ", 0, 0.0f}};
    const Json result = import_motion(p, f);
    CHECK(result["importer"] == "vmd");
    CHECK(result["details"]["frames"] == 31);
    CHECK(result["details"]["motion"] == "model");
    const Json clip = clip_of(p);
    CHECK(clip["duration"].get<float>() == doctest::Approx(1.0f));
    CHECK(clip["loop"] == false);

    // Turns about Y and X change sign with the mirrored Z.
    CHECK(degrees_at(clip, "upper_body", 1, 15) == doctest::Approx(-9.911f).epsilon(0.02));
    CHECK(degrees_at(clip, "upper_body", 1, 30) == doctest::Approx(-90.0f).epsilon(0.001));
    CHECK(degrees_at(clip, "neck", 0, 15) == doctest::Approx(-15.0f).epsilon(0.01));
    const std::vector<float> center = at_frame(track(clip, "center", "translation"), 30);
    CHECK(center[0] == doctest::Approx(0.16f));
    CHECK(center[1] == doctest::Approx(0.32f));
    CHECK(center[2] == doctest::Approx(-0.48f));
    CHECK((*track(clip, "center", "translation"))["keys"].size() == 2);  // a straight line needs its ends only
    CHECK_FALSE(track(clip, "head", "rotation"));

    const Json* blink = track(clip, "Mesh", "weights");
    REQUIRE(blink);
    CHECK((*blink)["target"] == "blink");
    REQUIRE((*blink)["keys"].size() == 3);  // the ramp's ends, and the frame the clip ends at
    CHECK((*blink)["keys"][1]["t"].get<float>() == doctest::Approx(0.5f));
    CHECK((*blink)["keys"][1]["value"].get<float>() == doctest::Approx(1.0f));
    CHECK((*blink)["keys"][2]["value"].get<float>() == doctest::Approx(1.0f));
    CHECK(result["details"]["morphTracks"] == 1);  // the other morph stays at 0

    // The same motion again gives the same bytes.
    const std::string first = read_all(p.file("assets/anim/walk.anim.json"));
    import_motion(p, f);
    CHECK(read_all(p.file("assets/anim/walk.anim.json")) == first);
}

TEST_CASE("mmd motion: appended transforms take their share, by layer") {
    AssetsProject p;
    mmd::Model m = mmd_character();
    auto append = [&](int bone, int source, float ratio, int layer) {
        mmd::Bone& b = m.bones[std::size_t(bone)];
        b.appendSource = source;
        b.appendRatio = ratio;
        b.appendRotate = true;
        b.layer = layer;
    };
    append(13, 12, 0.5f, 0);  // the right eye: half of the left one
    append(4, 3, -1.0f, 0);   // the head undoes the neck
    append(10, 13, 1.0f, 1);  // takes what the right eye itself took
    append(9, 13, 1.0f, 1);   // "local": takes only the right eye's own keys, which it has none of
    m.bones[9].appendLocal = true;
    m.bones[1].appendSource = 0;  // the lower body moves twice as far as the centre
    m.bones[1].appendRatio = 2.0f;
    m.bones[1].appendTranslate = true;
    import_model(p, m);
    VmdFile f;
    f.bones = {{"左目", 0, {}, turned(1, 40)}, {"首", 0, {}, turned(0, 30)}, {"センター", 0, {0, 1, 0}}};
    import_motion(p, f);
    const Json clip = clip_of(p);
    CHECK(degrees_at(clip, "eye_l", 1, 0) == doctest::Approx(-40.0f).epsilon(0.001));
    CHECK(degrees_at(clip, "eye_r", 1, 0) == doctest::Approx(-20.0f).epsilon(0.001));
    CHECK(degrees_at(clip, "neck", 0, 0) == doctest::Approx(-30.0f).epsilon(0.001));
    CHECK(degrees_at(clip, "head", 0, 0) == doctest::Approx(30.0f).epsilon(0.001));
    CHECK(degrees_at(clip, "ankle_r", 1, 0) == doctest::Approx(-20.0f).epsilon(0.001));
    CHECK_FALSE(track(clip, "knee_r", "rotation"));
    CHECK(at_frame(track(clip, "lower_body", "translation"), 0)[1] == doctest::Approx(0.16f));
}

TEST_CASE("mmd motion: a two bone leg reaches its IK goal as the engine's own solver does") {
    AssetsProject p;
    import_model(p);
    VmdFile f;
    // The goal goes from the ankle at rest (1, 1, 0) to (1, 4, -2): up and in front.
    f.bones = {{"左足ＩＫ", 0}, {"左足ＩＫ", 15, {0, 3, -2}}};
    const Json result = import_motion(p, f);
    const Json clip = clip_of(p);
    const auto skeleton = skeleton_of(p);
    const Pose pose = posed(*skeleton, clip, 15);
    const Vec3 goal{0.08f, 0.32f, 0.16f};
    CHECK(length(position_of(*skeleton, pose, "ankle_l") - goal) < 0.002f);
    // Hip to goal is sqrt(40) and both bones sqrt(20.26): the knee turns 88.19 degrees from its slight bend at rest,
    // the heel going back.
    CHECK(degrees_at(clip, "knee_l", 0, 15) == doctest::Approx(88.19f).epsilon(0.01));

    Pose engine = rest_pose(*skeleton);
    const int hip = skeleton->find_node("leg_l"), knee = skeleton->find_node("knee_l"),
              ankle = skeleton->find_node("ankle_l");
    const auto solved = solve_two_bone(*skeleton, engine, hip, knee, ankle, goal, Vec3{0.08f, 0.5f, 2.0f});
    REQUIRE(solved.ok());
    CHECK(solved->reached);
    CHECK(length(position_of(*skeleton, engine, "knee_l") - position_of(*skeleton, pose, "knee_l")) < 0.003f);
    CHECK(length(position_of(*skeleton, engine, "ankle_l") - position_of(*skeleton, pose, "ankle_l")) < 0.003f);
    CHECK(result["details"]["ikSwitches"] == 0);

    // At rest the goal is where the ankle is: the leg stays all but straight.
    CHECK(std::abs(degrees_at(clip, "knee_l", 0, 0)) < 1.0f);

    // Switched off, the leg does not follow.
    f.switches = {{0, {{"左足ＩＫ", false}}}};
    const Json off = import_motion(p, f);
    CHECK(off["details"]["ikSwitches"] == 1);
    const Json still = clip_of(p);
    CHECK_FALSE(track(still, "knee_l", "rotation"));
    CHECK_FALSE(track(still, "leg_l", "rotation"));
    CHECK(track(still, "leg_ik_l", "translation"));
}

TEST_CASE("mmd motion: bone morphs, cut names and names the model lacks") {
    AssetsProject p;
    mmd::Model m = mmd_character();
    mmd::Bone tail;
    tail.name = "a_very_long_tail_bone";
    tail.parent = 1;
    tail.position = {0, 9, 1};
    m.bones.push_back(tail);
    import_model(p, m);
    VmdFile f;
    f.model = "other";
    f.bones = {{"a_very_long_tail_bone", 0, {}, turned(2, 20)}, {"wing", 0, {}, turned(2, 20)}};
    f.morphs = {{"lift", 0, 0.5f}, {"tears", 0, 1.0f}};
    f.lights = 2;
    f.shadows = 1;
    const Json result = import_motion(p, f);
    const Json clip = clip_of(p);
    CHECK(degrees_at(clip, "a_very_long_tail_bone", 2, 0) == doctest::Approx(20.0f).epsilon(0.001));
    CHECK(at_frame(track(clip, "head", "translation"), 0)[1] == doctest::Approx(0.04f));
    CHECK(result["details"]["missingBones"] == Json::array({"wing"}));
    CHECK(result["details"]["missingMorphs"] == Json::array({"tears"}));
    CHECK(result["details"]["madeOn"] == "other");
    CHECK(result["details"]["lightKeys"] == 2);
    CHECK(said(result["warnings"], "1 bones and 1 morphs of the motion are not in the model"));
    CHECK(said(result["warnings"], "2 light keys and 1 self shadow keys"));
    CHECK(said(result["warnings"], "licence is undetermined"));
}

TEST_CASE("mmd motion: a camera becomes a clip and a prefab, a cut staying a cut") {
    AssetsProject p;
    VmdFile f;
    f.camera = {{0, -45.0f, {0, 10, 0}},
                {30, -45.0f, {0, 10, 0}, {0, 90 * kDegree, 0}, 40},
                {31, -20.0f, {0, 10, 0}, {0, 0, 0}, 40, false}};
    Json args = motion_args(p, write_vmd(f));
    args.erase("model");  // a camera needs none
    const Json result = p.ok("assets.import", args);
    CHECK(result["details"]["motion"] == "camera");
    CHECK(result["details"]["cuts"] == 1);
    CHECK(said(result["warnings"], "perspective off"));

    const Json clip = read_document(p, "assets/anim/walk.anim.json");
    const auto parsed = parse_anim_clip(clip, "walk.anim.json");
    REQUIRE_MESSAGE(parsed.ok(), (parsed.ok() ? std::string() : parsed.error().message));
    REQUIRE(clip["tracks"].size() == 3);
    const Json& position = clip["tracks"][0];
    CHECK(position["field"] == "position");
    // 45 units in front of the centre (0, 10, 0), at 0.08 each: (0, 0.8, 3.6). A quarter turn later it is at +X.
    CHECK(at_frame(&position, 0)[2] == doctest::Approx(3.6f));
    CHECK(at_frame(&position, 0)[1] == doctest::Approx(0.8f));
    const std::vector<float> quarter = at_frame(&position, 30);
    CHECK(quarter[0] == doctest::Approx(3.6f));
    CHECK(std::abs(quarter[2]) < 1e-4f);
    CHECK(at_frame(&clip["tracks"][1], 30)[1] == doctest::Approx(90.0f));
    CHECK(at_frame(&clip["tracks"][2], 30)[0] == doctest::Approx(40.0f));
    // The path of the turn bends, so it keeps keys in between, each within the stated error.
    const std::vector<float> half = at_frame(&position, 15);
    CHECK(half[0] == doctest::Approx(3.6f * std::sin(45 * kDegree)).epsilon(0.001));
    // The key before the cut holds.
    for (const Json& t : clip["tracks"]) {
        const Json& keys = t["keys"];
        REQUIRE(keys.size() >= 2);
        CHECK(keys[keys.size() - 2]["interp"] == "step");
    }

    const std::filesystem::path before = fs::project_root();
    fs::set_project_root(p.tmp.path / "game");
    World world;
    LoadReport report;
    const Entity camera = instantiate_prefab(world, "assets/anim/walk.prefab.json", kNullEntity, report);
    fs::set_project_root(before);
    REQUIRE_MESSAGE(report.ok(), report.summary());
    CHECK(!camera.is_null());
}

TEST_CASE("mmd motion: a file may end after any list; anywhere else it is damaged") {
    VmdFile f;
    f.bones = {{"首", 3}};
    f.morphs = {{"あ", 3, 1.0f}};
    f.camera = {{3}};
    f.lights = 1;
    f.shadows = 1;
    f.switches = {{3, {{"左足ＩＫ", false}}}};
    const std::string whole = write_vmd(f);
    std::size_t read = 0;
    for (std::size_t n = 0; n <= whole.size(); ++n) {
        const std::vector<std::uint8_t> bytes(whole.begin(), whole.begin() + std::ptrdiff_t(n));
        const auto motion = mmd::read_vmd(bytes, "cut.vmd", {});
        read += motion.ok() ? 1u : 0u;
        if (!motion.ok()) CHECK(motion.error().message.find("cut.vmd") != std::string::npos);
    }
    CHECK(read == 7);  // after the header and after each of the six lists

    // A count far beyond the file is refused before anything is made room for.
    std::string huge = whole.substr(0, 50) + std::string("\xff\xff\xff\xff", 4);
    CHECK_FALSE(mmd::read_vmd(std::vector<std::uint8_t>(huge.begin(), huge.end()), "huge.vmd", {}).ok());
}

TEST_CASE("mmd motion: what it cannot do is said, with what to do about it") {
    AssetsProject p;
    VmdFile f;
    f.bones = {{"首", 0, {}, turned(0, 10)}};
    Json args = motion_args(p, write_vmd(f));
    args.erase("model");
    CommandResult r = p.call("assets.import", args);
    CHECK_FALSE(r.ok);
    CHECK(r.error.dump().find("`model`") != std::string::npos);

    args["model"] = "assets/models/hero.glb";
    r = p.call("assets.import", args);
    CHECK_FALSE(r.ok);
    CHECK(r.error.dump().find("no file") != std::string::npos);

    import_model(p);
    f.bones = {{"wing", 0, {}, turned(0, 10)}};
    r = p.call("assets.import", motion_args(p, write_vmd(f)));
    CHECK_FALSE(r.ok);
    CHECK(r.error.dump().find("none of its 1 bones") != std::string::npos);

    r = p.call("assets.import", motion_args(p, "not a motion at all, and long enough for a header"));
    CHECK_FALSE(r.ok);
    CHECK(r.error.dump().find("Vocaloid Motion Data") != std::string::npos);
}

TEST_CASE("mmd motion: an edited model's data is checked before it is used") {
    auto rig = [](const Json& bones) {
        const Json data = Json::object({{"scale", 0.08}, {"bones", bones}});
        const Json node = Json::object({{"name", "Mesh"}, {"extras", Json::object({{"factoriaMmd", data}})}});
        return mmd::read_rig(Json::object({{"nodes", Json::array({node})}}), "hero.glb");
    };
    auto bone = [](int parent) {
        return Json::object({{"name", "a"}, {"original", "a"}, {"position", {0, 0, 0}}, {"parent", parent}});
    };
    CHECK(rig(Json::array({bone(-1), bone(0)})).ok());
    CHECK_FALSE(rig(Json::array({bone(1), bone(0)})).ok());  // a loop of parents
    CHECK_FALSE(rig(Json::array({bone(0)})).ok());
    CHECK_FALSE(rig(Json::array({1, 2})).ok());
    CHECK_FALSE(mmd::read_rig(Json::object(), "hero.glb").ok());
    // An IK chain that names bones out of range and asks for millions of loops is cut to size.
    Json ik = bone(-1);
    ik["ik"] = Json::object({{"target", 7}, {"loops", 1e6}, {"links", Json::array({Json::object({{"bone", -3}})})}});
    const auto read = rig(Json::array({ik}));
    REQUIRE(read.ok());
    CHECK(read->bones[0].ikTarget == -1);
    CHECK(read->bones[0].ikLoops == mmd::kMaxIkLoops);
    CHECK(read->bones[0].links.empty());
}

TEST_CASE("mmd motion: each curve is read where the program's physics switch does not reach") {
    for (const bool off : {false, true}) {
        CAPTURE(off);
        VmdFile f;
        VmdBone k{"首", 0};
        k.curve = {{{1, 2, 3, 4}, {5, 6, 7, 8}, {9, 10, 11, 12}, {13, 14, 15, 16}}};
        k.physicsOff = off;
        f.bones = {k};
        const std::string bytes = write_vmd(f);
        const auto motion = mmd::read_vmd(std::vector<std::uint8_t>(bytes.begin(), bytes.end()), "a.vmd", {});
        REQUIRE(motion.ok());
        REQUIRE(motion->bones.size() == 1);
        CHECK(motion->bones.begin()->second.at(0).curve == k.curve);
    }
}

TEST_CASE("mmd motion: a project in a folder with accents finds its model") {
    AssetsProject p{std::filesystem::path(u8"juego ñá")};
    import_model(p);
    VmdFile f;
    f.bones = {{"首", 0}, {"首", 10, {}, turned(0, 30)}};
    const Json r = import_motion(p, f);
    CHECK(r["details"]["movedBones"] == 1);
}

TEST_CASE("mmd motion: a motion of the face alone leaves the legs without tracks") {
    AssetsProject p;
    import_model(p);
    VmdFile face;
    face.morphs = {{"まばたき", 0, 0.0f}, {"まばたき", 10, 1.0f}};
    Json r = import_motion(p, face);
    CHECK(r["details"]["movedBones"] == 0);
    CHECK(r["details"]["morphTracks"] == 1);
    CHECK(clip_of(p)["tracks"].size() == 1);
    // Nor does a motion of the upper body, which carries no part of a leg's chain.
    VmdFile upper = face;
    upper.bones = {{"上半身", 0}, {"上半身", 10, {}, turned(0, 30)}};
    r = import_motion(p, upper);
    CHECK(r["details"]["movedBones"] == 1);
    CHECK(track(clip_of(p), "knee_l", "rotation") == nullptr);
    // Moving the centre, above the hips, does solve the legs.
    VmdFile down = face;
    down.bones = {{"センター", 0}, {"センター", 10, {0, -2, 0}}};
    import_motion(p, down);
    CHECK(track(clip_of(p), "knee_l", "rotation") != nullptr);
}

TEST_CASE("mmd motion: an IK chain that only another chain moves is solved too") {
    mmd::Model model = mmd_character();
    auto bone = [&](const char* name, int parent, Vec3 at) {
        mmd::Bone b;
        b.name = name;
        b.parent = parent;
        b.position = at;
        model.bones.push_back(b);
        return int(model.bones.size()) - 1;
    };
    // The toe's goal stays where it is, on no other bone, while the leg's one lifts the ankle.
    const int toe = bone("左つま先", 7, {1, 0, -1});
    const int goal = bone("左つま先ＩＫ", -1, {1, 0, -1});
    mmd::IkLink ankle;
    ankle.bone = 7;
    model.bones[std::size_t(goal)].ikTarget = toe;
    model.bones[std::size_t(goal)].ikLoops = 10;
    model.bones[std::size_t(goal)].ikLimit = 1.0f;
    model.bones[std::size_t(goal)].links = {ankle};

    AssetsProject p;
    import_model(p, model);
    VmdFile f;
    f.bones = {{"左足ＩＫ", 0}, {"左足ＩＫ", 15, {0, 3, 0}}};
    import_motion(p, f);
    CHECK(track(clip_of(p), "knee_l", "rotation") != nullptr);
    CHECK(track(clip_of(p), "ankle_l", "rotation") != nullptr);
}

TEST_CASE("mmd: scale is above 0 and model is for a motion alone") {
    AssetsProject p;
    import_model(p);
    const std::filesystem::path model = std::filesystem::path(p.tmp.path) / "model" / "hero.pmx";
    VmdFile f;
    f.bones = {{"首", 0}};
    VmdFile filmed;
    filmed.camera = {{0}};
    for (const double scale : {0.0, -1.0, 2e6}) {
        CAPTURE(scale);
        Json of_model =
            Json::object({{"source", fs::path_to_utf8(model)}, {"path", "assets/models/other.glb"}, {"scale", scale}});
        Json of_motion = motion_args(p, write_vmd(f));
        of_motion["scale"] = scale;
        for (const Json& args : {of_model, of_motion}) {
            const CommandResult r = p.call("assets.import", args);
            REQUIRE_FALSE(r.ok);
            CHECK(r.error.dump().find("/scale: the scale is a number above 0") != std::string::npos);
        }
        Json of_camera = motion_args(p, write_vmd(filmed));
        of_camera.erase("model");
        of_camera["scale"] = scale;
        CHECK_FALSE(p.call("assets.import", of_camera).ok);
    }
    CHECK_FALSE(p.exists("assets/models/other.glb"));
    CHECK_FALSE(p.exists("assets/anim/walk.anim.json"));

    const std::filesystem::path picture = std::filesystem::path(p.tmp.path) / "dot.png";
    write_png(picture, make_image(2, 2, {1, 2, 3, 255}));
    const CommandResult r = p.call(
        "assets.import", Json::object({{"source", fs::path_to_utf8(picture)}, {"model", "assets/models/hero.glb"}}));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("invalid_argument") != std::string::npos);
    CHECK(r.error.dump().find("/model") != std::string::npos);
    CHECK_FALSE(p.exists("assets/dot.png"));
}

TEST_CASE("mmd motion: names apart only in Japanese or after a dot stay apart") {
    AssetsProject p;
    VmdFile f;
    f.camera = {{0}, {10}};
    const std::filesystem::path folder = std::filesystem::path(p.tmp.path) / "motions";
    std::filesystem::create_directories(folder);
    const auto import = [&](const std::filesystem::path& name) {
        write_all(folder / name, write_vmd(f));
        const Json r =
            p.ok("assets.import", Json::object({{"source", fs::path_to_utf8(folder / name)}, {"overwrite", true}}));
        return r.at("path").get<std::string>();
    };
    // Two characters of three bytes each: six underscores, then eight digits of the name's hash.
    const std::string walk = import(std::filesystem::path(u8"歩き.vmd"));
    const std::string run = import(std::filesystem::path(u8"走り.vmd"));
    CAPTURE(walk);
    CAPTURE(run);
    CHECK(walk != run);
    CHECK(walk.starts_with("assets/anim/_______"));
    CHECK(walk.size() == std::string("assets/anim/______.anim.json").size() + 9);
    CHECK(import(std::filesystem::path(u8"歩き.vmd")) == walk);

    for (const std::string name : {"shot.v2", "shot.v3"}) {
        CHECK(import(name + ".vmd") == "assets/anim/" + name + ".anim.json");
        const Json prefab = read_document(p, "assets/anim/" + name + ".prefab.json");
        const Json& animator = prefab.at("entity").at("components").at("Animator");
        CHECK(animator.at("clip") == name);
        CHECK(animator.at("clips").at(name) == "assets/anim/" + name + ".anim.json");
    }
}
