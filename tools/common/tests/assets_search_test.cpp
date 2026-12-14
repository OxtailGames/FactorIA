// assets.search (fa/tooling/assets_search.h): the query by colour, caption, prompt, tag, length and loudness of a sound, the kind
// filter, the limit, the reasons, the order, and the cache in .factoria/assets-search.json (reused, stale, damaged, not savable).
#include <doctest.h>

#include <cmath>
#include <fstream>
#include <numbers>

#include "audio_test_wav.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/scene/mesh_store.h"
#include "fa/tooling/assets_search.h"
#include "fa/tooling/tooling.h"
#include "test_helpers.h"

using namespace fa;
using fa::testing::TempDir;
namespace stdfs = std::filesystem;

namespace {

std::string png_bytes(int w, int h, std::uint8_t r, std::uint8_t g, std::uint8_t b, std::uint8_t a = 255) {
    Image img;
    img.width = w;
    img.height = h;
    img.rgba.resize(std::size_t(w) * std::size_t(h) * 4);
    for (std::size_t i = 0; i < std::size_t(w) * std::size_t(h); ++i) {
        img.rgba[i * 4 + 0] = r;
        img.rgba[i * 4 + 1] = g;
        img.rgba[i * 4 + 2] = b;
        img.rgba[i * 4 + 3] = a;
    }
    const auto bytes = encode_png(img);
    return std::string(bytes.begin(), bytes.end());
}

// A 16-bit mono WAV of white-ish noise (a fixed generator, so the same bytes every run) at `peakDb`.
std::string noise_wav(double seconds, double peakDb, int rate = 44100) {
    const std::size_t n = std::size_t(seconds * rate);
    const double amp = std::pow(10.0, peakDb / 20.0);
    std::string b;
    auto u32 = [&](std::uint32_t v) {
        for (int i = 0; i < 4; ++i) b.push_back(char(v >> (8 * i)));
    };
    auto u16 = [&](std::uint16_t v) {
        b.push_back(char(v));
        b.push_back(char(v >> 8));
    };
    b += "RIFF";
    u32(std::uint32_t(36 + n * 2));
    b += "WAVEfmt ";
    u32(16);
    u16(1);
    u16(1);
    u32(std::uint32_t(rate));
    u32(std::uint32_t(rate * 2));
    u16(2);
    u16(16);
    b += "data";
    u32(std::uint32_t(n * 2));
    std::uint32_t state = 12345;
    for (std::size_t i = 0; i < n; ++i) {
        state = state * 1664525u + 1013904223u;
        const double v = (double((state >> 8) & 0xFFFF) / 32768.0 - 1.0) * amp;
        u16(std::uint16_t(std::int16_t(std::lround(v * 32767.0))));
    }
    return b;
}

struct Project {
    TempDir dir;
    CommandRegistry reg;

    Project() {
        write(
            "factoria.json",
            R"({"format":"factoria.project/1","name":"S","id":"com.example.s","mainScene":"scenes/main.scene.json"})");
        write("assets/img/item_a.png", png_bytes(32, 32, 255, 0, 0));
        write("assets/img/item_b.png", png_bytes(32, 32, 0, 0, 255));
        write("assets/img/item_c.png", png_bytes(64, 64, 0, 90, 45));
        write("assets/img/tree_a.png", png_bytes(32, 32, 40, 170, 60));
        write("assets/img/tree_b.png", png_bytes(32, 32, 40, 170, 60));
        write("assets/sfx/zap.wav", fa::testing::sine_wav(0.3, -6.0));
        write("assets/sfx/pad.wav", fa::testing::sine_wav(2.0, -40.0));
        write("assets/sfx/hiss.wav", noise_wav(1.5, -12.0));
        write("assets/sfx/zap.qoa", "not a real qoa file");
        write("assets.json", R"({"format":"factoria.assets/1","assets":{
            "assets/img/item_b.png":{"provenance":{"origin":"generated","date":"2026-01-02","provider":"fake",
                "prompt":"pixel painting of a sapphire","caption":"a faceted crystal gem","tags":["jewel","loot"]}},
            "assets/img/tree_a.png":{"provenance":{"origin":"original","date":"2026-01-02","caption":"a tree with leaves"}},
            "assets/img/tree_b.png":{"provenance":{"origin":"original","date":"2026-01-02","caption":"a bare tree, winter"}},
            "assets/sfx/zap.wav":{"provenance":{"origin":"original","date":"2026-01-02","caption":"sci-fi zap","tags":["laser"]}}}})");
        register_tooling_commands(reg, dir.str());
    }

    void write(const std::string& rel, const std::string& bytes) const {
        // From UTF-8: a std::string path is read in the ANSI code page on Windows, which would name café.png cafÃ©.png
        fa::testing::write_all(dir.path / fa::fs::path_from_utf8(rel), bytes);
    }

    assets_search::SearchResult search(const std::string& query, const std::string& kind = {}, int limit = 20) const {
        assets_search::Options o;
        o.query = query;
        o.kind = kind;
        o.limit = limit;
        auto r = assets_search::search(dir.path, o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().message));
        return r.value();
    }
    stdfs::path cache() const { return dir.path / assets_search::kCacheFile; }
};

