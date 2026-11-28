// The keys that sign FactorIA releases, and the check of a release's signed list of checksums.
//
// Every GitHub release carries two extra files next to its packages (.github/workflows/release.yml, job `publish`):
//   SHA256SUMS      one line per file of the release, `<64 hex characters>  <name>` (the `sha256sum` format)
//   SHA256SUMS.sig  the 78-byte FASG detached signature (fa/core/crypto.h) of SHA256SUMS, made with a release key
// A program that downloads a package (the editor's update, `factoria setup players`) downloads both, calls
// `verify_release_manifest` and then checks the package's SHA-256 against the entry of its own name
// (`check_release_file`). It never trusts a package the list does not name, or that does not match the list.
//
// ROTATION. Two public keys are compiled in: the one that signs releases now ("release-1") and the next one ("release-2"),
// whose private half is kept offline and has never signed a release. Every build already knows the next key, so the day the
// current key is lost or retired, the next release is signed with the next key and every build that carries both keys
// accepts it; a release signed by a key that is neither is refused ("unknown key id"). After the rotation the key list
// gets a new "next" key in the release that introduced the switch (builds older than that one only know the two keys they
// shipped with, so rotate at most once between two versions that people still run). There is no revocation list: a key
// stays trusted by the builds that carry it. docs/design/BUILDING_RELEASE.md, "Signing the release checksums", has the
// steps.
#pragma once

#include <cstddef>
#include <map>
#include <span>
#include <string>
#include <string_view>

#include "fa/core/crypto.h"
#include "fa/core/types.h"

namespace fa {

// One compiled-in release key: its name in the docs, the public key and its id as text (the same text docs and
// GETTING_STARTED.md print).
struct ReleaseKeyInfo {
    std::string_view name;          // "release-1"
    std::string_view role;          // "current" or "next"
    std::string_view publicKeyHex;  // 64 lower-case hex characters
    std::string_view keyIdHex;      // 16 lower-case hex characters (crypto::key_id_of)
};

// The compiled-in keys, current first. Parallel to `release_public_keys()`.
std::span<const ReleaseKeyInfo> release_key_infos();

// The same keys as bytes, in the order of `release_key_infos()`, in the form `crypto::verify_detached` takes.
std::span<const crypto::Ed25519PublicKey> release_public_keys();

// The checksum list of one release, after its signature was checked.
struct ReleaseManifest {
    // File name (no folder) -> SHA-256 as 64 lower-case hex characters.
    std::map<std::string, std::string> sha256;
    // The key that signed it: its name ("release-1") and id as text; empty names when `verify_release_manifest_with`
    // was given keys that are not the compiled-in ones.
    std::string keyName;
    std::string keyId;
};

// Checks the signature `sigBytes` (the contents of SHA256SUMS.sig) over `sumsBytes` (the contents of SHA256SUMS) against the
// compiled-in release keys, then reads the list. Errors say which step failed: the signature file is malformed, it names a
// key this build does not know (the release was signed by a newer key than this build carries: update FactorIA from the
// website), the signature does not match (the list or the signature was changed: download both again, do not trust
// either), or a line of the list is wrong. Nothing of the list is returned for a signature that fails.
Result<ReleaseManifest> verify_release_manifest(crypto::ByteView sumsBytes, crypto::ByteView sigBytes);

// The same with the keys the caller gives (tests make their own pair: never the release keys).
Result<ReleaseManifest> verify_release_manifest_with(std::span<const crypto::Ed25519PublicKey> keys,
                                                     crypto::ByteView sumsBytes, crypto::ByteView sigBytes);

// Reads a list in the `sha256sum` format without any signature check. For code that already verified the signature, and for
// tests. Rules: every line is `<64 hex characters, either case>` + two spaces + `<name>`; the file ends with a newline (or
// not), has no blank line, no carriage return, at least one line and at most 4096; a name is a plain file name (no `/`, `\`,
// `:`, control character, leading or trailing space, and not `.` or `..` or containing `..`), and appears once, also when
// compared without regard to case (Windows and macOS would write both to the same file).
Result<std::map<std::string, std::string>> parse_sha256sums(std::string_view text);

// Checks `bytes` (the whole downloaded file) against the entry of `name` in `manifest`: an error when the manifest has no
// entry of that name (a file the release did not sign is never installed) or the SHA-256 differs (the download is damaged or
// was replaced).
Result<void> check_release_file(const ReleaseManifest& manifest, std::string_view name, crypto::ByteView bytes);

// The same for a file too big to hold in memory: `sha256Hex` is its SHA-256 as 64 lower-case hex characters (fa::sha256_file_hex).
Result<void> check_release_digest(const ReleaseManifest& manifest, std::string_view name, std::string_view sha256Hex);

}  // namespace fa
