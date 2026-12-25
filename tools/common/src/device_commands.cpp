// The `device` argument (docs/LIVE_EDITS.md, "Commands on a device"): a command that reads or changes the running game
// runs on a linked device instead. The command keeps its name, arguments, capabilities (checked here, before anything
// is sent) and result; its handler here is not reached.
#include <algorithm>
#include <chrono>
#include <ctime>
#include <filesystem>

#include "fa/core/fs.h"
#include "fa/core/screenshot_files.h"
#include "fa/core/strings.h"
#include "fa/live/protocol.h"
#include "fa/runtime/play_session.h"
#include "fa/tooling/live_host.h"
#include "live_internal.h"

namespace fa {
namespace {

using Clock = std::chrono::steady_clock;

constexpr double kAnswerSeconds = 60.0;    // once the device took the command ...
constexpr double kSecondsPerFrame = 0.05;  // ... and this much for each frame it was asked to run

std::string names_of(const std::vector<LinkedDevice>& linked) {
    std::vector<std::string> list;
    for (const LinkedDevice& d : linked) list.push_back(std::to_string(d.id) + " (" + d.name + ")");
    return join(list, ", ");
}

LinkedDevice device_named(const Json& asked, const std::vector<LinkedDevice>& linked) {
    if (linked.empty())
        throw CommandError("unavailable", "No device is linked.",
                           "devices.list shows them; devices.deploy starts a game on one.");
    const std::string text = asked.is_string()           ? asked.get<std::string>()
                             : asked.is_number_integer() ? std::to_string(asked.get<std::int64_t>())
                                                         : std::string();
    if (text.empty())
        throw CommandError("invalid_argument",
                           "`device` must be the id or ref of a linked device, or \"any\" (at /device).",
                           "Linked: " + names_of(linked) + ".");
    if (text == "any") {
        if (linked.size() == 1) return linked.front();
        throw CommandError("invalid_argument",
                           std::to_string(linked.size()) + " devices are linked, so \"any\" names none (at /device).",
                           "Name one: " + names_of(linked) + ".");
    }
    // The newest first: a device that linked again keeps its ref.
    for (auto d = linked.rbegin(); d != linked.rend(); ++d)
        if (!d->ref.empty() && d->ref == text) return *d;
    std::vector<std::string> known;
    for (const LinkedDevice& d : linked) {
        if (std::to_string(d.id) == text) return d;
        known.push_back(std::to_string(d.id));
        if (!d.ref.empty()) known.push_back(d.ref);
    }
    throw CommandError("not_found", "No linked device '" + text + "' (at /device). " + did_you_mean(text, known),
                       "Linked: " + names_of(linked) + ".");
}

// What the computer does with the picture of game.screenshot: the local command's checks before anything is sent, and
// its files after.
struct Picture {
    std::string given, keep, kind;

    explicit Picture(Json& args) {
        const auto path = args.find("path");
        if (path != args.end() && path->is_string()) given = path->get<std::string>();
        if (const auto name = args.find("keep"); name != args.end()) {
            if (!name->is_string() || !is_valid_keep_name(name->get<std::string>()))
                throw CommandError("invalid_argument",
                                   "keep must be 1 to 32 characters of a-z, 0-9, _ and - (at /keep).",
                                   "Example: game.screenshot {\"keep\":\"before\"}");
            if (!given.empty())
                throw CommandError("invalid_argument", "path and keep were both given.",
                                   "Use `path` to write a file of your own, or `keep` for a named picture under "
                                   ".factoria/screenshots/ (no writeProject needed).");
            keep = name->get<std::string>();
        }
        if (!given.empty()) given = resolve_caller_write_path(given, "game.screenshot");
        kind = args.contains("frames") ? "_sheet" : args.contains("region") || args.contains("zoom") ? "_region" : "";
        args.erase("path");
        args.erase("keep");
    }

