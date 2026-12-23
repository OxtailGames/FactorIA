// The Animation panel's 3D mode (anim3d_model.h): every edit is the anim3d.* / ik3d.key call an AI would make and returns the undo the editor's stack
// keeps, a clip opens with the rig that poses it, and the maths of the bone tools (rings, planes, limbs) agree with the camera of the view. No window:
// the model calls the real commands of a temporary project.
#include <cstring>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <format>

#include "anim3d_model.h"
#include "doctest.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/scene/ik3d.h"
#include "fa/tooling/asset_import.h"

using namespace fa;
using namespace fa::editor;
namespace stdfs = std::filesystem;

namespace {

std::string person() {
    return R"({"format":"factoria.model/1","nodes":[
        {"op":"box","size":[0.36,0.2,0.2],"position":[0,0.95,0],"part":"pelvis"},
        {"op":"box","size":[0.4,0.5,0.22],"position":[0,1.3,0],"part":"torso"},
        {"op":"box","size":[0.1,0.1,0.1],"position":[0,1.6,0],"part":"neck"},
        {"op":"box","size":[0.22,0.25,0.22],"position":[0,1.77,0.02],"part":"head"},
        {"op":"box","size":[0.7,0.1,0.1],"position":[0.55,1.5,0],"part":"arm_l"},
        {"op":"box","size":[0.7,0.1,0.1],"position":[-0.55,1.5,0],"part":"arm_r"},
        {"op":"box","size":[0.14,0.9,0.14],"position":[0.11,0.45,0],"part":"leg_l"},
        {"op":"box","size":[0.14,0.9,0.14],"position":[-0.11,0.45,0],"part":"leg_r"}]})";
}

constexpr const char* kRig = "assets/models/hero.rig.glb";
constexpr const char* kClip = "anim/hero_walk.anim.json";

struct Anim3DProject {
    stdfs::path dir;
    CommandRegistry registry;
    std::unique_ptr<Anim3DModel> model;
    Anim3DProject() {
        dir = fs::make_temp_dir("fa_anim3d_panel").value();
        register_asset_commands(registry, dir.string());
        model = std::make_unique<Anim3DModel>(
            dir.string(), [this](const std::string& name, const Json& args) { return registry.call(name, args); });
        stdfs::create_directories(dir / "assets/models");
        std::ofstream(dir / "assets/models/hero.model.json") << person();
        ok("rig.create", {{"path", "assets/models/hero.rig.json"},
                          {"model", "assets/models/hero.model.json"},
                          {"template", "humanoid"}});
        ok("anim3d.generate", {{"rig", kRig}, {"kind", "walk"}, {"out", kClip}});
    }
    ~Anim3DProject() {
        model.reset();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    Json ok(const std::string& name, const Json& args) {
        CommandResult r = registry.call(name, args);
        REQUIRE_MESSAGE(r.ok, name << ": " << r.error.dump());
        return r.result;
    }
    void open() { REQUIRE_MESSAGE(model->open(kClip, kRig), model->error()); }
    std::string text(const std::string& rel = kClip) const {
        std::ifstream in(dir / rel, std::ios::binary);
        return std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    }
    // Plays an edit's undo back, as the editor's Undo does.
    void undo(const Anim3DEdit& e) {
        REQUIRE(e.undo.is_object());
        ok(e.undo["command"].get<std::string>(), e.undo["args"]);
        REQUIRE(model->reload());
    }
};

}  // namespace

TEST_CASE("a 3D clip opens with its rig, lists the rig's bones with their key counts and samples a pose") {
    Anim3DProject p;
    p.open();
    CHECK(p.model->is_open());
    CHECK(p.model->has_rig());
    REQUIRE(p.model->clip());
    CHECK(p.model->clip()->duration > 0.3f);
    const std::vector<Anim3DBoneRow> rows = p.model->rows();
    REQUIRE(rows.size() > 8);
    CHECK(rows[0].depth == 0);
    bool any = false;
    for (const Anim3DBoneRow& r : rows) {
        CHECK(p.model->node_of(r.name) == r.node);
        CHECK(p.model->bone_name(r.node) == r.name);
        any = any || r.keys > 0;
    }
    CHECK(any);
    const Pose a = p.model->pose_at(0.0), b = p.model->pose_at(double(p.model->clip()->duration) * 0.25);
    bool differs = false;
    for (std::size_t i = 0; i < a.rotation.size(); ++i)
        if (std::fabs(a.rotation[i].x - b.rotation[i].x) + std::fabs(a.rotation[i].w - b.rotation[i].w) > 1e-4)
            differs = true;
    CHECK(differs);
    const MeshData mesh = p.model->skin(b);
    CHECK(mesh.positions.size() >= 3);
    CHECK(p.model->node_of("no_such_bone") < 0);
}

TEST_CASE("a clip that does not load is an error, and a clip without its rig still opens for the dopesheet") {
    Anim3DProject p;
    CHECK_FALSE(p.model->open("anim/nothing.anim.json", kRig));
    CHECK_FALSE(p.model->error().empty());
    CHECK_FALSE(p.model->is_open());
    CHECK(p.model->open(kClip, "assets/models/missing.rig.glb"));
    CHECK(p.model->clip());
    CHECK_FALSE(p.model->has_rig());
    CHECK_FALSE(p.model->error().empty());
    p.model->close();
    CHECK_FALSE(p.model->is_open());
}

