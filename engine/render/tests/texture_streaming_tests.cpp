// M128.1: texture streaming. The choice of levels alone (budget, order, the wait before a drop, images still in
// flight), and Assets on the recording device with real files (loading the tail, swapping, lost and damaged files).
#include "test_util.h"

#include <chrono>
#include <cmath>
#include <thread>

#include "../../audio/tests/alloc_counter.h"

#include "fa/core/jobs.h"
#include "fa/core/ktx2_file.h"
#include "gpu/recording_device.h"
#include "render_internal.h"

#include "assets_streaming.h"
#include "streaming_wants.h"
#include "texture_streaming.h"

using namespace fa;
using namespace fa::test;
using namespace fa::render;

namespace {

StreamEntry entry(const char* key, int side = 1024) {
    StreamEntry e;
    e.key = key;
    e.width = e.height = side;
    e.levels = 11;
    set_level_bytes(e, 0);
    e.resident = e.tail;
    return e;
}

// Makes every change the streamer asks for at once.
int settle(TextureStreamer& s) {
    int made = 0;
    while (StreamEntry* e = s.next(0, ~0ull)) {
        const int level = e->target;
        s.loading(*e, level);
        s.loaded(*e, level);
        ++made;
    }
    return made;
}

void frames(TextureStreamer& s, int n) {
    for (int i = 0; i < n; ++i) s.begin_frame();
}

struct RecordedGpu {
    render::Gpu gpu;
    gpu::RecordingDevice* dev = nullptr;
    bool ok = false;
    std::string error;
    RecordedGpu() {
        auto rec = std::make_unique<gpu::RecordingDevice>();
        dev = rec.get();
        ok = gpu.init(1, &error, std::move(rec));
    }
    ~RecordedGpu() { gpu.shutdown(); }
};

Image checker(int side) {
    Image img;
    img.width = img.height = side;
    img.rgba.resize(std::size_t(side) * std::size_t(side) * 4);
    for (int y = 0; y < side; ++y)
        for (int x = 0; x < side; ++x) {
            std::uint8_t* p = &img.rgba[(std::size_t(y) * std::size_t(side) + std::size_t(x)) * 4];
            p[0] = std::uint8_t(((x / 8) ^ (y / 8)) & 1 ? 230 : 20);
            p[1] = std::uint8_t(x);
            p[2] = std::uint8_t(y);
            p[3] = 255;
        }
    return img;
}

Image solid(int side, std::uint8_t grey) {
    Image img = checker(side);
    for (std::size_t i = 0; i < img.rgba.size(); ++i) img.rgba[i] = i % 4 == 3 ? std::uint8_t{255} : grey;
    return img;
}

// assets/<name>.png and its twin with levels; returns the twin's bytes.
std::vector<std::uint8_t> write_texture(const std::filesystem::path& dir, const std::string& name, int side) {
    const Image img = checker(side);
    const std::string png = fs::path_to_utf8(dir / "assets" / fs::path_from_utf8(name + ".png"));
    REQUIRE(save_png(img, png).ok());
    auto bytes = encode_ktx2_rgba(mip_chain(img));
    REQUIRE(bytes.ok());
    REQUIRE(fs::write_bytes(png + ".ktx2", bytes->data(), bytes->size()).ok());
    return std::move(*bytes);
}

std::uint64_t chain_bytes(int side) {
    std::uint64_t n = 0;
    for (; side > 0; side /= 2) n += std::uint64_t(side) * std::uint64_t(side) * 4;
    return n;
}

TextureStreamingSettings on(int budgetMB = 64) {
    TextureStreamingSettings s;
    s.enabled = true;
    s.budgetMB = s.mobileBudgetMB = s.webBudgetMB = budgetMB;
    return s;
}

// Frames of an application that keeps asking for `level0Texels` of `t` a pixel, until `done` or about 5 s.
template <class Done>
bool run_until(Assets& assets, const TextureAsset* t, float uvPerPixel, Done&& done) {
    for (int i = 0; i < 5000; ++i) {
        if (done()) return true;
        if (t) assets.want_texture(t, uvPerPixel);
        assets.update_streaming();
        std::this_thread::sleep_for(std::chrono::milliseconds(1));
    }
    return done();
}

}  // namespace

