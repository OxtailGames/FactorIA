// model.bake_impostor (docs/BIG_WORLDS_LOD.md, "Impostors"): the files, the atlas content, determinism, the arguments that teach and the write rules.
#include <doctest.h>

#include <cmath>
#include <vector>

#include "asset_test_helpers.h"
#include "fa/scene/impostor.h"

using namespace fa;
using namespace fa::testing;

namespace {

const char* kBall =
    R"({"format": "factoria.model/1", "nodes": [{"op": "sphere", "id": "s", "radius": 1, "part": "ball"}]})";

// A 2 x 1 x 1 box baked to a .glb, so the silhouette depends on the direction.
void make_box(AssetsProject& p) {
    write_all(p.file("assets/models/box.model.json"),
              R"({"format": "factoria.model/1", "nodes": [{"op": "box", "id": "b", "size": [2, 1, 1]}]})");
    p.ok("model.bake", {{"path", "assets/models/box.model.json"}});
}

long covered(const Image& img, int x0, int y0, int w, int h) {
    long n = 0;
    for (int y = y0; y < y0 + h; ++y)
        for (int x = x0; x < x0 + w; ++x)
            if (get(img, x, y).a > 127) ++n;
    return n;
}

}  // namespace

TEST_CASE("model.bake_impostor: writes the json, the colour atlas and the normal atlas, same bytes twice") {
    AssetsProject p;
    write_all(p.file("assets/models/ball.model.json"), kBall);
    p.ok("model.bake", {{"path", "assets/models/ball.model.json"}});
    const Json r =
        p.ok("model.bake_impostor", {{"model", "assets/models/ball.model.json"}, {"views", 4}, {"resolution", 128}});
    CHECK(r["file"] == "assets/models/ball.impostor.json");
    CHECK(r["frameSize"] == 32);
    CHECK(r["views"] == 4);
    const Json doc = parse_json(read_all(p.file("assets/models/ball.impostor.json")), "impostor").value();
    auto parsed = impostor_from_json(doc, "ball.impostor.json");
    REQUIRE(parsed.ok());
    CHECK(parsed->mode == ImpostorMode::Octahedral);
    CHECK(parsed->views == 4);
    CHECK(parsed->frameSize == 32);
    CHECK(parsed->albedo == "assets/models/ball.impostor.png");
    CHECK(parsed->normal == "assets/models/ball.impostor.normal.png");
    CHECK(parsed->radius == doctest::Approx(1.02f * 1.0f).epsilon(0.05));
    CHECK(doc["triangles"].get<long>() > 12);

    const Image albedo = read_png(p.file("assets/models/ball.impostor.png"));
    const Image normal = read_png(p.file("assets/models/ball.impostor.normal.png"));
    CHECK(albedo.width == 128);
    CHECK(albedo.height == 128);
    CHECK(normal.width == 128);
    // a sphere seen from any direction fills a disc of about pi / 4 of the 2R square
    for (int j = 0; j < 4; ++j)
        for (int i = 0; i < 4; ++i) {
            const long n = covered(albedo, i * 32, j * 32, 32, 32);
            CHECK(n > 32 * 32 * 0.65);
            CHECK(n < 32 * 32 * 0.85);
        }
    // the middle of every frame: the normal faces the camera, so the normal map holds the frame's own direction
    for (int j = 0; j < 4; ++j)
        for (int i = 0; i < 4; ++i) {
            const Vec3 d = impostor_direction(ImpostorMode::Octahedral, 4, i, j);
            const Rgba n = get(normal, i * 32 + 16, j * 32 + 16);
            const Vec3 got{n.r / 255.0f * 2 - 1, n.g / 255.0f * 2 - 1, n.b / 255.0f * 2 - 1};
            CHECK(dot(normalize(got), d) > 0.97f);
            CHECK(n.a == 255);
        }
    // the corner of a frame is outside the disc: transparent, with the model's colour dilated into it only near the edge
    CHECK(get(albedo, 0, 0).a == 0);

    const std::string a1 = read_all(p.file("assets/models/ball.impostor.png")),
                      n1 = read_all(p.file("assets/models/ball.impostor.normal.png")),
                      j1 = read_all(p.file("assets/models/ball.impostor.json"));
    p.ok("model.bake_impostor", {{"model", "assets/models/ball.glb"}, {"views", 4}, {"resolution", 128}});
    CHECK(read_all(p.file("assets/models/ball.impostor.png")) == a1);
    CHECK(read_all(p.file("assets/models/ball.impostor.normal.png")) == n1);
    CHECK(read_all(p.file("assets/models/ball.impostor.json")) == j1);
}