std::string top(const assets_search::SearchResult& r) { return r.hits.empty() ? std::string() : r.hits.front().path; }

bool has_why(const assets_search::Hit& h, const std::string& field, const std::string& word = {}) {
    for (const auto& w : h.why)
        if (w.field == field && (word.empty() || w.word == word)) return true;
    return false;
}

const assets_search::Hit* find_hit(const assets_search::SearchResult& r, const std::string& path) {
    for (const auto& h : r.hits)
        if (h.path == path) return &h;
    return nullptr;
}

}  // namespace

TEST_CASE("assets.search: words of a name, a query and a colour") {
    using namespace assets_search;
    CHECK(split_words("assets/sfx/FootstepGravel_01.wav") ==
          std::vector<std::string>{"assets", "sfx", "footstep", "gravel", "01", "wav"});
    CHECK(split_words("HTTPServer-dark_green") == std::vector<std::string>{"http", "server", "dark", "green"});
    CHECK(query_words("a red potion") == std::vector<std::string>{"red", "potion"});
    CHECK(query_words("a tree with no leaves") == std::vector<std::string>{"tree", "-leaves"});
    CHECK(colour_name(255, 0, 0) == "red");
    CHECK(colour_name(0, 0, 255) == "blue");
    CHECK(colour_name(0, 0, 0) == "black");
    CHECK(colour_name(255, 255, 255) == "white");
    CHECK(colour_name(0, 90, 45) == "dark green");
}

TEST_CASE("assets.search: a colour, and why it matched") {
    Project p;
    auto red = p.search("red");
    REQUIRE(!red.hits.empty());
    CHECK(top(red) == "assets/img/item_a.png");
    CHECK(has_why(red.hits.front(), "colour", "red"));
    CHECK(red.hits.front().kind == "texture");
    CHECK(red.hits.front().score > 0);
    CHECK(top(p.search("a blue picture")) == "assets/img/item_b.png");
    CHECK(top(p.search("dark green")) == "assets/img/item_c.png");
    for (const auto& h : red.hits) {
        CHECK_FALSE(h.why.empty());
        CHECK(h.coverage > 0);
    }
}

TEST_CASE("assets.search: caption, prompt and tag words, with the field they came from") {
    Project p;
    auto crystal = p.search("crystal");
    REQUIRE(!crystal.hits.empty());
    CHECK(top(crystal) == "assets/img/item_b.png");
    CHECK(has_why(crystal.hits.front(), "caption", "crystal"));
    CHECK(crystal.hits.front().caption == "a faceted crystal gem");

    auto sapphire = p.search("sapphire");
    REQUIRE(!sapphire.hits.empty());
    CHECK(top(sapphire) == "assets/img/item_b.png");
    CHECK(has_why(sapphire.hits.front(), "prompt", "sapphire"));

    auto tag = p.search("laser");
    REQUIRE(!tag.hits.empty());
    CHECK(top(tag) == "assets/sfx/zap.wav");
    CHECK(has_why(tag.hits.front(), "tags", "laser"));
    // A synonym of a tag: "jewel" and a gem is not one, but loot is exact.
    CHECK(top(p.search("loot")) == "assets/img/item_b.png");
    // A part of a word: "crystals" is the same word.
    CHECK(top(p.search("crystals")) == "assets/img/item_b.png");
}

