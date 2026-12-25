// `--release` desktop exports with export.protect: the pack is encrypted and/or signed (format 3), the player's slot holds the
// keys, the report says what was done and what it costs. The keys come from an injected environment, never the real one.
#include <algorithm>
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
    // storage.encryptionSecret of the project (what project.create_storage_secret writes).
    // `allowInPack`: the export.secretScan.allow entry a release export that keeps the secret in the pack needs.
    void set_secret(const std::string& secret, bool allowInPack = false) const {
        const stdfs::path file = stdfs::path(proj) / "factoria.json";
        auto j = parse_json(testing::read_all(file), "factoria.json");
        REQUIRE(j.ok());
        (*j)["storage"]["encryptionSecret"] = secret;
        if (allowInPack)
            (*j)["export"]["secretScan"]["allow"] =
                Json::array({Json::object({{"path", "factoria.json"}, {"rule", "secret-assignment"}})});
        testing::write_all(file, j->dump(2));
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

namespace {
const char* kSecret = "d2c4a8f01b3e5a79c6d8e0f2a4b6c8d0e1f3a5b7c9d1e3f5a7b9c1d3e5f7a9b1";  // 64 hex characters
}

TEST_CASE("export protect: the storage secret leaves the pack for the player slot, and the project file keeps it") {
    Setup s(true, true);
    s.set_secret(kSecret);
    const std::string projectFileBefore = testing::read_all(stdfs::path(s.proj) / "factoria.json");
    auto r = export_project(s.options("linux", true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(r->protect.storageSecretInPlayer);
    CHECK(r->to_json()["protect"]["storageSecretInPlayer"] == true);

    // The pack's factoria.json is the project's without the secret (the rest of it is there and still loads).
    auto keys = load_project_keys(s.proj, s.env);
    REQUIRE(keys.ok());
    PackOpenOptions open;
    open.key = key_of(kKeyHex);
    open.trustedKeys.push_back(keys->signing.publicKey);
    open.requireSignature = true;
    auto pack = PackReader::open(s.pack(), open);
    REQUIRE_MESSAGE(pack.ok(), (pack.ok() ? "" : pack.error().message));
    auto shipped = (*pack)->read("factoria.json");
    REQUIRE(shipped.ok());
    const std::string text(shipped->begin(), shipped->end());
    CHECK(text.find("encryptionSecret") == std::string::npos);
    CHECK(text.find(kSecret) == std::string::npos);
    auto parsed = parse_json(text, "factoria.json");
    REQUIRE(parsed.ok());
    CHECK((*parsed)["name"] == "Pack Test");
    CHECK_FALSE(parsed->contains("storage"));  // the object held only the secret
    pack->reset();

    // The player slot has it (as a hash, here), masked: neither the player nor the pack holds the text.
    auto slot = read_player_slot(s.exe());
    REQUIRE(slot.ok());
    CHECK(slot->hasStorageSecret);
    CHECK(slot->storageSecretLength == 64);
    CHECK(slot->storageSecretSha256 == crypto::hex_encode(crypto::sha256(crypto::as_bytes(std::string(kSecret)))));
    CHECK(testing::read_all(s.exe()).find(kSecret) == std::string::npos);
    CHECK(testing::read_all(s.pack()).find(kSecret) == std::string::npos);

    // The project itself is untouched.
    CHECK(testing::read_all(stdfs::path(s.proj) / "factoria.json") == projectFileBefore);
}

TEST_CASE("export protect: only the storage secret's own finding is forgotten, another secret on the same line of a "
          "one-line factoria.json still stops a release export") {
    Setup s(true, true);
    s.set_secret(kSecret);
    const stdfs::path file = stdfs::path(s.proj) / "factoria.json";
    auto j = parse_json(testing::read_all(file), "factoria.json");
    REQUIRE(j.ok());
    (*j)["apiToken"] = "Zq8vK2mXp9LrT4wYb7NcH3sJd6FgA1eU";  // sorts before "storage": it is the first hit of its line
    testing::write_all(file, j->dump());                    // one line
    const std::string oneLine = testing::read_all(file);
    CHECK(std::count(oneLine.begin(), oneLine.end(), '\n') <= 1);
    auto r = export_project(s.options("linux", true));
    REQUIRE_FALSE(r.ok());
    const std::string message = r.error().to_string();
    CHECK(message.find("Zq8v") != std::string::npos);  // the other secret is reported (masked)
    CHECK(message.find("d2c4") == std::string::npos);  // the storage secret, which leaves the pack, is not
    // without the other secret the same one-line file exports
    j->erase("apiToken");
    testing::write_all(file, j->dump());
    auto ok = export_project(s.options("linux", true));
    CHECK_MESSAGE(ok.ok(), (ok.ok() ? "" : ok.error().to_string()));
}

TEST_CASE(
    "export protect: another secret with the same masked excerpt as the storage secret is not forgotten with it") {
    Setup s(true, true);
    s.set_secret(kSecret);
    const stdfs::path file = stdfs::path(s.proj) / "factoria.json";
    auto j = parse_json(testing::read_all(file), "factoria.json");
    REQUIRE(j.ok());
    std::string twin = kSecret;  // same first four characters and length, so the same masked excerpt
    twin.back() = twin.back() == 'a' ? 'b' : 'a';
    REQUIRE(twin != kSecret);
    (*j)["apiToken"] = twin;
    testing::write_all(file, j->dump());  // one line: both findings are on it
    auto r = export_project(s.options("linux", true));
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().to_string().find("factoria.json") != std::string::npos);  // the twin is reported (masked)
    j->erase("apiToken");
    testing::write_all(file, j->dump());
    auto ok = export_project(s.options("linux", true));
    CHECK_MESSAGE(ok.ok(), (ok.ok() ? "" : ok.error().to_string()));
}

TEST_CASE("export protect: other storage settings stay in the pack's factoria.json; no protection and no release keep "
          "the secret") {
    // Release with protection off: nothing goes into the slot, so the secret stays where the player looks for it.
    {
        Setup s(false, false);
        s.set_secret(kSecret, true);  // the scan stops a release export that ships the secret, unless it is accepted
        auto r = export_project(s.options("linux", true));
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        CHECK_FALSE(r->protect.storageSecretInPlayer);
        auto pack = PackReader::open(s.pack());
        REQUIRE(pack.ok());
        auto shipped = (*pack)->read("factoria.json");
        REQUIRE(shipped.ok());
        CHECK(std::string(shipped->begin(), shipped->end()).find(kSecret) != std::string::npos);
        pack->reset();
        auto slot = read_player_slot(s.exe());
        REQUIRE(slot.ok());
        CHECK_FALSE(slot->hasStorageSecret);
    }
    // A development export: no slot patch, the loose factoria.json keeps the secret.
    {
        Setup s(true, true, false);
        s.set_secret(kSecret);
        auto r = export_project(s.options("linux", false));
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        CHECK_FALSE(r->protect.storageSecretInPlayer);
        CHECK(testing::read_all(s.tmp.sub("out/pack-test-linux/game/factoria.json")).find(kSecret) !=
              std::string::npos);
        auto slot = read_player_slot(s.exe());
        REQUIRE(slot.ok());
        CHECK_FALSE(slot->hasStorageSecret);
    }
}

TEST_CASE("export protect: a storage secret the slot cannot hold is an export error with the limit and the way out") {
    Setup s(true, true);
    s.set_secret(std::string(129, 'k'));
    auto opts = s.options("linux", true);
    auto r = export_project(opts);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("storage/encryptionSecret") != std::string::npos);
    CHECK(r.error().message.find("129") != std::string::npos);
    CHECK(r.error().message.find("128") != std::string::npos);
    CHECK(r.error().hint.find("create_storage_secret") != std::string::npos);
    CHECK(r.error().hint.find("old one") != std::string::npos);    // what a new secret does to the old saves
    CHECK_FALSE(stdfs::exists(s.tmp.sub("out/pack-test-linux")));  // nothing was written
    CHECK(r.error().message.find(std::string(129, 'k')) == std::string::npos);  // never the secret itself

    // The longest one that fits exports; a development export has no limit (no slot).
    s.set_secret(std::string(128, 'k'));
    CHECK(export_project(opts).ok());
    s.set_secret(std::string(129, 'k'));
    CHECK(export_project(s.options("linux", false)).ok());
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

namespace {

// A project with a Steam plugin built for linux (the files are stand-ins) and `steam` as its export.steam.
void add_steam_plugin(const Setup& s, const Json& steam, bool built = true) {
    const stdfs::path plugin = stdfs::path(s.proj) / "plugins" / "steam";
    testing::write_all(plugin / "src" / "plugin.cpp", "// source");
    if (built) testing::write_all(plugin / "linux" / "libsteam.so", "so");
    const stdfs::path file = stdfs::path(s.proj) / "factoria.json";
    auto j = parse_json(testing::read_all(file), "factoria.json");
    REQUIRE(j.ok());
    (*j)["plugins"] = Json::parse(R"({"steam": {"path": "plugins/steam", "platforms": ["linux"]}})");
    if (!steam.is_null()) (*j)["export"]["steam"] = steam;
    testing::write_all(file, j->dump(2));
}

// The export.steam of the factoria.json the export staged for the pack (null when it staged none).
Json staged_steam(const Setup& s) {
    const stdfs::path file = stdfs::path(s.proj) / ".factoria" / "export-cache" / "linux" / "factoria.json";
    if (!stdfs::exists(file)) return Json();
    auto j = parse_json(testing::read_all(file), "factoria.json");
    REQUIRE(j.ok());
    return j->contains("export") && (*j)["export"].contains("steam") ? (*j)["export"]["steam"] : Json();
}

bool has_warning(const ExportReport& r, const std::string& text) {
    for (const std::string& w : r.warnings)
        if (w.find(text) != std::string::npos) return true;
    return false;
}

}  // namespace

TEST_CASE("export steam: a release export with the plugin and an app id writes requireSteam true and the app id into "
          "the pack") {
    Setup s(false, false);
    add_steam_plugin(s, Json::parse(R"({"appId": 480})"));
    auto r = export_project(s.options("linux", true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const Json steam = staged_steam(s);
    REQUIRE(steam.is_object());
    CHECK(steam["requireSteam"] == true);
    CHECK(steam["appId"] == 480);
    CHECK_FALSE(has_warning(*r, "requireSteam not applied"));
    // The pack carries that file; no steam_appid.txt (it would turn the restart off).
    auto pack = PackReader::open(s.pack(), PackOpenOptions{});
    REQUIRE_MESSAGE(pack.ok(), (pack.ok() ? "" : pack.error().message));
    auto shipped = (*pack)->read("factoria.json");
    REQUIRE(shipped.ok());
    auto parsed = parse_json(std::string(shipped->begin(), shipped->end()), "factoria.json");
    REQUIRE(parsed.ok());
    CHECK((*parsed)["export"]["steam"]["requireSteam"] == true);
    CHECK_FALSE((*pack)->contains("steam_appid.txt"));
    pack->reset();
    CHECK_FALSE(stdfs::exists(stdfs::path(s.tmp.sub("out/pack-test-linux")) / "steam_appid.txt"));
}

TEST_CASE("export steam: a development export and an explicit false write requireSteam false, the app id stays") {
    Setup s(false, false);
    add_steam_plugin(s, Json::parse(R"({"appId": 480})"));
    auto dev = export_project(s.options("linux", false));
    REQUIRE_MESSAGE(dev.ok(), (dev.ok() ? "" : dev.error().to_string()));
    Json steam = staged_steam(s);
    REQUIRE(steam.is_object());
    CHECK(steam["requireSteam"] == false);
    CHECK(steam["appId"] == 480);

    Setup off(false, false);
    add_steam_plugin(off, Json::parse(R"({"appId": 480, "requireSteam": false})"));
    auto r = export_project(off.options("linux", true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    steam = staged_steam(off);
    REQUIRE(steam.is_object());
    CHECK(steam["requireSteam"] == false);
    CHECK(steam["appId"] == 480);
}

TEST_CASE("export steam: the default without an app id warns and writes requireSteam false; an explicit true is an "
          "error") {
    Setup s(false, false);
    add_steam_plugin(s, Json());
    auto r = export_project(s.options("linux", true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(has_warning(*r, "requireSteam not applied: no export.steam.appId"));
    const Json steam = staged_steam(s);
    REQUIRE(steam.is_object());
    CHECK(steam["requireSteam"] == false);
    CHECK_FALSE(steam.contains("appId"));

    Setup bad(false, false);
    add_steam_plugin(bad, Json::parse(R"({"requireSteam": true})"));
    auto e = export_project(bad.options("linux", true));
    REQUIRE_FALSE(e.ok());
    CHECK(e.error().message.find("/export/steam/requireSteam") != std::string::npos);
    CHECK(e.error().hint.find("store.steampowered.com/app/") != std::string::npos);
}

TEST_CASE("export steam: a pack without the plugin never requires Steam, and writes nothing about it") {
    Setup none(false, false);
    // An app id with no Steam plugin in the project: nothing to enforce.
    {
        const stdfs::path file = stdfs::path(none.proj) / "factoria.json";
        auto j = parse_json(testing::read_all(file), "factoria.json");
        REQUIRE(j.ok());
        (*j)["export"]["steam"] = Json::parse(R"({"appId": 480})");
        testing::write_all(file, j->dump(2));
    }
    auto r = export_project(none.options("linux", true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(staged_steam(none).is_null());
    CHECK_FALSE(has_warning(*r, "requireSteam not applied"));

    // The plugin is declared but its build is missing and allowMissingPlugins leaves it out: it ships nothing.
    Setup left(false, false);
    add_steam_plugin(left, Json::parse(R"({"appId": 480})"), false);
    ExportOptions o = left.options("linux", true);
    o.allowMissingPlugins = true;
    auto l = export_project(o);
    REQUIRE_MESSAGE(l.ok(), (l.ok() ? "" : l.error().to_string()));
    CHECK(staged_steam(left).is_null());
    CHECK_FALSE(has_warning(*l, "requireSteam not applied"));
}

TEST_CASE("export: a game with a predicted prefab turns network.prediction on in the pack, and false wins") {
    const auto shipped = [](const Setup& s) {
        auto r = export_project(s.options("linux", false));
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        auto j = parse_json(testing::read_all(s.tmp.sub("out/pack-test-linux/game/factoria.json")), "factoria.json");
        REQUIRE(j.ok());
        return j->value("network", Json::object());
    };
    const auto add_rider = [](const Setup& s, bool predict) {
        testing::write_all(s.proj + "/prefabs/rider.prefab.json",
                           std::string(R"({"format":"factoria.prefab/1","entity":{"name":"rider","components":{)"
                                       R"("Transform":{},"Networked":{"predict":)") +
                               (predict ? "true" : "false") + "}}}}");
    };
    {
        Setup s(false, false);
        add_rider(s, false);
        CHECK_FALSE(shipped(s).contains("prediction"));
    }
    {
        Setup s(false, false);
        add_rider(s, true);
        CHECK(shipped(s).value("prediction", Json()) == true);
        // The project's own file is not changed.
        CHECK(testing::read_all(stdfs::path(s.proj) / "factoria.json").find("prediction") == std::string::npos);
    }
    {
        Setup s(false, false);
        add_rider(s, true);
        const stdfs::path file = stdfs::path(s.proj) / "factoria.json";
        auto j = parse_json(testing::read_all(file), "factoria.json");
        REQUIRE(j.ok());
        (*j)["network"]["prediction"] = false;
        testing::write_all(file, j->dump(2));
        CHECK(shipped(s).value("prediction", Json()) == false);
    }
}