TEST_CASE("texture streaming: over the budget the least useful textures lose levels first, and never the tail") {
    StreamEntry a = entry("a"), b = entry("b");
    CHECK(a.tail == 4);  // 64 px
    TextureStreamer s;
    s.set_budget(a.from[0] + a.from[1] + 1000);
    s.add(a);
    s.add(b);
    s.want(a, 0);
    s.want(b, 0);
    s.begin_frame();
    CHECK(a.target == 1);  // equals: the path orders them
    CHECK(b.target == 0);

    s.set_priority(b, -1);
    s.want(a, 0);
    s.want(b, 0);
    s.begin_frame();
    CHECK(a.target == 0);
    CHECK(b.target == 1);
    // The more useful one is loaded first.
    StreamEntry* first = s.next(0, ~0ull);
    REQUIRE(first == &a);
    s.loading(a, 0);
    StreamEntry* second = s.next(0, ~0ull);
    REQUIRE(second == &b);
    s.loading(b, 1);
    CHECK(s.loading_count() == 2);
    s.loaded(a, 0);
    s.loaded(b, 1);
    CHECK(s.stats().residentBytes == a.from[0] + b.from[1]);
    CHECK(s.stats().residentBytes <= s.budget());
    CHECK(s.stats().pending == 0);
    CHECK(s.stats().swaps == 2);

    s.set_budget(0);
    s.want(a, 0);
    s.begin_frame();
    CHECK(a.target == a.tail);
    CHECK(b.target == b.tail);
    settle(s);
    CHECK(s.stats().residentBytes == a.from[4] + b.from[4]);
    s.remove(a);
    s.remove(b);
    CHECK(s.stats().textures == 0);
    CHECK(s.stats().residentBytes == 0);
}

TEST_CASE("texture streaming: a level is dropped only after it has not been asked for in a while") {
    StreamEntry a = entry("a");
    TextureStreamer s;
    s.set_budget(1ull << 30);
    s.add(a);
    s.want(a, 0);
    s.begin_frame();
    CHECK(settle(s) == 1);
    CHECK(a.resident == 0);
    for (std::uint32_t i = 0; i + 2 < kStreamDropFrames; ++i) {
        s.want(a, 2);
        s.begin_frame();
        REQUIRE(a.wanted == 0);
    }
    s.want(a, 2);
    s.begin_frame();
    CHECK(a.wanted == 2);
    CHECK(settle(s) == 1);
    CHECK(a.resident == 2);
    // Finer again is taken at once.
    s.want(a, 1);
    s.begin_frame();
    CHECK(a.target == 1);
    settle(s);
    // Not asked for at all: down to the tail, in one change.
    frames(s, int(kStreamDropFrames) * 2);
    CHECK(a.wanted == a.tail);
    CHECK(settle(s) == 1);
    CHECK(a.resident == a.tail);
    CHECK(s.stats().wantedBytes == a.from[4]);
}

TEST_CASE("texture streaming: images still in flight count in the budget") {
    StreamEntry a = entry("a"), b = entry("b");
    a.resident = 0;
    TextureStreamer s;
    s.set_budget(a.from[0] + a.from[4] + 100);
    s.add(a);
    s.add(b);
    frames(s, int(kStreamDropFrames) + 1);
    CHECK(settle(s) == 1);  // a is not asked for: it drops, and its whole image lives a few frames more
    CHECK(a.resident == a.tail);
    for (int i = 0; i + 1 < kStreamRetireFrames; ++i) {
        s.want(b, 0);
        s.begin_frame();
        CHECK(b.target == 0);
        CHECK(s.next(0, ~0ull) == nullptr);
    }
    s.want(b, 0);
    s.begin_frame();
    CHECK(s.next(0, ~0ull) == &b);
}

TEST_CASE("texture streaming: the uploads of a frame are bounded") {
    StreamEntry a = entry("a"), b = entry("b");
    TextureStreamer s;
    s.set_budget(1ull << 30);
    s.add(a);
    s.add(b);
    s.want(a, 0);
    s.want(b, 0);
    s.begin_frame();
    StreamEntry* first = s.next(0, 1000);  // the first change always starts, whatever it weighs
    REQUIRE(first != nullptr);
    s.loading(*first, first->target);
    CHECK(s.next(first->from[0], 1000) == nullptr);
}

