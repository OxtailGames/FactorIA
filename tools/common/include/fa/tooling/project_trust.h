// Project trust: whether the person who owns this computer accepted that THIS project runs code on it.
//
// What a project can run without anybody reading it: the native plugins its factoria.json names (a library loaded into
// the process, with the rights of the user), the scripts in tools/ (project commands) and the tests in tests/ (a test
// may ask for wider capabilities). A project that was downloaded, or a file an AI wrote after reading hidden
// instructions, would run all of that with the developer's rights. The trust record says which projects the user
// accepted, and for which contents.
//
//   project-trust.json   in the folder of ai-trust.json (user_config_dir(): FACTORIA_AI_CONFIG's folder, else
//                        ~/.factoria or %APPDATA%\factoria), owner-only permissions. One entry per project, keyed by the
//                        canonical project folder (lower case on Windows and macOS, whose names ignore case):
//                        {"mode": "version" | "folder", "when": <UTC time>, "hashes": {...}}.
//   version              accepted for exactly these contents: the `plugins` section of factoria.json (canonical JSON),
//                        every native library the host would load (the library's build folder, so the DLLs next to it
//                        count), every tools/**/*.js and every tests/**/*.test.js, each by SHA-256. Trusted only while
//                        every one of them is as accepted: a new or changed file ends the trust. A file that is gone
//                        cannot run anything and is only listed.
//   folder               "my own project": trusted whatever changes in it.
//
// A project with no plugins section, no tools and no tests has nothing to gate: project_trusted() is true for it, so a
// plain project never asks anything.
//
// Who may grant: ONLY C++ callers that a person drives (the editor's dialog, `factoria trust` at a terminal, and the
// project creators on this machine). There is NO command that grants or forgets: `factoria call` runs commands as the
// user with every capability, so a command would let any script grant itself the trust. `project.trust_status` only
// reads. A machine owner can also name projects in the environment variable FACTORIA_TRUSTED_PROJECTS (a list of project
// folders separated by ';' on Windows and ':' elsewhere): those are trusted as `folder`. That is for CI machines, whose
// checkouts are fresh, and it is a setting of the machine's owner (the workflow file), never of the project.
//
// The decision is by hashes only. `declaredCapabilities` is a static, non-evaluating scan of the script source, for the
// person reading the dialog; it never decides anything.
#pragma once

#include <filesystem>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

enum class TrustMode { Version, Folder };
enum class TrustItemKind { Plugin, Tool, Test, PluginsSection };
// Against what the user accepted: Unchanged = as accepted; New = not there when the project was trusted; Changed = its
// content differs; Missing = the file is not there now (a plugin whose build is not made for this computer, or a file
// that was removed). Only New and Changed end a `version` trust.
enum class TrustItemStatus { Unchanged, New, Changed, Missing };

const char* trust_mode_name(TrustMode m);  // "version" | "folder"
const char* trust_kind_name(TrustItemKind k);  // "plugin" | "tool" | "test" | "pluginsSection"
const char* trust_status_name(TrustItemStatus s);  // "unchanged" | "new" | "changed" | "missing"

struct TrustItem {
    TrustItemKind kind = TrustItemKind::Tool;
    // plugin: its name in factoria.json; tool and test: the project-relative file ("tools/spawn.js"); pluginsSection: "plugins".
    std::string name;
    // plugin: the library's file with ${NAME} resolved (absolute when the plugin's path is); tool and test: the file;
    // pluginsSection: "factoria.json". Forward slashes.
    std::string path;
    // The plugin's path is absolute, uses ${NAME}, or climbs out of the project folder with "..": the code is not part of
    // what was downloaded with the project.
    bool outsideProject = false;
    // Hex SHA-256 of what runs; "" when it is not there. A plugin: the digest of its build folder for this platform (the
    // library and the files beside it). The plugins section: of its canonical JSON (keys sorted).
    std::string sha256;
    // The capabilities a tool declares, or those of the `capabilities` option of a test's test(...) calls, in the order
    // written, read by a scan of the source that evaluates nothing (display only). A plugin: empty. Exactly {"unknown"}
    // when the declaration cannot be read statically (a variable, a spread...); see capabilitiesSource.
    std::vector<std::string> declaredCapabilities;
    // "declared" (the source says it), "default" (it says nothing: a tool then has ["read"] when readOnly is true, else
    // ["read","state","writeProject"]; a test has the {read, state} of every test), "unknown", or "" for a plugin.
    std::string capabilitiesSource;
    // Asks for more than {read, state}, or cannot be read: what the dialog and the capped tools and tests are about.
    // A plugin and the plugins section are always wide.
    bool wide = false;
    TrustItemStatus status = TrustItemStatus::New;
};

