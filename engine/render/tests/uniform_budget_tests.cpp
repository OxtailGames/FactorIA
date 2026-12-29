// The uniform memory of a frame (gpu::Device::take_uniforms): sokol's Metal and WebGPU buffer is 16 MB and passing it is
// an assertion. A capture that does not fit in what is left of the frame waits for a later one, never half drawn; a
// block that does not fit anywhere is refused and its draws are left out. A small budget set here makes a small room
// reach both, on every backend.
#include "test_util.h"

#include <algorithm>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/render/probe.h"
#include "fa/scene/components.h"
#include "render_internal.h"
#include "renderer_test_access.h"

using namespace fa;
using namespace fa::test;
using namespace fa::render;

namespace {

struct Own {
    Gfx& g;
    Renderer r;
    bool ok = false;
    std::string error;
    explicit Own(Gfx& gx) : g(gx) {
        RendererDesc d;
        d.designWidth = 320;
        d.designHeight = 180;
        d.sampleCount = 1;
        d.headless = true;
        d.adoptContext = true;
        ok = r.init(d, g.gpu.environment(), &error);
    }
    ~Own() { r.shutdown(); }
    Own(const Own&) = delete;
    Own& operator=(const Own&) = delete;
    void frame(World& w) {
        r.begin_frame();
        r.render_world(w, 0.0f);
        r.end_frame();
        g.gpu.end_frame();
    }
    Image picture(World& w) {
        frame(w);
        Image img;
        std::string err;
        INFO("capture error: " << err);
        REQUIRE(r.capture(img, &err));
        return img;
    }
};

Entity add_box(World& w, Vec3 pos, Vec3 scale, Color emissive) {
    const Entity e = make(w, "box", pos);
    w.get<Transform>(e)->scale = scale;
    auto& m = w.add<MeshRenderer>(e);
    m.mesh = "cube";
    m.color = Color{0, 0, 0, 1};
    m.unlit = true;
    m.emissive = emissive;
    m.castShadows = false;
    return e;
}

// A room of coloured walls seen by a camera, with `boxes` small cubes in it, each of a colour of its own (a draw each).
void build_room(World& w, int boxes) {
    const Entity cam = make(w, "cam", {0, 0, 2.5f});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    w.settings().ambientLight = Color{0, 0, 0, 1};
    w.settings().skyColor = Color{0, 0, 0, 1};
    w.settings().horizonColor = Color{0, 0, 0, 1};
    add_box(w, {3, 0, 0}, {0.2f, 6.4f, 6.4f}, Color{1, 0, 0, 1});
    add_box(w, {-3, 0, 0}, {0.2f, 6.4f, 6.4f}, Color{0, 1, 1, 1});
    add_box(w, {0, 3, 0}, {6.4f, 0.2f, 6.4f}, Color{0, 1, 0, 1});
    add_box(w, {0, -3, 0}, {6.4f, 0.2f, 6.4f}, Color{1, 0, 1, 1});
    add_box(w, {0, 0, -3}, {6.4f, 6.4f, 0.2f}, Color{1, 1, 0, 1});
    for (int i = 0; i < boxes; ++i) {
        const float a = float(i % 10), b = float(i / 10 % 10), d = float(i / 100);
        add_box(w, {-2.0f + a * 0.4f, -2.0f + b * 0.4f, -1.0f - d * 0.4f}, {0.1f, 0.1f, 0.1f},
                Color{0.1f + a * 0.08f, 0.1f + b * 0.08f, 0.1f + d * 0.2f, 1});
    }
}

bool half_float(Gfx& g) { return g.renderer.supports("floatTargets"); }

}  // namespace

TEST_CASE("uniform budget: a reflection probe's faces that do not fit wait for later frames, and none is half drawn") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!half_float(g)) return;
    constexpr int kBoxes = 300;
    const auto add_probe = [](World& w) {
        const Entity probe = make(w, "probe", {0, 0, 0});
        auto& rp = w.add<ReflectionProbe>(probe);
        rp.mode = ProbeMode::Realtime;
        rp.update = ProbeUpdate::OnDemand;
        rp.resolution = 64;
        rp.boxSize = {6, 6, 6};
        return probe;
    };
    // What the camera alone and one face take, from a run with no budget.
    const auto read_tile = [](Own& o, Entity probe, std::vector<float>& px) {
        ProbeTile tile;
        REQUIRE(renderer_probe_tile(o.r, probe.bits(), tile));
        std::string error;
        REQUIRE(renderer_read_probe_atlas(o.r, tile.x + kProbeBorder, tile.y + kProbeBorder, 64, 64, px, &error));
    };
    std::vector<float> whole;
    std::uint64_t camera = 0, largest = 0, all = 0;
    {
        Own o(g);
        REQUIRE(o.ok);
        World w;
        build_room(w, kBoxes);
        const Entity probe = add_probe(w);
        o.r.probe_set_budget(1);  // a face a frame: what each takes
        std::vector<std::uint64_t> used;
        for (int i = 0; i < 9; ++i) {
            o.frame(w);
            used.push_back(o.r.stats().uniformBytes);
            CHECK(o.r.stats().capturesDeferred == 0);
        }
        camera = used.back();
        for (const std::uint64_t u : used) {
            const std::uint64_t face = u > camera ? u - camera : 0;
            largest = std::max(largest, face);
            all += face;
        }
        read_tile(o, probe, whole);
    }
    REQUIRE(largest > 8 * 1024);  // the boxes are draws of their own, or the budget below tests nothing
    REQUIRE(all > largest * 3 / 2);
    Own o(g);
    REQUIRE(o.ok);
    World w;
    build_room(w, kBoxes);
    const Entity probe = add_probe(w);
    o.r.probe_set_budget(6);
    // A capture's draws stop 1 MiB or a quarter short of the capacity: room for the camera and the largest face, not for six.
    o.r.set_uniform_budget((camera + largest * 5 / 4) * 4 / 3);
    int deferred = 0, frames = 0;
    bool ready = false;
    for (; frames < 12 && !ready; ++frames) {
        o.frame(w);
        deferred += o.r.stats().capturesDeferred;
        CHECK(o.r.stats().uniformDrops == 0);
        const Json report = o.r.probe_report();
        ready = report["probes"][0]["state"] == "ready";
    }
    INFO("camera " << camera << " bytes, the largest face " << largest << " of " << all << ", frames " << frames);
    CHECK(ready);
    CHECK(deferred > 0);
    CHECK(frames >= 2);
    CHECK(o.r.probe_report()["probes"][0]["captures"] == 1);
    std::vector<float> pieces;
    read_tile(o, probe, pieces);
    CHECK(pieces == whole);
}

