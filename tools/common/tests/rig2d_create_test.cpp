// rig2d.create and rig2d.restore (M106 P3): a prefab from named parts, read back with read_rig2d.
#include <doctest.h>

#include <cmath>
#include <set>

#include "asset_test_helpers.h"
#include "fa/core/fs.h"
#include "fa/scene/bones2d.h"
#include "fa/scene/puppet2d.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"
#include "rig2d_internal.h"

using namespace fa;
using namespace fa::testing;
using namespace fa::assets_detail;

namespace {

constexpr double kPi = 3.14159265358979323846;

struct PartRect {
    int x, y, w, h;
};

// The rectangle of a bone's picture in a figure of height 1000: the segment from its joint to its tip, grown by a margin so it
// overlaps the parent's picture.
PartRect rect_of(const Rig2DTemplate& t, const Rig2DBoneDef& b) {
    const double H = 1000.0, W = t.aspect * H, rad = b.angle * kPi / 180.0;
    const double x0 = b.x * W, y0 = b.y * H;
    const double x1 = x0 + std::cos(rad) * b.length * H, y1 = y0 - std::sin(rad) * b.length * H;
    const int pad = 30;
    PartRect r;
    r.x = int(std::floor(std::min(x0, x1))) - pad;
    r.y = int(std::floor(std::min(y0, y1))) - pad;
    r.w = int(std::ceil(std::abs(x1 - x0))) + 2 * pad;
    r.h = int(std::ceil(std::abs(y1 - y0))) + 2 * pad;
    return r;
}

// Writes a picture per bone of the template (the required ones and the optional ones when `withOptional`), named by the bone.
Json write_parts(const AssetsProject& p, const Rig2DTemplate& t, bool withOptional, bool positioned = true,
                 const std::string& folder = "assets/hero") {
    Json parts = Json::array();
    int n = 0;
    for (const Rig2DBoneDef& b : t.bones) {
        if (b.optional && !withOptional) continue;
        const PartRect r = rect_of(t, b);
        const std::string rel = folder + "/" + b.name + ".png";
        write_png(p.file(rel), make_image(r.w, r.h, Rgba{200, std::uint8_t(40 + n * 5), 80, 255}));
        Json part = Json::object({{"name", b.name}, {"image", rel}});
        if (positioned) {
            part["x"] = r.x;
            part["y"] = r.y;
        }
        parts.push_back(part);
        ++n;
    }
    return parts;
}

Json args_for(const std::string& tmpl, Json parts, const std::string& out = "prefabs/hero.prefab.json") {
    return Json::object({{"template", tmpl}, {"parts", std::move(parts)}, {"out", out}, {"name", "hero"}});
}

const Json* entity_named(const Json& node, const std::string& name) {
    if (node.contains("name") && node["name"] == name) return &node;
    if (node.contains("children"))
        for (const Json& c : node["children"])
            if (const Json* f = entity_named(c, name)) return f;
    return nullptr;
}

double norm180(double a) {
    a = std::fmod(a, 360.0);
    if (a > 180) a -= 360;
    if (a <= -180) a += 360;
    return a;
}

// Walks the bones: the art child cancels the chain's rotation, and Bone2D min/max are the template's around the rest rotation.
void walk_bones(const Json& e, const Rig2DTemplate& t, double sum) {
    const std::string name = e.value("name", std::string());
    const Json& comps = e["components"];
    if (name.size() > 4 && name.compare(name.size() - 4, 4, "_art") == 0) {
        CHECK(norm180(sum + comps["Transform"]["rotation"][2].get<double>()) == doctest::Approx(0.0).epsilon(0.001));
        return;
    }
    if (comps.contains("Bone2D")) {
        const double rot = comps["Transform"]["rotation"][2].get<double>();
        sum += rot;
        const Rig2DBoneDef* d = t.find(name);
        REQUIRE(d != nullptr);
        if (comps["Bone2D"].contains("minAngle")) {
            const double lo = comps["Bone2D"]["minAngle"].get<double>(), hi = comps["Bone2D"]["maxAngle"].get<double>();
            CHECK(hi - lo == doctest::Approx(d->maxAngle - d->minAngle).epsilon(0.001));
            CHECK(norm180((lo + hi) / 2 - (rot + (d->minAngle + d->maxAngle) / 2)) ==
                  doctest::Approx(0.0).epsilon(0.001));
        }
    }
    if (e.contains("children"))
        for (const Json& c : e["children"]) walk_bones(c, t, sum);
}

Json chain_part(const AssetsProject& p, const char* name, int x, int y, int w, int h) {
    const std::string rel = std::string("assets/chain/") + name + ".png";
    write_png(p.file(rel), make_image(w, h, Rgba{90, 160, 90, 255}));
    return Json::object({{"name", name}, {"image", rel}, {"x", x}, {"y", y}});
}

Json prefab_json(const AssetsProject& p, const std::string& rel = "prefabs/hero.prefab.json") {
    return parse_json(read_all(p.file(rel)), rel).value();
}

}  // namespace

