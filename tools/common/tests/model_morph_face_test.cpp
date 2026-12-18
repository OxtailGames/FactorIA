// model.morph.face and the face generator (docs/MODELING.md, "Face morph targets"): every shape from the landmarks of a humanoid-like
// model, the names LipSync and Face find, where each shape moves vertices, mirror symmetry, deterministic bakes, hand-made morphs left
// alone, the teaching errors, the budget and the check.
#include <doctest.h>

#include <cmath>

#include "asset_test_helpers.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/viseme.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/model_morph.h"
#include "fa/tooling/model_morph_face.h"

using namespace fa;
using namespace fa::testing;

namespace {

const char* kDoc = "assets/models/hero.model.json";
const char* kGlb = "assets/models/hero.glb";

// a person: body parts, a head with eyeball, brow and mouth parts; the knob moves the pelvis (a hand-made morph source)
std::string hero_text(const std::string& extra = {}) {
    return std::string(R"({"format":"factoria.model/1",)") + extra + R"(
  "knobs":{"belly":{"default":0.36,"min":0.2,"max":1,"doc":"Pelvis width."}},
  "nodes":[
  {"op":"box","size":[{"$knob":"belly"},0.2,0.2],"position":[0,0.95,0],"part":"pelvis"},
  {"op":"box","size":[0.4,0.5,0.22],"position":[0,1.3,0],"part":"torso"},
  {"op":"box","size":[0.1,0.1,0.1],"position":[0,1.6,0],"part":"neck"},
  {"op":"box","size":[0.22,0.25,0.22],"position":[0,1.77,0.02],"part":"head","segments":[4,4,4]},
  {"op":"box","size":[0.03,0.03,0.03],"position":[0.05,1.8,0.13],"part":"eye_l"},
  {"op":"box","size":[0.03,0.03,0.03],"position":[-0.05,1.8,0.13],"part":"eye_r"},
  {"op":"box","size":[0.08,0.02,0.02],"position":[0,1.71,0.13],"part":"mouth"},
  {"op":"box","size":[0.04,0.01,0.02],"position":[0.05,1.84,0.13],"part":"brow_l"},
  {"op":"box","size":[0.04,0.01,0.02],"position":[-0.05,1.84,0.13],"part":"brow_r"}]})";
}

struct Hero {
    AssetsProject p;
    explicit Hero(const std::string& extra = {}, bool detect = true) {
        write_all(p.file(kDoc), hero_text(extra));
        if (detect) p.ok("model.face", {{"path", kDoc}, {"detect", true}});
    }
    Json read() const { return parse_json(read_all(p.file(kDoc)), kDoc).value(); }
};

struct Evaluated {
    ModelDoc doc;
    ModelBuild build;
    ModelMorphEvaluation eval;
    const MeshMorphTarget* find(const std::string& name) const {
        for (const MeshMorphTarget& t : eval.morphs.targets)
            if (t.name == name) return &t;
        return nullptr;
    }
};

Evaluated evaluate(const Hero& h) {
    Evaluated e;
    auto parsed = parse_model_doc(h.read(), kDoc);
    REQUIRE_MESSAGE(parsed.ok(), (parsed.ok() ? std::string() : parsed.error().to_string()));
    e.doc = std::move(*parsed);
    auto built = evaluate_model(e.doc);
    REQUIRE(built.ok());
    e.build = std::move(*built);
    auto eval = evaluate_model_morphs(h.p.dir, kDoc, e.doc, e.build);
    REQUIRE_MESSAGE(eval.ok(), (eval.ok() ? std::string() : eval.error().to_string()));
    e.eval = std::move(*eval);
    return e;
}

bool moved(const MeshMorphTarget& t, std::size_t i) {
    return t.positions[3 * i] != 0 || t.positions[3 * i + 1] != 0 || t.positions[3 * i + 2] != 0;
}

Vec3 pos(const Evaluated& e, std::size_t i) {
    const auto& P = e.build.data.positions;
    return {P[3 * i], P[3 * i + 1], P[3 * i + 2]};
}