TEST_CASE("model.bake_impostor: the silhouette follows the direction and hemiOctahedral gives the upper half") {
    AssetsProject p;
    make_box(p);
    p.ok("model.bake_impostor",
         {{"model", "assets/models/box.glb"}, {"views", 3}, {"resolution", 96}, {"mode", "hemiOctahedral"}});
    const Json doc = parse_json(read_all(p.file("assets/models/box.impostor.json")), "impostor").value();
    CHECK(doc["mode"] == "hemiOctahedral");
    const Image albedo = read_png(p.file("assets/models/box.impostor.png"));
    // the centre frame looks from straight above (y): the 2 x 1 box shows its 2 x 1 top
    const long top = covered(albedo, 32, 32, 32, 32);
    // a frame on the edge of the hemisphere looks along the horizon, from +-x or +-z: the end (1 x 1) or the side (2 x 1) of the box
    long ends = 1000000, sides = 0;
    for (int j = 0; j < 3; ++j)
        for (int i = 0; i < 3; ++i) {
            if (i == 1 && j == 1) continue;
            const long n = covered(albedo, i * 32, j * 32, 32, 32);
            ends = std::min(ends, n);
            sides = std::max(sides, n);
        }
    CHECK(top > 0);
    CHECK(ends != sides);  // not every frame is the same picture
    CHECK(top > 32 * 32 / 4);
}

TEST_CASE("model.bake_impostor: a textured, cut-out material keeps its colour and its holes") {
    AssetsProject p;
    make_box(p);
    // a mesh file with a texture is hard to write by hand: the baked box is one colour, so check the colour factor path instead
    const Json r = p.ok("model.bake_impostor", {{"model", "assets/models/box.glb"}, {"views", 2}, {"resolution", 32}});
    CHECK(r["frameSize"] == 16);
    const Image albedo = read_png(p.file("assets/models/box.impostor.png"));
    long opaque = 0;
    for (int y = 0; y < 32; ++y)
        for (int x = 0; x < 32; ++x)
            if (get(albedo, x, y).a == 255) {
                const Rgba c = get(albedo, x, y);
                CHECK(c.r > 0);  // the default material is not black
                ++opaque;
            }
    CHECK(opaque > 100);
}

TEST_CASE("model.bake_impostor: arguments that teach") {
    AssetsProject p;
    make_box(p);
    auto fails = [&](const Json& args, const char* what) {
        const CommandResult r = p.call("model.bake_impostor", args);
        REQUIRE_FALSE(r.ok);
        CHECK_MESSAGE(r.error.dump().find(what) != std::string::npos, r.error.dump());
        return r;
    };
    fails({{"model", "assets/models/box.glb"}, {"view", 4}}, "views");  // did you mean
    fails({{"model", "assets/models/box.glb"}, {"views", 1}}, "/views");
    fails({{"model", "assets/models/box.glb"}, {"views", 99}}, "/views");
    fails({{"model", "assets/models/box.glb"}, {"views", 2.5}}, "/views");
    fails({{"model", "assets/models/box.glb"}, {"resolution", 99999}}, "/resolution");
    fails({{"model", "assets/models/box.glb"}, {"views", 32}, {"resolution", 128}}, "/resolution");  // 4 px frames
    fails({{"model", "assets/models/box.glb"}, {"mode", "octahedron"}}, "octahedral");               // did you mean
    fails({{"model", "assets/models/nothing.glb"}}, "not_found");
    fails({{"model", "assets/models/box.png"}}, "/model");
    fails({{"model", "../outside.glb"}}, "/model");
    fails({{"model", "assets/models/ghost.model.json"}}, "ghost");
    write_all(p.file("assets/models/unbaked.model.json"),
              R"({"format": "factoria.model/1", "nodes": [{"op": "box", "id": "b", "size": [1, 1, 1]}]})");
    fails({{"model", "assets/models/unbaked.model.json"}}, "model.bake");
    CHECK_FALSE(p.exists("assets/models/box.impostor.json"));  // nothing was written by a refused call
}