TEST_CASE("rig2d.create makes a humanoid_side prefab that read_rig2d reads back") {
    AssetsProject p;
    const Rig2DTemplate& t = *find_rig2d_template("humanoid_side");
    Json r = p.ok("rig2d.create", args_for("humanoid_side", write_parts(p, t, true)));
    CHECK(r["template"] == "humanoid_side");
    CHECK(r["prefab"] == "prefabs/hero.prefab.json");
    CHECK(r["unmatched"].empty());
    CHECK(r["bones"].size() == t.bones.size());
    CHECK(r["undo"]["command"] == "rig2d.restore");
    REQUIRE(p.exists("prefabs/hero.prefab.json"));

    auto rig = read_rig2d(p.dir, "prefabs/hero.prefab.json", std::nullopt);
    REQUIRE_MESSAGE(rig.ok(), rig.error().message);
    CHECK(rig->templateId == "humanoid_side");
    CHECK(rig->bones.size() == t.bones.size());
    // the feet are IK chains with a target entity; the hands are not by default
    std::size_t byDefault = 0;
    for (const Rig2DIkDef& d : t.ik) {
        const bool has = rig->find_ik(d.bone) != nullptr;
        CHECK(has == d.byDefault);
        byDefault += d.byDefault ? 1 : 0;
    }
    CHECK(rig->ik.size() == byDefault);
    CHECK(byDefault > 0);
    // a joint found from an overlap is the exact centre of the two pictures' intersection (whole pixels: halves are exact)
    int overlaps = 0;
    for (const Json& bone : r["bones"]) {
        if (bone["jointFrom"] != "overlap") continue;
        ++overlaps;
        const Rig2DBoneDef* def = t.find(bone["name"].get<std::string>());
        const Rig2DBoneDef* par = t.find(bone["parent"].get<std::string>());
        REQUIRE(def != nullptr);
        REQUIRE(par != nullptr);
        const PartRect c = rect_of(t, *def), q = rect_of(t, *par);
        const double x0 = std::max(c.x, q.x), x1 = std::min(c.x + c.w, q.x + q.w);
        const double y0 = std::max(c.y, q.y), y1 = std::min(c.y + c.h, q.y + q.h);
        CHECK(bone["joint"][0].get<double>() == (x0 + x1) / 2);
        CHECK(bone["joint"][1].get<double>() == (y0 + y1) / 2);
    }
    CHECK(overlaps > 5);

    Json prefab = parse_json(read_all(p.file("prefabs/hero.prefab.json")), "prefab").value();
    const Json* art = entity_named(prefab["entity"], "arm_upper_l_art");
    REQUIRE(art != nullptr);
    CHECK((*art)["components"].contains("Sprite"));
    CHECK((*art)["components"]["SpriteSkin"]["bones"] == Json::array({"arm_upper_l", "arm_lower_l", "hand_l"}));
    CHECK((*art)["components"]["SpriteSkin"]["outline"] == true);
    // IK on the lower leg: its target exists as an entity at the foot
    const Json* leg = entity_named(prefab["entity"], "leg_lower_l");
    REQUIRE(leg != nullptr);
    const Json& ik = (*leg)["components"]["IK2D"];
    CHECK(ik["target"] == "ik_foot_l");
    CHECK(ik["bend"] == "negative");
    int chainLength = 0;
    for (const Rig2DIkDef& d : t.ik)
        if (d.bone == "leg_lower_l") chainLength = d.chainLength;
    CHECK(ik["chainLength"] == chainLength);
    const Json* target = entity_named(prefab["entity"], "ik_foot_l");
    REQUIRE(target != nullptr);
    CHECK((*target)["id"] == "ik_foot_l");  // IK2D.target is resolved by id when the prefab is instantiated
    {
        World w;
        LoadReport report;
        Entity hero = instantiate_prefab(w, fa::fs::path_to_utf8(p.file("prefabs/hero.prefab.json")), Entity{}, report);
        CHECK_MESSAGE(report.ok(), report.summary());
        CHECK(!hero.is_null());
    }
    const int foot = rig->find_bone("foot_l");
    REQUIRE(foot >= 0);
    CHECK((*target)["components"]["Transform"]["position"][0].get<double>() ==
          doctest::Approx(rig->bones[std::size_t(foot)].worldX).epsilon(0.01));
    CHECK((*target)["components"]["Transform"]["position"][1].get<double>() ==
          doctest::Approx(rig->bones[std::size_t(foot)].worldY).epsilon(0.01));
    CHECK(entity_named(*leg, "ik_foot_l") == nullptr);  // the target is a child of the root, not of the chain
    // every picture is upright at rest, and every limit is the template's width around the rest rotation
    walk_bones(prefab["entity"], t, 0.0);
    CHECK(p.manifest().dump().find("rig2d.create") != std::string::npos);
}

TEST_CASE("rig2d.create makes a quadruped with springs on the tail and none without `springs`") {
    AssetsProject p;
    const Rig2DTemplate& t = *find_rig2d_template("quadruped");
    Json parts = write_parts(p, t, true);
    Json r = p.ok("rig2d.create", args_for("quadruped", parts));
    CHECK(r["template"] == "quadruped");
    CHECK(r["springs"].size() > 0);
    Json prefab = parse_json(read_all(p.file("prefabs/hero.prefab.json")), "prefab").value();
    const Json* tail = entity_named(prefab["entity"], "tail_1");
    REQUIRE(tail != nullptr);
    CHECK((*tail)["components"].contains("SpringBones2D"));
    auto rig = read_rig2d(p.dir, "prefabs/hero.prefab.json", std::nullopt);
    REQUIRE_MESSAGE(rig.ok(), rig.error().message);
    CHECK(rig->bones.size() == t.bones.size());

    Json off = args_for("quadruped", parts, "prefabs/plain.prefab.json");
    off["springs"] = false;
    off["ik"] = false;
    Json r2 = p.ok("rig2d.create", off);
    CHECK(r2["springs"].empty());
    CHECK(r2["ik"].empty());
    Json plain = parse_json(read_all(p.file("prefabs/plain.prefab.json")), "prefab").value();
    CHECK(plain.dump().find("SpringBones2D") == std::string::npos);
    CHECK(plain.dump().find("IK2D") == std::string::npos);
}

