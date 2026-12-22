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
//                        a folder, "projectId" (factoria.json's id when it was trusted). Entries of projects that no
//                        longer exist are dropped whenever the record is written, and once by a read that finds many of
//                        them (a record that cannot be written stays as it is). An entry whose folder may only be out of
//                        reach stays: a network path, anything under /Volumes, /media, /mnt, /run, /net, /Network or
//                        /afs, a drive that is not there, a folder that cannot be looked at, one whose nearest existing
//                        parent is empty (a mount point) and, on macOS, a volume that tells case apart.
//   version              accepted for these contents, each by SHA-256: the `plugins` section of factoria.json (canonical
//                        JSON), every native library the host would load (the files of the library's build folder, linked
//                        folders inside the project followed), every tools/**/*.js the tool loader loads and every
//                        tests/**/*.test.js the test runner runs (both listed with the engine's own listing,
//                        fs::list_folder, so a name in another case counts), and the modules they import: the closure of
//                        their static imports and of their dynamic import("literal") calls, each resolved by the module
//                        loader's own rule (fa/script/module_path.h: "./" from the importer, ".js" added, "?v=N" dropped),
//                        whatever the file's extension (a module named "data/p.txt" runs as script too). Trusted only while
//                        every one of them is as accepted: a new or changed file ends the trust. A file that is gone cannot
//                        run anything and is only listed. NOT hashed: JSON modules and JSON data imported with a glob
//                        ("../data/*.json"), which are data; the debug and link-time files of a plugin build that no loader
//                        reads (.pdb, .ilk, .lib, .exp, .obj, .o, .idb, .iobj, .ipdb, .map and *.dSYM), only inside a
//                        build output folder (build, obj, CMakeFiles, cmake-build-*...): next to the library they are
//                        hashed like any other file; and the data files
//                        a script reads (a scan sees that a script calls eval or Function, never what text it gives them).
//                        A version cannot be accepted at all (the status is `incomplete`, only `folder` is offered, and a
//                        problem says why) when what runs cannot be told from the files: a gated file or a module it
//                        imports names a module in a way a scan cannot read (import(variable), a template string, an escape
//                        in the name, eval or Function); a tool, test or module is compiled bytecode (a `--release`
//                        export's FAQJSBC file), whose imports a scan cannot read; a module resolves outside the project
//                        folder; or a plugin build links to a folder outside the project.
//   folder               "my own project": trusted whatever changes in it, while factoria.json's `id` is the one it had
//                        when it was trusted (another project put in the same place asks again). A project without an `id`
//                        cannot be trusted by folder: the grant is refused with a hint to add one.
//
// A project with no plugins section, no tools and no tests has nothing to gate: project_trusted() is true for it, so a
// plain project never asks anything before it runs. That answer is about what runs code. What a model reads as instructions
// (AGENTS.md, CLAUDE.md, the project's skills) has its own, stricter one: project_in_trust_record() is true only for a project
// the person accepted (the record or FACTORIA_TRUSTED_PROJECTS); a downloaded project with nothing to gate is not in it, and the
// AI side presents its files to the model as data until `factoria trust` or the editor's dialog records it.
//
// Who may grant: ONLY C++ callers that a person drives (the editor's dialog, `factoria trust` at a terminal, and the
// project creators on this machine). No command, MCP tool or script API grants or forgets: `factoria call` runs commands
// as the user with every capability, so a command would let any script grant itself the trust. `project.trust_status`
// only reads. A program that has a shell of its own can still drive a terminal; the trust is the person's act in their own
// terminal or in the editor.
//
// What the trust protects against: a project's files running code by themselves, when a person or an AI only opens, builds
// or tests it (plugins, tools, tests and the modules they import). It does not stop a program that has a shell: an AI agent
// that may run commands can run anything the user can, trust or not.
//
// CI: the machine's owner names projects in the environment variable FACTORIA_TRUSTED_PROJECTS (a list of ABSOLUTE project
// folders separated by ';' on Windows and ':' elsewhere; a relative entry is ignored with a problem): those are trusted as
// `folder`. Only the plain `factoria` command line reads it (its main calls set_trusted_projects_env_honoured(true)).
// `factoria mcp`, `factoria dap` and the editor never do, since the AI client or code editor that starts them may take that
// environment from the project's own files (an `env` block of .mcp.json, a launch configuration): they call
// drop_trusted_projects_env(), which also removes it from their environment, so no process they start (a player, a
// `factoria` child, an AI agent and its MCP servers) inherits it. Every other program ignores it too (off by default).
// FACTORIA_PROJECT_TRUST_FILE (where the record is) is read by the plain `factoria` command line and by the tests only: a
// project's own settings (an `env` block of .mcp.json) could point an MCP server, a debug adapter or the editor at a record
// that says the project is trusted, so those three ignore it (and remove it from their environment) just as they do
// FACTORIA_TRUSTED_PROJECTS (a check given an EnvReader, ProjectTrustOptions::env, says so in `problems`; without one the
// ignored variable is simply never looked at). Where it is read, a record file that is inside the project folder
// once links and junctions are resolved, or whose path cannot be resolved, is not used for that project. Each of these is a
// line in `problems`.
//
// The scans are best effort. `scan_imports` and the capability scan read the source without running it, so a script can
// always hide what it does (code built from text, a regular expression that fools the masking, a name assembled at run
// time): it catches the plain cases and flags `eval`, `Function`, `.constructor` chains and the global object indexed by a
// built name as "may build code", which makes the project `incomplete` (folder trust only). It is a first filter and no
// guarantee: what protects the user is that the hashes decide and a person reads what is asked, and that a program
// that runs anything it likes (an agent with a shell) is out of scope.
//
// The decision is by hashes only. `declaredCapabilities` is a static, non-evaluating scan of the script source, for the
// person reading the dialog; it never decides anything.
#pragma once

