// The dedicated server (run_server; docs/EXPORTING.md, "A server of its own"): the engine without window, GPU or audio
// device, hosting a multiplayer session at the project's fixed rate.
#include <algorithm>
#include <chrono>

#include "engine_impl.h"
#include "fa/core/sleep.h"
#include "fa/core/strings.h"
#include "fa/runtime/replication.h"
#include "net_internal.h"

namespace fa {

namespace {

// Behind by more than this the server lets the steps go instead of running them back to back.
constexpr std::chrono::milliseconds kMaxBehind{250};

}  // namespace

int run_server(const EngineConfig& configIn, const ServerRunOptions& options) {
    EngineConfig config = configIn;
    config.headless = true;
    config.graphics = false;
    config.audioDevice = false;
    config.hotReload = false;
    config.dedicatedServer = true;
    config.renderMode = RenderMode::OnDemand;

    // The project says which scene and how to host; what was asked for on the command line wins.
    Json host = Json::object();
    if (auto project = load_project(config.projectDir); project.ok() && project->netServer.is_object())
        host = project->netServer;
    host.erase("keep");  // for the export
    if (host.contains("scene")) {
        if (config.scene.empty()) config.scene = host["scene"].get<std::string>();
        host.erase("scene");
    }
    if (options.host.is_object()) host.update(options.host);
    if (!host.contains("address")) host["address"] = "*";

    Engine engine;
    std::string error;
    if (!engine.init(config, nullptr, &error)) {
        if (const auto& quit = engine.startup_quit()) {
            FA_INFO("server", "a plugin ended the game before it started: {}",
                    quit->message.empty() ? quit->plugin : quit->message);
            return quit->exitCode;
        }
        FA_ERROR("server", "the game could not start: {}", error);
        return 2;
    }
    // A server with nothing in it would look healthy to whoever watches it.
    if (Engine::Impl& game = engine.runtime_impl(); game.sceneErrorCount > 0 && engine.world().entity_count() == 0) {
        FA_ERROR("server", "the scene did not load , so the port was not opened: {}",
                 game.sceneIssues.empty() ? "" : game.sceneIssues.front());
        engine.shutdown();
        return 2;
    }
    try {
        const Json hosting = net::host_session(engine, host);
        std::vector<std::string> addresses;
        for (const Json& address : hosting["addresses"]) addresses.push_back(address.get<std::string>());
        FA_INFO("server", "listening on {} (UDP), public key {}", join(addresses, " and "),
                hosting["publicKey"].get<std::string>());
    } catch (const CommandError& e) {
        FA_ERROR("server", "{}{}{}", e.what(), e.hint.empty() ? "" : " ", e.hint);
        engine.shutdown();
        return 2;
    }

    using Clock = std::chrono::steady_clock;
    const auto period = std::chrono::duration_cast<Clock::duration>(std::chrono::duration<double>(engine.fixed_dt()));
    Clock::time_point next = Clock::now();
    Clock::time_point warned = next - std::chrono::minutes(2);
    int ran = 0;
    while (!engine.quit_requested() && !(options.stop && options.stop->load())) {
        engine.step(1);
        if (options.frames > 0 && ++ran >= options.frames) break;
        next += period;
        const Clock::time_point now = Clock::now();
        if (next > now) {
            sleep_precise(std::chrono::duration_cast<std::chrono::nanoseconds>(next - now));
        } else if (now - next > kMaxBehind) {
            next = now;
            if (now - warned > std::chrono::seconds(60)) {
                warned = now;
                FA_WARN(
                    "server",
                    "the server cannot keep up: a step took longer than its time for {} ms, and the game ran slower. "
                    "Use a faster machine, or make its steps cheaper (docs/PERFORMANCE.md).",
                    std::chrono::duration_cast<std::chrono::milliseconds>(kMaxBehind).count());
            }
        }
    }
    // The clients are told the session is over, and the game gets its "quit".
    if (net::Replication* session = net::Replication::find(engine); session && session->role() != net::SessionRole::Off)
        session->leave();
    FA_INFO("server", "stopped");
    engine.end_app();
    engine.shutdown();
    return 0;
}

}  // namespace fa
