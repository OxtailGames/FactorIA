// The compiled-in release keys and verify_release_manifest (tools/common/src/release_keys.cpp). The pairs the tests sign with are
// made here: the private halves of the release keys exist only in the maintainers' hands.
#include <doctest.h>

#include <array>
#include <string>

#include "fa/core/crypto.h"
#include "fa/tooling/crypto_sign.h"
#include "fa/tooling/release_keys.h"
#include "fa_test_paths.h"  // FA_REPO_ROOT
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const std::string kHashA(64, 'a');
const std::string kHashB = "0123456789abcdef0123456789ABCDEF0123456789abcdef0123456789abcdef";

Ed25519KeyPair test_pair(std::uint8_t fill) {
    crypto::Ed25519Seed seed{};
    seed.fill(fill);
    return ed25519_keypair_from_seed(seed);
}

std::string sig_of(const Ed25519KeyPair& pair, const std::string& sums) {
    const crypto::Ed25519Signature s = ed25519_sign(pair, crypto::as_bytes(sums));
    const crypto::Bytes file = crypto::encode_signature_file(crypto::key_id_of(pair.publicKey), s);
    return std::string(file.begin(), file.end());
}

Result<ReleaseManifest> verify_with(const Ed25519KeyPair& pair, const std::string& sums, const std::string& sig) {
    const std::array<crypto::Ed25519PublicKey, 1> keys = {pair.publicKey};
    return verify_release_manifest_with(keys, crypto::as_bytes(sums), crypto::as_bytes(sig));
}

const std::string kSums = kHashA + "  FactorIA-linux-x64.tar.gz\n" + kHashB + "  FactorIA-windows-x64.zip\n";

}  // namespace

TEST_CASE("release keys: the compiled-in ids belong to their keys, and the docs print the current one") {
    const auto infos = release_key_infos();
    const auto keys = release_public_keys();
    REQUIRE(infos.size() == 2);
    REQUIRE(keys.size() == infos.size());
    CHECK(infos[0].role == "current");
    CHECK(infos[1].role == "next");
    CHECK(keys[0] != keys[1]);
    for (std::size_t i = 0; i < infos.size(); ++i) {
        CAPTURE(infos[i].name);
        CHECK(crypto::hex_encode(keys[i]) == infos[i].publicKeyHex);
        CHECK(crypto::hex_encode(crypto::key_id_of(keys[i])) == infos[i].keyIdHex);
        // A key that is not the zero or a small-order point: verification of anything must fail, not be refused for the key.
        crypto::Ed25519Signature none{};
        CHECK(crypto::ed25519_check(keys[i], crypto::as_bytes(std::string("x")), none) !=
              crypto::VerifyStatus::PublicKeyInvalid);
    }
    const std::string docs = testing::read_all(stdfs::path(FA_REPO_ROOT) / "docs" / "GETTING_STARTED.md");
    CHECK(docs.find(std::string(infos[0].publicKeyHex)) != std::string::npos);
    CHECK(docs.find(std::string(infos[0].keyIdHex)) != std::string::npos);
}

TEST_CASE("release manifest: a signed list is read, with the key that signed it") {
    const Ed25519KeyPair pair = test_pair(7);
    auto m = verify_with(pair, kSums, sig_of(pair, kSums));
    REQUIRE(m.ok());
    REQUIRE(m->sha256.size() == 2);
    CHECK(m->sha256.at("FactorIA-linux-x64.tar.gz") == kHashA);
    CHECK(m->sha256.at("FactorIA-windows-x64.zip") ==
          "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef");
    CHECK(m->keyId == crypto::hex_encode(crypto::key_id_of(pair.publicKey)));
    CHECK(m->keyName.empty());  // not a compiled-in key

    SUBCASE("a list without the final newline is the same list") {
        const std::string noEnd = kSums.substr(0, kSums.size() - 1);
        CHECK(verify_with(pair, noEnd, sig_of(pair, noEnd)).ok());
    }
}

TEST_CASE("release manifest: the compiled-in keys refuse a signature of another key, and name the id") {
    const Ed25519KeyPair pair = test_pair(7);
    auto m = verify_release_manifest(crypto::as_bytes(kSums), crypto::as_bytes(sig_of(pair, kSums)));
    REQUIRE_FALSE(m.ok());
    CHECK(m.error().message.find("none of the 2 trusted keys") != std::string::npos);
    CHECK(m.error().message.find(crypto::hex_encode(crypto::key_id_of(pair.publicKey))) != std::string::npos);
    CHECK_FALSE(m.error().hint.empty());
}