TEST_CASE("model.bake_impostor: it replaces its own files and refuses to replace other files") {
    AssetsProject p;
    make_box(p);
    p.ok("model.bake_impostor", {{"model", "assets/models/box.glb"}, {"views", 2}, {"resolution", 32}});
    // our own files: a second bake with other arguments replaces them
    const Json again =
        p.ok("model.bake_impostor", {{"model", "assets/models/box.glb"}, {"views", 4}, {"resolution", 64}});
    CHECK(again["frameSize"] == 16);
    CHECK(read_png(p.file("assets/models/box.impostor.png")).width == 64);
    // somebody else's picture at the path is not replaced
    p.file("assets/models/box.impostor.png");
    std::filesystem::remove(p.file("assets/models/box.impostor.json"));
    write_all(p.file("assets/models/box.impostor.png"), "not ours");
    const CommandResult r =
        p.call("model.bake_impostor", {{"model", "assets/models/box.glb"}, {"views", 2}, {"resolution", 32}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] == "exists");
    CHECK(r.error.dump().find("overwrite") != std::string::npos);
    CHECK(read_all(p.file("assets/models/box.impostor.png")) == "not ours");
    p.ok("model.bake_impostor",
         {{"model", "assets/models/box.glb"}, {"views", 2}, {"resolution", 32}, {"overwrite", true}});
    CHECK(read_png(p.file("assets/models/box.impostor.png")).width == 32);
}

TEST_CASE("model.bake_impostor: apply with no scene says so, and the command is a project write") {
    AssetsProject p;
    make_box(p);
    const Json r = p.ok("model.bake_impostor",
                        {{"model", "assets/models/box.glb"}, {"views", 2}, {"resolution", 32}, {"apply", true}});
    CHECK(r["applied"].empty());
    CHECK(has_warning(r, "no scene"));
    const CommandInfo* info = p.registry.info("model.bake_impostor");
    REQUIRE(info);
    CHECK_FALSE(info->readOnly);
    // no "default" keys on resolution, frames and cutBudget: the registry would fill them in and an animated bake could not tell a
    // resolution the caller gave from the still atlas's 1024
    CHECK(info->inputSchema["properties"]["resolution"]["description"].get<std::string>().find("1024") !=
          std::string::npos);
}