TEST_CASE("texture streaming: uv density of a mesh") {
    const auto quad = [](float size, float uv) {
        std::vector<MeshVertex> v(4);
        const float xy[4][2] = {{0, 0}, {1, 0}, {1, 1}, {0, 1}};
        for (int i = 0; i < 4; ++i) {
            v[std::size_t(i)] = MeshVertex{};
            v[std::size_t(i)].px = xy[i][0] * size;
            v[std::size_t(i)].py = xy[i][1] * size;
            v[std::size_t(i)].u = xy[i][0] * uv;
            v[std::size_t(i)].v = xy[i][1] * uv;
        }
        return v;
    };
    const std::vector<std::uint32_t> idx = {0, 1, 2, 0, 2, 3};
    CHECK(mesh_uv_density(quad(1, 1), idx) == doctest::Approx(1.0f).epsilon(0.2));
    CHECK(mesh_uv_density(quad(4, 1), idx) == doctest::Approx(0.25f).epsilon(0.2));
    CHECK(mesh_uv_density(quad(1, 8), idx) == doctest::Approx(8.0f).epsilon(0.2));
    CHECK(mesh_uv_density(quad(1, 0), idx) == 0.0f);  // no uv: every level
    CHECK(mesh_uv_density({}, idx) == 0.0f);          // indices past the vertices
}

TEST_CASE("texture streaming: the tail is loaded first, the rest when it is seen") {
    Gfx& g = gfx();
    if (!g.ok) return;
    RecordedGpu rec;
    REQUIRE_MESSAGE(rec.ok, rec.error);
    write_texture(g.projectDir, "stream_a", 256);
    {
        Assets assets(rec.gpu);
        // Off: a streamed texture is an ordinary one.
        TextureAsset* plain = assets.streamed_texture("assets/stream_a.png");
        REQUIRE(plain);
        CHECK(plain->stream == nullptr);
        CHECK(plain->bytes == chain_bytes(256));
    }
    Assets assets(rec.gpu);
    assets.set_texture_streaming(on(), 8 << 20);
    TextureAsset* t = assets.streamed_texture("assets/stream_a.png");
    REQUIRE(t);
    REQUIRE(t->stream != nullptr);
    CHECK(t->width == 256);
    CHECK(t->height == 256);
    CHECK(t->bytes == chain_bytes(64));
    CHECK(assets.streaming_stats().textures == 1);
    const std::uint32_t tailView = t->gpu_view().id;
    const std::uint64_t tailSerial = t->streamSerial;
    CHECK(tailSerial != 0);

    // Half a texel a pixel more than level 0 has: every level.
    REQUIRE(run_until(assets, t, 1.0f / 256.0f, [&] { return t->stream->resident == 0; }));
    CHECK(t->bytes == chain_bytes(256));
    CHECK(t->gpu_view().id != tailView);
    CHECK(t->streamSerial == tailSerial);  // the picture is the same: what is made from the file (2D shadows) stays
    CHECK(assets.streaming_stats().swaps == 1);
    CHECK(assets.streaming_stats().residentBytes == chain_bytes(256));
    CHECK(assets.streamed_texture("assets/stream_a.png") == t);

    // Something that is not measured takes it: whole, and it stays whole.
    assets.set_texture_streaming(on(16), 8 << 20);
    CHECK(assets.texture("assets/stream_a.png") == t);
    for (std::uint32_t i = 0; i < kStreamDropFrames + 5; ++i) assets.update_streaming();
    CHECK(t->bytes == chain_bytes(256));

    // Turned off: an ordinary texture again.
    assets.set_texture_streaming(TextureStreamingSettings{}, 0);
    CHECK(t->stream == nullptr);
    CHECK(t->bytes == chain_bytes(256));
    CHECK_FALSE(assets.streaming_stats().enabled);
    CHECK(rec.dev->errors().empty());
}

