#include "world_map_job.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>
#include <new>

#include "fa/platform/app.h"
#include "fa/scene/terrain.h"
#include "world_map_model.h"

namespace fa::editor {

namespace {

// The bytes of `w` x `h` raw samples as TerrainPatch stores them (the plane's own memory layout).
std::vector<std::uint8_t> to_bytes(const std::vector<std::uint16_t>& v) {
    std::vector<std::uint8_t> out(v.size() * sizeof(std::uint16_t));
    if (!v.empty()) std::memcpy(out.data(), v.data(), out.size());
    return out;
}

WorldRect join(WorldRect a, WorldRect b) {
    if (a.empty()) return b;
    if (b.empty()) return a;
    const int x = std::min(a.x, b.x), y = std::min(a.y, b.y);
    return {x, y, std::max(a.x + a.w, b.x + b.w) - x, std::max(a.y + a.h, b.y + b.h) - y};
}

std::vector<std::uint16_t> crop(const TerrainHeights& h, int x0, int y0, int w, int rows) {
    std::vector<std::uint16_t> out(std::size_t(w) * std::size_t(rows));
    for (int y = 0; y < rows; ++y)
        std::memcpy(out.data() + std::size_t(y) * std::size_t(w),
                    h.data.data() + std::size_t(y0 + y) * std::size_t(h.samples) + std::size_t(x0),
                    std::size_t(w) * sizeof(std::uint16_t));
    return out;
}

}  // namespace

std::uint16_t quantize_height(float metres, const HeightMapping& m) {
    if (!std::isfinite(metres) || !(m.scale > 0.0f)) return 0;
    const double raw = std::round((double(metres) - double(m.offset)) / double(m.scale) * 65535.0);
    return std::uint16_t(std::clamp(raw, 0.0, 65535.0));
}

HeightMapping default_height_mapping(const WorldMapParams& params) {
    return {0.0f, params.heightScale * (1.0f + params.detailAmplitude)};
}

// -------------------------------------------------------------------------------------------------------------------- WorldMapJob
WorldMapJob::~WorldMapJob() {
    {
        std::lock_guard lock(mu_);
        stop_ = true;
        gen_.fetch_add(1);
    }
    cv_.notify_all();
    if (thread_.joinable()) thread_.join();
}

Result<void> WorldMapJob::configure(const WorldMapParams& params, int samples, const HeightMapping& mapping) {
    if (auto r = validate_world_map_params(params, "/"); !r) return r.error();
    if (samples < 2 || samples > kMaxHeightfieldSide ||
        std::uint64_t(samples) * std::uint64_t(samples) > kMaxWorldGridSamples)
        return make_error(std::format("terrain resolution {} is out of range", samples),
                          "Use the samples of a terrain: 2^k + 1, 33 to 4097.");
    if (!std::isfinite(mapping.offset) || !std::isfinite(mapping.scale) || !(mapping.scale > 0.0f))
        return make_error(std::format("height mapping offset {} scale {} is not usable", mapping.offset, mapping.scale),
                          "The scale is the metres of a white sample: set it above 0.");
    cancel();
    params_ = params;
    samples_ = samples;
    mapping_ = mapping;
    tilesX_ = std::max(1, (samples - 1 + kWorldMapTile - 1) / kWorldMapTile);
    tileCount_ = tilesX_ * tilesX_;
    refined_.assign(std::size_t(samples) * std::size_t(samples), 0.0f);
    built_.assign(std::size_t(tileCount_), 0);
    stepOpen_ = false;
    return {};
}

void WorldMapJob::cancel() {
    {
        std::lock_guard lock(mu_);
        gen_.fetch_add(1);
        staleDropped_ += int(results_.size());
        results_.clear();
        plan_.reset();
        patches_.clear();
    }
    cv_.notify_all();
    pending_.clear();
    feed_ = {};
    fedW_ = fedH_ = 0;  // what was dropped is not in the worker's copy: the next rebuild hands all of it over
}

int WorldMapJob::tile_of(int column, int row) const {
    const int tx = std::min(column / kWorldMapTile, tilesX_ - 1), ty = std::min(row / kWorldMapTile, tilesX_ - 1);
    return ty * tilesX_ + tx;
}

void WorldMapJob::set_hooks(Hooks hooks) {
    std::lock_guard lock(mu_);
    hooks_ = std::move(hooks);
}

bool WorldMapJob::busy() const {
    if (feeding()) return true;
    std::lock_guard lock(mu_);
    return plan_ && finishedGen_ != plan_->gen;
}

void WorldMapJob::wait_idle() {
    std::unique_lock lock(mu_);
    cv_.wait(lock, [&] { return !plan_ || finishedGen_ == plan_->gen; });
}

int WorldMapJob::stale_dropped() const {
    std::lock_guard lock(mu_);
    return staleDropped_;
}

Result<void> WorldMapJob::rebuild_all(const WorldGrid& elevation) {
    if (!configured())
        return make_error("the world map job is not configured",
                          "Call configure() with the parameters and the terrain resolution first.");
    if (auto r = validate_world_grid(elevation, "elevation"); !r) return r.error();
    auto tiles = refine_detail_affected_tiles(params_, samples_, elevation.w, elevation.h,
                                              WorldRect{0, 0, elevation.w, elevation.h});
    if (!tiles) return tiles.error();
    for (const WorldRect& t : *tiles) pending_[tile_of(t.x, t.y)] = t;
    fedW_ = fedH_ = 0;
    submit(elevation, WorldRect{0, 0, elevation.w, elevation.h});
    return {};
}

Result<void> WorldMapJob::rebuild_region(const WorldGrid& elevation, WorldRect changed) {
    if (!configured())
        return make_error("the world map job is not configured",
                          "Call configure() with the parameters and the terrain resolution first.");
    auto tiles = refine_detail_affected_tiles(params_, samples_, elevation.w, elevation.h, changed);
    if (!tiles) return tiles.error();
    for (const WorldRect& t : *tiles) pending_[tile_of(t.x, t.y)] = t;
    submit(elevation, changed);
    return {};
}

void WorldMapJob::submit(const WorldGrid& elevation, WorldRect changed) {
    if (copyLost_.exchange(false)) fedW_ = fedH_ = 0;
    if (elevation.w != fedW_ || elevation.h != fedH_) changed = {0, 0, elevation.w, elevation.h};
    fedW_ = elevation.w;
    fedH_ = elevation.h;
    const int x0 = std::clamp(changed.x, 0, elevation.w), y0 = std::clamp(changed.y, 0, elevation.h);
    changed = {x0, y0, std::clamp(changed.x + changed.w, 0, elevation.w) - x0,
               std::clamp(changed.y + changed.h, 0, elevation.h) - y0};
    feed_ = join(feed_, changed);
    {
        std::lock_guard lock(mu_);
        gen_.fetch_add(1);                      // what is being built is from before the change
        staleDropped_ += int(results_.size());  // results of the generation before are obsolete
        results_.clear();
        plan_.reset();
    }
    cv_.notify_all();
    if (std::size_t(feed_.w) * std::size_t(feed_.h) <= copyPixels_) feed(elevation);
}

void WorldMapJob::feed(const WorldGrid& elevation) {
    if (feed_.empty() || elevation.w != fedW_ || elevation.h != fedH_) return;
    const int rows =
        std::min(feed_.h, int(std::clamp<std::size_t>(copyPixels_ / std::size_t(feed_.w), 1, std::size_t(feed_.h))));
    Patch patch{elevation.w, elevation.h, elevation.cellSize, {feed_.x, feed_.y, feed_.w, rows}, {}};
    patch.v.reserve(std::size_t(feed_.w) * std::size_t(rows));
    for (int y = feed_.y; y < feed_.y + rows; ++y) {
        const float* row = elevation.v.data() + std::size_t(y) * std::size_t(elevation.w) + std::size_t(feed_.x);
        patch.v.insert(patch.v.end(), row, row + feed_.w);
    }
    feed_.y += rows;
    feed_.h -= rows;
    std::shared_ptr<Plan> plan;
    if (feed_.h <= 0) {  // the copy holds it all: the build can start
        feed_ = {};
        plan = std::make_shared<Plan>();
        plan->params = params_;
        plan->samples = samples_;
        plan->whole = int(pending_.size()) == tileCount_;
        if (plan->whole) {
            // A whole map is built in bands of whole tile rows (full width), so a newer change or cancel() is noticed between two
            // bands and not after the whole map. A map of up to kWholeBandTiles tile rows is one band: one refine_detail, as always.
            if (tilesX_ <= kWholeBandTiles) {
                plan->rects.push_back({0, 0, samples_, samples_});
            } else {
                for (int ty = 0; ty < tilesX_; ty += kWholeBandTiles) {
                    const int y0 = ty * kWorldMapTile;
                    const int y1 = ty + kWholeBandTiles >= tilesX_ ? samples_ : (ty + kWholeBandTiles) * kWorldMapTile;
                    plan->rects.push_back({0, y0, samples_, y1 - y0});
                }
            }
        } else
            for (const auto& [index, rect] : pending_) plan->rects.push_back(rect);
    }
    {
        std::lock_guard lock(mu_);
        patches_.push_back(std::move(patch));
        if (plan) {
            plan->gen = gen_.load();
            plan_ = plan;
            if (!thread_.joinable()) thread_ = std::thread([this] { run(); });
        }
    }
    cv_.notify_all();
}

void WorldMapJob::run() {
    std::unique_lock lock(mu_);
    for (;;) {
        cv_.wait(lock, [&] { return stop_ || (plan_ && plan_->gen != finishedGen_); });
        if (stop_) return;
        const std::shared_ptr<const Plan> plan = plan_;
        const std::vector<Patch> patches = std::exchange(patches_, {});
        const Hooks hooks = hooks_;
        lock.unlock();
        progress_.store(0.0f);
        try {
            for (const Patch& p : patches) {
                if (painted_.w != p.w || painted_.h != p.h) {
                    // A new copy starts with the top rows of the whole map; any other piece belonged to one that was lost.
                    if (p.rect.x != 0 || p.rect.y != 0 || p.rect.w != p.w) continue;
                    painted_ = make_world_grid(p.w, p.h, p.cellSize);
                }
                painted_.cellSize = p.cellSize;
                for (int y = 0; y < p.rect.h; ++y)
                    std::copy_n(p.v.begin() + std::ptrdiff_t(y) * p.rect.w, p.rect.w,
                                painted_.v.begin() + std::ptrdiff_t(p.rect.y + y) * p.w + p.rect.x);
            }
        } catch (const std::bad_alloc&) {
            painted_ = {};  // every tile of the plan says so
            copyLost_.store(true);
        }
        std::size_t done = 0;
        // A whole map in several bands is one result: the bands are joined here, and nothing is published when a newer change or
        // cancel() interrupted it between two bands.
        const bool banded = plan->whole && plan->rects.size() > 1;
        TileResult joined;
        joined.gen = plan->gen;
        joined.rect = WorldRect{0, 0, plan->samples, plan->samples};
        bool interrupted = false;
        for (const WorldRect& rect : plan->rects) {
            if (gen_.load() != plan->gen) {  // a newer change wants the tiles again from its own snapshot
                interrupted = true;
                break;
            }
            if (hooks.beforeTile) hooks.beforeTile(plan->gen, rect);
            if (gen_.load() != plan->gen) {
                interrupted = true;
                break;
            }
            TileResult r;
            r.gen = plan->gen;
            r.rect = rect;
            auto g = plan->whole && !banded ? refine_detail(painted_, plan->params, plan->samples)
                                            : refine_detail_tile(painted_, plan->params, plan->samples, rect);
            if (g)
                r.grid = std::move(*g);
            else
                r.error = g.error().to_string();
            if (hooks.afterTile) hooks.afterTile(plan->gen, rect);
            progress_.store(float(++done) / float(plan->rects.size()));
            if (banded) {
                app_wake("world map");  // the progress moved
                if (!r.error.empty()) {
                    joined.error = std::move(r.error);
                    break;
                }
                try {
                    if (joined.grid.v.empty()) {
                        joined.grid.w = joined.grid.h = plan->samples;
                        joined.grid.cellSize = r.grid.cellSize;
                        joined.grid.v.reserve(std::size_t(plan->samples) * std::size_t(plan->samples));
                    }
                    joined.grid.v.insert(joined.grid.v.end(), r.grid.v.begin(), r.grid.v.end());
                } catch (const std::bad_alloc&) {
                    joined.error = "out of memory while joining the bands of the whole map. Use a smaller terrain.";
                    break;
                }
                continue;
            }
            lock.lock();
            if (gen_.load() == plan->gen)
                results_.push_back(std::move(r));
            else
                ++staleDropped_;  // finished, but a newer change made it obsolete: never applied
            lock.unlock();
            app_wake("world map");
        }
        if (banded && !interrupted) {
            lock.lock();
            if (gen_.load() == plan->gen)
                results_.push_back(std::move(joined));
            else
                ++staleDropped_;
            lock.unlock();
        }
        lock.lock();
        finishedGen_ = plan->gen;
        cv_.notify_all();
        app_wake("world map");
    }
}

WorldMapPoll WorldMapJob::poll(TerrainHeights& heights, const WorldMapModel& model) {
    WorldMapPoll out;
    // The terrain is checked BEFORE the results are taken: on a mismatch they stay queued (their tiles stay pending) and the next
    // poll with the right terrain applies them, instead of losing them while the tiles wait for a rebuild that never comes.
    if (!configured() || heights.samples != samples_ || !heights.valid()) {
        bool any = false;
        {
            std::lock_guard lock(mu_);
            any = !results_.empty();
        }
        if (any)
            out.error = std::format("the terrain has {} samples a side, the world map job builds {}", heights.samples,
                                    samples_);
        return out;
    }
    std::vector<TileResult> results;
    {
        std::lock_guard lock(mu_);
        results.swap(results_);
    }
    if (results.empty()) return out;
    std::vector<TerrainPatch> patches;
    for (TileResult& r : results) {
        if (r.gen != gen_.load()) {  // cannot happen after the swap above unless a rebuild came between: never applied
            continue;
        }
        const int tx0 = r.rect.x / kWorldMapTile, ty0 = r.rect.y / kWorldMapTile;
        const int tx1 = std::min((r.rect.x + r.rect.w - 1) / kWorldMapTile, tilesX_ - 1);
        const int ty1 = std::min((r.rect.y + r.rect.h - 1) / kWorldMapTile, tilesX_ - 1);
        for (int ty = ty0; ty <= ty1; ++ty)
            for (int tx = tx0; tx <= tx1; ++tx) {
                pending_.erase(ty * tilesX_ + tx);
                if (r.error.empty()) built_[std::size_t(ty * tilesX_ + tx)] = 1;
            }
        if (!r.error.empty()) {  // given up: a tile that cannot be built would be tried again and again
            out.error = r.error;
            continue;
        }
        const WorldRect& q = r.rect;
        std::vector<std::uint16_t> after(std::size_t(q.w) * std::size_t(q.h));
        for (int y = 0; y < q.h; ++y)
            for (int x = 0; x < q.w; ++x) {
                const float m = r.grid.v[std::size_t(y) * std::size_t(q.w) + std::size_t(x)];
                refined_[sample_index(q.x + x, q.y + y)] = m;
                after[std::size_t(y) * std::size_t(q.w) + std::size_t(x)] =
                    quantize_height(m + model.sculpt_metres(q.x + x, q.y + y, samples_), mapping_);
            }
        const std::vector<std::uint16_t> before = crop(heights, q.x, q.y, q.w, q.h);
        ++out.tilesApplied;
        out.rects.push_back(q);
        if (before == after) continue;
        TerrainPatch p;
        p.plane = TerrainPlane::Heights;
        p.x0 = q.x;
        p.y0 = q.y;
        p.w = q.w;
        p.h = q.h;
        p.before = to_bytes(before);
        p.after = to_bytes(after);
        patches.push_back(std::move(p));
    }
    if (patches.empty()) return out;
    TerrainStep step;
    step.label = kWorldMapStepLabel;
    step.patches = std::move(patches);
    std::string problem;
    bool ok = false;
    if (stepOpen_) ok = heights.extend_step(step, &problem);  // the terrain's newest step is this stroke's
    if (!ok) {
        ok = heights.apply_step(std::move(step), &problem);
        out.stepStarted = ok;
    }
    if (ok)
        stepOpen_ = true;
    else
        out.error = problem;
    return out;
}

Result<int> WorldMapJob::apply_sculpt(TerrainHeights& heights, const WorldMapModel& model, WorldRect sculptPixels) {
    if (!configured() || heights.samples != samples_ || !heights.valid())
        return make_error(
            std::format("the terrain has {} samples a side, the world map job builds {}", heights.samples, samples_),
            "Call configure() with the terrain's resolution.");
    const SculptGrid& sg = model.sculpt();
    if (sg.empty() || sculptPixels.empty()) return 0;
    // The samples that read the pixels in their bilinear lookup.
    const float kx = float(samples_ - 1) / float(sg.w - 1), ky = float(samples_ - 1) / float(sg.h - 1);
    const int x0 = std::max(0, int(std::floor(float(sculptPixels.x - 1) * kx)));
    const int y0 = std::max(0, int(std::floor(float(sculptPixels.y - 1) * ky)));
    const int x1 = std::min(samples_ - 1, int(std::ceil(float(sculptPixels.x + sculptPixels.w) * kx)));
    const int y1 = std::min(samples_ - 1, int(std::ceil(float(sculptPixels.y + sculptPixels.h) * ky)));
    if (x1 < x0 || y1 < y0) return 0;
    const int w = x1 - x0 + 1, h = y1 - y0 + 1;
    const std::vector<std::uint16_t> before = crop(heights, x0, y0, w, h);
    std::vector<std::uint16_t> after = before;
    int changed = 0;
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            if (!built_[std::size_t(tile_of(x0 + x, y0 + y))]) continue;
            const std::uint16_t raw = quantize_height(
                refined_[sample_index(x0 + x, y0 + y)] + model.sculpt_metres(x0 + x, y0 + y, samples_), mapping_);
            std::uint16_t& a = after[std::size_t(y) * std::size_t(w) + std::size_t(x)];
            if (a != raw) ++changed;
            a = raw;
        }
    if (changed == 0) return 0;
    TerrainPatch p;
    p.plane = TerrainPlane::Heights;
    p.x0 = x0;
    p.y0 = y0;
    p.w = w;
    p.h = h;
    p.before = to_bytes(before);
    p.after = to_bytes(after);
    TerrainStep step;
    step.label = kWorldMapStepLabel;
    step.patches.push_back(std::move(p));
    std::string problem;
    bool ok = false;
    if (stepOpen_) ok = heights.extend_step(step, &problem);
    if (!ok) ok = heights.apply_step(std::move(step), &problem);
    if (!ok) return make_error("the sculpt could not be written into the terrain: " + problem, "Reload the terrain.");
    stepOpen_ = true;
    return changed;
}

