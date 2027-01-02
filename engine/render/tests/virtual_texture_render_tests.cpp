// M128.2 on a GPU: a virtual texture's pages (import "virtual") against the whole picture. The page cache itself is tested
// without a GPU in virtual_texture_tests.cpp, the page file in engine/core/tests/test_virtual_texture_file.cpp.
#include "fa/core/asset_manifest.h"
#include "fa/core/image.h"
#include "fa/core/jobs.h"
#include "fa/core/virtual_texture_file.h"
#include "../src/assets_virtual.h"
#include "../src/renderer_test_access.h"
#include "../../audio/tests/alloc_counter.h"
#include "fa/render/compute.h"
#include "test_util.h"

#include <algorithm>
#include <array>
#include <atomic>
#include <chrono>
#include <cmath>
#include <cstdlib>
#include <thread>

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

// The same with every pixel transparent.
std::string put_clear(Gfx& g, const std::string& name, int side) {
    const std::string path = put_picture(g, name, side, "on");
    Image img = picture(side);
    for (std::size_t i = 3; i < img.rgba.size(); i += 4) img.rgba[i] = 0;
    REQUIRE(save_png(img, fs::path_to_utf8(g.projectDir / fs::path_from_utf8(path))).ok());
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
    g.renderer.set_shader_compiler(
        [](const std::string&, const std::string&) -> Result<Json> { return Error{"no compiler in this test", ""}; });
    g.renderer.set_texture_streaming({}, 16.0);
    return true;
}