struct ProjectTrustStatus {
    bool trusted = false;
    // Meaningful when `recorded`: the mode the user accepted. Trusted through FACTORIA_TRUSTED_PROJECTS: Folder.
    TrustMode mode = TrustMode::Version;
    bool recorded = false;             // there is an entry for this project in project-trust.json
    std::string source;                // "record" | "environment" | "nothing to gate" | "none" (not trusted, nothing accepted)
    std::string when;                  // the UTC time of the acceptance ("" when not recorded)
    std::string projectKey;            // the key in the record
    std::vector<TrustItem> items;      // everything the trust is about, plugins first, then tools, then tests (sorted by path)
    // Human lines: what changed since the user accepted ("new tool tools/a.js", "plugin steam: its library changed"...).
    // When the project was never trusted: one line saying so.
    std::vector<std::string> changes;
    // True when the project is not trusted AND something in it asks for a decision: a plugin (or the plugins section), or a
    // tool or test that asks for more than {read, state} (or whose capabilities cannot be read). A project with only
    // plain tests is not trusted, but nothing is lost by it and the editor does not ask.
    bool needsDecision = false;
    // The exact command line and the editor path, and for a CI machine the environment variable.
    std::string howToTrust;
    // Teaching lines about the record or the project (a damaged project-trust.json, too many files to hash...).
    std::vector<std::string> problems;

    Json to_json() const;  // camelCase; what `project.trust_status` returns
};

// The key of a project in the record: its canonical folder in UTF-8 with forward slashes, in lower case on Windows and macOS.
std::string project_trust_key(const std::filesystem::path& projectDir);

// The whole picture. `platform` is the platform whose plugin libraries count ("" = this computer, runtime_platform()).
// Reads the record without writing it. It hashes every gated file: call it when a project opens and when a person asks,
// not every frame.
ProjectTrustStatus project_trust_status(const std::filesystem::path& projectDir, const std::string& platform = {});

// Only the answer, as cheaply as it can be had: no gated item (true), FACTORIA_TRUSTED_PROJECTS or `folder` mode (true,
// nothing is hashed), else true only while every hash is as accepted (stops at the first one that is not). A damaged
// record or a folder that cannot be read answer false.
bool project_trusted(const std::filesystem::path& projectDir, const std::string& platform = {});

// Records the acceptance of the project as it is now (`Version`: the hashes of this moment; `Folder`: whatever changes).
// Under the repo's lock for the read-modify-write; a lock that cannot be taken, or a record that cannot be written, is an
// Error and changes nothing. A damaged record is replaced. NEVER register these as commands (see above).
// `reviewed` (Version only): the status the person looked at; when what is on disk now differs from it (a file changed
// between the dialog and the click) nothing is trusted and the Error says so, so one accepts exactly what was shown.
Result<void> grant_project_trust(const std::filesystem::path& projectDir, TrustMode mode,
                                 const ProjectTrustStatus* reviewed = nullptr);
Result<void> forget_project_trust(const std::filesystem::path& projectDir);

// The project creators of this machine (`factoria new`, project.create, the editor's New project, an example copied by the
// user) call this: a project the user just made or copied on purpose is their own, trusted as `folder`. A failure is
// logged and does not fail the creation (the project then asks the first time it is opened).
void trust_created_project(const std::filesystem::path& projectDir);

// Where the record is: set_project_trust_file_for_test(path) points it at `path` (tests; "" goes back to the default),
// else the environment variable FACTORIA_PROJECT_TRUST_FILE (the same, for a test process: add_test sets it to a file in
// the build folder so a test run never writes the user's real record), else <user_config_dir>/project-trust.json.
void set_project_trust_file_for_test(const std::string& path);
std::string project_trust_file();

// The static scan itself, for tests and for docs: the capabilities a source declares. `isTool`: the source is a tool
// module (a missing declaration then follows readOnly); else it is a test file. Never evaluates the source.
struct DeclaredCapabilities {
    std::vector<std::string> names;
    std::string source;  // "declared" | "default" | "unknown"
    bool wide = false;
};
DeclaredCapabilities scan_declared_capabilities(const std::string& source, bool isTool);

}  // namespace fa
