// `--release` iOS exports with export.protect: game.pak (encrypted, signed) in place of the game/ folder, the keys of
// the game as player_slot.bin for the build of the app, and the build phase (platforms/common/patch_player_slot.cmake)
// that writes them into the linked player before Xcode signs it. The keys come from an injected environment, never the
// real one.
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <map>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/core/pack.h"
#include "fa/core/player_slot.h"
#include "fa/core/process.h"
#include "fa/tooling/export.h"
#include "fa/tooling/player_slot_patch.h"
#include "fa/tooling/project_keys.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/setup.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kKeyHex = "5555555555555555555555555555555555555555555555555555555555555555";
const char* kSeedHex = "6666666666666666666666666666666666666666666666666666666666666666";

bool contains(const std::string& text, const std::string& what) { return text.find(what) != std::string::npos; }

// CMake wraps a long message at spaces and indents the next line: runs of white space become one space.
std::string squash_spaces(const std::string& text) {
    std::string out;
    for (char c : text) {
        const bool space = c == ' ' || c == '\n' || c == '\r' || c == '\t';
        if (!space)
            out += c;
        else if (!out.empty() && out.back() != ' ')
            out += ' ';
    }
    return out;
}

// What the player's own archive holds of the slot: the empty slot of a new build (the marker, `version`, flags 0,
// the filler), in the middle of some bytes. `patched` writes a flags byte into it, as if keys had been written already.
std::string fake_player_lib(char version = 1, bool patched = false) {
    std::string slot(kPlayerSlotSize, '\xA5');
    const auto marker = player_slot_marker();
    for (std::size_t i = 0; i < marker.size(); ++i) slot[i] = static_cast<char>(marker[i]);
    slot[kPlayerSlotVersionAt] = version;
    slot[kPlayerSlotFlagsAt] = patched ? 3 : 0;  // the empty slot's flags byte is 0 (engine/core/src/player_slot.cpp)
    return "fake" + std::string(333, 'x') + slot + std::string(55, 'y');
}

// A universal file (fat_arch, 0xCAFEBABE) of two slices that each hold an empty slot, the shape of the real
// libfa_core.a of a release (arm64 + x86_64).
std::string fake_fat_player_lib() {
    const std::string slice = fake_player_lib();
    const auto be32 = [](std::string& out, std::uint32_t v) {
        for (int shift = 24; shift >= 0; shift -= 8) out += static_cast<char>((v >> shift) & 0xFF);
    };
    std::string out;
    be32(out, 0xCAFEBABEu);
    be32(out, 2);
    const std::uint32_t first = 64;
    const std::uint32_t second = first + static_cast<std::uint32_t>(slice.size()) + 16;
    for (const std::uint32_t at : {first, second}) {
        be32(out, 0x0100000Cu);  // cputype, cpusubtype
        be32(out, 0);
        be32(out, at);
        be32(out, static_cast<std::uint32_t>(slice.size()));
        be32(out, 4);  // align
    }
    out.resize(first, '\0');
    out += slice;
    out.resize(second, '\0');
    out += slice;
    return out;
}

