// sprite.generate kind creature_parts (M106.5 P5): a folder with one picture per bone of a 2D rig template, which rig2d.create
// takes as it is (docs/assets/ASSETS_SPRITES.md, "A creature in parts").
#include <doctest.h>

#include <format>
#include <set>

#include "asset_test_helpers.h"
#include "rig2d_internal.h"

using namespace fa;
using namespace fa::testing;
using namespace fa::assets_detail;

namespace {

std::string fnv_hex(const std::vector<std::uint8_t>& bytes) {
    std::uint64_t h = 1469598103934665603ULL;
    for (std::uint8_t b : bytes) h = (h ^ b) * 1099511628211ULL;
    return std::format("{:016x}", h);
}

Json parts_args(const std::string& tmpl, int seed, const std::string& out, Json extra = Json::object()) {
    Json params = Json::object({{"template", tmpl}});
    for (auto it = extra.begin(); it != extra.end(); ++it) params[it.key()] = it.value();
    return Json::object({{"kind", "creature_parts"}, {"seed", seed}, {"out", out}, {"params", params}});
}

std::vector<std::string> files_of(const Json& result) {
    std::vector<std::string> out;
    for (const Json& f : result["files"]) out.push_back(f["path"].get<std::string>());
    return out;
}

// One hash of the pixels of every file of the set, in the order of the result.
std::string set_hash(const AssetsProject& p, const Json& result) {
    std::vector<std::uint8_t> all;
    for (const std::string& rel : files_of(result)) {
        const auto px = pixels_of(read_all(p.file(rel)));
        all.insert(all.end(), px.begin(), px.end());
    }
    return fnv_hex(all);
}

std::string bytes_hash(const AssetsProject& p, const Json& result) {
    std::vector<std::uint8_t> all;
    for (const std::string& rel : files_of(result)) {
        const std::string b = read_all(p.file(rel));
        all.insert(all.end(), b.begin(), b.end());
    }
    return fnv_hex(all);
}

}  // namespace

TEST_CASE("creature_parts: one picture per bone of the template, named by the bone") {
    AssetsProject p;
    const Json kinds = p.ok("sprite.generators", Json::object())["kinds"];
    bool found = false;
    for (const Json& k : kinds)
        if (k["kind"] == "creature_parts") {
            found = true;
            CHECK(k["output"] == "folder");
            std::set<std::string> ids;
            for (const Json& param : k["params"])
                if (param["name"] == "template")
                    for (const Json& v : param["values"]) ids.insert(v.get<std::string>());
            const std::vector<std::string> expected = rig2d_template_ids();
            CHECK(ids == std::set<std::string>(expected.begin(), expected.end()));
        }
    CHECK(found);
    for (const std::string& id : rig2d_template_ids()) {
        CAPTURE(id);
        const Rig2DTemplate* t = find_rig2d_template(id);
        REQUIRE(t);
        const Json r = p.ok("sprite.generate", parts_args(id, 3, "assets/c/" + id));
        CHECK(r["folder"] == "assets/c/" + id);
        REQUIRE(r["files"].size() == t->bones.size());
        for (std::size_t i = 0; i < t->bones.size(); ++i) {
            CHECK(r["files"][i]["path"] == "assets/c/" + id + "/" + t->bones[i].name + ".png");
            CHECK(p.exists(r["files"][i]["path"].get<std::string>()));
            CHECK(r["files"][i]["width"].get<int>() >= 6);
        }
        CHECK(has_text(r["nextSteps"], "rig2d.create"));
        CHECK(has_text(r["nextSteps"], "\"kind\":\"walk\"") == (id != "chain"));
    }
}

TEST_CASE("creature_parts: the same seed gives the same bytes, another seed another set") {
    AssetsProject p;
    const Json a = p.ok("sprite.generate", parts_args("quadruped", 5, "assets/c/a"));
    const Json b = p.ok("sprite.generate", parts_args("quadruped", 5, "assets/c/b"));
    const Json c = p.ok("sprite.generate", parts_args("quadruped", 6, "assets/c/c"));
    CHECK(set_hash(p, a) == set_hash(p, b));
    CHECK(set_hash(p, a) != set_hash(p, c));
}

TEST_CASE("creature_parts golden: fixed seeds give these pixels on every toolchain") {
    // Changing what the family draws for the same params and seed fails here: raise SpriteFamily::version and put the new
    // values in.
    struct Golden {
        const char* tmpl;
        const char* hash;
    };
    const Golden golden[] = {{"humanoid_side", "7fc8d0e9bf27e224"},
                             {"humanoid_front", "0c8308d16d01d25b"},
                             {"quadruped", "c4a41e2463f5e5f6"},
                             {"bird", "ea7308cf01fdaa45"},
                             {"chain", "31c627af8bff66f7"}};
    AssetsProject p;
    for (const Golden& g : golden) {
        CAPTURE(g.tmpl);
        const Json r = p.ok("sprite.generate", parts_args(g.tmpl, 7, std::string("assets/g/") + g.tmpl));
        CHECK(set_hash(p, r) == std::string(g.hash));
    }
}