TEST_CASE("rig2d.create reads a layered image document and detects the template") {
    AssetsProject p;
    const Rig2DTemplate& t = *find_rig2d_template("humanoid_side");
    Json parts = write_parts(p, t, false);
    Json layers = Json::array();
    for (const Json& part : parts)
        layers.push_back(Json::object({{"kind", "pixels"},
                                       {"name", part["name"]},
                                       {"source", part["image"]},
                                       {"x", part["x"]},
                                       {"y", part["y"]},
                                       {"visible", true},
                                       {"opacity", 1.0}}));
    layers.push_back(
        Json::object({{"kind", "pixels"}, {"name", "hidden"}, {"source", "assets/hero/head.png"}, {"visible", false}}));
    write_all(p.file("assets/hero.image.json"), Json::object({{"layers", layers}}).dump(2));
    Json r =
        p.ok("rig2d.create", Json::object({{"image", "assets/hero.image.json"}, {"out", "prefabs/hero.prefab.json"}}));
    CHECK(r["template"] == "humanoid_side");
    CHECK(r["unmatched"].empty());
    auto rig = read_rig2d(p.dir, "prefabs/hero.prefab.json", std::nullopt);
    REQUIRE_MESSAGE(rig.ok(), rig.error().message);
    CHECK(rig->templateId == "humanoid_side");
}

TEST_CASE("rig2d.create lays out a folder of PNGs with no positions") {
    AssetsProject p;
    const Rig2DTemplate& t = *find_rig2d_template("humanoid_side");
    write_parts(p, t, false, false, "assets/pieces");
    Json r = p.ok(
        "rig2d.create",
        Json::object({{"image", "assets/pieces"}, {"template", "humanoid_side"}, {"out", "prefabs/hero.prefab.json"}}));
    CHECK(r["warnings"].size() > 0);
    auto rig = read_rig2d(p.dir, "prefabs/hero.prefab.json", std::nullopt);
    REQUIRE_MESSAGE(rig.ok(), rig.error().message);
    CHECK(rig->bones.size() >= 10);
}

TEST_CASE("rig2d.create names the part a missing required bone needs") {
    AssetsProject p;
    const Rig2DTemplate& t = *find_rig2d_template("humanoid_side");
    Json parts = write_parts(p, t, true);
    Json fewer = Json::array();
    for (const Json& part : parts)
        if (part["name"] != "head") fewer.push_back(part);
    CommandResult r = p.call("rig2d.create", args_for("humanoid_side", fewer));
    REQUIRE_FALSE(r.ok);
    const std::string msg = r.error.dump();
    CHECK(msg.find("head") != std::string::npos);
    CHECK_FALSE(p.exists("prefabs/hero.prefab.json"));
}

TEST_CASE("rig2d.create reports the parts that match no bone, with the nearest bones") {
    AssetsProject p;
    const Rig2DTemplate& t = *find_rig2d_template("humanoid_side");
    Json parts = write_parts(p, t, true);
    write_png(p.file("assets/hero/halo.png"), make_image(40, 40, Rgba{255, 255, 0, 255}));
    parts.push_back(Json::object({{"name", "halo"}, {"image", "assets/hero/halo.png"}, {"x", 10}, {"y", 10}}));
    Json r = p.ok("rig2d.create", args_for("humanoid_side", parts));
    REQUIRE(r["unmatched"].size() == 1);
    CHECK(r["unmatched"][0]["name"] == "halo");
    CHECK(r["unmatched"][0]["nearestBones"].size() > 0);
}

TEST_CASE("rig2d.create is byte-stable on a rerun and needs overwrite") {
    AssetsProject p;
    const Rig2DTemplate& t = *find_rig2d_template("humanoid_side");
    Json a = args_for("humanoid_side", write_parts(p, t, true));
    p.ok("rig2d.create", a);
    const std::string first = read_all(p.file("prefabs/hero.prefab.json"));
    CommandResult again = p.call("rig2d.create", a);
    REQUIRE_FALSE(again.ok);
    a["overwrite"] = true;
    p.ok("rig2d.create", a);
    CHECK(read_all(p.file("prefabs/hero.prefab.json")) == first);
    CHECK(first.find("C:\\") == std::string::npos);
}

TEST_CASE("rig2d.create confines every path, the nested ones too") {
    AssetsProject p;
    const Rig2DTemplate& t = *find_rig2d_template("humanoid_side");
    Json parts = write_parts(p, t, true);
    for (const char* bad : {"../x.png", "/etc/passwd", ".git/x.png"}) {
        CAPTURE(bad);
        Json q = parts;
        q[0]["image"] = bad;
        CommandResult r = p.call("rig2d.create", args_for("humanoid_side", q));
        CHECK_FALSE(r.ok);
        CHECK_FALSE(p.exists("prefabs/hero.prefab.json"));
    }
    for (const char* bad : {"../hero.prefab.json", ".git/hero.prefab.json"}) {
        CAPTURE(bad);
        CommandResult r = p.call("rig2d.create", args_for("humanoid_side", parts, bad));
        CHECK_FALSE(r.ok);
    }
    CommandResult r =
        p.call("rig2d.create", Json::object({{"image", "../elsewhere"}, {"out", "prefabs/hero.prefab.json"}}));
    CHECK_FALSE(r.ok);
}

TEST_CASE("rig2d.create can be undone, first call and overwrite") {
    AssetsProject p;
    const Rig2DTemplate& t = *find_rig2d_template("humanoid_side");
    Json a = args_for("humanoid_side", write_parts(p, t, true));
    Json r = p.ok("rig2d.create", a);
    REQUIRE(p.exists("prefabs/hero.prefab.json"));
    const std::string first = read_all(p.file("prefabs/hero.prefab.json"));
    Json undo = r["undo"];
    Json back = p.ok(undo["command"].get<std::string>(), undo["args"]);
    CHECK_FALSE(p.exists("prefabs/hero.prefab.json"));
    CHECK(p.manifest().dump().find("rig2d.create") == std::string::npos);
    // the undo of the undo makes it again
    p.ok(back["undo"]["command"].get<std::string>(), back["undo"]["args"]);
    CHECK(read_all(p.file("prefabs/hero.prefab.json")) == first);
    CHECK(p.manifest().dump().find("rig2d.create") != std::string::npos);
    // an overwrite goes back to the earlier document
    a["name"] = "other";
    a["overwrite"] = true;
    Json r2 = p.ok("rig2d.create", a);
    CHECK(read_all(p.file("prefabs/hero.prefab.json")) != first);
    p.ok(r2["undo"]["command"].get<std::string>(), r2["undo"]["args"]);
    CHECK(read_all(p.file("prefabs/hero.prefab.json")) == first);
}

