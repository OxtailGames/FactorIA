// validator: runs `platform.serve_validator` in the foreground until Ctrl+C or SIGTERM (a server has to stay in a process; the
// command of the registry is the capability, this is the smallest way to keep a process around it). docs/platform/PLATFORM_VALIDATOR.md.
#include <chrono>
#include <csignal>
#include <iostream>
#include <thread>

#include "common.h"
#include "fa/core/command.h"
#include "fa/tooling/validator.h"

namespace fa::cli {

namespace {

volatile std::sig_atomic_t g_stop = 0;

extern "C" void on_stop_signal(int) { g_stop = 1; }

}  // namespace

Command make_validator_command() {
    Command c;
    c.name = "validator";
    c.summary = "Run the purchase validator: checks store purchases and signs what the game may grant.";
    c.usage = "--data-dir DIR (--project DIR | --game-id ID) [--config FILE] [--host ADDR] [--port N] [--json]";
    c.details =
        "Starts `platform.serve_validator` and stays until Ctrl+C or SIGTERM. The server speaks plain HTTP/1.1: put a "
        "TLS\n"
        "terminator (nginx, Caddy, a cloud load balancer) in front of it and write its https address in the game's\n"
        "platform.validator.url. The answers are signed with the project's signing key (the key store of the machine "
        "that\n"
        "has it, or the environment variable FACTORIA_PACK_SIGNING_SEED with --game-id on a server that never sees "
        "the\n"
        "project). Every grant is appended to <data-dir>/grants.jsonl before the answer leaves. --config names the\n"
        "validator.json with the store checks (without it every purchase is refused). Listening on a host other than\n"
        "127.0.0.1 is the `publish` capability of the command; the CLI user has it.";
    c.flags = {
        {"data-dir", "DIR", "Folder of the journal of grants (created when missing). Required."},
        {"project", "DIR", "A folder with factoria.json: its id and signing key. Default: the project here, if any."},
        {"game-id", "ID", "Instead of --project: the game's id; the key comes from FACTORIA_PACK_SIGNING_SEED."},
        {"config", "FILE", "The server's validator.json (store settings and credentials; keep it out of the project)."},
        {"host", "ADDR", "IPv4 address to listen on (default 127.0.0.1; 0.0.0.0 = every interface)."},
        {"port", "N", "TCP port (default 8787)."},
        {"json", "", "Print the started status as JSON."}};
    c.examples = {
        "factoria validator --data-dir ./validator-data --project .",
        "FACTORIA_PACK_SIGNING_SEED=... factoria validator --data-dir /var/lib/fa-validator --game-id com.example.game "
        "--config /etc/fa-validator/validator.json --port 8787"};
    c.maxPositional = 0;
    c.run = [](Context& ctx) {
        CommandRegistry registry;
        register_validator_commands(registry, "");
        Json args = Json::object();
        args["port"] = ctx.args.integer("port", 8787);
        args["host"] = ctx.args.str("host", "127.0.0.1");
        const std::string dataDir = ctx.args.str("data-dir");
        if (dataDir.empty())
            throw UsageError("--data-dir is required: the validator keeps its journal of grants there.",
                             "Example: factoria validator --data-dir ./validator-data --project .");
        args["dataDir"] = dataDir;
        for (const auto& [flag, key] : {std::pair<const char*, const char*>{"config", "config"},
                                        {"project", "projectDir"},
                                        {"game-id", "gameId"}})
            if (ctx.args.has(flag)) args[key] = ctx.args.str(flag);
        if (!args.contains("projectDir") && !args.contains("gameId")) args["projectDir"] = ".";
        const CommandResult started = registry.call("platform.serve_validator", args);
        if (!started.ok)
            throw CliError(started.error.value("message", std::string("the validator did not start")),
                           started.error.value("hint", std::string()));
        if (ctx.args.has("json")) {
            print_json(ctx.out, started.result);
        } else {
            ctx.out << "Validator for " << started.result.value("gameId", std::string()) << " (key "
                    << started.result.value("keyId", std::string()) << ") listening on "
                    << started.result.value("url", std::string())
                    << "\n  journal: " << started.result.value("journal", std::string()) << "\n";
            if (started.result.contains("warnings"))
                for (const Json& w : started.result["warnings"])
                    ctx.out << "  warning: " << w.get<std::string>() << "\n";
            ctx.out << "Plain HTTP: put a TLS terminator in front of it. Ctrl+C stops it." << std::endl;
        }
        g_stop = 0;
        const auto oldInt = std::signal(SIGINT, on_stop_signal);
        const auto oldTerm = std::signal(SIGTERM, on_stop_signal);
        while (g_stop == 0) std::this_thread::sleep_for(std::chrono::milliseconds(200));
        std::signal(SIGINT, oldInt);
        std::signal(SIGTERM, oldTerm);
        validator_shutdown();
        ctx.out << "Validator stopped." << std::endl;
        return 0;
    };
    return c;
}

}  // namespace fa::cli