TEST_CASE("assets.search: a sound by its length, loudness and timbre") {
    Project p;
    auto shortSound = p.search("short sound", "audio");
    REQUIRE(!shortSound.hits.empty());
    CHECK(top(shortSound) == "assets/sfx/zap.wav");
    CHECK(has_why(shortSound.hits.front(), "duration", "short"));

    auto twoSeconds = p.search("2 seconds");
    REQUIRE(!twoSeconds.hits.empty());
    CHECK(top(twoSeconds) == "assets/sfx/pad.wav");
    CHECK(has_why(twoSeconds.hits.front(), "duration"));
    CHECK(top(p.search("2s")) == "assets/sfx/pad.wav");
    CHECK(top(p.search("1.5 sec")) == "assets/sfx/hiss.wav");

    CHECK(top(p.search("loud", "audio")) != "assets/sfx/pad.wav");
    auto quiet = p.search("quiet", "audio");
    REQUIRE(!quiet.hits.empty());
    CHECK(top(quiet) == "assets/sfx/pad.wav");
    CHECK(has_why(quiet.hits.front(), "loudness", "quiet"));

    auto noisy = p.search("noisy", "audio");
    REQUIRE(!noisy.hits.empty());
    CHECK(top(noisy) == "assets/sfx/hiss.wav");
    CHECK(has_why(noisy.hits.front(), "timbre", "noisy"));
    auto tonal = p.search("tonal", "audio");
    REQUIRE(!tonal.hits.empty());
    CHECK(top(tonal) != "assets/sfx/hiss.wav");
    CHECK(find_hit(tonal, "assets/sfx/hiss.wav") == nullptr);
    CHECK(find_hit(tonal, "assets/sfx/zap.wav") != nullptr);
}

TEST_CASE("assets.search: no, a word the asset must not have") {
    Project p;
    auto r = p.search("tree with no leaves");
    REQUIRE(r.hits.size() >= 2);
    CHECK(r.hits[0].path == "assets/img/tree_b.png");
    CHECK(r.hits[1].path == "assets/img/tree_a.png");
    CHECK(has_why(r.hits[1], "excluded"));
    CHECK(r.hits[0].score > r.hits[1].score);
}

TEST_CASE("assets.search: a model by its material and part, a name with an accent") {
    Project p;
    MeshInput in;
    in.positions = {0, 0, 0, 4, 0, 0, 4, 2, 0, 0, 2, 1};
    in.indices = {0, 1, 2, 0, 2, 3};
    in.hasIndices = true;
    MeshSubmesh sub;
    sub.material.name = "wood_planks";
    sub.part = "lid";
    sub.start = 0;
    sub.count = 6;
    in.submeshes = {sub};
    auto data = build_mesh_data(in);
    REQUIRE(data.ok());
    auto glb = mesh_to_glb(data.value(), "assets/models/crate.glb");
    REQUIRE(glb.ok());
    p.write("assets/models/crate.glb", std::string(glb.value().begin(), glb.value().end()));
    p.write(std::string("assets/img/caf\xC3\xA9.png"), png_bytes(16, 16, 255, 255, 0));

    auto planks = p.search("planks");
    REQUIRE(!planks.hits.empty());
    CHECK(top(planks) == "assets/models/crate.glb");
    CHECK(planks.hits.front().kind == "model");
    CHECK(has_why(planks.hits.front(), "material"));
    CHECK(top(p.search("lid", "mesh")) == "assets/models/crate.glb");
    CHECK(top(p.search("yellow")) == "assets/img/caf\xC3\xA9.png");
    CHECK(top(p.search("caf\xC3\xA9")) == "assets/img/caf\xC3\xA9.png");
}

TEST_CASE("assets.search: the kind filter, the limit and the twins of a compressed file") {
    Project p;
    auto all = p.search("sound");
    REQUIRE(all.hits.size() == 3);  // the three .wav files; zap.qoa is the twin of zap.wav
    for (const auto& h : all.hits) CHECK(h.kind == "audio");
    CHECK(p.search("red", "audio").hits.empty());
    auto images = p.search("red", "image");
    REQUIRE(!images.hits.empty());
    for (const auto& h : images.hits) CHECK(h.kind == "texture");
    CHECK(images.stats.assets == 5);

    auto two = p.search("sound", "", 2);
    CHECK(two.hits.size() == 2);
    CHECK(two.matches == 3);
    CHECK(p.search("sound", "", 1).hits.size() == 1);
    for (const auto& h : all.hits) CHECK(h.path != "assets/sfx/zap.qoa");

    assets_search::Options o;
    o.query = "red";
    o.kind = "textur";
    auto bad = assets_search::search(p.dir.path, o);
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("/kind") != std::string::npos);
    CHECK(bad.error().hint.find("texture") != std::string::npos);
}