// ------------------------------------------------------------------------------------------------------------------- overlays
Result<WorldMapOverlays> compute_world_map_overlays(const WorldMapOverlayRequest& q,
                                                    const std::function<bool()>& cancelled) {
    const auto stop = [&] { return cancelled && cancelled(); };
    const Error kCancelled = make_error("cancelled");
    const int n = q.resolution;
    if (n < kMinOverlayResolution || n > kMaxOverlayResolution)
        return make_error(
            std::format("overlay resolution {} is outside {} to {}", n, kMinOverlayResolution, kMaxOverlayResolution),
            "Use a reduced size such as 257: the whole-map passes run on this grid every time the painting changes.");
    if (auto r = validate_world_map_params(q.params, "/"); !r) return r.error();
    if (auto r = validate_world_grid(q.elevation, "elevation"); !r) return r.error();
    if (!q.rainfall.empty())
        if (auto r = validate_world_grid(q.rainfall, "rainfall"); !r) return r.error();
    if (auto r = validate_biome_rules(q.rules, "/biomes"); !r) return r.error();
    if (!q.sculptMetres.empty() &&
        (q.sculptMetres.w != n || q.sculptMetres.h != n || q.sculptMetres.v.size() != std::size_t(n) * std::size_t(n)))
        return make_error(
            std::format("the sculpt grid is {} x {}, the overlay {} x {}", q.sculptMetres.w, q.sculptMetres.h, n, n),
            "Pass WorldMapModel::sculpt_metres_grid(resolution), or an empty grid.");
    if (stop()) return kCancelled;

    WorldMapOverlays o;
    o.resolution = n;
    o.cellSize = q.params.size / float(n - 1);
    auto refined = refine_detail(q.elevation, q.params, n);
    if (!refined) return refined.error();
    o.heights = std::move(*refined);
    if (!q.sculptMetres.empty())
        for (std::size_t i = 0; i < o.heights.v.size(); ++i) o.heights.v[i] += q.sculptMetres.v[i];
    if (stop()) return kCancelled;

    auto flow = flow_accumulation(o.heights, q.rainfall);
    if (!flow) return flow.error();
    o.flow = std::move(*flow);
    if (stop()) return kCancelled;

    auto rivers = trace_rivers(o.heights, o.flow, q.params);
    if (rivers)
        o.rivers = std::move(*rivers);
    else
        o.problems.push_back("rivers: " + rivers.error().to_string());
    if (stop()) return kCancelled;

    auto lakes = fill_basins(o.heights, q.params);
    if (lakes)
        o.lakes = std::move(*lakes);
    else
        o.problems.push_back("lakes: " + lakes.error().to_string());
    if (stop()) return kCancelled;

    auto moisture = rain_shadow(o.heights, q.rainfall, q.params);
    if (!moisture) return moisture.error();
    o.moisture = std::move(*moisture);
    if (stop()) return kCancelled;

    auto biomes = classify_biomes(o.heights, o.moisture, q.params, q.rules);
    if (!biomes) return biomes.error();
    o.biomes = std::move(*biomes);

    // The outline of each lake: the sides of its cells that touch no other cell of the lake.
    std::vector<char> mask(std::size_t(n) * std::size_t(n), 0);
    for (const LakeBasin& lake : o.lakes) {
        for (std::uint32_t c : lake.cells) mask[c] = 1;
        const auto in_lake = [&](int x, int y) {
            return x >= 0 && y >= 0 && x < n && y < n && mask[std::size_t(y) * std::size_t(n) + std::size_t(x)] != 0;
        };
        LakeOutline outline;
        outline.level = lake.level;
        for (std::uint32_t c : lake.cells) {
            const int x = int(c % std::uint32_t(n)), y = int(c / std::uint32_t(n));
            const float l = float(x) - 0.5f, r = float(x) + 0.5f, t = float(y) - 0.5f, b = float(y) + 0.5f;
            if (!in_lake(x, y - 1)) outline.segments.push_back({{l, t}, {r, t}});
            if (!in_lake(x + 1, y)) outline.segments.push_back({{r, t}, {r, b}});
            if (!in_lake(x, y + 1)) outline.segments.push_back({{r, b}, {l, b}});
            if (!in_lake(x - 1, y)) outline.segments.push_back({{l, b}, {l, t}});
        }
        for (std::uint32_t c : lake.cells) mask[c] = 0;
        o.lakeOutlines.push_back(std::move(outline));
    }
    return o;
}

