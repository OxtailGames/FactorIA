// project.live and devices.list (fa/tooling/live_host.h).
#include <atomic>
#include <memory>

#include "fa/core/capability.h"
#include "fa/tooling/device_deploy.h"
#include "fa/tooling/live_host.h"
#include "live_internal.h"
#include "util.h"

namespace fa {
namespace {

std::atomic<bool> g_oneShot{false};

}  // namespace

void require_living_process(const std::string& command) {
    if (!g_oneShot.load()) return;
    throw CommandError("failed",
                       command + " needs a process that stays alive: `factoria call` ends as soon as the command "
                                 "returns, and the server with it.",
                       "Run `factoria session --project <game>` and send {\"command\":\"" + command +
                           "\"}, or call it from `factoria mcp` or the editor (Panels > Devices).");
}

void set_live_one_shot(bool oneShot) { g_oneShot = oneShot; }

void register_live_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "project.live";
    info.category = "project";
    info.readOnly = false;
    info.summary = "Send changed scripts, scenes and assets to a game that is running in a development player, without "
                   "restarting it.";
    info.description =
        "Starts a server inside this process that development players (factoria_player_dev) connect to, and watches "
        "the project: a changed script reloads (behaviours are made again, entities and components stay), a changed "
        "scene arrives as a patch (what the game moved and the edit did not touch keeps its value), or the scene is "
        "loaded again when a patch cannot say the change, and tables, locales and prefab files reload. A changed "
        "texture, model, sound, font, material or shader (compiled here for the device's graphics API) is read again "
        "by the running game; a file the device cannot read keeps the old one and says why in problems[]. Returns "
        "{running, lan, port, urls[], pairingFile, devices[], notSent[{path, reason}], restartNeeded, problems[]}. "
        "Start the player with `factoria_player_dev <project> --live <pairingFile>`." FA_COMMAND_DETAILS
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
            forget_deployed_devices();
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
        "notSent[{path, reason}] (assets a linked device does not get: over 128 MB, or an app older than this "
        "link), restartNeeded (factoria.json changed), problems[] (files that were not sent or not taken, and why)}. "
        "Without a running "
        "server it returns {running:false, devices:[]}. A device started by devices.deploy also has ref (its id "
        "there). "
        "attached[{id, name, platform, kind (\"device\", \"emulator\" or \"simulator\"), state (\"ready\", "
        "\"unauthorized\", \"offline\", \"noPermissions\" or \"unpaired\")}] lists the Android devices and emulators "
        "(adb), booted iOS simulators and iPhones (xcrun) that are attached and not linked, and attachedProblems[] a "
        "missing adb and the queries that failed; a caller without the process capability gets neither. The command "
        "does not wait for adb and xcrun: they are asked on a thread of their own and the answer is kept 5 s. The "
        "first call says attachedPending: true with an empty list, and a list older than 5 s comes with "
        "attachedAgeSeconds while a new one is asked: call again a moment later.";
    list.inputSchema = Json::parse(R"({"type":"object","additionalProperties":false,"properties":{}})");
    // Held by the command, so it ends (and its query with it) when the registry does, before the program's statics do.
    const auto cache =
        std::make_shared<AttachedCache>([](const CancelFlag* cancel) { return attached_devices({}, {}, cancel); });
    registry.add(list, [cache](const Json&) {
        require_living_process("devices.list");
        Json out = live_host().status();
        if (!caller_capabilities().has(Capability::Process)) return out;
        const Json attached = cache->get();  // never waits for adb or xcrun
        if (attached.contains("pending")) out["attachedPending"] = true;
        if (attached.contains("ageSeconds")) out["attachedAgeSeconds"] = attached["ageSeconds"];
        Json unlinked = Json::array();
        for (const Json& a : attached["devices"]) {
            bool linked = false;
            if (out.contains("devices"))
                for (const Json& d : out["devices"]) linked = linked || (d.contains("ref") && d["ref"] == a["id"]);
            if (!linked) unlinked.push_back(a);
        }
        out["attached"] = std::move(unlinked);
        out["attachedProblems"] = attached["problems"];
        return out;
    });

    CommandInfo deploy;
    deploy.name = "devices.deploy";
    deploy.category = "project";
    deploy.readOnly = false;
    deploy.summary = "Run the game on a phone, an emulator or a simulator, linked to project.live: one call builds the "
                     "development app, installs it and launches it.";
    deploy.description =
        "Starts project.live when it is off, exports the development app (project.export with live) into "
        "build/live, builds it, installs it, gives it the pairing, launches it and waits until it connects. Android "
        "(adb): installs with `install -r`, writes the pairing into the app's private folder and sets `adb reverse`, "
        "which is set again when the device comes back after a cable is pulled. iOS: a booted simulator, or with lan "
        "an iPhone (devicectl; needs a signing team). Returns {device, deviceName, platform, lan, entry (the link, as "
        "in devices.list), steps[], warnings[]}." FA_COMMAND_DETAILS
        "Only the chosen device is touched: nothing is uninstalled or cleared and no emulator or simulator is started. "
        "A first build compiles the engine when there are no prebuilt players, which takes many minutes; "
        "`factoria setup android` installs the Android tools. After this, edits reach the running game by "
        "themselves (scripts, scenes and assets): deploy again only after a change to factoria.json or native "
        "settings, and many commands then take `device` to run in that game. Needs a process "
        "that stays alive (the editor, `factoria mcp`, `factoria session`), except with dryRun. Details: docs_read "
        "{\"name\":\"live-edits\"}.";
    deploy.inputSchema = Json::parse(R"({
      "type":"object",
      "additionalProperties":false,
      "properties":{
        "device":{"type":"string","description":"Which attached device: an adb serial, a UDID or an iOS device's name. Left out: the only one attached."},
        "platform":{"type":"string","enum":["android","ios"],"description":"Only devices of this platform. Left out: whatever the chosen device is."},
        "headset":{"type":"string","enum":["none","quest","pico","androidxr"],"description":"Android: the headset the development app is made for, as `headset` of project.export; none = the phone app. Left out: export.android.headset of factoria.json. An iOS device ignores it."},
        "lan":{"type":"boolean","description":"The device reaches this computer over the network. An iPhone needs it; an Android device without it uses the cable. true needs the publish capability.","default":false},
        "dryRun":{"type":"boolean","description":"Check what the export checks and return the steps, without asking any device for anything (needs platform).","default":false}
      }})");
    registry.add(deploy, [projectDir](const Json& args) {
        DeployOptions o;
        o.build.projectDir = projectDir;
        o.build.headset = tooling_detail::arg_string(args, "headset", false);
        o.platform = tooling_detail::arg_string(args, "platform", false);
        o.device = tooling_detail::arg_string(args, "device", false);
        o.lan = tooling_detail::arg_bool(args, "lan", false);
        o.dryRun = tooling_detail::arg_bool(args, "dryRun", false);
        if (!o.dryRun) require_living_process("devices.deploy");
        if (o.lan)
            require_capability(Capability::Publish, "devices.deploy", "`lan: true` (serving the game to the network)");
        Result<Json> r = deploy_to_device(o);
        if (!r) throw CommandError("failed", r.error().message, r.error().hint);
        return std::move(r.value());
    });

    declare_command_capabilities(
        registry, {{"project.live", CapabilitySet{Capability::Read, Capability::WriteProject, Capability::Network}},
                   {"devices.list", CapabilitySet{Capability::Read}},
                   {"devices.deploy", CapabilitySet{Capability::Read, Capability::WriteProject, Capability::Network,
                                                    Capability::Process}}});
}

}  // namespace fa
