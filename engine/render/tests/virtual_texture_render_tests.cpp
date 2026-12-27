// M128.2 on a GPU: a virtual texture's pages (import "virtual") against the whole picture. The page cache itself is tested
// without a GPU in virtual_texture_tests.cpp, the page file in engine/core/tests/test_virtual_texture_file.cpp.
#include "fa/core/asset_manifest.h"
#include "fa/core/image.h"
#include "fa/core/virtual_texture_file.h"
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <cstdlib>

using namespace fa;
using namespace fa::test;

namespace {

// Lines and cells at several sizes with a gradient over them: a page that is not the right one, or a border that does not
// match, shows.
Image picture(int side) {
    Image img;
    img.width = img.height = side;
    img.rgba.resize(std::size_t(side) * std::size_t(side) * 4);
    for (int y = 0; y < side; ++y)
        for (int x = 0; x < side; ++x) {
            std::uint8_t* p = &img.rgba[(std::size_t(y) * std::size_t(side) + std::size_t(x)) * 4];
            p[0] = std::uint8_t(((x / 16) ^ (y / 16)) & 1 ? 220 : 30);
            p[1] = std::uint8_t((x * 255) / side);
            p[2] = std::uint8_t((y * 255) / side);
            p[3] = 255;
        }
    return img;
}

// assets/vt/<name>.png with its import setting "virtual".
std::string put_picture(Gfx& g, const std::string& name, int side, const char* mode) {
    const std::string path = "assets/vt/" + name + ".png";
    std::filesystem::create_directories(g.projectDir / "assets" / "vt");
    const Image img = picture(side);
    REQUIRE(save_png(img, fs::path_to_utf8(g.projectDir / fs::path_from_utf8(path))).ok());
    REQUIRE(assets::update_manifest([&](Json& doc) { doc["assets"][path]["import"]["virtual"] = mode; }).ok());
    return path;
}

// A floor seen at a slant: near it the finest level, far away coarse ones, and pages change across it.
struct Floor {
    World w;
    Entity cam{}, floor{};
    explicit Floor(const std::string& texture) {
        cam = make(w, "cam", {0, 1.6f, 5});
        auto& c = w.add<Camera>(cam);
        c.projection = Projection::Perspective;
        c.fov = 60;
        w.get<Transform>(cam)->rotation = {-20, 0, 0};
        w.settings().ambientLight = Color{1, 1, 1, 1};
        floor = make(w, "floor", {0, 0, 0});
        w.get<Transform>(floor)->scale = {8, 1, 8};
        auto& m = w.add<MeshRenderer>(floor);
        m.mesh = "plane";
        m.texture = texture;
    }
};

// The mean difference of two pictures, 0 to 1, and the share of pixels more than 24 steps apart.
struct Difference {
    double mean = 0.0, off = 0.0;
};
Difference difference(const Image& a, const Image& b) {
    REQUIRE(a.width == b.width);
    REQUIRE(a.height == b.height);
    Difference d;
    for (std::size_t i = 0; i < a.rgba.size(); i += 4) {
        int worst = 0;
        for (std::size_t c = 0; c < 3; ++c) {
            const int e = std::abs(int(a.rgba[i + c]) - int(b.rgba[i + c]));
            d.mean += e;
            worst = std::max(worst, e);
        }
        d.off += worst > 24 ? 1.0 : 0.0;
    }
    const double pixels = double(a.rgba.size() / 4);
    d.mean /= pixels * 3.0 * 255.0;
    d.off /= pixels;
    return d;
}

bool ready(Gfx& g) {
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!g.renderer.supports("virtualTextures")) {
        MESSAGE("virtualTextures is not supported on this GPU: the test did not run");
        return false;
    }
    // A dev run (one that compiles) makes the page files itself.
    g.renderer.set_shader_compiler([](const std::string&, const std::string&) -> Result<Json> {
        return Error{"no compiler in this test", ""};
    });
    g.renderer.set_texture_streaming({}, 16.0);
    return true;
}

Image settle(Gfx& g, World& w, int frames) {
    for (int i = 0; i + 1 < frames; ++i) g.draw(w);
    return g.draw(w);
}

}  // namespace

TEST_CASE("virtual texture: a still camera shows what the whole texture shows, and stops loading") {
    Gfx g(320, 180);
    if (!ready(g)) return;
    Floor whole(put_picture(g, "floor_off", 2048, "off"));
    const Image expected = settle(g, whole.w, 4);
    Floor paged(put_picture(g, "floor_on", 2048, "on"));
    const Image got = settle(g, paged.w, 40);
    const render::VirtualTextureStats s = g.renderer.virtual_texture_stats();
    INFO("textures " << s.textures << " resident " << s.residentPages << " wanted " << s.wantedPages << " missing "
                     << s.missingPages << " uploads " << s.uploads << " failed " << s.failed);
    CHECK(s.paging);
    CHECK(s.textures == 1);
    CHECK(s.failed == 0);
    CHECK(s.residentPages > 1);
    CHECK(s.residentPages < 340);  // of 341: only what the view shows
    CHECK(s.loadingPages == 0);
    const Difference d = difference(expected, got);
    INFO("mean " << d.mean << " off " << d.off);
    CHECK(d.mean < 0.01);
    CHECK(d.off < 0.02);
    if (const char* dir = std::getenv("FA_TEST_DUMP")) {
        CHECK(save_png(expected, std::string(dir) + "/vt_whole.png").ok());
        CHECK(save_png(got, std::string(dir) + "/vt_paged.png").ok());
    }
    const std::uint64_t uploads = s.uploads;
    settle(g, paged.w, 20);
    CHECK(g.renderer.virtual_texture_stats().uploads == uploads);
}