TEST_CASE("assets.search: the same project gives the same answer, in the same order") {
    Project p;
    for (const char* q : {"red", "sound", "tree", "short loud sound", "gem"}) {
        const Json first = assets_search::result_to_json(p.search(q));
        // Without the cache (measured again) and with it.
        std::error_code ec;
        stdfs::remove(p.cache(), ec);
        const Json second = assets_search::result_to_json(p.search(q));
        const Json third = assets_search::result_to_json(p.search(q));
        CHECK(first["results"] == second["results"]);
        CHECK(second["results"] == third["results"]);
    }
    // Equal scores keep the path order: two pictures of one colour and no other word.
    auto trees = p.search("green");
    REQUIRE(trees.hits.size() >= 2);
    for (std::size_t i = 1; i < trees.hits.size(); ++i) {
        CHECK(trees.hits[i - 1].score >= trees.hits[i].score);
        if (trees.hits[i - 1].score == trees.hits[i].score) CHECK(trees.hits[i - 1].path < trees.hits[i].path);
    }
}

TEST_CASE("assets.search: the second search reads no asset file") {
    Project p;
    auto first = p.search("red");
    CHECK(first.stats.filesRead == 8);  // five pictures and three sounds
    CHECK(first.stats.computed == 8);
    CHECK(first.stats.reused == 0);
    CHECK(first.stats.cacheRebuilt);
    CHECK(first.stats.cacheSaved);
    CHECK(stdfs::exists(p.cache()));

    auto second = p.search("blue");
    CHECK(second.stats.filesRead == 0);
    CHECK(second.stats.computed == 0);
    CHECK(second.stats.reused == 8);
    CHECK_FALSE(second.stats.cacheRebuilt);
    CHECK_FALSE(second.stats.cacheSaved);  // nothing changed: the file is not written again
    const auto stampBefore = stdfs::last_write_time(p.cache());
    p.search("green");
    CHECK(stdfs::last_write_time(p.cache()) == stampBefore);
}

TEST_CASE("assets.search: a changed file is measured again, and only that one") {
    Project p;
    CHECK(top(p.search("red")) == "assets/img/item_a.png");
    // A picture of another size and colour at the same path.
    p.write("assets/img/item_a.png", png_bytes(48, 48, 0, 0, 255));
    auto again = p.search("red");
    CHECK(again.stats.computed == 1);
    CHECK(again.stats.filesRead == 1);
    CHECK(again.stats.reused == 7);
    CHECK(again.stats.cacheSaved);
    CHECK(find_hit(again, "assets/img/item_a.png") == nullptr);
    // A new file and a removed one.
    p.write("assets/img/item_d.png", png_bytes(16, 16, 255, 0, 0));
    std::error_code ec;
    stdfs::remove(p.dir.path / "assets/img/item_b.png", ec);
    auto third = p.search("red");
    CHECK(third.stats.computed == 1);
    CHECK(top(third) == "assets/img/item_d.png");
    CHECK(p.search("crystal").hits.empty());  // its entry in assets.json stays, the file is gone: not an asset any more
    auto fourth = p.search("red");
    CHECK(fourth.stats.filesRead == 0);
}

TEST_CASE("assets.search: the text of assets.json is not cached") {
    Project p;
    CHECK(p.search("leaves").hits.size() >= 1);
    p.write(
        "assets.json",
        R"({"format":"factoria.assets/1","assets":{"assets/sfx/pad.wav":{"provenance":{"origin":"original","date":"2026-01-02","tags":["ambience"]}}}})");
    auto r = p.search("ambience");
    REQUIRE(!r.hits.empty());
    CHECK(top(r) == "assets/sfx/pad.wav");
    CHECK(r.stats.filesRead == 0);
}

