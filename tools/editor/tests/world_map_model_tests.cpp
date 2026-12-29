// The model and the regeneration of the World Map section (world_map_model.h, world_map_job.h): brush strokes on the painted maps and
// the sculpt layer, undo, files, and the tile-by-tile rebuild of a TerrainHeights off the main thread. No window and no Engine: a
// TerrainHeights alone is enough.
#include <algorithm>
#include <atomic>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <future>
#include <mutex>
#include <vector>

#include "doctest.h"
#include "fa/core/fs.h"
#include "fa/core/jobs.h"
#include "fa/core/world_map.h"
#include "fa/scene/terrain.h"
#include "world_map_job.h"
#include "world_map_model.h"

using namespace fa;
using namespace fa::editor;

namespace {

constexpr int kSamples = 385;  // 3 x 3 tiles of 128 cells: a tile has neighbours on every side
constexpr float kSize = 512.0f;

WorldGrid hill(int n) {
    WorldGrid g = make_world_grid(n, n, kSize / float(n - 1));
    for (int y = 0; y < n; ++y)
        for (int x = 0; x < n; ++x) {
            const float dx = float(x) / float(n - 1) - 0.5f, dy = float(y) / float(n - 1) - 0.5f;
            g.v[std::size_t(y * n + x)] = std::max(0.0f, 0.6f * (1.0f - 4.0f * (dx * dx + dy * dy)));
        }
    return g;
}

WorldMapDoc test_doc() {
    WorldMapDoc d;
    d.elevation = "assets/maps/test.png";
    d.size = kSize;
    d.heightScale = 120.0f;
    d.seed = 3;
    return d;
}

WorldMapModel make_model(int terrainSamples = kSamples, int n = 17) {
    auto m = WorldMapModel::from_data(test_doc(), hill(n), {}, {}, default_biomes(), terrainSamples);
    REQUIRE(m.ok());
    return std::move(*m);
}

MapBrush brush(MapLayer layer, MapTool tool, float radius, float amount = 0.3f) {
    MapBrush b;
    b.layer = layer;
    b.tool = tool;
    b.brush.radius = radius;
    b.brush.strength = 1.0f;
    b.brush.falloff = 0.5f;
    b.amount = amount;
    return b;
}

WorldRect stroke(WorldMapModel& m, const MapBrush& b, std::vector<Vec2> points) {
    m.begin_stroke(b.layer);
    const WorldRect r = m.stamp(b, points);
    m.end_stroke();
    return r;
}

// What a full refine_detail of the model's painting, plus its sculpt layer, gives as samples of the terrain.
std::vector<std::uint16_t> reference(const WorldMapModel& m, int samples, const HeightMapping& mapping) {
    auto g = refine_detail(m.elevation(), m.params(), samples);
    REQUIRE(g.ok());
    std::vector<std::uint16_t> out(g->v.size());
    for (int y = 0; y < samples; ++y)
        for (int x = 0; x < samples; ++x)
            out[std::size_t(y) * std::size_t(samples) + std::size_t(x)] = quantize_height(
                g->v[std::size_t(y) * std::size_t(samples) + std::size_t(x)] + m.sculpt_metres(x, y, samples), mapping);
    return out;
}

struct Fixture {
    WorldMapModel model = make_model();
    WorldMapJob job;
    std::shared_ptr<TerrainHeights> heights = TerrainHeights::flat(kSamples, 0);
    HeightMapping mapping = default_height_mapping(model.params());

    Fixture() {
        REQUIRE(job.configure(model.params(), kSamples, mapping).ok());
        REQUIRE(job.rebuild_all(model.elevation()).ok());
        settle();
    }
    // Waits for the worker, then applies what it made (what the panel does over some frames).
    WorldMapPoll settle() {
        job.wait_idle();
        return job.poll(*heights, model);
    }
    // One brush stroke on the painted elevation, like the panel: the model edits, the job rebuilds the tiles it names.
    WorldRect paint(Vec2 at, float radius = 48.0f, MapTool tool = MapTool::Raise) {
        job.begin_stroke();
        const WorldRect r = stroke(model, brush(MapLayer::Elevation, tool, radius), {at});
        REQUIRE_FALSE(r.empty());
        REQUIRE(job.rebuild_region(model.elevation(), r).ok());
        return r;
    }
};

bool same(const std::vector<std::uint16_t>& a, const std::vector<std::uint16_t>& b) { return a == b; }

struct PoolScope {
    explicit PoolScope(const jobs::Settings& s) { REQUIRE(jobs::start(s).ok()); }
    ~PoolScope() { jobs::stop(); }
};

}  // namespace

// ------------------------------------------------------------------------------------------------------------------ the model
TEST_CASE("world map model: brush tools change the painted maps and report the rectangle") {
    WorldMapModel m = make_model(129);
    const WorldGrid before = m.elevation();
    // 17 pixels over 512 m: 32 m between pixels. A brush of 40 m at (256, 256) (the middle pixel (8, 8)) reaches 1 pixel around it.
    const WorldRect up = stroke(m, brush(MapLayer::Elevation, MapTool::Raise, 40.0f, 0.1f), {{256, 256}});
    CHECK(up == WorldRect{7, 7, 3, 3});
    CHECK(m.elevation().at(8, 8) == doctest::Approx(before.at(8, 8) + 0.1f));
    CHECK(m.elevation().at(8, 8) > m.elevation().at(7, 8));  // the falloff
    CHECK(m.elevation().at(0, 0) == before.at(0, 0));
    stroke(m, brush(MapLayer::Elevation, MapTool::Lower, 40.0f, 5.0f), {{256, 256}});
    CHECK(m.elevation().at(8, 8) == 0.0f);  // clamped
    stroke(m, brush(MapLayer::Elevation, MapTool::Raise, 40.0f, 5.0f), {{256, 256}});
    CHECK(m.elevation().at(8, 8) == 1.0f);

    MapBrush set = brush(MapLayer::Elevation, MapTool::Set, 40.0f);
    set.value = 0.25f;
    stroke(m, set, {{256, 256}});
    CHECK(m.elevation().at(8, 8) == doctest::Approx(0.25f));

    // Smooth: a spike goes down, its neighbours go up, the total stays about the same.
    WorldMapModel s = make_model(129);
    MapBrush spikeBrush = brush(MapLayer::Elevation, MapTool::Set, 20.0f);
    spikeBrush.value = 1.0f;
    stroke(s, spikeBrush, {{256, 256}});  // only the middle pixel is in 20 m
    const float spike = s.elevation().at(8, 8);
    CHECK(spike == doctest::Approx(1.0f));
    stroke(s, brush(MapLayer::Elevation, MapTool::Smooth, 40.0f), {{256, 256}});
    CHECK(s.elevation().at(8, 8) < spike);

    // A stamp outside the map changes nothing and gives an empty rectangle.
    WorldMapModel o = make_model(129);
    CHECK(stroke(o, brush(MapLayer::Elevation, MapTool::Raise, 10.0f), {{-100, -100}}).empty());
    CHECK(o.undo_depth() == 0);
}

