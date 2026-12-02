// `--release` desktop exports with export.protect: the pack is encrypted and/or signed (format 3), the player's slot holds the
// keys, the report says what was done and what it costs. The keys come from an injected environment, never the real one.
#include <doctest.h>

#include <filesystem>
#include <map>
#include <optional>

#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/core/pack.h"
#include "fa/core/player_slot.h"
#include "fa/tooling/export.h"
#include "fa/tooling/player_slot_patch.h"
#include "fa/tooling/project_keys.h"
#include "fa/tooling/scaffold.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kKeyHex = "5555555555555555555555555555555555555555555555555555555555555555";
const char* kSeedHex = "6666666666666666666666666666666666666666666666666666666666666666";

struct Setup {
    testing::TempDir tmp;
    std::string proj;
    std::map<std::string, std::string> vars;
    ExportEnvLookup env;
    Setup(bool encrypt, std::optional<bool> sign, bool keysInEnv = true, bool withId = true) {
        ScaffoldOptions so;
        so.name = "Pack Test";
        so.id = "com.example.packtest";
        proj = tmp.sub("proj");
        auto r = create_project(proj, "2d-platformer", so);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        const stdfs::path file = stdfs::path(proj) / "factoria.json";
        auto j = parse_json(testing::read_all(file), "factoria.json");
        REQUIRE(j.ok());
        Json protect = Json::object({{"encrypt", encrypt}});
        if (sign) protect["sign"] = *sign;
        (*j)["export"]["protect"] = protect;
        if (!withId) j->erase("id");
        testing::write_all(file, j->dump(2));
        vars["FACTORIA_HOME"] = tmp.sub("fhome");
        if (keysInEnv) {
            vars["FACTORIA_PACK_KEY"] = kKeyHex;
            vars["FACTORIA_PACK_SIGNING_SEED"] = kSeedHex;
        }
        env = [this](const std::string& name) {
            auto it = vars.find(name);
            return it == vars.end() ? std::string() : it->second;
        };
    }
    ExportOptions options(const char* platform, bool release) const {
        ExportOptions o;
        o.projectDir = proj;
        o.platform = platform;
        o.outDir = tmp.sub("out");
        const std::string player = tmp.sub("fake_player/factoria_player");
        testing::write_all(player, testing::fake_player_script());
        o.playerBinary = player;
        o.release = release;
        o.keyEnv = env;
        return o;
    }
    std::string pack() const { return tmp.sub("out/pack-test-linux/game.pak"); }
    std::string exe() const { return tmp.sub("out/pack-test-linux/pack-test"); }
};

crypto::Key key_of(const char* hex) {
    auto k = parse_key_hex(hex, "test");
    REQUIRE(k.ok());
    return *k;
}

}  // namespace