std::string part_of_vertex(const Evaluated& e, std::size_t v) {
    for (const MeshSubmesh& sm : e.build.data.submeshes)
        for (std::uint32_t k = sm.start; k < sm.start + sm.count; ++k)
            if (e.build.data.indices[k] == v) return sm.part;
    return {};
}

// every delta of `a` equals the mirror (x negated) of the delta of `b` at the mirrored vertex
bool mirrored(const Evaluated& e, const MeshMorphTarget& a, const MeshMorphTarget& b) {
    const std::size_t n = e.build.data.vertex_count();
    for (std::size_t i = 0; i < n; ++i) {
        const Vec3 p = pos(e, i);
        bool found = false;
        for (std::size_t j = 0; j < n && !found; ++j) {
            const Vec3 q = pos(e, j);
            if (std::fabs(q.x + p.x) > 1e-4f || std::fabs(q.y - p.y) > 1e-4f || std::fabs(q.z - p.z) > 1e-4f) continue;
            found = true;
            if (std::fabs(a.positions[3 * i] + b.positions[3 * j]) > 5e-4f ||
                std::fabs(a.positions[3 * i + 1] - b.positions[3 * j + 1]) > 5e-4f ||
                std::fabs(a.positions[3 * i + 2] - b.positions[3 * j + 2]) > 5e-4f)
                return false;
        }
        if (!found) return false;
    }
    return true;
}

std::string error_text(const CommandResult& r) { return r.error.dump(); }

// `target` equals the weighted sum of the channel targets of viseme `v`
void check_viseme_is_channel_sum(const Evaluated& e, const char* target, Viseme v) {
    const MeshMorphTarget* t = e.find(target);
    REQUIRE(t);
    const FaceWeights& w = viseme_channel_weights(v);
    std::vector<float> want(t->positions.size(), 0.0f);
    for (int c = 0; c < kFaceChannelCount; ++c) {
        if (w[std::size_t(c)] == 0) continue;
        const MeshMorphTarget* ch = e.find(std::string(face_channel_name(FaceChannel(c))));
        REQUIRE_MESSAGE(ch, face_channel_name(FaceChannel(c)));
        for (std::size_t k = 0; k < want.size(); ++k) want[k] += w[std::size_t(c)] * ch->positions[k];
    }
    for (std::size_t k = 0; k < want.size(); ++k) CHECK_MESSAGE(std::fabs(t->positions[k] - want[k]) < 2e-5f, target);
}

}  // namespace

TEST_CASE("model.morph.face: every shape is made and every name resolves for LipSync and Face") {
    Hero h;
    const Json r = h.p.ok("model.morph.face", {{"path", kDoc}});
    const std::size_t shapes = face_morph_shapes().size();
    CHECK(shapes == 33);
    CHECK_MESSAGE(r["targets"].size() == shapes, r["skipped"].dump());
    CHECK(r["skipped"].empty());
    for (const Json& t : r["targets"]) {
        CHECK(t["movedVertices"].get<int>() > 0);
        CHECK(t["maxDisplacement"].get<double>() > 0);
    }
    const Evaluated e = evaluate(h);
    std::vector<std::string> names;
    for (const ModelMorph& m : e.doc.morphs) names.push_back(m.name);
    const FaceMorphMap map = resolve_face_morphs(names);
    CHECK(map.has_visemes());
    CHECK(map.has_channels());
    for (int v = 1; v < kVisemeCount; ++v) CHECK_MESSAGE(!map.viseme[std::size_t(v)].empty(), viseme_name(Viseme(v)));
    for (int c = 0; c < kFaceChannelCount; ++c) {
        const bool look = c == int(FaceChannel::lookX) || c == int(FaceChannel::lookY);
        CHECK_MESSAGE(!map.channel[std::size_t(c)].empty(), face_channel_name(FaceChannel(c)));
        if (look) CHECK_MESSAGE(!map.channelNegative[std::size_t(c)].empty(), face_channel_name(FaceChannel(c)));
    }
    CHECK(e.eval.morphs.targets.size() == shapes);
}