TEST_CASE("uniform budget: GI probe and probe volume captures that do not fit wait, and the picture is the same") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!half_float(g)) return;
    constexpr int kBoxes = 200;
    for (const bool volume : {false, true}) {
        CAPTURE(volume);
        const auto add = [&](World& w) {
            const Entity e = make(w, "gi", {0, 0, 0});
            if (volume) {
                auto& v = w.add<ProbeVolumeComponent>(e);
                v.mode = ProbeVolumeMode::Realtime;
                v.fitScene = false;
                v.size = {4, 4, 4};
                v.minSpacing = 2.0f;
                v.maxSpacing = 2.0f;
                v.probesPerFrame = 4;
                v.hysteresis = 0.0f;
                v.bounce = 0.0f;  // a capture reads no other probe's light: the order they are taken in does not show
            } else {
                auto& gi = w.add<RealtimeGI>(e);
                gi.size = {4, 0, 0};
                gi.spacing = 2.0f;
                gi.probesPerFrame = 3;
                gi.resolution = 16;
                gi.hysteresis = 0.0f;
                gi.bounce = 0.0f;
            }
            // A lit box: what the probes' light shows on.
            const Entity lit = make(w, "lit", {0, -1.0f, 0});
            w.get<Transform>(lit)->scale = {1.5f, 1.5f, 1.5f};
            auto& m = w.add<MeshRenderer>(lit);
            m.mesh = "cube";
            m.color = Color{1, 1, 1, 1};
            m.castShadows = false;
        };
        Image whole;
        std::uint64_t camera = 0, probes = 0;
        {
            Own o(g);
            REQUIRE(o.ok);
            World w;
            build_room(w, kBoxes);
            add(w);
            // Exact: a volume plans every probe it picks. Otherwise a loaded machine plans fewer than probesPerFrame.
            o.r.set_streamed_cells(w, nullptr, true);
            std::uint64_t most = 0;
            for (int i = 0; i < 100; ++i) {  // the volume's 343 probes, 4 a frame
                o.frame(w);
                most = std::max(most, o.r.stats().uniformBytes);
                CHECK(o.r.stats().capturesDeferred == 0);
            }
            whole = o.picture(w);
            World still;
            build_room(still, kBoxes);
            for (int i = 0; i < 3; ++i) o.frame(still);
            camera = o.r.stats().uniformBytes;
            REQUIRE(most > camera);
            probes = most - camera;
        }
        REQUIRE(probes > 64 * 1024);
        Own o(g);
        REQUIRE(o.ok);
        World w;
        build_room(w, kBoxes);
        add(w);
        // Room for the camera and a little over one of the probes a frame asks for.
        o.r.set_uniform_budget((camera + probes / (volume ? 3 : 2)) * 4 / 3);
        o.r.set_streamed_cells(w, nullptr, true);
        int deferred = 0;
        for (int i = 0; i < 600; ++i) {  // about one capture unit a frame: several rounds of the grid
            o.frame(w);
            deferred += o.r.stats().capturesDeferred;
            CHECK(o.r.stats().uniformDrops == 0);
        }
        INFO("camera " << camera << " bytes, the probes of a frame " << probes);
        CHECK(deferred > 0);
        const ImageDiff diff = diff_images(whole, o.picture(w), 0.0f);
        CHECK(diff.maxError == 0.0);
    }
}

TEST_CASE("uniform budget: draws that do not fit in a frame are left out and counted, not an assertion") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own o(g);
    REQUIRE(o.ok);
    World w;
    build_room(w, 300);
    const Image whole = o.picture(w);
    CHECK(o.r.stats().uniformDrops == 0);
    CHECK(o.r.stats().uniformBytes > 64 * 1024);
    o.r.set_uniform_budget(32 * 1024);
    const Image cut = o.picture(w);
    CHECK(o.r.stats().uniformDrops > 0);
    CHECK(o.r.stats().uniformBytes <= 32 * 1024);
    CHECK(diff_images(whole, cut, 0.0f).maxError > 0.0);
    o.r.set_uniform_budget(0);
    CHECK(diff_images(whole, o.picture(w), 0.0f).maxError == 0.0);
    CHECK(o.r.stats().uniformDrops == 0);
    if (!half_float(g)) return;
    // A synchronous capture has no later frame to wait for: it says so instead of giving a page with holes.
    const Entity probe = make(w, "probe", {0, 0, 0});
    w.add<ReflectionProbe>(probe).resolution = 64;
    o.r.set_uniform_budget(32 * 1024);
    Renderer::ProbePage page;
    std::string error;
    CHECK(!o.r.probe_capture(w, probe, page, &error));
    INFO("error: " << error);
    CHECK(error.find("uniform memory") != std::string::npos);
    o.r.set_uniform_budget(0);
    CHECK(o.r.probe_capture(w, probe, page, &error));
}
