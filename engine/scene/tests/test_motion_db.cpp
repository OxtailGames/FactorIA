// The motion database builder, its file and its holes (anim3d_motion_db.cpp, M115.4).
#include <doctest.h>

#include <cmath>
#include <memory>

#include "fa/scene/anim3d.h"
#include "fa/scene/anim3d_gen.h"
#include "fa/scene/anim3d_motion_db.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/rig3d.h"
#include "fa/scene/rig_doc.h"
#include "fa/scene/rig_fit.h"
#include "fa/scene/rig_glb.h"
#include "fa/scene/serialize.h"

using namespace fa;

namespace {

Json J(const char* text) { return parse_json(text, "test").value(); }

const char* kPerson = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.36,0.2,0.2],"position":[0,0.95,0],"part":"pelvis"},
  {"op":"box","size":[0.4,0.5,0.22],"position":[0,1.3,0],"part":"torso"},
  {"op":"box","size":[0.1,0.1,0.1],"position":[0,1.6,0],"part":"neck"},
  {"op":"box","size":[0.22,0.25,0.22],"position":[0,1.77,0.02],"part":"head"},
  {"op":"box","size":[0.7,0.1,0.1],"position":[0.55,1.5,0],"part":"arm_l"},
  {"op":"box","size":[0.7,0.1,0.1],"position":[-0.55,1.5,0],"part":"arm_r"},
  {"op":"box","size":[0.14,0.9,0.14],"position":[0.11,0.45,0],"part":"leg_l"},
  {"op":"box","size":[0.14,0.9,0.14],"position":[-0.11,0.45,0],"part":"leg_r"}]})";

struct Baked {
    std::vector<std::uint8_t> glb;
    std::unique_ptr<SkeletonAsset> sk;
    Rig3D rig;
};

std::shared_ptr<Baked> person() {
    static std::shared_ptr<Baked> out = [] {
        auto doc = parse_model_doc(J(kPerson), "t.model.json");
        REQUIRE(doc.ok());
        auto b = evaluate_model(*doc);
        REQUIRE(b.ok());
        auto rd = parse_rig_doc(J(R"({"format":"factoria.rig/1","model":"p.model.json","template":"humanoid"})"),
                                "t.rig.json");
        REQUIRE(rd.ok());
        auto fit = fit_rig(*rd, b->data);
        REQUIRE(fit.ok());
        auto bytes = rig_to_glb(b->data, *fit, "x.rig.glb");
        REQUIRE(bytes.ok());
        auto r = std::make_shared<Baked>();
        r->glb = *bytes;
        auto sk = parse_skeleton(r->glb, "x.rig.glb");
        REQUIRE(sk.ok());
        r->sk = std::make_unique<SkeletonAsset>(std::move(*sk));
        r->rig = make_rig3d(*r->sk);
        return r;
    }();
    return out;
}

std::shared_ptr<const Anim3DClip> generate(const char* kind, const char* params = "{}") {
    auto r = generate_anim3d(person()->rig, kind, J(params));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return std::make_shared<const Anim3DClip>(std::move(*r));
}

MotionDbSource source(const std::string& path, std::shared_ptr<const Anim3DClip> clip) {
    return {path, std::move(clip)};
}

MotionDb build(const std::vector<MotionDbSource>& sources, const MotionDbOptions& o = {}) {
    auto r = build_motion_db(*person()->sk, sources, o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return *r;
}

}  // namespace

TEST_CASE("motion db: a generated walk has the walk's speed and a straight trajectory") {
    auto walk = generate("walk");
    const float speed = walk->groundSpeed;
    REQUIRE(speed > 0.5f);
    MotionDbOptions o;
    o.mirror = false;
    const MotionDb db = build({source("anim/p_walk.anim.json", walk)}, o);
    CHECK(db.entries.size() == db.features.size());
    CHECK(db.entries.size() == std::size_t(std::floor(walk->duration * 30.0f + 0.5f)));
    for (std::size_t i = 0; i < db.features.size(); ++i) {
        const MotionFeature& f = db.features[i];
        // the root heads +Z: the trajectory at 0.2 / 0.4 / 0.6 s is speed x time ahead, no sideways drift, no turn
        for (std::size_t k = 0; k < 3; ++k) {
            CHECK(f.trajectory[4 * k + 0] == doctest::Approx(0.0f).epsilon(1e-3).scale(1.0));
            CHECK(f.trajectory[4 * k + 1] == doctest::Approx(speed * kMotionTrajectoryTimes[k]).epsilon(1e-3));
            CHECK(f.trajectory[4 * k + 2] == doctest::Approx(0.0f).scale(1.0));
            CHECK(f.trajectory[4 * k + 3] == doctest::Approx(1.0f));
        }
        // the hips travel at the walk's speed (a little bounce up and down, none sideways to speak of)
        CHECK(f.hips[2] == doctest::Approx(speed).epsilon(0.05));
    }
    // tags: the generator's kind, the file stem, loop
    REQUIRE(db.entries[0].tags.size() >= 3);
    CHECK(db.entries[0].tags[0] == "walk");
    CHECK(db.entries[0].tags[2] == "loop");
}

