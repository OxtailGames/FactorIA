// project.live and devices.list (fa/tooling/live_host.h).
#include <atomic>

#include "fa/core/capability.h"
#include "fa/tooling/live_host.h"
#include "util.h"

namespace fa {
namespace {

std::atomic<bool> g_oneShot{false};

void require_living_process(const char* command) {
    if (!g_oneShot.load()) return;
    throw CommandError("failed",
                       std::string(command) + " needs a process that stays alive: `factoria call` ends as soon as the "
                                              "command returns, and the server with it.",
                       "Run `factoria session --project <game>` and send {\"command\":\"project.live\"}, or call it "
                       "from `factoria mcp` or the editor.");
}

}  // namespace

void set_live_one_shot(bool oneShot) { g_oneShot = oneShot; }

void register_live_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "project.live";
    info.category = "project";
    info.readOnly = false;
    info.summary = "Send changed scripts and scenes to a game that is running in a development player, without "
                   "restarting it.";
    info.description =
        "Starts a server inside this process that development players (factoria_player_dev) connect to, and watches "
        "the project: a changed script reloads (behaviours are made again, entities and components stay), a changed "
        "scene arrives as a patch (what the game moved and the edit did not touch keeps its value), or the scene is "
        "loaded again when a patch cannot say the change, and tables, locales and prefab files reload. Textures, "
        "models, sounds and shaders are not sent yet. Returns {running, lan, port, urls[], pairingFile, devices[], "
        "notSent[], restartNeeded, problems[]}. Start the player with `factoria_player_dev <project> --live "
        "<pairingFile>`." FA_COMMAND_DETAILS
        "The player dials the computer (it never listens). It listens on 127.0.0.1 unless `lan` is true. Both sides "
        "prove they hold the token in the pairing file before anything else is accepted; the token stays the same "
        "for the project and is never in a result or a log: give the device the file. The traffic is not encrypted, "
        "only authenticated: use lan on a network you trust. The server lives in the process that runs it (the "
        "editor, `factoria mcp`, `factoria session`); a one-shot `factoria call` cannot run it. The device's log and "
        "script errors come back to this log with category \"device\". Calling it again returns the current status; it "
        "restarts the server (and drops the devices) only for a `lan` or `port` other than the running one. "
        "Details: docs_read {\"name\":\"live-edits\"}.";
    info.inputSchema = Json::parse(R"({
      "type":"object",
      "additionalProperties":false,
      "properties":{
        "lan":{"type":"boolean","description":"Listen on every network interface so a phone or another computer on the same network can connect. false: only this computer (127.0.0.1, also a USB device through `adb reverse`). Left out: what the running server has, else false. true needs the publish capability."},
        "port":{"type":"integer","minimum":0,"maximum":65535,"description":"The TCP port. Left out or 0: the running server's; without one, the one the pairing file had when it is free, else any free port."},
        "stop":{"type":"boolean","description":"Stop the server and close its connections. Cannot be combined with the other arguments.","default":false}
      }})");
    registry.add(info, [projectDir](const Json& args) {
        require_living_process("project.live");
        LiveHost& host = live_host();
        // What is left out keeps what the running server of this project has.
        const std::optional<LiveOptions> running = host.serving();
        const bool lanGiven = args.contains("lan");
        LiveOptions o;
        o.projectDir = projectDir;
        o.lan = tooling_detail::arg_bool(args, "lan", running && running->projectDir == projectDir && running->lan);
        const long port = tooling_detail::arg_int(args, "port", 0);
        if (port < 0 || port > 65535)
            throw CommandError("invalid_argument", "/port must be from 0 to 65535",
                               "Leave it out to let the computer pick.");
        o.port = static_cast<int>(port);
        if (tooling_detail::arg_bool(args, "stop", false)) {
            if ((lanGiven && o.lan) || o.port != 0)
                throw CommandError("invalid_argument",
                                   std::string("/stop cannot be combined with /") +
                                       (lanGiven && o.lan ? "lan" : "port") + ": stopping takes no other argument.",
                                   "Call project.live {\"stop\":true} alone, or remove \"stop\" to start the server.");
            const bool was = host.running();
            host.stop();
            return Json::object({{"running", false}, {"stopped", was}});
        }
        // Listening on every network interface hands the project's files to whoever holds the token on the network.
        const bool served = host.serves(o);
        if (o.lan && (lanGiven || !served))
            require_capability(Capability::Publish, "project.live", "`lan: true` (serving the game to the network)");
        if (!served) {
            if (const Result<void> r = host.start(o); !r)
                throw CommandError("failed", r.error().message, r.error().hint);
        }
        return host.status();
    });

    CommandInfo list;
    list.name = "devices.list";
    list.category = "project";
    list.readOnly = true;
    list.summary = "The devices linked to project.live, what each one last applied and its script errors.";
    list.description =
        "Returns {running, devices[{id, name, platform, scene, state (\"upToDate\" or \"sending\"), lastResult {seq, "
        "files, scene (\"patched\", \"reloaded\" or \"\"), reason, entities {spawned, changed, destroyed}, notes[]}, "
        "scriptErrors[{file, line, column, message, seq (the last batch the game had applied when it happened)}]}], "
        "notSent[] (changed assets, which are not sent yet), "
        "restartNeeded (factoria.json changed), problems[] (files that were not sent and why)}. Without a running "
        "server it returns {running:false, devices:[]}.";
    list.inputSchema = Json::parse(R"({"type":"object","additionalProperties":false,"properties":{}})");
    registry.add(list, [](const Json&) {
        require_living_process("devices.list");
        return live_host().status();
    });

    declare_command_capabilities(
        registry, {{"project.live", CapabilitySet{Capability::Read, Capability::WriteProject, Capability::Network}},
                   {"devices.list", CapabilitySet{Capability::Read}}});
}

}  // namespace fa