    void write(Json& result, const std::vector<std::uint8_t>& png) const {
        if (png.empty() || !result.is_object())
            throw CommandError("failed", "The device answered without a picture.", "Take it again.");
        const bool temporary = given.empty() && keep.empty();
        const auto at = result.find("frame");
        const std::uint64_t frame =
            at != result.end() && at->is_number_unsigned() ? at->get<std::uint64_t>() : std::uint64_t(0);
        const std::string path = !keep.empty() ? kept_screenshot_path(keep)
                                 : temporary   ? ".factoria/screenshots/frame_" + std::to_string(frame) + kind + ".png"
                                               : given;
        if (const Result<void> saved = fs::write_bytes(path, png.data(), png.size()); !saved.ok())
            throw CommandError("unavailable", saved.error().message,
                               !saved.error().hint.empty() ? saved.error().hint
                                                           : "Check the path is inside a writable folder.");
        const std::string abs = fs::is_absolute(path) ? path : fs::resolve(path).generic_string();
        if (!keep.empty()) prune_kept_screenshots(fs::project_root(), "keep_" + keep + ".png");
        for (const char* key : {"path", "kept", "temporary", "note", "$image"}) result.erase(key);
        Json image = Json::object({{"path", abs}, {"mimeType", "image/png"}});
        if (!temporary) result["path"] = abs;
        if (!keep.empty()) result["kept"] = keep;
        if (temporary) {
            result["temporary"] = true;
            result["note"] = "Temporary picture: whoever shows it deletes the file. Pass `path` to keep a screenshot.";
            image["temporary"] = true;
        }
        result["$image"] = std::move(image);
    }
};

// What the computer does with play.auto: checks as the local command's, and the session the device sent back.
struct Bot {
    std::string projectDir;

    // The arguments as the device takes them.
    static Json sent(const Json& args, const std::string& projectDir) {
        const PlayAutoCall call = play_auto_arguments(args, projectDir);
        const PlayAutoOptions& opt = call.options;
        if (opt.speed != 1)
            throw CommandError("invalid_argument", "/speed: the game on a device plays at its own speed.",
                               "Leave speed out (or 1) with `device`.");
        if (opt.net.clients > 0)
            throw CommandError("invalid_argument", "/clients: with `device` the bot plays the one game on the device.",
                               "Leave clients out, or leave `device` out to play several on this computer.");
        bool restart = false;
        if (const auto it = args.find("restart"); it != args.end()) {
            if (!it->is_boolean())
                throw CommandError("invalid_argument", "/restart: must be true or false.", "Leave it out for false.");
            restart = it->get<bool>();
        }
        std::string scene = call.scene;
        std::replace(scene.begin(), scene.end(), '\\', '/');
        if (fs::is_absolute(scene) || scene.find("..") != std::string::npos)
            throw CommandError("invalid_argument", "/scene: with `device` it is a path inside the project.",
                               "Like scenes/main.scene.json.");
        Json out = Json::object({{"seconds", opt.seconds},
                                 {"stuckSeconds", opt.stuckSeconds},
                                 {"seed", opt.seed},
                                 {"bot", call.bot},
                                 {"screenshots", opt.screenshots},
                                 {"closeUps", opt.closeUps},
                                 {"restart", restart}});
        if (!scene.empty()) out["scene"] = scene;
        return out;
    }

