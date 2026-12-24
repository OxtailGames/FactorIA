// Helpers shared by the CLI subcommands.
#pragma once

#include <filesystem>
#include <functional>
#include <iosfwd>
#include <memory>
#include <string>
#include <vector>

#include "args.h"
#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/validate.h"

namespace fa::cli {

// ---- command table (each defined in its cmd_*.cpp) ----
Command make_new_command();
Command make_templates_command();
Command make_validate_command();
Command make_export_command();
Command make_setup_command();
Command make_editor_command();
Command make_run_command();
Command make_screenshot_command();
Command make_test_command();
Command make_call_command();
Command make_session_command();
Command make_commands_command();
Command make_api_command();
Command make_mcp_command();
Command make_dap_command();
Command make_ai_command();
Command make_feedback_command();
Command make_docs_command();
Command make_hooks_command();
Command make_trust_command();
Command make_validator_command();
Command make_relay_command();
// Tests only: what `factoria trust` takes for "stdin is a terminal" (an empty function = ask the operating system).
void set_trust_terminal_probe_for_test(std::function<bool()> probe);

// ---- output ----
void print_json(std::ostream& out, const Json& j);  // pretty, newline-terminated
// "error: message\n  hint: ..." on `err`; returns 1.
int report_failure(std::ostream& err, const std::string& message, const std::string& hint = {});
// The same, and when the command runs with --json also {"ok": false, "error": {code, message, hint}} on stdout, so that
// whoever parses stdout always gets an object (docs/CLI.md). Commands use this one.
int report_failure(const Context& ctx, const std::string& message, const std::string& hint = {});
void print_json_error(std::ostream& out, const std::string& code, const std::string& message, const std::string& hint);
// `factoria test`: takes the fixed "(an exception was thrown inside the test; ...)" line out of a failed test's message and
// returns it ("" when the message has none). Only that line goes: what follows it (a watchdog explanation, an "also
// failed" text) stays in `message`.
std::string take_exception_hint(std::string& message);
// `factoria validate`: true when a message of the report (an issue at least 24 characters long, '\' and '/' alike) is
// inside the log line `logMessage`, so folding the line into the report would say it twice.
bool report_already_says(const ValidationReport& report, const std::string& logMessage);

// ---- paths ----
// Rule for every file path given to a CLI option (documented in docs/CLI.md, "Paths"):
//   INPUT files (--input, @args.json, --batch-file): an absolute path is used as it is; a relative one is looked up in
//     the current directory first (an existing file there wins), then in the project folder. resolve_input_path.
//   OUTPUT files (--state-out, --screenshot-pattern, --record-audio, --out): a relative path is relative to the
//     current directory, like any shell tool; the result reports the absolute path written. absolute_path.
//   The defaults of outputs live in the project (<project>/.factoria/...). Paths INSIDE engine commands (--scene, the
//   `path` argument of scene.load, game.screenshot...) are project-relative: that is the engine's VFS, not the shell's.
std::string absolute_path(const std::string& path);  // relative to cwd, normalised
// Finds the file named by an input option: absolute as is, else cwd then `projectDir` (skipped when empty). Throws a
// UsageError listing every location tried (and a close file name, if any) when none is a file. `what` names the
// file in the message, e.g. "the --input file".
std::string resolve_input_path(const std::string& path, const std::string& projectDir, const std::string& what);
// Project directory for a command: positional `posIndex`, else --project, else the project
// containing the cwd. Throws CliError when none (or when `required` and it is not a project).
std::string resolve_project_dir(const Context& ctx, std::size_t posIndex, bool required = true);
// Same as above but returns "" instead of throwing when nothing is found and no path was given.
// The project folder at or above `startDir` (or the current directory), in the command line's narrow path encoding;
// "" = none. find_project_root itself works in UTF-8.
std::string find_project_root_narrow(const std::string& startDir);
std::string current_project_root_narrow();
std::string find_project_dir_or_empty(const Context& ctx, std::size_t posIndex);
// Feedback file path of a project (honours factoria.json "feedbackFile").
std::string feedback_path(const std::string& projectDir);

// ---- engine sessions ----
enum class Gfx { Auto, None, Required };

struct SessionOptions {
    Gfx gfx = Gfx::Auto;  // Auto: headless GPU when available, else logic-only
    std::string scene;
    bool noScene = false;  // EngineConfig::noStartScene: an empty world, no scene script runs (--no-scene)
    int width = 0, height = 0;
    u64 seed = 1;
    std::string date;  // game.today() for the run, "YYYY-MM-DD" ("" = the fixed default 2026-01-01); --date
    bool hotReload = false;
    // Headless sessions simulate every frame but only draw on screenshots (see RenderMode::OnDemand) and keep
    // `storage.*` in memory. `--render-all` / `--persist-storage` turn these off.
    RenderMode renderMode = RenderMode::OnDemand;
    bool memoryStorage = true;
    std::shared_ptr<ScriptDebugger> scriptDebugger;  // debug the scripts of the session (`factoria dap`, test mode)
};

// The EngineConfig every project run starts from: projectDir, the shader compiler, the start scene and the seed.
EngineConfig project_engine_config(const std::string& projectDir, const std::string& scene, u64 seed = 1,
                                   const std::string& date = {});
// The --date flag: "" when absent, else the date checked with parse_calendar_date. A date that does not exist (2026-02-29) or
// is not YYYY-MM-DD throws a UsageError that says what is wrong and how to fix it, before any engine starts.
std::string date_flag(const Args& args);
inline const FlagSpec kDateFlag{
    "date", "YYYY-MM-DD[THH:MM[:SS]]",
    "The calendar date (and optionally the local time of day, default 00:00:00) game.today() answers (default "
    "2026-01-01: a run never reads the clock). A daily seed, a calendar event or a weekend bonus is tested by choosing "
    "the date. A replay (--input) carries its own date; --date overrides it."};
// Makes `cfg` a headless run (`factoria run --headless`, the debugger's headless mode): no window, no audio device,
// the fake platform backend (a development run never talks to a real store, docs/PLATFORM.md). Frames are simulated
// but drawn only on demand unless `renderAll`; `storage.*` stays in memory unless `persistStorage`.
void apply_headless_config(EngineConfig& cfg, bool renderAll, bool persistStorage);

// A headless Engine for a project (or, with an empty projectDir, a throw-away scratch project
// so that `commands`/`api` work anywhere). Commands of tooling/AI are NOT registered here.
class Session {
public:
    ~Session();
    Engine& engine() { return *engine_; }
    CommandRegistry& registry() { return engine_->commands(); }
    const std::string& project_dir() const { return projectDir_; }
    bool has_graphics() const { return graphics_; }
    bool scratch() const { return !scratchDir_.empty(); }

