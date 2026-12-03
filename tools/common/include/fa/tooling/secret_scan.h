// What an export is about to ship that should stay private: secrets (keys, tokens, keystores, .env files) and the
// source files of art and audio tools no game reads (.psd, .blend, .flp ...). One scanner for `project.export` (an
// ERROR in a --release export, a warning in a development one) and `project.validate` (warnings, before any export). See
// docs/exporting/EXPORTING_CONTENTS.md, "Nothing private in the pack".
#pragma once

#include <cstdint>
#include <filesystem>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

// One row of the rule table: everything the messages say about a rule comes from here.
struct SecretScanRule {
    std::string id;    // "github-token": what `export.secretScan.allow` names
    std::string kind;  // "secret" (an error in a release export) | "sourceArt" (a warning)
    std::string what;  // what it matches
    std::string why;   // why that must not ship
    std::string fix;   // how to fix it, besides the generic export.exclude line
};
const std::vector<SecretScanRule>& secret_scan_rules();  // the whole table, in the order the scanner tries them
const SecretScanRule* find_secret_scan_rule(const std::string& id);

// One entry of `export.secretScan.allow`: a finding of `rule` ("" = any rule) in a file `path` (a glob like
// export.exclude, a folder too) is accepted as not secret.
struct SecretScanAllow {
    std::string path;
    std::string rule;
    bool operator==(const SecretScanAllow&) const = default;
};

// Work caps, all byte or item counts (never time): the result does not depend on how fast the machine is.
struct SecretScanLimits {
    std::uint64_t maxTextFileBytes = 1024 * 1024;  // a text file is read in chunks of this size (a line that spans two
                                                   // chunks is still seen whole)
    std::uint64_t maxTotalBytes = 32ull * 1024 * 1024;  // text read in all; what is left is not scanned (`truncated`,
                                                        // and the files are listed in `notFullyScanned`)
    std::size_t maxFindings = 200;  // kept per kind (secrets, source art): source art never hides a secret
};

struct SecretFinding {
    std::string file;         // project-relative, forward slashes
    int line = 0;             // 1-based; 0 = the whole file (a keystore, a source art file)
    std::string rule;         // SecretScanRule::id
    std::string kind;         // "secret" | "sourceArt"
    std::string excerpt;      // masked: the first 4 characters and the length, never the secret
    std::string valueSha256;  // SHA-256 (hex) of the whole value of a named assignment, "" otherwise; never in the JSON
    std::string why;
    std::string exclude;  // the export.exclude line that fixes it, e.g. "assets/art/hero.psd"
    std::string allow;    // the export.secretScan.allow entry that accepts it, as JSON text
    bool is_secret() const { return kind == "secret"; }
    std::string message() const;  // one teaching sentence: file:line, rule, why, both fixes
    Json to_json() const;
};

struct SecretScanResult {
    std::vector<SecretFinding> findings;  // sorted by file, line, rule
    std::uint64_t filesScanned = 0;       // text files read
    std::uint64_t bytesScanned = 0;
    std::vector<std::string> notFullyScanned;  // text files a cap stopped before their end (or before their start)
    std::vector<std::string> unreadable;       // files that could not be opened: they were not scanned
    std::vector<std::string>
        earlierExports;      // folders left out because they hold an earlier export (a .factoria-export)
    bool truncated = false;  // a cap stopped the scan: some files or findings were not looked at
    std::size_t secrets() const;
    std::size_t sourceArt() const;
    Json to_json() const;
};

// Scans `files` (project-relative paths, as `collect_game_files` lists them) under `root`. Text files are read, in
// chunks, up to the total cap (scripts and small text files first, big files last); every other file only by its name
// and its first bytes (a keystore by extension and magic), so a 2 GB video costs a 4 KiB read. Deterministic: the same
// files give the same findings.
SecretScanResult scan_for_secrets(const std::filesystem::path& root, const std::vector<std::string>& files,
                                  const std::vector<SecretScanAllow>& allow, const SecretScanLimits& limits = {});

// Scans what an export of the project in `projectDir` would ship (its own file list, export.exclude and
// export.secretScan.allow applied; `outDir` = the output folder of an export, which is never scanned, "" = the default
// build/export). Fails only when the project cannot be read.
Result<SecretScanResult> scan_project_for_secrets(const std::string& projectDir, const std::string& outDir = {});

// The text that stops a --release export when `r` holds secrets (up to 10 lines, each a finding's message); "" without
// any.
std::string secret_scan_release_error(const SecretScanResult& r);
// The warnings an export or validate reports for `r`: one per finding (at most 20) and one for a cap.
std::vector<std::string> secret_scan_warnings(const SecretScanResult& r);

// Shannon entropy of `text` in bits per character.
double secret_scan_entropy(const std::string& text);
// `value` as the report shows it: its first 4 characters and its length ("ghp_… (40 characters)").
std::string secret_scan_mask(const std::string& value);

}  // namespace fa