TEST_CASE("rig2d.create joints: pivot wins, an overlap gives the centre, an overlap of most of the part falls back") {
    AssetsProject p;
    Json c1 = chain_part(p, "chain_1", 100, 0, 40, 100);
    c1["pivot"] = Json::array({120, 5});
    c1["layer"] = 7;
    Json c2 = chain_part(p, "chain_2", 100, 80, 40, 120);
    c2["layer"] = 3;
    Json r = p.ok("rig2d.create", args_for("chain", Json::array({c1, c2})));
    REQUIRE(r["bones"].size() == 2);
    CHECK(r["bones"][0]["jointFrom"] == "pivot");
    CHECK(r["bones"][0]["joint"] == Json::array({120.0, 5.0}));
    CHECK(r["bones"][1]["jointFrom"] == "overlap");
    CHECK(r["bones"][1]["joint"] == Json::array({120.0, 90.0}));
    Json prefab = prefab_json(p);
    walk_bones(prefab["entity"], *find_rig2d_template("chain"), 0.0);
    const Json* a1 = entity_named(prefab["entity"], "chain_1_art");
    const Json* a2 = entity_named(prefab["entity"], "chain_2_art");
    REQUIRE(a1 != nullptr);
    REQUIRE(a2 != nullptr);
    // the bone points down, so its picture turns a quarter back to stand upright
    CHECK((*a1)["components"]["Transform"]["rotation"][2].get<double>() == doctest::Approx(90.0));
    const Json& s1 = (*a1)["components"]["Sprite"];
    CHECK(s1["size"] == Json::array({0.4, 1.0}));
    CHECK(s1["pivot"] == Json::array({0.5, 0.95}));
    CHECK(s1["layer"] == 7);
    CHECK((*a2)["components"]["Sprite"]["layer"] == 3);
    CHECK((*a2)["components"]["Sprite"]["pivot"] == Json::array({0.5, 0.9167}));
    CHECK((*a1)["components"]["SpriteSkin"]["bones"] == Json::array({"chain_1", "chain_2"}));
    CHECK_FALSE((*a2)["components"].contains("SpriteSkin"));
    // the limits of chain_1 (template -90..90 around a rest of -90) and chain_2 (-60..60 around 0)
    const Json* b1 = entity_named(prefab["entity"], "chain_1");
    const Json* b2 = entity_named(prefab["entity"], "chain_2");
    CHECK((*b1)["components"]["Bone2D"]["minAngle"].get<double>() == doctest::Approx(-180.0));
    CHECK((*b1)["components"]["Bone2D"]["maxAngle"].get<double>() == doctest::Approx(0.0));
    CHECK((*b2)["components"]["Bone2D"]["minAngle"].get<double>() == doctest::Approx(-60.0));
    CHECK((*b2)["components"]["Bone2D"]["maxAngle"].get<double>() == doctest::Approx(60.0));

    // no skin: no SpriteSkin at all
    Json noSkin = args_for("chain", Json::array({c1, c2}), "prefabs/noskin.prefab.json");
    noSkin["skin"] = false;
    p.ok("rig2d.create", noSkin);
    CHECK(read_all(p.file("prefabs/noskin.prefab.json")).find("SpriteSkin") == std::string::npos);

    // a part that is nearly all inside its parent says nothing about its hinge: the template's place, kept inside the picture
    Json inner = chain_part(p, "chain_2", 100, 20, 40, 80);
    Json r2 = p.ok("rig2d.create", args_for("chain", Json::array({chain_part(p, "chain_1", 100, 0, 40, 100), inner}),
                                            "prefabs/inner.prefab.json"));
    CHECK(r2["bones"][1]["jointFrom"] == "template");
    CHECK(r2["bones"][1]["joint"] == Json::array({120.0, 20.0}));
}

TEST_CASE("rig2d.create errors point at the part and teach") {
    AssetsProject p;
    const Rig2DTemplate& t = *find_rig2d_template("humanoid_side");
    Json parts = write_parts(p, t, true);
    Json bad = parts;
    bad[2]["bone"] = "arm_uper_l";
    CommandResult r = p.call("rig2d.create", args_for("humanoid_side", bad));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("/parts/2/bone") != std::string::npos);
    CHECK(r.error.dump().find("arm_upper_l") != std::string::npos);

    Json fewer = Json::array();
    for (const Json& part : parts)
        if (part["name"] != "head") fewer.push_back(part);
    r = p.call("rig2d.create", args_for("humanoid_side", fewer));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("'head' is a part named with one of") != std::string::npos);
    CHECK(r.error.dump().find("Add the missing parts") != std::string::npos);

    // an existing file that is not a prefab is never replaced: an undo could not give it back
    write_all(p.file("prefabs/hero.prefab.json"), "not json");
    Json again = args_for("humanoid_side", parts);
    again["overwrite"] = true;
    r = p.call("rig2d.create", again);
    REQUIRE_FALSE(r.ok);
    CHECK(read_all(p.file("prefabs/hero.prefab.json")) == "not json");
    // without overwrite the code is `exists`
    again["overwrite"] = false;
    r = p.call("rig2d.create", again);
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] == "exists");
    CHECK(read_all(p.file("prefabs/hero.prefab.json")) == "not json");
}