TEST_CASE("export protect: a release export with encrypt and sign writes a format 3 pack that only its keys open") {
    Setup s(true, true);
    auto r = export_project(s.options("linux", true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(r->protect.encrypted);
    CHECK(r->protect.signedPack);
    CHECK(r->protect.keyId.size() == 16);
    CHECK(r->protect.keysCreated.empty());  // both keys came from the environment

    auto keys = load_project_keys(s.proj, s.env);
    REQUIRE(keys.ok());
    CHECK(keys->key_id_hex() == r->protect.keyId);

    // No key: it does not open, and the reason is the key.
    {
        auto none = PackReader::open(s.pack());
        REQUIRE_FALSE(none.ok());
        CHECK(pack_error_kind(none.error()) == PackErrorKind::KeyMissing);
        PackOpenOptions wrong;
        wrong.key = key_of("7777777777777777777777777777777777777777777777777777777777777777");
        auto bad = PackReader::open(s.pack(), wrong);
        REQUIRE_FALSE(bad.ok());
        CHECK(pack_error_kind(bad.error()) == PackErrorKind::WrongKey);
    }
    // Both keys: it opens, reads, and verifies.
    PackOpenOptions good;
    good.key = key_of(kKeyHex);
    good.trustedKeys.push_back(keys->signing.publicKey);
    good.requireSignature = true;
    auto pack = PackReader::open(s.pack(), good);
    REQUIRE_MESSAGE(pack.ok(), (pack.ok() ? "" : pack.error().message));
    CHECK((*pack)->format_version() == 3);
    CHECK((*pack)->read("factoria.json").ok());
    pack->reset();

    // The player carries the pack key and the public key, and says which.
    auto slot = read_player_slot(s.exe());
    REQUIRE_MESSAGE(slot.ok(), (slot.ok() ? "" : slot.error().message));
    CHECK(slot->hasPackKey);
    CHECK(slot->hasPublicKey);
    CHECK(slot->keyIdHex == r->protect.keyId);
    const auto digest = crypto::sha256(crypto::ByteView(key_of(kKeyHex).data(), 32));
    CHECK(slot->packKeySha256 == crypto::hex_encode(digest));

    // The report: what was done, what it costs, and that DirectStorage is not used.
    CHECK(r->protect.measured);
    CHECK(r->protect.readBytes > 0);
    CHECK(r->protect.decryptedBytes > 0);
    CHECK(r->protect.hashedBytes > 0);
    CHECK(r->protect.plainMeasured);
    const Json j = r->to_json();
    REQUIRE(j.contains("protect"));
    CHECK(j["protect"]["encrypted"] == true);
    CHECK(j["protect"]["signed"] == true);
    CHECK(j["protect"]["keyId"] == r->protect.keyId);
    CHECK(j["protect"].contains("loadCost"));
    std::string lines;
    for (const std::string& l : r->size_lines()) lines += l + "\n";
    CHECK(lines.find("Protection: pack encrypted and signed") != std::string::npos);
    bool codeSign = false;
    for (const std::string& n : r->nextSteps) codeSign = codeSign || n.find("AFTER") != std::string::npos;
    CHECK(codeSign);
}

TEST_CASE("export protect: signing is the default of a release export, reads without a key and the player demands the "
          "signer") {
    Setup s(false, std::nullopt);
    auto r = export_project(s.options("linux", true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK_FALSE(r->protect.encrypted);
    CHECK(r->protect.signedPack);
    auto pack = PackReader::open(s.pack());
    REQUIRE_MESSAGE(pack.ok(), (pack.ok() ? "" : pack.error().message));  // nothing is encrypted
    CHECK((*pack)->format_version() == 3);
    pack->reset();
    auto slot = read_player_slot(s.exe());
    REQUIRE(slot.ok());
    CHECK_FALSE(slot->hasPackKey);
    CHECK(slot->hasPublicKey);
}

TEST_CASE("export protect: with both off the pack stays format 2 and the player's slot stays empty") {
    Setup s(false, false);
    auto r = export_project(s.options("linux", true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK_FALSE(r->protect.active());
    CHECK_FALSE(r->to_json().contains("protect"));
    auto pack = PackReader::open(s.pack());
    REQUIRE(pack.ok());
    CHECK((*pack)->format_version() == 2);
    pack->reset();
    auto slot = read_player_slot(s.exe());
    REQUIRE(slot.ok());
    CHECK_FALSE(slot->hasPackKey);
    CHECK_FALSE(slot->hasPublicKey);
    CHECK(testing::read_all(s.exe()) == testing::fake_player_script());
}

TEST_CASE("export protect: a development export never encrypts or signs, whatever export.protect says") {
    Setup s(true, true, false);  // no keys in the environment: a dev export must not need them nor create any
    auto r = export_project(s.options("linux", false));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK_FALSE(r->protect.active());
    CHECK_FALSE(stdfs::exists(stdfs::path(s.vars["FACTORIA_HOME"]) / "keys"));
    CHECK(testing::read_all(s.exe()) == testing::fake_player_script());
}

TEST_CASE("export protect: the keys of a project that has none are created, reported and backed up in the next steps") {
    Setup s(true, true, false);
    auto r = export_project(s.options("linux", true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(r->protect.keysCreated.size() == 2);
    bool backup = false;
    for (const std::string& n : r->nextSteps) backup = backup || n.find(kProjectKeysBackupNote) != std::string::npos;
    CHECK(backup);
    // The second export finds them and creates nothing.
    auto again = export_project(s.options("linux", true));
    REQUIRE_MESSAGE(again.ok(), (again.ok() ? "" : again.error().to_string()));
    CHECK(again->protect.keysCreated.empty());
    CHECK(again->protect.keyId == r->protect.keyId);
}

TEST_CASE("export protect: CI keys from the environment need neither a key store nor the project's id") {
    Setup s(true, true, true, false);
    s.vars.erase("FACTORIA_HOME");
    auto r = export_project(s.options("linux", true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(r->protect.active());
    CHECK(r->protect.keysCreated.empty());
}

TEST_CASE(
    "export protect: a player without the slot is refused with the way to get one, and nothing is shipped unpatched") {
    Setup s(true, true);
    ExportOptions o = s.options("linux", true);
    testing::write_all(o.playerBinary, "#!/bin/sh\nexit 0\n");
    auto r = export_project(o);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("cannot put the game's keys into the player") != std::string::npos);
    CHECK_FALSE(r.error().hint.empty());
}

TEST_CASE("export protect: the next steps say when to code-sign, for each desktop platform") {
    Setup s(false, true);
    for (const char* platform : {"windows", "macos"}) {
        auto r = export_project(s.options(platform, true));
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        std::string all;
        for (const std::string& n : r->nextSteps) all += n + "\n";
        INFO(platform);
        CHECK(all.find(std::string(platform) == "windows" ? "Authenticode" : "Developer ID") != std::string::npos);
        CHECK(all.find("AFTER") != std::string::npos);
    }
}

TEST_CASE("export protect: the pack's index and blocks are checked, a flipped byte is Tampered") {
    Setup s(true, true);
    auto r = export_project(s.options("linux", true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    auto keys = load_project_keys(s.proj, s.env);
    REQUIRE(keys.ok());
    PackOpenOptions good;
    good.key = key_of(kKeyHex);
    good.trustedKeys.push_back(keys->signing.publicKey);
    good.requireSignature = true;
    std::string bytes = testing::read_all(s.pack());
    REQUIRE(bytes.size() > 400);

    std::string inIndex = bytes;
    inIndex[inIndex.size() - 100] = static_cast<char>(inIndex[inIndex.size() - 100] ^ 0x55);
    testing::write_all(s.tmp.sub("index.pak"), inIndex);
    auto a = PackReader::open(s.tmp.sub("index.pak"), good);
    REQUIRE_FALSE(a.ok());
    CHECK(pack_error_kind(a.error()) == PackErrorKind::Tampered);

    std::string inBlock = bytes;
    inBlock[200] = static_cast<char>(inBlock[200] ^ 0x55);
    testing::write_all(s.tmp.sub("block.pak"), inBlock);
    auto b = PackReader::open(s.tmp.sub("block.pak"), good);
    if (b.ok()) {
        bool failed = false;
        for (const std::string& f : (*b)->list("", true)) failed = failed || !(*b)->read(f).ok();
        CHECK(failed);  // a block is checked when it is read
    } else {
        CHECK(pack_error_kind(b.error()) == PackErrorKind::Tampered);
    }
}

TEST_CASE("export protect: a release of a project without an id says how to get on: sign off or the keys in the "
          "environment") {
    Setup s(false, std::nullopt, false, false);  // sign is on by default, no key in the environment, no id
    auto r = export_project(s.options("linux", true));
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("has no \"id\"") != std::string::npos);
    CHECK(r.error().hint.find("\"sign\": false") != std::string::npos);
    CHECK(r.error().hint.find("FACTORIA_PACK_SIGNING_SEED") != std::string::npos);
    CHECK(r.error().hint.find("FACTORIA_PACK_KEY") == std::string::npos);  // the pack key is not needed without encrypt
    // With encryption on, switching the signature off is not enough, and the hint does not offer it.
    Setup enc(true, std::nullopt, false, false);
    auto e = export_project(enc.options("linux", true));
    REQUIRE_FALSE(e.ok());
    CHECK(e.error().hint.find("\"sign\": false") == std::string::npos);
    CHECK(e.error().hint.find("FACTORIA_PACK_KEY") != std::string::npos);
}

// The folders fa::make_temp_dir("<prefix>") made in this process and left in the system's temp folder: their names are
// "<prefix>_<pid>_<n>", so a probe folder tells the base and the pid.
static std::size_t temp_dirs_of_this_process(const std::string& prefix) {
    auto probe = fs::make_temp_dir(prefix);
    REQUIRE(probe.ok());
    const stdfs::path base = probe->parent_path();
    const std::string name = probe->filename().string();  // <prefix>_<pid>_<n>
    const std::string mine = name.substr(0, name.rfind('_') + 1);
    std::error_code ec;
    stdfs::remove_all(*probe, ec);
    std::size_t count = 0;
    for (const auto& entry : stdfs::directory_iterator(base, ec))
        if (entry.path().filename().string().rfind(mine, 0) == 0) ++count;
    return count;
}

TEST_CASE(
    "export protect: the plain copy that measures the cost is not left in the published folder or the temp folder") {
    Setup s(true, true);
    const std::size_t before = temp_dirs_of_this_process("fa_export_plain");
    auto r = export_project(s.options("linux", true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(r->protect.plainMeasured);
    CHECK(temp_dirs_of_this_process("fa_export_plain") == before);
    for (const std::string& w : r->warnings) CHECK(w.find("could not be deleted") == std::string::npos);
    for (const auto& entry : stdfs::recursive_directory_iterator(r->outputDir))
        CHECK(entry.path().filename().string().find(".compare") == std::string::npos);
}

TEST_CASE("export protect: an iOS release warns that protection is for desktop and web only, with the default sign") {
    Setup s(false, std::nullopt);
    ExportOptions o = s.options("ios", true);
    const stdfs::path mobile = s.tmp.sub("download/mobile");
    for (const char* slice : {"iphoneos", "iphonesimulator"})
        testing::write_all(mobile / "ios" / slice / "libfactoria_player_main.a", "fake");
    o.mobileDir = mobile.string();
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    bool said = false;
    for (const std::string& w : r->warnings)
        said = said || (w.find("export.protect") != std::string::npos &&
                        w.find("desktop and web only in this version") != std::string::npos);
    CHECK(said);
    // A development export of the same project says nothing about it.
    ExportOptions dev = o;
    dev.release = false;
    auto d = export_project(dev);
    REQUIRE_MESSAGE(d.ok(), (d.ok() ? "" : d.error().to_string()));
    for (const std::string& w : d->warnings) CHECK(w.find("export.protect") == std::string::npos);
}