    static std::unique_ptr<Session> open(const std::string& projectDir,
                                         const SessionOptions& options);  // throws CliError

private:
    std::unique_ptr<Engine> engine_;
    std::string projectDir_;
    bool graphics_ = false;
    std::filesystem::path scratchDir_;
};

// Registers the full command set on `registry`: with an engine, register_project_commands (tooling, fs.*, docs.*,
// feedback.*, project.*) + ai.*; without one (no project: `factoria mcp` bootstrap) docs + project creation + ai.*.
// Session::open already registers the project commands, so this mostly adds ai.*.
void register_cli_commands(CommandRegistry& registry, const std::string& projectDir, Engine* engine);

// Runs tests/**/*.test.js on the engine's scripts.
// `testFiles`: files, folders or globs relative to the project (empty: every tests/**/*.test.js); throws CliError for a path
// that is not a test file.
TestReport run_project_tests(Engine& engine, const std::string& nameFilter,
                             const std::vector<std::string>& testFiles = {});

// --- batch / session helpers (cmd_session.cpp) ---
// Runs `{"command": "...", "args": {...}}` on `registry`; returns {"ok":true,"result":...} or
// {"ok":false,"error":{code,message,hint}}.
Json run_command_json(CommandRegistry& registry, const Json& request);

}  // namespace fa::cli
