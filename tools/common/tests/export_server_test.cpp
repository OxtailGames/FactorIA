// project.export {server: true}: the folder a dedicated server runs from.
#include <doctest.h>

#include <algorithm>

#include "audio_test_wav.h"
#include "fa/audio/analysis.h"
#include "fa/core/image.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/export.h"
#include "fa/tooling/scaffold.h"
#include "pe_test_helpers.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;
namespace pe = fa::testing::pe;

namespace {

// A picture that does not compress to nothing, so that its stand-in is smaller.
std::string noisy_png(int width, int height) {
    std::vector<std::uint8_t> gray(static_cast<std::size_t>(width) * static_cast<std::size_t>(height));
    std::uint32_t seed = 12345;
    for (std::uint8_t& g : gray) {
        seed = seed * 1103515245u + 12345u;
        g = static_cast<std::uint8_t>(seed >> 16);
    }
    const std::vector<std::uint8_t> png = encode_png_gray8(width, height, gray.data());
    return std::string(png.begin(), png.end());
}

std::vector<std::uint8_t> bytes_of(const std::string& s) { return std::vector<std::uint8_t>(s.begin(), s.end()); }

bool lists(const Json& list, const std::string& path) {
    return std::find(list.begin(), list.end(), Json(path)) != list.end();
}

struct ServerFixture {
    testing::TempDir tmp;
    std::string proj = tmp.sub("proj");
    std::string player = tmp.sub("fake_player/factoria_player");
    ServerFixture() {
        auto r = create_project(proj, "2d-platformer");
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        testing::write_all(player, testing::fake_player_script());
    }
    void write(const std::string& rel, const std::string& data) { testing::write_all(stdfs::path(proj) / rel, data); }
    ExportOptions options(const std::string& platform) {
        ExportOptions o;
        o.projectDir = proj;
        o.platform = platform;
        o.outDir = tmp.sub("out");
        o.playerBinary = player;
        o.server = true;
        return o;
    }
};

}  // namespace

TEST_CASE("export server: a plain folder with stand-ins for what only a client draws or plays") {
    ServerFixture f;
    const std::string picture = noisy_png(96, 64);
    const std::string heights = noisy_png(33, 33);
    const std::string late = noisy_png(17, 17);
    const std::string wav = testing::sine_wav(2.0, -12.0);
    f.write("assets/poster.png", picture);
    f.write("assets/heights.png", heights);
    f.write("assets/late.png", late);
    f.write("assets/theme.wav", wav);
    f.write("assets/sky.hdr", "#?RADIANCE\n\n-Y 1 +X 1\n\x80\x80\x80\x80");
    f.write("data/land.json", R"({"Terrain": {"heightmap": "assets/heights.png"}})");
    f.write("scripts/dig.js",
            "// sets another heightmap while the game runs\nexport const next = 'assets/late.png';\n");

    auto report = export_project(f.options("linux"));
    REQUIRE_MESSAGE(report.ok(), (report.ok() ? "" : report.error().to_string()));
    const stdfs::path out = f.tmp.path / "out/proj-linux-server";
    CHECK(stdfs::path(report->outputDir).filename() == "proj-linux-server");
    CHECK(stdfs::exists(out / kServerMarkerFile));
    CHECK(stdfs::exists(out / "proj"));
    CHECK_FALSE(stdfs::exists(out / "proj.desktop"));
    CHECK_FALSE(stdfs::exists(out / "proj.png"));

    const stdfs::path game = out / "game";
    // The picture only a client draws: the same size, far smaller.
    const std::string shipped = testing::read_all(game / "assets/poster.png");
    CHECK(shipped.size() < picture.size() / 4);
    const auto size = image_size(bytes_of(shipped).data(), shipped.size());
    REQUIRE(size.ok());
    CHECK(size->width == 96);
    CHECK(size->height == 64);
    // What the simulation reads ships as it is: a map a Terrain names, and one a script that speaks of maps names.
    CHECK(testing::read_all(game / "assets/heights.png") == heights);
    CHECK(testing::read_all(game / "assets/late.png") == late);
    // The sound: silent and the same length.
    const std::string sound = testing::read_all(game / "assets/theme.wav");
    CHECK(sound.size() < wav.size() / 4);
    const auto decoded = decode_audio(bytes_of(sound), ".wav");
    REQUIRE(decoded.ok());
    REQUIRE(decoded->channels == 1);
    CHECK(static_cast<double>(decoded->samples.size()) / decoded->rate == doctest::Approx(2.0).epsilon(0.01));
    CHECK(
        std::all_of(decoded->samples.begin(), decoded->samples.end(), [](float s) { return s > -0.01f && s < 0.01f; }));
    CHECK_FALSE(stdfs::exists(game / "assets/sky.hdr"));

    REQUIRE(report->server.is_object());
    CHECK(lists(report->server["standIns"], "assets/poster.png"));
    CHECK(lists(report->server["standIns"], "assets/theme.wav"));
    CHECK_FALSE(lists(report->server["standIns"], "assets/heights.png"));
    CHECK(lists(report->server["keptForSimulation"], "assets/heights.png"));
    CHECK(lists(report->server["keptForSimulation"], "assets/late.png"));
    CHECK(lists(report->server["leftOut"], "assets/sky.hdr"));
    CHECK(report->server["savedBytes"].get<std::uint64_t>() > 10000);
    CHECK(report->to_json().contains("server"));
    // The project is as it was.
    CHECK(testing::read_all(stdfs::path(f.proj) / "assets/poster.png") == picture);
    CHECK(testing::read_all(stdfs::path(f.proj) / "assets/theme.wav") == wav);
}