TEST_CASE("rig2d.create from a folder orders the layers by the template and reports a bad picture at /image") {
    AssetsProject p;
    const Rig2DTemplate& t = *find_rig2d_template("humanoid_side");
    write_parts(p, t, false, false, "assets/pieces");
    p.ok(
        "rig2d.create",
        Json::object({{"image", "assets/pieces"}, {"template", "humanoid_side"}, {"out", "prefabs/hero.prefab.json"}}));
    Json prefab = prefab_json(p);
    auto layer = [&](const char* bone) {
        const Json* a = entity_named(prefab["entity"], std::string(bone) + "_art");
        REQUIRE(a != nullptr);
        return (*a)["components"]["Sprite"]["layer"].get<int>();
    };
    CHECK(layer("leg_upper_r") < layer("hips"));
    CHECK(layer("hips") < layer("leg_upper_l"));
    CHECK(layer("leg_upper_l") < layer("head"));

    write_all(p.file("assets/pieces/head.png"), "not a png");
    CommandResult r = p.call("rig2d.create", Json::object({{"image", "assets/pieces"},
                                                           {"template", "humanoid_side"},
                                                           {"out", "prefabs/other.prefab.json"}}));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("/image") != std::string::npos);
    CHECK(r.error.dump().find("head.png") != std::string::npos);
}

TEST_CASE("rig2d.create warns when the template was a tie") {
    AssetsProject p;
    const Rig2DTemplate& t = *find_rig2d_template("humanoid_side");
    Json r =
        p.ok("rig2d.create", Json::object({{"parts", write_parts(p, t, false)}, {"out", "prefabs/hero.prefab.json"}}));
    CHECK(r["template"] == "humanoid_side");
    bool warned = false;
    for (const Json& w : r["warnings"])
        warned = warned || w.get<std::string>().find("never picked") != std::string::npos;
    CHECK(warned);
}

TEST_CASE("rig2d.restore refuses paths outside the project, other files and documents that are not prefabs") {
    AssetsProject p;
    for (const char* bad : {"../x.prefab.json", ".git/x.prefab.json", "assets/x.png"}) {
        CAPTURE(bad);
        CHECK_FALSE(p.call("rig2d.restore", Json::object({{"path", bad}, {"prefab", nullptr}})).ok);
    }
    CHECK_FALSE(p.call("rig2d.restore",
                       Json::object({{"path", "prefabs/x.prefab.json"}, {"prefab", Json::object({{"entity", 1}})}}))
                    .ok);
    write_all(p.file("prefabs/x.prefab.json"), "garbage");
    CHECK_FALSE(p.call("rig2d.restore", Json::object({{"path", "prefabs/x.prefab.json"}, {"prefab", nullptr}})).ok);
    CHECK(p.exists("prefabs/x.prefab.json"));
}

TEST_CASE("rig2d.restore checks the format of the document it writes, and writes nothing for a bad one") {
    AssetsProject p;
    const Json good = Json::object({{"format", "factoria.prefab/1"}, {"entity", Json::object({{"name", "x"}})}});
    Json wrongFormat = good;
    wrongFormat["format"] = "factoria.prefab/2";
    Json noFormat = Json::object({{"entity", Json::object({{"name", "x"}})}});
    Json noEntity = Json::object({{"format", "factoria.prefab/1"}});
    for (const Json* bad : {&wrongFormat, &noFormat, &noEntity}) {
        CAPTURE(bad->dump());
        CommandResult r = p.call("rig2d.restore", Json::object({{"path", "prefabs/x.prefab.json"}, {"prefab", *bad}}));
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["code"] == "invalid_argument");
        CHECK(r.error.dump().find("/prefab") != std::string::npos);
        CHECK_FALSE(p.exists("prefabs/x.prefab.json"));
    }
    p.ok("rig2d.restore", Json::object({{"path", "prefabs/x.prefab.json"}, {"prefab", good}}));
    CHECK(p.exists("prefabs/x.prefab.json"));
}

// ---- read_rig2d: error pointers and the project's walls ------------------------------------------------------------------------

TEST_CASE("read_rig2d: a bad entity name is reported at the entity itself, not at its parent") {
    AssetsProject p;
    const Json doc = Json::object(
        {{"format", "factoria.prefab/1"},
         {"entity",
          Json::object({{"name", "root"},
                        {"children", Json::array({Json::object({{"name", "ok"}}), Json::object({{"name", 5}})})}})}});
    write_all(p.file("prefabs/bad.prefab.json"), doc.dump());
    auto r = read_rig2d(p.dir, "prefabs/bad.prefab.json", std::nullopt);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/entity/children/1/name") != std::string::npos);
    CHECK(r.error().message.find("must be a string") != std::string::npos);

    Json rootBad = doc;
    rootBad["entity"]["name"] = Json::array();
    write_all(p.file("prefabs/bad.prefab.json"), rootBad.dump());
    r = read_rig2d(p.dir, "prefabs/bad.prefab.json", std::nullopt);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/entity/name") != std::string::npos);
}

TEST_CASE("read_rig2d: IK2D chainLength and bend errors point at the field") {
    AssetsProject p;
    const Rig2DTemplate& t = *find_rig2d_template("humanoid_side");
    p.ok("rig2d.create", args_for("humanoid_side", write_parts(p, t, true)));
    for (const char* field : {"chainLength", "bend"}) {
        CAPTURE(field);
        Json prefab = prefab_json(p);
        Json* leg = const_cast<Json*>(entity_named(prefab["entity"], "leg_lower_l"));
        REQUIRE(leg != nullptr);
        REQUIRE((*leg)["components"].contains("IK2D"));
        (*leg)["components"]["IK2D"][field] = std::string(field) == "bend" ? Json(3) : Json("long");
        write_all(p.file("prefabs/ik.prefab.json"), dump_scene_json(prefab));
        auto r = read_rig2d(p.dir, "prefabs/ik.prefab.json", std::nullopt);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("/components/IK2D/" + std::string(field)) != std::string::npos);
        CHECK(r.error().message.find("leg_lower_l") != std::string::npos);
    }
}