TEST_CASE("texture streaming: a picture that has to be whole is completed at once") {
    Gfx& g = gfx();
    if (!g.ok) return;
    RecordedGpu rec;
    REQUIRE_MESSAGE(rec.ok, rec.error);
    write_texture(g.projectDir, "stream_c", 256);
    Assets assets(rec.gpu);
    assets.set_texture_streaming(on(), 8 << 20);
    TextureAsset* t = assets.streamed_texture("assets/stream_c.png");
    REQUIRE(t);
    REQUIRE(t->stream != nullptr);
    assets.update_streaming();
    CHECK(assets.complete_streaming() == 0);  // nothing was asked for
    assets.want_texture(t, 1.0f);             // far away: the tail is enough, a picture still takes all of it
    CHECK(assets.complete_streaming() == 1);
    CHECK(t->bytes == chain_bytes(256));
    CHECK(assets.complete_streaming() == 0);
}

TEST_CASE("texture streaming: a file that is lost or damaged leaves the levels the texture has") {
    Gfx& g = gfx();
    if (!g.ok) return;
    RecordedGpu rec;
    REQUIRE_MESSAGE(rec.ok, rec.error);
    Assets assets(rec.gpu);
    assets.set_texture_streaming(on(), 8 << 20);

    SUBCASE("lost") {
        write_texture(g.projectDir, "stream_lost", 256);
        TextureAsset* t = assets.streamed_texture("assets/stream_lost.png");
        REQUIRE(t);
        REQUIRE(t->stream != nullptr);
        std::filesystem::remove(g.projectDir / "assets" / "stream_lost.png.ktx2");
        REQUIRE(run_until(assets, t, 0.0f, [&] { return assets.streaming_stats().failed == 1; }));
        CHECK(t->bytes == chain_bytes(64));
        CHECK(t->gpu_view().id != 0);
        CHECK(assets.failure_logged("texture", "assets/stream_lost.png"));
        for (int i = 0; i < 5; ++i) assets.update_streaming();  // not tried again every frame
        CHECK(assets.streaming_stats().pending == 0);
    }
    SUBCASE("a level index that points outside the file") {
        auto bytes = write_texture(g.projectDir, "stream_index", 256);
        // The level index starts at byte 80: offset, length and unpacked length of each level, 8 bytes each.
        for (std::size_t i = 80; i < 88; ++i) bytes[i] = 0xF0;
        const std::string twin = fs::path_to_utf8(g.projectDir / "assets" / "stream_index.png.ktx2");
        REQUIRE(fs::write_bytes(twin, bytes.data(), bytes.size()).ok());
        TextureAsset* t = assets.streamed_texture("assets/stream_index.png");
        REQUIRE(t);
        CHECK(t->stream == nullptr);  // not streamed, and the whole load refuses it as it does without streaming
        CHECK(t->placeholder);
    }
    SUBCASE("a level length that is huge") {
        auto bytes = write_texture(g.projectDir, "stream_length", 256);
        for (std::size_t i = 96; i < 103; ++i) bytes[i] = 0xFF;  // level 0, unpacked length
        const std::string twin = fs::path_to_utf8(g.projectDir / "assets" / "stream_length.png.ktx2");
        REQUIRE(fs::write_bytes(twin, bytes.data(), bytes.size()).ok());
        TextureAsset* t = assets.streamed_texture("assets/stream_length.png");
        REQUIRE(t);
        CHECK(t->stream == nullptr);
        CHECK(t->placeholder);
    }
}