#include <atomic>
#include <cstdint>
#include <filesystem>
#include <functional>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/js_capability_scan.h"
#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

struct EngineConfig;  // fa/runtime/engine.h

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
    bool recorded = false;  // there is an entry for this project in project-trust.json
    // The person accepted this project and what they accepted still holds: FACTORIA_TRUSTED_PROJECTS names it, or its entry is a
    // folder trust whose project id matches, or a version entry whose gated files are all as accepted. Unlike `trusted`, a project
    // with nothing to gate that nobody recorded is NOT in the record (source "nothing to gate"). The AI side asks this
    // (project_in_trust_record).
    bool inRecord = false;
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
    // The check was cancelled (ProjectTrustOptions::cancel) before it read everything: the rest of this status is partial
    // and says nothing about the project. Never part of to_json(): only a caller that cancels sees it.
    bool cancelled = false;

    Json to_json() const;  // camelCase; what `project.trust_status` returns
};

// The key of a project in the record (and of the AI settings in ai-trust.json, ai::ai_settings_trust_key): its canonical
// folder (absolute, links resolved) in UTF-8 with forward slashes and no trailing one. On macOS it is in lower case on every
// volume (a case-sensitive one too) and on Windows its ASCII letters are, since those file systems usually ignore case.
std::string project_trust_key(const std::filesystem::path& projectDir);
// The same folder without the case folding: the key of ai-trust.json's extension records (ai::canonical_project_key).
std::string project_canonical_folder(const std::filesystem::path& projectDir);
// factoria.json's `id` ("" when the project has none or the file cannot be read): a folder trust needs one.
std::string project_trust_id(const std::filesystem::path& projectDir);

// The whole picture. `platform` is the platform whose plugin libraries count ("" = this computer, runtime_platform()).
// Reads the record without writing it. It reads and hashes every gated file each time (no cache): call it when a project
// opens and when a person asks, off the UI thread for a big project.
ProjectTrustStatus project_trust_status(const std::filesystem::path& projectDir, const std::string& platform = {});