TEST_CASE("anim3d_file_is_3d tells 3D clips from 2D ones and from files that are not clips") {
    Anim3DProject p;
    CHECK(anim3d_file_is_3d(p.dir.string(), kClip));
    stdfs::create_directories(p.dir / "anim");
    std::ofstream(p.dir / "anim/flat.anim.json") << R"({"format":"factoria.anim/1","duration":1,"tracks":[]})";
    CHECK_FALSE(anim3d_file_is_3d(p.dir.string(), "anim/flat.anim.json"));
    CHECK_FALSE(anim3d_file_is_3d(p.dir.string(), "anim/absent.anim.json"));
}

TEST_CASE(
    "keys: set, move, change the easing and delete are one command each, and the undo they return restores the file") {
    Anim3DProject p;
    p.open();
    const std::string before = p.text();
    const std::uint64_t rev = p.model->revision();

    const Anim3DEdit set = p.model->set_key("thigh_l", 0, 0.5, {30, 0, 0, 0});
    REQUIRE_MESSAGE(set.ok, set.error);
    CHECK(p.model->revision() > rev);
    const ClipKey* k = p.model->key_at(Key3D{"thigh_l", 0, 500});
    REQUIRE(k);
    CHECK(std::fabs(k->value[0] - 30.0f) < 0.01f);
    p.undo(set);
    CHECK(p.text() == before);

    const Anim3DEdit sampled = p.model->key_sampled("arm_upper_r", 0, 0.25);
    REQUIRE_MESSAGE(sampled.ok, sampled.error);
    CHECK(p.model->key_at(Key3D{"arm_upper_r", 0, 250}));
    p.undo(sampled);
    CHECK(p.text() == before);

    // an existing key
    Key3D first;
    for (const Anim3DTrack& t : p.model->clip()->tracks)
        if (!t.keys.empty() && t.channel == Anim3DChannel::Rotation) {
            first = Key3D{t.bone, 0, key3d_ms(double(t.keys[1 % t.keys.size()].t))};
            break;
        }
    REQUIRE_FALSE(first.bone.empty());
    REQUIRE(p.model->key_at(first));
    const Anim3DEdit ease = p.model->set_interp({first}, "step");
    REQUIRE_MESSAGE(ease.ok, ease.error);
    CHECK(key3d_interp(*p.model->key_at(first)) == "step");
    p.undo(ease);
    CHECK(p.text() == before);

    const Anim3DEdit moved = p.model->move_keys({first}, 0.04);
    REQUIRE_MESSAGE(moved.ok, moved.error);
    CHECK_FALSE(p.model->key_at(first));
    CHECK(p.model->key_at(Key3D{first.bone, 0, first.ms + 40}));
    p.undo(moved);
    CHECK(p.text() == before);

    const Anim3DEdit gone = p.model->remove_keys({first});
    REQUIRE_MESSAGE(gone.ok, gone.error);
    CHECK_FALSE(p.model->key_at(first));
    p.undo(gone);
    CHECK(p.text() == before);

    const Anim3DEdit bad = p.model->set_interp({Key3D{"thigh_l", 0, 123456}}, "linear");
    CHECK_FALSE(bad.ok);
    CHECK_FALSE(bad.error.empty());
}

TEST_CASE("a rotation key made from a gizmo pose reads back as the same pose") {
    Anim3DProject p;
    p.open();
    const int node = p.model->node_of("thigh_l");
    REQUIRE(node >= 0);
    const Anim3DRigModel& rig = *p.model->rig();
    Pose base = p.model->pose_at(0.0);
    const Vec3 headBefore = bone_head(rig, base, node);
    Pose turned = base;
    turned.rotation[std::size_t(node)] = rotated_local(rig, base, node, 0, 0.5);
    const Quat delta = pose_delta_rotation(rig.rig, turned, node);
    const auto value = rotation_key_value(*p.model->clip(), delta);
    const Anim3DEdit e = p.model->set_key("thigh_l", 0, 0.0, value);
    REQUIRE_MESSAGE(e.ok, e.error);
    const Pose back = p.model->pose_at(0.0);
    const Quat& a = back.rotation[std::size_t(node)];
    const Quat& b = turned.rotation[std::size_t(node)];
    CHECK(std::fabs(std::fabs(a.x * b.x + a.y * b.y + a.z * b.z + a.w * b.w) - 1.0f) < 1e-3f);
    CHECK(length(bone_head(rig, back, node) - headBefore) <
          1e-4f);  // turning a bone moves its tail and children, not its own head
}

