// M125: the harness of rt_compare.h and its scene. The effects and the path tracer draw the fixture; each region of the picture
// has a tolerance. A hit of either has the real surface (textures, smooth and mapped normals, holes): what is left between
// them is mostly light the effects do not trace (bounces) and the noise of one ray.
#include <doctest.h>

#include <filesystem>
#include <string>
#include <vector>

#include "fa/render/renderer.h"
#include "fa/runtime/engine.h"
#include "rt_compare.h"

using namespace fa;
using rt_compare::Region;

namespace {

Image flat(int width, int height, std::uint8_t r, std::uint8_t g, std::uint8_t b) {
    Image i;
    i.width = width;
    i.height = height;
    for (int p = 0; p < width * height; ++p) i.rgba.insert(i.rgba.end(), {r, g, b, std::uint8_t(255)});
    return i;
}

}  // namespace

TEST_CASE("rt compare: the error of a region is the difference of its average colour and of its pixels") {
    const Image grey = flat(8, 4, 100, 100, 100);
    Image other = grey;
    // The left half: one pixel column 20 up in red, its neighbour 20 down. The average stays, the pixels differ.
    for (int y = 0; y < 4; ++y) {
        other.rgba[std::size_t(y * 8 + 0) * 4] = 120;
        other.rgba[std::size_t(y * 8 + 1) * 4] = 80;
    }
    const Region left{"left", 0.0f, 0.0f, 0.5f, 1.0f, 1.0, 1.0};
    auto e = rt_compare::region_error(other, grey, left);
    CHECK(e.pixels == 16);
    CHECK(e.mean_diff == doctest::Approx(0.0));
    CHECK(e.pixel_diff == doctest::Approx(8.0 * 20.0 / 48.0));
    const Region right{"right", 0.5f, 0.0f, 1.0f, 1.0f, 1.0, 1.0};
    e = rt_compare::region_error(other, grey, right);
    CHECK(e.mean_diff == doctest::Approx(0.0));
    CHECK(e.pixel_diff == doctest::Approx(0.0));
    // A whole channel off: both numbers say by how much.
    e = rt_compare::region_error(flat(8, 4, 100, 90, 100), grey, right);
    CHECK(e.mean_diff == doctest::Approx(10.0));
    CHECK(e.pixel_diff == doctest::Approx(10.0 / 3.0));

    std::string report;
    CHECK_FALSE(rt_compare::compare(other, grey, std::vector<Region>{left, right}, report));
    CHECK(report.find("left") != std::string::npos);
    CHECK(report.find("OUT OF TOLERANCE") != std::string::npos);
    report.clear();
    CHECK(rt_compare::compare(other, grey, std::vector<Region>{right}, report));
    // Nothing compared is not a pass.
    CHECK_FALSE(rt_compare::compare(flat(4, 4, 100, 100, 100), grey, std::vector<Region>{right}, report));
    CHECK_FALSE(rt_compare::compare(grey, grey, std::vector<Region>{{"empty", 0.5f, 0.5f, 0.5f, 0.5f, 1, 1}}, report));
}

TEST_CASE("rt compare: the fixture scene by its ray traced effects and by the path tracer, region by region") {
    rt_compare::Project project("scene", 320, 180);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(project.config(), nullptr, &err), err);
    const Json status = e.ray_tracing_status();
    if (!status.value("supported", false)) {
        MESSAGE("skipped: this machine's device cannot trace rays (" << status.value("reason", std::string()) << ")");
        e.shutdown();
        return;
    }
    CHECK(status.value("active", false));

    Image effects, traced, reseeded;
    REQUIRE_MESSAGE(rt_compare::picture(e, 8, effects, err), err);
    REQUIRE_MESSAGE(rt_compare::reference(e, 64, 0, project.dir / "traced.png", traced, err), err);
    REQUIRE_MESSAGE(rt_compare::reference(e, 64, 1, project.dir / "reseeded.png", reseeded, err), err);

    // The noise of the reference: another seed moves no region's average by more than this.
    const std::vector<Region> noise{{"sky", 0.02f, 0.00f, 0.98f, 0.06f, 0.5, 0.5},
                                    {"wall", 0.36f, 0.12f, 0.62f, 0.30f, 2.0, 14.0},
                                    {"floor", 0.10f, 0.80f, 0.90f, 0.98f, 2.0, 14.0},
                                    {"glass", 0.52f, 0.47f, 0.61f, 0.63f, 4.0, 30.0},
                                    {"picture", 0.00f, 0.00f, 1.00f, 1.00f, 1.0, 10.0}};
    std::string report;
    CHECK_MESSAGE(rt_compare::compare(reseeded, traced, noise, report), report);
    MESSAGE("two seeds of the reference:\n" << report);

    // The effects against the reference, as measured on an Apple M5 with some room (mean / pixel): wall 53 / 48, floor
    // 22 / 17, crate 22 / 17, fence 44 / 28, mirror 16 / 26, glass 23 / 50, skinned 22 / 16, panel 1 / 1, spot 5 / 7, the
    // whole picture 20 / 19. The wall and what stands behind the fence are darker in the effects because they trace no
    // bounce there; the sky is the raster's in both.
    const std::vector<Region> regions{
        {"sky", 0.02f, 0.00f, 0.98f, 0.06f, 1.0, 1.0},      {"wall", 0.36f, 0.12f, 0.62f, 0.30f, 66.0, 60.0},
        {"floor", 0.10f, 0.80f, 0.90f, 0.98f, 32.0, 26.0},  {"crate", 0.24f, 0.37f, 0.34f, 0.45f, 32.0, 26.0},
        {"fence", 0.29f, 0.48f, 0.45f, 0.62f, 56.0, 40.0},  {"mirror", 0.47f, 0.41f, 0.53f, 0.50f, 26.0, 38.0},
        {"glass", 0.52f, 0.47f, 0.61f, 0.63f, 34.0, 64.0},  {"skinned", 0.675f, 0.35f, 0.72f, 0.55f, 32.0, 26.0},
        {"panel", 0.745f, 0.30f, 0.79f, 0.35f, 8.0, 8.0},   {"spot", 0.74f, 0.62f, 0.83f, 0.68f, 14.0, 14.0},
        {"picture", 0.00f, 0.00f, 1.00f, 1.00f, 28.0, 27.0}};
    report.clear();
    CHECK_MESSAGE(rt_compare::compare(effects, traced, regions, report), report);
    MESSAGE("effects against the path tracer:\n" << report);

    // The comparison sees a light that is missing.
    const Entity spot = e.world().find("spot");
    REQUIRE(spot != kNullEntity);
    e.world().destroy(spot);
    Image without;
    REQUIRE_MESSAGE(rt_compare::picture(e, 8, without, err), err);
    report.clear();
    CHECK_FALSE(rt_compare::compare(without, effects,
                                    std::vector<Region>{{"spot", 0.74f, 0.62f, 0.83f, 0.68f, 5.0, 10.0}}, report));
    MESSAGE("without the spot light:\n" << report);
    e.shutdown();
}
