// rig2d.create and rig2d.restore (M106 P3): a prefab from named parts, read back with read_rig2d.
#include <doctest.h>

#include <cmath>
#include <set>

#include "asset_test_helpers.h"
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
    // joints sit at the overlaps: the forearm starts near the end of the upper arm
    const int up = rig->find_bone("arm_upper_l"), lo = rig->find_bone("arm_lower_l");
    REQUIRE(up >= 0);
    REQUIRE(lo >= 0);
    const auto& U = rig->bones[std::size_t(up)];
    const auto& L = rig->bones[std::size_t(lo)];
    CHECK(std::hypot(L.worldX - U.worldX, L.worldY - U.worldY) == doctest::Approx(U.length).epsilon(0.25));

    Json prefab = parse_json(read_all(p.file("prefabs/hero.prefab.json")), "prefab").value();
    const Json* art = entity_named(prefab["entity"], "arm_upper_l_art");
    REQUIRE(art != nullptr);
    CHECK((*art)["components"].contains("Sprite"));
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
    layers.push_back(Json::object({{"kind", "pixels"}, {"name", "hidden"}, {"source", "assets/hero/head.png"}, {"visible", false}}));
    write_all(p.file("assets/hero.image.json"), Json::object({{"layers", layers}}).dump(2));
    Json r = p.ok("rig2d.create",
                  Json::object({{"image", "assets/hero.image.json"}, {"out", "prefabs/hero.prefab.json"}}));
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
    Json r = p.ok("rig2d.create",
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
    CommandResult r = p.call("rig2d.create", Json::object({{"image", "../elsewhere"}, {"out", "prefabs/hero.prefab.json"}}));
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
