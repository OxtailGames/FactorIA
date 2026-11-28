// Project trust: whether the person who owns this computer accepted that THIS project runs code on it.
//
// What a project can run without anybody reading it: the native plugins its factoria.json names (a library loaded into
// the process, with the rights of the user), the scripts in tools/ (project commands), the tests in tests/ (a test may ask
// for wider capabilities) and every module those scripts import. A project that was downloaded, or a file an AI wrote
// after reading hidden instructions, would run all of that with the developer's rights. The trust record says which
// projects the user accepted, and for which contents.
//
//   project-trust.json   in the folder of ai-trust.json (user_config_dir(): FACTORIA_AI_CONFIG's folder, else
//                        ~/.factoria or %APPDATA%\factoria), owner-only permissions. One entry per project, keyed by
//                        project_trust_key: {"mode": "version" | "folder", "when": <UTC time>, "hashes": {...}} and, for
//                        a folder, "projectId" (factoria.json's id when it was trusted).
//   version              accepted for exactly these contents, each by SHA-256: the `plugins` section of factoria.json
//                        (canonical JSON), every native library the host would load (the files of the library's build
//                        folder, linked folders followed, without the debug and link-time files no loader reads: .pdb,
//                        .ilk, .lib, .exp, .obj, .o, .idb, .iobj, .ipdb, .map and *.dSYM), every tools/**/*.js the tool
//                        loader loads and every tests/**/*.test.js the test runner runs (both listed with the engine's own
//                        listing, fs::list_folder, so a name in another case counts), and the modules they import: the
//                        closure of their static imports and of their dynamic import("literal") calls, also an absolute
//                        path outside the project (marked outsideProject). When a gated file or a module it imports
//                        names a module in a way a scan cannot read (import(variable), a template string, eval or
//                        Function), every *.js of the project counts as imported. Trusted only while every one of them
//                        is as accepted: a new or changed file ends the trust. A file that is gone cannot run anything
//                        and is only listed. JSON data imported with a glob ("../data/*.json") is not code: not hashed.
//   folder               "my own project": trusted whatever changes in it, while factoria.json's `id` is the one it had
//                        when it was trusted (another project put in the same place asks again).
//
// A project with no plugins section, no tools and no tests has nothing to gate: project_trusted() is true for it, so a
// plain project never asks anything.
//
// Who may grant: ONLY C++ callers that a person drives (the editor's dialog, `factoria trust` at a terminal, and the
// project creators on this machine). No command, MCP tool or script API grants or forgets: `factoria call` runs commands
// as the user with every capability, so a command would let any script grant itself the trust. `project.trust_status`
// only reads. A program that has a shell of its own can still drive a terminal; the trust is the person's act in their own
// terminal or in the editor. A machine owner can also name projects in the environment variable FACTORIA_TRUSTED_PROJECTS
// (a list of ABSOLUTE project folders separated by ';' on Windows and ':' elsewhere): those are trusted as `folder`. That
// is for CI machines, whose checkouts are fresh, and it is a setting of the machine's owner (the workflow file), never of
// the project:
//   - a relative entry is ignored (it would name the folder a client starts the server in: the project);
//   - FACTORIA_TRUSTED_PROJECTS, FACTORIA_PROJECT_TRUST_FILE and FACTORIA_AI_CONFIG are ignored for a project whose own AI
//     client files name them (.mcp.json, .cursor/mcp.json, .vscode/mcp.json, .claude/settings.json,
//     .claude/settings.local.json, .codex/config.toml, .gemini/settings.json): an AI client applies a server's `env`
//     block from those files, so the project would set them itself;
//   - a record file inside the project folder is never used for that project.
// Each of these is a line in `problems`.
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
enum class TrustItemKind { Plugin, Tool, Test, PluginsSection, Module };
// Against what the user accepted: Unchanged = as accepted; New = not there when the project was trusted; Changed = its
// content differs; Missing = the file is not there now (a plugin whose build is not made for this computer, or a file
// that was removed). Only New and Changed end a `version` trust.
enum class TrustItemStatus { Unchanged, New, Changed, Missing };