TEST_CASE("texture streaming: a development run makes the levels of a picture in the background") {
    Gfx& g = gfx();
    if (!g.ok || !jobs::threads_supported()) return;
    struct Pool {
        bool started = jobs::start(jobs::Settings::threads(2)).ok();
        ~Pool() {
            if (started) jobs::stop();
        }
    } pool;
    REQUIRE(pool.started);
    RecordedGpu rec;
    REQUIRE_MESSAGE(rec.ok, rec.error);
    const std::string png = fs::path_to_utf8(g.projectDir / "assets" / "stream_made.png");
    REQUIRE(save_png(checker(256), png).ok());
    const auto compiler = [](const std::string&, const std::string&) -> Result<Json> { return make_error("no"); };
    const auto open = [&](Assets& assets) {
        assets.set_shader_compiler(compiler);
        assets.set_texture_streaming(on(), 8 << 20);
        return assets.streamed_texture("assets/stream_made.png");
    };
    {
        Assets assets(rec.gpu);
        TextureAsset* t = open(assets);
        REQUIRE(t);
        CHECK(t->stream == nullptr);  // whole, as without streaming, until the file is there
        CHECK(t->bytes == chain_bytes(256));
        REQUIRE(run_until(assets, nullptr, 0, [&] { return t->stream != nullptr; }));
        CHECK(t->stream->resident == 0);
        CHECK(t->bytes == chain_bytes(256));
        for (std::uint32_t i = 0; i < kStreamDropFrames + 5; ++i) assets.update_streaming();
        CHECK(run_until(assets, nullptr, 0, [&] { return t->bytes == chain_bytes(64); }));
    }
    {
        Assets assets(rec.gpu);
        TextureAsset* t = open(assets);
        REQUIRE(t);
        REQUIRE(t->stream != nullptr);  // the file made last time
        CHECK(t->bytes == chain_bytes(64));
    }
    // Another picture under the same name: the file is made again.
    REQUIRE(save_png(checker(512), png).ok());
    Assets assets(rec.gpu);
    TextureAsset* t = open(assets);
    REQUIRE(t);
    CHECK(t->stream == nullptr);
    CHECK(t->bytes == chain_bytes(512));
    REQUIRE(run_until(assets, nullptr, 0, [&] { return t->stream != nullptr; }));
    CHECK(t->stream->info.width == 512);
    CHECK(rec.dev->errors().empty());
}

TEST_CASE("texture streaming: a picture that changes or goes while its levels are being made") {
    Gfx& g = gfx();
    if (!g.ok || !jobs::threads_supported()) return;
    struct Pool {
        bool started = jobs::start(jobs::Settings::threads(2)).ok();
        ~Pool() {
            if (started) jobs::stop();
        }
    } pool;
    REQUIRE(pool.started);
    RecordedGpu rec;
    REQUIRE_MESSAGE(rec.ok, rec.error);
    const std::string png = fs::path_to_utf8(g.projectDir / "assets" / "stream_changed.png");
    REQUIRE(save_png(checker(256), png).ok());
    Assets assets(rec.gpu);
    assets.set_shader_compiler([](const std::string&, const std::string&) -> Result<Json> { return make_error("no"); });
    assets.set_texture_streaming(on(), 8 << 20);
    TextureAsset* t = assets.streamed_texture("assets/stream_changed.png");
    REQUIRE(t);
    REQUIRE(t->stream == nullptr);
    assets.update_streaming();  // the file of the first picture is under way
    REQUIRE(save_png(solid(256, 200), png).ok());
    assets.reload("assets/stream_changed.png");
    CHECK(t->stream == nullptr);
    REQUIRE(run_until(assets, nullptr, 0, [&] { return t->stream != nullptr; }));  // made again, of the new one
    CHECK_FALSE(t->stream->info.source.empty());
    // Down to the tail and up again: the levels in the file are the new picture's.
    for (std::uint32_t i = 0; i < kStreamDropFrames + 5; ++i) assets.update_streaming();
    REQUIRE(run_until(assets, nullptr, 0, [&] { return t->bytes == chain_bytes(64); }));
    CHECK(std::fabs(t->average[0] - t->average[1]) < 0.01f);  // grey; the checker is not
    // A streamed picture that changes streams again too.
    REQUIRE(save_png(checker(512), png).ok());
    assets.reload("assets/stream_changed.png");
    REQUIRE(run_until(assets, nullptr, 0, [&] { return t->stream != nullptr; }));
    CHECK(t->stream->info.width == 512);
    // Gone with its levels still on the way: nothing is left that points at it.
    REQUIRE(save_png(solid(256, 90), png).ok());
    assets.reload("assets/stream_changed.png");
    assets.update_streaming();
    assets.clear();
    for (int i = 0; i < 200; ++i) {
        assets.update_streaming();
        std::this_thread::sleep_for(std::chrono::milliseconds(1));
    }
    CHECK(assets.streaming_stats().textures == 0);
}

