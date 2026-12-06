#include "fa/core/integrity.h"

#include <algorithm>
#include <cctype>
#include <iterator>

#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/json.h"
#include "fa/core/pack.h"

namespace fa {

namespace {

bool is_sha256_hex(const std::string& s) {
    return s.size() == 64 &&
           std::all_of(s.begin(), s.end(), [](unsigned char c) { return std::isdigit(c) || (c >= 'a' && c <= 'f'); });
}

std::string lower(std::string s) {
    for (char& c : s) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    return s;
}

}  // namespace

std::string serialize_player_hashes(const std::map<std::string, std::string>& files) {
    Json list = Json::object();
    for (const auto& [name, hash] : files) list[name] = hash;
    Json root = Json::object();
    root["version"] = 1;
    root["algorithm"] = "sha256";
    root["files"] = std::move(list);
    return dump_json(root);
}

Result<std::map<std::string, std::string>> parse_player_hashes(std::string_view text) {
    auto parsed = parse_json(text, kPlayerHashFile);
    if (!parsed.ok()) return parsed.error();
    const Json& root = parsed.value();
    if (!root.is_object() || !root.contains("version") || !root["version"].is_number_integer() ||
        root["version"].get<long long>() != 1)
        return make_error(std::string(kPlayerHashFile) + ": expected an object with \"version\": 1",
                          "Export the game again with this version of FactorIA.");
    if (!root.contains("files") || !root["files"].is_object())
        return make_error(std::string(kPlayerHashFile) + ": \"files\" must be an object of file name -> SHA-256",
                          "Export the game again with this version of FactorIA.");
    std::map<std::string, std::string> out;
    for (const auto& [name, value] : root["files"].items()) {
        if (!value.is_string() || !is_sha256_hex(value.get<std::string>()))
            return make_error(std::string(kPlayerHashFile) + ": the hash of \"" + name +
                                  "\" is not 64 lower-case hex characters (SHA-256)",
                              "Export the game again with this version of FactorIA.");
        out[name] = value.get<std::string>();
    }
    return out;
}

std::string serialize_signing_certs(const std::vector<std::string>& certs) {
    Json list = Json::array();
    for (const std::string& c : certs) list.push_back(lower(c));
    Json root = Json::object();
    root["version"] = 1;
    root["algorithm"] = "sha256";
    root["certs"] = std::move(list);
    return dump_json(root);
}

Result<std::vector<std::string>> parse_signing_certs(std::string_view text) {
    auto parsed = parse_json(text, kSigningCertFile);
    if (!parsed.ok()) return parsed.error();
    const Json& root = parsed.value();
    if (!root.is_object() || !root.contains("version") || !root["version"].is_number_integer() ||
        root["version"].get<long long>() != 1)
        return make_error(std::string(kSigningCertFile) + ": expected an object with \"version\": 1",
                          "Export the game again with this version of FactorIA.");
    if (!root.contains("certs") || !root["certs"].is_array())
        return make_error(std::string(kSigningCertFile) + ": \"certs\" must be an array of SHA-256 fingerprints",
                          "Export the game again with this version of FactorIA.");
    std::vector<std::string> out;
    for (const Json& value : root["certs"]) {
        if (!value.is_string() || !is_sha256_hex(value.get<std::string>()))
            return make_error(std::string(kSigningCertFile) +
                                  ": a certificate is not 64 lower-case hex characters (SHA-256)",
                              "Export the game again with this version of FactorIA.");
        out.push_back(value.get<std::string>());
    }
    return out;
}

const char* signing_match_name(SigningMatch match) {
    switch (match) {
        case SigningMatch::Match: return "match";
        case SigningMatch::Mismatch: return "mismatch";
        case SigningMatch::Unknown: break;
    }
    return "unknown";
}

SigningMatch judge_signing_certs(const std::vector<std::string>& recorded, const std::vector<std::string>& installed) {
    if (recorded.empty() || installed.empty()) return SigningMatch::Unknown;
    for (const std::string& signer : installed) {
        const std::string want = lower(signer);
        const bool known =
            std::any_of(recorded.begin(), recorded.end(), [&](const std::string& r) { return lower(r) == want; });
        if (!known) return SigningMatch::Mismatch;
    }
    return SigningMatch::Match;
}

namespace {

// The player hashes and the signing certificates of a pack whose signature verified.
void read_player_hashes(const PackReader& pack, PackIntegrity& out) {
    if (!pack.contains(kPlayerHashFile)) {
        out.playerHashesNote =
            std::string("the signed pack has no ") + kPlayerHashFile + " (exported by a FactorIA before 0.43)";
        return;
    }
    auto bytes = pack.read(kPlayerHashFile);
    if (!bytes.ok()) {
        out.playerHashesNote = bytes.error().message;
        return;
    }
    auto hashes = parse_player_hashes(std::string_view(reinterpret_cast<const char*>(bytes->data()), bytes->size()));
    if (!hashes.ok()) {
        out.playerHashesNote = hashes.error().message;
        return;
    }
    out.playerHashes = std::move(hashes.value());
    if (out.playerHashes.empty()) out.playerHashesNote = std::string(kPlayerHashFile) + " lists no file";
}

void read_signing_certs(const PackReader& pack, PackIntegrity& out) {
    if (!pack.contains(kSigningCertFile)) {
        out.signingCertsNote =
            std::string("the signed pack has no ") + kSigningCertFile +
            " (the export recorded no signing certificate: not an Android export, or one made before 0.45)";
        return;
    }
    auto bytes = pack.read(kSigningCertFile);
    if (!bytes.ok()) {
        out.signingCertsNote = bytes.error().message;
        return;
    }
    auto certs = parse_signing_certs(std::string_view(reinterpret_cast<const char*>(bytes->data()), bytes->size()));
    if (!certs.ok()) {
        out.signingCertsNote = certs.error().message;
        return;
    }
    out.signingCerts = std::move(certs.value());
    if (out.signingCerts.empty()) out.signingCertsNote = std::string(kSigningCertFile) + " lists no certificate";
}

}  // namespace

PackIntegrity pack_integrity(const PackReader* pack) {
    PackIntegrity out;
    if (!pack) {
        out.playerHashesNote = "no game pack is mounted";
        out.signingCertsNote = out.playerHashesNote;
        return out;
    }
    out.present = true;
    out.encrypted = pack->is_encrypted();
    out.isSigned = pack->is_signed();
    out.signatureVerified = pack->signature_verified();
    out.release = pack->is_release();
    if (out.signatureVerified && pack->signer()) out.keyId = crypto::hex_encode(*pack->signer());
    if (!out.signatureVerified) {
        out.playerHashesNote =
            out.isSigned ? "the pack's signature was not verified by this player" : "the game pack is not signed";
        out.signingCertsNote = out.playerHashesNote;
        return out;
    }
    read_player_hashes(*pack, out);
    read_signing_certs(*pack, out);
    return out;
}

CodeSignature code_signature_from_win_trust(std::uint32_t code) {
    // HRESULTs of winerror.h, written as numbers so that this file needs no Windows header.
    constexpr std::uint32_t kTrustENoSignature = 0x800B0100, kTrustESubjectFormUnknown = 0x800B0003,
                            kTrustEProviderUnknown = 0x800B0001, kTrustEBadDigest = 0x80096010,
                            kCryptEHashValue = 0x80091007, kCertERevoked = 0x800B010C,
                            kTrustEExplicitDistrust = 0x800B0111;
    constexpr std::uint32_t untrusted[] = {
        0x800B0101,  // CERT_E_EXPIRED
        0x800B0109,  // CERT_E_UNTRUSTEDROOT
        0x800B0112,  // CERT_E_UNTRUSTEDCA
        0x800B010D,  // CERT_E_UNTRUSTEDTESTROOT
        0x800B010A,  // CERT_E_CHAINING
        0x800B0110,  // CERT_E_WRONG_USAGE
        0x800B0106,  // CERT_E_PURPOSE
        0x800B0103,  // CERT_E_ROLE
        0x800B0102,  // CERT_E_VALIDITYPERIODNESTING
        0x800B0004,  // TRUST_E_SUBJECT_NOT_TRUSTED
    };
    if (code == 0) return CodeSignature::Valid;
    if (code == kTrustENoSignature || code == kTrustESubjectFormUnknown || code == kTrustEProviderUnknown)
        return CodeSignature::Unsigned;
    if (code == kTrustEBadDigest || code == kCryptEHashValue || code == kCertERevoked ||
        code == kTrustEExplicitDistrust)
        return CodeSignature::Invalid;
    if (std::find(std::begin(untrusted), std::end(untrusted), code) != std::end(untrusted))
        return CodeSignature::Untrusted;
    return CodeSignature::Unavailable;
}

ExecutableIntegrity judge_executable(const PackIntegrity& pack, const std::filesystem::path& exe,
                                     const CodeSignatureResult& system, const std::filesystem::path& read_from) {
    ExecutableIntegrity out;
    if (system.state == CodeSignature::Valid || system.state == CodeSignature::Invalid) {
        out.checkedBy = "system";
        out.ok = system.state == CodeSignature::Valid;
        out.detail = system.detail;
        out.signer = system.signer;
        out.signerSha256 = system.signerSha256;
        return out;
    }
    // The system has no verdict (unsigned, a certificate it does not trust, or no check on this platform): the hash in the signed
    // pack, when there is one. What the system said stays in every sentence below, so a code it gave is never lost.
    out.signer = system.signer;
    out.signerSha256 = system.signerSha256;
    const std::string why = system.detail.empty() ? std::string() : " (" + system.detail + ")";
    if (exe.empty()) {
        out.detail = "the running executable could not be found" + why;
        return out;
    }
    if (!pack.present) {
        out.detail =
            "no game pack is mounted (a development run from a folder), so there is no recorded hash to compare the "
            "executable with" +
            why;
        return out;
    }
    if (pack.playerHashes.empty()) {
        out.detail = "no hash of the executable can be trusted: " + pack.playerHashesNote + why;
        return out;
    }
    const std::string name = fs::path_to_utf8(exe.filename());
    auto it = pack.playerHashes.find(name);
    if (it == pack.playerHashes.end()) {
        const std::string wanted = lower(name);
        it = std::find_if(pack.playerHashes.begin(), pack.playerHashes.end(),
                          [&](const auto& kv) { return lower(kv.first) == wanted; });
    }
    out.checkedBy = "hash";
    if (it == pack.playerHashes.end()) {
        out.detail = "this executable (" + name +
                     ") is not one of the player files the export recorded in the signed pack: "
                     "it was renamed, or it is another program; export the game again, or keep the file name the "
                     "export gave it" +
                     why;
        return out;
    }
    auto actual = sha256_file_hex(read_from.empty() ? exe : read_from);
    if (!actual.ok()) {
        out.detail = "the executable could not be read to hash it: " + actual.error().message + why;
        return out;
    }
    out.ok = actual.value() == it->second;
    out.detail = out.ok ? "the SHA-256 of " + name + " is the one the export recorded in the signed pack" + why
                        : "the SHA-256 of " + name +
                              " is not the one the export recorded in the signed pack: the executable "
                              "was changed after the export" +
                              why;
    return out;
}

}  // namespace fa