TEST_CASE("motion db: the mirrored copy of a row mirrors it and is flagged") {
    auto walk = generate("walk");
    const MotionDb db = build({source("anim/p_walk.anim.json", walk)});
    const std::size_t n = db.entries.size() / 2;
    REQUIRE(n > 0);
    CHECK(db.entries.size() == 2 * n);
    for (std::size_t i = 0; i < n; ++i) {
        CHECK_FALSE(db.entries[i].mirrored);
        CHECK(db.entries[n + i].mirrored);
        CHECK(db.entries[n + i].frame == db.entries[i].frame);
        const MotionFeature& a = db.features[i];
        const MotionFeature& b = db.features[n + i];
        CHECK(b.hips[0] == doctest::Approx(-a.hips[0]));
        CHECK(b.hips[2] == doctest::Approx(a.hips[2]));
        CHECK(b.feet[0] == doctest::Approx(-a.feet[6]));  // the new left foot is the old right one, mirrored
        CHECK(b.feet[2] == doctest::Approx(a.feet[8]));
        CHECK(b.feet[6] == doctest::Approx(-a.feet[0]));
    }
    // a mirrored real left foot is where the model's right foot is: the rig is symmetric
    const MotionFeature& a = db.features[0];
    CHECK(a.feet[0] == doctest::Approx(-a.feet[6]).epsilon(0.02));
    // and a database built without mirror has half the rows
    MotionDbOptions o;
    o.mirror = false;
    CHECK(build({source("anim/p_walk.anim.json", walk)}, o).entries.size() == n);
}

TEST_CASE("motion db: a left turn turns the trajectory towards +X (the character's left)") {
    auto turn = generate("turn", R"({"angle":90,"duration":1})");
    MotionDbOptions o;
    o.mirror = false;
    const MotionDb db = build({source("anim/p_turn.anim.json", turn)}, o);
    // the facing changes: sin of the facing change at 0.6 s is clearly positive for the first row
    CHECK(db.features[0].trajectory[10] > 0.5f);
    const MotionDb both = build({source("anim/p_turn.anim.json", turn)});
    const std::size_t n = both.entries.size() / 2;
    CHECK(both.features[n].trajectory[10] == doctest::Approx(-both.features[0].trajectory[10]));
}

TEST_CASE("motion db: the same input gives the same bytes, and `scale` is the spread of every dimension") {
    auto walk = generate("walk");
    auto run = generate("run");
    const std::vector<MotionDbSource> src{source("anim/p_walk.anim.json", walk), source("anim/p_run.anim.json", run)};
    MotionDb a = build(src), b = build(src);
    a.rig = b.rig = "assets/models/p.rig.glb";
    CHECK(dump_json(motion_db_to_json(a)) == dump_json(motion_db_to_json(b)));
    CHECK(a.clips[0].hash == anim3d_content_hash(*walk));
    CHECK(a.clips[0].hash != a.clips[1].hash);

    // scale: the standard deviation of each dimension over all rows, at least 1e-4
    bool anyBig = false;
    for (std::size_t d = 0; d < kMotionFeatureFloats; ++d) {
        double mean = 0.0;
        for (const MotionFeature& f : a.features) mean += f.flat()[d];
        mean /= double(a.features.size());
        double var = 0.0;
        for (const MotionFeature& f : a.features) var += (f.flat()[d] - mean) * (f.flat()[d] - mean);
        const double sd = std::sqrt(var / double(a.features.size()));
        CHECK(a.scale[d] == doctest::Approx(std::max(sd, 1e-4)).epsilon(1e-3).scale(1.0));
        CHECK(a.scale[d] >= 1e-4f);
        if (a.scale[d] > 0.05f) anyBig = true;
    }
    CHECK(anyBig);
}

