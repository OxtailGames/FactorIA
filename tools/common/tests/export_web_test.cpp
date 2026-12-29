// `factoria export --platform web`: the folder (index.html, the player's two files, game.pak), the page's placeholders, the
// zip for itch.io, and the errors of a missing player. The player is a fake: two small files with the right names.
#include "fa/core/engine_version.h"
#include <doctest.h>

#include <algorithm>
#include <cstdint>
#include <cstdlib>
#include <filesystem>
#include <map>
#include <optional>

#define MINIZ_HEADER_FILE_ONLY
#define MINIZ_NO_ZLIB_COMPATIBLE_NAMES
#include <encoder/basisu_miniz.h>

#include "fa/core/build_info.h"
#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/pack.h"
#include "fa/core/strings.h"
#include "fa/core/json.h"
#include "fa/script/bytecode.h"
#include "fa/tooling/export.h"
#include "fa/tooling/player_slot_patch.h"
#include "fa/core/player_slot.h"
#include "fa/tooling/scaffold.h"
#include "export_internal.h"  // web_wasm_page_bytes, web_deflate_raw
#include "fa/tooling/setup.h"
#include "fa_test_paths.h"  // FA_REPO_ROOT
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

// A wasm stand-in: the magic, the build fingerprint (`fingerprint`, none when empty), the profile marker (`profile`, none when
// empty: a player built before the marker) and padding up to 1008 bytes.
std::string fake_wasm(const std::string& fingerprint, const std::string& profile = {}) {
    std::string bytes = std::string("\0asm\1\0\0\0", 8);
    if (!fingerprint.empty()) bytes += "FA-BUILD-FINGERPRINT:" + fingerprint + ";";
    if (!profile.empty()) bytes += "FA-PLAYER-PROFILE:" + profile + ";";
    return bytes + std::string(1008 - bytes.size(), 'w');
}

std::string fake_player(const testing::TempDir& tmp, const std::string& fingerprint = build_fingerprint(),
                        const char* folder = "web-player", const std::string& profile = {}) {
    const stdfs::path dir = tmp.sub(folder);
    testing::write_all(dir / "factoria_player.js", "// fake emscripten glue\n");
    testing::write_all(dir / "factoria_player.wasm", fake_wasm(fingerprint, profile));
    return dir.string();
}

std::string make_project(const testing::TempDir& tmp, const std::string& name = "Web Test") {
    const std::string dir = tmp.sub("proj");
    ScaffoldOptions so;
    so.name = name;
    so.id = "com.example.webtest";
    auto r = create_project(dir, "2d-platformer", so);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    return dir;
}

ExportOptions web_options(const testing::TempDir& tmp, const std::string& proj) {
    ExportOptions o;
    o.projectDir = proj;
    o.platform = "web";
    o.outDir = tmp.sub("out");
    o.playerBinary = fake_player(tmp);
    return o;
}

bool has(const std::vector<std::string>& v, const std::string& s) {
    return std::find(v.begin(), v.end(), s) != v.end();
}

std::uint32_t u16(const std::string& s, std::size_t at) {
    return static_cast<unsigned char>(s[at]) | (static_cast<unsigned char>(s[at + 1]) << 8);
}
std::uint32_t u32(const std::string& s, std::size_t at) { return u16(s, at) | (u16(s, at + 2) << 16); }

// The files of a zip (name -> content), read through its central directory like any unzip tool does. Empty on a malformed zip.
std::map<std::string, std::string> read_zip(const std::string& zip, std::vector<std::string>* order = nullptr) {
    std::map<std::string, std::string> out;
    if (zip.size() < 22) return out;
    const std::size_t eocd = zip.size() - 22;  // no archive comment
    REQUIRE(u32(zip, eocd) == 0x06054b50);
    const std::uint32_t count = u16(zip, eocd + 10);
    std::size_t at = u32(zip, eocd + 16);
    for (std::uint32_t i = 0; i < count; ++i) {
        REQUIRE(u32(zip, at) == 0x02014b50);
        const std::uint32_t method = u16(zip, at + 10), crc = u32(zip, at + 16), csize = u32(zip, at + 20),
                            size = u32(zip, at + 24);
        const std::uint32_t nameLen = u16(zip, at + 28), extra = u16(zip, at + 30), comment = u16(zip, at + 32),
                            local = u32(zip, at + 42);
        const std::string name = zip.substr(at + 46, nameLen);
        at += 46 + nameLen + extra + comment;
        REQUIRE(u32(zip, local) == 0x04034b50);
        const std::size_t data = local + 30 + u16(zip, local + 26) + u16(zip, local + 28);
        std::string content;
        if (method == 0) {
            content = zip.substr(data, csize);
        } else {
            REQUIRE(method == 8);
            std::size_t n = 0;
            void* heap = buminiz::tinfl_decompress_mem_to_heap(zip.data() + data, csize, &n, 0);  // raw deflate
            REQUIRE(heap != nullptr);
            content.assign(static_cast<const char*>(heap), n);
            std::free(heap);
        }
        CHECK(content.size() == size);
        CHECK(static_cast<std::uint32_t>(buminiz::mz_crc32(buminiz::mz_crc32(0, nullptr, 0),
                                                           reinterpret_cast<const unsigned char*>(content.data()),
                                                           content.size())) == crc);
        if (order) order->push_back(name);
        out[name] = std::move(content);
    }
    return out;
}

struct ScopedHome {  // FACTORIA_HOME somewhere empty: no players installed by an earlier `setup players`
    std::string old;
    bool had = false;
    explicit ScopedHome(const std::string& dir) {
        if (const char* cur = std::getenv("FACTORIA_HOME")) {
            had = true;
            old = cur;
        }
        set(dir.c_str());
    }
    ~ScopedHome() { set(had ? old.c_str() : ""); }
    static void set(const char* v) {
#if defined(_WIN32)
        _putenv_s("FACTORIA_HOME", v);
#else
        if (*v)
            setenv("FACTORIA_HOME", v, 1);
        else
            unsetenv("FACTORIA_HOME");
#endif
    }
};

}  // namespace

TEST_CASE("export web: the folder holds the page, the player's two files and the game in one pack") {
    testing::TempDir tmp;
    ExportOptions o = web_options(tmp, make_project(tmp));
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const stdfs::path root = r->outputDir;
    CHECK(root.filename().string() == "web-test-web");
    CHECK(r->mode == "explicit");
    CHECK(r->pack == "game.pak");
    CHECK(r->format == "zip");
    CHECK(has(r->files, "index.html"));
    CHECK(has(r->files, "factoria_player.js"));
    CHECK(has(r->files, "factoria_player.wasm"));
    CHECK(has(r->files, "game.pak"));
    CHECK(has(r->files, "FACTORIA_NOTICES.txt"));
    CHECK(r->notices == "FACTORIA_NOTICES.txt");
    CHECK_FALSE(has(r->files, "game/factoria.json"));  // never a game/ folder: one pack, release or not

    const std::string html = testing::read_all(root / "index.html");
    CHECK(html.find("<title>Web Test</title>") != std::string::npos);
    CHECK(html.find("{{") == std::string::npos);
    CHECK(testing::read_all(root / "factoria_player.js") == "// fake emscripten glue\n");
    const std::uintmax_t wasmBytes = stdfs::file_size(root / "factoria_player.wasm");
    CHECK(wasmBytes == 1008);
    CHECK(html.find(std::to_string(wasmBytes)) != std::string::npos);
    CHECK(html.find(std::to_string(stdfs::file_size(root / "game.pak"))) != std::string::npos);

    auto pack = PackReader::open((root / "game.pak").string());
    REQUIRE_MESSAGE(pack.ok(), (pack.ok() ? "" : pack.error().message));
    CHECK((*pack)->contains("factoria.json"));
    CHECK((*pack)->is_release());  // the pack of every web export carries the release mark
}

TEST_CASE("export web: the game the page downloads holds no file of tools/") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    for (const char* file : {"tools/windows/maker.js", "tools/count.js", "tools/scene/reach.js"})
        testing::write_all(stdfs::path(proj) / file, "export default { view() { return { kind: \"column\" }; } };\n");
    auto r = export_project(web_options(tmp, proj));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    for (const std::string& file : r->files) CHECK_MESSAGE(file.find("tools/") == std::string::npos, file);
    const auto pack = PackReader::open(stdfs::path(r->outputDir) / "game.pak");
    REQUIRE_MESSAGE(pack.ok(), (pack.ok() ? "" : pack.error().to_string()));
    CHECK(pack.value()->contains("factoria.json"));
    CHECK(pack.value()->list("tools", true).empty());
    for (const std::string& file : pack.value()->list("", true)) CHECK_MESSAGE(!file.ends_with("maker.js"), file);
}