TEST_CASE("an IK key poses the limb and keys the chain; the undo restores the clip") {
    Anim3DProject p;
    p.open();
    const int foot = p.model->node_of("foot_l");
    REQUIRE(foot >= 0);
    const Anim3DRigModel& rig = *p.model->rig();
    const Anim3DLimb limb = limb_of(rig, foot);
    REQUIRE(limb.valid());
    CHECK(limb.end == foot);
    const std::string before = p.text();
    const Pose pose = p.model->pose_at(0.0);
    const Vec3 start = bone_head(rig, pose, foot);
    const Vec3 target = start + Vec3{0.0f, 0.12f, 0.08f};
    const Vec3 pole = default_pole(rig, pose, limb);
    const Json solver = two_bone_solver(rig, limb, target, pole);
    const Anim3DEdit e = p.model->ik_key(0.0, solver);
    REQUIRE_MESSAGE(e.ok, e.error);
    const Pose after = p.model->pose_at(0.0);
    CHECK(length(bone_head(rig, after, foot) - target) < 0.03f);
    p.undo(e);
    CHECK(p.text() == before);
}

TEST_CASE("the live IK preview solves without writing anything") {
    Anim3DProject p;
    p.open();
    const int foot = p.model->node_of("foot_r");
    const Anim3DRigModel& rig = *p.model->rig();
    const Anim3DLimb limb = limb_of(rig, foot);
    REQUIRE(limb.valid());
    const std::string before = p.text();
    Pose pose = p.model->pose_at(0.0);
    const Vec3 target = bone_head(rig, pose, foot) + Vec3{0.0f, 0.1f, 0.1f};
    const auto res =
        ik3d_solve_once(rig.rig, pose, two_bone_solver(rig, limb, target, default_pole(rig, pose, limb)), 0.0f);
    REQUIRE(res.ok());
    CHECK(length(bone_head(rig, pose, foot) - target) < 0.03f);
    CHECK(p.text() == before);
}

TEST_CASE("mirror pose keys the other side by canonical names and one undo takes it back") {
    Anim3DProject p;
    p.open();
    REQUIRE(p.model->set_key("arm_upper_l", 0, 0.0, {0, 0, 40, 0}).ok);
    const std::string before = p.text();
    const Anim3DEdit e = p.model->mirror(0.0, 0.0, "left");
    REQUIRE_MESSAGE(e.ok, e.error);
    CHECK(p.model->key_at(Key3D{"arm_upper_r", 0, 0}));
    p.undo(e);
    CHECK(p.text() == before);
}

TEST_CASE("events: add, move, rename and remove are commands with an undo each") {
    Anim3DProject p;
    p.open();
    const std::string before = p.text();
    const std::size_t n = p.model->clip()->events.size();
    const Anim3DEdit added = p.model->add_event(0.2, "step");
    REQUIRE_MESSAGE(added.ok, added.error);
    REQUIRE(p.model->clip()->events.size() == n + 1);
    int index = -1;
    for (std::size_t i = 0; i < p.model->clip()->events.size(); ++i)
        if (p.model->clip()->events[i].name == "step") index = int(i);
    REQUIRE(index >= 0);
    const Anim3DEdit renamed = p.model->set_event(index, Json::object({{"name", "thud"}}));
    REQUIRE_MESSAGE(renamed.ok, renamed.error);
    CHECK(p.model->clip()->events[std::size_t(index)].name == "thud");
    const Anim3DEdit moved = p.model->set_event(index, Json::object({{"t", 0.3}}));
    REQUIRE_MESSAGE(moved.ok, moved.error);
    CHECK(std::fabs(p.model->clip()->events[std::size_t(index)].t - 0.3f) < 1e-4f);
    const Anim3DEdit removed = p.model->remove_event(index);
    REQUIRE_MESSAGE(removed.ok, removed.error);
    CHECK(p.model->clip()->events.size() == n);
    p.undo(removed);
    p.undo(moved);
    p.undo(renamed);
    p.undo(added);
    CHECK(p.text() == before);
    CHECK_FALSE(p.model->remove_event(99).ok);
}

TEST_CASE("sync markers: the contacts stand for them until they are edited; detect, move, add, remove and undo") {
    Anim3DProject p;
    p.open();
    Anim3DModel& m = *p.model;
    // A generated walk has contacts and no markers of its own.
    REQUIRE(m.markers().size() >= 2);
    CHECK(m.markers_derived());
    const std::vector<AnimMarker> derived = m.markers();

    Anim3DEdit found = m.detect_markers();
    REQUIRE_MESSAGE(found.ok, found.error);
    CHECK_FALSE(m.markers_derived());
    REQUIRE(m.markers().size() == derived.size());
    for (std::size_t i = 0; i < derived.size(); ++i) {
        CHECK(m.markers()[i].name == derived[i].name);
        CHECK(std::fabs(m.markers()[i].time - derived[i].time) <= 1.0f / 30.0f + 1e-4f);
    }
    p.undo(found);
    CHECK(m.markers_derived());

    std::vector<AnimMarker> list = derived;
    list.push_back({0.25f, "handL"});
    Anim3DEdit added = m.set_markers(list);
    REQUIRE_MESSAGE(added.ok, added.error);
    CHECK_FALSE(m.markers_derived());
    CHECK(m.markers().size() == derived.size() + 1);
    Anim3DEdit cleared = m.set_markers({});
    REQUIRE_MESSAGE(cleared.ok, cleared.error);
    CHECK(m.markers_derived());  // the contacts stand for them again
    p.undo(cleared);
    CHECK(m.markers().size() == derived.size() + 1);

    const std::string before = p.text();
    Anim3DEdit bad = m.set_markers({{99.0f, "footL"}});
    CHECK_FALSE(bad.ok);
    CHECK(bad.error.find("/markers/0/time") != std::string::npos);
    CHECK(p.text() == before);
}

