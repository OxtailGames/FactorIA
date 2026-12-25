// relay: runs `net.serve_relay` in the foreground until Ctrl+C or SIGTERM. docs/NETWORKING_REALTIME.md, "A relay".
#include <chrono>
#include <csignal>
#include <cstdlib>
#include <iostream>
#include <thread>

#include "common.h"
#include "fa/core/command.h"
#include "fa/core/strings.h"
#include "fa/tooling/relay_server.h"

namespace fa::cli {

namespace {

volatile std::sig_atomic_t g_stop = 0;

extern "C" void on_relay_stop(int) { g_stop = 1; }

constexpr const char* kTokenEnv = "FACTORIA_RELAY_TOKEN";

}  // namespace

Command make_relay_command() {
    Command c;
    c.name = "relay";
    c.summary = "Run a relay: rooms by code for games whose host and players cannot reach each other.";
    c.usage =
        "[--host ADDR] [--port N] [--web-port N | --no-web] [--token-file FILE] [--origins LIST] [--lobbies] [--json]";
    c.details =
        "Starts `net.serve_relay` and stays until Ctrl+C or SIGTERM. Games reach it over UDP (RelayOptions::server\n"
        "\"host:7778\") or, on the web, over WebSocket (\"wss://host\", with a TLS terminator in front of port 7779).\n"
        "What it passes on is sealed between the players: when the clients pin the host's key (serverKey), the relay\n"
        "cannot read or change it. With a token (--token-env, --token-file, or the environment variable\n"
        "FACTORIA_RELAY_TOKEN when neither is given) only a host that knows it makes rooms. Listening on anything but "
        "127.0.0.1 or ::1 is the `publish` capability of the command; the\n"
        "CLI user has it.";
    c.flags = {
        {"host", "ADDR", "IP address to listen on (default 127.0.0.1; 0.0.0.0 = every IPv4; * = IPv4 and IPv6)."},
        {"port", "N", "UDP port (default 7778)."},
        {"web-port", "N", "TCP port of the WebSocket entrance (default 7779)."},
        {"no-web", "", "No WebSocket entrance."},
        {"token-env", "NAME", "Environment variable with the secret a host needs to make a room."},
        {"token-file", "FILE", "File whose first line is that secret."},
        {"origins", "LIST", "Web origins allowed on the WebSocket entrance, separated by commas (* = any)."},
        {"trusted-proxies", "LIST", "Addresses of TLS terminators that send X-Forwarded-For, separated by commas."},
        {"max-rooms", "N", "Rooms at a time (default 100)."},
        {"max-peers", "N", "Clients of one room (default 16, at most 32)."},
        {"max-per-address", "N", "Hosts and clients of one address (default 8)."},
        {"max-kbytes", "N", "Kilobytes per second passed on for one room (default 1024)."},
        {"idle-seconds", "N", "A peer silent for this long leaves (default 30)."},
        {"lobbies", "", "Also serve lobbies (net.lobby, net.quickMatch) on the same ports."},
        {"max-lobbies", "N", "Lobbies at a time (default 1000)."},
        {"json", "", "Print the started status as JSON."}};
    c.examples = {"factoria relay",
                  "FACTORIA_RELAY_TOKEN=... factoria relay --host \"*\" --origins https://game.example"};
    c.maxPositional = 0;
    c.run = [](Context& ctx) {
        CommandRegistry registry;
        register_relay_commands(registry);
        Json args = Json::object();
        args["host"] = ctx.args.str("host", "127.0.0.1");
        args["port"] = ctx.args.integer("port", 7778);
        args["webPort"] = ctx.args.integer("web-port", 7779);
        if (ctx.args.has("no-web")) args["web"] = false;
        if (ctx.args.has("lobbies")) args["lobbies"] = true;
        for (const auto& [flag, key] :
             {std::pair<const char*, const char*>{"token-env", "tokenEnv"}, {"token-file", "tokenFile"}})
            if (ctx.args.has(flag)) args[key] = ctx.args.str(flag);
        if (!args.contains("tokenEnv") && !args.contains("tokenFile")) {
            const char* value = std::getenv(kTokenEnv);
            if (value && *value) args["tokenEnv"] = kTokenEnv;
        }
        for (const auto& [flag, key] :
             {std::pair<const char*, const char*>{"origins", "origins"}, {"trusted-proxies", "trustedProxies"}}) {
            if (!ctx.args.has(flag)) continue;
            Json list = Json::array();
            for (const std::string& item : split(ctx.args.str(flag), ','))
                if (!item.empty()) list.push_back(item);
            args[key] = list;
        }
        for (const auto& [flag, key] : {std::pair<const char*, const char*>{"max-rooms", "maxRooms"},
                                        {"max-peers", "maxPeersPerRoom"},
                                        {"max-per-address", "maxConnectionsPerAddress"},
                                        {"max-kbytes", "maxKilobytesPerSecondPerRoom"},
                                        {"idle-seconds", "idleSeconds"},
                                        {"max-lobbies", "maxLobbies"}})
            if (ctx.args.has(flag)) args[key] = ctx.args.integer(flag, 0);
        const CommandResult started = registry.call("net.serve_relay", args);
        if (!started.ok)
            throw CliError(started.error.value("message", std::string("the relay did not start")),
                           started.error.value("hint", std::string()));
        if (ctx.args.has("json")) {
            print_json(ctx.out, started.result);
        } else {
            ctx.out << "Relay on " << started.result.value("host", std::string()) << ", UDP port "
                    << started.result.value("port", 0);
            if (started.result.contains("webPort"))
                ctx.out << ", WebSocket port " << started.result.value("webPort", 0);
            if (started.result.value("lobbies", false)) ctx.out << ", with lobbies";
            ctx.out << (started.result.value("tokenRequired", false) ? ", rooms need the token" : "") << "\n";
            if (started.result.contains("warnings"))
                for (const Json& w : started.result["warnings"])
                    ctx.out << "  warning: " << w.get<std::string>() << "\n";
            ctx.out << "Ctrl+C stops it." << std::endl;
        }
        g_stop = 0;
        const auto oldInt = std::signal(SIGINT, on_relay_stop);
        const auto oldTerm = std::signal(SIGTERM, on_relay_stop);
        while (g_stop == 0) std::this_thread::sleep_for(std::chrono::milliseconds(200));
        std::signal(SIGINT, oldInt);
        std::signal(SIGTERM, oldTerm);
        relay_shutdown();
        ctx.out << "Relay stopped." << std::endl;
        return 0;
    };
    return c;
}

}  // namespace fa::cli