TEST_CASE("export web: gem-roller's page and pack hold no file of tools/") {
    testing::TempDir tmp;
    const stdfs::path proj = stdfs::path(tmp.sub("gem-roller"));
    stdfs::copy(stdfs::path(FA_REPO_ROOT) / "examples" / "gem-roller", proj, stdfs::copy_options::recursive);
    stdfs::remove_all(proj / ".factoria");  // what running the example here left
    REQUIRE(stdfs::exists(proj / "tools/editors/course.js"));
    ExportOptions o = web_options(tmp, proj.generic_string());
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    // The web player's file list: the page's files, then what is in the pack it downloads.
    for (const std::string& file : r->files) CHECK_MESSAGE(file.find("tools/") == std::string::npos, file);
    const auto pack = PackReader::open(stdfs::path(r->outputDir) / "game.pak");
    REQUIRE_MESSAGE(pack.ok(), (pack.ok() ? "" : pack.error().to_string()));
    CHECK(pack.value()->contains("data/main.course.json"));
    for (const std::string& file : pack.value()->list("", true)) CHECK_MESSAGE(!file.starts_with("tools/"), file);

}

TEST_CASE("export web: the zip has index.html at its root and the same files as the folder") {
    testing::TempDir tmp;
    ExportOptions o = web_options(tmp, make_project(tmp));
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const stdfs::path zipPath = stdfs::path(r->outputDir).parent_path() / "web-test-web.zip";
    CHECK(r->artifact == zipPath.generic_string());
    REQUIRE(stdfs::is_regular_file(zipPath));

    std::vector<std::string> order;
    const auto files = read_zip(testing::read_all(zipPath), &order);
    REQUIRE_FALSE(order.empty());
    CHECK(order.front() == "index.html");
    for (const std::string& name : order)
        CHECK(name.find('/') == std::string::npos);  // flat: itch.io wants index.html at the root
    for (const char* name :
         {"index.html", "factoria_player.js", "factoria_player.wasm", "game.pak", "FACTORIA_NOTICES.txt"}) {
        REQUIRE_MESSAGE(files.count(name) == 1, name);
        CHECK(files.at(name) == testing::read_all(stdfs::path(r->outputDir) / name));
    }
    CHECK(files.count(kExportMarkerFile) == 0);  // for the next export, not for players
}

TEST_CASE("export web: the game's name is HTML-escaped and a placeholder in it is not expanded") {
    testing::TempDir tmp;
    ExportOptions o = web_options(tmp, make_project(tmp, "Tom & <Jerry> {{pakBytes}}"));
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const std::string html = testing::read_all(stdfs::path(r->outputDir) / "index.html");
    CHECK(html.find("Tom &amp; &lt;Jerry&gt; {{pakBytes}}") != std::string::npos);
    CHECK(html.find("<Jerry>") == std::string::npos);
}

TEST_CASE(
    "export web: --player can be the folder or factoria_player.js; an incomplete or wrong one is a teaching error") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    ExportOptions o = web_options(tmp, proj);
    o.playerBinary += "/factoria_player.js";
    CHECK(export_project(o).ok());

    o.playerBinary = tmp.sub("web-player") + "/factoria_player.wasm";
    CHECK(export_project(o).ok());

    stdfs::remove(tmp.sub("web-player") + "/factoria_player.wasm");
    auto missing = export_project(o);
    REQUIRE_FALSE(missing.ok());
    CHECK(missing.error().message.find("factoria_player.wasm") != std::string::npos);
    CHECK(missing.error().hint.find("--player") != std::string::npos);

    testing::write_all(tmp.sub("other/tool.exe"), "x");
    o.playerBinary = tmp.sub("other/tool.exe");
    auto wrong = export_project(o);
    REQUIRE_FALSE(wrong.ok());
    CHECK(wrong.error().message.find("not a web player") != std::string::npos);

    o.playerBinary = tmp.sub("nowhere");
    auto none = export_project(o);
    REQUIRE_FALSE(none.ok());
    CHECK(none.error().message.find("not found") != std::string::npos);
}

TEST_CASE("export web: no player anywhere names the places searched and the command that fixes it") {
    testing::TempDir tmp;
    ScopedHome home(tmp.sub("empty-home"));
    ExportOptions o = web_options(tmp, make_project(tmp));
    o.playerBinary.clear();
    o.buildSourceRoot = tmp.sub("no-checkout");
    auto r = export_project(o);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("no web player found") != std::string::npos);
    CHECK(r.error().hint.find("factoria setup players --platforms web") != std::string::npos);
    CHECK_FALSE(stdfs::exists(stdfs::path(tmp.sub("out")) / "web-test-web"));  // nothing was written
}

TEST_CASE("export web: a dry run reports the plan and writes nothing") {
    testing::TempDir tmp;
    ExportOptions o = web_options(tmp, make_project(tmp));
    auto plan = plan_export(o);
    REQUIRE_MESSAGE(plan.ok(), (plan.ok() ? "" : plan.error().to_string()));
    CHECK(plan->platform == "web");
    CHECK(plan->mode == "explicit");
    CHECK(plan->format == "zip");
    CHECK(plan->player == (stdfs::path(o.playerBinary) / "factoria_player.js").generic_string());
    // The export resolves its folder (RUNNER~1 on Windows runners, /var -> /private/var on macOS): compare resolved paths.
    CHECK(stdfs::weakly_canonical(plan->artifact) ==
          stdfs::weakly_canonical(stdfs::path(tmp.sub("out")) / "web-test-web.zip"));
    CHECK(plan->to_json()["mode"] == "explicit");
    CHECK_FALSE(stdfs::exists(tmp.sub("out")));
}

TEST_CASE("export web: platform aliases, no icon warning, and a platforms list without web is fine") {
    CHECK(normalize_export_platform("web") == "web");
    CHECK(normalize_export_platform("HTML5") == "web");
    testing::TempDir tmp;
    ExportOptions o = web_options(tmp, make_project(tmp));
    o.platform = "html5";
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    for (const std::string& w : r->warnings) {
        CHECK(w.find("No icon") == std::string::npos);
        CHECK(w.find("\"platforms\"") == std::string::npos);
    }
}

TEST_CASE("export web: scripts are compiled to bytecode in the pack, like a desktop release") {
    testing::TempDir tmp;
    ExportOptions o = web_options(tmp, make_project(tmp));
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    auto pack = PackReader::open(stdfs::path(r->outputDir) / "game.pak");
    REQUIRE(pack.ok());
    std::string script;
    for (const std::string& f : r->packed)
        if (f.size() > 3 && f.compare(f.size() - 3, 3, ".js") == 0) script = f;
    REQUIRE_FALSE(script.empty());
    auto bytes = (*pack)->read(script);
    REQUIRE(bytes.ok());
    CHECK(has(r->packed, "factoria.json"));
    CHECK(is_script_bytecode(std::string_view(reinterpret_cast<const char*>(bytes->data()), bytes->size())));
}

TEST_CASE("export web: a player of another build stops the export unless allowPlayerMismatch") {
    if (std::string(build_fingerprint()) == "unknown") return;  // built outside a git checkout: nothing to compare
    testing::TempDir tmp;
    ExportOptions o = web_options(tmp, make_project(tmp));

    SUBCASE("the same build exports quietly") {
        auto r = export_project(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        for (const std::string& w : r->warnings) CHECK(w.find("build fingerprint") == std::string::npos);
    }
    SUBCASE("another fingerprint stops with an error that says what to do") {
        o.playerBinary = fake_player(tmp, "0123456789ab", "old-player");
        auto r = export_project(o);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("web player") != std::string::npos);
        CHECK(r.error().message.find("was built from 0123456789ab") != std::string::npos);
        CHECK(r.error().hint.find("factoria setup players --platforms web") != std::string::npos);
        CHECK(r.error().hint.find("build/web-release") != std::string::npos);
        CHECK(r.error().hint.find("allowPlayerMismatch") != std::string::npos);
        CHECK_FALSE(stdfs::exists(stdfs::path(tmp.sub("out")) / "web-test-web"));  // nothing was written
    }
    SUBCASE("a player with no fingerprint is told apart") {
        o.playerBinary = fake_player(tmp, "", "old-player");
        auto r = export_project(o);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("has no build fingerprint") != std::string::npos);
    }
    SUBCASE("allowPlayerMismatch exports anyway and says so") {
        o.playerBinary = fake_player(tmp, "0123456789ab", "old-player");
        o.allowPlayerMismatch = true;
        auto r = export_project(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        bool said = false;
        for (const std::string& w : r->warnings)
            said = said || (w.find("0123456789ab") != std::string::npos && w.find("anyway") != std::string::npos);
        CHECK(said);
    }
}