TEST_CASE("clip settings and the file changing on disk") {
    Anim3DProject p;
    p.open();
    const Anim3DEdit e = p.model->set_clip(Json::object({{"duration", 2.0}, {"loop", false}}));
    REQUIRE_MESSAGE(e.ok, e.error);
    CHECK(std::fabs(p.model->clip()->duration - 2.0f) < 1e-4f);
    CHECK_FALSE(p.model->clip()->loop);
    CHECK_FALSE(p.model->poll());  // nothing changed behind its back
    const std::uint64_t rev = p.model->revision();
    p.ok("anim3d.set_clip", {{"path", kClip}, {"loop", true}});  // another tool wrote the file
    stdfs::last_write_time(p.dir / kClip, stdfs::last_write_time(p.dir / kClip) + std::chrono::seconds(5));
    CHECK(p.model->poll());
    CHECK(p.model->revision() > rev);
    CHECK(p.model->clip()->loop);
}

TEST_CASE("generate and retarget write new clips and report the undo that deletes them") {
    Anim3DProject p;
    p.open();
    const Anim3DEdit g = p.model->generate("idle", Json::object(), "anim/hero_idle.anim.json");
    REQUIRE_MESSAGE(g.ok, g.error);
    CHECK(stdfs::exists(p.dir / "anim/hero_idle.anim.json"));
    const Anim3DEdit again = p.model->generate("idle", Json::object(), "anim/hero_idle.anim.json");
    CHECK_FALSE(again.ok);  // the file exists
    const Anim3DEdit replaced = p.model->generate("idle", Json::object(), "anim/hero_idle.anim.json", true);
    CHECK(replaced.ok);
    const std::string first = p.text("anim/hero_idle.anim.json");
    p.ok(replaced.undo["command"].get<std::string>(),
         replaced.undo["args"]);  // the replace brings the first document back
    CHECK(p.text("anim/hero_idle.anim.json") == first);
    p.ok(g.undo["command"].get<std::string>(), g.undo["args"]);  // the generation itself: the file goes
    CHECK_FALSE(stdfs::exists(p.dir / "anim/hero_idle.anim.json"));
}

TEST_CASE("the ring maths: angles accumulate the short way, the ring point is on the ring and a click on it measures "
          "the same angle") {
    CHECK(std::fabs(angle_delta(3.0, -3.0) - (2.0 * 3.14159265358979323846 - 6.0)) < 1e-9);
    CHECK(std::fabs(angle_delta(-3.0, 3.0) + (2.0 * 3.14159265358979323846 - 6.0)) < 1e-9);
    CHECK(std::fabs(angle_delta(0.1, 0.4) - 0.3) < 1e-9);

    ModelViewOptions o;
    o.width = 400;
    o.height = 300;
    o.yawDeg = -25;
    o.pitchDeg = 12;
    const ModelViewCamera cam = model_view_camera(o, Vec3{0, 1, 0}, 1.2);
    const Vec3 center{0.1f, 1.0f, 0.0f}, axis{0, 0, 1};
    for (double angle : {-2.0, -0.5, 0.0, 0.7, 2.5}) {
        const Vec3 pt = ring_point(center, axis, 0.3, angle);
        CHECK(std::fabs(length(pt - center) - 0.3f) < 1e-5f);
        CHECK(std::fabs(dot(pt - center, axis)) < 1e-5f);
        double sx = 0, sy = 0, depth = 0;
        REQUIRE(cam.project(pt, sx, sy, depth));
        double measured = 0;
        REQUIRE(ring_angle(cam, sx, sy, center, axis, measured));
        CHECK(std::fabs(angle_delta(measured, angle)) < 1e-3);
    }
    // a plane hit lands on the plane, and a line parameter is the distance along the line
    double sx = 0, sy = 0, depth = 0;
    REQUIRE(cam.project(Vec3{0.3f, 1.2f, 0.1f}, sx, sy, depth));
    Vec3 hit;
    REQUIRE(plane_hit(cam, sx, sy, Vec3{0, 0, 0.1f}, Vec3{0, 0, 1}, hit));
    CHECK(std::fabs(hit.z - 0.1f) < 1e-4f);
    CHECK(std::fabs(hit.x - 0.3f) < 1e-3f);
    double s = 0;
    REQUIRE(cam.project(Vec3{0.5f, 1.0f, 0.0f}, sx, sy, depth));
    REQUIRE(line_param(cam, sx, sy, Vec3{0, 1, 0}, Vec3{1, 0, 0}, s));
    CHECK(std::fabs(s - 0.5) < 1e-3);
    CHECK(std::fabs(segment_distance(5, 5, 0, 0, 10, 0) - 5.0) < 1e-9);
    CHECK(std::fabs(segment_distance(-3, 4, 0, 0, 10, 0) - 5.0) < 1e-9);
}

