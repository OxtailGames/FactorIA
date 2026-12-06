// game.integrity()'s portable part (fa/core/integrity.h): what a mounted pack reports about itself (plain, encrypted, signed,
// signature verified or not), the player-hash entry a signed export writes, and the decision about the executable ("system",
// "hash", "none") including a copy of a fake player that is changed by one byte.
#include <doctest.h>

#include <cstdint>
#include <filesystem>
#include <fstream>
#include <string>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/detail/ed25519_internal.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/integrity.h"
#include "fa/core/pack.h"

using namespace fa;
namespace stdfs = std::filesystem;
using Bytes = std::vector<std::uint8_t>;

namespace {

struct Scratch {
    stdfs::path dir;
    Scratch() : dir(fs::make_temp_dir("fa_test_integrity").value()) {}
    ~Scratch() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
};

crypto::Key test_key() {
    crypto::Key k;
    for (std::size_t i = 0; i < k.size(); ++i) k[i] = std::uint8_t(5 + 3 * i);
    return k;
}
crypto::Ed25519Seed test_seed(std::uint8_t first) {
    crypto::Ed25519Seed s;
    for (std::size_t i = 0; i < s.size(); ++i) s[i] = std::uint8_t(first + 7 * i);
    return s;
}
crypto::Ed25519PublicKey public_of(std::uint8_t first) {
    return crypto::detail::ed25519_public_from_seed(test_seed(first));
}

Bytes bytes_of(const std::string& s) { return Bytes(s.begin(), s.end()); }

// A pack of two files (the player-hash entry when `hashes` is not empty, the signing-certificate entry when `certs` is not),
// opened with the given options.
std::shared_ptr<const PackReader> make_pack(bool encrypt, bool sign, const std::map<std::string, std::string>& hashes,
                                            const PackOpenOptions& open, const std::vector<std::string>& certs = {}) {
    PackWriter w;
    w.set_flags(kPackFlagRelease);
    REQUIRE(w.add_bytes("factoria.json", bytes_of("{}")).ok());
    REQUIRE(w.add_bytes("scenes/a.scene.json", bytes_of("{\"entities\":[]}")).ok());
    if (!hashes.empty()) {
        const std::string text = serialize_player_hashes(hashes);
        REQUIRE(w.add_bytes(kPlayerHashFile, bytes_of(text)).ok());
    }
    if (!certs.empty()) REQUIRE(w.add_bytes(kSigningCertFile, bytes_of(serialize_signing_certs(certs))).ok());
    if (encrypt) w.set_encryption(test_key());
    if (sign)
        w.set_signer([](std::span<const std::uint8_t> message) -> Result<Bytes> {
            return crypto::encode_signature_file(crypto::key_id_of(public_of(1)),
                                                 crypto::detail::ed25519_sign_with_seed(test_seed(1), message));
        });
    Scratch s;
    const stdfs::path file = s.dir / "game.pak";
    REQUIRE(w.write(file).ok());
    std::ifstream in(file, std::ios::binary);
    Bytes data((std::istreambuf_iterator<char>(in)), {});
    auto opened = PackReader::open_memory(std::move(data), "game.pak", open);
    REQUIRE(opened.ok());
    return opened.value();
}

PackOpenOptions trusting(std::uint8_t seed, bool encrypted) {
    PackOpenOptions o;
    o.trustedKeys = {public_of(seed)};
    if (encrypted) o.key = test_key();
    return o;
}

const std::string kHashA(64, 'a');

}  // namespace

TEST_CASE("integrity: the player-hash entry round-trips and rejects what is not a SHA-256") {
    const std::map<std::string, std::string> files{{"mygame", kHashA}, {"mygame-gl", std::string(64, '0')}};
    auto back = parse_player_hashes(serialize_player_hashes(files));
    REQUIRE(back.ok());
    CHECK(back.value() == files);
    CHECK_FALSE(parse_player_hashes("not json").ok());
    CHECK_FALSE(parse_player_hashes("{\"version\":2,\"files\":{}}").ok());
    CHECK_FALSE(parse_player_hashes("{\"version\":1}").ok());
    auto bad = parse_player_hashes("{\"version\":1,\"files\":{\"mygame\":\"ABC\"}}");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("mygame") != std::string::npos);
    CHECK_FALSE(
        parse_player_hashes("{\"version\":1,\"files\":{\"x\":\"" + std::string(64, 'A') + "\"}}").ok());  // upper case
}