TEST_CASE("export web: without --player the player whose fingerprint matches is chosen") {
    if (std::string(build_fingerprint()) == "unknown") return;
    testing::TempDir tmp;
    ScopedHome home(tmp.sub("fa-home"));
    ExportOptions o = web_options(tmp, make_project(tmp));
    o.playerBinary.clear();
    // The installed player (of an older release) and the checkout's own build.
    const stdfs::path installed = stdfs::path(tmp.sub("fa-home")) / "players" / FA_ENGINE_VERSION / "web";
    testing::write_all(installed / "factoria_player.js", "// installed glue\n");
    testing::write_all(installed / "factoria_player.wasm", fake_wasm("0123456789ab"));
    const stdfs::path checkout = tmp.sub("checkout");
    o.buildSourceRoot = checkout.string();

    SUBCASE("the checkout's build/web-release wins over an installed player of another build") {
        const stdfs::path build = checkout / "build" / "web-release" / "player";
        testing::write_all(build / "factoria_player.js", "// built glue\n");
        testing::write_all(build / "factoria_player.wasm", fake_wasm(build_fingerprint()));
        auto r = export_project(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        CHECK(r->mode == "build");
    }
    SUBCASE("a stale build of the checkout loses to an installed player that matches") {
        const stdfs::path build = checkout / "build" / "web-release" / "player";
        testing::write_all(build / "factoria_player.js", "// built glue\n");
        testing::write_all(build / "factoria_player.wasm", fake_wasm("ffffffffffff"));
        testing::write_all(installed / "factoria_player.wasm", fake_wasm(build_fingerprint()));
        auto r = export_project(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        CHECK(r->mode == "installed");
    }
    SUBCASE("none matches: the export stops on the first one found") {
        auto r = export_project(o);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("was built from 0123456789ab") != std::string::npos);
    }
}

namespace {

// Gives the project a 128x128 icon (assets/icon.png) and sets "icon" in factoria.json.
void give_icon(const std::string& proj) {
    Image img;
    img.width = img.height = 128;
    img.rgba.assign(128 * 128 * 4, 255);
    const std::vector<std::uint8_t> png = encode_png(img);
    testing::write_all(stdfs::path(proj) / "assets" / "icon.png", std::string(png.begin(), png.end()));
    const stdfs::path manifest = stdfs::path(proj) / "factoria.json";
    auto j = Json::parse(testing::read_all(manifest));
    j["icon"] = "assets/icon.png";
    testing::write_all(manifest, j.dump(2));
}

bool any_warning_has(const ExportReport& r, const std::string& text) {
    return std::any_of(r.warnings.begin(), r.warnings.end(),
                       [&](const std::string& w) { return w.find(text) != std::string::npos; });
}

}  // namespace

// The player a finished export copied next to its page: its profile marker says which one the search chose.
static std::string exported_profile(const ExportReport& r) {
    return find_build_profile(testing::read_all(stdfs::path(r.outputDir) / "factoria_player.wasm"));
}

TEST_CASE("export web: a web export never takes the small player of playable ads, and a player with no marker is a "
          "full one") {
    if (std::string(build_fingerprint()) == "unknown") return;
    testing::TempDir tmp;
    ScopedHome home(tmp.sub("fa-home"));
    ExportOptions o = web_options(tmp, make_project(tmp));
    o.playerBinary.clear();
    const stdfs::path checkout = tmp.sub("checkout");
    o.buildSourceRoot = checkout.string();
    const stdfs::path small = checkout / "build" / "web-playable" / "player";
    const stdfs::path full = checkout / "build" / "web-release" / "player";
    testing::write_all(small / "factoria_player.js", "// small glue\n");
    testing::write_all(small / "factoria_player.wasm", fake_wasm(build_fingerprint(), "playable"));

    SUBCASE("only a small player: the export stops and says what to do") {
        auto r = export_project(o);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("small player of playable ads") != std::string::npos);
        CHECK(r.error().hint.find("--platform playable") != std::string::npos);
        CHECK(r.error().hint.find("factoria setup players --platforms web") != std::string::npos);
        CHECK_FALSE(stdfs::exists(stdfs::path(tmp.sub("out")) / "web-test-web"));
    }
    SUBCASE("a full player next to it is the one chosen, with or without the marker") {
        for (const char* profile : {"", "full"}) {
            testing::write_all(full / "factoria_player.js", "// built glue\n");
            testing::write_all(full / "factoria_player.wasm", fake_wasm(build_fingerprint(), profile));
            auto r = export_project(o);
            REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
            CHECK(r->mode == "build");
            CHECK(exported_profile(*r) == std::string(profile));  // not "playable"
        }
    }
    SUBCASE("an installed small player is not taken either") {
        const stdfs::path installed = stdfs::path(tmp.sub("fa-home")) / "players" / FA_ENGINE_VERSION / "web-playable";
        testing::write_all(installed / "factoria_player.js", "// installed small glue\n");
        testing::write_all(installed / "factoria_player.wasm", fake_wasm(build_fingerprint(), "playable"));
        stdfs::remove_all(small);
        auto r = export_project(o);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("small player of playable ads") != std::string::npos);
    }
}

TEST_CASE("export web: --player with the small player of playable ads is refused for web unless allowPlayerMismatch") {
    testing::TempDir tmp;
    ExportOptions o = web_options(tmp, make_project(tmp));
    o.playerBinary = fake_player(tmp, build_fingerprint(), "small-player", "playable");
    auto r = export_project(o);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("small player of playable ads") != std::string::npos);
    CHECK(r.error().hint.find("allowPlayerMismatch") != std::string::npos);
    CHECK_FALSE(stdfs::exists(stdfs::path(tmp.sub("out")) / "web-test-web"));

    o.allowPlayerMismatch = true;
    auto ok = export_project(o);
    REQUIRE_MESSAGE(ok.ok(), (ok.ok() ? "" : ok.error().to_string()));
    CHECK(any_warning_has(*ok, "small player of playable ads"));
}