    // Writes the session under .factoria/sessions and makes the result name it. The device is not trusted: every file
    // name is checked, and the sizes must add up to what arrived.
    static void write(Json& result, const std::vector<std::uint8_t>& blob) {
        const auto broken = [] {
            return CommandError("failed", "The device answered with a session that is not one.", "Run it again.");
        };
        if (!result.is_object()) throw broken();
        const auto list = result.find("files");
        constexpr std::size_t kMostFiles = 2 + kPlayAutoMaxPictures + 1 + kPlayAutoMaxCloseUps;
        if (list == result.end() || !list->is_array() || list->size() > kMostFiles) throw broken();
        std::vector<std::pair<std::string, std::pair<std::size_t, std::size_t>>> files;  // name, offset, size
        std::size_t at = 0;
        Json session;
        for (const Json& f : *list) {
            if (!f.is_object()) throw broken();
            const std::string name = live::string_field(f, "name");
            const auto size = f.find("bytes");
            if (size == f.end() || !size->is_number_unsigned() || size->get<std::uint64_t>() > blob.size() - at)
                throw broken();
            const std::uint64_t bytes = size->get<std::uint64_t>();
            if (name == "session.json")
                session = session_from_device(
                    parse_json_lenient({reinterpret_cast<const char*>(blob.data()) + at, std::size_t(bytes)}));
            else if (name != "input.json" && !device_picture_name(name))
                throw broken();
            files.push_back({name, {at, std::size_t(bytes)}});
            at += std::size_t(bytes);
        }
        if (at != blob.size() || !session.is_object()) throw broken();

        const std::string base = play_session_name(std::time(nullptr)) + "-auto";
        std::string name = base;
        for (int n = 2; n < 1000; ++n) {
            std::error_code ec;
            if (!std::filesystem::exists(fs::os_path(fs::resolve(std::string(kPlaySessionsDir) + "/" + name)), ec))
                break;
            name = base + "-" + std::to_string(n);
        }
        const std::string relDir = std::string(kPlaySessionsDir) + "/" + name;
        session["name"] = name;
        bool endPicture = false;
        for (const auto& [file, span] : files) {
            const std::string text = file == "session.json" ? dump_json(session) : std::string();
            const Result<void> saved =
                file == "session.json" ? fs::write_text(relDir + "/" + file, text)
                                       : fs::write_bytes(relDir + "/" + file, blob.data() + span.first, span.second);
            if (!saved.ok())
                throw CommandError("failed", "The session could not be written: " + saved.error().message,
                                   saved.error().hint);
            endPicture = endPicture || file == "end.png";
        }
        prune_auto_play_sessions(std::size_t(kPlayAutoKeepSessions), name);

        const std::string abs = fs::path_to_utf8(fs::resolve(relDir));
        result.erase("files");
        result["replay"] = "";  // a device run is not repeatable
        result["session"] = name;
        result["dir"] = abs;
        result["endScreenshot"] = endPicture ? abs + "/end.png" : std::string();
        if (endPicture) result["$image"] = Json::object({{"path", abs + "/end.png"}, {"mimeType", "image/png"}});
        result["next"] = "play.report {\"session\":\"" + name + "\"} has the numbers, the logs and every picture.";
    }
};

double answer_seconds(const std::string& command, const Json& args) {
    if (command == "play.auto") {
        // It plays in real time, and a slow device takes longer than its game seconds.
        const auto it = args.find("seconds");
        return kAnswerSeconds * 2 + 4.0 * (it != args.end() && it->is_number() ? it->get<double>() : 60.0);
    }
    double frames = 0;
    if (const auto it = args.find("frames"); it != args.end() && it->is_number())
        frames = std::clamp(it->get<double>(), 0.0, 100000.0);
    return kAnswerSeconds + frames * kSecondsPerFrame;
}

Json run_on_device(const std::string& command, const std::string& projectDir, Json args) {
    const Json asked = args.at("device");
    args.erase("device");
    require_living_process(command);
    LiveHost& host = live_host();
    const std::optional<LiveOptions> serving = host.serving();
    if (!serving)
        throw CommandError("unavailable", "No device is linked: project.live is not running in this process.",
                           "Call project.live first, in a process that stays alive (factoria session, factoria mcp or "
                           "the editor); devices.deploy starts a game on a device.");
    const LinkedDevice device = device_named(asked, host.linked());
    std::optional<Picture> picture;
    if (command == "game.screenshot") picture.emplace(args);
    if (command == "play.auto") args = Bot::sent(args, projectDir);
    const double limit = answer_seconds(command, args);
    const std::shared_ptr<DeviceCall> call = host.call(device.id, command, std::move(args));

    const Clock::time_point begun = Clock::now();
    bool ok = false;
    Json result, error;
    std::vector<std::uint8_t> file;
    while (true) {
        std::unique_lock<std::mutex> lock(call->mutex);
        call->wake.wait_for(lock, std::chrono::milliseconds(50), [&] { return call->done; });
        if (call->done) {
            ok = call->ok;
            result = std::move(call->result);
            error = std::move(call->error);
            file = std::move(call->file);
            break;
        }
        const bool started = call->started;
        lock.unlock();
        const double waited = std::chrono::duration<double>(Clock::now() - begun).count();
        if (command_cancelled()) {
            call->cancelled = true;
            throw CommandError("cancelled", command + " on " + device.name + " was cancelled.",
                               command == "play.auto" ? "The device stops its bot; no session is written."
                                                      : "What the device had already started has happened.");
        }
        if (!started && waited * 1000.0 > serving->commandStartMs) {
            call->cancelled = true;
            throw CommandError("unavailable",
                               "The game on " + device.name + " runs no frames: " + command + " did not start.",
                               "The app is in the background, stopped at a breakpoint of a native debugger, or stuck "
                               "in one long frame. Bring it back and try again.");
        }
        if (waited > limit) {
            call->cancelled = true;
            throw CommandError("timeout", command + " on " + device.name + " did not finish in time.",
                               "Ask for less at once (fewer frames), or look at devices.list.");
        }
    }
    if (!ok) {
        Json data = error.is_object() && error.contains("data") ? error["data"] : Json();
        scrub_device_answer(data);
        throw CommandError(live::string_field(error, "code"), live::string_field(error, "message"),
                           live::string_field(error, "hint"), std::move(data));
    }
    scrub_device_answer(result);  // before this side adds its own picture
    if (picture) picture->write(result, file);
    if (command == "play.auto") Bot::write(result, file);
    if (result.is_object()) result["device"] = device.id;
    return result;
}

}  // namespace

void register_device_commands(CommandRegistry& registry, const std::string& projectDir) {
    for (const std::string_view listed : live::device_commands()) {
        const std::string name(listed);
        const CommandInfo* found = registry.info(name);
        const CommandHandler local = registry.handler(name);
        if (!found || !local) continue;  // left out of this build's profile
        CommandInfo info = *found;
        if (info.inputSchema.contains("properties") && info.inputSchema["properties"].contains("device")) continue;
        info.inputSchema["properties"]["device"] = Json::object(
            {{"description", "Run it on a game linked to project.live: a devices.list id or ref, or \"any\"."}});
        if (name == "play.auto")
            info.inputSchema["properties"]["restart"] = Json::object(
                {{"type", "boolean"},
                 {"default", false},
                 {"description",
                  "With `device` only: load the scene again and seed the world with `seed` before the bot starts; "
                  "without it the run starts from what the game shows now."}});
        // The other commands say nothing more: what `device` does is in its own description, and a longer command text
        // would put some past the size a tool description may have over MCP.
        if (name == "play.auto")
            info.details +=
                std::string(info.details.empty() ? "" : "\n\n") +
                "With `device` the bot plays the game open on a linked device, in real time (`speed` is 1): from what "
                "it shows, or from the start of its scene with `restart`, until it ends, `seconds` of game time pass "
                "or "
                "the call is cancelled. The session is written on this computer; its run is not repeatable and has no "
                "replay command (docs/LIVE_EDITS.md, \"Commands on a device\").";
        registry.add(info, [name, local, projectDir](const Json& args) {
            if (args.is_object() && args.contains("device")) return run_on_device(name, projectDir, args);
            if (name != "play.auto" || !args.is_object() || !args.contains("restart")) return local(args);
            // The schema's default puts `restart: false` in every call: only true asks for what a local run cannot do.
            if (args["restart"] == true)
                throw CommandError("invalid_argument", "/restart: a run without `device` always starts afresh.",
                                   "Leave restart out, or name a device.");
            Json rest = args;
            rest.erase("restart");
            return local(rest);
        });
    }
}

}  // namespace fa