TEST_CASE("world map model: the rainfall is made by the first stroke and the sculpt layer is metres on the terrain") {
    WorldMapModel m = make_model(129);
    CHECK(m.rainfall().empty());
    const WorldRect r = stroke(m, brush(MapLayer::Rainfall, MapTool::Raise, 40.0f, 0.2f), {{256, 256}});
    REQUIRE_FALSE(m.rainfall().empty());
    CHECK(m.rainfall().w == m.elevation().w);
    CHECK(m.rainfall().at(8, 8) == doctest::Approx(kDefaultRainfall + 0.2f));
    CHECK(m.rainfall().at(0, 0) == kDefaultRainfall);
    CHECK(r.w >= 1);
    CHECK(m.doc().rainfall == "assets/maps/test.rain.png");

    CHECK(m.sculpt().empty());
    CHECK(m.sculpt_metres(64, 64, 129) == 0.0f);
    const WorldRect s = stroke(m, brush(MapLayer::Sculpt, MapTool::Raise, 40.0f, 6.0f), {{256, 256}});
    REQUIRE_FALSE(m.sculpt().empty());
    CHECK(m.sculpt().w == 129);  // the terrain's resolution
    CHECK_FALSE(s.empty());
    CHECK(m.doc().sculpt == "assets/maps/test.sculpt.png");
    // 6 metres in 16-bit units of heightScale / 65535 metres, within one unit.
    CHECK(m.sculpt_metres(64, 64, 129) == doctest::Approx(6.0f).epsilon(0.001));
    CHECK(m.sculpt_metres(0, 0, 129) == 0.0f);
    // A lower resolution reads the same layer bilinearly.
    CHECK(m.sculpt_metres(32, 32, 65) == doctest::Approx(6.0f).epsilon(0.001));
    CHECK(m.sculpt_metres_grid(33).w == 33);
    // A stroke on another layer than the open one does nothing.
    m.begin_stroke(MapLayer::Elevation);
    CHECK(m.stamp(brush(MapLayer::Sculpt, MapTool::Raise, 40.0f), std::vector<Vec2>{{256, 256}}).empty());
    m.end_stroke();
}

TEST_CASE("world map model: one stroke is one undo step, and undo and cancel put the pixels back") {
    WorldMapModel m = make_model(129);
    const WorldGrid original = m.elevation();
    m.begin_stroke(MapLayer::Elevation);
    // A long stroke over several chunks of the map, in several stamp calls.
    for (int i = 0; i < 8; ++i)
        m.stamp(brush(MapLayer::Elevation, MapTool::Raise, 60.0f, 0.2f),
                std::vector<Vec2>{{40.0f + 60.0f * float(i), 100.0f + 40.0f * float(i)}});
    const WorldRect r = m.end_stroke();
    CHECK_FALSE(r.empty());
    CHECK(m.undo_depth() == 1);
    CHECK(m.elevation().v != original.v);
    const WorldGrid painted = m.elevation();

    auto undone = m.undo();
    REQUIRE(undone.has_value());
    CHECK(undone->layer == MapLayer::Elevation);
    CHECK(undone->rect == r);
    CHECK(m.elevation().v == original.v);
    auto redone = m.redo();
    REQUIRE(redone.has_value());
    CHECK(m.elevation().v == painted.v);
    CHECK_FALSE(m.redo().has_value());

    // A snapshot of the rectangle can be written back by a panel's own undo.
    const MapSnapshot snap = m.snapshot(MapLayer::Elevation, r);
    stroke(m, brush(MapLayer::Elevation, MapTool::Lower, 60.0f, 0.2f), {{100, 100}});
    CHECK(m.restore(snap));
    CHECK(m.elevation().v == painted.v);
    MapSnapshot bad = snap;
    bad.rect.x = 1000;
    CHECK_FALSE(m.restore(bad));

    // Esc: the stroke goes back and leaves no history.
    const std::size_t depth = m.undo_depth();
    m.begin_stroke(MapLayer::Elevation);
    m.stamp(brush(MapLayer::Elevation, MapTool::Raise, 80.0f, 0.3f), std::vector<Vec2>{{256, 256}});
    CHECK(m.elevation().v != painted.v);
    CHECK_FALSE(m.cancel_stroke().empty());
    CHECK(m.elevation().v == painted.v);
    CHECK(m.undo_depth() == depth);

    // A new stroke after an undo drops the redo list.
    m.undo();
    CHECK(m.redo_depth() == 1);
    stroke(m, brush(MapLayer::Elevation, MapTool::Raise, 30.0f), {{10, 10}});
    CHECK(m.redo_depth() == 0);
}

TEST_CASE("world map model: the orientation helpers move between the terrain's centre and the north-west corner") {
    CHECK(terrain_local_to_map({-256, -256}, 512).x == 0.0f);  // row 0 / -Z / north-west
    CHECK(terrain_local_to_map({-256, -256}, 512).y == 0.0f);
    CHECK(terrain_local_to_map({256, 256}, 512).x == 512.0f);
    CHECK(map_to_terrain_local({0, 512}, 512).x == -256.0f);
    CHECK(map_to_terrain_local({0, 512}, 512).y == 256.0f);
}