WorldMapOverlayJob::~WorldMapOverlayJob() {
    {
        std::lock_guard lock(mu_);
        stop_ = true;
        serial_.fetch_add(1);
    }
    cv_.notify_all();
    if (thread_.joinable()) thread_.join();
}

void WorldMapOverlayJob::request(WorldMapOverlayRequest req) {
    auto shared = std::make_shared<const WorldMapOverlayRequest>(std::move(req));
    {
        std::lock_guard lock(mu_);
        serial_.fetch_add(1);
        request_ = shared;
        result_.reset();
        error_.clear();
        if (!thread_.joinable()) thread_ = std::thread([this] { run(); });
    }
    cv_.notify_all();
}

void WorldMapOverlayJob::run() {
    std::unique_lock lock(mu_);
    for (;;) {
        cv_.wait(lock, [&] { return stop_ || (request_ && serial_.load() != finishedSerial_); });
        if (stop_) return;
        const std::shared_ptr<const WorldMapOverlayRequest> req = request_;
        const std::uint64_t mine = serial_.load();
        lock.unlock();
        auto r = compute_world_map_overlays(*req, [&] { return serial_.load() != mine; });
        lock.lock();
        if (serial_.load() == mine) {
            if (r)
                result_ = std::make_shared<const WorldMapOverlays>(std::move(*r));
            else
                error_ = r.error().to_string();
        } else {
            ++staleDropped_;
        }
        finishedSerial_ = mine;
        cv_.notify_all();
        app_wake("world map");
    }
}

std::shared_ptr<const WorldMapOverlays> WorldMapOverlayJob::take(std::string* error) {
    std::lock_guard lock(mu_);
    if (error) *error = error_;
    error_.clear();
    std::shared_ptr<const WorldMapOverlays> out = std::move(result_);
    result_.reset();
    return out;
}

bool WorldMapOverlayJob::busy() const {
    std::lock_guard lock(mu_);
    return request_ && finishedSerial_ != serial_.load();
}

void WorldMapOverlayJob::wait_idle() {
    std::unique_lock lock(mu_);
    cv_.wait(lock, [&] { return !request_ || finishedSerial_ == serial_.load(); });
}

int WorldMapOverlayJob::stale_dropped() const {
    std::lock_guard lock(mu_);
    return staleDropped_;
}

}  // namespace fa::editor