TEST_CASE("motion db: the file round-trips and keeps `scale`") {
    auto walk = generate("walk");
    MotionDb a = build({source("anim/p_walk.anim.json", walk)});
    a.rig = "assets/models/p.rig.glb";
    const Json j = motion_db_to_json(a);
    CHECK(j["format"] == "factoria.motiondb/1");
    CHECK(j["scale"].size() == kMotionFeatureFloats);
    auto back = motion_db_from_json(j, "x.motiondb.json");
    REQUIRE_MESSAGE(back.ok(), (back.ok() ? std::string() : back.error().to_string()));
    CHECK(back->rig == a.rig);
    CHECK(back->entries.size() == a.entries.size());
    CHECK(back->clips[0].hash == a.clips[0].hash);
    for (std::size_t d = 0; d < kMotionFeatureFloats; ++d) CHECK(back->scale[d] == doctest::Approx(a.scale[d]));
    CHECK(back->entries.back().mirrored);
    CHECK(back->entries[0].tags == a.entries[0].tags);
    CHECK(dump_json(motion_db_to_json(*back)) == dump_json(j));
}

TEST_CASE("motion db: a damaged file is an error that names the file and the pointer") {
    auto walk = generate("walk");
    MotionDb a = build({source("anim/p_walk.anim.json", walk)});
    const Json good = motion_db_to_json(a);
    auto expect_error = [&](Json j, const char* pointer) {
        auto r = motion_db_from_json(j, "bad.motiondb.json");
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().to_string().find("bad.motiondb.json") != std::string::npos);
        CHECK(r.error().to_string().find(pointer) != std::string::npos);
    };
    Json j = good;
    j["format"] = "factoria.motiondb/9";
    expect_error(j, "/format");
    j = good;
    j["rate"] = 0;
    expect_error(j, "/rate");
    j = good;
    j["features"].erase(j["features"].begin());
    expect_error(j, "/features");
    j = good;
    j["entries"]["clip"][0] = 99;
    expect_error(j, "/entries/clip/0");
    j = good;
    j["scale"].erase(j["scale"].begin());
    expect_error(j, "/scale");
    j = good;
    j["entries"]["frame"].erase(j["entries"]["frame"].begin());
    expect_error(j, "/entries/frame");
    j = good;
    j["features"][3] = "x";
    expect_error(j, "/features/3");
    CHECK_FALSE(motion_db_from_json(Json::array(), "bad.motiondb.json").ok());
    // every error of the file says how to fix it
    for (const char* key : {"/entries", "/features", "/scale"}) {
        Json broken = good;
        broken.erase(std::string(key).substr(1));
        auto r = motion_db_from_json(broken, "bad.motiondb.json");
        REQUIRE_FALSE(r.ok());
        CHECK_FALSE(r.error().hint.empty());
    }
    Json badFrame = good;
    badFrame["entries"]["frame"][0] = 0.5;
    auto rf = motion_db_from_json(badFrame, "bad.motiondb.json");
    REQUIRE_FALSE(rf.ok());
    CHECK_FALSE(rf.error().hint.empty());
}

TEST_CASE("motion db: tag sets are written once, in the order they first appear, and read back to the same rows") {
    auto walk = generate("walk");
    MotionDbOptions o;
    o.tags = {"a"};
    MotionDb db = build({source("anim/p_walk.anim.json", walk)}, o);
    REQUIRE(db.entries.size() > 10);
    for (std::size_t i = 0; i < db.entries.size(); ++i)
        if (i % 3 == 0) db.entries[i].tags = {"other"};  // alternating sets: the index of an earlier set is found again
    const Json j = motion_db_to_json(db);
    CHECK(j["tagSets"].size() >= 2);
    auto back = motion_db_from_json(j, "x.motiondb.json");
    REQUIRE(back.ok());
    for (std::size_t i = 0; i < db.entries.size(); ++i) CHECK(back->entries[i].tags == db.entries[i].tags);
    CHECK(motion_db_to_json(*back).dump() == j.dump());
}