TEST_CASE(
    "face shapes: jawOpen moves only vertices below the mouth line and none of the neck; blinks stay at the eye") {
    Hero h;
    h.p.ok("model.morph.face", {{"path", kDoc}});
    const Evaluated e = evaluate(h);
    const MeshMorphTarget* jaw = e.find("jawOpen");
    REQUIRE(jaw);
    const ModelFaceLandmark* mouth = e.doc.face->find("mouth");
    REQUIRE(mouth);
    std::size_t count = 0;
    for (std::size_t i = 0; i < e.build.data.vertex_count(); ++i) {
        if (!moved(*jaw, i)) continue;
        ++count;
        CHECK(pos(e, i).y < mouth->at.y + 1e-4f);
        CHECK(part_of_vertex(e, i) != "neck");
        CHECK(part_of_vertex(e, i) != "torso");
    }
    CHECK(count > 0);
    // the chin (the lowest, most forward vertex of the head) turns most of the angle (about 87%), not the 14% a falloff from the hinge gave
    const ModelFaceLandmark* hinge = e.doc.face->find("jaw");
    REQUIRE(hinge);
    std::size_t chin = 0;
    float best = 1e9f;
    for (std::size_t i = 0; i < e.build.data.vertex_count(); ++i)
        if (part_of_vertex(e, i) == "head" &&
            pos(e, i).y - 0.01f * pos(e, i).z + 0.5f * std::fabs(pos(e, i).x) < best) {
            best = pos(e, i).y - 0.01f * pos(e, i).z +
                   0.5f * std::fabs(pos(e, i).x);  // the middle of the lowest front edge
            chin = i;
        }
    const Vec3 d = pos(e, chin) - hinge->at;
    const float full =
        2.0f * std::sqrt(d.y * d.y + d.z * d.z) * std::sin(0.35f / 2.0f);  // a turn of 0.35 rad about the X axis
    const Vec3 moveChin{jaw->positions[3 * chin], jaw->positions[3 * chin + 1], jaw->positions[3 * chin + 2]};
    CHECK_MESSAGE(length(moveChin) > 0.8f * full, "chin moves ", length(moveChin), " m of ", full, " m, at ",
                  pos(e, chin).x, " ", pos(e, chin).y, " ", pos(e, chin).z, " hinge ", hinge->at.y, " ", hinge->at.z,
                  " r ", hinge->radius);
    CHECK(length(moveChin) > 0.02f);
    for (const char* name : {"blinkL", "blinkR"}) {
        const MeshMorphTarget* blink = e.find(name);
        REQUIRE(blink);
        const ModelFaceLandmark* eye = e.doc.face->find(name == std::string("blinkL") ? "eyeL" : "eyeR");
        REQUIRE(eye);
        for (std::size_t i = 0; i < e.build.data.vertex_count(); ++i)
            if (moved(*blink, i)) {
                const std::string part = part_of_vertex(e, i);
                CHECK((part == *eye->part));  // an eyeball part is squashed: nothing else moves
                CHECK(length(pos(e, i) - eye->at) <= 0.05f);
            }
    }
}

TEST_CASE("face shapes: left and right shapes are mirror images") {
    Hero h;
    h.p.ok("model.morph.face", {{"path", kDoc}});
    const Evaluated e = evaluate(h);
    for (auto [l, r] : {std::pair{"blinkL", "blinkR"}, {"squintL", "squintR"}, {"browUpL", "browUpR"}}) {
        const MeshMorphTarget *a = e.find(l), *b = e.find(r);
        REQUIRE(a);
        REQUIRE(b);
        CHECK_MESSAGE(mirrored(e, *a, *b), l);
    }
    // the shapes that belong to both sides are symmetric on their own
    for (const char* name :
         {"smile", "frown", "browDown", "browInnerUp", "mouthWide", "cheekPuff", "jawOpen", "viseme_aa"}) {
        const MeshMorphTarget* t = e.find(name);
        REQUIRE(t);
        CHECK_MESSAGE(mirrored(e, *t, *t), name);
    }
}