TEST_CASE("read_rig2d: a link inside the project that leads to a prefab outside is not read") {
    AssetsProject p;
    TempDir elsewhere;
    const Rig2DTemplate& t = *find_rig2d_template("humanoid_side");
    p.ok("rig2d.create", args_for("humanoid_side", write_parts(p, t, true)));
    CHECK(read_rig2d(p.dir, "prefabs/hero.prefab.json", std::nullopt).ok());
    write_all(elsewhere.path / "outside.prefab.json", read_all(p.file("prefabs/hero.prefab.json")));
    std::error_code ec;
    std::filesystem::create_symlink(elsewhere.path / "outside.prefab.json", p.file("prefabs/link.prefab.json"), ec);
    if (ec) {
        MESSAGE("no symbolic links here: ", ec.message());
        return;
    }
    auto r = read_rig2d(p.dir, "prefabs/link.prefab.json", std::nullopt);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("link.prefab.json") != std::string::npos);
}

// ---- Puppet2D (M106 P7) ------------------------------------------------------------------------------------------------------

namespace {

std::set<std::string> puppet_bones(const Json& prefab, const std::string& param) {
    std::set<std::string> out;
    const Json* root = &prefab["entity"];
    if (!(*root)["components"].contains("Puppet2D")) return out;
    for (const Json& d : (*root)["components"]["Puppet2D"]["deformations"])
        if (d["param"] == param) out.insert(d["bone"].get<std::string>());
    return out;
}

}  // namespace

TEST_CASE("rig2d.create gives the humanoid a Puppet2D that skips the bones IK2D and the springs move") {
    AssetsProject p;
    const Rig2DTemplate& t = *find_rig2d_template("humanoid_side");
    Json r = p.ok("rig2d.create", args_for("humanoid_side", write_parts(p, t, true)));
    CHECK(r["puppet"]["params"] == Json::array({"headTurn", "headTilt", "breath", "lean"}));
    CHECK(r["puppet"]["deformations"].get<int>() > 0);
    Json prefab = parse_json(read_all(p.file("prefabs/hero.prefab.json")), "prefab").value();
    CHECK(puppet_bones(prefab, "headTurn") == std::set<std::string>{"head"});
    CHECK(puppet_bones(prefab, "breath") == std::set<std::string>{"chest"});
    CHECK(puppet_bones(prefab, "lean") == std::set<std::string>{"spine"});
    // no face parts in the template: no face parameters; and nothing on a leg (IK2D) or a hair/cape bone (springs)
    for (const char* face : {"eyeOpen", "browRaise", "mouthOpen", "mouthSmile", "mouthRound", "lookX", "lookY"})
        CHECK(puppet_bones(prefab, face).empty());
    for (const Json& d : prefab["entity"]["components"]["Puppet2D"]["deformations"]) {
        const std::string bone = d["bone"].get<std::string>();
        CHECK(bone.find("leg_") == std::string::npos);
        CHECK(bone.find("hair") == std::string::npos);
        CHECK(bone.find("cape") == std::string::npos);
    }

    // the same rig with `puppet: false` and with a rerun
    Json off = args_for("humanoid_side", write_parts(p, t, true), "prefabs/off.prefab.json");
    off["puppet"] = false;
    Json r2 = p.ok("rig2d.create", off);
    CHECK(r2["puppet"]["deformations"].get<int>() == 0);
    CHECK(read_all(p.file("prefabs/off.prefab.json")).find("Puppet2D") == std::string::npos);
    const std::string first = read_all(p.file("prefabs/hero.prefab.json"));
    Json again = args_for("humanoid_side", write_parts(p, t, true));
    again["overwrite"] = true;
    p.ok("rig2d.create", again);
    CHECK(read_all(p.file("prefabs/hero.prefab.json")) == first);
}

TEST_CASE("rig2d.create: Puppet2D on the other templates, and none on a chain") {
    AssetsProject p;
    const Rig2DTemplate& front = *find_rig2d_template("humanoid_front");
    p.ok("rig2d.create", args_for("humanoid_front", write_parts(p, front, false)));
    Json fp = parse_json(read_all(p.file("prefabs/hero.prefab.json")), "prefab").value();
    CHECK(puppet_bones(fp, "headTurn") == std::set<std::string>{"head"});

    const Rig2DTemplate& quad = *find_rig2d_template("quadruped");
    Json r = p.ok("rig2d.create",
                  args_for("quadruped", write_parts(p, quad, true, true, "assets/dog"), "prefabs/dog.prefab.json"));
    Json qp = parse_json(read_all(p.file("prefabs/dog.prefab.json")), "prefab").value();
    CHECK(puppet_bones(qp, "breath") == std::set<std::string>{"chest"});
    CHECK(puppet_bones(qp, "headTilt") == std::set<std::string>{"head"});
    CHECK(puppet_bones(qp, "eyeOpen").empty());
    for (const Json& d : qp["entity"]["components"]["Puppet2D"]["deformations"])
        CHECK(d["bone"].get<std::string>().find("tail") == std::string::npos);

    const Rig2DTemplate& chain = *find_rig2d_template("chain");
    p.ok("rig2d.create",
         args_for("chain", write_parts(p, chain, true, true, "assets/rope"), "prefabs/rope.prefab.json"));
    CHECK(read_all(p.file("prefabs/rope.prefab.json")).find("Puppet2D") == std::string::npos);
}

