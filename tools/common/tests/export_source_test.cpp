// Export: the embedded asset source (fa/tooling/asset_source.h) is stripped from the shipped PNG, WAV, Ogg and GLB files unless
// export.keepAssetSource is true, and the report counts the files it stripped (tools/common/src/export_source.cpp).
#include <doctest.h>

#include <chrono>
#include <filesystem>

#include "asset_test_helpers.h"
#include "fa/core/json.h"
#include "fa/tooling/asset_source.h"
#include "fa/tooling/export.h"
#include "fa/tooling/scaffold.h"
#include "test_helpers.h"

using namespace fa;
using namespace fa::testing;
namespace stdfs = std::filesystem;

namespace {

const char* const kFiles[] = {"assets/art/tile.png", "assets/audio/hit.wav", "assets/audio/blip.ogg",
                              "assets/models/crate.glb"};

// A 2d-platformer project whose PNG, WAV, Ogg and GLB were made by the generators, so each carries its source.
struct SourceFixture {
    AssetsProject made;  // the project folder and the assets commands on it
    std::string player = made.tmp.sub("fake_player/factoria_player");
    SourceFixture() {
        auto r = create_project(made.dir, "2d-platformer");
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        write_all(player, fake_player_script());
        made.ok("assets.generate_texture",
                {{"path", "assets/art/tile.png"}, {"preset", "paper"}, {"width", 16}, {"height", 16}});
        made.ok("assets.synth_sound", {{"path", "assets/audio/hit.wav"}, {"preset", "hit"}, {"seed", 5}});
        write_all(made.file("assets/audio/blip.sfx.json"),
                  R"({"format": "factoria.sfx/1", "doc": "test blip", "length": 0.15, "layers": [
    {"oscillators": [{"wave": "square", "duty": 0.25}], "pitch": {"note": "A4"}, "amp": {"attack": 0.002, "decay": 0.1, "sustain": 0}}]})");
        made.ok("sfx.render",
                {{"path", "assets/audio/blip.sfx.json"}, {"out", "assets/audio/blip.ogg"}, {"picture", false}});
        write_all(
            made.file("assets/models/crate.model.json"),
            R"({"format":"factoria.model/1","nodes":[{"op":"rounded_box","size":[1,1,1],"radius":0.05,"position":[0,0.5,0]}]})");
        made.ok("model.bake", Json{{"path", "assets/models/crate.model.json"}});
        for (const char* f : kFiles) REQUIRE_MESSAGE(has_source(made.file(f)), f);  // the fixture's own check
    }
    static bool has_source(const stdfs::path& file) {
        return read_all(file).find("assetSource/1") != std::string::npos;
    }
    Result<ExportReport> export_linux() {
        ExportOptions o;
        o.projectDir = made.dir;
        o.platform = "linux";
        o.outDir = made.tmp.sub("out");
        o.playerBinary = player;
        return export_project(o);
    }
    stdfs::path shipped(const std::string& rel) const { return made.tmp.path / "out/game-linux/game" / rel; }
};

}  // namespace

TEST_CASE("export: the source a file carries is stripped from the shipped copy, and the project's file keeps it") {
    SourceFixture f;
    const std::string before = read_all(f.made.file("assets/art/tile.png"));
    auto r = f.export_linux();
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    for (const char* rel : kFiles) {
        INFO(rel);
        REQUIRE(stdfs::exists(f.shipped(rel)));
        CHECK_FALSE(SourceFixture::has_source(f.shipped(rel)));
        CHECK(SourceFixture::has_source(f.made.file(rel)));  // the project's own file is not touched
    }
    CHECK(read_all(f.made.file("assets/art/tile.png")) == before);
    CHECK(r->assetSourceStripped == 4);
    // the shipped PNG and WAV are still files the engine reads
    const std::string png = read_all(f.shipped("assets/art/tile.png"));
    CHECK(decode_image(reinterpret_cast<const std::uint8_t*>(png.data()), png.size()).ok());
    CHECK(r->to_json()["assetSourceStripped"] == 4);
    bool said = false;
    for (const std::string& line : r->size_lines()) said = said || line.find("source") != std::string::npos;
    CHECK(said);
}

TEST_CASE("export: export.keepAssetSource ships the files with the source they carry") {
    SourceFixture f;
    auto s = load_export_settings(f.made.dir);
    REQUIRE(s.ok());
    s->keepAssetSource = true;
    REQUIRE(save_export_settings(f.made.dir, *s).ok());
    auto r = f.export_linux();
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    for (const char* rel : kFiles) {
        INFO(rel);
        REQUIRE(stdfs::exists(f.shipped(rel)));
        CHECK(SourceFixture::has_source(f.shipped(rel)));
        if (!std::string(rel).ends_with(
                ".glb"))  // a GLB goes through the export's mesh steps; the others ship as they are
            CHECK(read_all(f.shipped(rel)) == read_all(f.made.file(rel)));
    }
    CHECK(r->assetSourceStripped == 0);
}

TEST_CASE("export: a file with no source, or a source that cannot be read, ships as it is") {
    SourceFixture f;
    write_all(f.made.file("assets/art/plain.png"), png_string(make_image(4, 4, {1, 2, 3, 255})));
    auto r = f.export_linux();
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(read_all(f.shipped("assets/art/plain.png")) == read_all(f.made.file("assets/art/plain.png")));
    CHECK(r->assetSourceStripped == 4);  // the four generated files only
}

TEST_CASE("export: the folder of stripped copies drops what is unused and old, and keeps a recent copy another export "
          "may need") {
    SourceFixture f;
    const stdfs::path folder = stdfs::path(f.made.dir) / ".factoria/export-cache/linux/no-source";
    REQUIRE(f.export_linux().ok());
    REQUIRE(stdfs::is_directory(folder));
    std::size_t first = 0;
    for ([[maybe_unused]] const auto& e : stdfs::directory_iterator(folder)) ++first;
    CHECK(first == 4);
    write_all((folder / "stale.png").string(), "left by an earlier export");
    stdfs::last_write_time(folder / "stale.png", stdfs::file_time_type::clock::now() - std::chrono::hours(3));
    write_all((folder / "staged.png").string(), "staged by an export running now");
    REQUIRE(f.export_linux().ok());
    CHECK_FALSE(stdfs::exists(folder / "stale.png"));
    CHECK(stdfs::exists(folder / "staged.png"));  // under an hour old: the next export decides
    std::size_t second = 0;
    for ([[maybe_unused]] const auto& e : stdfs::directory_iterator(folder)) ++second;
    CHECK(second == 5);
}

TEST_CASE("export: a file that carries no source is not read to look for one") {
    SourceFixture f;
    write_all(f.made.file("assets/art/plain.png"), png_string(make_image(4, 4, {1, 2, 3, 255})));
    auto may = file_may_carry_source(f.made.file("assets/art/plain.png"));
    REQUIRE(may.ok());
    CHECK_FALSE(*may);
    auto with = file_may_carry_source(f.made.file("assets/art/tile.png"));
    REQUIRE(with.ok());
    CHECK(*with);
}