TEST_CASE("face shapes: a viseme is the blend of its channel shapes") {
    Hero h;
    h.p.ok("model.morph.face", {{"path", kDoc}});
    const Evaluated e = evaluate(h);
    const MeshMorphTarget* v = e.find("viseme_e");
    REQUIRE(v);
    const FaceWeights& w = viseme_channel_weights(Viseme::E);
    std::vector<float> want(v->positions.size(), 0.0f);
    int used = 0;
    for (int c = 0; c < kFaceChannelCount; ++c) {
        if (w[std::size_t(c)] == 0) continue;
        const MeshMorphTarget* t = e.find(std::string(face_channel_name(FaceChannel(c))));
        REQUIRE_MESSAGE(t, face_channel_name(FaceChannel(c)));
        ++used;
        for (std::size_t k = 0; k < want.size(); ++k) want[k] += w[std::size_t(c)] * t->positions[k];
    }
    CHECK(used >= 2);
    for (std::size_t k = 0; k < want.size(); ++k) CHECK(std::fabs(v->positions[k] - want[k]) < 1e-3f);
    check_viseme_is_channel_sum(e, "viseme_aa", Viseme::aa);
    check_viseme_is_channel_sum(e, "viseme_o", Viseme::O);
}

TEST_CASE("face shapes: with a jaw part a viseme is exactly the sum of its channels, and a part named like headphones "
          "is no head") {
    std::string text = hero_text();
    const std::string head =
        R"({"op":"box","size":[0.22,0.25,0.22],"position":[0,1.77,0.02],"part":"head","segments":[4,4,4]},)";
    REQUIRE(text.find(head) != std::string::npos);
    text.replace(text.find(head), head.size(),
                 head + R"({"op":"box","size":[0.16,0.06,0.16],"position":[0,1.69,0.04],"part":"jaw"},
  {"op":"box","size":[0.05,0.05,0.05],"position":[0.2,1.70,0.0],"part":"headphones"},)");
    Hero h;
    write_all(h.p.file(kDoc), text);
    h.p.ok("model.face", {{"path", kDoc}, {"detect", true}, {"replace", true}});
    h.p.ok("model.morph.face", {{"path", kDoc}});
    const Evaluated e = evaluate(h);
    check_viseme_is_channel_sum(e, "viseme_aa", Viseme::aa);
    check_viseme_is_channel_sum(e, "viseme_o", Viseme::O);
    const MeshMorphTarget* jaw = e.find("jawOpen");
    REQUIRE(jaw);
    std::size_t jawMoved = 0;
    for (std::size_t i = 0; i < e.build.data.vertex_count(); ++i) {
        if (!moved(*jaw, i)) continue;
        CHECK(part_of_vertex(e, i) != "headphones");
        if (part_of_vertex(e, i) == "jaw") ++jawMoved;
    }
    CHECK(jawMoved > 0);
    const MeshMorphTarget* smile = e.find("smile");
    REQUIRE(smile);
    for (std::size_t i = 0; i < e.build.data.vertex_count(); ++i)
        if (part_of_vertex(e, i) == "headphones") CHECK_FALSE(moved(*smile, i));
}

TEST_CASE("face shapes: eyelid, eyelash and a numbered head part (head1) count as the head") {
    std::string text = hero_text();
    const std::string head =
        R"({"op":"box","size":[0.22,0.25,0.22],"position":[0,1.77,0.02],"part":"head","segments":[4,4,4]},)";
    REQUIRE(text.find(head) != std::string::npos);
    text.replace(text.find(head), head.size(),
                 head + R"({"op":"box","size":[0.04,0.01,0.02],"position":[0.05,1.82,0.13],"part":"eyelid_l"},
  {"op":"box","size":[0.06,0.02,0.02],"position":[0,1.715,0.14],"part":"head2"},)");
    Hero h;
    write_all(h.p.file(kDoc), text);
    h.p.ok("model.face", {{"path", kDoc}, {"detect", true}, {"replace", true}});
    h.p.ok("model.morph.face", {{"path", kDoc}});
    const Evaluated e = evaluate(h);
    const MeshMorphTarget* squint =
        e.find("squintL");  // the shapes that move the head's own vertices (blink squashes the eyeball part)
    const MeshMorphTarget* smile = e.find("smile");
    REQUIRE(squint);
    REQUIRE(smile);
    std::size_t lidMoved = 0, head2Moved = 0;
    for (std::size_t i = 0; i < e.build.data.vertex_count(); ++i) {
        const std::string part = part_of_vertex(e, i);
        if (part == "eyelid_l" && moved(*squint, i)) ++lidMoved;
        if (part == "head2" && moved(*smile, i)) ++head2Moved;
    }
    CHECK(lidMoved > 0);
    CHECK(head2Moved > 0);
}

