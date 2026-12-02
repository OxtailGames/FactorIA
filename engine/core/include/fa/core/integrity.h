// What a running game can tell about its own files: the pack it mounted (encrypted? signed? did the signature verify?) and
// the executable it runs from (did the operating system verify the code, or does its hash match the one the export recorded
// in the signed pack?). The scripts reach it as game.integrity() (docs/platform/PLATFORM_API.md, "game.integrity()"); fa_platform adds the
// operating system's side (fa/platform/integrity.h). Everything here is portable and testable without an OS.
//
// WHAT IT IS NOT. A report is made by the same program it reports on: a modified client can print "ok". It lets an honest
// game refuse a damaged or repackaged copy and lets a server see what the client CLAIMS; a server that must be sure asks the
// store's integrity service too (platform.integrity.token) and never trusts this alone.
#pragma once

#include <filesystem>
#include <map>
#include <memory>
#include <string>
#include <string_view>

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
};
// `pack` null = nothing mounted. Reads kPlayerHashFile (a small file) from a verified pack.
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
    std::string
        signer;  // who signed it, when the system tells: "ad hoc" or the team id (macOS), the certificate's subject (Windows)
};

// What was checked about the executable.
struct ExecutableIntegrity {
    std::string checkedBy =
        "none";          // "system" (the OS verified the code signature), "hash" (SHA-256 against the pack), "none"
    bool ok = false;     // true only when a check ran and passed: "none" is never ok
    std::string detail;  // one sentence that says what was checked, or why nothing was
    std::string
        signer;  // who signed the code, "" when it is not signed or the system does not tell (never branch on `detail`)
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