TEST_CASE("integrity: pack_integrity says what the mount saw") {
    SUBCASE("no pack mounted: a development run") {
        const PackIntegrity p = pack_integrity(nullptr);
        CHECK_FALSE(p.present);
        CHECK_FALSE(p.isSigned);
        CHECK(p.keyId.empty());
        CHECK_FALSE(p.playerHashesNote.empty());
    }
    SUBCASE("a plain release pack") {
        auto pack = make_pack(false, false, {}, {});
        const PackIntegrity p = pack_integrity(pack.get());
        CHECK(p.present);
        CHECK(p.release);
        CHECK_FALSE(p.encrypted);
        CHECK_FALSE(p.isSigned);
        CHECK_FALSE(p.signatureVerified);
        CHECK(p.keyId.empty());
        CHECK(p.playerHashes.empty());
    }
    SUBCASE("encrypted only") {
        PackOpenOptions o;
        o.key = test_key();
        auto pack = make_pack(true, false, {{"mygame", kHashA}}, o);
        const PackIntegrity p = pack_integrity(pack.get());
        CHECK(p.encrypted);
        CHECK_FALSE(p.isSigned);
        CHECK(p.playerHashes.empty());  // an unsigned pack's hashes prove nothing: they are not read
    }
    SUBCASE("signed and verified, with its player hashes") {
        auto pack = make_pack(false, true, {{"mygame", kHashA}}, trusting(1, false));
        const PackIntegrity p = pack_integrity(pack.get());
        CHECK(p.isSigned);
        CHECK(p.signatureVerified);
        CHECK(p.keyId == crypto::hex_encode(crypto::key_id_of(public_of(1))));
        CHECK(p.keyId.size() == 16);
        REQUIRE(p.playerHashes.size() == 1);
        CHECK(p.playerHashes.at("mygame") == kHashA);
    }
    SUBCASE("signed and encrypted") {
        auto pack = make_pack(true, true, {{"mygame", kHashA}}, trusting(1, true));
        const PackIntegrity p = pack_integrity(pack.get());
        CHECK(p.encrypted);
        CHECK(p.signatureVerified);
        CHECK(p.playerHashes.size() == 1);
    }
    SUBCASE("signed, but this player trusts no key: not verified, no hashes") {
        auto pack = make_pack(false, true, {{"mygame", kHashA}}, {});
        const PackIntegrity p = pack_integrity(pack.get());
        CHECK(p.isSigned);
        CHECK_FALSE(p.signatureVerified);
        CHECK(p.keyId.empty());
        CHECK(p.playerHashes.empty());
        CHECK_FALSE(p.playerHashesNote.empty());
    }
    SUBCASE("signed without a player-hash entry (an export before 0.43)") {
        auto pack = make_pack(false, true, {}, trusting(1, false));
        const PackIntegrity p = pack_integrity(pack.get());
        CHECK(p.signatureVerified);
        CHECK(p.playerHashes.empty());
        CHECK(p.playerHashesNote.find(kPlayerHashFile) != std::string::npos);
    }
}