TEST_CASE("model.morph.add: the face generator refuses strength 0 like model.morph.face does") {
    Hero h;
    const CommandResult gen = h.p.call(
        "model.morph.add",
        {{"path", kDoc}, {"name", "x"}, {"from", {{"generator", "face"}, {"shape", "jawOpen"}, {"strength", 0}}}});
    REQUIRE_FALSE(gen.ok);
    CHECK(error_text(gen).find("/from/strength") != std::string::npos);
    CHECK(error_text(gen).find("greater than 0") != std::string::npos);
    const CommandResult cmd = h.p.call("model.morph.face", {{"path", kDoc}, {"strength", 0}});
    REQUIRE_FALSE(cmd.ok);
    CHECK(error_text(cmd).find("greater than 0") != std::string::npos);
}

TEST_CASE("model.morph.face: a second bake is the same bytes and the targets are in the .glb") {
    Hero h;
    h.p.ok("model.bake", {{"path", kDoc}});
    const Json r = h.p.ok("model.morph.face", {{"path", kDoc}});
    CHECK(r["bake"]["state"] == "baked");
    const std::string first = read_all(h.p.file(kGlb));
    h.p.ok("model.bake", {{"path", kDoc}});
    CHECK(read_all(h.p.file(kGlb)) == first);
    auto g = read_gltf_mesh(h.p.file(kGlb).string());
    REQUIRE_MESSAGE(g.ok(), (g.ok() ? std::string() : g.error().to_string()));
    std::vector<std::string> names;
    for (const MeshMorphTarget& t : g->targets.targets) names.push_back(t.name);
    CHECK(names.size() == 33);
    for (const std::string& want : face_morph_shape_names())
        CHECK_MESSAGE(std::find(names.begin(), names.end(), want) != names.end(), want);
    CHECK(std::find(names.begin(), names.end(), "viseme_aa") != names.end());
    CHECK(resolve_face_morphs(names).has_visemes());
}

TEST_CASE("model.morph.face: hand-made morphs stay, a same-named one needs replace, face targets are not duplicated") {
    Hero h;
    h.p.ok("model.morph.add", {{"path", kDoc}, {"name", "fat"}, {"from", {{"knobs", {{"belly", 0.8}}}}}});
    h.p.ok("model.morph.add", {{"path", kDoc}, {"name", "jawOpen"}, {"from", {{"knobs", {{"belly", 0.6}}}}}});
    const Json handMade = h.read()["morphs"];
    const std::string before = read_all(h.p.file(kDoc));
    const CommandResult bad = h.p.call("model.morph.face", {{"path", kDoc}, {"set", Json::array({"jawOpen"})}});
    REQUIRE_FALSE(bad.ok);
    CHECK(error_text(bad).find("replace") != std::string::npos);
    CHECK(read_all(h.p.file(kDoc)) == before);
    // all: the clash is an error too (never overwritten silently)
    CHECK_FALSE(h.p.call("model.morph.face", {{"path", kDoc}}).ok);
    CHECK(read_all(h.p.file(kDoc)) == before);
    // replace overwrites it and keeps the other hand-made morph
    const Json r = h.p.ok("model.morph.face", {{"path", kDoc}, {"replace", true}});
    CHECK(r["targets"].size() == 33);
    const Json morphs = h.read()["morphs"];
    int fat = 0, jaw = 0;
    for (const Json& m : morphs) {
        if (m["name"] == "fat") {
            ++fat;
            CHECK(m["from"] == handMade[0]["from"]);
        }
        if (m["name"] == "jawOpen") {
            ++jaw;
            CHECK(m["from"]["generator"] == "face");
        }
    }
    CHECK(fat == 1);
    CHECK(jaw == 1);
    CHECK(morphs.size() == 34);
    // again without replace: nothing to do, nothing duplicated
    const Json again = h.p.ok("model.morph.face", {{"path", kDoc}});
    CHECK(again["changed"] == false);
    CHECK(again["skipped"].size() == 33);
    CHECK(h.read()["morphs"].size() == 34);
}