TEST_CASE("assets.search: a damaged, empty or old cache is rebuilt, never an error") {
    Project p;
    const Json good = assets_search::result_to_json(p.search("red"))["results"];
    for (
        const std::string& text :
        {std::string("{ this is not json"), std::string(), std::string("[]"),
         std::string(R"({"format":"other/1","version":1,"files":{}})"),
         std::string(R"({"format":"factoria.assets-search/1","version":99,"files":{}})"),
         std::string(
             R"({"format":"factoria.assets-search/1","version":1,"files":{"assets/img/item_a.png":{"stamp":[1],"ok":true}}})"),
         std::string(
             R"({"format":"factoria.assets-search/1","version":1,"files":{"assets/img/item_a.png":{"stamp":[1,2,3,4,5,6],"ok":true,"f":{"t":"image","w":"x"}}}})")}) {
        fa::testing::write_all(p.cache(), text);
        auto r = p.search("red");
        CHECK(assets_search::result_to_json(r)["results"] == good);
        CHECK(r.stats.computed == 8);
        CHECK(r.stats.cacheSaved);
        auto next = p.search("red");  // and the rebuilt one is good
        CHECK(next.stats.filesRead == 0);
        CHECK_FALSE(next.stats.cacheRebuilt);
    }
    // A cache whose stamps no longer fit: the files are measured again.
    std::string text = fa::testing::read_all(p.cache());
    const std::size_t at = text.find("\"stamp\":[");
    REQUIRE(at != std::string::npos);
    text.insert(at + 9, "7");
    fa::testing::write_all(p.cache(), text);
    auto r = p.search("red");
    CHECK(r.stats.computed >= 1);
    CHECK(top(r) == "assets/img/item_a.png");
}

TEST_CASE("assets.search: a cache that cannot be saved is a note, not an error") {
    Project p;
    // A folder where the file goes: the replace fails the way a file another program holds open does on Windows.
    stdfs::create_directories(p.cache());
    auto r = p.search("red");
    CHECK(top(r) == "assets/img/item_a.png");
    CHECK_FALSE(r.stats.cacheSaved);
    CHECK_FALSE(r.stats.cacheNote.empty());
    const Json j = assets_search::result_to_json(r);
    CHECK(j["index"]["cacheNote"].is_string());
}

TEST_CASE("assets.search: files beyond what one call measures wait for the next") {
    Project p;
    assets_search::Options o;
    o.query = "red";
    o.maxCompute = 3;
    auto first = assets_search::search(p.dir.path, o);
    REQUIRE(first.ok());
    CHECK(first.value().stats.computed == 3);
    CHECK(first.value().stats.pending == 5);
    CHECK_FALSE(first.value().stats.cancelled);
    const Json note = assets_search::result_to_json(first.value());
    CHECK(note["note"].is_string());
    auto second = assets_search::search(p.dir.path, o);
    auto third = assets_search::search(p.dir.path, o);
    REQUIRE(third.ok());
    CHECK(third.value().stats.pending == 0);
    CHECK(third.value().stats.reused + third.value().stats.computed == 8);
}

TEST_CASE("assets.search: a cancel flag ends the search") {
    Project p;
    std::atomic<bool> cancel{true};
    assets_search::Options o;
    o.query = "red";
    o.cancel = &cancel;
    auto r = assets_search::search(p.dir.path, o);
    REQUIRE(r.ok());
    CHECK(r.value().stats.cancelled);
    CHECK(r.value().stats.filesRead == 0);
    CHECK_FALSE(stdfs::exists(p.cache()));
}

TEST_CASE("assets.search: the command, its result and its errors") {
    Project p;
    auto ok = p.reg.call("assets.search", Json::object({{"query", "red potion"}, {"limit", 5}}));
    REQUIRE(ok.ok);
    CHECK(ok.result["words"] == Json::array({"red", "potion"}));
    REQUIRE(ok.result["results"].is_array());
    REQUIRE(!ok.result["results"].empty());
    const Json& first = ok.result["results"][0];
    CHECK(first["path"] == "assets/img/item_a.png");
    CHECK(first["why"].is_array());
    CHECK(first["why"][0]["field"].is_string());
    CHECK(ok.result["index"]["assets"] == 8);

    for (const Json& args :
         {Json::object(), Json::object({{"query", 3}}), Json::object({{"query", "the a of"}}),
          Json::object({{"query", "red"}, {"limit", 0}}), Json::object({{"query", "red"}, {"limit", 5000}}),
          Json::object({{"query", "red"}, {"limit", "x"}}), Json::object({{"query", "red"}, {"kind", "images"}}),
          Json::object({{"query", std::string(600, 'a')}}),
          Json::object({{"query", "a b c d e f g h i j k l m n o"}})}) {
        auto bad = p.reg.call("assets.search", args);
        CHECK_MESSAGE(!bad.ok, args.dump());
    }
    auto noQuery = p.reg.call("assets.search", Json::object());
    CHECK(noQuery.error.dump().find("query") != std::string::npos);
    auto noLimit = p.reg.call("assets.search", Json::object({{"query", "red"}, {"limit", 0}}));
    CHECK(noLimit.error.dump().find("limit") != std::string::npos);
    auto stop = p.reg.call("assets.search", Json::object({{"query", "the a of"}}));
    CHECK(stop.error.dump().find("/query") != std::string::npos);

    const CommandInfo* info = p.reg.info("assets.search");
    REQUIRE(info != nullptr);
    CHECK(info->readOnly);
    CHECK(info->category == "assets");
}

