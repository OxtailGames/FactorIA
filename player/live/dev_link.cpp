#include "dev_link.h"

#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <memory>
#include <thread>

#include "fa/core/fs.h"
#include "fa/live/device.h"
#include "fa/live/pairing.h"
#include "fa/platform/app.h"
#include "fa/runtime/command_extension.h"
#include "fa/script/script.h"

#if defined(__APPLE__)
#include <TargetConditionals.h>
#include <sys/utsname.h>
#elif defined(__ANDROID__)
#include <sys/system_properties.h>
#endif

namespace player_live {
namespace {

constexpr const char* kPlatformName =
#if defined(_WIN32)
    "windows";
#elif defined(__APPLE__) && TARGET_OS_IPHONE
    "ios";
#elif defined(__APPLE__)
    "macos";
#elif defined(__ANDROID__)
    "android";
#else
    "linux";
#endif

// How devices.list names this device.
std::string device_name(bool headless) {
#if defined(__ANDROID__)
    (void)headless;
    char model[PROP_VALUE_MAX] = {};
    return __system_property_get("ro.product.model", model) > 0 ? model : "Android device";
#elif defined(__APPLE__) && TARGET_OS_IPHONE
    (void)headless;
    if (const char* simulator = std::getenv("SIMULATOR_DEVICE_NAME")) return simulator;
    utsname machine{};
    return uname(&machine) == 0 ? machine.machine : "iOS device";
#else
    return headless ? "desktop player (headless)" : "desktop player";
#endif
}

// Before Engine::init: what the game loads from here on is what the link holds (DeviceLink::hold_files).
std::shared_ptr<fa::live::DeviceLink> make_link(const Options& options, const std::string& projectDir) {
    if (!options.refused.empty()) {
        std::fprintf(stderr, "warning: no live link: %s\n", options.refused.c_str());
        return nullptr;
    }
    fa::live::DeviceOptions device;
    device.pairing = [file = options.pairingFile] { return fa::live::read_pairing_file(file); };
    device.name = device_name(options.headless);
    device.platform = kPlatformName;
    auto link = std::make_shared<fa::live::DeviceLink>(std::move(device));
    fa::fs::set_project_root(fa::fs::path_from_utf8(projectDir));  // as Engine::init reads it
    link->hold_files();
    return link;
}

// No window: the frames are paced by the clock, so the game plays at its own speed while it is edited.
int run_without_window(fa::EngineConfig cfg, const Options& options) {
    using Clock = std::chrono::steady_clock;
    cfg.headless = true;
    cfg.graphics = false;
    cfg.audioDevice = false;
    cfg.memoryStorage = true;
    cfg.platformBackend = "fake";
    cfg.maxFrames = 0;
    std::shared_ptr<fa::live::DeviceLink> link = make_link(options, cfg.projectDir);
    fa::Engine engine;
    std::string error;
    if (!engine.init(cfg, nullptr, &error)) {
        std::fprintf(stderr, "error: %s\n", error.c_str());
        return 1;
    }
    constexpr auto kFrame = std::chrono::microseconds(16667);
    Clock::time_point next = Clock::now();
    for (int frame = 0; (options.frames <= 0 || frame < options.frames) && !engine.quit_requested(); ++frame) {
        if (link) link->pump(engine);
        engine.frame(1.0 / 60.0);
        next += kFrame;
        // A machine that could not keep up (or slept) does not run the missed frames in a burst.
        if (const Clock::time_point now = Clock::now(); now - next > std::chrono::milliseconds(250)) next = now;
        std::this_thread::sleep_until(next);
    }
    const int code = engine.scripts().errors().empty() ? 0 : 1;
    link.reset();
    engine.shutdown();
    return code;
}

}  // namespace

AppLink::AppLink(const Options& options, const std::string& projectDir)
    : link_(make_link(options, projectDir)), engine_(std::make_shared<fa::Engine*>(nullptr)) {
    // make_app_desc owns its Engine; an extension is how a program reaches the one that Engine::init is building.
    if (link_) fa::register_command_extension("live", [engine = engine_](fa::Engine& e) { *engine = &e; });
}

void AppLink::attach(fa::AppDesc& desc) const {
    if (!link_) return;
    desc.frame = [link = link_, engine = engine_, frame = desc.frame](double dt) {
        // Only once the game has run a frame: a start that failed has no game to change.
        if (*engine && (*engine)->frame_index() > 0) link->pump(**engine);
        frame(dt);
    };
    desc.event = [link = link_, event = desc.event](const fa::AppEvent& e) {
        if (e.type == fa::AppEvent::Type::Suspended) link->set_background(true);
        if (e.type == fa::AppEvent::Type::Resumed) link->set_background(false);
        if (event) event(e);
    };
}

int run(const fa::EngineConfig& cfg, bool fullscreen, const Options& options) {
    if (options.headless) return run_without_window(cfg, options);
    const AppLink link(options, cfg.projectDir);
    fa::AppDesc desc = fa::make_app_desc(cfg);
    if (fullscreen) desc.fullscreen = true;
    link.attach(desc);
    return fa::run_app(desc);
}

}  // namespace player_live