TEST_CASE("model.morph.face: strength, dryRun and the selection sets") {
    Hero h;
    const std::string before = read_all(h.p.file(kDoc));
    const Json dry = h.p.ok("model.morph.face", {{"path", kDoc}, {"set", "eyes"}, {"dryRun", true}});
    CHECK(dry["dryRun"] == true);
    CHECK(dry["targets"].size() == 8);
    CHECK(read_all(h.p.file(kDoc)) == before);
    const Json r =
        h.p.ok("model.morph.face", {{"path", kDoc}, {"set", Json::array({"smile", "viseme_pp"})}, {"strength", 0.5}});
    CHECK(r["targets"].size() == 2);
    CHECK(h.read()["morphs"][0]["from"]["strength"] == 0.5);
    const Evaluated half = evaluate(h);
    h.p.ok("model.morph.face", {{"path", kDoc}, {"set", Json::array({"smile"})}, {"strength", 1}, {"replace", true}});
    const Evaluated full = evaluate(h);
    const MeshMorphTarget *a = half.find("smile"), *b = full.find("smile");
    REQUIRE((a && b));
    float maxA = 0, maxB = 0;
    for (float v : a->positions) maxA = std::max(maxA, std::fabs(v));
    for (float v : b->positions) maxB = std::max(maxB, std::fabs(v));
    CHECK(maxA == doctest::Approx(maxB * 0.5f).epsilon(0.01));
    // a strength of 0 would make shapes that move nothing: it is refused, with the pointer
    const CommandResult zero = h.p.call("model.morph.face", {{"path", kDoc}, {"strength", 0}});
    REQUIRE_FALSE(zero.ok);
    CHECK(error_text(zero).find("/strength") != std::string::npos);
}

TEST_CASE("model.morph.face: a missing landmark teaches, and a set skips what it cannot make") {
    Hero h;
    const CommandResult none = Hero("", false).p.call("model.morph.face", {{"path", kDoc}});
    CHECK_FALSE(none.ok);
    h.p.ok("model.face", {{"path", kDoc}, {"remove", {"jaw", "nose"}}});
    const CommandResult bad = h.p.call("model.morph.face", {{"path", kDoc}, {"set", Json::array({"jawOpen"})}});
    REQUIRE_FALSE(bad.ok);
    const std::string text = error_text(bad);
    CHECK(text.find("jaw") != std::string::npos);
    CHECK(text.find("detect") != std::string::npos);
    const Json r = h.p.ok("model.morph.face", {{"path", kDoc}});
    std::vector<std::string> skipped;
    for (const Json& s : r["skipped"]) skipped.push_back(s["name"].get<std::string>());
    CHECK(std::find(skipped.begin(), skipped.end(), "jawOpen") != skipped.end());
    CHECK(std::find(skipped.begin(), skipped.end(), "sneer") != skipped.end());
    CHECK(std::find(skipped.begin(), skipped.end(), "smile") == skipped.end());
    // the generator itself says it too
    const CommandResult gen = h.p.call(
        "model.morph.add", {{"path", kDoc}, {"name", "x"}, {"from", {{"generator", "face"}, {"shape", "jawOpen"}}}});
    REQUIRE_FALSE(gen.ok);
    CHECK(error_text(gen).find("model.face") != std::string::npos);
    const CommandResult typo = h.p.call("model.morph.face", {{"path", kDoc}, {"set", Json::array({"jawOpn"})}});
    REQUIRE_FALSE(typo.ok);
    CHECK(error_text(typo).find("jawOpen") != std::string::npos);
}