TEST_CASE("integrity: judge_executable") {
    Scratch s;
    const stdfs::path exe = s.dir / "mygame";
    const std::string original = "the bytes of a fake player, long enough to hash\n";
    {
        std::ofstream out(exe, std::ios::binary);
        out << original;
    }
    PackIntegrity signedPack;
    signedPack.present = true;
    signedPack.isSigned = true;
    signedPack.signatureVerified = true;
    signedPack.playerHashes["mygame"] = sha256_hex(original);
    const CodeSignatureResult none{CodeSignature::Unavailable, "no check here"};

    SUBCASE("the system's verdict decides, valid or not") {
        const ExecutableIntegrity good = judge_executable(PackIntegrity{}, exe, {CodeSignature::Valid, "valid"});
        CHECK(good.checkedBy == "system");
        CHECK(good.ok);
        const ExecutableIntegrity bad = judge_executable(signedPack, exe, {CodeSignature::Invalid, "changed"});
        CHECK(bad.checkedBy == "system");
        CHECK_FALSE(bad.ok);
        CHECK(bad.detail == "changed");
    }
    SUBCASE("the signer is the system's, whatever decides") {
        CHECK(judge_executable(PackIntegrity{}, exe, {CodeSignature::Valid, "valid", "ad hoc"}).signer == "ad hoc");
        CHECK(judge_executable(signedPack, exe, none).signer.empty());
    }
    SUBCASE("a certificate this machine does not trust is no proof: the hash of the signed pack decides") {
        const CodeSignatureResult untrusted{CodeSignature::Untrusted,
                                            "the executable has a signature, but this machine does not trust its "
                                            "certificate (WinVerifyTrust 0x800B0109)",
                                            "Me, self-signed"};
        // No pack to hold a hash: nothing was checked, never ok, and the code is in the sentence.
        const ExecutableIntegrity nothing = judge_executable(PackIntegrity{}, exe, untrusted);
        CHECK(nothing.checkedBy == "none");
        CHECK_FALSE(nothing.ok);
        CHECK(nothing.detail.find("0x800B0109") != std::string::npos);
        CHECK(nothing.signer == "Me, self-signed");
        // A pack that records the hash: the file is the exported one, and the code stays in the sentence.
        const ExecutableIntegrity same = judge_executable(signedPack, exe, untrusted);
        CHECK(same.checkedBy == "hash");
        CHECK(same.ok);
        CHECK(same.detail.find("0x800B0109") != std::string::npos);
        // A patched file signed again with a self-signed certificate is another file than the exported one: not ok.
        const stdfs::path copy = s.dir / "resigned" / "mygame";
        stdfs::create_directories(copy.parent_path());
        {
            std::ofstream out(copy, std::ios::binary);
            out << original << "signature of another certificate";
        }
        const ExecutableIntegrity resigned = judge_executable(signedPack, copy, untrusted);
        CHECK(resigned.checkedBy == "hash");
        CHECK_FALSE(resigned.ok);
        CHECK(resigned.detail.find("0x800B0109") != std::string::npos);
    }
    SUBCASE("a code the system gave is kept in the sentence of the hash") {
        const ExecutableIntegrity r = judge_executable(
            signedPack, exe,
            {CodeSignature::Unavailable, "the signature of the executable could not be checked (0x80096005)"});
        CHECK(r.checkedBy == "hash");
        CHECK(r.detail.find("could not be checked (0x80096005)") != std::string::npos);
    }
    SUBCASE("the bytes are read from read_from, the name comes from exe") {
        const stdfs::path elsewhere = s.dir / "bytes" / "other-name";
        stdfs::create_directories(elsewhere.parent_path());
        {
            std::ofstream out(elsewhere, std::ios::binary);
            out << original;
        }
        // `exe` does not exist (a replaced or removed file on Linux), the bytes are those of the program that runs.
        CHECK(judge_executable(signedPack, s.dir / "gone" / "mygame", none, elsewhere).ok);
    }
    SUBCASE("the recorded hash matches") {
        const ExecutableIntegrity r = judge_executable(signedPack, exe, none);
        CHECK(r.checkedBy == "hash");
        CHECK(r.ok);
    }
    SUBCASE("an unsigned program falls back to the hash too") {
        const ExecutableIntegrity r = judge_executable(signedPack, exe, {CodeSignature::Unsigned, "no signature"});
        CHECK(r.checkedBy == "hash");
        CHECK(r.ok);
    }
    SUBCASE("one changed byte of a copy: the hash no longer matches") {
        const stdfs::path copy = s.dir / "copy" / "mygame";
        stdfs::create_directories(copy.parent_path());
        std::string tampered = original;
        tampered[10] ^= 1;
        {
            std::ofstream out(copy, std::ios::binary);
            out << tampered;
        }
        const ExecutableIntegrity r = judge_executable(signedPack, copy, none);
        CHECK(r.checkedBy == "hash");
        CHECK_FALSE(r.ok);
        CHECK(r.detail.find("changed") != std::string::npos);
        // The untouched file still passes.
        CHECK(judge_executable(signedPack, exe, none).ok);
    }
    SUBCASE("a file the export did not record") {
        const stdfs::path other = s.dir / "other";
        stdfs::copy_file(exe, other);
        const ExecutableIntegrity r = judge_executable(signedPack, other, none);
        CHECK(r.checkedBy == "hash");
        CHECK_FALSE(r.ok);
    }
    SUBCASE("the name is compared without case") {
        PackIntegrity p = signedPack;
        p.playerHashes.clear();
        p.playerHashes["MyGame"] = sha256_hex(original);
        CHECK(judge_executable(p, exe, none).ok);
    }
    SUBCASE("nothing to compare with: none, never ok") {
        const ExecutableIntegrity noPack = judge_executable(pack_integrity(nullptr), exe, none);
        CHECK(noPack.checkedBy == "none");
        CHECK_FALSE(noPack.ok);
        PackIntegrity unsignedPack;
        unsignedPack.present = true;
        unsignedPack.playerHashesNote = "the game pack is not signed";
        const ExecutableIntegrity r = judge_executable(unsignedPack, exe, none);
        CHECK(r.checkedBy == "none");
        CHECK_FALSE(r.ok);
        CHECK(r.detail.find("not signed") != std::string::npos);
        CHECK(judge_executable(signedPack, {}, none).checkedBy == "none");
    }
    SUBCASE("an executable that cannot be read") {
        const ExecutableIntegrity r = judge_executable(signedPack, s.dir / "mygame" / "missing", none);
        CHECK_FALSE(r.ok);
    }
}

