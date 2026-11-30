// project.trust_status (fa/tooling/project_trust.h). Read-only on purpose: there is no command that grants the trust.
#include <filesystem>

#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/tooling/project_trust.h"
#include "fa/tooling/tooling.h"

namespace fa {

void register_project_trust_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "project.trust_status";
    info.category = "project";
    info.readOnly = true;
    info.summary =
        "Say whether this project may run its native plugins, tools and tests, and what changed since you accepted it.";
    info.description =
        "Returns {trusted, mode (\"version\" | \"folder\"), recorded, inRecord (the person accepted it: false for "
        "\"nothing to gate\" that nobody recorded), source (\"record\" | \"environment\" | "
        "\"nothing to gate\" | \"none\"), when, projectKey, needsDecision, incomplete, items[], changes[], howToTrust, "
        "problems[]}. `items` lists what a person must accept: the plugins section of factoria.json, each plugin's "
        "native library (with its path, `outsideProject` for an absolute path or a ${NAME}), every tools/**/*.js the "
        "tool loader loads, every tests/**/*.test.js the test runner runs, and every module they import (kind "
        "\"module\", with `importedBy`; a module outside the project folder is `outsideProject`; when a script "
        "names a module in a way a static scan cannot read, every *.js of the project, importedBy "
        "[\"(every script)\"]; those two, a compiled bytecode script and a folder linked out of the project make "
        "the status `incomplete`). Only a person grants the trust (`factoria trust` in their own terminal, or the "
        "editor's dialog): no command, MCP tool or script API does. Example: {}. The fields: below, and "
        "docs/EXTENDING.md, \"G.5 Project trust\"." FA_COMMAND_DETAILS
        "Each item has its SHA-256 (\"\" when the file is not there), the `declaredCapabilities` a static scan of a "
        "tool or test reads (display only, never the decision; [\"unknown\"] when the source does not say it "
        "plainly), `wide` (asks for more than read and state; a module: a wide tool or test imports it) and a "
        "`status` against what was accepted (unchanged, new, changed, missing). `changes` says in words what is new "
        "or changed since the person accepted; `incomplete` is true when the scan cannot tell exactly what would run "
        "(then the project can be trusted only as a folder, and `problems` says why); `howToTrust` is the exact "
        "command line; `problems` names "
        "why the status is incomplete, an environment variable that was ignored (FACTORIA_TRUSTED_PROJECTS outside "
        "the factoria command line, a FACTORIA_PROJECT_TRUST_FILE inside the project) or a damaged record.";
    info.inputSchema = Json::parse(R"({"type":"object","additionalProperties":false,"properties":{}})");
    registry.add(info,
                 [projectDir](const Json&) { return project_trust_status(fs::path_from_utf8(projectDir)).to_json(); });
    declare_command_capabilities(registry, {{"project.trust_status", capability_sets::reads()}});
}

}  // namespace fa
