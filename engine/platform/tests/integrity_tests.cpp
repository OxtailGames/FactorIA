// fa_platform's game.integrity(): the report of this very test program, with and without a mounted signed pack.
#include <doctest.h>

#include <chrono>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <string>
#include <thread>

#include "fa/core/crypto.h"
#include "fa/core/detail/ed25519_internal.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/pack.h"
#include "fa/platform/integrity.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

crypto::Ed25519Seed seed() {
    crypto::Ed25519Seed s;
    for (std::size_t i = 0; i < s.size(); ++i) s[i] = std::uint8_t(3 + 5 * i);
    return s;
}

// Writes a signed pack that records `hash` for the running executable's file name, mounts it, and unmounts it again at the end.
struct MountedSignedPack {
    stdfs::path dir;
    explicit MountedSignedPack(const std::string& hash) : dir(fs::make_temp_dir("fa_test_integrity_platform").value()) {
        const std::string name = fs::path_to_utf8(running_executable_path().filename());
        PackWriter w;
        w.set_flags(kPackFlagRelease);
        const std::string json = "{}";
        REQUIRE(w.add_bytes("factoria.json", std::vector<std::uint8_t>(json.begin(), json.end())).ok());
        const std::string hashes = serialize_player_hashes({{name.empty() ? "x" : name, hash}});
        REQUIRE(w.add_bytes(kPlayerHashFile, std::vector<std::uint8_t>(hashes.begin(), hashes.end())).ok());
        const auto s = seed();
        const auto pub = crypto::detail::ed25519_public_from_seed(s);
        w.set_signer([s, pub](std::span<const std::uint8_t> message) {
            return Result<std::vector<std::uint8_t>>(crypto::encode_signature_file(
                crypto::key_id_of(pub), crypto::detail::ed25519_sign_with_seed(s, message)));
        });
        REQUIRE(w.write(dir / "game.pak").ok());
        PackOpenOptions o;
        o.trustedKeys = {pub};
        o.requireSignature = true;
        REQUIRE(fs::mount_pack(dir / "game.pak", o).ok());
    }
    ~MountedSignedPack() {
        fs::unmount_pack();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
};

}  // namespace

TEST_CASE("integrity: a program with no pack reports a development run") {
    REQUIRE(fs::mounted_pack() == nullptr);
    const IntegrityReport r = integrity_report();
    CHECK_FALSE(r.pack.present);
    CHECK((r.executable.checkedBy == "system" || r.executable.checkedBy == "none"));
    // "none" is never ok; with no pack there is no hash to fall back on, so "hash" cannot answer.
    if (r.executable.checkedBy == "none") CHECK_FALSE(r.executable.ok);
    CHECK_FALSE(r.executable.detail.empty());
    CHECK_FALSE(r.installer.has_value());  // Android only
}

TEST_CASE("integrity: the JSON the script gets") {
    const Json j = integrity_to_json(integrity_report(), 7, 1.5);
    REQUIRE(j.is_object());
    CHECK(j["pack"]["present"] == false);
    CHECK(j["pack"]["signed"] == false);
    CHECK_FALSE(j["pack"].contains("keyId"));
    CHECK(j["executable"]["checkedBy"].is_string());
    CHECK(j["executable"]["ok"].is_boolean());
    CHECK(j["executable"]["detail"].is_string());
    CHECK(j["executable"]["signer"].is_string());  // "" when the program is not signed or the platform does not say
    CHECK(j["executable"]["signerSha256"].is_string());  // "" except on Windows, 64 lower-case hex characters there
    CHECK(j["checkedAt"]["frame"] == 7);
    CHECK(j["checkedAt"]["time"] == 1.5);
    CHECK_FALSE(j.contains("installer"));
}

TEST_CASE("integrity: the signer fields carry what the report holds") {
    IntegrityReport r;
    r.executable.checkedBy = "system";
    r.executable.ok = true;
    r.executable.signer = "Example Studio";
    r.executable.signerSha256 = std::string(64, 'a');
    const Json j = integrity_to_json(r, 0, 0);
    CHECK(j["executable"]["signer"] == "Example Studio");
    CHECK(j["executable"]["signerSha256"] == std::string(64, 'a'));
    const Json empty = integrity_to_json(IntegrityReport{}, 0, 0);
    CHECK(empty["executable"]["signer"] == "");
    CHECK(empty["executable"]["signerSha256"] == "");
}

TEST_CASE("integrity: the executable is judged by the signed pack's hash where the system has no verdict") {
    const stdfs::path exe = running_executable_path();
    if (exe.empty()) return;  // the web and Android have no file to hash
    auto hash = sha256_file_hex(exe);
    REQUIRE(hash.ok());
    {
        MountedSignedPack mounted(hash.value());
        const IntegrityReport r = integrity_report();
        CHECK(r.pack.present);
        CHECK(r.pack.signatureVerified);
        CHECK(r.pack.keyId.size() == 16);
        // macOS and Windows answer for a signed program themselves; Linux (and an unsigned program) uses the hash.
        if (r.executable.checkedBy == "hash")
            CHECK(r.executable.ok);
        else
            CHECK(r.executable.checkedBy == "system");
        CHECK(integrity_to_json(r, 0, 0)["pack"]["keyId"] == r.pack.keyId);
    }
    {
        MountedSignedPack mounted(std::string(64, '0'));  // a hash the executable does not have
        const IntegrityReport r = integrity_report();
        if (r.executable.checkedBy == "hash") {
            CHECK_FALSE(r.executable.ok);
        }
    }
    CHECK_FALSE(integrity_report().pack.present);  // the cache follows the mounted pack
}

TEST_CASE("sample_clocks: three clocks that move forward together") {
    const ClockSample a = sample_clocks();
    std::this_thread::sleep_for(std::chrono::milliseconds(30));
    const ClockSample b = sample_clocks();
    CHECK(b.steady >= a.steady);
    CHECK(b.wall > 1.0e9);  // seconds since 1970
    if (a.platform >= 0) {  // a platform with a second clock: it moves with the steady one (to a few ms, not equal)
        CHECK(b.platform >= a.platform);
        CHECK(std::abs((b.platform - a.platform) - (b.steady - a.steady)) < 5.0);  // loose: a loaded CI VM
    }
}