TEST_CASE("export playable: the small player is preferred, a full one is the fallback and says so") {
    if (std::string(build_fingerprint()) == "unknown") return;
    testing::TempDir tmp;
    ScopedHome home(tmp.sub("fa-home"));
    ExportOptions o = web_options(tmp, make_project(tmp));
    o.platform = "playable";
    o.playerBinary.clear();
    o.storeUrl = "https://play.google.com/store/apps/details?id=com.example.webtest";
    const stdfs::path checkout = tmp.sub("checkout");
    o.buildSourceRoot = checkout.string();
    const stdfs::path small = checkout / "build" / "web-playable" / "player";
    const stdfs::path full = checkout / "build" / "web-release" / "player";
    const stdfs::path installedSmall = stdfs::path(tmp.sub("fa-home")) / "players" / FA_ENGINE_VERSION / "web-playable";
    const auto page_profile = [&](const ExportReport& r) { return r.playable.value("player", std::string()); };
    testing::write_all(full / "factoria_player.js", "// built glue\n");
    testing::write_all(full / "factoria_player.wasm", fake_wasm(build_fingerprint(), "full"));

    SUBCASE("no small player: the full one is used with the warning that names the way to get the small one") {
        auto plan = plan_export(o);
        REQUIRE_MESSAGE(plan.ok(), (plan.ok() ? "" : plan.error().to_string()));
        CHECK(plan->player == (full / "factoria_player.js").generic_string());
        auto r = export_project(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        CHECK(page_profile(*r) == "full");
        REQUIRE(any_warning_has(*r, "full web player"));
        CHECK(any_warning_has(*r, "factoria setup players --platforms web"));
        CHECK(any_warning_has(*r, "factoria setup webplayer --platforms playable"));
    }
    SUBCASE("the checkout's web-playable build wins over a matching full one, quietly") {
        testing::write_all(small / "factoria_player.js", "// small glue\n");
        testing::write_all(small / "factoria_player.wasm", fake_wasm(build_fingerprint(), "playable"));
        auto plan = plan_export(o);
        REQUIRE_MESSAGE(plan.ok(), (plan.ok() ? "" : plan.error().to_string()));
        CHECK(plan->player == (small / "factoria_player.js").generic_string());
        auto r = export_project(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        CHECK(page_profile(*r) == "playable");
        CHECK_FALSE(any_warning_has(*r, "full web player"));
    }
    SUBCASE("an installed web-playable player is found, and a stale build of the checkout loses to it") {
        testing::write_all(small / "factoria_player.js", "// stale small glue\n");
        testing::write_all(small / "factoria_player.wasm", fake_wasm("ffffffffffff", "playable"));
        testing::write_all(installedSmall / "factoria_player.js", "// installed small glue\n");
        testing::write_all(installedSmall / "factoria_player.wasm", fake_wasm(build_fingerprint(), "playable"));
        auto r = export_project(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        CHECK(r->mode == "installed");
        CHECK(page_profile(*r) == "playable");
    }
    SUBCASE("a small player of another build loses to a full one of this build, with the larger-page warning") {
        testing::write_all(small / "factoria_player.js", "// stale small glue\n");
        testing::write_all(small / "factoria_player.wasm", fake_wasm("ffffffffffff", "playable"));
        auto plan = plan_export(o);
        REQUIRE_MESSAGE(plan.ok(), (plan.ok() ? "" : plan.error().to_string()));
        CHECK(plan->player == (full / "factoria_player.js").generic_string());
        auto r = export_project(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        CHECK(page_profile(*r) == "full");
        CHECK(any_warning_has(*r, "full web player"));
    }
    SUBCASE("a small player of another build and no matching full one: the export stops on the mismatch") {
        testing::write_all(small / "factoria_player.js", "// stale small glue\n");
        testing::write_all(small / "factoria_player.wasm", fake_wasm("ffffffffffff", "playable"));
        testing::write_all(full / "factoria_player.wasm", fake_wasm("eeeeeeeeeeee", "full"));
        auto r = export_project(o);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("was built from ffffffffffff") != std::string::npos);
    }
    SUBCASE("--player with a small player: no warning; with a full one: the warning") {
        o.playerBinary = fake_player(tmp, build_fingerprint(), "given-small", "playable");
        auto small_given = export_project(o);
        REQUIRE_MESSAGE(small_given.ok(), (small_given.ok() ? "" : small_given.error().to_string()));
        CHECK(page_profile(*small_given) == "playable");
        CHECK_FALSE(any_warning_has(*small_given, "full web player"));
        o.playerBinary = fake_player(tmp, build_fingerprint(), "given-full");  // no marker: a full player
        auto full_given = export_project(o);
        REQUIRE_MESSAGE(full_given.ok(), (full_given.ok() ? "" : full_given.error().to_string()));
        CHECK(page_profile(*full_given) == "full");
        CHECK(any_warning_has(*full_given, "full web player"));
    }
}

TEST_CASE("export web: the page links a favicon.png made from the game's icon, and it is in the zip") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    give_icon(proj);
    auto r = export_project(web_options(tmp, proj));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const stdfs::path root = r->outputDir;
    const std::string html = testing::read_all(root / "index.html");
    CHECK(html.find("<link rel=\"icon\" href=\"favicon.png\">") != std::string::npos);
    CHECK(html.find("href=\"data:,\"") == std::string::npos);
    CHECK(has(r->files, "favicon.png"));
    auto icon = load_image((root / "favicon.png").string());
    REQUIRE(icon.ok());
    CHECK(icon->width == 64);
    CHECK(icon->height == 64);
    const auto files = read_zip(testing::read_all(stdfs::path(r->outputDir).parent_path() / "web-test-web.zip"));
    REQUIRE(files.count("favicon.png") == 1);
    CHECK(files.at("favicon.png") == testing::read_all(root / "favicon.png"));
    for (const std::string& w : r->warnings)
        CHECK(w.find("512") == std::string::npos);  // an app icon's remark, not a favicon's
}

TEST_CASE("export web: a game without an icon keeps the empty icon and writes no favicon") {
    testing::TempDir tmp;
    auto r = export_project(web_options(tmp, make_project(tmp)));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(testing::read_all(stdfs::path(r->outputDir) / "index.html").find("<link rel=\"icon\" href=\"data:,\">") !=
          std::string::npos);
    CHECK_FALSE(has(r->files, "favicon.png"));
}

TEST_CASE("export web: the report has the raw and gzip size of each file, the total, and the download times") {
    testing::TempDir tmp;
    auto r = export_project(web_options(tmp, make_project(tmp)));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    REQUIRE_FALSE(r->webFiles.empty());
    std::uint64_t raw = 0, gz = 0;
    bool wasm = false;
    for (const ExportSize& f : r->webFiles) {
        raw += f.bytes;
        gz += f.gzipBytes;
        CHECK(f.gzipBytes > 0);
        if (f.name == "factoria_player.wasm") {
            wasm = true;
            CHECK(f.bytes == 1008);
            CHECK(f.gzipBytes < f.bytes);  // 1008 bytes of padding deflate to almost nothing
        }
    }
    CHECK(wasm);
    CHECK(r->webBytes == raw);
    CHECK(r->webGzipBytes == gz);
    CHECK(r->webGzipBytes < r->webBytes);
    for (std::size_t i = 1; i < r->webFiles.size(); ++i) CHECK(r->webFiles[i - 1].bytes >= r->webFiles[i].bytes);
    const std::vector<std::string> lines = r->size_lines();
    std::string all;
    for (const std::string& l : lines) all += l + "\n";
    CHECK(all.find("factoria_player.wasm") != std::string::npos);
    CHECK(all.find("total") != std::string::npos);
    CHECK(all.find("1 Mbit/s") != std::string::npos);
    CHECK(all.find("100 Mbit/s") != std::string::npos);
    const Json j = r->to_json();
    CHECK(j["webGzipBytes"].get<std::uint64_t>() == gz);
    CHECK(j["webDownloadSeconds"].size() == 4);
    CHECK(j["largestFolders"].size() >= 1);
}

TEST_CASE("export: the largest folders are listed, and a packed store/ or src/ folder is a warning that names "
          "export.exclude") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    testing::write_all(stdfs::path(proj) / "store" / "capsule.png", std::string(300000, 'x'));
    testing::write_all(stdfs::path(proj) / "assets" / "src" / "hero.psd", std::string(1000, 'y'));
    auto r = export_project(web_options(tmp, proj));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    REQUIRE_FALSE(r->largestFolders.empty());
    CHECK(r->largestFolders.size() <= 5);
    CHECK(r->largestFolders.front().name == "store");
    CHECK(r->largestFolders.front().bytes == 300000);
    CHECK(any_warning_has(*r, "The folder store/ (1 file(s), 293.0 KB)"));
    CHECK(any_warning_has(*r, "add \"store\" to \"export.exclude\""));
    CHECK(any_warning_has(*r, "The folder assets/src/ (1 file(s)"));
    CHECK(any_warning_has(*r, "add \"assets/src\" to \"export.exclude\""));

    // With the folders excluded the warnings are gone and they are not in the list.
    const stdfs::path manifest = stdfs::path(proj) / "factoria.json";
    auto j = Json::parse(testing::read_all(manifest));
    j["export"]["exclude"] = Json::array({"store", "assets/src"});
    testing::write_all(manifest, j.dump(2));
    auto again = export_project(web_options(tmp, proj));
    REQUIRE_MESSAGE(again.ok(), (again.ok() ? "" : again.error().to_string()));
    CHECK_FALSE(any_warning_has(*again, "The folder store/"));
    CHECK_FALSE(any_warning_has(*again, "The folder assets/src/"));
    for (const ExportSize& f : again->largestFolders) CHECK(f.name != "store");
}

// ---- singleFile: ONE html page with everything inlined ---------------------------------------------------------------

namespace {

// The text of <script ... id="<id>">...</script> in the page, or nullopt when there is no such block.
std::optional<std::string> inline_block(const std::string& html, const std::string& id) {
    const std::string open = "id=\"" + id + "\">";
    const std::size_t at = html.find(open);
    if (at == std::string::npos) return std::nullopt;
    const std::size_t start = at + open.size(), end = html.find("</script>", start);
    if (end == std::string::npos) return std::nullopt;
    return html.substr(start, end - start);
}

std::string decoded(const std::string& base64) {
    const auto bytes = base64_decode(base64);
    return std::string(bytes.begin(), bytes.end());
}

// The text of the opening tag of the block `id` (everything between "<script" and the id), "" when there is none.
std::string block_attributes(const std::string& html, const std::string& id) {
    const std::size_t at = html.find("id=\"" + id + "\">");
    if (at == std::string::npos) return "";
    const std::size_t open = html.rfind("<script", at);
    return open == std::string::npos ? "" : html.substr(open, at - open);
}

// The wasm bytes a page carries: the block's base64, inflated when its tag says data-encoding="deflate-raw".
std::string page_wasm(const std::string& html) {
    const auto block = inline_block(html, "fa-wasm");
    REQUIRE(block.has_value());
    const std::string bytes = decoded(*block);
    const std::string tag = block_attributes(html, "fa-wasm");
    if (tag.find("data-encoding=\"deflate-raw\"") == std::string::npos) return bytes;
    std::size_t n = 0;
    void* heap = buminiz::tinfl_decompress_mem_to_heap(bytes.data(), bytes.size(), &n, 0);
    REQUIRE(heap != nullptr);
    std::string out(static_cast<const char*>(heap), n);
    std::free(heap);
    const std::size_t sizeAt = tag.find("data-size=\"");
    REQUIRE(sizeAt != std::string::npos);
    CHECK(std::stoull(tag.substr(sizeAt + 11)) == out.size());
    return out;
}

ExportOptions single_options(const testing::TempDir& tmp, const std::string& proj) {
    ExportOptions o = web_options(tmp, proj);
    o.singleFile = true;
    return o;
}

// A wasm whose only section is a memory: `flags` bit 1 (value 2) = shared.
std::string wasm_with_memory(unsigned char flags) {
    std::string bytes = std::string("\0asm\1\0\0\0", 8);
    bytes += std::string("\x05\x04\x01", 3) + static_cast<char>(flags) + std::string("\x01\x01", 2);
    return bytes;
}

}  // namespace

TEST_CASE("export web singleFile: one page holds the player, the wasm and the game, and nothing else is needed") {
    testing::TempDir tmp;
    ExportOptions o = single_options(tmp, make_project(tmp));
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const stdfs::path root = r->outputDir;
    const stdfs::path page = root / "web-test.html";
    CHECK(r->format == "html");
    CHECK(r->artifact == page.generic_string());
    REQUIRE(stdfs::is_regular_file(page));
    CHECK_FALSE(stdfs::exists(stdfs::path(r->outputDir).parent_path() / "web-test-web.zip"));  // no zip
    // Only the page and the notices: no loose player files, no game.pak, no index.html.
    for (const char* gone : {"index.html", "game.pak", "factoria_player.js", "factoria_player.wasm", "favicon.png"})
        CHECK_MESSAGE(!stdfs::exists(root / gone), gone);
    CHECK(has(r->files, "web-test.html"));
    CHECK_FALSE(has(r->files, "game.pak"));
    CHECK_FALSE(has(r->files, "factoria_player.wasm"));

    const std::string html = testing::read_all(page);
    CHECK(html.find("<title>Web Test</title>") != std::string::npos);
    CHECK(html.find("{{") == std::string::npos);
    // The blocks: base64 round trip back to the exact bytes of the player and of the pack.
    const auto wasm = inline_block(html, "fa-wasm"), js = inline_block(html, "fa-js"),
               pak = inline_block(html, "fa-pak"), notices = inline_block(html, "fa-notices");
    REQUIRE(wasm.has_value());
    REQUIRE(js.has_value());
    REQUIRE(pak.has_value());
    REQUIRE(notices.has_value());
    CHECK(page_wasm(html) == fake_wasm(build_fingerprint()));
    // The wasm is deflated inside the page (the stand-in is padding, so it shrinks): the block is smaller than plain base64.
    CHECK(block_attributes(html, "fa-wasm").find("data-encoding=\"deflate-raw\"") != std::string::npos);
    CHECK(wasm->size() < export_detail::base64_length(fake_wasm(build_fingerprint()).size()) / 2);
    CHECK(export_detail::web_wasm_page_bytes(stdfs::path(o.playerBinary) / "factoria_player.wasm") ==
          wasm->size());  // the size check counts what the page holds
    CHECK(decoded(*js) == "// fake emscripten glue\n");
    CHECK(wasm->find_first_not_of("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=") ==
          std::string::npos);  // nothing that could end a script block
    CHECK(notices->find("</script") == std::string::npos);
    const std::string packBytes = decoded(*pak);
    REQUIRE(packBytes.size() > 16);
    testing::write_all(tmp.path / "decoded.pak", packBytes);
    auto pack = PackReader::open((tmp.path / "decoded.pak").string());
    REQUIRE_MESSAGE(pack.ok(), (pack.ok() ? "" : pack.error().message));
    CHECK((*pack)->contains("factoria.json"));
    // The page's own code does not fetch the files next to it when they are inlined.
    CHECK(html.find("INLINE") != std::string::npos);
    // The size the page reports is the real one: base64 of the pack length.
    CHECK(html.size() > packBytes.size() * 4 / 3);
}

// The inputs of tools/common/tests/fixtures/inflate_cases.json, made the same way every time: nothing, noise (deflate stores it),
// text with long repeats and a mix of both (dynamic Huffman blocks), and a short run (a fixed block).
static std::vector<std::pair<std::string, std::string>> inflate_inputs() {
    std::uint32_t state = 777;
    auto noise = [&](std::size_t n) {
        std::string s(n, '\0');
        for (char& c : s) {
            state = state * 1664525u + 1013904223u;
            c = static_cast<char>(state >> 24);
        }
        return s;
    };
    std::string text;
    for (int i = 0; i < 400; ++i)
        text += "line " + std::to_string(i * 7 % 13) + ": the quick brown fox jumps over the lazy dog\n";
    // One statement per noise() call: the operands of one + chain are evaluated in an unspecified order (GCC and MSVC do not
    // go left to right), and each call advances `state`.
    const std::string head = noise(500);
    const std::string middle = noise(300);
    std::string mix = head + text.substr(0, 6000) + middle + std::string(2000, 'z') + text.substr(3000, 5000);
    return {{"empty", ""}, {"noise", noise(3000)}, {"text", text}, {"mix", mix}, {"short run", std::string(40, 'a')}};
}

TEST_CASE("export web singleFile: the deflate the page carries is the one the page's own inflate reads (fixture of "
          "inflate.test.mjs)") {
    Json cases = Json::array();
    for (const auto& [name, input] : inflate_inputs()) {
        const std::string packed = export_detail::web_deflate_raw(input);
        REQUIRE_FALSE(packed.empty());
        if (!input.empty()) {  // it inflates back with an independent inflater (miniz has no heap block for nothing)
            std::size_t n = 0;
            void* heap = buminiz::tinfl_decompress_mem_to_heap(packed.data(), packed.size(), &n, 0);
            REQUIRE(heap != nullptr);
            CHECK(std::string(static_cast<const char*>(heap), n) == input);
            std::free(heap);
        }
        Json c = Json::object();
        c["name"] = name;
        c["input"] = base64_encode(input.data(), input.size());
        c["deflate"] = base64_encode(packed.data(), packed.size());
        cases.push_back(std::move(c));
    }
    const stdfs::path file =
        stdfs::path(FA_REPO_ROOT) / "tools" / "common" / "tests" / "fixtures" / "inflate_cases.json";
    Json doc = Json::object();
    doc["note"] =
        "Made by the 'export web singleFile: the deflate the page carries' case of export_web_test.cpp: the engine's "
        "raw deflate (web_deflate_raw) of fixed inputs. platforms/web/inflate.test.mjs inflates each with the page's "
        "code.";
    doc["cases"] = std::move(cases);
    if (std::getenv("FA_WRITE_INFLATE_FIXTURE")) testing::write_all(file, doc.dump(1) + "\n");
    auto saved = parse_json(testing::read_all(file), "inflate_cases.json");
    REQUIRE_MESSAGE(saved.ok(),
                    "run this test once with FA_WRITE_INFLATE_FIXTURE=1 to write " << file.generic_string());
    // The committed bytes are what inflate.test.mjs reads. They are not compared byte for byte with this run's deflate: the
    // compressor's output is not promised to be the same on every compiler and CPU (MSVC, GCC, Clang, x86 and arm64 share the
    // vendored source, not a guarantee); what must hold is that the fixture's inputs are ours and that its bytes inflate to them.
    REQUIRE((*saved)["cases"].is_array());
    REQUIRE((*saved)["cases"].size() == doc["cases"].size());
    for (std::size_t i = 0; i < doc["cases"].size(); ++i) {
        const Json& mine = doc["cases"][i];
        const Json& kept = (*saved)["cases"][i];
        INFO(mine.value("name", ""));
        CHECK(kept.value("name", "") == mine.value("name", ""));
        CHECK_MESSAGE(kept.value("input", "") == mine.value("input", ""),
                      "an input changed: rerun with FA_WRITE_INFLATE_FIXTURE=1 and commit the fixture");
        const auto decode = [](const std::string& text) {
            const auto bytes = base64_decode(text);
            return std::string(bytes.begin(), bytes.end());
        };
        const std::string input = decode(kept.value("input", ""));
        const std::string packed = decode(kept.value("deflate", ""));
        if (input.empty()) continue;  // miniz has no heap block for nothing
        std::size_t n = 0;
        void* heap = buminiz::tinfl_decompress_mem_to_heap(packed.data(), packed.size(), &n, 0);
        REQUIRE(heap != nullptr);
        CHECK(std::string(static_cast<const char*>(heap), n) == input);
        std::free(heap);
    }
}

TEST_CASE("export web singleFile: the size limit is checked from the file sizes before the page is built") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    SUBCASE("the player alone is over the limit: refused at the plan, nothing is written") {
        ExportOptions o = single_options(tmp, proj);
        o.singleFileMaxBytes = 100;
        auto plan = plan_export(o);
        REQUIRE_FALSE(plan.ok());
        CHECK(plan.error().message.find("singleFile") != std::string::npos);
        CHECK(plan.error().message.find("limit") != std::string::npos);
        CHECK(plan.error().hint.find("singleFileMaxMb") != std::string::npos);
        auto r = export_project(o);
        REQUIRE_FALSE(r.ok());
        CHECK_FALSE(stdfs::exists(tmp.sub("out")));
    }
    SUBCASE("the game makes it too big: refused after the pack is written, before the page") {
        std::string noise(3 * 1024 * 1024, 'x');
        std::uint32_t state = 12345;
        for (char& c : noise) {  // incompressible: the pack stays about as big as the file
            state = state * 1664525u + 1013904223u;
            c = static_cast<char>(state >> 24);
        }
        testing::write_all(stdfs::path(proj) / "assets" / "big.bin", noise);
        ExportOptions o = single_options(tmp, proj);
        o.singleFileMaxBytes = 1024ull * 1024;
        auto r = export_project(o);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("limit is 1.0 MB") != std::string::npos);
        CHECK(r.error().message.find("the game") != std::string::npos);
        CHECK_FALSE(stdfs::exists(stdfs::path(tmp.sub("out")) / "web-test-web" / "web-test.html"));
        // The same game fits with a bigger limit.
        o.singleFileMaxBytes = 64ull * 1024 * 1024;
        CHECK(export_project(o).ok());
    }
    SUBCASE("a limit in the 64-bit range does not overflow") {
        ExportOptions o = single_options(tmp, proj);
        o.singleFileMaxBytes = UINT64_MAX;
        CHECK(export_project(o).ok());
    }
}