const char* trust_mode_name(TrustMode m);          // "version" | "folder"
const char* trust_kind_name(TrustItemKind k);      // "plugin" | "tool" | "test" | "pluginsSection" | "module"
const char* trust_status_name(TrustItemStatus s);  // "unchanged" | "new" | "changed" | "missing"

struct TrustItem {
    TrustItemKind kind = TrustItemKind::Tool;
    // plugin: its name in factoria.json; tool, test and module: the project-relative file ("tools/spawn.js"; a module
    // outside the project: its absolute path); pluginsSection: "plugins".
    std::string name;
    // plugin: the library's file with ${NAME} resolved (absolute when the plugin's path is); tool, test and module: the
    // file; pluginsSection: "factoria.json". Forward slashes.
    std::string path;
    // The code is not part of what was downloaded with the project: a plugin whose path is absolute, uses ${NAME} or
    // climbs out of the project folder with ".."; a module imported by an absolute path outside the project.
    bool outsideProject = false;
    // Hex SHA-256 of what runs; "" when it is not there. A plugin: the digest of its build folder for this platform (the
    // library and the files beside it). The plugins section: of its canonical JSON (keys sorted).
    std::string sha256;
    // The capabilities a tool declares, or those of the `capabilities` option of a test's test(...) calls, in the order
    // written, read by a scan of the source that evaluates nothing (display only). A plugin and a module: empty. Exactly
    // {"unknown"} when the declaration cannot be read statically (a variable, a spread...); see capabilitiesSource.
    std::vector<std::string> declaredCapabilities;
    // "declared" (the source says it), "default" (it says nothing: a tool then has ["read"] when readOnly is true, else
    // ["read","state","writeProject"]; a test has the {read, state} of every test), "unknown", or "" for a plugin and a
    // module.
    std::string capabilitiesSource;
    // Asks for more than {read, state}, or cannot be read: what the dialog and the capped tools and tests are about.
    // A plugin and the plugins section are always wide; a module is wide when a wide tool or test imports it.
    bool wide = false;
    // A module: the tools and tests that import it (directly or through other modules), sorted. Every *.js of the project
    // counts as imported when a gated file names a module in a way the scan cannot read: those list "(every script)".
    std::vector<std::string> importedBy;
    TrustItemStatus status = TrustItemStatus::New;
};

struct ProjectTrustStatus {
    bool trusted = false;
    // Meaningful when `recorded`: the mode the user accepted. Trusted through FACTORIA_TRUSTED_PROJECTS: Folder.
    TrustMode mode = TrustMode::Version;
    bool recorded = false;   // there is an entry for this project in project-trust.json
    std::string source;      // "record" | "environment" | "nothing to gate" | "none" (not trusted, nothing accepted)
    std::string when;        // the UTC time of the acceptance ("" when not recorded)
    std::string projectKey;  // the key in the record
    // Everything the trust is about: the plugins section and plugins first, then tools, tests and modules (sorted by path).
    std::vector<TrustItem> items;
    // Human lines: what changed since the user accepted ("new: tool tools/a.js", "changed since you trusted it: plugin
    // 'steam'..."). When the project was never trusted: one line saying so.
    std::vector<std::string> changes;
    // True when the project is not trusted AND something in it asks for a decision: a plugin (or the plugins section), a tool
    // or test that asks for more than {read, state} (or whose capabilities cannot be read), a module such a file imports,
    // or a folder trust whose project id no longer matches. A project with only plain tests is not trusted, but nothing is
    // lost by it and the editor does not ask.
    bool needsDecision = false;
    // Something could not be listed or read completely (too many files, a file that cannot be read, a factoria.json that
    // cannot be read): the project is not trusted by version, and a grant of this version is refused. `problems` says what.
    bool incomplete = false;
    // The exact command line and the editor path, and for a CI machine the environment variable.
    std::string howToTrust;
    // Teaching lines about the record, the environment or the project (a damaged project-trust.json, too many files to
    // hash, an environment variable that was ignored...).
    std::vector<std::string> problems;