TEST_CASE("texture streaming: a preload of full textures brings every level, and the budget still holds them") {
    Gfx& g = gfx();
    if (!g.ok) return;
    RecordedGpu rec;
    REQUIRE_MESSAGE(rec.ok, rec.error);
    const std::vector<std::uint8_t> bytes = write_texture(g.projectDir, "stream_full", 256);
    const auto prepared = [&] {
        auto p = decode_texture_file("assets/stream_full.png", "assets/stream_full.png.ktx2", bytes.data(),
                                     bytes.size(), gpu::PixelFormat::Rgba8);
        REQUIRE(p.ok());
        return std::move(*p);
    };
    Assets assets(rec.gpu);
    assets.set_texture_streaming(on(), 8 << 20);
    {
        PreparedTexture p = prepared();
        assets.adopt_texture(p, {}, true);
    }
    TextureAsset* t = assets.streamed_texture("assets/stream_full.png");
    REQUIRE(t);
    REQUIRE(t->stream != nullptr);
    CHECK(t->bytes == chain_bytes(256));
    CHECK(assets.streaming_stats().residentBytes == chain_bytes(256));
    // Not drawn: it loses levels like any other, and a later request brings them back.
    REQUIRE(run_until(assets, nullptr, 0, [&] { return t->bytes == chain_bytes(64); }));
    assets.want_loaded_texture("assets/stream_full.png");
    CHECK(run_until(assets, nullptr, 0, [&] { return t->bytes == chain_bytes(256); }));
    CHECK(rec.dev->errors().empty());
}

TEST_CASE("texture streaming: 5000 textures that do not change allocate nothing and cost little") {
    std::vector<StreamEntry> entries(5000);
    TextureStreamer s;
    s.set_budget(1ull << 40);
    for (std::size_t i = 0; i < entries.size(); ++i) {
        entries[i] = entry("", 256);
        entries[i].key = "assets/t" + std::to_string(i) + ".png";
        s.add(entries[i]);
    }
    const auto frame = [&] {
        for (StreamEntry& e : entries) s.want(e, 0);
        s.begin_frame();
        return s.next(0, ~0ull);
    };
    frame();
    settle(s);
    for (int i = 0; i < kStreamRetireFrames + 2; ++i) frame();
    REQUIRE(s.stats().pending == 0);

    using Clock = std::chrono::steady_clock;
    const int rounds = 200;
    const auto average = [&](auto&& body) {
        const auto from = Clock::now();
        for (int i = 0; i < rounds; ++i) body();
        return std::chrono::duration<double, std::milli>(Clock::now() - from).count() / rounds;
    };
    bool changed = false;
    std::size_t allocations = 0;
    double seen = 0.0, unseen = 0.0;
    {
        audio_test::AllocCounter::Scope scope;
        seen = average([&] { changed = frame() != nullptr || changed; });
        allocations = scope.count();
    }
    {
        // Nothing drawn: after the wait they are all at the tail, and a frame looks at none of them.
        for (std::uint32_t i = 0; i < kStreamDropFrames * 2; ++i) {
            s.begin_frame();
            settle(s);
        }
        audio_test::AllocCounter::Scope scope;
        unseen = average([&] {
            s.begin_frame();
            changed = s.next(0, ~0ull) != nullptr || changed;
        });
        allocations += scope.count();
    }
    MESSAGE("5000 textures, ms a frame: all seen " << seen << ", none seen " << unseen);
    CHECK_FALSE(changed);
    if (audio_test::AllocCounter::available) CHECK(allocations == 0);
    CHECK(seen < 5.0);  // about 0.1 ms in an optimized build: far from it, so that a loaded machine passes
    CHECK(unseen < 0.5);
}