TEST_CASE("release manifest: a changed list or a changed signature fails, and nothing is returned") {
    const Ed25519KeyPair pair = test_pair(7);
    const std::string sig = sig_of(pair, kSums);

    SUBCASE("tampered sums: one flipped bit anywhere") {
        for (std::size_t i = 0; i < kSums.size(); ++i) {
            std::string bad = kSums;
            bad[i] = char(bad[i] ^ 1);
            CHECK_FALSE(verify_with(pair, bad, sig).ok());
        }
    }
    SUBCASE("tampered signature: one flipped bit anywhere") {
        for (std::size_t i = 0; i < sig.size(); ++i) {
            std::string bad = sig;
            bad[i] = char(bad[i] ^ 1);
            CHECK_FALSE(verify_with(pair, kSums, bad).ok());
        }
    }
    SUBCASE("an added line") { CHECK_FALSE(verify_with(pair, kSums + kHashA + "  extra.zip\n", sig).ok()); }
    SUBCASE("not a signature file, truncated, with bytes after the end") {
        CHECK_FALSE(verify_with(pair, kSums, "nope").ok());
        CHECK_FALSE(verify_with(pair, kSums, sig.substr(0, 40)).ok());
        CHECK_FALSE(verify_with(pair, kSums, sig + "x").ok());
        CHECK_FALSE(verify_with(pair, kSums, "").ok());
    }
    SUBCASE("another key") {
        const Ed25519KeyPair other = test_pair(9);
        auto m = verify_with(other, kSums, sig);
        REQUIRE_FALSE(m.ok());
        CHECK(m.error().message.find("trusted keys") != std::string::npos);
    }
}

TEST_CASE("release manifest: a signed list with a bad line is refused with its line number") {
    const Ed25519KeyPair pair = test_pair(7);
    auto bad_line = [&](const std::string& sums) {
        auto m = verify_with(pair, sums, sig_of(pair, sums));  // signed on purpose: only the list is wrong
        REQUIRE_FALSE(m.ok());
        return m.error().message;
    };
    auto mentions = [](const std::string& msg, const char* what) { return msg.find(what) != std::string::npos; };

    CHECK(mentions(bad_line(""), "empty"));
    CHECK(mentions(bad_line(kHashA + "  a.zip\n\n" + kHashA + "  b.zip\n"), "line 2: the line is blank"));
    CHECK(mentions(bad_line(kHashA + "  a.zip\r\n"), "carriage return"));
    CHECK(mentions(bad_line(kHashA.substr(1) + "  a.zip\n"), "line 1"));  // 63 characters
    CHECK(mentions(bad_line(std::string(63, 'a') + "g  a.zip\n"), "not a SHA-256"));
    CHECK(mentions(bad_line(kHashA + " a.zip\n"), "two spaces"));   // one space
    CHECK(mentions(bad_line(kHashA + " *a.zip\n"), "two spaces"));  // the binary mark
    CHECK(mentions(bad_line(kHashA + "  \n"), "line 1"));           // no name
    CHECK(mentions(bad_line(kHashA + "  dir/a.zip\n"), "folder"));
    CHECK(mentions(bad_line(kHashA + "  dir\\a.zip\n"), "folder"));
    CHECK(mentions(bad_line(kHashA + "  ../a.zip\n"), "'..'"));
    CHECK(mentions(bad_line(kHashA + "  ..\n"), "'..'"));
    CHECK(mentions(bad_line(kHashA + "  a..zip\n"), "'..'"));
    CHECK(mentions(bad_line(kHashA + "  C:a.zip\n"), "':'"));
    CHECK(mentions(bad_line(kHashA + "  a\tb.zip\n"), "control"));
    CHECK(mentions(bad_line(kHashA + "   a.zip\n"), "space"));
    CHECK(mentions(bad_line(kHashA + "  a.zip\n" + kHashB + "  a.zip\n"), "line 2"));  // duplicate
    CHECK(mentions(bad_line(kHashA + "  A.zip\n" + kHashB + "  a.ZIP\n"), "twice"));   // duplicate up to case
}