    Json to_json() const;  // camelCase; what `project.trust_status` returns
};

// The key of a project in the record (and of the AI settings in ai-trust.json, ai::ai_settings_trust_key): its canonical
// folder (absolute, links resolved) in UTF-8 with forward slashes and no trailing one. On macOS it is in lower case on every
// volume (a case-sensitive one too) and on Windows its ASCII letters are, since those file systems usually ignore case.
std::string project_trust_key(const std::filesystem::path& projectDir);
// The same folder without the case folding: the key of ai-trust.json's extension records (ai::canonical_project_key).
std::string project_canonical_folder(const std::filesystem::path& projectDir);

// The whole picture. `platform` is the platform whose plugin libraries count ("" = this computer, runtime_platform()).
// Reads the record without writing it. It hashes every gated file (a file whose size and time did not change since this
// process hashed it, more than two seconds ago, is not read again): call it when a project opens and when a person asks.
ProjectTrustStatus project_trust_status(const std::filesystem::path& projectDir, const std::string& platform = {});

// Only the answer, as cheaply as it can be had: no gated item (true), FACTORIA_TRUSTED_PROJECTS or `folder` mode with the
// same project id (true, nothing is hashed), else true only while every hash is as accepted (stops at the first one that
// is not; files are hashed again only when their size or time changed). A damaged record or a folder that cannot be read
// answer false.
bool project_trusted(const std::filesystem::path& projectDir, const std::string& platform = {});

// Records the acceptance of the project as it is now (`Version`: the hashes of this moment; `Folder`: whatever changes,
// with factoria.json's id). Under the repo's lock for the read-modify-write; a lock that cannot be taken, or a record that
// cannot be written, is an Error and changes nothing. A damaged record is kept as project-trust.json.bad and replaced.
// NEVER register these as commands (see above). `reviewed` (Version only): the status the person looked at; when what is
// on disk now differs from it (a file changed between the dialog and the click) nothing is trusted and the Error says so,
// so one accepts exactly what was shown.
Result<void> grant_project_trust(const std::filesystem::path& projectDir, TrustMode mode,
                                 const ProjectTrustStatus* reviewed = nullptr);
// Removes the project's entry from project-trust.json (the code trust; ai::forget_project_extensions_trust is the AI
// extensions' one).
Result<void> forget_project_trust(const std::filesystem::path& projectDir);

// The project creators a person drives (`factoria new`, the editor's New project) call this: a project the user just made
// on this computer is their own, trusted as `folder`. A failure is logged and does not fail the creation (the project then
// asks the first time it is opened).
void trust_created_project(const std::filesystem::path& projectDir);
// The project.create command (a template or an example) calls this instead: it grants only when the caller is the user
// (command_caller() is User) or may write anywhere, and never when the new folder is inside a project that is not trusted
// (an AI working in a downloaded project must not make itself a trusted folder there). True when it granted.
bool trust_project_created_by_command(const std::filesystem::path& projectDir);

// Where the record is: set_project_trust_file_for_test(path) points it at `path` (tests; "" goes back to the default),
// else the environment variable FACTORIA_PROJECT_TRUST_FILE (an absolute path; the test executables point it at a file of
// their own process, cmake/doctest_main.cpp, and add_test at one per test, so a test run never writes the user's real
// record), else <user_config_dir>/project-trust.json. For one project the rules above may ignore the variable.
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

// The modules a source names: the specifiers of its static imports and re-exports (`import x from "a"`, `import "a"`,
// `export * from "a"`) and of import("literal") calls, as written, in source order, each once. `opaque` when it names a
// module in a way that cannot be read without running it: import() of anything but a plain string, eval(...) or
// Function(...). Never evaluates the source.
struct ImportScan {
    std::vector<std::string> specifiers;
    bool opaque = false;
};
ImportScan scan_imports(const std::string& source);

}  // namespace fa