TEST_CASE("rig2d.create: the Puppet2D of the prefab moves the bones in the engine") {
    AssetsProject p;
    const Rig2DTemplate& t = *find_rig2d_template("humanoid_front");
    Json args = args_for("humanoid_front", write_parts(p, t, true));
    args["ik"] =
        false;  // the IK2D targets of a prefab are not loadable by name yet (see the report), and not what this checks
    p.ok("rig2d.create", args);

    World world;
    const std::filesystem::path saved = fs::project_root();
    fs::set_project_root(std::filesystem::path(p.dir));
    LoadReport report;
    const Entity root = instantiate_prefab(world, "prefabs/hero.prefab.json", kNullEntity, report);
    fs::set_project_root(saved);
    REQUIRE_MESSAGE(report.ok(), report.summary());
    REQUIRE(bool(root));
    CHECK(puppet2d_problems(world, root).empty());

    const Entity head = find_bone2d(world, root, "head"), chest = find_bone2d(world, root, "chest"),
                 spine = find_bone2d(world, root, "spine");
    REQUIRE(bool(head));
    REQUIRE(bool(chest));
    REQUIRE(bool(spine));
    const Transform headRest = *world.get<Transform>(head), chestRest = *world.get<Transform>(chest),
                    spineRest = *world.get<Transform>(spine);
    auto step = [&] {
        for (int i = 0; i < 3; ++i) update_puppets2d(world, 1.0f / 60.0f);
    };
    step();
    CHECK(world.get<Transform>(head)->rotation.z == doctest::Approx(headRest.rotation.z));

    Puppet2D* pup = world.get<Puppet2D>(root);
    REQUIRE(pup != nullptr);
    pup->headTurn = 1.0f;
    pup->breath = 1.0f;
    pup->lean = 1.0f;
    pup->eyeOpen = 0.0f;  // no eyelid bone in the template: nothing to move, and no problem
    step();
    CHECK(world.get<Transform>(head)->rotation.z != doctest::Approx(headRest.rotation.z));
    CHECK(world.get<Transform>(chest)->scale.x > chestRest.scale.x);
    CHECK(world.get<Transform>(spine)->rotation.z != doctest::Approx(spineRest.rotation.z));
    CHECK(puppet2d_problems(world, root).empty());
    pup->headTurn = 0.0f;
    pup->breath = 0.0f;
    pup->lean = 0.0f;
    step();
    CHECK(world.get<Transform>(chest)->scale.x == doctest::Approx(chestRest.scale.x));
    CHECK(world.get<Transform>(head)->position.y == doctest::Approx(headRest.position.y));
}

namespace {

// The parts of write_parts as the builder takes them.
std::vector<Rig2DPart> rig_parts(const Json& parts) {
    std::vector<Rig2DPart> out;
    for (const Json& j : parts) {
        Rig2DPart part;
        part.name = j["name"].get<std::string>();
        part.image = j["image"].get<std::string>();
        part.x = j.value("x", 0);
        part.y = j.value("y", 0);
        out.push_back(std::move(part));
    }
    return out;
}

// Instantiates a prefab of the project in `world` (the project root moves there while it loads).
Entity load_prefab(World& world, const AssetsProject& p, const std::string& rel, LoadReport& report) {
    const std::filesystem::path saved = fs::project_root();
    fs::set_project_root(std::filesystem::path(p.dir));
    const Entity root = instantiate_prefab(world, rel, kNullEntity, report);
    fs::set_project_root(saved);
    return root;
}

}  // namespace

TEST_CASE("rig2d.create: the default prefab (IK2D feet and a Puppet2D) loads and runs without a Puppet2D problem") {
    for (const char* id : {"humanoid_side", "humanoid_front", "quadruped", "bird"}) {
        CAPTURE(id);
        AssetsProject p;
        const Rig2DTemplate& t = *find_rig2d_template(id);
        const std::string out = std::string("prefabs/") + id + ".prefab.json";
        Json r = p.ok("rig2d.create", args_for(id, write_parts(p, t, true, true, std::string("assets/") + id), out));
        CHECK(r["puppet"]["deformations"].get<int>() > 0);
        World world;
        LoadReport report;
        const Entity root = load_prefab(world, p, out, report);
        REQUIRE_MESSAGE(report.ok(), report.summary());
        REQUIRE(bool(root));
        for (int i = 0; i < 4; ++i) update_puppets2d(world, 1.0f / 60.0f);
        const std::vector<std::string> problems = puppet2d_problems(world, root);
        CHECK_MESSAGE(problems.empty(), std::string(problems.empty() ? "" : problems.front()));
        Puppet2D* pup = world.get<Puppet2D>(root);
        REQUIRE(pup != nullptr);
        pup->headTurn = 1.0f;
        pup->breath = 1.0f;
        for (int i = 0; i < 4; ++i) update_puppets2d(world, 1.0f / 60.0f);
        CHECK(puppet2d_problems(world, root).empty());
    }
}

TEST_CASE("rig2d.create: a Puppet2D deformation is left out of a bone IK2D or a SpringBones2D chain moves") {
    // A test template that forces a rule onto such bones: the IK2D chain ends at the head (headTurn and headTilt are rules on
    // the head), and the chest is a spring bone (breath is a rule on the chest).
    AssetsProject p;
    Rig2DTemplate t = *find_rig2d_template("humanoid_side");
    t.ik.push_back({"ik_head_target", "head", 1, false, "foot", true});
    t.bones[std::size_t(t.index("chest"))].spring = true;
    const Json parts = write_parts(p, *find_rig2d_template("humanoid_side"), true);
    auto build = [&](const char* out, bool ik, bool springs) {
        Rig2DBuildOptions o;
        o.out = out;
        o.ik = ik;
        o.springs = springs;
        auto r = build_rig2d(p.dir, t, rig_parts(parts), o);
        REQUIRE_MESSAGE(r.ok(), std::string(r.ok() ? "" : r.error().message));
        return parse_json(read_all(p.file(out)), out).value();
    };
    Json both = build("prefabs/both.prefab.json", true, true);
    CHECK(puppet_bones(both, "headTurn").empty());
    CHECK(puppet_bones(both, "headTilt").empty());
    CHECK(puppet_bones(both, "breath").empty());
    CHECK(puppet_bones(both, "lean") == std::set<std::string>{"spine"});  // not blocked: still there
    Json noIk = build("prefabs/noik.prefab.json", false, true);
    CHECK(puppet_bones(noIk, "headTurn") == std::set<std::string>{"head"});
    CHECK(puppet_bones(noIk, "breath").empty());  // the spring still blocks the chest
    Json noSprings = build("prefabs/nosprings.prefab.json", true, false);
    CHECK(puppet_bones(noSprings, "headTurn").empty());
    CHECK(puppet_bones(noSprings, "breath") == std::set<std::string>{"chest"});
}