TEST_CASE("export server: net.server.keep ships whole what a script names while the game runs") {
    ServerFixture f;
    const std::string picture = noisy_png(96, 64);
    for (const char* name : {"levels/a", "levels/b", "one", "poster"})
        f.write(std::string("assets/") + name + ".png", picture);
    Json project = Json::parse(testing::read_all(stdfs::path(f.proj) / "factoria.json"));
    project["net"]["server"]["keep"] = Json::array({"assets/levels/", "assets/one.png", "assets/two.png"});
    f.write("factoria.json", project.dump());

    auto report = export_project(f.options("linux"));
    REQUIRE_MESSAGE(report.ok(), (report.ok() ? "" : report.error().to_string()));
    const stdfs::path game = f.tmp.path / "out/proj-linux-server/game";
    CHECK(testing::read_all(game / "assets/levels/a.png") == picture);
    CHECK(testing::read_all(game / "assets/levels/b.png") == picture);
    CHECK(testing::read_all(game / "assets/one.png") == picture);
    CHECK(testing::read_all(game / "assets/poster.png").size() < picture.size() / 4);
    CHECK(lists(report->server["keptForSimulation"], "assets/levels/a.png"));
    bool told = false;
    for (const std::string& w : report->warnings) told = told || w.find("assets/two.png") != std::string::npos;
    CHECK(told);
}

TEST_CASE("export server: a windows player is made a console program") {
    ServerFixture f;
    f.player = f.tmp.sub("fake_player/factoria_player.exe");
    const pe::Bytes exe = pe::build_pe(pe::placeholder_blobs(pe::solid(8, 200, 0, 0))).bytes;
    testing::write_all(f.player, std::string(exe.begin(), exe.end()));

    ExportOptions o = f.options("windows");
    o.allowPlayerMismatch = true;  // a made-up PE: it has no build fingerprint to compare
    auto report = export_project(o);
    REQUIRE_MESSAGE(report.ok(), (report.ok() ? "" : report.error().to_string()));
    const std::string out = testing::read_all(f.tmp.path / "out/proj-windows-server/proj.exe");
    const pe::Bytes patched(out.begin(), out.end());
    REQUIRE(patched.size() > 0x40);
    const std::size_t subsystem = pe::get32(patched, 0x3C) + 24 + 68;
    REQUIRE(patched.size() > subsystem + 1);
    CHECK(patched[subsystem] == 3);
    CHECK(patched[subsystem + 1] == 0);
}

TEST_CASE("export server: only computers, and only as a folder") {
    ServerFixture f;
    for (const char* platform : {"web", "android", "ios", "playable"}) {
        auto report = export_project(f.options(platform));
        REQUIRE_FALSE(report.ok());
        CHECK(report.error().message.find("/server applies to linux, windows and macos only") != std::string::npos);
    }
    ExportOptions o = f.options("linux");
    o.format = "appimage";
    auto report = export_project(o);
    REQUIRE_FALSE(report.ok());
    CHECK(report.error().message.find("/server with /format 'appimage'") != std::string::npos);
    CHECK_FALSE(stdfs::exists(f.tmp.path / "out/proj-linux-server"));
}
