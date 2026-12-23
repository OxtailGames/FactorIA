// What the tests of project.live share: a device (fa::live::DeviceLink on a headless engine in this process), the
// host's view of it, and a wait on a state.
#pragma once

#include <doctest.h>

#include <chrono>
#include <filesystem>
#include <functional>
#include <memory>
#include <string>
#include <thread>

#include "fa/core/fs.h"
#include "fa/core/fs_overlay.h"
#include "fa/live/device.h"
#include "fa/live/pairing.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"
#include "fa/tooling/live_host.h"

namespace fa::live_test {

// `step` then `done`, until done. The cap is a safety net far above what a loaded machine takes.
inline bool wait_for(const std::function<bool()>& done, const std::function<void()>& step = [] {}) {
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(120);
    while (!done()) {
        if (std::chrono::steady_clock::now() > deadline) return false;
        step();
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
    return true;
}

inline LiveOptions options_for(const std::filesystem::path& dir) {
    LiveOptions o;
    o.projectDir = dir.string();
    o.scanMs = 30;
    return o;
}

struct Device {
    Engine engine;
    std::unique_ptr<live::DeviceLink> link;

    // One engine of a process may hold the graphics: a second device at the same time passes `graphics` false.
    Device(const std::filesystem::path& dir, const std::filesystem::path& pairingFile, bool graphics = true) {
        EngineConfig c;
        c.projectDir = fs::path_to_utf8(dir);
        c.headless = true;
        c.graphics = graphics;
        std::string error;
        REQUIRE_MESSAGE(engine.init(c, nullptr, &error), error);
        live::DeviceOptions o;
        o.pairing = [pairingFile] { return live::read_pairing_file(pairingFile); };
        o.name = "test device";
        o.platform = "test";
        link = std::make_unique<live::DeviceLink>(std::move(o));
    }
    ~Device() {
        link.reset();
        engine.shutdown();
        fs::overlay_clear();
    }
    void tick() {
        link->pump(engine);
        engine.frame(1.0 / 60.0);
    }
    float walker_x() {
        World& w = engine.world();
        return w.get<Transform>(w.find_by_id("walker"))->position.x;
    }
};

inline Json device_of(const LiveHost& host) {
    const Json status = host.status();
    const auto list = status.find("devices");
    return list != status.end() && !list->empty() ? (*list)[0] : Json::object();
}

// The sequence number of the last batch the device applied, when it is up to date.
inline int applied(const LiveHost& host) {
    const Json d = device_of(host);
    if (d.value("state", std::string()) != "upToDate") return -1;
    const auto r = d.find("lastResult");
    return r != d.end() && r->is_object() ? r->value("seq", 0) : 0;
}

}  // namespace fa::live_test