TEST_CASE("limbs: a hand or a foot has a root, a mid and an end; a spine bone does not; the head aims") {
    Anim3DProject p;
    p.open();
    const Anim3DRigModel& rig = *p.model->rig();
    const Anim3DLimb leg = limb_of(rig, p.model->node_of("foot_l"));
    REQUIRE(leg.valid());
    CHECK(p.model->bone_name(leg.mid) == "shin_l");
    CHECK(p.model->bone_name(leg.root) == "thigh_l");
    CHECK_FALSE(limb_of(rig, p.model->node_of("pelvis")).valid());
    CHECK(aims_like_a_head(rig, p.model->node_of("head")));
    CHECK_FALSE(aims_like_a_head(rig, p.model->node_of("foot_l")));
    const Pose pose = p.model->pose_at(0.0);
    const Vec3 pole = default_pole(rig, pose, leg);
    const Json s = two_bone_solver(rig, leg, bone_head(rig, pose, leg.end), pole);
    CHECK(s.is_object());
    const Json look = look_at_solver(rig, p.model->node_of("head"), Vec3{0, 1.7f, 2.0f});
    CHECK(look.is_object());
}

TEST_CASE("a rig of hundreds of bones lists them with their depths, chains and keys, and follows the clip's edits") {
    Anim3DProject p;
    p.ok(
        "rig.add_chain",
        {{"path", "assets/models/hero.rig.json"}, {"part", "head"}, {"from", "head"}, {"segments", 16}, {"count", 28}});
    p.open();
    REQUIRE(p.model->has_rig());
    const std::vector<Anim3DBoneRow> rows = p.model->rows();
    REQUIRE(rows.size() > 460);
    const Rig3D& rig = p.model->rig()->rig;
    REQUIRE(rows.size() == rig.bones.size());
    for (const Anim3DBoneRow& r : rows) {
        const int parent = rig.node(r.node).parent;
        int want = 0;
        for (int n = parent; n >= 0; n = rig.node(n).parent)
            if (rig.is_bone(n)) ++want;
        CHECK(r.depth == want);
        CHECK(r.keys == p.model->key_count(r.name));
    }
    int inChains = 0;
    for (const std::string& chain : p.model->chain_names()) inChains += p.model->chain_bone_count(chain);
    CHECK(inChains == 16 * 28);

    const auto keys_of = [&](const char* bone) {
        for (const Anim3DBoneRow& r : p.model->rows())
            if (r.name == bone) return r.keys;
        return -1;
    };
    const int before = keys_of("thigh_l");
    REQUIRE(p.model->set_key("thigh_l", 0, 0.123, {30, 0, 0, 0}).ok);
    CHECK(keys_of("thigh_l") == before + 1);
    p.model->close();
    CHECK(p.model->rows().empty());
    CHECK(p.model->chain_names().empty());
}

TEST_CASE("springs: the chains of the rig swing after the clip, settle when still and start over on a scrub") {
    Anim3DProject p;
    p.ok("rig.add_chain",
         {{"path", "assets/models/hero.rig.json"}, {"part", "head"}, {"from", "head"}, {"segments", 3}});
    p.open();
    REQUIRE(p.model->has_rig());
    const std::vector<std::string> chains = p.model->chain_names();
    REQUIRE(chains.size() == 1);
    CHECK(p.model->chain_bone_count(chains[0]) == 3);
    int inChain = 0;
    for (const Anim3DBoneRow& r : p.model->rows()) {
        if (p.model->chain_of(r.node) == chains[0]) ++inChain;
    }
    CHECK(inChain == 3);
    CHECK(p.model->chain_of(p.model->node_of("head")).empty());

    SpringBones sb;
    sb.stiffness = 0.2f;
    sb.damping = 0.05f;
    p.model->set_spring_settings(sb);
    const double duration = double(p.model->clip()->duration);
    const std::uint64_t serial0 = p.model->springs_serial();
    // Play forward 40 steps: the pose is the clip's with the chain lagging behind, and each call moves the serial.
    double t = 0.1;
    p.model->springs_step(t, 0.0);
    for (int i = 0; i < 40; ++i) {
        t += 1.0 / 60.0;
        p.model->springs_step(t, 1.0 / 60.0);
    }
    CHECK(p.model->springs_serial() > serial0);
    CHECK_FALSE(p.model->springs_settled());
    // A still playhead settles the chains in a bounded number of calls (6 steps each at most).
    for (int i = 0; i < 400 && !p.model->springs_settled(); ++i) p.model->springs_step(t, 0.1);
    CHECK(p.model->springs_settled());
    // Settled: no more steps, the serial stays.
    const std::uint64_t settled = p.model->springs_serial();
    p.model->springs_step(t, 0.1);
    CHECK(p.model->springs_serial() == settled);
    // A jump (scrub) starts the chains from the pose: the result is deterministic.
    const Pose a = p.model->springs_step(std::fmod(t + 0.9, duration), 0.0);
    const Pose b = p.model->springs_step(std::fmod(t + 0.9, duration), 0.0);
    CHECK(a.rotation.size() == b.rotation.size());
    p.model->springs_reset();
    const Pose c = p.model->springs_step(0.3, 0.0);
    const Pose d = p.model->pose_at(0.3);
    REQUIRE(c.rotation.size() == d.rotation.size());
    for (std::size_t i = 0; i < c.rotation.size(); ++i) CHECK(std::fabs(c.rotation[i].w - d.rotation[i].w) < 1e-3f);
}