TEST_CASE("export web singleFile: a player that needs threads cannot run from a file and the error says so") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    ExportOptions o = single_options(tmp, proj);
    o.allowPlayerMismatch = true;  // the stand-in wasm has no build fingerprint
    testing::write_all(stdfs::path(o.playerBinary) / "factoria_player.wasm",
                       wasm_with_memory(3));  // shared memory with a maximum
    auto r = export_project(o);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("threads") != std::string::npos);
    CHECK(r.error().message.find("cross-origin isolation") != std::string::npos);
    CHECK(r.error().hint.find("without singleFile") != std::string::npos);
    CHECK_FALSE(plan_export(o).ok());
    // The same player is fine for the normal folder, and a plain (not shared) memory is fine for the single file.
    ExportOptions folder = web_options(tmp, proj);
    folder.allowPlayerMismatch = true;
    CHECK(export_project(folder).ok());
    testing::write_all(stdfs::path(o.playerBinary) / "factoria_player.wasm", wasm_with_memory(1));
    auto ok = export_project(o);
    CHECK_MESSAGE(ok.ok(), (ok.ok() ? "" : ok.error().to_string()));
}

TEST_CASE("export web singleFile: the command refuses contradictions before it builds anything") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    CommandRegistry reg;
    register_export_commands(reg, proj);
    const CommandInfo* info = reg.info("project.export");
    REQUIRE(info != nullptr);
    for (const char* arg : {"singleFile", "singleFileMaxMb"}) {
        REQUIRE(info->inputSchema["properties"].contains(arg));
        CHECK_FALSE(info->inputSchema["properties"][arg]["description"].get<std::string>().empty());
    }
    const std::string player = fake_player(tmp);
    auto err_of = [&](const Json& args) {
        auto r = reg.call("project.export", args);
        REQUIRE_FALSE(r.ok);
        return r.error.dump();
    };
    CHECK(err_of(Json::object({{"platform", "linux"}, {"singleFile", true}})).find("/singleFile") != std::string::npos);
    CHECK(err_of(Json::object({{"singleFile", true}})).find("/platform") != std::string::npos);
    CHECK(err_of(Json::object({{"platform", "web"}, {"singleFileMaxMb", 10}})).find("/singleFileMaxMb") !=
          std::string::npos);
    CHECK_FALSE(
        reg.call("project.export", Json::object({{"platform", "web"}, {"singleFile", true}, {"singleFileMaxMb", 0}}))
            .ok);
    CHECK_FALSE(reg.call("project.export",
                         Json::object({{"platform", "web"}, {"singleFile", true}, {"singleFileMaxMb", 100000}}))
                    .ok);
    CHECK_FALSE(reg.call("project.export",
                         Json::object({{"platform", "web"}, {"singleFile", true}, {"singleFileMaxMb", 256.5}}))
                    .ok);  // over the 256 a browser holds
    CHECK_FALSE(
        reg.call("project.export", Json::object({{"platform", "web"}, {"singleFile", true}, {"singleFileMaxMb", 0.9}}))
            .ok);
    {  // a fraction of a megabyte is a number like any other
        auto frac = reg.call("project.export", Json::object({{"platform", "web"},
                                                             {"singleFile", true},
                                                             {"singleFileMaxMb", 1.5},
                                                             {"player", fake_player(tmp)},
                                                             {"dryRun", true}}));
        CHECK_MESSAGE(frac.ok, frac.error.dump());
    }
    CHECK_FALSE(stdfs::exists(stdfs::path(proj) / "build" / "export"));

    auto dry =
        reg.call("project.export",
                 Json::object({{"platform", "web"}, {"singleFile", true}, {"player", player}, {"dryRun", true}}));
    REQUIRE_MESSAGE(dry.ok, dry.error.dump());
    CHECK(dry.result["format"].get<std::string>() == "html");
    CHECK(dry.result["artifact"].get<std::string>().find("web-test.html") != std::string::npos);
}