// Only the answer, as cheaply as it can be had: no gated item (true), FACTORIA_TRUSTED_PROJECTS (where honoured) or
// `folder` mode with the same project id (true, nothing is hashed), else true only while every hash is as accepted (stops
// at the first one that is not). A file is not read again while its size, modification time, change time and file id (inode
// and device; the file index on Windows) are those this process saw when it hashed it, and both times were more than two
// seconds old then: an overwrite that keeps the size and the modification time (an archive extract, cp -p) still moves the
// change time. A damaged record or a folder that cannot be read answer false.
bool project_trusted(const std::filesystem::path& projectDir, const std::string& platform = {});

// Whether the person accepted this project: true only when it is in the record (a folder entry whose project id still matches, or
// a version entry whose gated files are as accepted) or named by FACTORIA_TRUSTED_PROJECTS (where honoured); false for a project
// with nothing to gate that nobody recorded, which project_trusted() answers true for. The AI side uses this one (a model reads a
// project's AGENTS.md, CLAUDE.md and skills as instructions only in such a project); project_trusted() keeps its meaning for the
// engine, scripts, tests, project tools and the editor's run gate. As cheap as project_trusted(): the same hash cache, nothing
// is hashed for a folder entry or the environment variable. A damaged record or an unreadable folder answer false. It does not keep the
// plugin libraries' hashes for plugin_library_unchanged (project_trusted does).
bool project_in_trust_record(const std::filesystem::path& projectDir, const std::string& platform = {});

// What a caller can hand to a check besides the project.
//   cancel   when it becomes true the check ends at the next file or folder entry it reaches (a single file that is being
//            hashed is read to its end first); the status has `cancelled` set and `trusted` false, and nothing is kept
//            about the project. A host that closes a project while a big one is being hashed sets it and joins the thread.
//   env      reads the environment variables the trust looks at (FACTORIA_TRUSTED_PROJECTS, FACTORIA_PROJECT_TRUST_FILE)
//            from this function instead of the process (nullopt = not set), so a test can try values without changing the
//            environment that the engine's other threads read. The rules about who honours a variable still apply.
//   afterFile  called on the checking thread after each file a plugin build's hash or the import scan read (not the other
//            files of the project); a test sets `cancel` from it to end a check in the middle.
using EnvReader = std::function<std::optional<std::string>(const char* name)>;
struct ProjectTrustOptions {
    const std::atomic<bool>* cancel = nullptr;
    EnvReader env;
    std::function<void()> afterFile;
};
ProjectTrustStatus project_trust_status(const std::filesystem::path& projectDir, const std::string& platform,
                                        const ProjectTrustOptions& options);

// The same-bytes check of a plugin library (EngineConfig::pluginLibraryUnchanged). When the last project_trusted() answer
// for `projectDir` that was true read the hashes of the plugin builds (a `version` trust), it kept the SHA-256 of every file
// of them in this process; this hashes `file` again, right before the engine opens it, and says false (with `why`) when it
// is no longer the file those hashes were made of, so a library swapped between the trust check and the load never runs.
// True for a file that check did not hash (a `folder` or environment trust, which accepts whatever changes; a file the hash
// skips). The window between this hash and the loader's open is the loader's (a path is opened, not a handle).
bool plugin_library_unchanged(const std::filesystem::path& projectDir, const std::filesystem::path& file,
                              std::string& why);