TEST_CASE("world map model: a document and grids that do not fit are refused with the fix") {
    WorldMapDoc d = test_doc();
    CHECK_FALSE(WorldMapModel::from_data(d, WorldGrid{}, {}, {}, default_biomes(), 129).ok());  // no elevation
    CHECK_FALSE(WorldMapModel::from_data(d, hill(17), {}, {}, default_biomes(), 1).ok());       // no terrain
    SculptGrid bad;
    bad.w = 4;
    bad.h = 4;
    bad.v.assign(3, kSculptNeutral);
    CHECK_FALSE(WorldMapModel::from_data(d, hill(17), {}, bad, default_biomes(), 129).ok());
    d.heightScale = -1;
    CHECK_FALSE(WorldMapModel::from_data(d, hill(17), {}, {}, default_biomes(), 129).ok());
}

TEST_CASE("world map model: save and load give the same maps back") {
    auto dir = fs::make_temp_dir_until_exit("fa_worldmap_model");
    REQUIRE(dir.ok());
    const std::string root = fs::path_to_utf8(*dir);
    WorldMapDoc d = test_doc();
    d.elevation = root + "/island.png";
    auto m = WorldMapModel::from_data(d, hill(17), {}, {}, default_biomes(), 65);
    REQUIRE(m.ok());
    stroke(*m, brush(MapLayer::Elevation, MapTool::Raise, 60.0f, 0.2f), {{100, 100}});
    stroke(*m, brush(MapLayer::Rainfall, MapTool::Lower, 60.0f, 0.3f), {{400, 100}});
    stroke(*m, brush(MapLayer::Sculpt, MapTool::Raise, 60.0f, 3.0f), {{256, 400}});
    CHECK(m->unsaved());
    const std::string docPath = root + "/island.worldmap.json";
    std::vector<std::string> written;
    auto saved = m->save(docPath, &written);
    REQUIRE(saved.ok());
    CHECK(written.size() == 4);  // the three pictures and the document
    CHECK_FALSE(m->unsaved());

    auto loaded = WorldMapModel::load(docPath, 65);
    REQUIRE(loaded.ok());
    CHECK(loaded->doc() == m->doc());
    CHECK(loaded->doc().rainfall == root + "/island.rain.png");
    REQUIRE(loaded->elevation().v.size() == m->elevation().v.size());
    for (std::size_t i = 0; i < m->elevation().v.size(); ++i)
        CHECK(loaded->elevation().v[i] == doctest::Approx(m->elevation().v[i]).epsilon(1.0 / 65535.0));
    for (std::size_t i = 0; i < m->rainfall().v.size(); ++i)
        CHECK(loaded->rainfall().v[i] == doctest::Approx(m->rainfall().v[i]).epsilon(1.0 / 65535.0));
    CHECK(loaded->sculpt().w == 65);
    CHECK(loaded->sculpt().v == m->sculpt().v);  // the sculpt layer is 16-bit as it is stored
    CHECK_FALSE(loaded->unsaved());

    // Saving what was loaded writes the same pictures again.
    auto again = loaded->save(docPath);
    REQUIRE(again.ok());
    auto reloaded = WorldMapModel::load(docPath, 65);
    REQUIRE(reloaded.ok());
    CHECK(reloaded->elevation().v == loaded->elevation().v);

    // A document that names a missing picture says which.
    WorldMapDoc missing = test_doc();
    missing.elevation = root + "/nowhere.png";
    REQUIRE(fs::write_text(root + "/missing.worldmap.json", dump_json(worldmap_to_json(missing))).ok());
    auto err = WorldMapModel::load(root + "/missing.worldmap.json", 65);
    REQUIRE_FALSE(err.ok());
    CHECK(err.error().message.find("nowhere.png") != std::string::npos);
}

TEST_CASE("world map model: a layer made by a cancelled or empty first stroke is still written by save") {
    auto dir = fs::make_temp_dir_until_exit("fa_worldmap_model");
    REQUIRE(dir.ok());
    const std::string root = fs::path_to_utf8(*dir);
    WorldMapDoc d = test_doc();
    d.elevation = root + "/cancel.png";
    auto m = WorldMapModel::from_data(d, hill(17), {}, {}, default_biomes(), 65);
    REQUIRE(m.ok());
    stroke(*m, brush(MapLayer::Elevation, MapTool::Raise, 60.0f, 0.2f),
           {{100, 100}});  // the elevation picture does not exist yet
    // Rainfall: the first stroke is cancelled. Sculpt: the first stroke stamps outside the map.
    m->begin_stroke(MapLayer::Rainfall);
    m->stamp(brush(MapLayer::Rainfall, MapTool::Raise, 60.0f, 0.2f), std::vector<Vec2>{{256, 256}});
    m->cancel_stroke();
    CHECK(stroke(*m, brush(MapLayer::Sculpt, MapTool::Raise, 10.0f, 2.0f), {{-100, -100}}).empty());
    CHECK(m->unsaved(MapLayer::Rainfall));
    CHECK(m->unsaved(MapLayer::Sculpt));
    const std::string docPath = root + "/cancel.worldmap.json";
    std::vector<std::string> written;
    REQUIRE(m->save(docPath, &written).ok());
    CHECK(written.size() == 4);
    auto loaded = WorldMapModel::load(docPath, 65);
    REQUIRE(loaded.ok());  // the document names pictures that exist
    CHECK(loaded->rainfall().at(3, 3) == doctest::Approx(kDefaultRainfall).epsilon(1.0 / 65535.0));
    CHECK(loaded->sculpt().v == m->sculpt().v);
    // Nothing to save: a cancelled stroke leaves it so.
    CHECK_FALSE(loaded->unsaved());
    loaded->begin_stroke(MapLayer::Elevation);
    loaded->stamp(brush(MapLayer::Elevation, MapTool::Raise, 80.0f, 0.3f), std::vector<Vec2>{{256, 256}});
    CHECK(loaded->unsaved(MapLayer::Elevation));
    CHECK_FALSE(loaded->cancel_stroke().empty());
    CHECK_FALSE(loaded->unsaved());
}