namespace {

// fake_wasm with an unpatched player slot in the middle of its padding (fa/core/player_slot.h), as a build with the slot has.
std::string fake_wasm_with_slot() {
    std::string bytes = fake_wasm(build_fingerprint());
    std::string slot(kPlayerSlotSize, '\xA5');
    const auto marker = player_slot_marker();
    for (std::size_t i = 0; i < marker.size(); ++i) slot[i] = static_cast<char>(marker[i]);
    slot[kPlayerSlotVersionAt] = 1;
    slot[kPlayerSlotFlagsAt] = 0;
    bytes.replace(300, slot.size(), slot);
    return bytes;
}

const char* kWebKeyHex = "3333333333333333333333333333333333333333333333333333333333333333";
const char* kWebSeedHex = "4444444444444444444444444444444444444444444444444444444444444444";

ExportEnvLookup web_key_env() {
    return [](const std::string& name) -> std::string {
        if (name == "FACTORIA_PACK_KEY") return kWebKeyHex;
        if (name == "FACTORIA_PACK_SIGNING_SEED") return kWebSeedHex;
        return std::string();
    };
}

ExportOptions protected_web_options(const testing::TempDir& tmp, const std::string& proj, bool slot) {
    ExportOptions o = web_options(tmp, proj);
    o.release = true;
    o.keyEnv = web_key_env();
    if (slot) testing::write_all(stdfs::path(o.playerBinary) / "factoria_player.wasm", fake_wasm_with_slot());
    return o;
}

void set_protect(const std::string& proj, bool encrypt, bool sign) {
    const stdfs::path file = stdfs::path(proj) / "factoria.json";
    auto j = parse_json(testing::read_all(file), "factoria.json");
    REQUIRE(j.ok());
    (*j)["export"]["protect"] = Json::object({{"encrypt", encrypt}, {"sign", sign}});
    testing::write_all(file, j->dump(2));
}

}  // namespace