TEST_CASE("assets.search: a project with no assets, and one that is not a folder of assets") {
    TempDir dir;
    fa::testing::write_all(dir.path / "factoria.json",
                           R"({"format":"factoria.project/1","name":"E","id":"com.example.e"})");
    assets_search::Options o;
    o.query = "red";
    auto r = assets_search::search(dir.path, o);
    REQUIRE(r.ok());
    CHECK(r.value().hits.empty());
    CHECK(r.value().stats.assets == 0);
    // A damaged assets.json leaves the files searchable.
    fa::testing::write_all(dir.path / "assets/a.png", png_bytes(8, 8, 255, 0, 0));
    fa::testing::write_all(dir.path / "assets.json", "{ not json");
    auto again = assets_search::search(dir.path, o);
    REQUIRE(again.ok());
    CHECK(again.value().hits.size() == 1);
}

TEST_CASE("assets.search: a picture is transparent when a fifth of its pixels are clear") {
    Project p;
    auto with_clear = [&](const char* rel, int clearRows) {  // 10 rows of 10 pixels, the first rows clear
        Image img;
        img.width = img.height = 10;
        img.rgba.assign(10 * 10 * 4, 255);
        for (int i = 0; i < clearRows * 10; ++i) img.rgba[std::size_t(i) * 4 + 3] = 0;
        const auto bytes = encode_png(img);
        p.write(rel, std::string(bytes.begin(), bytes.end()));
    };
    with_clear("assets/img/ghost_few.png", 1);   // 10% clear
    with_clear("assets/img/ghost_many.png", 4);  // 40% clear
    auto r = p.search("transparent", "texture");
    const auto* many = find_hit(r, "assets/img/ghost_many.png");
    REQUIRE(many != nullptr);
    CHECK(has_why(*many, "transparency", "transparent"));
    const auto* few = find_hit(r, "assets/img/ghost_few.png");
    CHECK((few == nullptr || !has_why(*few, "transparency", "transparent")));
    CHECK(find_hit(r, "assets/img/item_a.png") == nullptr);  // an opaque picture is not transparent
}

TEST_CASE(
    "assets.search: a path of assets.json that leaves the project, is absolute, hidden or only differs in case is no "
    "other file") {
    Project p;
    const stdfs::path outside = p.dir.path.parent_path() / "fa_search_outside_red.png";
    fa::testing::write_all(outside, png_bytes(8, 8, 255, 0, 0));
    p.write(".factoria/hidden_red.png", png_bytes(8, 8, 255, 0, 0));
    p.write("assets/.cache/hidden_red2.png", png_bytes(8, 8, 255, 0, 0));
    const std::size_t before = p.search("red").stats.assets;
    const std::string absolute = fa::fs::path_to_utf8(outside);
    Json manifest = Json::object({{"format", "factoria.assets/1"}, {"assets", Json::object()}});
    for (const std::string& key :
         {std::string("../fa_search_outside_red.png"), std::string("assets/../../fa_search_outside_red.png"), absolute,
          std::string(".factoria/hidden_red.png"), std::string("assets/.cache/hidden_red2.png"),
          std::string("Assets/Img/ITEM_A.PNG")})
        manifest["assets"][key] =
            Json::object({{"provenance", Json::object({{"origin", "original"}, {"caption", "red"}})}});
    p.write("assets.json", manifest.dump());
    const auto r = p.search("red");
    std::error_code ec;
    stdfs::remove(outside, ec);
    CHECK(r.stats.assets == before);
    for (const auto& h : r.hits) {
        INFO(h.path);
        CHECK(h.path.find("outside") == std::string::npos);
        CHECK(h.path.find("hidden") == std::string::npos);
    }
    int itemA = 0;
    for (const auto& h : r.hits) itemA += fa::to_lower(h.path) == "assets/img/item_a.png" ? 1 : 0;
    CHECK(itemA == 1);  // on a case-insensitive disk too: one file, not two
}