// ------------------------------------------------------------------------------------------------------------------- the job
TEST_CASE("world map model: overlapping strokes come back the same, pixel for pixel, undone and redone") {
    WorldMapModel m = make_model(129, 129);
    struct Maps {
        std::vector<float> elevation, rain;
        std::vector<std::uint16_t> sculpt;
        bool operator==(const Maps&) const = default;
    };
    const auto maps = [&m] { return Maps{m.elevation().v, m.rainfall().v, m.sculpt().v}; };
    std::vector<Maps> after;
    // Strokes over one another, two of them across chunk borders, on every layer.
    stroke(m, brush(MapLayer::Elevation, MapTool::Raise, 90.0f, 0.2f), {{120, 120}, {200, 140}});
    after.push_back(maps());
    stroke(m, brush(MapLayer::Elevation, MapTool::Smooth, 70.0f, 0.3f), {{150, 130}});
    after.push_back(maps());
    stroke(m, brush(MapLayer::Rainfall, MapTool::Lower, 80.0f, 0.4f), {{160, 130}});
    after.push_back(maps());
    stroke(m, brush(MapLayer::Sculpt, MapTool::Raise, 80.0f, 6.0f), {{160, 130}});
    after.push_back(maps());
    stroke(m, brush(MapLayer::Elevation, MapTool::Lower, 100.0f, 0.15f), {{140, 140}, {380, 380}});
    after.push_back(maps());
    const Maps first = after.front(), last = after.back();
    REQUIRE(first.elevation != last.elevation);
    REQUIRE(m.undo_depth() == 5);
    for (int round = 0; round < 2; ++round) {
        for (int i = 3; i >= 0; --i) {
            REQUIRE(m.undo().has_value());
            // The rainfall and sculpt layers stay once made: undone, they are all default.
            const Maps got = maps();
            CHECK(got.elevation == after[std::size_t(i)].elevation);
            if (!after[std::size_t(i)].rain.empty()) CHECK(got.rain == after[std::size_t(i)].rain);
            if (!after[std::size_t(i)].sculpt.empty()) CHECK(got.sculpt == after[std::size_t(i)].sculpt);
        }
        for (int i = 1; i < 5; ++i) {
            REQUIRE(m.redo().has_value());
            const Maps got = maps();
            CHECK(got.elevation == after[std::size_t(i)].elevation);
            if (!after[std::size_t(i)].rain.empty()) CHECK(got.rain == after[std::size_t(i)].rain);
            if (!after[std::size_t(i)].sculpt.empty()) CHECK(got.sculpt == after[std::size_t(i)].sculpt);
        }
        CHECK(maps() == last);
    }
}

TEST_CASE("world map job: a stroke rebuilds only the affected tiles and equals a full refine bit for bit") {
    Fixture f;
    CHECK(same(f.heights->data, reference(f.model, kSamples, f.mapping)));
    CHECK(f.job.pending_tiles() == 0);
    const std::vector<std::uint16_t> before = f.heights->data;
    const std::uint64_t version = f.heights->version;
    const std::size_t depth = f.heights->undo_depth();

    // Which tiles the worker computes.
    std::mutex mu;
    std::vector<WorldRect> computed;
    WorldMapJob::Hooks hooks;
    hooks.beforeTile = [&](std::uint64_t, WorldRect r) {
        std::lock_guard lock(mu);
        computed.push_back(r);
    };
    f.job.set_hooks(hooks);
    const WorldRect pixels = f.paint({40, 40});
    auto expected =
        refine_detail_affected_tiles(f.model.params(), kSamples, f.model.elevation().w, f.model.elevation().h, pixels);
    REQUIRE(expected.ok());
    REQUIRE_FALSE(expected->empty());
    CHECK(expected->size() < 9);
    CHECK(f.job.pending_tiles() == int(expected->size()));
    const WorldMapPoll poll = f.settle();
    CHECK(poll.error.empty());
    CHECK(poll.tilesApplied == int(expected->size()));
    CHECK(poll.stepStarted);
    CHECK(f.job.pending_tiles() == 0);
    {
        std::lock_guard lock(mu);
        std::vector<WorldRect> a = computed, b = *expected;
        const auto order = [](const WorldRect& l, const WorldRect& r) { return l.y != r.y ? l.y < r.y : l.x < r.x; };
        std::sort(a.begin(), a.end(), order);
        std::sort(b.begin(), b.end(), order);
        CHECK(a == b);  // nothing else was computed
    }
    CHECK(same(f.heights->data, reference(f.model, kSamples, f.mapping)));

    // Samples outside those tiles were not written, and the renderer is told about the tiles only.
    TerrainRect bounds;
    for (const WorldRect& t : *expected) bounds.join({t.x, t.y, t.x + t.w - 1, t.y + t.h - 1});
    int differing = 0;
    for (int y = 0; y < kSamples; ++y)
        for (int x = 0; x < kSamples; ++x)
            if (before[std::size_t(y * kSamples + x)] != f.heights->data[std::size_t(y * kSamples + x)]) {
                ++differing;
                CHECK(x >= bounds.c0);
                CHECK(x <= bounds.c1);
                CHECK(y >= bounds.r0);
                CHECK(y <= bounds.r1);
            }
    CHECK(differing > 0);
    CHECK(f.heights->version > version);
    TerrainRect dirty;
    REQUIRE(f.heights->dirty_since(version, dirty));
    CHECK(dirty.c0 >= bounds.c0);
    CHECK(dirty.c1 <= bounds.c1);
    CHECK(dirty.r0 >= bounds.r0);
    CHECK(dirty.r1 <= bounds.r1);
    // One undo step for the stroke, however many tiles it had.
    CHECK(f.heights->undo_depth() == depth + 1);

    // A second piece of the same stroke joins the step; the next stroke makes a new one.
    f.job.set_hooks({});
    f.model.begin_stroke(MapLayer::Elevation);
    const WorldRect r2 = f.model.stamp(brush(MapLayer::Elevation, MapTool::Raise, 48.0f), std::vector<Vec2>{{60, 60}});
    f.model.end_stroke();
    REQUIRE(f.job.rebuild_region(f.model.elevation(), r2).ok());
    f.settle();
    CHECK(f.heights->undo_depth() == depth + 1);
    f.paint({450, 450});
    f.settle();
    CHECK(f.heights->undo_depth() == depth + 2);
    CHECK(same(f.heights->data, reference(f.model, kSamples, f.mapping)));
}