// Looking down at the middle of the floor from close by, or at all of it from far.
void w_near(Floor& f) {
    f.w.get<Transform>(f.cam)->position = {1.5f, 0.5f, 1.0f};
    f.w.get<Transform>(f.cam)->rotation = {-45, 30, 0};
}
void w_far(Floor& f) {
    f.w.get<Transform>(f.cam)->position = {0, 30, 30};
    f.w.get<Transform>(f.cam)->rotation = {-45, 0, 0};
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

TEST_CASE("virtual texture: after a camera cut nothing is missing, and it sharpens") {
    Gfx g(320, 180);
    if (!ready(g)) return;
    Floor whole(put_picture(g, "cut_off", 2048, "off"));
    w_near(whole);
    const Image expected = settle(g, whole.w, 4);
    Floor paged(put_picture(g, "cut_on", 2048, "on"));
    settle(g, paged.w, 40);  // the far view first: coarse pages only
    w_near(paged);
    const Image first = g.draw(paged.w);
    const Difference cut = difference(expected, first);
    INFO("first frame: mean " << cut.mean << " off " << cut.off);
    CHECK(cut.mean < 0.05);  // blurrier at worst (a coarser page stands in), never black or another picture
    const Image later = settle(g, paged.w, 40);
    const Difference d = difference(expected, later);
    INFO("later: mean " << d.mean << " off " << d.off);
    CHECK(d.mean < 0.01);
    CHECK(d.mean <= cut.mean);
}

TEST_CASE("virtual texture: a normal map, two cameras and two eyes read their pages") {
    Gfx g(320, 180);
    if (!ready(g)) return;
    const auto scene = [&](Floor& f, const std::string& normal) {
        const Entity sun = make(f.w, "sun", {0, 4, 0});
        f.w.add<Light>(sun).type = LightType::Directional;
        f.w.get<Transform>(sun)->rotation = {-50, 30, 0};
        f.w.settings().ambientLight = Color{0.3f, 0.3f, 0.3f, 1};
        f.w.get<MeshRenderer>(f.floor)->normalMap = normal;
    };
    Floor whole(put_picture(g, "both_off", 2048, "off"));
    scene(whole, put_picture(g, "normal_off", 2048, "off"));
    Floor paged(put_picture(g, "both_on", 2048, "on"));
    scene(paged, put_picture(g, "normal_on", 2048, "on"));

    SUBCASE("one camera") {
        const Image expected = settle(g, whole.w, 4);
        const Difference d = difference(expected, settle(g, paged.w, 60));
        INFO("mean " << d.mean << " off " << d.off);
        CHECK(d.mean < 0.01);
        CHECK(g.renderer.virtual_texture_stats().textures == 2);
    }
    SUBCASE("two cameras") {
        for (Floor* f : {&whole, &paged}) {
            f->w.get<Camera>(f->cam)->viewport = {0, 0, 0.5f, 1};
            const Entity second = make(f->w, "cam2", {3, 0.8f, 1});
            auto& c = f->w.add<Camera>(second);
            c.projection = Projection::Perspective;
            c.viewport = {0.5f, 0, 0.5f, 1};
            f->w.get<Transform>(second)->rotation = {-30, 60, 0};
        }
        const Image expected = settle(g, whole.w, 4);
        const Difference d = difference(expected, settle(g, paged.w, 60));
        INFO("mean " << d.mean << " off " << d.off);
        CHECK(d.mean < 0.01);
    }
    SUBCASE("two eyes") {
        const auto eyes = [&](Floor& f, int frames) {
            render::StereoView view;
            view.head = f.cam;
            view.width = view.height = 160;
            view.eyes[0].offset = {-0.2f, 0, 0};
            view.eyes[1].offset = {0.2f, 0, 0};
            g.renderer.set_stereo(&view);
            settle(g, f.w, frames);
            std::array<Image, 2> out;
            for (int i = 0; i < 2; ++i) {
                std::string error;
                REQUIRE_MESSAGE(g.renderer.capture_eye(i, out[std::size_t(i)], &error), error);
            }
            g.renderer.set_stereo(nullptr);
            return out;
        };
        const auto expected = eyes(whole, 4);
        const auto got = eyes(paged, 60);
        for (std::size_t i = 0; i < 2; ++i) {
            const Difference d = difference(expected[i], got[i]);
            INFO("eye " << i << " mean " << d.mean << " off " << d.off);
            CHECK(d.mean < 0.01);
        }
        CHECK(g.renderer.virtual_texture_stats().failed == 0);
    }
}

TEST_CASE("virtual texture: a hundred of them keep to the budget") {
    Gfx g(320, 180);
    if (!ready(g)) return;
    render::TextureStreamingSettings settings;
    settings.budgetMB = settings.mobileBudgetMB = settings.webBudgetMB = 16;
    g.renderer.set_texture_streaming(settings, 16.0);
    World w;
    const Entity cam = make(w, "cam", {0, 0, 14});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    w.settings().ambientLight = Color{1, 1, 1, 1};
    for (int i = 0; i < 100; ++i) {
        const std::string path = put_picture(g, "many" + std::to_string(i), 512, "on");
        const Entity e = make(w, ("quad" + std::to_string(i)).c_str(), {float(i % 10) - 4.5f, float(i / 10) - 4.5f, 0});
        auto& m = w.add<MeshRenderer>(e);
        m.mesh = "cube";
        m.texture = path;
    }
    settle(g, w, 2);
    // Every page file is made and every copy read by a job, one set at a time: wait for them all.
    RendererTestAccess::virtual_textures(g.renderer)->complete();
    settle(g, w, 60);
    const render::VirtualTextureStats s = g.renderer.virtual_texture_stats();
    INFO("textures " << s.textures << " resident " << s.residentPages << "/" << s.capacityPages << " atlas "
                     << s.atlasBytes << " coarse " << s.coarseBytes << " evictions " << s.evictions);
    CHECK(s.textures == 100);
    CHECK(s.failed == 0);
    CHECK(s.atlasBytes <= 4u * 1024 * 1024);
    CHECK(s.residentPages <= s.capacityPages);
    CHECK(s.coarseBytes <= 40u * 1024 * 1024);  // copies of 256 once a quarter of the budget is taken
    const std::uint64_t evictions = s.evictions;
    settle(g, w, 20);
    CHECK(g.renderer.virtual_texture_stats().evictions == evictions);  // a set that does not fit stays put
}

TEST_CASE("virtual texture: an area is read ahead, and the debug view colours what is read") {
    Gfx g(320, 180);
    if (!ready(g)) return;
    const std::string path = put_picture(g, "area", 4096, "on");
    Floor f(path);
    w_far(f);
    settle(g, f.w, 40);
    const std::uint64_t before = g.renderer.virtual_texture_stats().uploads;
    g.renderer.preload_virtual_area(path, {0.5f, 0.5f, 0.75f, 0.75f}, 0);  // 8 x 8 pages of level 0
    settle(g, f.w, 40);
    CHECK(g.renderer.virtual_texture_stats().uploads >= before + 64);

    // From close by, where the floor fills the lower half of the picture.
    f.w.get<Transform>(f.cam)->position = {0, 1.6f, 5};
    f.w.get<Transform>(f.cam)->rotation = {-20, 0, 0};
    const Image lit = settle(g, f.w, 40);
    g.renderer.set_debug_view(DebugView::VirtualPages);
    const Image tinted = settle(g, f.w, 4);
    g.renderer.set_debug_view(DebugView::None);
    CHECK(difference(lit, tinted).off > 0.2);
}

TEST_CASE("virtual texture: pages made by a function instead of a file") {
    Gfx g(64, 64);
    if (!ready(g)) return;
    render::AssetVirtual* vt = RendererTestAccess::virtual_textures(g.renderer);
    REQUIRE(vt);
    World w;
    make(w, "cam", {0, 0, 5});
    g.draw(w);
    VtGeometry geometry{1024, 1024};
    std::atomic<int> asked{0};
    const std::uint32_t id =
        vt->add(geometry, gpu::PixelFormat::Rgba8, [&asked](int, int, int) -> Result<std::vector<std::uint8_t>> {
            ++asked;
            return std::vector<std::uint8_t>(kVtPageBytes, 128);
        });
    REQUIRE(id != 0);
    CHECK(vt->generated(id) == nullptr);  // nothing resident yet
    CHECK(g.renderer.complete_texture_streaming() > 0);
    REQUIRE(vt->generated(id) != nullptr);
    CHECK(vt->generated(id)->width == 1024);
    CHECK(asked == 1);  // its coarsest page
    vt->cache().want(id, 0, 3, 4);
    g.renderer.complete_texture_streaming();
    CHECK(vt->cache().resident(id, 0, 3, 4));
    vt->remove(id);
    CHECK(vt->generated(id) == nullptr);
}

TEST_CASE("virtual texture: a traced mirror reads its coarse copy") {
    Gfx g(320, 180);
    if (!ready(g)) return;
    if (!g.renderer.supports("raytracing") || !g.renderer.supports("raytracingTextures")) {
        MESSAGE("this device does not trace textured surfaces: the test did not run");
        return;
    }
    render::RayTracingSettings rays;
    rays.enabled = rays.reflections = true;
    g.renderer.set_ray_tracing(rays);
    const auto mirror = [&](Floor& f) {
        const Entity wall = make(f.w, "mirror", {0, 1.5f, -3});
        f.w.get<Transform>(wall)->scale = {8, 3, 0.1f};
        auto& m = f.w.add<MeshRenderer>(wall);
        m.mesh = "cube";
        m.metallic = 1.0f;
        m.roughness = 0.0f;
        f.w.get<Transform>(f.cam)->rotation = {-8, 0, 0};
    };
    Floor whole(put_picture(g, "rays_off", 1024, "off"));
    mirror(whole);
    const Image expected = settle(g, whole.w, 12);
    Floor paged(put_picture(g, "rays_on", 1024, "on"));
    mirror(paged);
    // The copy of a picture of 1024 is the picture: rays see the same, whatever pages are resident.
    const Difference d = difference(expected, settle(g, paged.w, 40));
    INFO("mean " << d.mean << " off " << d.off);
    CHECK(d.mean < 0.01);
    CHECK(g.renderer.virtual_texture_stats().coarseBytes >= 1024u * 1024 * 4);
}

TEST_CASE("virtual texture: numbered tiles are joined only by \"on\" on the first of them") {
    Gfx g(320, 180);
    if (!ready(g)) return;
    std::filesystem::create_directories(g.projectDir / "assets" / "vt");
    const auto put = [&](const std::string& name) {
        REQUIRE(save_png(picture(512), fs::path_to_utf8(g.projectDir / "assets" / "vt" / name)).ok());
    };
    put("apart.1001.png");
    put("apart.1002.png");
    put("joined.1001.png");
    REQUIRE(assets::update_manifest([](Json& doc) {
                doc["assets"]["assets/vt/joined.1001.png"]["import"]["virtual"] = "on";
            }).ok());
    Floor apart("assets/vt/apart.1001.png");
    settle(g, apart.w, 6);
    CHECK(g.renderer.virtual_texture_stats().textures == 0);
    CHECK(g.renderer.virtual_texture_stats().building == 0);
    Floor joined("assets/vt/joined.1001.png");
    settle(g, joined.w, 30);
    const std::uint64_t one = g.renderer.virtual_texture_stats().uploads;
    CHECK(g.renderer.virtual_texture_stats().textures == 1);
    // A tile that appears beside it reloads the set.
    put("joined.1002.png");
    g.renderer.reload_asset("assets/vt/joined.1002.png");
    settle(g, joined.w, 30);
    CHECK(g.renderer.virtual_texture_stats().textures == 1);
    CHECK(g.renderer.virtual_texture_stats().uploads > one);
    CHECK(g.renderer.virtual_texture_stats().failed == 0);
    // The same two files as two rows are another picture: the page file is made again.
    const auto wide = [&g] {  // the page files that are wider than they are tall, and the ones that are taller
        std::pair<int, int> n{0, 0};
        for (const auto& entry : std::filesystem::directory_iterator(g.projectDir / ".factoria/cache/vt")) {
            if (entry.path().extension() != ".fvt") continue;
            const std::string file = fs::path_to_utf8(entry.path());
            const auto info = read_vt_info(ktx2_file_reader(file), std::uint64_t(fs::file_size(file)), file);
            REQUIRE(info);
            n.first += info->width > info->height;  // the square ones are other cases' pictures
            n.second += info->width < info->height;
        }
        return n;
    };
    REQUIRE(wide() == std::pair{1, 0});
    std::filesystem::rename(g.projectDir / "assets/vt/joined.1002.png", g.projectDir / "assets/vt/joined.1011.png");
    g.renderer.reload_asset("assets/vt/joined.1011.png");
    settle(g, joined.w, 30);
    CHECK(wide() == std::pair{0, 1});
}

TEST_CASE("virtual texture: an unknown setting is said, and an area whose pages are not made yet") {
    Gfx g(320, 180);
    if (!ready(g)) return;
    const std::string path = put_picture(g, "misspelt", 512, "onn");
    clear_recent_logs();
    Floor f(path);
    settle(g, f.w, 4);
    int said = 0;
    for (const LogEntry& l : recent_logs(200, LogLevel::Warn))
        said += l.message.find("\"onn\" in its import settings is not one of auto, on, off") != std::string::npos;
    CHECK(said == 1);
    const std::string later = put_picture(g, "area_later", 1024, "on");
    CHECK_FALSE(g.renderer.preload_virtual_area(later, {0.0f, 0.0f, 0.5f, 0.5f}, 0));
    Floor made(later);
    settle(g, made.w, 30);
    CHECK(g.renderer.preload_virtual_area(later, {0.0f, 0.0f, 0.5f, 0.5f}, 0));
    CHECK(g.renderer.preload_virtual_area(path, {0.0f, 0.0f, 0.5f, 0.5f}, 0));  // not virtual: nothing to wait for
}

TEST_CASE("virtual texture: it has a pixel limit of its own, and is flat while its pages are made") {
    Gfx g(320, 180);
    if (!ready(g)) return;
    ImportLimits limits;
    limits.maxImagePixels = 200000;  // under 512 x 512: a whole texture of that size is refused
    g.renderer.set_import_limits(limits);
    Floor paged(put_picture(g, "over_whole", 512, "on"));
    const Image got = settle(g, paged.w, 30);
    CHECK(g.renderer.virtual_texture_stats().textures == 1);
    CHECK(g.renderer.virtual_texture_stats().failed == 0);
    CHECK(g.renderer.virtual_texture_stats().residentPages > 1);
    CHECK(got.width == 320);
    limits.maxVirtualTexturePixels = 200000;
    g.renderer.set_import_limits(limits);
    Floor refused(put_picture(g, "over_both", 512, "on"));
    clear_recent_logs();
    settle(g, refused.w, 4);
    CHECK(g.renderer.virtual_texture_stats().textures == 1);
    CHECK(g.renderer.virtual_texture_stats().building == 0);
    CHECK(g.renderer.virtual_texture_stats().failed == 1);
    bool named = false;
    for (const LogEntry& l : recent_logs(200, LogLevel::Error))
        named = named || l.message.find("maxVirtualTexturePixels = 200000") != std::string::npos;
    CHECK(named);
}

TEST_CASE("virtual texture: the whole copy of a page file that is there is read by a job") {
    Gfx g(320, 180);
    if (!ready(g)) return;
    Floor f(put_picture(g, "read_later", 1024, "on"));
    settle(g, f.w, 30);
    CHECK(g.renderer.virtual_texture_stats().textures == 1);
    g.renderer.clear_asset_cache();
    CHECK(g.renderer.virtual_texture_stats().textures == 0);
    g.draw(f.w);  // the page file is there: its header is read, and nothing more on this thread
    CHECK(g.renderer.virtual_texture_stats().textures == 0);
    CHECK(g.renderer.virtual_texture_stats().building == 0);  // nothing to make
    settle(g, f.w, 30);
    CHECK(g.renderer.virtual_texture_stats().textures == 1);
    CHECK(g.renderer.virtual_texture_stats().residentPages > 1);
    CHECK(g.renderer.virtual_texture_stats().failed == 0);
}

TEST_CASE("virtual texture: emptying the cache waits for the page file being made") {
    REQUIRE(jobs::start(jobs::Settings::threads(2)).ok());
    bool ran = false;
    {
        Gfx g(320, 180);
        if (ready(g)) {
            ran = true;
            // The page files in the cache: the finished ones, or the ones being written (beside their name).
            const auto files = [&g](bool written) {
                int n = 0;
                std::error_code ec;
                for (const auto& entry : std::filesystem::directory_iterator(g.projectDir / ".factoria/cache/vt", ec))
                    if ((entry.path().extension() == ".fvt") != written &&
                        (!written || entry.path().filename().string().find(".fa-tmp") != std::string::npos))
                        ++n;
                return n;
            };
            Floor f(put_picture(g, "cut_short", 4096, "on"));
            const int before = files(false);
            // Frames without a capture, which would wait for the file, until the job writes it.
            for (int i = 0; i < 20000 && files(true) == 0; ++i) {
                g.renderer.begin_frame();
                g.renderer.render_world(f.w, 1.0f / 60.0f);
                g.renderer.end_frame();
                g.gpu.end_frame();
                std::this_thread::sleep_for(std::chrono::milliseconds(1));
            }
            REQUIRE(files(true) == 1);
            g.renderer.clear_asset_cache();
            CHECK(files(true) == 0);  // the job has ended: nothing writes into a folder that may be going away
            jobs::stop();             // runs what is left to the end
            CHECK(files(false) == before);
        }
    }
    if (!ran) jobs::stop();
}

TEST_CASE("virtual texture: a preloaded one is paged like one loaded on first use") {
    Gfx g(320, 180);
    if (!ready(g)) return;
    const std::string path = put_picture(g, "preloaded", 1024, "on");
    const auto kind = Renderer::BackgroundKind::Texture;
    // A preload, as the background loader runs it: read, decode, upload.
    const auto preload = [&] {
        Renderer::BackgroundWork work = g.renderer.background_work(path, kind);
        auto file = work.read();
        REQUIRE(file.ok());
        IoResult r = work.decode(*file);
        REQUIRE(r.ok);
        g.renderer.adopt_background(path, kind, r, false);
    };
    preload();
    Floor f(path);
    settle(g, f.w, 30);
    CHECK(g.renderer.virtual_texture_stats().textures == 1);
    CHECK(g.renderer.virtual_texture_stats().failed == 0);
    CHECK(g.renderer.virtual_texture_stats().residentPages > 1);
}

TEST_CASE("virtual texture: a still view is looked at every fourth frame and allocates what whole textures do") {
    Gfx g(320, 180);
    if (!ready(g)) return;
    Floor whole(put_picture(g, "still_whole", 512, "off"));
    Floor paged(put_picture(g, "still_paged", 1024, "on"));
    const auto frames = [&](Floor& f, int n) {
        for (int i = 0; i < n; ++i) {
            g.renderer.begin_frame();
            g.renderer.render_world(f.w, 0.0f);
            g.renderer.end_frame();
            g.gpu.end_frame();
        }
    };
    // What one still frame allocates on this thread, the lowest of eight (a look at the feedback costs more).
    const auto allocations = [&](Floor& f) {
        std::size_t least = static_cast<std::size_t>(-1);
        for (int i = 0; i < 8; ++i) {
            const audio_test::AllocCounter::Scope scope;
            frames(f, 1);
            least = std::min(least, scope.count());
        }
        return least;
    };
    settle(g, whole.w, 20);
    frames(whole, 8);
    const std::size_t plain = allocations(whole);
    settle(g, paged.w, 30);
    CHECK(g.renderer.virtual_texture_stats().missingPages == 0);
    frames(paged, 8);
    const std::uint64_t reads = g.renderer.virtual_texture_stats().feedbackReads;
    frames(paged, 40);
    // Every fourth of 40 frames (a read is counted when its pixels are back, so one either way).
    const std::uint64_t still40 = g.renderer.virtual_texture_stats().feedbackReads - reads;
    CHECK(still40 >= 9);
    CHECK(still40 <= 11);
    const std::size_t still = allocations(paged);
    MESSAGE("allocations of a still frame: whole textures ", plain, ", virtual ", still);
    if (audio_test::AllocCounter::available) CHECK(still <= plain);
    // The camera moves: the next frame looks at once, every frame.
    const auto move = [&](int n) {
        for (int i = 0; i < n; ++i) {
            paged.w.get<Transform>(paged.cam)->position.x += 0.01f;
            frames(paged, 1);
        }
    };
    move(2);
    const std::uint64_t before = g.renderer.virtual_texture_stats().feedbackReads;
    move(8);
    CHECK(g.renderer.virtual_texture_stats().feedbackReads - before >= 7);
}

TEST_CASE("virtual texture: what is seen through does not hide the pages behind it from the feedback") {
    Gfx g(320, 180);
    if (!ready(g)) return;
    const std::string under = put_picture(g, "behind", 4096, "on");
    // Close over the floor, where its fine pages are read: the coarsest one alone would show at once.
    const auto close = [](Floor& f) {
        f.w.get<Transform>(f.cam)->position = {0, 0.7f, 2.0f};
        f.w.get<Transform>(f.cam)->rotation = {-35, 0, 0};
    };
    Floor alone(under);
    close(alone);
    const Image expected = settle(g, alone.w, 40);
    // A sheet between the camera and the floor that shows nothing: cut away (glTF MASK), then blended away.
    for (const bool clip : {true, false}) {
        CAPTURE(clip);
        g.renderer.clear_asset_cache();
        const std::string clear = put_clear(g, clip ? "cut_sheet" : "blend_sheet", 256);
        Floor behind(under);
        close(behind);
        MeshMaterial m;
        m.name = "sheet";
        m.texture = clear;
        m.clip = clip;
        m.blend = !clip;
        m.doubleSided = true;
        MeshInput in;
        in.positions = {-1, -1, 0, 1, -1, 0, 1, 1, 0, -1, 1, 0};
        in.uvs = {0, 1, 1, 1, 1, 0, 0, 0};
        in.normals = {0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1};
        in.indices = {0, 1, 2, 0, 2, 3};
        in.hasIndices = true;
        in.submeshes = {{m, 0, 6}};
        auto id = behind.w.meshes().create(in);
        REQUIRE(id.ok());
        const Entity sheet = make(behind.w, "sheet", {0, 0.5f, 1.75f});  // every ray to the floor goes through it
        auto& mr = behind.w.add<MeshRenderer>(sheet);
        mr.mesh = *id;
        // What is seen through takes half of each picture: the eight jitters and both halves are 16 pictures, and a still
        // view is looked at every fourth frame.
        const Image got = settle(g, behind.w, 40 + 16 * 4);
        CHECK(g.renderer.virtual_texture_stats().textures == 2);
        const Difference d = difference(expected, got);
        CHECK(d.mean < 0.01);
        CHECK_MESSAGE(d.off < 0.01, d.off, " ", picture_difference(expected, got, 24));
    }
}

TEST_CASE("virtual texture: a mesh placed by GPU buffers reads the whole copy") {
    Gfx g(320, 180);
    if (!ready(g)) return;
    install_materials();
    std::string why;
    if (!g.renderer.compute().available(&why)) return;
    g.renderer.set_shader_compiler({});  // the buffer materials run from their twins
    const char* const fill = "materials/meshbuf_fill.material.json";
    auto buffer = g.renderer.compute().create_buffer(fill, "points", 8);
    REQUIRE_MESSAGE(buffer.ok(), buffer.error().to_string());
    // One white instance at the origin that adds no light of its own: the picture is the texture.
    const auto written = g.renderer.compute().write_buffer(
        *buffer, 0, Json::array({Json::object({{"pos", {0, 0, 0, 1}}, {"tint", {1, 1, 1, 0}}})}));
    REQUIRE_MESSAGE(written.ok(), written.error().to_string());
    const auto draw = [&](const std::string& texture) {
        World w;
        const Entity cam = make(w, "cam", {0, 0, 4});
        auto& c = w.add<Camera>(cam);
        c.projection = Projection::Perspective;
        c.fov = 60;
        w.settings().ambientLight = Color{1, 1, 1, 1};
        const Entity e = make(w, "points", {0, 0, 0});
        w.get<Transform>(e)->scale = {6, 6, 6};
        auto& m = w.add<MeshRenderer>(e);
        m.mesh = "cube";
        m.texture = texture;
        m.material = "materials/meshbuf.material.json";
        m.materialParams = Json::object({{"points", *buffer}});
        m.instances = 1;
        return settle(g, w, 20);
    };
    const Image expected = draw(put_picture(g, "placed_off", 1024, "off"));
    REQUIRE(ready(g));  // a dev run again: it makes the page file
    const Image got = draw(put_picture(g, "placed_on", 1024, "on"));
    CHECK(g.renderer.stats().materialFallbacks.empty());
    CHECK(g.renderer.virtual_texture_stats().textures == 1);
    const Difference d = difference(expected, got);
    CHECK(d.mean < 0.01);
    CHECK(d.off < 0.01);
    REQUIRE(g.renderer.compute().destroy_buffer(*buffer).ok());
}

TEST_CASE("virtual texture: a smaller budget makes the atlas smaller, and the pages come back") {
    Gfx g(320, 180);
    if (!ready(g)) return;
    Floor f(put_picture(g, "shrink", 1024, "on"));
    const Image expected = settle(g, f.w, 40);
    const render::VirtualTextureStats big = g.renderer.virtual_texture_stats();
    render::TextureStreamingSettings settings;
    settings.budgetMB = settings.mobileBudgetMB = settings.webBudgetMB = 64;
    g.renderer.set_texture_streaming(settings, 16.0);
    const Image got = settle(g, f.w, 40);
    const render::VirtualTextureStats small = g.renderer.virtual_texture_stats();
    INFO("atlas " << big.atlasBytes << " then " << small.atlasBytes);
    CHECK(small.atlasBytes < big.atlasBytes);
    CHECK(small.atlasBytes <= 16u * 1024 * 1024);
    CHECK(small.capacityPages < big.capacityPages);
    CHECK(small.residentPages > 1);
    const Difference d = difference(expected, got);
    CHECK(d.mean < 0.01);
    CHECK(d.off < 0.01);
}

TEST_CASE("virtual texture: a device that cannot page streams the whole copy from the page file") {
    Gfx g(320, 180);
    if (!ready(g)) return;
    render::TextureStreamingSettings streaming;
    streaming.enabled = true;
    streaming.budgetMB = 64;
    g.renderer.set_texture_streaming(streaming, 16.0);
    Floor first(put_picture(g, "unpaged_first", 64, "off"));
    g.draw(first.w);  // the asset cache is there
    RendererTestAccess::virtual_textures(g.renderer)->refuse_paging();
    Floor f(put_picture(g, "unpaged", 2048, "on"));
    w_far(f);
    settle(g, f.w, 40);
    CHECK_FALSE(g.renderer.virtual_texture_stats().paging);
    const render::TextureStreamingStats far = g.renderer.texture_streaming_stats();
    REQUIRE(far.textures == 1);
    CHECK(far.residentBytes < (4u << 20));  // the whole picture takes over 20 MB
    w_near(f);
    const Image got = settle(g, f.w, 40);
    CHECK(g.renderer.texture_streaming_stats().residentBytes > far.residentBytes);
    Floor whole(put_picture(g, "unpaged_off", 2048, "off"));
    w_near(whole);
    const Image expected = settle(g, whole.w, 40);
    const Difference d = difference(got, expected);
    MESSAGE("unpaged streamed against whole: mean ", d.mean, ", off ", d.off);
    CHECK(d.mean < 0.01);
}

// The budgets of docs/performance/PERFORMANCE_AREAS.md, "Virtual textures".
TEST_CASE("virtual texture: streaming pages keeps to its time and memory budget") {
    struct Jobs {  // the engine streams on job threads; before the device, so that they outlive it
        Jobs() { REQUIRE(jobs::start(jobs::Settings::threads(2)).ok()); }
        ~Jobs() { jobs::stop(); }
    } workers;
    Gfx g(320, 180);
    if (!ready(g)) return;
    render::TextureStreamingSettings settings;
    settings.budgetMB = settings.mobileBudgetMB = settings.webBudgetMB = 64;
    g.renderer.set_texture_streaming(settings, 16.0);
    World w;
    const Entity cam = make(w, "cam", {-24, 0.3f, 2});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    w.get<Transform>(cam)->rotation = {-50, 0, 0};  // close over the ground: the finest pages
    w.settings().ambientLight = Color{1, 1, 1, 1};
    for (int i = 0; i < 4; ++i) {
        const Entity e = make(w, ("floor" + std::to_string(i)).c_str(), {float(i * 16 - 24), 0, 0});
        w.get<Transform>(e)->scale = {16, 1, 16};
        auto& m = w.add<MeshRenderer>(e);
        m.mesh = "plane";
        m.texture = put_picture(g, "budget" + std::to_string(i), 2048, "on");
    }
    render::AssetVirtual* vt = RendererTestAccess::virtual_textures(g.renderer);
    const auto frame = [&] {
        g.renderer.begin_frame();
        g.renderer.render_world(w, 1.0f / 60.0f);
        g.renderer.end_frame();
        g.gpu.end_frame();
        std::this_thread::sleep_for(std::chrono::milliseconds(2));  // a frame's worth of time for the reads
    };
    // The pictures are loaded and their page files made on the job threads.
    for (int i = 0; i < 5000 && g.renderer.virtual_texture_stats().textures < 4; ++i) frame();
    REQUIRE(g.renderer.virtual_texture_stats().textures == 4);
    const std::uint64_t first = g.renderer.virtual_texture_stats().uploads;
    std::uint64_t before = first, most = 0;
    double ms = 0.0;
    constexpr int kFrames = 240;
    for (int i = 0; i < kFrames; ++i) {
        w.get<Transform>(cam)->position = {-24.0f + 48.0f * float(i) / kFrames, 0.3f, 2.0f};
        frame();
        const std::uint64_t uploads = g.renderer.virtual_texture_stats().uploads;
        most = std::max(most, uploads - before);
        before = uploads;
        ms += vt->last_update_ms();
    }
    const render::VirtualTextureStats s = g.renderer.virtual_texture_stats();
    MESSAGE("uploads ", s.uploads - first, ", most in a frame ", most, ", update mean ms ", ms / kFrames, ", atlas ",
            s.atlasBytes, ", coarse ", s.coarseBytes);
    CHECK(s.uploads > first);  // the view moved, so pages came
    CHECK(most <= std::uint64_t(render::kVtUploadsPerFrame));
    CHECK(ms / kFrames < 10.0);  // 2 ms is the budget: a safety net for a loaded machine
    CHECK(s.atlasBytes <= (64u << 20) / 4);
    CHECK(s.coarseBytes <= 4u * 1024 * 1024 * 6);  // four copies of 1024 with their mips
    CHECK(s.residentPages <= s.capacityPages);
}

TEST_CASE("virtual texture: render.gpuDriven draws the mesh that has one on the CPU path, and the rest by the GPU") {
    Gfx g(320, 180);
    if (!ready(g) || !g.renderer.supports("gpuDriven")) return;
    Floor f(put_picture(g, "driven_on", 2048, "on"));
    for (int i = 0; i < 5; ++i) {
        const Entity e = make(f.w, ("box" + std::to_string(i)).c_str(), {float(i) - 2.0f, 0.5f, 0.0f});
        f.w.add<MeshRenderer>(e).mesh = "cube";
    }
    const Image cpu = settle(g, f.w, 40);
    g.renderer.set_gpu_driven(true);
    const Image driven = settle(g, f.w, 40);
    const RenderStats s = g.renderer.stats();
    g.renderer.set_gpu_driven(false);
    CHECK(s.gpuInstances == 5);
    REQUIRE(s.gpuStayed.size() == 1);
    CHECK(s.gpuStayed[0].first == "virtualTexture");
    CHECK(s.gpuStayed[0].second == 1);
    CHECK(driven.rgba == cpu.rgba);
}