TEST_CASE("rig2d.create: headTurn slides the front view's head along the world x, tilting the way it slides") {
    AssetsProject p;
    const Rig2DTemplate& t = *find_rig2d_template("humanoid_front");
    Json args = args_for("humanoid_front", write_parts(p, t, true));
    args["ik"] = false;
    p.ok("rig2d.create", args);
    World world;
    LoadReport report;
    const Entity root = load_prefab(world, p, "prefabs/hero.prefab.json", report);
    REQUIRE_MESSAGE(report.ok(), report.summary());
    REQUIRE(bool(root));
    const Entity head = find_bone2d(world, root, "head");
    REQUIRE(bool(head));
    const double unit = world.get<Bone2D>(head)->length;
    REQUIRE(unit > 0);
    for (int i = 0; i < 4; ++i) update_puppets2d(world, 1.0f / 60.0f);
    const Vec3 rest = world.world_position(head);
    const float restRot = world.get<Transform>(head)->rotation.z;
    Puppet2D* pup = world.get<Puppet2D>(root);
    REQUIRE(pup != nullptr);
    for (const float turn : {1.0f, -1.0f}) {
        CAPTURE(turn);
        pup->headTurn = turn;
        for (int i = 0; i < 4; ++i) update_puppets2d(world, 1.0f / 60.0f);
        const Vec3 now = world.world_position(head);
        const double dx = now.x - rest.x, dy = now.y - rest.y;
        CHECK(dx == doctest::Approx(-turn * 0.2 * unit).epsilon(0.02));
        CHECK(std::abs(dy) < 0.002 * unit);
        // headTurn -1: toward +x, clockwise (negative rotation); +1 the other way: the tilt agrees with the slide
        const double dRot = world.get<Transform>(head)->rotation.z - restRot;
        CHECK((dx > 0) == (dRot < 0));
        CHECK(std::abs(dRot) > 1.0);
    }
}

TEST_CASE(
    "rig2d.create: a rig with eyes and a mouth gets the look and round-lips deformations, in the engine's order") {
    // No catalog template has face bones yet: a copy of the front humanoid gets an eye pair and a mouth under the head.
    Rig2DTemplate t = *find_rig2d_template("humanoid_front");
    const Rig2DBoneDef head = *t.find("head");
    auto add = [&](const std::string& name, const std::string& role, Rig2DSide side, double dx, double dy) {
        Rig2DBoneDef b;
        b.name = name;
        b.role = role;
        b.parent = "head";
        b.side = side;
        b.x = head.x + dx;
        b.y = head.y + dy;
        b.length = 0.02;
        b.angle = 0;
        b.optional = true;
        t.bones.push_back(b);
    };
    add("eye_l", "eye", Rig2DSide::Left, -0.02, -0.08);
    add("eye_r", "eye", Rig2DSide::Right, 0.02, -0.08);
    add("mouth", "mouth", Rig2DSide::None, -0.01, -0.04);

    AssetsProject p;
    std::vector<Rig2DPart> parts;
    int n = 0;
    for (const Rig2DBoneDef& b : t.bones) {
        if (b.optional && b.parent != "head") continue;
        const PartRect r = rect_of(t, b);
        const std::string rel = "assets/face/" + b.name + ".png";
        write_png(p.file(rel), make_image(r.w, r.h, Rgba{200, std::uint8_t(40 + n * 5), 80, 255}));
        Rig2DPart part;
        part.name = b.name;
        part.bone = b.name;
        part.image = rel;
        part.x = r.x;
        part.y = r.y;
        part.width = r.w;
        part.height = r.h;
        part.layer = n++;
        parts.push_back(part);
    }
    Rig2DBuildOptions options;
    options.out = "prefabs/face.prefab.json";
    options.name = "face";
    Result<Json> built = build_rig2d(p.dir, t, parts, options);
    REQUIRE_MESSAGE(built.ok(), built.error().message);

    Json prefab = parse_json(read_all(p.file("prefabs/face.prefab.json")), "prefab").value();
    CHECK(puppet_bones(prefab, "lookX") == std::set<std::string>{"eye_l", "eye_r"});
    CHECK(puppet_bones(prefab, "lookY") == std::set<std::string>{"eye_l", "eye_r"});
    CHECK(puppet_bones(prefab, "mouthRound") == std::set<std::string>{"mouth"});
    CHECK(puppet_bones(prefab, "mouthOpen") == std::set<std::string>{"mouth"});
    // lookX +1 slides the pupils to the side headTurn +1 slides the face parts (the character's right): one rule for both
    auto at_one = [&](const char* param, const char* bone) {
        for (const Json& d : prefab["entity"]["components"]["Puppet2D"]["deformations"])
            if (d["param"] == param && d["bone"] == bone)
                for (const Json& k : d["at"])
                    if (k["value"].get<double>() == 1.0) return k.value("position", Json::array({0.0, 0.0}));
        return Json::array({0.0, 0.0});
    };
    const Json turn = at_one("headTurn", "eye_l"), look = at_one("lookX", "eye_l");
    auto sign = [](const Json& v) { return std::abs(v.get<double>()) < 1e-6 ? 0 : v.get<double>() > 0 ? 1 : -1; };
    REQUIRE((sign(turn[0]) != 0 || sign(turn[1]) != 0));
    CHECK(sign(turn[0]) ==
          sign(look[0]));  // (the bone sits in the head's rotated frame, so a slide may be on either axis)
    CHECK(sign(turn[1]) == sign(look[1]));
    // the engine's order: headTurn, headTilt, ..., breath, lean, mouthRound, lookX, lookY
    const Json& params = (*built)["puppet"]["params"];
    REQUIRE(params.size() >= 3);
    CHECK(params[params.size() - 3] == "mouthRound");
    CHECK(params[params.size() - 2] == "lookX");
    CHECK(params[params.size() - 1] == "lookY");
}