TEST_CASE("creature_parts: rig2d.create takes the folder with nothing unmatched, and the rig walks") {
    AssetsProject p;
    for (const std::string& id : rig2d_template_ids()) {
        for (int seed : {1, 2, 9}) {
            CAPTURE(id);
            CAPTURE(seed);
            const std::string folder = std::format("assets/r/{}_{}", id, seed);
            p.ok("sprite.generate", parts_args(id, seed, folder));
            const std::string prefab = std::format("prefabs/{}_{}.prefab.json", id, seed);
            const Json rig = p.ok("rig2d.create", Json::object({{"image", folder}, {"template", id}, {"out", prefab}}));
            CHECK(rig["unmatched"].empty());
            if (rig.contains("problems")) CHECK(rig["problems"].empty());
            if (id == "chain") continue;  // no anim2d.generate kind poses a chain
            const Json anim =
                p.ok("anim2d.generate",
                     Json::object(
                         {{"rig", prefab}, {"kind", "walk"}, {"out", std::format("anim/{}_{}.anim.json", id, seed)}}));
            CHECK(anim["tracks"].size() > 0);
        }
    }
}

TEST_CASE("creature_parts: the recipe regenerates the whole folder from any one file") {
    AssetsProject p;
    const Json r = p.ok("sprite.generate", parts_args("bird", 4, "assets/c/bird"));
    const std::string before = bytes_hash(p, r);
    const Json recipe = p.manifest()["assets"]["assets/c/bird/head.png"]["provenance"]["recipe"];
    CHECK(recipe["command"] == "sprite.generate");
    CHECK(recipe["args"]["out"] == "assets/c/bird");
    write_all(p.file("assets/c/bird/head.png"), "damaged");
    write_all(p.file("assets/c/bird/tail_1.png"), "damaged");
    const Json again = p.ok("assets.regenerate", Json::object({{"path", "assets/c/bird/wing_l.png"}}));
    CHECK(again.dump().find("assets/c/bird/head.png") != std::string::npos);  // the run lists the whole set
    CHECK(bytes_hash(p, r) == before);
}

TEST_CASE("creature_parts: overwrite is needed, and the undo puts every file back") {
    AssetsProject p;
    const Json first = p.ok("sprite.generate", parts_args("chain", 1, "assets/c/chain"));
    const std::string was = bytes_hash(p, first);
    const CommandResult again = p.call("sprite.generate", parts_args("chain", 2, "assets/c/chain"));
    CHECK_FALSE(again.ok);
    CHECK(again.error.dump().find("already exist") != std::string::npos);
    CHECK(bytes_hash(p, first) == was);  // refused: nothing changed

    Json args = parts_args("chain", 2, "assets/c/chain");
    args["overwrite"] = true;
    const Json second = p.ok("sprite.generate", args);
    CHECK(bytes_hash(p, first) != was);
    p.ok("sprite.restore", second["undo"]["args"]);
    CHECK(bytes_hash(p, first) == was);

    // A fresh folder: the undo deletes the set.
    const Json fresh = p.ok("sprite.generate", parts_args("chain", 3, "assets/c/other"));
    const Json undone = p.ok("sprite.restore", fresh["undo"]["args"]);
    CHECK(undone["files"].size() == fresh["files"].size());
    for (const std::string& rel : files_of(fresh)) CHECK_FALSE(p.exists(rel));
    CHECK_FALSE(p.manifest()["assets"].contains("assets/c/other/chain_1.png"));
}

TEST_CASE("creature_parts: count and seeds are refused, and out must be a folder under assets/") {
    AssetsProject p;
    Json with_count = parts_args("bird", 1, "assets/c/x");
    with_count["count"] = 3;
    CommandResult r = p.call("sprite.generate", with_count);
    CHECK_FALSE(r.ok);
    CHECK(r.error.dump().find("different `out`") != std::string::npos);
    CHECK(r.error.dump().find("/count") != std::string::npos);

    Json with_seeds = parts_args("bird", 1, "assets/c/x");
    with_seeds["seeds"] = Json::array({1, 2});
    r = p.call("sprite.generate", with_seeds);
    CHECK_FALSE(r.ok);
    CHECK(r.error.dump().find("/seeds") != std::string::npos);

    for (const char* bad : {"sprites/c", "assets", "assets/", "../assets/c", "assets/c/x.png", "/tmp/assets/c"}) {
        CAPTURE(bad);
        CHECK_FALSE(p.call("sprite.generate", parts_args("bird", 1, bad)).ok);
    }
    CHECK_FALSE(p.exists("assets/c"));
    CHECK_FALSE(p.call("sprite.generate", parts_args("octopus", 1, "assets/c/x")).ok);
}