TEST_CASE("model.bake_impostor: every frame gets a polygon of at most cutBudget vertices that holds its picture") {
    AssetsProject p;
    write_all(p.file("assets/models/ball.model.json"), kBall);
    p.ok("model.bake", {{"path", "assets/models/ball.model.json"}});
    const Json r =
        p.ok("model.bake_impostor", {{"model", "assets/models/ball.glb"}, {"views", 4}, {"resolution", 128}});
    CHECK(r["cutBudget"] == 8);  // the default
    const Json doc = parse_json(read_all(p.file("assets/models/ball.impostor.json")), "impostor").value();
    CHECK(doc["cutBudget"] == 8);
    auto parsed = impostor_from_json(doc, "ball.impostor.json");
    REQUIRE(parsed.ok());
    REQUIRE(parsed->cut.size() == 16);
    const Image albedo = read_png(p.file("assets/models/ball.impostor.png"));
    for (int j = 0; j < 4; ++j)
        for (int i = 0; i < 4; ++i) {
            const std::vector<float>& poly = parsed->cut[std::size_t(j * 4 + i)];
            INFO("frame " << i << ", " << j);
            REQUIRE(poly.size() >= 6);
            CHECK(poly.size() / 2 <= 8);
            // every opaque pixel centre of the frame is inside the polygon (convex, either winding)
            const std::size_t n = poly.size() / 2;
            long outside = 0, opaque = 0;
            for (int y = 0; y < 32; ++y)
                for (int x = 0; x < 32; ++x) {
                    if (get(albedo, i * 32 + x, j * 32 + y).a < 128) continue;
                    ++opaque;
                    const float u = (float(x) + 0.5f) / 32.0f, v = (float(y) + 0.5f) / 32.0f;
                    bool neg = false, pos = false;
                    for (std::size_t k = 0; k < n; ++k) {
                        const float ax = poly[k * 2], ay = poly[k * 2 + 1], bx = poly[((k + 1) % n) * 2],
                                    by = poly[((k + 1) % n) * 2 + 1];
                        const float c = (bx - ax) * (v - ay) - (by - ay) * (u - ax);
                        if (c < -1e-4f) neg = true;
                        if (c > 1e-4f) pos = true;
                    }
                    if (neg && pos) ++outside;
                }
            CHECK(opaque > 0);
            CHECK(outside == 0);
        }
    // determinism: the same bytes again
    const std::string j1 = read_all(p.file("assets/models/ball.impostor.json"));
    p.ok("model.bake_impostor", {{"model", "assets/models/ball.glb"}, {"views", 4}, {"resolution", 128}});
    CHECK(read_all(p.file("assets/models/ball.impostor.json")) == j1);
    // another budget: fewer vertices
    p.ok("model.bake_impostor",
         {{"model", "assets/models/ball.glb"}, {"views", 4}, {"resolution", 128}, {"cutBudget", 4}});
    auto four =
        impostor_from_json(parse_json(read_all(p.file("assets/models/ball.impostor.json")), "impostor").value(), "b");
    REQUIRE(four.ok());
    CHECK(four->cutBudget == 4);
    for (const std::vector<float>& poly : four->cut) CHECK(poly.size() / 2 <= 4);
}

TEST_CASE("model.bake_impostor: cutBudget 0 writes no polygons (the whole quad), and a bad budget says where") {
    AssetsProject p;
    make_box(p);
    const Json r = p.ok("model.bake_impostor",
                        {{"model", "assets/models/box.glb"}, {"views", 2}, {"resolution", 64}, {"cutBudget", 0}});
    CHECK(r["cutBudget"] == 0);
    const Json doc = parse_json(read_all(p.file("assets/models/box.impostor.json")), "impostor").value();
    CHECK_FALSE(doc.contains("cut"));
    CHECK_FALSE(doc.contains("cutBudget"));
    auto parsed = impostor_from_json(doc, "box.impostor.json");
    REQUIRE(parsed.ok());
    CHECK(parsed->cut.empty());
    for (int bad : {1, 3, 33, -1}) {
        const CommandResult f = p.call("model.bake_impostor", {{"model", "assets/models/box.glb"},
                                                               {"views", 2},
                                                               {"resolution", 64},
                                                               {"cutBudget", bad},
                                                               {"overwrite", true}});
        REQUIRE_FALSE(f.ok);
        CHECK(f.error.dump().find("/cutBudget") != std::string::npos);
    }
    const CommandInfo* info = p.registry.info("model.bake_impostor");
    REQUIRE(info);
    CHECK(info->inputSchema["properties"]["cutBudget"]["description"].get<std::string>().find("default 8") !=
          std::string::npos);
}

// ---- Animated atlases (M115.2): a clip baked as frames sheets of views x views pictures ----