TEST_CASE("texture streaming: with what is seen resident, the picture is the whole texture's") {
    Gfx& g = gfx();
    if (!g.ok) return;
    write_texture(g.projectDir, "stream_picture", 256);
    g.renderer.set_texture_streaming(TextureStreamingSettings{}, 0.0);
    g.renderer.clear_asset_cache();
    World w;
    make(w, "cam");
    w.add<Camera>(w.find("cam"));
    const Entity e = make(w, "sprite");
    Sprite& sprite = w.add<Sprite>(e);
    sprite.texture = "assets/stream_picture.png";
    sprite.pixelArt = false;
    sprite.size = {160, 160};
    const Image whole = g.render(w);

    g.renderer.set_texture_streaming(on(), 64.0);
    g.renderer.clear_asset_cache();
    g.render(w);  // the tail, and the want of this frame
    CHECK(g.renderer.texture_streaming_stats().textures == 1);
    Image streamed;
    for (int i = 0; i < 20; ++i) streamed = g.render(w);
    CHECK(g.renderer.texture_streaming_stats().pending == 0);
    // 160 of 256 pixels: level 0 is what a pixel can show.
    CHECK(g.renderer.texture_streaming_stats().residentBytes == chain_bytes(256));
    const ImageDiff same = diff_images(whole, streamed, 1.0f / 255.0f);
    CHECK(same.meanError < 0.0005);

    // Seen small: only the levels it can show, and nearly the same picture as with all of them.
    sprite.size = {48, 48};
    g.renderer.set_texture_streaming(TextureStreamingSettings{}, 0.0);
    g.renderer.clear_asset_cache();
    const Image wholeSmall = g.render(w);
    g.renderer.set_texture_streaming(on(), 64.0);
    g.renderer.clear_asset_cache();
    for (int i = 0; i < 20; ++i) streamed = g.render(w);
    CHECK(g.renderer.texture_streaming_stats().residentBytes < chain_bytes(256));
    const ImageDiff close = diff_images(wholeSmall, streamed, 4.0f / 255.0f);
    CHECK(close.meanError < 0.01);

    g.renderer.set_texture_streaming(TextureStreamingSettings{}, 0.0);
    g.renderer.clear_asset_cache();
}

TEST_CASE("texture streaming: the emissive map of a sprite is asked for like its picture") {
    Gfx& g = gfx();
    if (!g.ok) return;
    write_texture(g.projectDir, "stream_glow", 256);
    World w;
    make(w, "cam");
    w.add<Camera>(w.find("cam"));
    const Entity e = make(w, "sprite");
    Sprite& sprite = w.add<Sprite>(e);
    sprite.size = {160, 160};
    sprite.emissive = Color{1, 1, 1, 1};
    sprite.emissiveIntensity = 1.0f;
    sprite.emissiveMap = "assets/stream_glow.png";
    g.renderer.set_texture_streaming(on(), 64.0);
    g.renderer.clear_asset_cache();
    for (int i = 0; i < 20; ++i) g.render(w);
    CHECK(g.renderer.texture_streaming_stats().textures == 1);
    CHECK(g.renderer.texture_streaming_stats().residentBytes == chain_bytes(256));
    g.renderer.set_texture_streaming(TextureStreamingSettings{}, 0.0);
    g.renderer.clear_asset_cache();
}

TEST_CASE("texture streaming: a probe is baked from every level of what it sees") {
    Gfx& g = gfx();
    if (!g.ok) return;
    write_texture(g.projectDir, "stream_wall", 256);
    World w;
    const Entity wall = make(w, "wall");
    w.get<Transform>(wall)->position = {0, 0, -40};
    MeshRenderer& r = w.add<MeshRenderer>(wall);
    r.mesh = "cube";
    r.texture = "assets/stream_wall.png";
    const Entity probe = make(w, "probe");
    ReflectionProbe& p = w.add<ReflectionProbe>(probe);
    p.mode = ProbeMode::Baked;
    g.renderer.set_texture_streaming(on(), 64.0);
    g.renderer.clear_asset_cache();
    Renderer::ProbePage page;
    std::string error;
    const bool ok = g.renderer.probe_capture(w, probe, page, &error);
    INFO("error: " << error);
    CHECK(ok);
    CHECK(g.renderer.texture_streaming_stats().textures == 1);
    CHECK(g.renderer.texture_streaming_stats().residentBytes == chain_bytes(256));
    g.renderer.set_texture_streaming(TextureStreamingSettings{}, 0.0);
    g.renderer.clear_asset_cache();
}