TEST_CASE("world map job: a change handed over in slices builds the same terrain, with another change in between") {
    Fixture f;
    f.job.set_copy_pixels(40);  // of 17 x 17: two rows of the whole map a call
    f.job.begin_stroke();
    const WorldRect a = stroke(f.model, brush(MapLayer::Elevation, MapTool::Raise, 200.0f), {{256, 256}});
    REQUIRE(f.job.rebuild_region(f.model.elevation(), a).ok());
    REQUIRE(f.job.feeding());
    CHECK(f.job.busy());
    const std::vector<std::uint16_t> initial = f.heights->data;
    f.job.feed(f.model.elevation());
    f.job.feed(f.model.elevation());
    REQUIRE(f.job.feeding());
    // A second change over rows that were already handed over.
    const WorldRect b = stroke(f.model, brush(MapLayer::Elevation, MapTool::Lower, 120.0f), {{256, 200}});
    REQUIRE(f.job.rebuild_region(f.model.elevation(), b).ok());
    CHECK(f.job.poll(*f.heights, f.model).tilesApplied == 0);  // nothing is built from half a change
    CHECK(f.heights->data == initial);
    for (int i = 0; i < 100 && f.job.feeding(); ++i) f.job.feed(f.model.elevation());
    REQUIRE_FALSE(f.job.feeding());
    CHECK(f.settle().error.empty());
    CHECK(f.job.pending_tiles() == 0);
    CHECK(same(f.heights->data, reference(f.model, kSamples, f.mapping)));
}

TEST_CASE("world map job: a newer stroke obsoletes the job in flight and the stale tile is never applied") {
    Fixture f;
    const std::vector<std::uint16_t> initial = f.heights->data;
    std::promise<void> reached, release;
    std::shared_future<void> releaseFuture = release.get_future().share();
    std::atomic<bool> first{true};
    std::uint64_t firstGen = 0;
    WorldMapJob::Hooks hooks;
    hooks.afterTile = [&](std::uint64_t gen, WorldRect) {
        if (first.exchange(false)) {  // the first tile of the first stroke is computed: hold it here
            firstGen = gen;
            reached.set_value();
            releaseFuture.wait();
        }
    };
    f.job.set_hooks(hooks);
    f.job.begin_stroke();
    const WorldRect a = stroke(f.model, brush(MapLayer::Elevation, MapTool::Raise, 48.0f), {{40, 40}});
    REQUIRE(f.job.rebuild_region(f.model.elevation(), a).ok());
    const int tilesOfA = f.job.pending_tiles();
    reached.get_future().wait();  // the worker holds a finished tile of the first stroke
    CHECK(firstGen == f.job.generation());

    // A second stroke, far from the first, while the first is in flight.
    const WorldRect b = stroke(f.model, brush(MapLayer::Elevation, MapTool::Lower, 48.0f), {{460, 460}});
    REQUIRE(f.job.rebuild_region(f.model.elevation(), b).ok());
    CHECK(f.job.generation() == firstGen + 1);
    CHECK(f.job.pending_tiles() >
          tilesOfA);  // the tiles of the first stroke are still wanted, now from the newest snapshot
    release.set_value();
    f.job.wait_idle();
    CHECK(f.job.stale_dropped() == 1);  // the finished tile of the first stroke was dropped
    // Nothing has been applied yet: the stale tile did not reach the terrain.
    CHECK(same(f.heights->data, initial));
    const WorldMapPoll poll = f.job.poll(*f.heights, f.model);
    CHECK(poll.error.empty());
    CHECK(f.job.pending_tiles() == 0);
    CHECK(same(f.heights->data, reference(f.model, kSamples, f.mapping)));
    CHECK_FALSE(same(f.heights->data, initial));
}

TEST_CASE("world map job: the sculpt layer survives repainting the map") {
    Fixture f;
    // Sculpt a hill at the middle on top of the generated terrain.
    f.job.begin_stroke();
    const WorldRect s = stroke(f.model, brush(MapLayer::Sculpt, MapTool::Raise, 70.0f, 8.0f), {{256, 256}});
    REQUIRE_FALSE(s.empty());
    auto changed = f.job.apply_sculpt(*f.heights, f.model, s);
    REQUIRE(changed.ok());
    CHECK(*changed > 0);
    CHECK(same(f.heights->data, reference(f.model, kSamples, f.mapping)));
    const std::vector<std::uint16_t> sculpted = f.heights->data;
    const SculptGrid sculptBefore = f.model.sculpt();
    // The sculpt is higher than the generated terrain at its centre and equal far away.
    WorldMapModel plain = make_model();
    CHECK(f.heights->data[std::size_t(192 * kSamples + 192)] >
          reference(plain, kSamples, f.mapping)[std::size_t(192 * kSamples + 192)]);
    CHECK(f.heights->data[0] == reference(plain, kSamples, f.mapping)[0]);

    // Repaint the map, in the same place and elsewhere: the sculpt is still added.
    f.paint({256, 256}, 80.0f);
    f.settle();
    f.paint({60, 400}, 50.0f, MapTool::Lower);
    f.settle();
    CHECK(f.model.sculpt().v == sculptBefore.v);  // painting the map does not touch it
    CHECK(same(f.heights->data, reference(f.model, kSamples, f.mapping)));
    CHECK_FALSE(same(f.heights->data, sculpted));

    // A sculpt stroke while a tile is not built yet leaves that tile to the worker, which adds the sculpt it finds.
    f.job.begin_stroke();
    f.job.begin_stroke();
    const WorldRect s2 = stroke(f.model, brush(MapLayer::Sculpt, MapTool::Lower, 70.0f, 4.0f), {{100, 100}});
    REQUIRE(f.job.apply_sculpt(*f.heights, f.model, s2).ok());
    CHECK(same(f.heights->data, reference(f.model, kSamples, f.mapping)));
}