namespace {
bool same_pose(const Pose& a, const Pose& b) {
    return a.rotation.size() == b.rotation.size() &&
           std::memcmp(a.rotation.data(), b.rotation.data(), a.rotation.size() * sizeof(Quat)) == 0 &&
           std::memcmp(a.translation.data(), b.translation.data(), a.translation.size() * sizeof(Vec3)) == 0;
}
}  // namespace

TEST_CASE("springs: steps follow the time that passed, not the frame count") {
    Anim3DProject p;
    p.ok("rig.add_chain",
         {{"path", "assets/models/hero.rig.json"}, {"part", "head"}, {"from", "head"}, {"segments", 3}});
    p.open();
    SpringBones sb;
    sb.stiffness = 0.2f;
    sb.damping = 0.05f;
    p.model->set_spring_settings(sb);
    // Play 20 frames to set the chains swinging, then keep the playhead still at 144 Hz: steps are due every 2.4 calls, so the
    // chains settle (a call is no longer worth a whole step, nor zero steps).
    double t0 = 0.3;
    p.model->springs_step(t0, 0.0);
    for (int i = 0; i < 20; ++i) {
        t0 += 1.0 / 30.0;
        p.model->springs_step(t0, 1.0 / 60.0);
    }
    const std::uint64_t s0 = p.model->springs_serial();
    int bumps = 0, calls = 0;
    for (; calls < 3000 && !p.model->springs_settled(); ++calls) {
        const std::uint64_t before = p.model->springs_serial();
        p.model->springs_step(t0, 1.0 / 144.0);
        if (p.model->springs_serial() != before) ++bumps;
    }
    CHECK(p.model->springs_settled());
    CHECK(bumps >= 1);
    CHECK(p.model->springs_serial() > s0);
    CHECK(calls > bumps);  // not a step per call
    // Held at 144 Hz: the pose follows the held pose even when no step is due, and chains swing.
    p.model->springs_reset();
    Pose held = p.model->pose_at(0.3);
    p.model->springs_step(0.3, 0.0, &held);
    const int head = p.model->node_of("head");
    held.translation[std::size_t(head)].y += 0.5f;
    const Pose& after = p.model->springs_step(0.3, 1.0 / 144.0, &held);  // 0.42 of a step: none is due
    CHECK(after.translation[std::size_t(head)].y == doctest::Approx(held.translation[std::size_t(head)].y));
    // Playing at a quarter of the speed: 1/4 of a step per frame, so one step every fourth frame.
    p.model->springs_reset();
    double t = 0.2;
    p.model->springs_step(t, 0.0);
    const std::uint64_t base = p.model->springs_serial();
    for (int i = 0; i < 40; ++i) {
        t += 0.25 / 60.0;
        p.model->springs_step(t, 1.0 / 60.0);
    }
    const std::uint64_t ran = p.model->springs_serial() - base;
    CHECK(ran >= 9);
    CHECK(ran <= 11);
    // Playing at 144 Hz, normal speed: 60 steps per second of clip time, not one per frame.
    p.model->springs_reset();
    t = 0.1;
    p.model->springs_step(t, 0.0);
    const std::uint64_t base2 = p.model->springs_serial();
    for (int i = 0; i < 72; ++i) {
        t += 1.0 / 144.0;
        p.model->springs_step(t, 1.0 / 144.0);
    }
    const std::uint64_t ran2 = p.model->springs_serial() - base2;
    CHECK(ran2 >= 29);
    CHECK(ran2 <= 31);
}