TEST_CASE("export web --release with export.protect: the storage secret is in the wasm's slot, not in the pack") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    set_protect(proj, true, true);
    const std::string secret = "web-secret-0123456789abcdef0123456789abcdef0123456789abcdef";
    {
        const stdfs::path file = stdfs::path(proj) / "factoria.json";
        auto j = parse_json(testing::read_all(file), "factoria.json");
        REQUIRE(j.ok());
        (*j)["storage"]["encryptionSecret"] = secret;
        testing::write_all(file, j->dump(2));
    }
    auto r = export_project(protected_web_options(tmp, proj, true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(r->protect.storageSecretInPlayer);
    const stdfs::path root = r->outputDir;
    auto slot = read_player_slot((root / "factoria_player.wasm").string());
    REQUIRE_MESSAGE(slot.ok(), (slot.ok() ? "" : slot.error().message));
    CHECK(slot->hasStorageSecret);
    CHECK(slot->storageSecretLength == secret.size());
    CHECK(slot->storageSecretSha256 == crypto::hex_encode(crypto::sha256(crypto::as_bytes(secret))));
    // The slot holds it behind the mask: no file of the export carries it in the clear.
    for (const auto& entry : stdfs::recursive_directory_iterator(root)) {
        if (!entry.is_regular_file()) continue;
        CHECK_MESSAGE(testing::read_all(entry.path()).find(secret) == std::string::npos,
                      entry.path().filename().string());
    }
}

TEST_CASE("export web --release with export.protect: the wasm that ships carries the keys and the pack needs them") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    set_protect(proj, true, true);
    auto r = export_project(protected_web_options(tmp, proj, true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(r->protect.encrypted);
    CHECK(r->protect.signedPack);
    CHECK(r->protect.keyId.size() == 16);
    CHECK(r->protect.measured);
    const stdfs::path root = r->outputDir;

    // The wasm in the folder is the player's with the slot written; the player's own copy is not touched.
    const std::string shipped = testing::read_all(root / "factoria_player.wasm");
    CHECK(shipped != fake_wasm_with_slot());
    CHECK(shipped.size() == fake_wasm_with_slot().size());
    auto slot = read_player_slot((root / "factoria_player.wasm").string());
    REQUIRE_MESSAGE(slot.ok(), (slot.ok() ? "" : slot.error().message));
    CHECK(slot->hasPackKey);
    CHECK(slot->hasPublicKey);
    CHECK(slot->keyIdHex == r->protect.keyId);
    CHECK(testing::read_all(tmp.path / "web-player" / "factoria_player.wasm") == fake_wasm_with_slot());

    // The pack needs the key; the player's slot is what a web player opens it with.
    auto pack = PackReader::open((root / "game.pak").string());
    REQUIRE_FALSE(pack.ok());
    CHECK(pack_error_kind(pack.error()) == PackErrorKind::KeyMissing);
    CHECK(has(r->files, "factoria_player.wasm"));
    bool noteGiven = false;
    for (const std::string& s : r->nextSteps)
        noteGiven = noteGiven || s.find("run no tool over the .wasm") != std::string::npos;
    CHECK(noteGiven);
}

TEST_CASE("export web --release: a wasm without the slot stops the export and ships nothing, with the way out") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    set_protect(proj, true, true);
    auto r = export_project(protected_web_options(tmp, proj, false));
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("cannot take the game's keys") != std::string::npos);
    CHECK(r.error().hint.find("export.protect") != std::string::npos);
    CHECK_FALSE(stdfs::exists(tmp.path / "out" / "web-test-web" / "factoria_player.wasm"));

    // With protection off the same player is fine, and a development export never protects.
    set_protect(proj, false, false);
    auto plain = export_project(protected_web_options(tmp, proj, false));
    REQUIRE_MESSAGE(plain.ok(), (plain.ok() ? "" : plain.error().to_string()));
    CHECK_FALSE(plain->protect.active());
    ExportOptions dev = protected_web_options(tmp, proj, false);
    dev.release = false;
    set_protect(proj, true, true);
    auto devRun = export_project(dev);
    REQUIRE_MESSAGE(devRun.ok(), (devRun.ok() ? "" : devRun.error().to_string()));
    CHECK_FALSE(devRun->protect.active());
    CHECK(testing::read_all(stdfs::path(devRun->outputDir) / "factoria_player.wasm") == fake_wasm(build_fingerprint()));
}

TEST_CASE(
    "export web singleFile --release with export.protect: the inlined wasm has the keys and no temporary file stays") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    set_protect(proj, false, true);
    ExportOptions o = protected_web_options(tmp, proj, true);
    o.singleFile = true;
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const stdfs::path root = r->outputDir;
    CHECK_FALSE(stdfs::exists(root / "factoria_player.keys.tmp"));
    CHECK_FALSE(stdfs::exists(root / "factoria_player.wasm"));
    const std::string html = testing::read_all(root / "web-test.html");
    const auto wasm = inline_block(html, "fa-wasm");
    REQUIRE(wasm.has_value());
    const std::string wasmBytes = page_wasm(html);
    const std::vector<unsigned char> bytes(wasmBytes.begin(), wasmBytes.end());
    auto slot = read_player_slot_bytes(bytes, "the inlined wasm");
    REQUIRE_MESSAGE(slot.ok(), (slot.ok() ? "" : slot.error().message));
    CHECK_FALSE(slot->hasPackKey);  // sign only
    CHECK(slot->hasPublicKey);
    CHECK(slot->keyIdHex == r->protect.keyId);
}

namespace {

// Adds export.web (a JSON object as text) to the project's factoria.json.
void set_web_settings(const std::string& proj, const std::string& webJson) {
    const stdfs::path file = stdfs::path(proj) / "factoria.json";
    auto j = parse_json(testing::read_all(file), "factoria.json");
    REQUIRE(j.ok());
    auto web = parse_json(webJson, "export.web");
    REQUIRE(web.ok());
    (*j)["export"]["web"] = *web;
    testing::write_all(file, j->dump(2));
}

bool mentions(const std::vector<std::string>& v, const std::string& text) {
    return std::any_of(v.begin(), v.end(), [&](const std::string& s) { return s.find(text) != std::string::npos; });
}

}  // namespace

TEST_CASE("export web: without export.web hosts there are no header files") {
    testing::TempDir tmp;
    auto r = export_project(web_options(tmp, make_project(tmp)));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const stdfs::path root = r->outputDir;
    CHECK_FALSE(stdfs::exists(root / "_headers"));
    CHECK_FALSE(stdfs::exists(root / "vercel.json"));
    CHECK_FALSE(has(r->files, "_headers"));
}

TEST_CASE("export web: frameAncestors become the frame-ancestors header in _headers and vercel.json, folder and zip") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    set_web_settings(
        proj,
        R"({"allowedHosts": ["games.example.com"], "frameAncestors": ["https://itch.io", "https://*.itch.zone"]})");
    auto r = export_project(web_options(tmp, proj));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const stdfs::path root = r->outputDir;
    CHECK(has(r->files, "_headers"));
    CHECK(has(r->files, "vercel.json"));
    CHECK_FALSE(mentions(r->warnings, "export.web"));

    const std::string headers = testing::read_all(root / "_headers");
    CHECK(
        headers.find("\n/*\n  Content-Security-Policy: frame-ancestors 'self' https://itch.io https://*.itch.zone\n") !=
        std::string::npos);
    CHECK(headers.find("X-Frame-Options") == std::string::npos);  // it cannot name an origin: it would block itch.io
    auto vercel = parse_json(testing::read_all(root / "vercel.json"), "vercel.json");
    REQUIRE_MESSAGE(vercel.ok(), (vercel.ok() ? "" : vercel.error().message));
    REQUIRE(vercel->at("headers").size() == 1);
    CHECK(vercel->at("headers")[0].at("source") == "/(.*)");
    REQUIRE(vercel->at("headers")[0].at("headers").size() == 1);
    CHECK(vercel->at("headers")[0].at("headers")[0].at("key") == "Content-Security-Policy");
    CHECK(vercel->at("headers")[0].at("headers")[0].at("value") ==
          "frame-ancestors 'self' https://itch.io https://*.itch.zone");
    CHECK(mentions(r->nextSteps, "GitHub Pages"));

    // The zip carries both, next to index.html.
    const stdfs::path zipPath = stdfs::path(r->outputDir).parent_path() / "web-test-web.zip";
    const auto files = read_zip(testing::read_all(zipPath));
    REQUIRE(files.count("_headers") == 1);
    REQUIRE(files.count("vercel.json") == 1);
    CHECK(files.at("_headers") == headers);
    CHECK(files.at("vercel.json") == testing::read_all(root / "vercel.json"));
    CHECK(files.count("index.html") == 1);

    // The settings reach the player in the pack's factoria.json.
    auto pack = PackReader::open((root / "game.pak").string());
    REQUIRE_MESSAGE(pack.ok(), (pack.ok() ? "" : pack.error().message));
    auto bytes = (*pack)->read("factoria.json");
    REQUIRE(bytes.ok());
    auto raw = parse_json(std::string(bytes->begin(), bytes->end()), "factoria.json");
    REQUIRE(raw.ok());
    CHECK(raw->at("export").at("web").at("allowedHosts")[0] == "games.example.com");
}