TEST_CASE("integrity: fs::mounted_pack is the reader the mount made") {
    CHECK(fs::mounted_pack() == nullptr);
    Scratch s;
    PackWriter w;
    REQUIRE(w.add_bytes("factoria.json", bytes_of("{}")).ok());
    REQUIRE(w.write(s.dir / "game.pak").ok());
    REQUIRE(fs::mount_pack(s.dir / "game.pak").ok());
    auto mounted = fs::mounted_pack();
    REQUIRE(mounted != nullptr);
    CHECK(pack_integrity(mounted.get()).present);
    mounted.reset();
    fs::unmount_pack();
    CHECK(fs::mounted_pack() == nullptr);
}

TEST_CASE("integrity: what each WinVerifyTrust result code means") {
    // The numbers are those of winerror.h; integrity_win32.cpp asserts them against the SDK it is built with.
    CHECK(code_signature_from_win_trust(0) == CodeSignature::Valid);
    for (std::uint32_t code : {0x800B0100u /* TRUST_E_NOSIGNATURE */, 0x800B0003u /* TRUST_E_SUBJECT_FORM_UNKNOWN */,
                               0x800B0001u /* TRUST_E_PROVIDER_UNKNOWN */})
        CHECK(code_signature_from_win_trust(code) == CodeSignature::Unsigned);
    for (std::uint32_t code : {0x80096010u /* TRUST_E_BAD_DIGEST */, 0x80091007u /* CRYPT_E_HASH_VALUE */,
                               0x800B010Cu /* CERT_E_REVOKED */, 0x800B0111u /* TRUST_E_EXPLICIT_DISTRUST */})
        CHECK(code_signature_from_win_trust(code) == CodeSignature::Invalid);
    for (std::uint32_t code :
         {0x800B0101u /* CERT_E_EXPIRED */, 0x800B0109u /* CERT_E_UNTRUSTEDROOT */,
          0x800B0112u /* CERT_E_UNTRUSTEDCA */, 0x800B010Du /* CERT_E_UNTRUSTEDTESTROOT */,
          0x800B010Au /* CERT_E_CHAINING */, 0x800B0110u /* CERT_E_WRONG_USAGE */, 0x800B0106u /* CERT_E_PURPOSE */,
          0x800B0103u /* CERT_E_ROLE */, 0x800B0102u /* CERT_E_VALIDITYPERIODNESTING */,
          0x800B0004u /* TRUST_E_SUBJECT_NOT_TRUSTED */})
        CHECK(code_signature_from_win_trust(code) == CodeSignature::Untrusted);
    // No verdict: a system error, a revocation code (never asked: WTD_REVOKE_NONE) or an unknown HRESULT.
    CHECK(code_signature_from_win_trust(0x800B010Eu /* CERT_E_REVOCATION_FAILURE */) == CodeSignature::Unavailable);
    CHECK(code_signature_from_win_trust(0x80092013u /* CRYPT_E_REVOCATION_OFFLINE */) == CodeSignature::Unavailable);
    CHECK(code_signature_from_win_trust(5u /* ERROR_ACCESS_DENIED */) == CodeSignature::Unavailable);
    CHECK(code_signature_from_win_trust(0xFFFFFFFFu) == CodeSignature::Unavailable);
}

TEST_CASE("integrity: the signer of the system's verdict reaches the report") {
    PackIntegrity pack;
    CodeSignatureResult valid;
    valid.state = CodeSignature::Valid;
    valid.detail = "valid";
    valid.signer = "Example Studio";
    valid.signerSha256 = std::string(64, 'b');
    const ExecutableIntegrity ok = judge_executable(pack, "game.exe", valid);
    CHECK(ok.checkedBy == "system");
    CHECK(ok.ok);
    CHECK(ok.signer == "Example Studio");
    CHECK(ok.signerSha256 == std::string(64, 'b'));
    CodeSignatureResult untrusted = valid;
    untrusted.state =
        CodeSignature::Untrusted;  // a self-signed certificate: the hash decides, nothing is ok without a pack
    const ExecutableIntegrity no = judge_executable(pack, "game.exe", untrusted);
    CHECK(no.checkedBy == "none");
    CHECK_FALSE(no.ok);
    CHECK(no.signerSha256 == std::string(64, 'b'));
}