TEST_CASE("springs: the caps run 6 steps for a long frame of a still playhead and 15 for a 0.25 s advance") {
    // The serial counts calls, not steps, so the poses are compared: a held pose is the same at every step, so the pose after one
    // long call is bit for bit the pose after as many one-step calls as the cap allows.
    Anim3DProject p;
    p.ok("rig.add_chain",
         {{"path", "assets/models/hero.rig.json"}, {"part", "head"}, {"from", "head"}, {"segments", 3}});
    p.open();
    SpringBones sb;
    sb.stiffness = 0.2f;
    sb.damping = 0.05f;
    sb.gravity = {40, 0, 0};  // the chains stand up from the head: a sideways pull keeps them swinging for many steps
    p.model->set_spring_settings(sb);
    const double one = 1.0 / 60.0;
    Pose held = p.model->pose_at(0.3);

    auto after_calls = [&](int calls, double seconds) {
        p.model->springs_reset();
        p.model->springs_step(0.3, 0.0, &held);
        Pose last;
        for (int i = 0; i < calls; ++i) last = p.model->springs_step(0.3, seconds, &held);
        return last;
    };
    const Pose one_long = after_calls(1, 5.0);  // 300 steps are due, the cap lets 6 run
    const Pose six = after_calls(6, one);       // 6 calls of 1 step
    const Pose five = after_calls(5, one);      // not enough
    const Pose twenty = after_calls(20, one);   // more than the cap
    CHECK(same_pose(one_long, six));
    CHECK_FALSE(same_pose(one_long, five));
    CHECK_FALSE(same_pose(one_long, twenty));

    // A 0.25 s advance of the playhead: 15 steps at the most, along the clip. The reference plays the same quarter second in 16
    // frames of 1/64 s (15 steps in all, a binary fraction so the accumulator is exact): the chains end close to each other, and
    // far from the pose after one step.
    REQUIRE(p.model->clip()->duration > 1.0f);
    p.model->springs_reset();
    p.model->springs_step(0.25, 0.0);
    const Pose jump = p.model->springs_step(0.5, 0.25);
    p.model->springs_reset();
    double t = 0.25;
    p.model->springs_step(t, 0.0);
    Pose frames;
    for (int i = 0; i < 16; ++i) {
        t += 1.0 / 64.0;
        frames = p.model->springs_step(t, 1.0 / 64.0);
    }
    p.model->springs_reset();
    const Pose start = p.model->springs_step(0.5, 0.0);
    double near = 0, far = 0;
    for (int n = 0; n < int(jump.rotation.size()); ++n) {
        if (p.model->chain_of(n).empty()) continue;
        const Quat& a = jump.rotation[std::size_t(n)];
        const Quat& b = frames.rotation[std::size_t(n)];
        const Quat& c = start.rotation[std::size_t(n)];
        near = std::max(
            near, double(std::fabs(a.x - b.x) + std::fabs(a.y - b.y) + std::fabs(a.z - b.z) + std::fabs(a.w - b.w)));
        far = std::max(
            far, double(std::fabs(a.x - c.x) + std::fabs(a.y - c.y) + std::fabs(a.z - c.z) + std::fabs(a.w - c.w)));
    }
    CHECK(near < 0.05);
    CHECK(far > near * 2.0);
}

TEST_CASE("springs: the same calls give the same poses, a loop wrap and a new revision are handled") {
    Anim3DProject x, y;
    for (Anim3DProject* p : {&x, &y}) {
        p->ok("rig.add_chain",
              {{"path", "assets/models/hero.rig.json"}, {"part", "head"}, {"from", "head"}, {"segments", 3}});
        p->open();
        SpringBones sb;
        sb.stiffness = 0.3f;
        p->model->set_spring_settings(sb);
    }
    const double dur = double(x.model->clip()->duration);
    REQUIRE(x.model->clip()->loop);
    double t = dur - 0.05;
    Pose pa, pb;
    for (int i = 0; i < 20; ++i) {  // crosses the end of the clip
        t += 1.0 / 60.0;
        if (t > dur) t -= dur;
        pa = x.model->springs_step(t, 1.0 / 60.0);
        pb = y.model->springs_step(t, 1.0 / 60.0);
    }
    CHECK(same_pose(pa, pb));
    CHECK(x.model->springs_serial() >= 15);  // the wrap did not reset the chains (a reset is one step, not a run)
    // A held pose follows the same rules in both.
    Pose held = x.model->pose_at(0.2);
    pa = x.model->springs_step(0.2, 0.1, &held);
    pb = y.model->springs_step(0.2, 0.1, &held);
    CHECK(same_pose(pa, pb));
    // A new revision (the clip written again) starts the chains over: the next pose equals a fresh model's first one.
    x.ok("anim3d.set_clip", {{"path", kClip}, {"doc", "again"}});
    REQUIRE(x.model->reload());
    Anim3DProject z;
    z.ok("rig.add_chain",
         {{"path", "assets/models/hero.rig.json"}, {"part", "head"}, {"from", "head"}, {"segments", 3}});
    z.open();
    SpringBones sb;
    sb.stiffness = 0.3f;
    z.model->set_spring_settings(sb);
    pa = x.model->springs_step(0.4, 1.0 / 60.0);
    pb = z.model->springs_step(0.4, 1.0 / 60.0);
    CHECK(same_pose(pa, pb));
}