TEST_CASE("model.morph.face: eyes that are not separate parts skip the looks, the blink moves the lid region") {
    Hero h;
    // fused eyes: the landmarks name no part
    Json doc = h.read();
    doc["face"]["eyeL"].erase("part");
    doc["face"]["eyeR"].erase("part");
    write_all(h.p.file(kDoc), doc.dump());
    const Json r = h.p.ok("model.morph.face", {{"path", kDoc}, {"set", "eyes"}});
    std::vector<std::string> made;
    for (const Json& t : r["targets"]) made.push_back(t["name"].get<std::string>());
    CHECK(std::find(made.begin(), made.end(), "blinkL") != made.end());
    CHECK(std::find(made.begin(), made.end(), "lookLeft") == made.end());
    CHECK(r["skipped"].size() == 4);
    for (const Json& t : r["targets"])
        if (t["name"] == "blinkL") CHECK(t["how"].get<std::string>().find("lid region") != std::string::npos);
}

TEST_CASE("model.morph.face: the budget counts what a speaking face shows at once") {
    Hero h;
    const Json r = h.p.ok("model.morph.face", {{"path", kDoc}});
    const Json& b = r["budget"];
    CHECK(b["targets"] == 33);
    CHECK(b["visemeTargets"] == 14);
    CHECK(b["activeEstimate"] == 20);  // 3 visemes + 15 channels + 2 looks
    bool low = true, ultra = false;
    for (const Json& p : b["presets"]) {
        if (p["preset"] == "low") low = p["fits"].get<bool>();
        if (p["preset"] == "ultra") ultra = p["fits"].get<bool>();
    }
    CHECK_FALSE(low);
    CHECK(ultra);
    CHECK(b["note"].get<std::string>().find("maxActiveMorphTargets") != std::string::npos);
    CHECK(r["budgets"].size() == 4);
    // model.check reports it as a warning, which `ignore` can silence
    const Json c = h.p.ok("model.check", {{"path", kDoc}});
    bool found = false;
    for (const Json& f : c["findings"])
        if (f["code"] == "morph_budget") {
            found = true;
            CHECK(f["severity"] == "warning");
        }
    CHECK(found);
    const Json quiet = h.p.ok("model.check", {{"path", kDoc}, {"ignore", Json::array({"morph_budget"})}});
    for (const Json& f : quiet["findings"]) CHECK(f["code"] != "morph_budget");
    // a face with only the visemes fits more presets
    Hero small;
    const Json s = small.p.ok("model.morph.face", {{"path", kDoc}, {"set", Json::array({"viseme_aa", "viseme_pp"})}});
    CHECK(s["budget"]["activeEstimate"] == 2);
    CHECK(s["budget"]["presets"][0]["fits"] == true);
    CHECK(s["budget"].contains("note") == false);
    // ignoring morph_invalid does not hide the budget warning
    bool stillThere = false;
    const Json noInvalid = h.p.ok("model.check", {{"path", kDoc}, {"ignore", Json::array({"morph_invalid"})}});
    for (const Json& f : noInvalid["findings"])
        if (f["code"] == "morph_budget") stillThere = true;
    CHECK(stillThere);
}

TEST_CASE("morphs and gameReady merge: rejected before writing, and model.check reports a document that has both") {
    Hero h("\"gameReady\":{\"merge\":true},");
    const std::string before = read_all(h.p.file(kDoc));
    const CommandResult r = h.p.call("model.morph.face", {{"path", kDoc}});
    REQUIRE_FALSE(r.ok);
    CHECK(error_text(r).find("merge") != std::string::npos);
    CHECK(read_all(h.p.file(kDoc)) == before);
    const CommandResult add =
        h.p.call("model.morph.add", {{"path", kDoc}, {"name", "fat"}, {"from", {{"knobs", {{"belly", 0.8}}}}}});
    REQUIRE_FALSE(add.ok);
    CHECK(error_text(add).find("merge") != std::string::npos);
    CHECK(read_all(h.p.file(kDoc)) == before);
    // a document written by hand with both
    Json doc = h.read();
    doc["morphs"] = Json::array({{{"name", "fat"}, {"from", {{"knobs", {{"belly", 0.8}}}}}}});
    write_all(h.p.file(kDoc), doc.dump());
    const Json c = h.p.ok("model.check", {{"path", kDoc}});
    bool found = false;
    for (const Json& f : c["findings"])
        if (f["code"] == "morph_invalid") {
            found = true;
            CHECK(f["message"].get<std::string>().find("merge") != std::string::npos);
        }
    CHECK(found);
}