TEST_CASE("world map job: undo of a stroke gives the bytes back") {
    {
        // The terrain's own step: terrain.undo / terrain.redo of the stroke.
        Fixture f;
        const std::vector<std::uint16_t> initial = f.heights->data;
        f.paint({256, 256}, 70.0f);
        f.settle();
        const std::vector<std::uint16_t> painted = f.heights->data;
        REQUIRE_FALSE(same(painted, initial));
        std::string label;
        REQUIRE(f.heights->undo(&label));
        CHECK(label == kWorldMapStepLabel);
        CHECK(same(f.heights->data, initial));
        REQUIRE(f.heights->redo());
        CHECK(same(f.heights->data, painted));
    }
    {
        // The model's undo and a rebuild of the rectangle it names.
        Fixture f;
        const std::vector<std::uint16_t> initial = f.heights->data;
        const WorldGrid original = f.model.elevation();
        f.paint({256, 256}, 70.0f);
        f.settle();
        const std::vector<std::uint16_t> painted = f.heights->data;
        const auto undone = f.model.undo();
        REQUIRE(undone.has_value());
        CHECK(f.model.elevation().v == original.v);
        f.job.begin_stroke();
        REQUIRE(f.job.rebuild_region(f.model.elevation(), undone->rect).ok());
        f.settle();
        CHECK(same(f.heights->data, initial));
        const auto redone = f.model.redo();
        REQUIRE(redone.has_value());
        f.job.begin_stroke();
        REQUIRE(f.job.rebuild_region(f.model.elevation(), redone->rect).ok());
        f.settle();
        CHECK(same(f.heights->data, painted));
    }
}

TEST_CASE("world map job: the thread count does not change the terrain or the overlays") {
    std::vector<std::uint16_t> first;
    std::vector<std::uint8_t> firstBiomes;
    const jobs::Settings settings[] = {jobs::Settings::inline_jobs(), jobs::Settings::threads(0),
                                       jobs::Settings::threads(1), jobs::Settings::threads(4)};
    for (const jobs::Settings& s : settings) {
        PoolScope pool(s);
        Fixture f;
        f.paint({200, 120}, 60.0f);
        f.settle();
        f.paint({420, 300}, 60.0f, MapTool::Lower);
        f.settle();
        CHECK(same(f.heights->data, reference(f.model, kSamples, f.mapping)));

        WorldMapOverlayRequest req;
        req.elevation = f.model.elevation();
        req.params = f.model.params();
        req.rules = f.model.rules();
        req.resolution = 65;
        auto o = compute_world_map_overlays(req);
        REQUIRE(o.ok());
        if (first.empty()) {
            first = f.heights->data;
            firstBiomes = o->biomes;
        } else {
            CHECK(same(first, f.heights->data));
            CHECK(firstBiomes == o->biomes);
        }
    }
}

TEST_CASE("world map job: configure and the rebuild calls refuse what cannot work") {
    WorldMapJob job;
    CHECK_FALSE(job.configured());
    CHECK_FALSE(job.rebuild_all(hill(17)).ok());
    WorldMapParams p;
    CHECK_FALSE(job.configure(p, 1, {}).ok());
    CHECK_FALSE(job.configure(p, 129, {0.0f, 0.0f}).ok());
    p.heightScale = -2.0f;
    CHECK_FALSE(job.configure(p, 129, {}).ok());
    p.heightScale = 100.0f;
    REQUIRE(job.configure(p, 129, {}).ok());
    CHECK_FALSE(job.rebuild_region(hill(17), WorldRect{}).ok());              // nothing changed
    CHECK_FALSE(job.rebuild_region(hill(17), WorldRect{20, 20, 3, 3}).ok());  // outside the map
    auto heights = TerrainHeights::flat(65, 0);
    WorldMapModel model = make_model(129);
    CHECK_FALSE(job.apply_sculpt(*heights, model, WorldRect{0, 0, 2, 2}).ok());  // not the configured size
    CHECK(quantize_height(-5.0f, {0.0f, 100.0f}) == 0);
    CHECK(quantize_height(500.0f, {0.0f, 100.0f}) == 65535);
    CHECK(quantize_height(50.0f, {0.0f, 100.0f}) == 32768);
}

// -------------------------------------------------------------------------------------------- a whole rebuild is built in bands
namespace {

// A terrain of 5 tile rows (641 samples): two bands, 4 tile rows and the last one. No erosion unless asked: the cancel cases only
// need the bands, not the work.
struct BandFixture {
    static constexpr int kBandSamples = 641;
    WorldMapModel model = make_model(kBandSamples, 33);
    WorldMapParams params = model.params();
    std::shared_ptr<TerrainHeights> heights = TerrainHeights::flat(kBandSamples, 0);
    HeightMapping mapping = default_height_mapping(params);

    explicit BandFixture(bool erode) { params.erode = erode; }
    std::vector<std::uint16_t> expected() const {
        auto g = refine_detail(model.elevation(), params, kBandSamples);
        REQUIRE(g.ok());
        std::vector<std::uint16_t> out(g->v.size());
        for (int y = 0; y < kBandSamples; ++y)
            for (int x = 0; x < kBandSamples; ++x)
                out[std::size_t(y) * kBandSamples + std::size_t(x)] = quantize_height(
                    g->v[std::size_t(y) * kBandSamples + std::size_t(x)] + model.sculpt_metres(x, y, kBandSamples),
                    mapping);
        return out;
    }
};

}  // namespace

TEST_CASE(
    "world map job: a whole map of more than four tile rows is built in bands and equals refine_detail bit for bit") {
    BandFixture f(true);  // droplets and thermal erosion on: the halo of a band reaches into its neighbours
    std::mutex mu;
    std::vector<WorldRect> bands;
    WorldMapJob job;
    WorldMapJob::Hooks hooks;
    hooks.beforeTile = [&](std::uint64_t, WorldRect r) {
        std::lock_guard lock(mu);
        bands.push_back(r);
    };
    job.set_hooks(hooks);
    REQUIRE(job.configure(f.params, BandFixture::kBandSamples, f.mapping).ok());
    REQUIRE(job.rebuild_all(f.model.elevation()).ok());
    job.wait_idle();
    const WorldMapPoll poll = job.poll(*f.heights, f.model);
    CHECK(poll.error.empty());
    CHECK(poll.tilesApplied == 1);  // ONE result, as with a single refine_detail
    CHECK(job.pending_tiles() == 0);
    {
        std::lock_guard lock(mu);
        REQUIRE(bands.size() == 2);
        CHECK(bands[0] == WorldRect{0, 0, 641, 4 * kWorldMapTile});
        CHECK(bands[1] == WorldRect{0, 4 * kWorldMapTile, 641, 641 - 4 * kWorldMapTile});
    }
    CHECK(same(f.heights->data, f.expected()));
}