TEST_CASE("shapes: a weights track is listed by target, keyed by node and target, and its value reaches the pose") {
    Anim3DProject p;
    p.open();
    CHECK(p.model->shapes(0.0).empty());  // the walk animates no morph target and no entity names any
    p.model->set_shape_names({"smile", "blink"});
    REQUIRE(p.model->shapes(0.0).size() == 2);
    CHECK_FALSE(p.model->shapes(0.0)[0].driven);

    // The node that carries the mesh: unknown for this rig (no node of it has morph targets), then the one the picked entity's
    // model names, then (once the clip has a weights track) the track's own.
    CHECK(p.model->shape_node().empty());
    p.model->set_shape_node("head");
    CHECK(p.model->shape_node() == "head");

    // The panel hands the picked entity's weights over each frame: they replace every held value, so the sliders follow an undo, an
    // entity with a saved weight and another entity.
    p.model->set_shape_preview("smile", 0.9f);
    p.model->set_shape_values({{"smile", 0.25f}, {"blink", 0.5f}});
    CHECK(p.model->shape_value("smile", 0.0) == doctest::Approx(0.25));
    CHECK(p.model->shape_value("blink", 0.0) == doctest::Approx(0.5));
    p.model->set_shape_values({{"smile", 0.1f}});  // the previous value of an undone edit
    CHECK(p.model->shape_value("smile", 0.0) == doctest::Approx(0.1));
    CHECK(p.model->shape_value("blink", 0.0) == 0.0f);  // a target the new entity does not hold is back at 0
    p.model->set_shape_values({});
    CHECK(p.model->shape_value("smile", 0.0) == 0.0f);

    // a slider value is a preview: it reaches the pose, never the file
    const std::string before = p.text();
    p.model->set_shape_preview("smile", 0.4f);
    CHECK(p.model->shape_value("smile", 0.0) == doctest::Approx(0.4));
    {
        const Pose pose = p.model->pose_at(0.1);
        const float* w = pose.find_weight("smile");
        REQUIRE(w != nullptr);
        CHECK(*w == doctest::Approx(0.4));
    }
    CHECK(p.text() == before);

    // Key shape: a key with the value the preview shows makes the track
    const Anim3DEdit first = p.model->key_sampled("face", kChannelWeights, 0.2, "smile");
    REQUIRE_MESSAGE(first.ok, first.error);
    CHECK(p.model->shape_driven("smile"));
    CHECK(p.model->track_index("face", kChannelWeights, "smile") >= 0);
    CHECK(p.model->track_index("face", kChannelWeights, "blink") < 0);
    CHECK(p.model->track_index("face", 0) < 0);  // not a rotation track
    CHECK(p.model->shape_node() == "face");
    const ClipKey* ck = p.model->key_at(Key3D{"face", kChannelWeights, 200, "smile"});
    REQUIRE(ck);
    CHECK(ck->value[0] == doctest::Approx(0.4));
    CHECK(p.model->key_at(Key3D{"face", kChannelWeights, 200, "blink"}) == nullptr);
    CHECK(p.model->key_at(Key3D{"face", 0, 200}) == nullptr);

    // a second key by value; the clip now drives the target, so the pose follows it and the rows say so
    const Anim3DEdit second = p.model->set_key("face", kChannelWeights, 0.6, {1.0f, 0, 0, 0}, {}, "smile");
    REQUIRE_MESSAGE(second.ok, second.error);
    {
        const Pose pose = p.model->pose_at(0.4);
        const float* w = pose.find_weight("smile");
        REQUIRE(w != nullptr);
        CHECK(*w == doctest::Approx(0.7));  // halfway between 0.4 and 1
    }
    const std::vector<Anim3DShapeRow> rows = p.model->shapes(0.6);
    REQUIRE(rows.size() == 2);
    CHECK(rows[0].target == "smile");
    CHECK(rows[0].driven);
    CHECK(rows[0].keys == 2);
    CHECK(rows[0].value == doctest::Approx(1.0));
    CHECK_FALSE(rows[1].driven);

    // a node's key count is its transform keys: the weights keys are counted per shape (rows[0].keys), not under the node
    CHECK(p.model->key_count("face") == 0);
    CHECK(p.model->rows().size() > 0);
    for (const Anim3DBoneRow& r : p.model->rows()) CHECK(r.keys == p.model->key_count(r.name));

    // keys by target: move one, ease it, delete it
    const Key3D k{"face", kChannelWeights, 600, "smile"};
    const Json refs = key3d_refs({k});
    CHECK(refs[0]["channel"] == "weights");
    CHECK(refs[0]["target"] == "smile");
    CHECK(std::string(channel3d_short(kChannelWeights)) == "shape");
    CHECK(track3d_id("face", kChannelWeights, "smile") == "face:3:smile");
    CHECK(track3d_id("thigh_l", 0, "") == "thigh_l:0");
    CHECK(Key3D{"face", 3, 100, "a"} < Key3D{"face", 3, 100, "b"});
    CHECK_FALSE(Key3D{"face", 3, 100, "a"} == Key3D{"face", 3, 100, "b"});
    const Anim3DEdit moved = p.model->move_keys({k}, 0.1);
    REQUIRE_MESSAGE(moved.ok, moved.error);
    CHECK(p.model->key_at(Key3D{"face", kChannelWeights, 700, "smile"}) != nullptr);
    CHECK(p.model->key_at(k) == nullptr);
    const Anim3DEdit eased = p.model->set_interp({Key3D{"face", kChannelWeights, 700, "smile"}}, "step");
    REQUIRE_MESSAGE(eased.ok, eased.error);
    CHECK(key3d_interp(*p.model->key_at(Key3D{"face", kChannelWeights, 700, "smile"})) == "step");
    p.undo(eased);
    p.undo(moved);
    CHECK(p.model->key_at(k) != nullptr);

    // a typed value outside 0..1 is kept
    REQUIRE(p.model->set_key("face", kChannelWeights, 0.6, {1.5f, 0, 0, 0}, {}, "smile").ok);
    CHECK(p.model->key_at(k)->value[0] == doctest::Approx(1.5));

    const Anim3DEdit gone = p.model->remove_keys({k, Key3D{"face", kChannelWeights, 200, "smile"}});
    REQUIRE_MESSAGE(gone.ok, gone.error);
    CHECK_FALSE(p.model->shape_driven("smile"));
    CHECK(p.model->clip()->tracks.size() > 0);  // the walk's own tracks stay
    for (const Anim3DTrack& t : p.model->clip()->tracks) CHECK(t.channel != Anim3DChannel::Weights);
}