struct IosSetup {
    testing::TempDir tmp;
    std::string proj;
    std::map<std::string, std::string> vars;
    ExportEnvLookup env;
    explicit IosSetup(bool encrypt = true, std::optional<bool> sign = std::nullopt, bool withProtect = true) {
        ScaffoldOptions so;
        so.name = "Pack Test";
        so.id = "com.example.packtest";
        proj = tmp.sub("proj");
        auto r = create_project(proj, "2d-platformer", so);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        const stdfs::path file = stdfs::path(proj) / "factoria.json";
        auto j = parse_json(testing::read_all(file), "factoria.json");
        REQUIRE(j.ok());
        if (withProtect) {
            Json protect = Json::object({{"encrypt", encrypt}});
            if (sign) protect["sign"] = *sign;
            (*j)["export"]["protect"] = protect;
        }
        testing::write_all(file, j->dump(2));
        vars["FACTORIA_HOME"] = tmp.sub("fhome");
        vars["FACTORIA_PACK_KEY"] = kKeyHex;
        vars["FACTORIA_PACK_SIGNING_SEED"] = kSeedHex;
        env = [this](const std::string& name) {
            auto it = vars.find(name);
            return it == vars.end() ? std::string() : it->second;
        };
    }
    ExportOptions options(bool release) const {
        ExportOptions o;
        o.projectDir = proj;
        o.platform = "ios";
        o.outDir = tmp.sub("out");
        const stdfs::path mobile = tmp.sub("download/mobile");
        for (const char* slice : {"iphoneos", "iphonesimulator"}) {
            // As in the real libraries: the slot is data of fa_core, the player's own archive and the others have none.
            testing::write_all(mobile / "ios" / slice / "libfa_core.a", fake_player_lib());
            testing::write_all(mobile / "ios" / slice / "libfactoria_player_main.a", "fake player main without a slot");
            testing::write_all(mobile / "ios" / slice / "libfa_render.a", "fake render library without a slot");
        }
        o.mobileDir = mobile.string();
        o.release = release;
        o.keyEnv = env;
        return o;
    }
};

}  // namespace