TEST_CASE("integrity: the signing-certificate entry round-trips and rejects what is not a SHA-256") {
    const std::vector<std::string> certs{kHashA, std::string(64, '0')};
    auto back = parse_signing_certs(serialize_signing_certs(certs));
    REQUIRE(back.ok());
    CHECK(back.value() == certs);
    CHECK(serialize_signing_certs({std::string(64, 'A')}).find(std::string(64, 'a')) !=
          std::string::npos);  // lower case
    CHECK_FALSE(parse_signing_certs("not json").ok());
    CHECK_FALSE(parse_signing_certs("{\"version\":2,\"certs\":[]}").ok());
    CHECK_FALSE(parse_signing_certs("{\"version\":1}").ok());
    CHECK_FALSE(parse_signing_certs("{\"version\":1,\"certs\":[\"ABC\"]}").ok());
    CHECK_FALSE(parse_signing_certs("{\"version\":1,\"certs\":[7]}").ok());
    CHECK_FALSE(
        parse_signing_certs("{\"version\":1,\"certs\":[\"" + std::string(64, 'A') + "\"]}").ok());  // upper case
}

TEST_CASE("integrity: pack_integrity reads the signing certificates only from a pack whose signature verified") {
    const std::vector<std::string> certs{kHashA};
    SUBCASE("verified") {
        auto pack = make_pack(false, true, {}, trusting(1, false), certs);
        const PackIntegrity p = pack_integrity(pack.get());
        CHECK(p.signingCerts == certs);
        CHECK(p.signingCertsNote.empty());
    }
    SUBCASE("signed, but this player trusts no key: the list is not believed") {
        auto pack = make_pack(false, true, {}, {}, certs);
        const PackIntegrity p = pack_integrity(pack.get());
        CHECK(p.signingCerts.empty());
        CHECK_FALSE(p.signingCertsNote.empty());
    }
    SUBCASE("not signed") {
        auto pack = make_pack(false, false, {}, {}, certs);
        CHECK(pack_integrity(pack.get()).signingCerts.empty());
    }
    SUBCASE("verified, with no entry (not an Android export): the note names the file") {
        auto pack = make_pack(false, true, {}, trusting(1, false));
        const PackIntegrity p = pack_integrity(pack.get());
        CHECK(p.signingCerts.empty());
        CHECK(p.signingCertsNote.find(kSigningCertFile) != std::string::npos);
    }
    SUBCASE("verified, with both entries: each is read on its own") {
        auto pack = make_pack(false, true, {{"mygame", kHashA}}, trusting(1, false), certs);
        const PackIntegrity p = pack_integrity(pack.get());
        CHECK(p.playerHashes.size() == 1);
        CHECK(p.signingCerts == certs);
    }
    CHECK(pack_integrity(nullptr).signingCerts.empty());
}

TEST_CASE("integrity: judge_signing_certs needs every signer of the app inside the recorded list") {
    const std::string a(64, 'a'), b(64, 'b'), c(64, 'c');
    CHECK(judge_signing_certs({a}, {a}) == SigningMatch::Match);
    CHECK(judge_signing_certs({a, b}, {b}) == SigningMatch::Match);     // Play's key is one of two recorded
    CHECK(judge_signing_certs({a, b}, {a, b}) == SigningMatch::Match);  // a multi-signer app, all recorded
    CHECK(judge_signing_certs({a}, {c}) == SigningMatch::Mismatch);     // repacked and signed by someone else
    CHECK(judge_signing_certs({a}, {a, c}) == SigningMatch::Mismatch);  // one recorded signer does not excuse another
    CHECK(judge_signing_certs({a}, {std::string(64, 'A')}) == SigningMatch::Match);  // hex case does not matter
    CHECK(judge_signing_certs({}, {a}) == SigningMatch::Unknown);  // nothing recorded: nothing claimed
    CHECK(judge_signing_certs({a}, {}) == SigningMatch::Unknown);  // the system gave no signer
    CHECK(judge_signing_certs({}, {}) == SigningMatch::Unknown);
    CHECK(std::string(signing_match_name(SigningMatch::Match)) == "match");
    CHECK(std::string(signing_match_name(SigningMatch::Mismatch)) == "mismatch");
    CHECK(std::string(signing_match_name(SigningMatch::Unknown)) == "unknown");
}