// Releases a held worker when a test leaves early (a failed REQUIRE), so the job's destructor can join instead of hanging.
struct ReleaseOnExit {
    std::promise<void>& promise;
    bool done = false;
    void now() {
        if (!done) {
            done = true;
            promise.set_value();
        }
    }
    ~ReleaseOnExit() { now(); }
};

TEST_CASE("world map job: a newer change ends a whole rebuild between two bands and its bands are never delivered") {
    BandFixture f(false);
    std::promise<void> reached, release;
    std::shared_future<void> releaseFuture = release.get_future().share();
    std::atomic<std::uint64_t> firstGen{0};
    std::atomic<int> firstBands{0}, secondBands{0};
    WorldMapJob job;
    ReleaseOnExit guard{release};  // declared after the job: destroyed first
    WorldMapJob::Hooks hooks;
    std::atomic<bool> held{false};
    hooks.beforeTile = [&](std::uint64_t gen, WorldRect r) {
        std::uint64_t none = 0;
        firstGen.compare_exchange_strong(none, gen);                      // the generation of the first rebuild
        if (r.y > 0 && gen == firstGen.load() && !held.exchange(true)) {  // its second band: hold it before it starts
            reached.set_value();
            releaseFuture.wait();
        }
    };
    hooks.afterTile = [&](std::uint64_t gen, WorldRect) { ++(gen == firstGen.load() ? firstBands : secondBands); };
    job.set_hooks(hooks);
    REQUIRE(job.configure(f.params, BandFixture::kBandSamples, f.mapping).ok());
    REQUIRE(job.rebuild_all(f.model.elevation()).ok());
    REQUIRE(reached.get_future().wait_for(std::chrono::seconds(120)) == std::future_status::ready);
    // A stroke while the first band is done: the whole map is wanted again from the newest snapshot.
    f.model.begin_stroke(MapLayer::Elevation);
    const WorldRect r = f.model.stamp(brush(MapLayer::Elevation, MapTool::Raise, 48.0f), std::vector<Vec2>{{256, 256}});
    f.model.end_stroke();
    REQUIRE_FALSE(r.empty());
    REQUIRE(job.rebuild_region(f.model.elevation(), r).ok());
    guard.now();
    job.wait_idle();
    CHECK(firstBands.load() == 1);    // the second band of the superseded rebuild never ran
    CHECK(secondBands.load() == 2);   // the newest one ran whole
    CHECK(job.stale_dropped() == 0);  // nothing finished that had to be dropped
    const WorldMapPoll poll = job.poll(*f.heights, f.model);
    CHECK(poll.error.empty());
    CHECK(poll.tilesApplied == 1);
    CHECK(job.pending_tiles() == 0);
    CHECK(same(f.heights->data, f.expected()));  // the newest painting, not the first
}

TEST_CASE("world map job: cancel and the destructor do not wait for a whole rebuild, and nothing of it is delivered") {
    BandFixture f(false);
    const std::vector<std::uint16_t> flat = f.heights->data;
    std::promise<void> reached, release;
    std::shared_future<void> releaseFuture = release.get_future().share();
    std::atomic<bool> held{false};
    std::atomic<int> bands{0};
    {
        WorldMapJob job;
        ReleaseOnExit guard{release};
        WorldMapJob::Hooks hooks;
        hooks.beforeTile = [&](std::uint64_t, WorldRect r) {
            if (r.y > 0 && !held.exchange(true)) {
                reached.set_value();
                releaseFuture.wait();
            }
        };
        hooks.afterTile = [&](std::uint64_t, WorldRect) { ++bands; };
        job.set_hooks(hooks);
        REQUIRE(job.configure(f.params, BandFixture::kBandSamples, f.mapping).ok());
        REQUIRE(job.rebuild_all(f.model.elevation()).ok());
        REQUIRE(reached.get_future().wait_for(std::chrono::seconds(120)) == std::future_status::ready);
        job.cancel();  // returns while the worker is still held between the bands
        CHECK(job.pending_tiles() == 0);
        const WorldMapPoll poll = job.poll(*f.heights, f.model);
        CHECK(poll.tilesApplied == 0);
        guard.now();
        // The destructor joins the worker: it must end before the second band.
    }
    CHECK(bands.load() == 1);
    CHECK(same(f.heights->data, flat));
}