TEST_CASE("export ios protect: a release export packs the game, keeps no game/ folder and writes the player slot") {
    IosSetup s;
    auto r = export_project(s.options(true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const stdfs::path root = r->outputDir;
    CHECK(stdfs::is_regular_file(root / "game.pak"));
    CHECK_FALSE(stdfs::exists(root / "game"));
    CHECK(r->pack == "game.pak");
    CHECK(r->protect.encrypted);
    CHECK(r->protect.signedPack);
    CHECK(r->protect.keyId.size() == 16);
    for (const std::string& w : r->warnings) CHECK_FALSE(contains(w, "export.protect"));

    // The pack opens with the game's keys and only with them.
    auto keys = load_project_keys(s.proj, s.env);
    REQUIRE(keys.ok());
    CHECK_FALSE(PackReader::open(root / "game.pak").ok());
    PackOpenOptions good;
    good.key = *parse_key_hex(kKeyHex, "test");
    good.trustedKeys.push_back(keys->signing.publicKey);
    good.requireSignature = true;
    auto pack = PackReader::open(root / "game.pak", good);
    REQUIRE_MESSAGE(pack.ok(), (pack.ok() ? "" : pack.error().message));
    CHECK((*pack)->read("factoria.json").ok());
    pack->reset();

    // The slot's content: 120 bytes that read back as a slot with both keys, the pack key behind its mask.
    const std::string slotBytes = testing::read_all(root / "player_slot.bin");
    REQUIRE(slotBytes.size() == 120);
    CHECK(static_cast<unsigned char>(slotBytes[kPlayerSlotFlagsAt]) == 3);  // the flags byte is exactly the two flags
    std::string slot = slotBytes + std::string(kPlayerSlotSize - slotBytes.size(), '\xA5');
    const std::vector<std::uint8_t> asBytes(slot.begin(), slot.end());
    auto info = read_player_slot_bytes(asBytes, "player_slot.bin");
    REQUIRE_MESSAGE(info.ok(), (info.ok() ? "" : info.error().message));
    CHECK(info->hasPackKey);
    CHECK(info->hasPublicKey);
    CHECK(info->keyIdHex == r->protect.keyId);
    const auto digest = crypto::sha256(crypto::ByteView(good.key->data(), 32));
    CHECK(info->packKeySha256 == crypto::hex_encode(digest));

    // No file of the export holds the pack key or the signing seed in the clear (raw or as hex): the key is hidden
    // behind the mask in player_slot.bin, and the seed never leaves the key store.
    const std::string packKeyRaw(32, '\x55');
    const std::string seedRaw(32, '\x66');
    for (const auto& entry : stdfs::recursive_directory_iterator(root)) {
        if (!entry.is_regular_file()) continue;
        const std::string data = testing::read_all(entry.path());
        const std::string name = entry.path().filename().string();
        CHECK_MESSAGE(!contains(data, packKeyRaw), name);
        CHECK_MESSAGE(!contains(data, seedRaw), name);
        CHECK_MESSAGE(!contains(data, kKeyHex), name);
        CHECK_MESSAGE(!contains(data, kSeedHex), name);
    }
}

TEST_CASE(
    "export ios protect: build_ios.sh and the project hand the pack and the slot to the build, not the game folder") {
    IosSetup s;
    auto r = export_project(s.options(true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const stdfs::path root = r->outputDir;
    const std::string script = testing::read_all(root / "build_ios.sh");
    CHECK(contains(script, "-DFA_GAME_PACK=\"$HERE/game.pak\""));
    CHECK(contains(script, "-DFA_GAME_PLAYER_SLOT=\"$HERE/player_slot.bin\""));
    CHECK_FALSE(contains(script, "FA_GAME_PROJECT_DIR"));
    // The prebuilt project has the build phase: game_pack.cmake runs patch_player_slot.cmake after the link, with the
    // executable and the slot file.
    const std::string cmake = testing::read_all(root / "CMakeLists.txt");
    CHECK(contains(cmake, "cmake/game_pack.cmake"));
    CHECK(contains(cmake, "fa_ios_add_game_pack(factoria_player)"));
    CHECK(contains(cmake, "FA_GAME_PACK"));
    const std::string phase = testing::read_all(root / "cmake" / "game_pack.cmake");
    CHECK(contains(phase, "add_custom_command(TARGET ${target} POST_BUILD"));
    // The app is found through the build's own variables (an Archive builds it elsewhere than build/<Config>-<sdk>),
    // quoted.
    CHECK(contains(phase, "\\${TARGET_BUILD_DIR}/\\${EXECUTABLE_PATH}"));
    CHECK(contains(phase, "\\${TARGET_BUILD_DIR}/\\${CONTENTS_FOLDER_PATH}"));
    CHECK(contains(phase, "-DEXE=${exeFile}"));
    CHECK(contains(phase, "-DSLOT=${FA_GAME_PLAYER_SLOT}"));
    CHECK(contains(phase, "patch_player_slot.cmake"));
    CHECK(contains(phase, "game.pak"));
    CHECK(stdfs::exists(root / "cmake" / "patch_player_slot.cmake"));
    // The next steps say where the keys live and when they are written.
    bool said = false;
    for (const std::string& step : r->nextSteps)
        said = said || (contains(step, "player_slot.bin") && contains(step, "BEFORE Xcode signs"));
    CHECK(said);
}

TEST_CASE("export ios protect: the prebuilt libraries need one empty slot of this version, or the export stops") {
    const auto lib = [](IosSetup& s, const std::string& slice, const std::string& name = "libfa_core.a") {
        return stdfs::path(s.tmp.sub("download/mobile")) / "ios" / slice / name;
    };
    SUBCASE("libraries that hold no slot (built before the slot existed)") {
        IosSetup s;
        auto o = s.options(true);
        testing::write_all(lib(s, "iphonesimulator"), "fake library without the marker");
        auto r = export_project(o);
        REQUIRE_FALSE(r.ok());
        CHECK(contains(r.error().message, "iphonesimulator"));
        CHECK(contains(r.error().message, "has a FactorIA player slot"));
        CHECK(contains(r.error().hint, "factoria setup players"));
    }
    SUBCASE("the slot is in one archive of the slice, whichever it is") {
        IosSetup s;
        auto o = s.options(true);
        testing::write_all(lib(s, "iphoneos"), "fake library without the marker");
        testing::write_all(lib(s, "iphoneos", "libfactoria_player_main.a"), fake_player_lib());
        // One archive holds the slot, so this is accepted: the check looks at every archive of the slice, as the
        // build phase looks at the linked player, and does not guess in which one the linker took it from.
        auto r = export_project(o);
        CHECK_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    }
    SUBCASE("a universal library with an empty slot in each slice is accepted") {
        IosSetup s;
        auto o = s.options(true);
        testing::write_all(lib(s, "iphonesimulator"), fake_fat_player_lib());
        auto r = export_project(o);
        CHECK_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    }
    SUBCASE("a slot of another version") {
        IosSetup s;
        auto o = s.options(true);
        testing::write_all(lib(s, "iphoneos"), fake_player_lib(2));
        auto r = export_project(o);
        REQUIRE_FALSE(r.ok());
        CHECK(contains(r.error().message, "libfa_core.a"));
        CHECK(contains(r.error().message, "has version 2"));
        CHECK(contains(r.error().hint, "factoria setup players"));
    }
    SUBCASE("a slot that already holds bytes of keys") {
        IosSetup s;
        auto o = s.options(true);
        testing::write_all(lib(s, "iphoneos"), fake_player_lib(1, true));
        auto r = export_project(o);
        REQUIRE_FALSE(r.ok());
        CHECK(contains(r.error().message, "not the empty slot"));
    }
    SUBCASE("two slots in one library") {
        IosSetup s;
        auto o = s.options(true);
        testing::write_all(lib(s, "iphoneos"), fake_player_lib() + fake_player_lib());
        auto r = export_project(o);
        REQUIRE_FALSE(r.ok());
        CHECK(contains(r.error().message, "libfa_core.a"));
        CHECK_FALSE(contains(r.error().message, "has a FactorIA player slot"));  // it has two
    }
    SUBCASE("a slot in two libraries of a slice names both") {
        IosSetup s;
        auto o = s.options(true);
        testing::write_all(lib(s, "iphonesimulator", "libfa_render.a"), fake_player_lib());
        auto r = export_project(o);
        REQUIRE_FALSE(r.ok());
        CHECK(contains(r.error().message, "iphonesimulator"));
        CHECK(contains(r.error().message, "libfa_core.a"));
        CHECK(contains(r.error().message, "libfa_render.a"));
    }
    SUBCASE("a development export has no protection and does not look at the slot") {
        IosSetup s;
        auto o = s.options(false);
        testing::write_all(lib(s, "iphoneos"), "fake library without the marker");
        auto r = export_project(o);
        CHECK_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    }
}

TEST_CASE("export ios protect: without protection, or in a development export, the game stays a game/ folder") {
    {
        IosSetup s(false, false);  // encrypt and sign both off
        auto r = export_project(s.options(true));
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        const stdfs::path root = r->outputDir;
        CHECK(stdfs::exists(root / "game" / "factoria.json"));
        CHECK(stdfs::exists(root / "game" / ".factoria-data-hash"));
        CHECK_FALSE(stdfs::exists(root / "game.pak"));
        CHECK_FALSE(stdfs::exists(root / "player_slot.bin"));
        const std::string script = testing::read_all(root / "build_ios.sh");
        CHECK(contains(script, "-DFA_GAME_PROJECT_DIR=\"$HERE/game\""));
        CHECK_FALSE(contains(script, "FA_GAME_PACK"));
    }
    {
        IosSetup s;  // protect is on, but a development export never encrypts or signs
        auto r = export_project(s.options(false));
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        CHECK(stdfs::exists(stdfs::path(r->outputDir) / "game" / "factoria.json"));
        CHECK_FALSE(stdfs::exists(stdfs::path(r->outputDir) / "game.pak"));
        CHECK_FALSE(r->protect.active());
    }
}

#if !defined(_WIN32)
// The build phase itself, run with the CMake of this machine (dd is part of macOS, where the phase runs) on a stand-in
// for the linked player: the executable, or the .debug.dylib of a Debug build that the executable only loads.
namespace {

struct PhaseRun {
    int exitCode = -1;
    std::string output;
};

PhaseRun run_phase(const std::string& cmake, const stdfs::path& script, const stdfs::path& exe,
                   const stdfs::path& slot) {
    ProcessOptions o;
    o.argv = {cmake, "-DEXE=" + exe.string(), "-DSLOT=" + slot.string(), "-P", script.string()};
    o.timeoutSeconds = 60;
    auto r = run_process(o);
    PhaseRun out;
    if (r.ok()) {
        out.exitCode = r->exitCode;
        out.output = r->stdoutText + r->stderrText;
    }
    return out;
}

// An unpatched slot in the middle of some bytes: what the linker leaves in an executable.
std::string player_like(char fill, std::size_t slots) {
    std::string slot(kPlayerSlotSize, '\xA5');
    const auto marker = player_slot_marker();
    for (std::size_t i = 0; i < marker.size(); ++i) slot[i] = static_cast<char>(marker[i]);
    slot[kPlayerSlotVersionAt] = 1;
    slot[kPlayerSlotFlagsAt] = 0;
    std::string out = std::string(1001, fill);  // an odd length: the slot is not at a round offset
    for (std::size_t i = 0; i < slots; ++i) out += slot + std::string(777, fill);
    return out;
}

// `total` bytes of `fill` with an unpatched slot of the given version written at each of `ats` (a position and a
// version).
std::string player_with_slots(char fill, std::size_t total, const std::vector<std::pair<std::size_t, char>>& ats) {
    std::string out(total, fill);
    const auto marker = player_slot_marker();
    for (const auto& [at, version] : ats) {
        std::string slot(kPlayerSlotSize, '\xA5');
        for (std::size_t i = 0; i < marker.size(); ++i) slot[i] = static_cast<char>(marker[i]);
        slot[kPlayerSlotVersionAt] = version;
        slot[kPlayerSlotFlagsAt] = 0;
        out.replace(at, slot.size(), slot);
    }
    return out;
}

}  // namespace

TEST_CASE("export ios protect: a pack without the file of the slot is a configure error") {
    const std::string cmake = find_cmake();
    if (cmake.empty()) {
        MESSAGE("no CMake 3.24 found: the build phase of an iOS export is not run on this machine");
        return;
    }
    IosSetup s;
    auto r = export_project(s.options(true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const stdfs::path root = r->outputDir;
    const stdfs::path project = s.tmp.sub("gp/src");
    testing::write_all(project / "CMakeLists.txt",
                       "cmake_minimum_required(VERSION 3.24)\nproject(t C)\nfile(WRITE \"${CMAKE_BINARY_DIR}/main.c\" "
                       "\"int main(void){return 0;}\")\n"
                       "add_executable(factoria_player MACOSX_BUNDLE \"${CMAKE_BINARY_DIR}/main.c\")\n"
                       "include(\"" +
                           (root / "cmake" / "game_pack.cmake").generic_string() +
                           "\")\nfa_ios_add_game_pack(factoria_player)\n");
    const auto configure = [&](const std::string& dir, std::vector<std::string> defs) {
        ProcessOptions o;
        o.argv = {cmake, "-S", project.string(), "-B", s.tmp.sub("gp/" + dir)};
        for (std::string& d : defs) o.argv.push_back(std::move(d));
        o.timeoutSeconds = 60;
        auto run = run_process(o);
        PhaseRun out;
        if (run.ok()) {
            out.exitCode = run->exitCode;
            out.output = run->stdoutText + run->stderrText;
        }
        return out;
    };
    const std::string pack = "-DFA_GAME_PACK=" + (root / "game.pak").string();
    auto without = configure("without", {pack});
    CHECK(without.exitCode != 0);
    CHECK_MESSAGE(contains(squash_spaces(without.output), "FA_GAME_PLAYER_SLOT"), without.output);
    auto missing = configure("missing", {pack, "-DFA_GAME_PLAYER_SLOT=" + s.tmp.sub("nowhere.bin")});
    CHECK(missing.exitCode != 0);
    CHECK_MESSAGE(contains(squash_spaces(missing.output), "does not exist"), missing.output);
#if defined(__APPLE__)  // the bundle's folder is a notion of Apple's targets
    auto both = configure("both", {pack, "-DFA_GAME_PLAYER_SLOT=" + (root / "player_slot.bin").string()});
    CHECK_MESSAGE(both.exitCode == 0, both.output);
#endif
}

TEST_CASE("export ios protect: the build phase writes the keys into the player's slot and into nothing else") {
    const std::string cmake = find_cmake();
    if (cmake.empty()) {
        MESSAGE("no CMake 3.24 found: the build phase of an iOS export is not run on this machine");
        return;
    }
    IosSetup s;
    auto r = export_project(s.options(true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const stdfs::path root = r->outputDir;
    const stdfs::path script = root / "cmake" / "patch_player_slot.cmake";
    const stdfs::path slotFile = root / "player_slot.bin";
    const auto reader = [](const stdfs::path& file) {
        const std::string text = testing::read_all(file);
        return read_player_slot_bytes(std::vector<std::uint8_t>(text.begin(), text.end()), file.filename().string());
    };

    SUBCASE("a thin executable, and a universal one with a slot in each slice") {
        for (const std::size_t slots : {std::size_t(1), std::size_t(2)}) {
            const stdfs::path exe = s.tmp.sub("app" + std::to_string(slots) + "/factoria_player");
            const std::string before = player_like('\x11', slots);
            testing::write_all(exe, before);
            auto run = run_phase(cmake, script, exe, slotFile);
            REQUIRE_MESSAGE(run.exitCode == 0, run.output);
            const std::string after = testing::read_all(exe);
            REQUIRE(after.size() == before.size());
            // Only the version, flags, mask, masked key and public key changed: the marker and the reserved bytes are
            // as found.
            std::size_t changed = 0;
            for (std::size_t i = 0; i < after.size(); ++i) changed += after[i] != before[i];
            CHECK(changed <= slots * (1 + 96));
            CHECK(changed > slots * 60);
            if (slots == 1) {
                auto info = reader(exe);
                REQUIRE_MESSAGE(info.ok(), (info.ok() ? "" : info.error().message));
                CHECK(info->hasPackKey);
                CHECK(info->hasPublicKey);
                CHECK(info->keyIdHex == r->protect.keyId);
                CHECK(static_cast<unsigned char>(after[1001 + kPlayerSlotFlagsAt]) == 3);  // the whole byte
            } else {
                // Each slice's slot holds the keys (the readers take a file with two markers for a fat Mach-O only, so
                // the bytes are checked here).
                std::size_t at = 0, found = 0;
                const std::string marker(reinterpret_cast<const char*>(player_slot_marker().data()),
                                         kPlayerSlotMarkerSize);
                while ((at = after.find(marker, at)) != std::string::npos) {
                    CHECK((static_cast<unsigned char>(after[at + kPlayerSlotFlagsAt]) & 3) == 3);
                    CHECK(after.compare(at + kPlayerSlotMaskAt, 96, testing::read_all(slotFile), kPlayerSlotMaskAt,
                                        96) == 0);
                    ++found;
                    ++at;
                }
                CHECK(found == 2);
            }
        }
    }
    SUBCASE("a game that is only signed (no pack key): the slot file has the flags 2 and the phase writes it") {
        IosSetup only(false, true);  // encrypt off, sign on: the default of `export.protect` without a key
        auto exported = export_project(only.options(true));
        REQUIRE_MESSAGE(exported.ok(), (exported.ok() ? "" : exported.error().to_string()));
        const stdfs::path onlySlot = stdfs::path(exported->outputDir) / "player_slot.bin";
        const std::string slotBytes = testing::read_all(onlySlot);
        REQUIRE(slotBytes.size() == 120);
        CHECK(static_cast<unsigned char>(slotBytes[kPlayerSlotFlagsAt]) == 2);
        const stdfs::path exe = only.tmp.sub("signed/factoria_player");
        testing::write_all(exe, player_like('\x99', 1));
        auto run =
            run_phase(cmake, stdfs::path(exported->outputDir) / "cmake" / "patch_player_slot.cmake", exe, onlySlot);
        REQUIRE_MESSAGE(run.exitCode == 0, run.output);
        const std::string after = testing::read_all(exe);
        CHECK(static_cast<unsigned char>(after[1001 + kPlayerSlotFlagsAt]) == 2);
        auto info = reader(exe);
        REQUIRE_MESSAGE(info.ok(), (info.ok() ? "" : info.error().message));
        CHECK_FALSE(info->hasPackKey);
        CHECK(info->hasPublicKey);
    }
    SUBCASE("a game with a storage secret: the slot file has 249 bytes and the phase writes the secret field too") {
        IosSetup withSecret;
        const std::string secret = "iOS-secret-0123456789abcdef0123456789abcdef0123456789abcdef";
        const stdfs::path factoriaJson = stdfs::path(withSecret.proj) / "factoria.json";
        auto j = parse_json(testing::read_all(factoriaJson), "factoria.json");
        REQUIRE(j.ok());
        (*j)["storage"]["encryptionSecret"] = secret;
        testing::write_all(factoriaJson, j->dump(2));
        auto exported = export_project(withSecret.options(true));
        REQUIRE_MESSAGE(exported.ok(), (exported.ok() ? "" : exported.error().to_string()));
        CHECK(exported->protect.storageSecretInPlayer);
        const stdfs::path secretSlot = stdfs::path(exported->outputDir) / "player_slot.bin";
        const std::string slotBytes = testing::read_all(secretSlot);
        REQUIRE(slotBytes.size() == 249);
        CHECK(static_cast<unsigned char>(slotBytes[kPlayerSlotFlagsAt]) == 7);
        // The secret is in no file of the export in the clear: the slot holds it behind the mask, the pack no more.
        for (const auto& entry : stdfs::recursive_directory_iterator(exported->outputDir)) {
            if (!entry.is_regular_file()) continue;
            CHECK_MESSAGE(!contains(testing::read_all(entry.path()), secret), entry.path().filename().string());
        }
        const stdfs::path exe = withSecret.tmp.sub("secret/factoria_player");
        const std::string before = player_like('\x42', 1);
        testing::write_all(exe, before);
        auto run =
            run_phase(cmake, stdfs::path(exported->outputDir) / "cmake" / "patch_player_slot.cmake", exe, secretSlot);
        REQUIRE_MESSAGE(run.exitCode == 0, run.output);
        const std::string after = testing::read_all(exe);
        REQUIRE(after.size() == before.size());
        CHECK(static_cast<unsigned char>(after[1001 + kPlayerSlotFlagsAt]) == 7);
        CHECK(after.compare(1001 + kPlayerSlotReservedAt, std::string::npos, before, 1001 + kPlayerSlotReservedAt,
                            std::string::npos) == 0);  // the bytes after the secret field are as found
        auto info = reader(exe);
        REQUIRE_MESSAGE(info.ok(), (info.ok() ? "" : info.error().message));
        CHECK(info->hasStorageSecret);
        CHECK(info->storageSecretLength == secret.size());
        CHECK(info->storageSecretSha256 == crypto::hex_encode(crypto::sha256(crypto::as_bytes(secret))));
        CHECK_FALSE(contains(after, secret));
    }
    SUBCASE("a slot file with no key flag, or with an unknown one, is refused before anything is written") {
        const stdfs::path exe = s.tmp.sub("flags/factoria_player");
        const std::string before = player_like('\x9a', 1);
        testing::write_all(exe, before);
        for (const int flags : {0, 4, 7}) {
            std::string bad = testing::read_all(slotFile);
            bad[kPlayerSlotFlagsAt] = static_cast<char>(flags);
            const stdfs::path badFile = s.tmp.sub("flags/slot" + std::to_string(flags) + ".bin");
            testing::write_all(badFile, bad);
            auto run = run_phase(cmake, script, exe, badFile);
            CHECK(run.exitCode != 0);
            CHECK_MESSAGE(contains(squash_spaces(run.output), "flags"), run.output);
            CHECK(testing::read_all(exe) == before);
        }
    }
    SUBCASE("a program larger than one piece, with a slot across the border of two pieces") {
        // The script reads the program in pieces of 1 MiB: a slot that starts just before the border is still found
        // whole.
        const std::size_t border = 1048576;
        const stdfs::path exe = s.tmp.sub("big/factoria_player");
        const std::string before =
            player_with_slots('\x66', 2 * border + 4000, {{border - 5, 1}, {2 * border + 100, 1}});
        testing::write_all(exe, before);
        auto run = run_phase(cmake, script, exe, slotFile);
        REQUIRE_MESSAGE(run.exitCode == 0, run.output);
        const std::string after = testing::read_all(exe);
        REQUIRE(after.size() == before.size());
        for (const std::size_t at : {border - 5, 2 * border + 100}) {
            CHECK(static_cast<unsigned char>(after[at + kPlayerSlotFlagsAt]) == 3);
            CHECK(after.compare(at + kPlayerSlotMaskAt, 96, testing::read_all(slotFile), kPlayerSlotMaskAt, 96) == 0);
        }
    }
    SUBCASE("a slot of another version, or more than two slots, is refused before anything is written") {
        const stdfs::path old = s.tmp.sub("version/factoria_player");
        const std::string oldBytes =
            player_with_slots('\x77', 5000, {{100, 1}, {2000, 2}});  // the second one is not ours
        testing::write_all(old, oldBytes);
        auto run = run_phase(cmake, script, old, slotFile);
        CHECK(run.exitCode != 0);
        CHECK_MESSAGE(contains(squash_spaces(run.output), "version"), run.output);
        CHECK(testing::read_all(old) == oldBytes);  // the first slot, of the right version, was not written either
        const stdfs::path many = s.tmp.sub("many/factoria_player");
        const std::string manyBytes = player_with_slots('\x88', 5000, {{100, 1}, {1000, 1}, {2000, 1}});
        testing::write_all(many, manyBytes);
        run = run_phase(cmake, script, many, slotFile);
        CHECK(run.exitCode != 0);
        CHECK_MESSAGE(contains(squash_spaces(run.output), "3 player slots"), run.output);
        CHECK(testing::read_all(many) == manyBytes);
    }
    SUBCASE("a Debug build: the executable is a stub, the code and the slot are in its .debug.dylib") {
        const stdfs::path exe = s.tmp.sub("debug/factoria_player");
        testing::write_all(exe, std::string(500, '\x22'));
        testing::write_all(stdfs::path(exe.string() + ".debug.dylib"), player_like('\x33', 1));
        auto run = run_phase(cmake, script, exe, slotFile);
        REQUIRE_MESSAGE(run.exitCode == 0, run.output);
        auto info = reader(stdfs::path(exe.string() + ".debug.dylib"));
        REQUIRE_MESSAGE(info.ok(), (info.ok() ? "" : info.error().message));
        CHECK(info->hasPackKey);
        CHECK(testing::read_all(exe) == std::string(500, '\x22'));
    }
    SUBCASE("a player without a slot is an error that says which libraries to use, and nothing is written") {
        const stdfs::path exe = s.tmp.sub("old/factoria_player");
        testing::write_all(exe, std::string(3000, '\x44'));
        auto run = run_phase(cmake, script, exe, slotFile);
        CHECK(run.exitCode != 0);
        CHECK_MESSAGE(contains(squash_spaces(run.output), "no player slot"), run.output);
        CHECK(testing::read_all(exe) == std::string(3000, '\x44'));
    }
    SUBCASE("a missing or damaged slot file is refused before anything is written") {
        const stdfs::path exe = s.tmp.sub("bad/factoria_player");
        const std::string before = player_like('\x55', 1);
        testing::write_all(exe, before);
        CHECK(run_phase(cmake, script, exe, s.tmp.sub("nowhere.bin")).exitCode != 0);
        testing::write_all(s.tmp.sub("short.bin"), std::string(50, 'x'));
        auto run = run_phase(cmake, script, exe, s.tmp.sub("short.bin"));
        CHECK(run.exitCode != 0);
        CHECK_MESSAGE(contains(squash_spaces(run.output), "not a player slot"), run.output);
        CHECK(testing::read_all(exe) == before);
    }
}
#endif
