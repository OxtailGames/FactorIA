#include "fa/core/engine_version.h"
#include "fa/cli/cli.h"

#include <algorithm>
#include <cstdlib>
#include <iostream>
#include <optional>
#include <sstream>

#include "common.h"
#include "fa/ai/config.h"
#include "fa/core/build_info.h"
#include "fa/core/command.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/tooling/project_trust.h"

namespace fa::cli {

namespace {

Command make_version_command() {
    Command c;
    c.name = "version";
    c.summary = "Print the engine version.";
    c.flags = {{"json", "", "Machine-readable output."}};
    c.examples = {"factoria version", "factoria --version"};
    c.run = [](Context& ctx) {
        bool editor = false;
#ifdef FA_WITH_EDITOR
        editor = true;
#endif
        if (ctx.args.has("json")) {
            print_json(ctx.out, Json::object({{"name", "factoria"},
                                              {"version", FA_ENGINE_VERSION},
                                              {"build", fa::build_fingerprint()},
                                              {"editor", editor}}));
            return 0;
        }
        ctx.out << "factoria " << FA_ENGINE_VERSION << " (build " << fa::build_fingerprint() << ")\n";
        return 0;
    };
    return c;
}

std::vector<Command> build_commands() {
    std::vector<Command> v;
    v.push_back(make_new_command());
    v.push_back(make_templates_command());
    v.push_back(make_run_command());
    v.push_back(make_screenshot_command());
    v.push_back(make_test_command());
    v.push_back(make_validate_command());
    v.push_back(make_call_command());
    v.push_back(make_session_command());
    v.push_back(make_commands_command());
    v.push_back(make_api_command());
    v.push_back(make_mcp_command());
    v.push_back(make_dap_command());
    v.push_back(make_ai_command());
    v.push_back(make_feedback_command());
    v.push_back(make_hooks_command());
    v.push_back(make_trust_command());
    v.push_back(make_validator_command());
    v.push_back(make_relay_command());
    v.push_back(make_docs_command());
    v.push_back(make_editor_command());
    v.push_back(make_export_command());
    v.push_back(make_setup_command());
    v.push_back(make_version_command());
    return v;
}

std::string top_help(const std::vector<Command>& cmds) {
    std::ostringstream o;
    o << "factoria " << FA_ENGINE_VERSION
      << " - the FactorIA developer tool (create, run, test, MCP server, AI agent)\n\n"
      << "Usage:\n  factoria <command> [options]\n\nCommands:\n"
      << format_command_list(cmds) << "  help       Show help for a command (factoria help run)\n"
      << "\nTypical AI workflow:\n"
      << "  factoria new my-game && cd my-game\n"
      << "  factoria validate && factoria test\n"
      << "  factoria run --headless --frames 120 --screenshot-at 60 --json\n"
      << "  factoria mcp                         # expose everything to an MCP client\n"
      << "\nEvery command has --help with examples. Exit codes: 0 ok, 1 failure, 2 usage error.\n";
    return o.str();
}

std::vector<std::string> names_of(const std::vector<Command>& cmds) {
    std::vector<std::string> n;
    for (const auto& c : cmds)
        if (!c.hidden) n.push_back(c.name);
    n.push_back("help");
    return n;
}

int usage_error(std::ostream& err, const std::string& path, const UsageError& e) {
    err << "error: " << e.what() << "\n";
    if (!e.hint.empty()) err << "  hint: " << e.hint << "\n";
    if (!path.empty()) err << "Run 'factoria " << path << " --help' for usage and examples.\n";
    return 2;
}

}  // namespace

int cli_main(const std::vector<std::string>& args, std::ostream& out, std::ostream& err, std::istream& in) {
    static const std::vector<Command> commands = build_commands();
    if (args.empty()) {
        out << top_help(commands);
        return 0;
    }
    const std::string& first = args[0];
    if (first == "--version" || first == "-V") {
        out << "factoria " << FA_ENGINE_VERSION << "\n";
        return 0;
    }
    if (first == "--help" || first == "-h") {
        out << top_help(commands);
        return 0;
    }

    std::vector<std::string> rest(args.begin() + 1, args.end());
    const bool isHelp = first == "help";
    if (isHelp) {
        if (rest.empty()) {
            out << top_help(commands);
            return 0;
        }
    }
    const std::string wanted = isHelp ? rest[0] : first;
    if (isHelp) rest.erase(rest.begin());

    const Command* cmd = nullptr;
    for (const auto& c : commands)
        if (c.name == wanted) cmd = &c;
    if (!cmd) {
        err << "error: unknown command '" << wanted << "'.\n  hint: " << did_you_mean(wanted, names_of(commands))
            << "\nRun 'factoria help' for the list.\n";
        return 2;
    }
    std::string path = cmd->name;

    // Descend into subcommands.
    while (!cmd->subs.empty() && !rest.empty() && rest[0].rfind("-", 0) != 0) {
        const Command* sub = nullptr;
        for (const auto& s : cmd->subs)
            if (s.name == rest[0]) sub = &s;
        if (!sub) {
            if (cmd->run && !isHelp) break;  // group with a default action (docs <name>)
            std::vector<std::string> names;
            for (const auto& s : cmd->subs) names.push_back(s.name);
            err << "error: unknown subcommand '" << rest[0] << "' for 'factoria " << path
                << "'.\n  hint: " << did_you_mean(rest[0], names) << "\n";
            return 2;
        }
        cmd = sub;
        path += " " + sub->name;
        rest.erase(rest.begin());
    }

    // With --json a failure is a JSON object on stdout too (report_failure), bad arguments included.
    const bool json = std::find(rest.begin(), rest.end(), "--json") != rest.end();
    try {
        // A `factoria mcp` started for a critic or reviewer (FACTORIA_ROLE) serves only what observes and plays, as with --read-only
        // (the commands of `call` and `session` are filtered where they are registered, register_cli_commands).
        if (cmd->name == "mcp") {
            const char* role = std::getenv(kRoleEnvVar);
            if (role && ai::is_review_role(role) && std::find(rest.begin(), rest.end(), "--read-only") == rest.end())
                rest.push_back("--read-only");
        }
        bool help = false;
        Args parsed = parse_args(*cmd, rest, path, help);
        if (help || isHelp) {
            out << format_help(*cmd, path);
            return 0;
        }
        if (!cmd->run) {
            err << "error: 'factoria " << path << "' needs a subcommand.\n\n" << format_help(*cmd, path);
            return 2;
        }
        // The MCP server, the debug adapter and the editor never read FACTORIA_TRUSTED_PROJECTS, and nothing they start
        // inherits it: an AI client (or a project's own client settings) sets the environment of the servers it starts
        // (fa/tooling/project_trust.h). Only when the command runs: `--help` changes nothing in the process.
        if (const std::string top = path.substr(0, path.find(' ')); top == "mcp" || top == "dap" || top == "editor")
            drop_trusted_projects_env();
        LogLevel level = LogLevel::Warn;
        if (parsed.has("log-level") && !parse_log_level(parsed.str("log-level"), level))
            throw UsageError("Unknown log level '" + parsed.str("log-level") + "'.",
                             "Valid: trace, debug, info, warn, error.");
        set_log_level(level);
        Context ctx{out, err, in, std::move(parsed), cmd, path};
        // Started by an AI agent (FACTORIA_CALLER, set on the CLI agents factoria launches): every command this process runs
        // is the agent's call, not the user's, on any thread (`factoria call ai.settings.set` with scope "user" is refused).
        // The editor is the user's own tool: one an agent opens is still the user's window.
        std::optional<CommandCallerFloor> floor;
        if (cmd->name != "editor") {
            if (const auto fromEnv = command_caller_from_env()) floor.emplace(*fromEnv);
        }
        // The same for what the role may do (FACTORIA_CAPABILITIES, with FACTORIA_ROLE for the words of a refusal): a `factoria mcp`
        // or `factoria call` that a read-only role's CLI starts cannot do more than the role.
        std::optional<CommandCapabilityFloor> capabilityFloor;
        if (cmd->name != "editor") {
            if (const auto granted = command_capabilities_from_env()) {
                const char* role = std::getenv(kRoleEnvVar);
                const std::string roleName = role ? role : "";
                capabilityFloor.emplace(*granted, ai::role_denial_hint(roleName));
            }
        }
        return cmd->run(ctx);
    } catch (const UsageError& e) {
        if (json) print_json_error(out, "invalid_argument", e.what(), e.hint);
        return usage_error(err, path, e);
    } catch (const CliError& e) {
        if (json) print_json_error(out, "failed", e.what(), e.hint);
        return report_failure(err, e.what(), e.hint);
    } catch (const std::exception& e) {
        const std::string
            message = std::string("internal error: ") + e.what(),
            hint = "This is a bug in factoria; please report it with 'factoria feedback add --category tooling ...'.";
        if (json) print_json_error(out, "internal", message, hint);
        return report_failure(err, message, hint);
    }
}

int cli_main(const std::vector<std::string>& args, std::ostream& out, std::ostream& err) {
    return cli_main(args, out, err, std::cin);
}

}  // namespace fa::cli
