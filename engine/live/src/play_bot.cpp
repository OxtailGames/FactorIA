#include "play_bot.h"

#include <algorithm>
#include <span>
#include <utility>

#include "fa/core/image.h"
#include "fa/core/perf.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/play_run.h"
#include "fa/runtime/play_session.h"
#include "fa/scene/world.h"
#include "fa/script/script.h"

namespace fa::live {

namespace {

// The pictures of a run travel in one reply (kMaxReplyFileBytes), with room for the session next to them.
constexpr std::size_t kMaxPictureBytes = 40u << 20;
constexpr std::size_t kMaxEndPictureBytes = 56u << 20;  // the end picture has room of its own
// A game that runs no fixed step for this long is paused: the run would never end by its game seconds.
constexpr std::chrono::seconds kNoStepLimit{30};

Error wrong(const std::string& message, const std::string& hint) { return make_error(message, hint); }

}  // namespace

struct DeviceBot::Pictures : PlayPictures {
    Engine& engine;
    std::vector<std::pair<std::string, std::vector<std::uint8_t>>> kept;
    std::size_t bytes = 0;

    explicit Pictures(Engine& e) : engine(e) {}
    static std::size_t limit(const std::string& file) {
        return file.starts_with("end") ? kMaxEndPictureBytes : kMaxPictureBytes;
    }
    bool full(const std::string& file, std::string& why) override {
        if (bytes < limit(file)) return false;
        why = "The pictures of this run reached the most a device sends back: later ones are missing.";
        return true;
    }
    bool take(const std::string& file, std::string& error) override {
        Image image;
        return engine.capture_scaled(image, 1.0, &error) && keep(image, file, error);
    }
    bool keep(const Image& image, const std::string& file, std::string& error) override {
        std::vector<std::uint8_t> png = encode_png(image);
        if (png.empty() || bytes + png.size() > kMaxEndPictureBytes + (4u << 20)) {
            error = png.empty() ? "the picture could not be encoded" : "the pictures are more than a device sends back";
            return false;
        }
        bytes += png.size();
        kept.emplace_back(file, std::move(png));
        return true;
    }
};

DeviceBot::DeviceBot() = default;
DeviceBot::~DeviceBot() = default;

Result<std::unique_ptr<DeviceBot>> DeviceBot::start(Engine& engine, const Json& args) {
    PlayAutoOptions opt;
    const auto number = [&args](const char* key, double otherwise) -> double {
        const auto it = args.find(key);
        if (it == args.end()) return otherwise;
        return it->is_number() ? it->get<double>() : -1.0;  // refused by the range check
    };
    const auto flag = [&args](const char* key, bool otherwise) {
        const auto it = args.find(key);
        return it != args.end() && it->is_boolean() ? it->get<bool>() : otherwise;
    };
    const auto text = [&args](const char* key, const char* otherwise) -> std::string {
        const auto it = args.find(key);
        return it != args.end() && it->is_string() ? it->get<std::string>() : std::string(otherwise);
    };
    opt.seconds = number("seconds", 60.0);
    opt.stuckSeconds = number("stuckSeconds", std::clamp(opt.seconds, 0.5, 10.0));
    const double seed = number("seed", 1.0);
    if (!(seed >= 0.0 && seed <= 9007199254740991.0))
        return wrong("/seed: must be a whole number from 0 to 9007199254740991.", "Leave it out for 1.");
    opt.seed = std::uint64_t(seed);
    if (number("speed", 1.0) != 1.0)
        return wrong("/speed: the game on a device plays at its own speed.", "Leave speed out (or 1) with `device`.");
    const std::string bot = text("bot", "auto");
    if (bot != "auto" && bot != "hook" && bot != "explorer")
        return wrong("/bot: must be \"auto\", \"hook\" or \"explorer\".", "Leave it out for auto.");
    opt.useHook = bot != "explorer";
    opt.hookRequired = bot == "hook";
    opt.screenshots = flag("screenshots", true);
    opt.closeUps = flag("closeUps", false);
    if (auto checked = play_auto_options_error(opt); !checked.ok()) return checked.error();
    opt.wallSecondsCap = opt.seconds * 3.0 + 60.0;  // a safety net: the game plays in real time

    const std::string scene = text("scene", "");
    if (scene.starts_with("/") || scene.find("..") != std::string::npos || scene.find(':') != std::string::npos)
        return wrong("/scene: must be a path inside the project.", "Like scenes/main.scene.json.");
    if (engine.paused())
        return wrong("The game is paused, so the bot could not play it.", "Send game.resume to the device first.");

    std::unique_ptr<DeviceBot> out(new DeviceBot());
    if (flag("restart", false) || !scene.empty()) {
        engine.world().rng().reseed(opt.seed);
        const std::string path = scene.empty() ? engine.world().scene_path() : scene;
        std::string error;
        if (!engine.load_scene(path, &error))
            return wrong("The scene did not load: " + error, "Check /scene, or leave it and restart out.");
        out->restarted_ = true;
    }
    out->pictures_ = std::make_unique<Pictures>(engine);
    out->run_ = std::make_unique<PlayRun>(engine, opt, out->pictures_.get());
    out->run_->count_from_now();
    out->run_->start();
    out->over_ = !out->run_->decide();
    out->frame_ = engine.frame_index();
    out->step_ = engine.fixed_step_index();
    out->cpu_ = process_cpu_seconds();
    out->stepped_ = std::chrono::steady_clock::now();
    return out;
}

bool DeviceBot::pump(Engine& engine) {
    if (!over_) {
        if (engine.frame_index() == frame_) return false;  // no frame since the last look
        frame_ = engine.frame_index();
        const std::uint64_t steps = engine.fixed_step_index() - step_;
        step_ = engine.fixed_step_index();
        const double cpu = process_cpu_seconds();
        const double ms = (cpu - cpu_) * 1000.0;
        cpu_ = cpu;
        const auto now = std::chrono::steady_clock::now();
        if (steps > 0) stepped_ = now;
        if (now - stepped_ > kNoStepLimit)
            run_->stop("aborted", "the game ran no fixed step for 30 seconds (it is paused)");
        run_->observe(int(std::min<std::uint64_t>(steps, 1000)), ms);
        if (run_->decide()) return false;
    }
    finish();
    return true;
}

void DeviceBot::finish() {
    run_->release_input();
    run_->note(
        "Played on a device in real time: its frames and steps are its own, so the run is not repeatable and has "
        "no replay command.");
    if (!restarted_)
        run_->note("The game was already running: `seed` seeds the bot, not the world (\"restart\": true does both).");
    run_->end_pictures();
    PlaySession& s = run_->close("device", "");
    s.autoInfo["device"] = true;
    result = run_->summary("device", "");

    Json list = Json::array();
    const auto add = [&](const std::string& name, std::span<const std::uint8_t> bytes) {
        files.insert(files.end(), bytes.begin(), bytes.end());
        list.push_back(Json::object({{"name", name}, {"bytes", bytes.size()}}));
    };
    const auto add_text = [&](const std::string& name, const std::string& content) {
        add(name, {reinterpret_cast<const std::uint8_t*>(content.data()), content.size()});
    };
    add_text("session.json", dump_json(play_session_json(s)));
    add_text("input.json", dump_json(s.input));
    const std::vector<std::string>& pictures = run_->pictures_kept();
    for (const auto& [name, png] : pictures_->kept)
        if (std::find(pictures.begin(), pictures.end(), name) != pictures.end()) add(name, png);
    result["files"] = std::move(list);
}

void DeviceBot::stop(Engine& engine) {
    run_->release_input();
    engine.scripts().autoplay_end();
}

}  // namespace fa::live
