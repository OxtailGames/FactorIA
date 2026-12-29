// Autotest section DR: the editor drawing only when needed, in its real window (the other sections draw every turn, so their
// steps advance). A still window draws almost nothing; a command queued from another thread wakes it; a running game draws
// again. The 20 ms bound is tested without a window (frame_policy_tests.cpp): here a frame of a slow CI machine can be in
// the way, so the bound is loose. Nothing draws by itself in a still editor, so each wait here ends with its own wake.
#include <algorithm>
#include <atomic>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <map>
#include <memory>
#include <string>
#include <thread>
#include <vector>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/core/jobs.h"
#include "fa/platform/app.h"
#include "fa/render/renderer.h"
#include "fa/scene/mesh_cluster_model.h"

namespace fa::editor {

namespace {

using Clock = std::chrono::steady_clock;

// A closed bumpy ball dense enough for several pages of clusters, written with its cluster file.
bool write_dense_ball(const std::string& gltf, const std::string& bin) {
    constexpr int kRings = 128, kSectors = 256;
    constexpr float kPi = 3.14159265f;
    std::vector<float> positions;
    std::vector<std::uint32_t> indices;
    for (int r = 0; r <= kRings; ++r)
        for (int s = 0; s <= kSectors; ++s) {
            const float phi = float(r) / float(kRings) * kPi;
            const float theta = float(s % kSectors) / float(kSectors) * 2.0f * kPi;
            const float ring = (r == 0 || r == kRings) ? 0.0f : std::sin(phi);
            const float radius = 1.0f + 0.04f * std::sin(9.0f * theta) * std::sin(7.0f * phi) * ring;
            positions.insert(positions.end(), {radius * ring * std::cos(theta), radius * std::cos(phi),
                                               -radius * ring * std::sin(theta)});
        }
    constexpr std::uint32_t kRow = kSectors + 1;
    for (std::uint32_t r = 0; r < kRings; ++r)
        for (std::uint32_t s = 0; s < kSectors; ++s) {
            const std::uint32_t a = r * kRow + s, b = a + kRow;
            if (r > 0) indices.insert(indices.end(), {a, b, a + 1});
            if (r + 1 < kRings) indices.insert(indices.end(), {a + 1, b, b + 1});
        }
    const std::size_t points = positions.size() * sizeof(float), order = indices.size() * sizeof(std::uint32_t);
    std::string bytes(reinterpret_cast<const char*>(positions.data()), points);
    bytes.append(reinterpret_cast<const char*>(indices.data()), order);
    const std::string name = bin.substr(bin.find_last_of('/') + 1);
    const Json file{
        {"asset", Json{{"version", "2.0"}}},
        {"scene", 0},
        {"scenes", Json::array({Json{{"nodes", {0}}}})},
        {"nodes", Json::array({Json{{"mesh", 0}}})},
        {"meshes",
         Json::array({Json{{"primitives", Json::array({Json{{"attributes", Json{{"POSITION", 0}}}, {"indices", 1}}})}}})},
        {"buffers", Json::array({Json{{"byteLength", bytes.size()}, {"uri", name}}})},
        {"bufferViews", Json::array({Json{{"buffer", 0}, {"byteOffset", 0}, {"byteLength", points}},
                                     Json{{"buffer", 0}, {"byteOffset", points}, {"byteLength", order}}})},
        {"accessors", Json::array({Json{{"bufferView", 0},
                                        {"componentType", 5126},
                                        {"count", positions.size() / 3},
                                        {"type", "VEC3"},
                                        {"min", {-1.04, -1.04, -1.04}},
                                        {"max", {1.04, 1.04, 1.04}}},
                                   Json{{"bufferView", 1},
                                        {"componentType", 5125},
                                        {"count", indices.size()},
                                        {"type", "SCALAR"}}})}};
    if (!fs::write_text(bin, bytes).ok() || !fs::write_text(gltf, file.dump()).ok()) return false;
    return clusters::cluster_model(gltf, clusters::Mode::On, ImportLimits{}).ok();
}

struct DrawProbe {
    std::uint64_t frames = 0;
    std::map<std::string, std::uint64_t> causes;  // FrameRecord's at the start of a wait
    std::atomic<bool> done{false}, held{false};
    std::vector<double> ms;  // the worker's, read once `done`
    std::thread caller, timer;
    ~DrawProbe() {
        if (caller.joinable()) caller.join();
        if (timer.joinable()) timer.join();
    }
};

}  // namespace

void Editor::at_section_DR(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto probe = std::make_shared<DrawProbe>();
    // Holds the script for `seconds`; the frames meanwhile are the ones the pacer gave.
    // With `jobsDone` it also waits for the work on other threads, which draws 10 times a second while it runs (a loaded
    // machine may still be at what an earlier section started).
    auto hold = [this, probe](double seconds, bool jobsDone = false) {
        if (probe->timer.joinable()) probe->timer.join();
        probe->frames = atFramesDrawn_;
        probe->causes = frameRecord_.causes;
        probe->held = false;
        probe->timer = std::thread([p = probe.get(), seconds] {  // the probe joins it before it goes
            std::this_thread::sleep_for(std::chrono::duration<double>(seconds));
            p->held = true;
            app_wake("autotest");
        });
        atWaitUntil_ = [this, probe, jobsDone] {
            if (!probe->held.load()) return false;
            if (!jobsDone) return true;
            const jobs::Info pool = jobs::info();
            return !running_job() && pool.pending == 0 && pool.mainTasksQueued == 0;
        };
    };
    step(1, [this] {
        atOnDemand_ = true;
        if (!app_draws_on_demand()) FA_INFO("autotest", "this window draws on every refresh: nothing to check");
    });
    step(1, [hold] { hold(1.0, true); });  // what the last section left moving comes to rest
    step(1, [hold] { hold(2.0); });
    step(1, [this, probe] {
        if (!app_draws_on_demand()) return;
        const std::uint64_t drawn = atFramesDrawn_ - probe->frames;
        std::string why;
        for (const auto& [key, n] : frameRecord_.causes) {
            const auto before = probe->causes.find(key);
            const std::uint64_t more = n - (before == probe->causes.end() ? 0 : before->second);
            if (more) why += " " + key + "=" + std::to_string(more);
        }
        FA_INFO("autotest", "idle for 2 s: {} frames:{}", drawn, why);
        // The wake that ends the wait, what was still settling, and a panel without a file watcher (the autotest has none).
        at_check(drawn <= 10,
                 "a still editor draws almost nothing (" + std::to_string(drawn) + " frames in 2 s:" + why + ")");
    });
    step(1, [this, probe] {
        probe->caller = std::thread([this, probe] {  // what an MCP client's call does
            for (int i = 0; i < 9; ++i) {
                std::this_thread::sleep_for(std::chrono::milliseconds(230));
                const auto called = Clock::now();
                const CommandResult r = queue_.call("engine.info", Json::object(), nullptr);
                if (r.ok) probe->ms.push_back(std::chrono::duration<double, std::milli>(Clock::now() - called).count());
            }
            probe->done = true;
            app_wake("autotest");
        });
        atWaitUntil_ = [probe] { return probe->done.load(); };
    });
    step(1, [this, probe] {
        std::vector<double> ms = probe->ms;
        std::sort(ms.begin(), ms.end());
        at_check(ms.size() == 9, "every queued command answered");
        if (ms.empty() || !app_draws_on_demand()) return;
        FA_INFO("autotest", "queued command with the editor asleep: median {:.1f} ms, slowest {:.1f} ms",
                ms[ms.size() / 2], ms.back());
        at_check(ms[ms.size() / 2] < 150.0,
                 "a queued command wakes the editor (median " + std::to_string(ms[ms.size() / 2]) + " ms)");
    });
    step(1, [this, hold] {
        play();
        hold(2.0);
    });
    step(1, [this, probe] {
        const std::uint64_t drawn = atFramesDrawn_ - probe->frames;
        FA_INFO("autotest", "playing for 2 s: {} frames", drawn);
        // A window the system hides gets four a second.
        at_check(play_ == PlayState::Playing && drawn >= 6,
                 "a running game draws (" + std::to_string(drawn) + " frames in 2 s)");
        stop();
    });
    // A model of mesh clusters that arrives with no input: its pages stream in, a frame at a time, and then the editor
    // is still again.
    const std::string ball = "assets/at-clusters/ball.gltf";
    step(1, [this, probe, ball] {
        Renderer* r = engine_->renderer();
        if (!app_draws_on_demand() || !r) return;
        at_check(write_dense_ball(ball, "assets/at-clusters/ball.bin"), "a dense model and its clusters were written");
        r->set_gpu_driven(true);
        r->set_mesh_clusters(true, 1.0f);
        if (probe->caller.joinable()) probe->caller.join();
        probe->done = false;
        probe->caller = std::thread([this, probe, ball] {
            std::this_thread::sleep_for(std::chrono::milliseconds(230));
            (void)queue_.call(
                "scene.spawn",
                Json{{"id", "at-clusters"},
                     // The fixture scene is 2D: a unit is a pixel.
                     {"components", Json{{"Transform", Json{{"scale", {40, 40, 40}}}},
                                         {"MeshRenderer", Json{{"mesh", ball}}}}}},
                nullptr);
            probe->done = true;
            app_wake("autotest");
        });
        atWaitUntil_ = [probe] { return probe->done.load(); };
    });
    step(1, [hold] { hold(3.0, true); });
    // Larger on screen with the model already on the GPU: no job runs when the call arrives, and what finer pages it takes
    // is only known from what the frames of this editor read back.
    step(1, [this, probe] {
        if (!app_draws_on_demand()) return;
        if (const Renderer* r = engine_->renderer()) {
            const RenderStats s = r->stats(false);
            FA_INFO("autotest", "mesh clusters, small: {} of {} pages, {} wanted", s.clusterResidentPages,
                    s.clusterPages, s.clusterWantedPages);
        }
        if (probe->caller.joinable()) probe->caller.join();
        probe->done = false;
        probe->causes = frameRecord_.causes;
        probe->caller = std::thread([this, probe] {
            std::this_thread::sleep_for(std::chrono::milliseconds(230));
            (void)queue_.call("scene.set_component",
                              Json{{"id", "at-clusters"},
                                   {"component", "Transform"},
                                   {"fields", Json{{"scale", {900, 900, 900}}}},
                                   {"merge", true}},
                              nullptr);
            probe->done = true;
            app_wake("autotest");
        });
        atWaitUntil_ = [probe] { return probe->done.load(); };
    });
    step(1, [hold] { hold(2.0); });
    step(1, [this, probe, hold] {
        const Renderer* r = engine_->renderer();
        if (!app_draws_on_demand() || !r) return;
        const RenderStats s = r->stats(false);
        std::string why;
        for (const auto& [key, n] : frameRecord_.causes) {
            const auto before = probe->causes.find(key);
            const std::uint64_t more = n - (before == probe->causes.end() ? 0 : before->second);
            if (more) why += " " + key + "=" + std::to_string(more);
        }
        FA_INFO("autotest", "frames after the call:{}", why);
        FA_INFO("autotest", "mesh clusters, the model made larger: {} instances, {} of {} pages, {} wanted, {} missing",
                s.clusterInstances, s.clusterResidentPages, s.clusterPages, s.clusterWantedPages, s.clusterMissingPages);
        // A device without compute draws the mesh whole.
        if (s.clusterInstances > 0) {
            at_check(s.clusterWantedPages > 0 && s.clusterMissingPages == 0,
                     "the pages the view asks for arrived with no input (" + std::to_string(s.clusterMissingPages) +
                         " missing)");
            at_check(!r->cluster_streaming_pending(), "streaming at rest asks for no frame");
            at_check(why.find("work:mesh clusters") != std::string::npos,
                     "streaming asked for the frames it needs (" + why + ")");
        }
        hold(2.0, true);
    });
    step(1, [this, probe] {
        Renderer* r = engine_->renderer();
        if (app_draws_on_demand() && r) {
            const std::uint64_t drawn = atFramesDrawn_ - probe->frames;
            at_check(drawn <= 10, "a still editor with mesh clusters draws almost nothing (" + std::to_string(drawn) +
                                      " frames in 2 s)");
            (void)engine_->commands().call("scene.destroy", Json{{"id", "at-clusters"}});
            r->set_mesh_clusters(engine_->project().renderMeshClusters, engine_->project().renderMeshClusterError);
            r->set_gpu_driven(engine_->project().renderGpuDriven);
        }
        if (probe->caller.joinable()) probe->caller.join();
        if (probe->timer.joinable()) probe->timer.join();
        atOnDemand_ = false;
    });
}

}  // namespace fa::editor