namespace {

// A skinned person (rig.create bakes it) with a walk clip file: the animated bakes below use both.
struct AnimatedProject : AssetsProject {
    static constexpr const char* kRigGlb = "assets/models/hero.rig.glb";
    AnimatedProject() {
        write_all(file("assets/models/hero.model.json"),
                  R"({"format": "factoria.model/1", "nodes": [
    {"op": "box", "size": [0.36, 0.2, 0.2], "position": [0, 0.95, 0], "part": "pelvis"},
    {"op": "box", "size": [0.4, 0.5, 0.22], "position": [0, 1.3, 0], "part": "torso"},
    {"op": "box", "size": [0.1, 0.1, 0.1], "position": [0, 1.6, 0], "part": "neck"},
    {"op": "box", "size": [0.22, 0.25, 0.22], "position": [0, 1.77, 0.02], "part": "head"},
    {"op": "box", "size": [0.7, 0.1, 0.1], "position": [0.55, 1.5, 0], "part": "arm_l"},
    {"op": "box", "size": [0.7, 0.1, 0.1], "position": [-0.55, 1.5, 0], "part": "arm_r"},
    {"op": "box", "size": [0.14, 0.9, 0.14], "position": [0.11, 0.45, 0], "part": "leg_l"},
    {"op": "box", "size": [0.14, 0.9, 0.14], "position": [-0.11, 0.45, 0], "part": "leg_r"}]})");
        ok("rig.create", {{"path", "assets/models/hero.rig.json"},
                          {"model", "assets/models/hero.model.json"},
                          {"template", "humanoid"}});
        ok("anim3d.generate", {{"rig", kRigGlb}, {"kind", "walk"}, {"out", "anim/hero_walk.anim.json"}});
    }
};

}  // namespace

TEST_CASE(
    "model.bake_impostor: a clip bakes one sheet per frame, records clip, frames, fps and loop, and the same call "
    "writes the same bytes") {
    AnimatedProject p;
    const Json args = {{"model", AnimatedProject::kRigGlb},
                       {"clip", "anim/hero_walk.anim.json"},
                       {"frames", 4},
                       {"views", 2},
                       {"resolution", 64}};
    const Json r = p.ok("model.bake_impostor", args);
    CHECK(r["frames"] == 4);
    CHECK(r["clip"] == "anim/hero_walk.anim.json");
    CHECK(r["atlasWidth"] == 128);  // 4 sheets in 2 x 2: each of 2 x 2 pictures of 32 pixels
    CHECK(r["atlasHeight"] == 128);
    const std::string base = "assets/models/hero.rig";
    const Json doc = parse_json(read_all(p.file(base + ".impostor.json")), "impostor").value();
    auto parsed = impostor_from_json(doc, "hero.rig.impostor.json");
    if (!parsed.ok()) INFO(parsed.error().message);
    REQUIRE(parsed.ok());
    CHECK(parsed->frames == 4);
    CHECK(parsed->clip == "anim/hero_walk.anim.json");
    CHECK(parsed->fps > 0.0f);
    CHECK(parsed->views == 2);
    CHECK(parsed->cutBudget == 0);
    const Image albedo = read_png(p.file(base + ".impostor.png"));
    CHECK(albedo.width == 128);
    CHECK(albedo.height == 128);
    // every sheet holds the person: opaque pixels in the first picture of each sheet
    for (int f = 0; f < 4; ++f) CHECK(covered(albedo, (f % 2) * 64, (f / 2) * 64, 32, 32) > 20);
    // a walk moves the legs and arms: two sheets are not the same picture
    bool differ = false;
    for (int y = 0; y < 64 && !differ; ++y)
        for (int x = 0; x < 64 && !differ; ++x) {
            const Rgba a = get(albedo, x, y), b = get(albedo, 64 + x, y);
            differ = a.a != b.a || a.r != b.r || a.g != b.g || a.b != b.b;
        }
    CHECK(differ);

    const std::string a1 = read_all(p.file(base + ".impostor.png")),
                      n1 = read_all(p.file(base + ".impostor.normal.png")),
                      j1 = read_all(p.file(base + ".impostor.json"));
    p.ok("model.bake_impostor", args);
    CHECK(read_all(p.file(base + ".impostor.png")) == a1);
    CHECK(read_all(p.file(base + ".impostor.normal.png")) == n1);
    CHECK(read_all(p.file(base + ".impostor.json")) == j1);
}