TEST_CASE("export web: allowedHosts alone keeps the page to its own origin, with X-Frame-Options too") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    set_web_settings(proj, R"({"allowedHosts": ["games.example.com"]})");
    auto r = export_project(web_options(tmp, proj));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const std::string headers = testing::read_all(stdfs::path(r->outputDir) / "_headers");
    CHECK(headers.find("  Content-Security-Policy: frame-ancestors 'self'\n") != std::string::npos);
    CHECK(headers.find("  X-Frame-Options: SAMEORIGIN\n") != std::string::npos);
    auto vercel = parse_json(testing::read_all(stdfs::path(r->outputDir) / "vercel.json"), "vercel.json");
    REQUIRE(vercel.ok());
    CHECK(vercel->at("headers")[0].at("headers").size() == 2);
    CHECK(vercel->at("headers")[0].at("headers")[1].at("value") == "SAMEORIGIN");
}

TEST_CASE("export web: a fallbackUrl alone writes no header files") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    set_web_settings(proj, R"({"fallbackUrl": "https://example.com/play"})");
    auto r = export_project(web_options(tmp, proj));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK_FALSE(stdfs::exists(stdfs::path(r->outputDir) / "_headers"));
    CHECK_FALSE(stdfs::exists(stdfs::path(r->outputDir) / "vercel.json"));
}

TEST_CASE("export web singleFile: export.web writes no header files and the warning says why") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    set_web_settings(proj, R"({"allowedHosts": ["games.example.com"], "frameAncestors": ["https://itch.io"]})");
    auto r = export_project(single_options(tmp, proj));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const stdfs::path root = r->outputDir;
    CHECK_FALSE(stdfs::exists(root / "_headers"));
    CHECK_FALSE(stdfs::exists(root / "vercel.json"));
    CHECK_FALSE(has(r->files, "_headers"));
    CHECK(mentions(r->warnings, "single-file page has no server files"));
    CHECK(mentions(r->warnings, "no host"));
}

TEST_CASE("export web: a wrong export.web stops the export with its JSON pointer, before anything is written") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    set_web_settings(proj, R"({"allowedHosts": ["https://games.example.com/play"]})");
    auto r = export_project(web_options(tmp, proj));
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().to_string().find("/export/web/allowedHosts/0") != std::string::npos);
}

// ---- platform "playable": the web singleFile page with the ad wrapper, in its own folder (export_playable_test.cpp has the rest) -------------------------------------------

TEST_CASE("export playable: the platform names are known and the export writes one html page") {
    CHECK(normalize_export_platform("playable") == "playable");
    CHECK(normalize_export_platform("Playable-Ad") == "playable");
    CHECK(normalize_export_platform("ad") == "playable");

    testing::TempDir tmp;
    ExportOptions o = web_options(tmp, make_project(tmp));
    o.platform = "playable";  // singleFile is forced: it is not set here
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const stdfs::path root = r->outputDir;
    CHECK(root.filename() == "web-test-playable");
    CHECK(r->platform == "playable");
    CHECK(r->format == "html");
    REQUIRE(stdfs::is_regular_file(root / "web-test.html"));
    CHECK_FALSE(stdfs::exists(root.parent_path() / "web-test-web.zip"));
    CHECK_FALSE(stdfs::exists(root / "game.pak"));
    CHECK(r->to_json().value("platform", "") == "playable");
    CHECK(r->playable.is_object());
    CHECK(r->playable.value("package", "") == "html");
    CHECK(mentions(r->warnings, "playable template") ==
          false);  // the ad wrapper is in the page: nothing says "for now"
    CHECK(testing::read_all(root / "web-test.html").find("fa-playable-core") != std::string::npos);

    auto plan = plan_export(o);
    REQUIRE(plan.ok());
    CHECK(plan->platform == "playable");
    CHECK(plan->format == "html");
}

TEST_CASE("export playable: a threaded web player is refused, as with singleFile") {
    testing::TempDir tmp;
    ExportOptions o = web_options(tmp, make_project(tmp));
    o.platform = "playable";
    o.allowPlayerMismatch = true;
    testing::write_all(stdfs::path(o.playerBinary) / "factoria_player.wasm", wasm_with_memory(3));
    auto r = export_project(o);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("cross-origin isolation") != std::string::npos);
}

TEST_CASE("export playable: the command accepts the platform and says what it is for") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    CommandRegistry reg;
    register_export_commands(reg, proj);
    const CommandInfo* info = reg.info("project.export");
    REQUIRE(info != nullptr);
    CHECK(info->inputSchema.dump().find("playable") != std::string::npos);
    CHECK(info->inputSchema["properties"].contains("network"));
    auto bad = reg.call("project.export", Json::object({{"platform", "playble"}}));
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("playable") != std::string::npos);
}

TEST_CASE("export web singleFile: planning does not compress the wasm, and the kept result follows the content") {
    testing::TempDir tmp;
    const stdfs::path wasm = tmp.path / "player.wasm";
    const std::string padding(200000, 'p');
    testing::write_all(wasm, padding);
    // Nothing kept for this file yet: planning (compress false) estimates a third of the file and compresses nothing.
    CHECK(export_detail::web_wasm_page_bytes(wasm, false) == export_detail::base64_length(padding.size() / 3));
    const std::uint64_t packed = export_detail::web_wasm_page_bytes(wasm);  // the export: compresses and keeps it
    CHECK(packed < export_detail::base64_length(padding.size()) / 10);
    CHECK(export_detail::web_wasm_page_bytes(wasm, false) == packed);  // planning now reads the kept value
    // The same size with other content (a rebuild inside one file-time tick) is not a hit: the key holds a CRC of the content.
    std::string noise(padding.size(), '\0');
    std::uint32_t state = 99;
    for (char& c : noise) {
        state = state * 1664525u + 1013904223u;
        c = static_cast<char>(state >> 24);
    }
    testing::write_all(wasm, noise);
    const std::uint64_t again = export_detail::web_wasm_page_bytes(wasm);
    CHECK(again > packed * 10);
    CHECK(again == export_detail::base64_length(
                       noise.size()));  // deflate does not shrink noise: plain base64, and that is kept too
    CHECK(export_detail::web_wasm_page_bytes(wasm, false) == again);
}

TEST_CASE("export web singleFile: the export counts the wasm exactly even when its pack could not be read; a plan "
          "estimates") {
    testing::TempDir tmp;
    std::string wasm = std::string("\0asm\1\0\0\0", 8);
    std::uint32_t state = 777;
    for (int i = 0; i < 240000;
         ++i) {  // incompressible: deflate does not shrink it, the page carries it as plain base64
        state = state * 1664525u + 1013904223u;
        wasm += static_cast<char>(state >> 24);
    }
    const stdfs::path dir = tmp.sub("player");
    testing::write_all(dir / "factoria_player.js", "// glue\n");
    testing::write_all(dir / "factoria_player.wasm", wasm);
    export_detail::WebPlayer player;
    player.js = dir / "factoria_player.js";
    player.wasm = dir / "factoria_player.wasm";
    ExportOptions o;
    o.singleFileMaxBytes =
        200000;  // between the estimate (a third of the wasm, as base64) and the real size (about 320 KB)
    CHECK(export_detail::check_web_single_file(o, player, 0, false).ok());  // a plan: an estimate only
    auto exact = export_detail::check_web_single_file(o, player, 0,
                                                      true);  // the export, with a pack it could not read (0 bytes)
    REQUIRE_FALSE(exact.ok());
    CHECK(exact.error().message.find("limit") != std::string::npos);
}