TEST_CASE("assets.search: a manifest key with a colon is a file name, and an exact key beats a case twin") {
    Project p;
    Json manifest = Json::object({{"format", "factoria.assets/1"}, {"assets", Json::object()}});
    auto caption = [](const char* word) {
        return Json::object({{"provenance", Json::object({{"origin", "original"}, {"caption", word}})}});
    };
#ifndef _WIN32
    p.write("assets/img/a:b.png", png_bytes(8, 8, 255, 0, 0));
    manifest["assets"]["assets/img/a:b.png"] = caption("quokka");
#endif
    manifest["assets"]["C:/windows/quokka.png"] = caption("quokka");  // a drive letter is never a project file
    // Two files that differ only in case: only a case-sensitive disk keeps both.
    p.write("assets/img/Twin.png", png_bytes(8, 8, 255, 0, 0));
    p.write("assets/img/twin.png", png_bytes(8, 8, 0, 0, 255));
    const bool caseSensitive = stdfs::exists(p.dir.path / "assets/img/Twin.png") &&
                               stdfs::exists(p.dir.path / "assets/img/twin.png") &&
                               fa::testing::read_all(p.dir.path / "assets/img/Twin.png") !=
                                   fa::testing::read_all(p.dir.path / "assets/img/twin.png");
    manifest["assets"]["assets/img/twin.png"] = caption("zebra");
    p.write("assets.json", manifest.dump());
#ifndef _WIN32
    const auto q = p.search("quokka");
    CHECK(find_hit(q, "assets/img/a:b.png") != nullptr);
    for (const auto& h : q.hits) CHECK(h.path.find("windows") == std::string::npos);
#endif
    if (caseSensitive) {
        const auto z = p.search("zebra");
        CHECK(find_hit(z, "assets/img/twin.png") != nullptr);
        CHECK(find_hit(z, "assets/img/Twin.png") == nullptr);
    }
}

TEST_CASE("assets.search: the cache drops the files that are gone, also when a kind is asked") {
    Project p;
    p.search("red");
    CHECK(fa::testing::read_all(p.cache()).find("item_b.png") != std::string::npos);
    stdfs::remove(p.dir.path / "assets/img/item_b.png");
    stdfs::remove(p.dir.path / "assets/sfx/zap.wav");
    const auto r = p.search("red", "texture");
    CHECK(r.stats.cacheSaved);
    const std::string text = fa::testing::read_all(p.cache());
    CHECK(text.find("item_b.png") == std::string::npos);
    CHECK(text.find("zap.wav") == std::string::npos);
    CHECK(text.find("pad.wav") != std::string::npos);             // not looked at this time, still there
    CHECK(p.search("red", "texture").stats.cacheSaved == false);  // and then nothing changes: no rewrite
}

TEST_CASE("assets.search: low and deep are not dark, and dark finds a dark colour") {
    Project p;
    CHECK(find_hit(p.search("low poly"), "assets/img/item_c.png") == nullptr);
    CHECK(find_hit(p.search("deep"), "assets/img/item_c.png") == nullptr);
    CHECK(find_hit(p.search("dark", "texture"), "assets/img/item_c.png") != nullptr);
}

#if !defined(_WIN32)
TEST_CASE("assets.search: a file that cannot be read now is not cached as one that has no features") {
    Project p;
    const stdfs::path locked = p.dir.path / "assets/img/locked.png";
    p.write("assets/img/locked.png", png_bytes(8, 8, 255, 0, 0));
    stdfs::permissions(locked, stdfs::perms::none);
    if (std::ifstream(locked, std::ios::binary).good()) {  // running as root: the file is readable anyway
        stdfs::permissions(locked, stdfs::perms::owner_all);
        return;
    }
    const auto first = p.search("red");
    CHECK(find_hit(first, "assets/img/locked.png") == nullptr);
    CHECK(first.stats.skipped >= 1);
    CHECK(fa::testing::read_all(p.cache()).find("locked.png") == std::string::npos);
    stdfs::permissions(locked, stdfs::perms::owner_all);
    const auto second = p.search("red");
    CHECK(find_hit(second, "assets/img/locked.png") != nullptr);  // measured as soon as it can be read
}
#endif