TEST_CASE("release manifest: a list is read as it is, up to its limits") {
    CHECK(parse_sha256sums(kHashA + "  a.zip\n" + kHashB + "  b.zip\n").ok());
    std::string big;
    for (int i = 0; i < 4096; ++i) big += kHashA + "  f" + std::to_string(i) + ".zip\n";
    CHECK(parse_sha256sums(big).ok());
    big += kHashA + "  last.zip\n";
    auto r = parse_sha256sums(big);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("4096") != std::string::npos);
}

TEST_CASE("release manifest: check_release_file compares a download with the signed entry") {
    const std::string pkg = "the package bytes";
    const std::string hash = crypto::hex_encode(crypto::sha256(crypto::as_bytes(pkg)));
    ReleaseManifest m;
    m.sha256["FactorIA-linux-x64.tar.gz"] = hash;
    CHECK(check_release_file(m, "FactorIA-linux-x64.tar.gz", crypto::as_bytes(pkg)).ok());

    auto changed = check_release_file(m, "FactorIA-linux-x64.tar.gz", crypto::as_bytes(pkg + "!"));
    REQUIRE_FALSE(changed.ok());
    CHECK(changed.error().message.find("does not match") != std::string::npos);

    auto unlisted = check_release_file(m, "FactorIA-windows-x64.zip", crypto::as_bytes(pkg));
    REQUIRE_FALSE(unlisted.ok());
    CHECK(unlisted.error().message.find("no entry") != std::string::npos);
}

TEST_CASE("release era: 0.40.0 and newer are signed, older are not, and what does not parse is never relaxed") {
    CHECK(release_era("v0.39.9") == ReleaseEra::Unsigned);
    CHECK(release_era("v0.1.0") == ReleaseEra::Unsigned);
    CHECK(release_era("0.39.0") == ReleaseEra::Unsigned);
    CHECK(release_era("v0.40.0") == ReleaseEra::Signed);
    CHECK(release_era("v0.40.1") == ReleaseEra::Signed);
    CHECK(release_era("v0.100.0") == ReleaseEra::Signed);
    CHECK(release_era("v1.0.0") == ReleaseEra::Signed);
    CHECK(release_era("v0.40.0-rc1") == ReleaseEra::Unknown);
    CHECK(release_era("v0.40") == ReleaseEra::Unknown);
    CHECK(release_era("latest") == ReleaseEra::Unknown);
    CHECK(release_era("") == ReleaseEra::Unknown);
    CHECK(release_era("v") == ReleaseEra::Unknown);
    CHECK(release_era("v0.39.9.1") == ReleaseEra::Unknown);
    CHECK(release_era("v0.39.x") == ReleaseEra::Unknown);
    CHECK(release_era("v0.39.9999999") == ReleaseEra::Unknown);
}

TEST_CASE("release manifest: RELEASE_VERSION must be signed and equal the tag that was asked for") {
    const std::string file = "v0.40.0\n";
    ReleaseManifest m;
    m.sha256["RELEASE_VERSION"] = crypto::hex_encode(crypto::sha256(crypto::as_bytes(file)));

    auto ok = check_release_version(m, crypto::as_bytes(file), "v0.40.0");
    REQUIRE(ok.ok());
    CHECK(*ok == "v0.40.0");

    // The files of another release served under this tag.
    auto replay = check_release_version(m, crypto::as_bytes(file), "v0.41.0");
    REQUIRE_FALSE(replay.ok());
    CHECK(replay.error().message.find("v0.41.0") != std::string::npos);

    // A file the signed list does not match.
    const std::string other = "v0.41.0\n";
    CHECK_FALSE(check_release_version(m, crypto::as_bytes(other), "v0.41.0").ok());

    // A list that does not name it.
    ReleaseManifest none;
    none.sha256["x"] = m.sha256["RELEASE_VERSION"];
    auto unlisted = check_release_version(none, crypto::as_bytes(file), "v0.40.0");
    REQUIRE_FALSE(unlisted.ok());
    CHECK(unlisted.error().message.find("no entry") != std::string::npos);

    // More than one tag's worth of bytes.
    const std::string big(200, 'v');
    ReleaseManifest bm;
    bm.sha256["RELEASE_VERSION"] = crypto::hex_encode(crypto::sha256(crypto::as_bytes(big)));
    CHECK_FALSE(check_release_version(bm, crypto::as_bytes(big), big).ok());
}
