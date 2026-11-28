// project.trust_status (fa/tooling/project_trust.h). Read-only on purpose: there is no command that grants the trust.
#include "fa/core/capability.h"
#include "fa/core/command.h"
#include <filesystem>
#include "fa/tooling/project_trust.h"
#include "fa/tooling/tooling.h"

namespace fa {

void register_project_trust_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "project.trust_status";
    info.category = "project";
    info.readOnly = true;
    info.summary = "Say whether this project may run its native plugins, tools and tests, and what changed since you accepted it.";
    info.description =
        "Returns {trusted, mode (\"version\" | \"folder\"), recorded, source (\"record\" | \"environment\" | \"nothing to gate\" | "
        "\"none\"), when, projectKey, needsDecision, items[], changes[], howToTrust, problems[]}. `items` lists what a person "
        "must accept: the plugins section of factoria.json, each plugin's native library (with its path, `outsideProject` for an "
        "absolute path or a ${NAME}), every tools/**/*.js and every tests/**/*.test.js, each with its SHA-256 (\"\" when the "
        "file is not there), the `declaredCapabilities` a static scan of the source reads (display only, never the decision; "
        "[\"unknown\"] when the source does not say it plainly), `wide` (asks for more than read and state) and a `status` "
        "against what was accepted (unchanged, new, changed, missing). `changes` says in words what is new or changed since the "
        "person accepted; `howToTrust` is the exact command line. Only a person grants the trust (`factoria trust` at a "
        "terminal, or the editor's dialog): no command does, so an AI cannot trust what it just wrote. Example: {}.";
    info.inputSchema = Json::parse(R"({"type":"object","additionalProperties":false,"properties":{}})");
    registry.add(info, [projectDir](const Json&) {
        return project_trust_status(std::filesystem::path(projectDir)).to_json();
    });
    declare_command_capabilities(registry, {{"project.trust_status", capability_sets::reads()}});
}

}  // namespace fa