TEST_CASE("creature_parts sweep: smallest and largest size, every template, several seeds") {
    for (const std::string& id : rig2d_template_ids()) {
        AssetsProject p;  // one project per template: assets.json is read and written on every file
        for (int size : {32, 33, 128})
            for (int seed : {1, 2}) {
                CAPTURE(id);
                CAPTURE(size);
                CAPTURE(seed);
                const Json r =
                    p.ok("sprite.generate", parts_args(id, seed, std::format("assets/w/{}_{}_{}", id, size, seed),
                                                       Json::object({{"size", size}})));
                for (const Json& f : r["files"]) {
                    const Image img = read_png(p.file(f["path"].get<std::string>()));
                    int opaque = 0;
                    for (std::size_t i = 3; i < img.rgba.size(); i += 4) opaque += img.rgba[i] != 0;
                    CHECK(opaque > 0);
                    CHECK(img.width <= 512);
                    CHECK(img.height <= 512);
                }
            }
    }
}

TEST_CASE("creature_parts: assets.regenerate from a file with no assets.json entry takes its siblings and refuses a "
          "foreign file of the folder") {
    AssetsProject p;
    const Json r = p.ok("sprite.generate", parts_args("bird", 4, "assets/c/bird"));
    const std::string before = bytes_hash(p, r);
    Json m = p.manifest();
    m["assets"] = Json::object();  // every entry lost: only the recipes inside the pictures are left
    write_all(p.file("assets.json"), m.dump(2));
    const Json again = p.ok("assets.regenerate", Json::object({{"path", "assets/c/bird/wing_l.png"}}));
    CHECK(again["count"] == 1);
    CHECK(p.manifest()["assets"].contains("assets/c/bird/head.png"));
    CHECK(bytes_hash(p, r) == before);

    // a picture of the folder that is not part of this set (another recipe): the run would replace it, so it is refused
    Json other = parts_args("bird", 5, "assets/c/elsewhere");
    other["kind"] = "creature";
    other["out"] = "assets/c/elsewhere.png";
    other.erase("params");
    p.ok("sprite.generate", other);
    const std::string victim = files_of(r).front();
    REQUIRE(victim != "assets/c/bird/wing_l.png");
    write_all(p.file(victim), read_all(p.file("assets/c/elsewhere.png")));
    m = p.manifest();
    m["assets"] = Json::object();
    write_all(p.file("assets.json"), m.dump(2));
    const std::string foreign = read_all(p.file(victim));
    const CommandResult refused = p.call("assets.regenerate", Json::object({{"path", "assets/c/bird/wing_l.png"}}));
    REQUIRE_FALSE(refused.ok);
    CHECK(refused.error["code"] == "unsafe_recipe");
    CHECK(read_all(p.file(victim)) == foreign);
}

TEST_CASE("sprite.restore files: an invalid item changes no file, and a failure part way names the files put back") {
    AssetsProject p;
    const Json made = p.ok("sprite.generate", parts_args("chain", 1, "assets/c/chain"));
    const std::string was = bytes_hash(p, made);
    Json files = made["undo"]["args"]["files"];
    REQUIRE(files.size() >= 2);
    files.push_back(Json{{"path", "assets/c/chain/zzz.png"}, {"png", "not a png"}, {"provenance", nullptr}});
    const CommandResult bad = p.call("sprite.restore", Json::object({{"files", files}}));
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error["message"].get<std::string>().find("/files/") != std::string::npos);
    CHECK(bytes_hash(p, made) == was);  // nothing was deleted
    // a path outside assets/ is refused the same way
    files.erase(files.size() - 1);
    files.push_back(Json{{"path", "other/x.png"}, {"png", nullptr}, {"provenance", nullptr}});
    CHECK_FALSE(p.call("sprite.restore", Json::object({{"files", files}})).ok);
    CHECK(bytes_hash(p, made) == was);
}

TEST_CASE(
    "creature_parts: undoing a new set removes its folder when it is empty, and not when it holds something else") {
    AssetsProject p;
    const Json a = p.ok("sprite.generate", parts_args("chain", 1, "assets/c/gone"));
    p.ok("sprite.restore", a["undo"]["args"]);
    CHECK_FALSE(p.exists("assets/c/gone"));
    const Json b = p.ok("sprite.generate", parts_args("chain", 1, "assets/c/kept"));
    write_all(p.file("assets/c/kept/notes.txt"), "mine");
    p.ok("sprite.restore", b["undo"]["args"]);
    CHECK(p.exists("assets/c/kept/notes.txt"));
}