// Whether this process reads FACTORIA_TRUSTED_PROJECTS (default false). Only the `factoria` command line's main sets it.
void set_trusted_projects_env_honoured(bool honoured);
bool trusted_projects_env_honoured();
// Turns that off and removes FACTORIA_TRUSTED_PROJECTS from this process's environment, so nothing it starts inherits it.
// It does the same for FACTORIA_PROJECT_TRUST_FILE (trust_file_env_honoured() turns false: the record is then the one of
// the user settings folder; set_project_trust_file_for_test still works). `factoria mcp`, `factoria dap` and the editor call
// it first, before they start any thread.
void drop_trusted_projects_env();
// Whether this process reads FACTORIA_PROJECT_TRUST_FILE (default true: the factoria command line and the tests). Only
// drop_trusted_projects_env turns it off; tests that call that put it back with set_trust_file_env_honoured(true).
bool trust_file_env_honoured();
void set_trust_file_env_honoured(bool honoured);
// Tests: how old a file's times must be before project_trusted keeps its hash (seconds; < 0 = the default 2 s).
void set_project_trust_cache_settle_for_test(double seconds);
// Tests: how many files this process has read to hash them (a cache hit does not count), to show that a check reuses what an
// earlier one hashed.
std::uint64_t project_trust_files_hashed_for_test();

// Records the acceptance of the project as it is now (`Version`: the hashes of this moment, read again without a cache, and
// refused while the status is `incomplete`; `Folder`: whatever changes, with factoria.json's id, refused when it has none).
// Under the repo's lock for the read-modify-write; a lock that cannot be taken, or a record that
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
// (command_caller() is User) AND no other command is running on this thread (command_call_depth() is at most 1: the CLI's
// `factoria call`, the editor's console and menus). What that guards, exactly: a project.create that another command or a
// project's tool makes through the registry (a tool a person runs from the editor is the User too, and may hold
// writeAnywhere) grants nothing. A command that script code calls (a tool, a test that
// `factoria test` or the debug adapter runs at depth 1, a game script) is refused too: the script system raises
// script_code_running() around every command it hands to the registry. And never when the
// new folder is inside a project that is not trusted (an AI working in a downloaded project must not make itself a trusted
// folder there). A creation with `force` (into a folder that may hold someone else's files) never calls it. True when it
// granted.
bool trust_project_created_by_command(const std::filesystem::path& projectDir);

// Where the record is: set_project_trust_file_for_test(path) points it at `path` (tests; "" goes back to the default),
// else the environment variable FACTORIA_PROJECT_TRUST_FILE (an absolute path; the test executables point it at a file of
// their own process, cmake/doctest_main.cpp, and add_test at one per test, both with FACTORIA_AI_CONFIG in the same
// folder, so a test run never writes the user's real record), else <user_config_dir>/project-trust.json. For one project the rules above may ignore the variable.
void set_project_trust_file_for_test(const std::string& path);
std::string project_trust_file();

// What every host that starts an Engine of a project calls before Engine::init (the CLI's sessions and runs, the editor,
// the MCP server, DAP, the helpers that draw with an engine): sets EngineConfig::projectTrusted to project_trusted(projectDir)
// and EngineConfig::pluginLibraryUnchanged to plugin_library_unchanged, so the project's native plugins are opened only
// when it is trusted, and only the files that were checked. `projectDir` is the text the engine gets as EngineConfig::projectDir, read as UTF-8 (text that is not UTF-8 is read in the system code page, as fs::path_from_utf8 does). The answer is asked when the engine starts
// its plugins (once, and only when the project has plugins for this platform), not here. The exported player does not call
// this: it sets projectTrusted to return true only for the game that sits next to its own executable (an export).
void apply_project_trust(EngineConfig& cfg, const std::string& projectDir);

// The static scan of the capabilities a source declares (scan_declared_capabilities, DeclaredCapabilities) lives in
// fa/core/js_capability_scan.h: the script system applies the same rule before it evaluates a tool or runs a test.

// The modules a source names: the specifiers of its static imports and re-exports (`import x from "a"`, `import "a"`,
// `export * from "a"`) and of import("literal") calls, as written, in source order, each once. `opaque` when it names a
// module in a way that cannot be read without running it: import() of anything but a plain string, a specifier with an
// escape or a line break in it ("\x2e/a.js"), eval(...) or Function(...). Never evaluates the source.
struct ImportScan {
    std::vector<std::string> specifiers;
    bool opaque = false;
};
ImportScan scan_imports(const std::string& source);

}  // namespace fa