TEST_CASE("motion db: inputs the builder refuses say what to change") {
    auto walk = generate("walk");
    auto err = [&](const std::vector<MotionDbSource>& s, const MotionDbOptions& o = {}) {
        auto r = build_motion_db(*person()->sk, s, o);
        REQUIRE_FALSE(r.ok());
        return r.error().to_string();
    };
    CHECK(err({}).find("no clips") != std::string::npos);
    CHECK(err({source("a", walk), source("a", walk)}).find("twice") != std::string::npos);
    {  // two spellings of one file (Windows and macOS) are one clip, and the error names both
        const std::string both = err({source("anim/a.anim.json", walk), source("anim/A.anim.json", walk)});
        CHECK(both.find("anim/a.anim.json") != std::string::npos);
        CHECK(both.find("anim/A.anim.json") != std::string::npos);
        CHECK(both.find("case") != std::string::npos);
    }
    {  // a clip that was not loaded says how to fix it
        MotionDbSource none;
        none.path = "anim/gone.anim.json";
        auto r = build_motion_db(*person()->sk, {none}, {});
        REQUIRE_FALSE(r.ok());
        CHECK_FALSE(r.error().hint.empty());
    }
    MotionDbOptions o;
    o.footL = "foot_lef";
    const std::string e = err({source("a", walk)}, o);
    CHECK(e.find("foot_lef") != std::string::npos);
    // a clip for a bone the rig does not have
    auto wrong = std::make_shared<Anim3DClip>(*walk);
    wrong->tracks[0].bone = "no_such_bone";
    CHECK(err({source("a", wrong)}).find("no_such_bone") != std::string::npos);
    // the size cap, checked before any row is made: six one-hour clips would make over a million rows
    auto hour = std::make_shared<Anim3DClip>(*walk);
    hour->duration = 3600.0f;
    std::vector<MotionDbSource> many;
    for (int i = 0; i < 6; ++i) many.push_back(source("clip" + std::to_string(i), hour));
    const std::string cap = err(many);
    CHECK(cap.find("rows") != std::string::npos);
    CHECK(cap.find("1000000") != std::string::npos);
}

TEST_CASE("motion db: the holes of a walk-only database name the clips that fill them") {
    auto walk = generate("walk");
    MotionDb db = build({source("anim/p_walk.anim.json", walk)});
    db.rig = "assets/models/p.rig.glb";
    const std::vector<MotionDbHole> holes = find_motion_db_holes(db);
    bool idle = false, run3 = false, run5 = false, turn90 = false, start = false, stop = false, walk14 = false;
    for (const MotionDbHole& h : holes) {
        if (h.kind == "idle") idle = true;
        if (h.kind == "walk") walk14 = true;
        if (h.kind == "run" && h.speed == 3.0f) run3 = true;
        if (h.kind == "run" && h.speed == 5.0f) run5 = true;
        if (h.kind == "turn" && h.turn == 90.0f) turn90 = true;
        if (h.kind == "start") start = true;
        if (h.kind == "stop") stop = true;
        if (h.kind == "start" || h.kind == "stop") {
            CHECK(h.generateCall.is_null());
            CHECK_FALSE(h.note.empty());
        } else {
            // every ready call runs: the generator accepts its kind and parameters
            REQUIRE(h.generateCall.is_object());
            CHECK(h.generateCall["rig"] == "assets/models/p.rig.glb");
            auto r =
                generate_anim3d(person()->rig, h.generateCall["kind"].get<std::string>(), h.generateCall["params"]);
            CHECK_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
        }
    }
    CHECK(idle);
    CHECK(run3);
    CHECK(run5);
    CHECK(turn90);
    CHECK(start);
    CHECK(stop);
    CHECK_FALSE(walk14);  // the walk covers 1.4 m/s... when its own speed is in the bin
    // adding the clips the holes name covers them
    std::vector<MotionDbSource> src{source("anim/p_walk.anim.json", walk)};
    int n = 0;
    for (const MotionDbHole& h : holes) {
        if (!h.generateCall.is_object()) continue;
        auto r = generate_anim3d(person()->rig, h.generateCall["kind"].get<std::string>(), h.generateCall["params"]);
        REQUIRE(r.ok());
        src.push_back(
            source("anim/c" + std::to_string(n++) + ".anim.json", std::make_shared<const Anim3DClip>(std::move(*r))));
    }
    MotionDb more = build(src);
    more.rig = db.rig;
    std::size_t left = 0;
    for (const MotionDbHole& h : find_motion_db_holes(more))
        if (h.generateCall.is_object()) ++left;
    CHECK(left == 0);
}