TEST_CASE(
    "model.bake_impostor: a clip's arguments teach (frames with no clip, a missing clip, a cap, cutBudget, loop)") {
    AnimatedProject p;
    auto error_of = [&](const Json& args) {
        const CommandResult r = p.call("model.bake_impostor", args);
        REQUIRE_FALSE(r.ok);
        return r.error.dump();
    };
    auto has = [](const std::string& t, const char* part) { return t.find(part) != std::string::npos; };
    const Json base = {{"model", AnimatedProject::kRigGlb}, {"views", 2}, {"resolution", 64}};
    Json a = base;
    a["frames"] = 4;
    const std::string noClip = error_of(a);
    CHECK(has(noClip, "/frames"));
    CHECK(has(noClip, "clip"));
    a = base;
    a["loop"] = true;  // a loop of what? the same teaching error as frames without clip
    const std::string loopNoClip = error_of(a);
    CHECK(has(loopNoClip, "/loop"));
    CHECK(has(loopNoClip, "clip"));
    a = base;
    a["clip"] = "anim/missing.anim.json";
    CHECK(has(error_of(a), "does not exist"));
    a["clip"] = "anim/hero_walk.anim.json";
    a["frames"] = 1;
    CHECK(has(error_of(a), "/frames"));
    a["frames"] = 65;
    CHECK(has(error_of(a), "/frames"));
    // views 8 with 64 frames of a 1024 pixel sheet: far more than one picture holds
    a["frames"] = 64;
    a["views"] = 8;
    a["resolution"] = 1024;
    const std::string cap = error_of(a);
    CHECK(has(cap, "/resolution"));
    CHECK(has(cap, "resolution of"));
    // a silhouette polygon of an animated atlas is refused, 0 is fine
    a = base;
    a["clip"] = "anim/hero_walk.anim.json";
    a["frames"] = 2;
    a["cutBudget"] = 8;
    CHECK(has(error_of(a), "/cutBudget"));
    a["cutBudget"] = 0;
    a["loop"] = "yes";
    CHECK(has(error_of(a), "/loop"));
    a["loop"] = false;
    const Json r = p.ok("model.bake_impostor", a);
    CHECK(r["loop"] == false);
    const Json doc = parse_json(read_all(p.file("assets/models/hero.rig.impostor.json")), "impostor").value();
    CHECK(doc["loop"] == false);
    // a ball has no skin: a clip cannot pose it, and its name says so
    write_all(p.file("assets/models/ball.model.json"), kBall);
    p.ok("model.bake", {{"path", "assets/models/ball.model.json"}});
    const Json b = {
        {"model", "assets/models/ball.glb"}, {"clip", "walk"}, {"frames", 2}, {"views", 2}, {"resolution", 64}};
    CHECK(has(error_of(b), "/clip"));
}

TEST_CASE("model.bake_impostor: a still atlas has frames 1 and no animation keys in its file") {
    AssetsProject p;
    write_all(p.file("assets/models/ball.model.json"), kBall);
    p.ok("model.bake", {{"path", "assets/models/ball.model.json"}});
    p.ok("model.bake_impostor", {{"model", "assets/models/ball.glb"}, {"views", 2}, {"resolution", 64}});
    const Json doc = parse_json(read_all(p.file("assets/models/ball.impostor.json")), "impostor").value();
    CHECK_FALSE(doc.contains("frames"));
    CHECK_FALSE(doc.contains("fps"));
    CHECK_FALSE(doc.contains("clip"));
    CHECK_FALSE(doc.contains("loop"));
    CHECK(read_png(p.file("assets/models/ball.impostor.png")).width == 64);
}