TEST_CASE("world map model: set_doc with changed picture paths marks the layers to write there, and a bad one changes "
          "nothing") {
    auto dir = fs::make_temp_dir_until_exit("fa_worldmap_setdoc");
    REQUIRE(dir.ok());
    const std::string root = fs::path_to_utf8(*dir);
    WorldMapDoc d = test_doc();
    d.elevation = root + "/a.png";
    auto m = WorldMapModel::from_data(d, hill(17), {}, {}, default_biomes(), 65);
    REQUIRE(m.ok());
    stroke(*m, brush(MapLayer::Rainfall, MapTool::Lower, 60.0f, 0.3f), {{400, 100}});  // a rainfall layer exists now
    const std::string docPath = root + "/a.worldmap.json";
    REQUIRE(m->save(docPath).ok());
    CHECK_FALSE(m->unsaved());

    // The same document again: nothing to write.
    REQUIRE(m->set_doc(m->doc()).ok());
    CHECK_FALSE(m->unsaved());

    // A value only: the document is unsaved, the pictures are not.
    WorldMapDoc other = m->doc();
    other.seed = 99;
    REQUIRE(m->set_doc(other).ok());
    CHECK(m->unsaved());
    CHECK_FALSE(m->unsaved(MapLayer::Elevation));
    CHECK_FALSE(m->unsaved(MapLayer::Rainfall));
    REQUIRE(m->save(docPath).ok());
    CHECK_FALSE(m->unsaved());

    // Moved pictures: the layers that exist (elevation, rainfall; the sculpt has none yet) are written at the new paths.
    WorldMapDoc moved = m->doc();
    moved.elevation = root + "/moved.png";
    moved.rainfall = root + "/moved.rain.png";
    REQUIRE(m->set_doc(moved).ok());
    CHECK(m->unsaved(MapLayer::Elevation));
    CHECK(m->unsaved(MapLayer::Rainfall));
    CHECK_FALSE(m->unsaved(MapLayer::Sculpt));
    std::vector<std::string> written;
    REQUIRE(m->save(docPath, &written).ok());
    CHECK(std::find(written.begin(), written.end(), root + "/moved.png") != written.end());
    CHECK(std::find(written.begin(), written.end(), root + "/moved.rain.png") != written.end());
    CHECK_FALSE(m->unsaved());
    auto loaded = WorldMapModel::load(docPath, 65);
    REQUIRE(loaded.ok());
    CHECK(loaded->doc().elevation == root + "/moved.png");

    // A size changes the cell size of the grids; an invalid document is refused and the model keeps what it had.
    WorldMapDoc bigger = m->doc();
    bigger.size = 1024.0f;
    REQUIRE(m->set_doc(bigger).ok());
    CHECK(m->elevation().cellSize == doctest::Approx(1024.0f / 16.0f));
    CHECK(m->rainfall().cellSize == doctest::Approx(1024.0f / float(m->rainfall().w - 1)));
    WorldMapDoc bad = m->doc();
    bad.heightScale = -1.0f;
    bad.elevation = root + "/never.png";
    CHECK_FALSE(m->set_doc(bad).ok());
    CHECK(m->doc() == bigger);
}

// ------------------------------------------------------------------------------------------------------------------ overlays
TEST_CASE("world map overlays: a basin gives a lake with an outline, and the newest request wins") {
    // A bowl in the middle of a flat table: the rim is at 0.7, the middle at 0.3.
    const int n = 33;
    WorldMapParams p;
    p.size = 1024.0f;
    p.heightScale = 120.0f;
    p.detailAmplitude = 0.0f;
    p.erode = false;
    WorldGrid base = make_world_grid(n, n, p.size / float(n - 1));
    for (int y = 0; y < n; ++y)
        for (int x = 0; x < n; ++x) {
            const float dx = float(x) / float(n - 1) - 0.5f, dy = float(y) / float(n - 1) - 0.5f;
            const float r = std::sqrt(dx * dx + dy * dy);
            base.v[std::size_t(y * n + x)] = 0.3f + 0.4f * std::min(1.0f, r / 0.3f);
        }
    WorldMapOverlayRequest req;
    req.elevation = base;
    req.params = p;
    req.rules = biome_rules(default_biomes());
    req.resolution = 65;
    auto o = compute_world_map_overlays(req);
    REQUIRE(o.ok());
    CHECK(o->resolution == 65);
    CHECK(o->cellSize == doctest::Approx(1024.0f / 64.0f));
    CHECK(o->biomes.size() == 65u * 65u);
    CHECK(o->heights.w == 65);
    REQUIRE(o->lakes.size() >= 1);
    REQUIRE(o->lakeOutlines.size() == o->lakes.size());
    CHECK(o->lakeOutlines[0].level == o->lakes[0].level);
    CHECK_FALSE(o->lakeOutlines[0].segments.empty());
    // Each segment is one side of a cell: of length 1, on half-integer coordinates.
    for (const auto& [a, b] : o->lakeOutlines[0].segments)
        CHECK(std::fabs(a.x - b.x) + std::fabs(a.y - b.y) == doctest::Approx(1.0f));

    // The same request twice gives the same bits; a request that cannot work is refused before any work.
    auto again = compute_world_map_overlays(req);
    REQUIRE(again.ok());
    CHECK(again->biomes == o->biomes);
    CHECK(again->heights.v == o->heights.v);
    WorldMapOverlayRequest tooSmall = req;
    tooSmall.resolution = 5;
    CHECK_FALSE(compute_world_map_overlays(tooSmall).ok());
    CHECK(compute_world_map_overlays(req, [] { return true; }).error().message == "cancelled");

    // On the worker: the newest request's result is the one taken.
    WorldMapOverlayJob job;
    WorldMapOverlayRequest first = req;
    first.resolution = 129;
    job.request(first);
    job.request(req);
    job.wait_idle();
    std::string error;
    auto taken = job.take(&error);
    REQUIRE(taken);
    CHECK(error.empty());
    CHECK(taken->resolution == 65);
    CHECK(taken->biomes == o->biomes);
    CHECK(job.take() == nullptr);  // once
}

TEST_CASE("world map overlays: a failed request gives its error and no result, once, and a newer good one is not "
          "marked by it") {
    WorldMapOverlayRequest bad;
    bad.elevation = hill(17);
    bad.params = WorldMapParams{};
    bad.rules = biome_rules(default_biomes());
    bad.resolution = 5;  // outside kMinOverlayResolution .. kMaxOverlayResolution
    WorldMapOverlayJob job;
    job.request(bad);
    job.wait_idle();
    std::string error;
    CHECK(job.take(&error) == nullptr);  // no stale and no half result
    CHECK_FALSE(error.empty());
    CHECK(error.find("resolution") != std::string::npos);
    error = "left over";
    CHECK(job.take(&error) == nullptr);  // the error is given once
    CHECK(error.empty());

    // A good result is replaced by a failed request: the earlier result is not given.
    WorldMapOverlayRequest good = bad;
    good.resolution = 65;
    job.request(good);
    job.wait_idle();
    job.request(bad);
    job.wait_idle();
    CHECK(job.take(&error) == nullptr);
    CHECK_FALSE(error.empty());
    // ...and a good one after a failed one carries no error.
    job.request(bad);
    job.request(good);
    job.wait_idle();
    auto taken = job.take(&error);
    REQUIRE(taken);
    CHECK(error.empty());
    CHECK(taken->resolution == 65);
}
