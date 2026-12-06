// What a running game can tell about its own files: the pack it mounted (encrypted? signed? did the signature verify?) and
// the executable it runs from (did the operating system verify the code, or does its hash match the one the export recorded
// in the signed pack?). The scripts reach it as game.integrity() (docs/platform/PLATFORM_API.md, "game.integrity()"); fa_platform adds the
// operating system's side (fa/platform/integrity.h). Everything here is portable and testable without an OS.
//
// WHAT IT IS NOT. A report is made by the same program it reports on: a modified client can print "ok". It lets an honest
// game refuse a damaged or repackaged copy and lets a server see what the client CLAIMS; a server that must be sure asks the
// store's integrity service too (platform.integrity.token) and never trusts this alone.
#pragma once

#include <cstdint>
#include <filesystem>
#include <map>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"

namespace fa {

class PackReader;  // fa/core/pack.h

// The pack entry a release export with a signed pack writes: the SHA-256 of every player file it shipped, so that a player that
// the system cannot verify (Linux, an unsigned Windows .exe) can compare its own executable with it. The signature of the pack
// covers it. JSON: {"version": 1, "algorithm": "sha256", "files": {"<file name of the player>": "<64 hex characters>"}}.
inline constexpr const char* kPlayerHashFile = ".player-hash";

// Writes the text of kPlayerHashFile for `files` (file name -> lower-case hex SHA-256).
std::string serialize_player_hashes(const std::map<std::string, std::string>& files);
// Reads it back. An Error says what is wrong (not JSON, an unknown version, a hash that is not 64 hex characters).
Result<std::map<std::string, std::string>> parse_player_hashes(std::string_view text);

// The pack entry an Android release export with a signed pack writes: the SHA-256 of the certificate(s) the app is meant to be
// signed with (the export's keystore or the debug key, plus export.android.signingCerts), so that the player can notice an APK
// somebody repacked and signed with another key. The signature of the pack covers it. JSON: {"version": 1, "algorithm":
// "sha256", "certs": ["<64 hex characters>", ...]}.
inline constexpr const char* kSigningCertFile = ".signing-cert";

// Writes the text of kSigningCertFile for `certs` (lower-case hex SHA-256 of each DER certificate).
std::string serialize_signing_certs(const std::vector<std::string>& certs);
// Reads it back. An Error says what is wrong (not JSON, an unknown version, a fingerprint that is not 64 hex characters).
Result<std::vector<std::string>> parse_signing_certs(std::string_view text);

// The verdict of comparing the recorded certificates with the ones the system says the running app is signed with.
enum class SigningMatch {
    Match,     // the app has signers and every one of them is in the recorded list
    Mismatch,  // at least one signer of the app is not in the recorded list: the APK was signed by someone else
    Unknown,   // no list was recorded, or the system gave no signer: nothing is claimed
};
// "match" | "mismatch" | "unknown".
const char* signing_match_name(SigningMatch match);
// The pure comparison. `installed` is every CURRENT signer of the running APK (Android's getApkContentsSigners, one SHA-256 per
// certificate); the key-rotation lineage (past signing certificates) is deliberately not consulted: a rotated key is signed
// into an APK by the new key, whose certificate the export of that APK records, and trusting the lineage would accept an APK
// signed by a key the developer retired because it leaked. The signer set must be inside the list, not merely touch it:
// "any signer matches" would let an APK carrying one recorded certificate plus an attacker's pass. Hex digits compare without
// regard to case. Unknown when either list is empty.
SigningMatch judge_signing_certs(const std::vector<std::string>& recorded, const std::vector<std::string>& installed);

// What the mounted pack says about itself, as the player's mount saw it (the reader's flags and the result of the signature
// check made when it was opened).
struct PackIntegrity {
    bool present = false;            // a pack is mounted (false: a development run from a folder)
    bool encrypted = false;          // the pack is sealed with a key (kPackFlagEncrypted)
    bool isSigned = false;           // the pack carries a signature (kPackFlagSigned)
    bool signatureVerified = false;  // ... and it verified against a public key this player trusts
    bool release = false;            // exported with --release (kPackFlagRelease)
    std::string keyId;               // hex (16 characters) of the signer's key id; only when the signature verified
    // The player hashes of kPlayerHashFile: read only from a pack whose signature verified, else empty.
    std::map<std::string, std::string> playerHashes;
    std::string playerHashesNote;  // why playerHashes is empty ("" when it is not)
    // The certificates of kSigningCertFile (Android): read only from a pack whose signature verified, else empty.
    std::vector<std::string> signingCerts;
    std::string signingCertsNote;  // why signingCerts is empty ("" when it is not)
};
// `pack` null = nothing mounted. Reads kPlayerHashFile and kSigningCertFile (small files) from a verified pack.
PackIntegrity pack_integrity(const PackReader* pack);

// What the operating system says about a program's code signature.
enum class CodeSignature {
    Unavailable,  // this platform has no check the engine can run (Linux, the web)
    Valid,        // the signature is intact (macOS: SecStaticCodeCheckValidity; Windows: WinVerifyTrust)
    Invalid,      // there is a signature and it does not verify: the file was changed after signing
    Unsigned,     // the program is not signed
    Untrusted,  // there is a signature but this machine does not trust its certificate (an expired one with no timestamp, an
    // unknown root, a chain it cannot build: Windows). The system gives no verdict, so the hash in the signed pack
    // decides, as for an unsigned program; the reason (with the code) goes in the detail. A self-signed
    // certificate lands here, which is why it cannot make the file "ok" by itself.
};
struct CodeSignatureResult {
    CodeSignature state = CodeSignature::Unavailable;
    std::string detail;  // what the system said ("valid, ad hoc", "the file was changed after it was signed")
    // Who signed it, when the system tells. macOS: "ad hoc", the team id, or "" (signed with no team id and not ad hoc).
    // Windows: the display name of the signing certificate (its subject), which is what the FILE claims: only a state the
    // system called Valid makes it more than a claim. "" when unsigned or the platform does not tell.
    std::string signer;
    // Windows: the SHA-256 of the signing certificate (DER), 64 lower-case hex characters, the value to compare with the
    // certificate the publisher uses (a display name can be copied by anyone). "" elsewhere and when it cannot be read.
    std::string signerSha256;
};

// Windows: what WinVerifyTrust's result code means for the engine. Pure, so it is tested without Windows (the constants are the
// values of winerror.h / winnt.h; fa_platform's integrity_win32.cpp asserts them against the real headers):
//   0 (ERROR_SUCCESS)                                   -> Valid: a chain this machine trusts
//   TRUST_E_NOSIGNATURE, TRUST_E_SUBJECT_FORM_UNKNOWN,
//   TRUST_E_PROVIDER_UNKNOWN                            -> Unsigned
//   TRUST_E_BAD_DIGEST, CRYPT_E_HASH_VALUE              -> Invalid: the file changed after it was signed
//   CERT_E_REVOKED, TRUST_E_EXPLICIT_DISTRUST           -> Invalid: the system already knows the certificate as revoked or
//                                                          distrusted (the check never asks a revocation list: no network)
//   CERT_E_EXPIRED, CERT_E_UNTRUSTEDROOT, CERT_E_UNTRUSTEDCA, CERT_E_UNTRUSTEDTESTROOT, CERT_E_CHAINING, CERT_E_WRONG_USAGE,
//   CERT_E_PURPOSE, CERT_E_ROLE, CERT_E_VALIDITYPERIODNESTING, TRUST_E_SUBJECT_NOT_TRUSTED
//                                                       -> Untrusted: a signature this machine cannot trust, the hash decides
//   anything else                                       -> Unavailable: no verdict, the hash decides
CodeSignature code_signature_from_win_trust(std::uint32_t code);

// What was checked about the executable.
struct ExecutableIntegrity {
    std::string checkedBy =
        "none";          // "system" (the OS verified the code signature), "hash" (SHA-256 against the pack), "none"
    bool ok = false;     // true only when a check ran and passed: "none" is never ok
    std::string detail;  // one sentence that says what was checked, or why nothing was
    std::string
        signer;  // who signed the code, see CodeSignatureResult::signer; "" when it is not signed or the system does not
                 // tell (never branch on `detail`). Reliable only with ok and checkedBy == "system": under "hash" it
                 // is what an untrusted signature on the file claims.
    std::string
        signerSha256;  // Windows: the SHA-256 of the signing certificate (CodeSignatureResult::signerSha256), same caveat
};

// The decision, with its inputs given (so the tests need no operating system): a signature the system calls valid or invalid
// decides ("system"); else (unsigned, an untrusted certificate, no check on this platform) the SHA-256 of `exe`
// (read in chunks, a file of tens of MB takes ~0.1 s) is compared with the hash the signed pack recorded under the file's name
// ("hash"); else nothing was checked ("none", with the reason).
// `exe` names the program (its file name is what the export recorded the hash under); `read_from` is where its bytes are read when
// that is not `exe` (Linux: /proc/self/exe, the file this process runs even after it was replaced on disk).
ExecutableIntegrity judge_executable(const PackIntegrity& pack, const std::filesystem::path& exe,
                                     const CodeSignatureResult& system, const std::filesystem::path& read_from = {});

}  // namespace fa
