// The `device` argument (docs/LIVE_EDITS.md, "Commands on a device"): a command that reads or changes the running game
// runs on a linked device instead. The command keeps its name, arguments, capabilities (checked here, before anything
// is sent) and result; its handler here is not reached.
#include <algorithm>
#include <chrono>

#include "fa/core/fs.h"
#include "fa/core/screenshot_files.h"
#include "fa/core/strings.h"
#include "fa/live/protocol.h"
#include "fa/tooling/live_host.h"
#include "live_internal.h"

namespace fa {
namespace {

using Clock = std::chrono::steady_clock;

constexpr double kAnswerSeconds = 60.0;     // once the device took the command ...
constexpr double kSecondsPerFrame = 0.05;   // ... and this much for each frame it was asked to run

std::string names_of(const std::vector<LinkedDevice>& linked) {
    std::vector<std::string> list;
    for (const LinkedDevice& d : linked) list.push_back(std::to_string(d.id) + " (" + d.name + ")");
    return join(list, ", ");
}

LinkedDevice device_named(const Json& asked, const std::vector<LinkedDevice>& linked) {
    if (linked.empty())
        throw CommandError("unavailable", "No device is linked.",
                           "devices.list shows them; devices.deploy starts a game on one.");
    const std::string text = asked.is_string() ? asked.get<std::string>()
                             : asked.is_number_integer() ? std::to_string(asked.get<std::int64_t>())
                                                         : std::string();
    if (text.empty())
        throw CommandError("invalid_argument", "`device` must be the id or ref of a linked device, or \"any\" (at /device).",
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
                throw CommandError("invalid_argument", "keep must be 1 to 32 characters of a-z, 0-9, _ and - (at /keep).",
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
        const std::uint64_t frame = result.value("frame", std::uint64_t(0));
        const std::string path = !keep.empty() ? kept_screenshot_path(keep)
                                 : temporary ? ".factoria/screenshots/frame_" + std::to_string(frame) + kind + ".png"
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

double answer_seconds(const Json& args) {
    double frames = 0;
    if (const auto it = args.find("frames"); it != args.end() && it->is_number())
        frames = std::clamp(it->get<double>(), 0.0, 100000.0);
    return kAnswerSeconds + frames * kSecondsPerFrame;
}

Json run_on_device(const std::string& command, Json args) {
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
    const double limit = answer_seconds(args);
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
                               "What the device had already started has happened.");
        }
        if (!started && waited * 1000.0 > serving->commandStartMs) {
            call->cancelled = true;
            throw CommandError("unavailable", "The game on " + device.name + " runs no frames: " + command +
                                                  " did not start.",
                               "The app is in the background, stopped at a breakpoint of a native debugger, or stuck "
                               "in one long frame. Bring it back and try again.");
        }
        if (waited > limit) {
            call->cancelled = true;
            throw CommandError("timeout", command + " on " + device.name + " did not finish in time.",
                               "Ask for less at once (fewer frames), or look at devices.list.");
        }
    }
    if (!ok)
        throw CommandError(live::string_field(error, "code"), live::string_field(error, "message"),
                           live::string_field(error, "hint"),
                           error.is_object() && error.contains("data") ? error["data"] : Json());
    if (picture) picture->write(result, file);
    if (result.is_object()) result["device"] = device.id;
    return result;
}

}  // namespace

void register_device_commands(CommandRegistry& registry) {
    for (const std::string_view listed : live::device_commands()) {
        const std::string name(listed);
        const CommandInfo* found = registry.info(name);
        const CommandHandler local = registry.handler(name);
        if (!found || !local) continue;  // left out of this build's profile
        CommandInfo info = *found;
        if (info.inputSchema.contains("properties") && info.inputSchema["properties"].contains("device")) continue;
        info.inputSchema["properties"]["device"] = Json::object(
            {{"description", "Run it on a game linked to project.live: a devices.list id or ref, or \"any\"."}});
        info.details += std::string(info.details.empty() ? "" : "\n\n") +
                        "With `device` it runs in the game on a linked device and not here: same arguments, same result "
                        "plus `device`, same errors (docs/LIVE_EDITS.md, \"Commands on a device\").";
        registry.add(info, [name, local](const Json& args) {
            return args.is_object() && args.contains("device") ? run_on_device(name, args) : local(args);
        });
    }
}

}  // namespace fa
