// M126.2b: the GPU side of the probe volumes (renderer_probe_volumes.h; the parts without a GPU: probe_volume_gpu.cpp).
#include "renderer_probe_volumes.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <limits>
#include <span>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/scene/light_probes.h"
#include "fa/scene/world.h"
#include "renderer_env.h"
#include "renderer_probes.h"
#include "renderer_pv_live.h"
#include "shader_cache.h"
#include "gpu/sokol_shaders.h"
#include "render_jobs.h"
#include "shaders/probe.glsl.h"

namespace fa::render {
namespace {

constexpr int kBytesPerTexel = 8;        // RGBA16F
constexpr int kParamTexels = 1 + 9 * 9;  // the sets and their blend, then the sky transfer (fs_pv_resolve)
constexpr int kParamRowBytes = (kParamTexels * kBytesPerTexel + 255) / 256 * 256;
constexpr int kPvReadsInFlight = 4;   // chunk jobs at once
constexpr int kPvChunksPerFrame = 2;  // chunks taken into the residency a frame

std::uint16_t half_of(float f) {
    if (!std::isfinite(f)) return 0;
    return std::uint16_t((f < 0.0f ? 0x8000u : 0u) | float_to_half_bits(std::fabs(f)));
}

// What a staging buffer keeps from frame to frame: a frame of kPvUploadsPerFrame blocks with their hours fits. The one the
// first fill of a set needs is bigger, and goes with that frame.
constexpr std::size_t kPvStagingKeep = 1024 * 1024;

// RGBA float texels as the half floats of the source image, `rowBytes` from one row to the next.
void write_half(const float* texels, int width, int height, std::uint8_t* to, int rowBytes) {
    for (int row = 0; row < height; ++row) {
        std::uint8_t* out = to + std::size_t(row) * std::size_t(rowBytes);
        for (int i = 0; i < width * 4; ++i) {
            const std::uint16_t half = half_of(texels[std::size_t(row) * std::size_t(width) * 4 + std::size_t(i)]);
            std::memcpy(out + std::size_t(i) * 2, &half, 2);
        }
    }
}

}  // namespace

// The staging bytes of one update and the copies out of them.
struct PvBatch {
    std::vector<std::uint8_t>& bytes;
    std::vector<PvCopy>& copies;
    // Room for one copy; returns where its bytes start.
    std::size_t reserve(int width, int height, int rowBytes, int x, int y) {
        const std::size_t at = bytes.size();
        bytes.resize(at + std::size_t(rowBytes) * std::size_t(height), 0);
        copies.push_back(PvCopy{at, rowBytes, x, y, width, height});
        return at;
    }
    void add(const float* texels, int width, int height, int rowBytes, int x, int y) {
        const std::size_t at = reserve(width, height, rowBytes, x, y);
        write_half(texels, width, height, bytes.data() + at, rowBytes);
    }
};

int PvSystem::plan(Gpu& gpu, ProbeGpu& probes, World& world, const PvSet& set, const std::vector<Vec3>& eyes,
                   int presetBlocks, bool asItIs) {
    gpu::Device& device = gpu.device();
    const int preset = probe_volume_pool_limit(presetBlocks);
    if (!set.volumes.empty() && cap_ != 0 && (set.bake != capBake_ || preset != capLimit_))
        cap_ = 0;  // another bake, or other settings: what was refused is asked for again
    if (set.volumes.empty() || cap_ < 0 || !probes.ready(gpu) || probes.rgba8() || !probes.pv_ready()) {
        release(device);
        return 0;
    }
    bake_ = set.bake;
    presetLimit_ = preset;
    const int limit = cap_ > 0 ? std::min(preset, cap_) : preset;
    if (set.serial != serial_ || &world != world_ || world.scene_generation() != sceneGeneration_ || limit != limit_) {
        release(device);
        serial_ = set.serial;
        world_ = &world;
        sceneGeneration_ = world.scene_generation();
        limit_ = limit;
        volumes_ = set.volumes;
        liveVolumes_ = set.live;
        settle_ = set.settle;
        bounce_.assign(volumes_.size(), 1.0f);
        std::uint64_t total = 0;
        for (std::size_t i = 0; i < volumes_.size(); ++i) {
            const ProbeVolumeData& v = *volumes_[i];
            total += v.probe_count();
            for (const ProbeChunkInfo& c : v.chunks) total += v.probe_count() == 0 ? c.probes : 0;
            hours_ = hours_ || (!liveVolumes_[i] && v.sets() > 1);
        }
        const int pool = probe_volume_pool_size(total, limit);
        if (set.file && set.file->probesStreamed)
            reset_chunks(set.file->probesFile, pool);
        else
            residency_.reset(volumes_, pool, liveVolumes_);
        filling_ = true;
        filled_.assign(std::size_t(pool), 0);
        dirty_.assign(std::size_t(pool), 0);
        params_.assign(volumes_.size(), {});
        liveSlots_.assign(std::size_t(pool), LiveSlot{});
        queue_.reset(pool);
    }
    if (!asItIs || !mainPlanned_) lastEyes_.assign(eyes.begin(), eyes.end());
    mainPlanned_ = mainPlanned_ || !asItIs;
    for (std::size_t i = 0; i < bounce_.size() && i < set.bounce.size(); ++i) bounce_[i] = set.bounce[i];
    if (filling_) stream(world);  // a streamed set's first reads start with the frame that finds it
    plan_residency();
    active_ = true;
    return probe_volume_atlas_height(residency_.pool());
}

void PvSystem::plan_residency() {
    if (captureEye_.empty()) {
        residency_.plan(lastEyes_);
    } else {
        std::vector<Vec3> eyes = lastEyes_;
        eyes.insert(eyes.end(), captureEye_.begin(), captureEye_.end());
        residency_.plan(eyes);
    }
}

bool PvSystem::ensure_images(gpu::Device& device) {
    const int height = probe_volume_source_height(residency_.pool(), hours_) + int(kMaxProbeVolumes);
    if (source_.id && sourceHeight_ == height) return true;
    gpu::ImageDesc d{};
    d.usage.copyDst = true;
    d.width = kPvSourceWidth;
    d.height = height;
    d.pixelFormat = gpu::PixelFormat::Rgba16F;
    d.label = "probe-volume-source";
    source_ = device.make_image(d);
    sourceHeight_ = height;
    if (source_.id && device.state(source_) == gpu::ResourceState::Valid) {
        gpu::ViewDesc vd{};
        vd.texture.image = source_;
        vd.label = "probe-volume-source";
        sourceView_ = device.make_view(vd);
    }
    if (sourceView_.id && device.state(sourceView_) == gpu::ResourceState::Valid) return true;
    release_gpu(device);
    refused();
    return false;
}

int PvSystem::source_height() const {
    return probe_volume_source_height(residency_.pool(), hours_) + int(kMaxProbeVolumes);
}

void PvSystem::changed(const PvChanges& changes) {
    if (changes.everywhere) {
        queue_.changed_everywhere();
        return;
    }
    for (const auto& [lo, hi] : changes.boxes) queue_.changed(lo, hi);
}

void PvSystem::pick(const std::vector<PvEye>& eyes, int budget, std::vector<PvCaptureJob>& out) {
    out.clear();
    if (!capturing() || budget <= 0) return;
    residency_.urgent(urgent_);
    queue_.pick(eyes, urgent_, budget, picks_);
    for (const PvPick& p : picks_) {
        const LiveSlot& s = liveSlots_[std::size_t(p.slot)];
        if (s.part < 0) continue;
        const ProbeVolumeData& v = residency_.data(s.part);
        PvCaptureJob job;
        job.slot = p.slot;
        job.part = s.part;
        job.volume = s.volume;
        job.probe = s.probe;
        job.replace = p.replace;
        job.at = queue_.at(p.slot);
        job.offset = s.probe < v.offsets.size() ? v.offsets[s.probe] : Vec3{};
        out.push_back(job);
    }
}

void PvSystem::captured(const PvCaptureJob& job) {
    if (!active_ || job.slot < 0 || std::size_t(job.slot) >= liveSlots_.size()) return;
    const LiveSlot& s = liveSlots_[std::size_t(job.slot)];
    if (s.part != job.part || s.probe != job.probe || residency_.slot_of(s.part, s.probe) != job.slot) return;
    if (!residency_.captured(s.part, s.probe)) return;
    filled_[std::size_t(job.slot)] = 1;
    dirty_[std::size_t(job.slot)] = 2;
    queue_.done(job.slot);
}

// A block given to a probe of a live volume is not uploaded: it waits for its capture. A block that changed hands leaves
// the queue.
void PvSystem::queue_captures() {
    std::size_t kept = 0;
    bool any = false;
    for (const PvResidency::Upload& u : uploads_) {
        LiveSlot& s = liveSlots_[std::size_t(u.slot)];
        if (!residency_.live(u.part)) {
            if (s.part >= 0) queue_.drop(u.slot);
            s = LiveSlot{};
            uploads_[kept++] = u;
            continue;
        }
        s = LiveSlot{u.part, u.volume, u.probe};
        filled_[std::size_t(u.slot)] = 0;
        dirty_[std::size_t(u.slot)] = 0;
        queue_.put(u.slot, residency_.data(u.part).position(u.probe), settle_[std::size_t(u.volume)]);
    }
    uploads_.resize(kept);
    for (std::uint8_t live : liveVolumes_) any = any || live != 0;
    if (!any) return;
    for (std::size_t slot = 0; slot < liveSlots_.size(); ++slot) {
        LiveSlot& s = liveSlots_[slot];
        if (s.part < 0 || residency_.slot_of(s.part, s.probe) == int(slot)) continue;
        queue_.drop(int(slot));  // evicted, or its chunk left
        s = LiveSlot{};
        filled_[slot] = 0;
        dirty_[slot] = 0;
    }
}

void PvSystem::update(Gpu& gpu, ProbeGpu& probes, World& world, gpu::View atlasTarget, std::uint64_t atlasGeneration,
                      gpu::View captured, int* drawCalls) {
    if (!active_) return;
    gpu::Device& device = gpu.device();
    if (!ensure_images(device)) {
        active_ = false;
        return;
    }
    const int pool = residency_.pool();
    const int regionRows = probe_volume_source_height(pool, false);
    const int paramBase = sourceHeight_ - int(kMaxProbeVolumes);
    if (atlasGeneration !=
        atlasGeneration_) {  // the atlas is new and empty: every block is drawn again from the source
        atlasGeneration_ = atlasGeneration;
        for (std::size_t slot = 0; slot < dirty_.size(); ++slot) dirty_[slot] = filled_[slot] ? 2 : 0;
    }

    // A frame that is over gives back a staging buffer bigger than a bounded one needs.
    if (stagingFrame_ != gpu.frame()) {
        for (Staging& s : staging_) {
            if (s.capacity <= kPvStagingKeep) continue;
            device.destroy_buffer(s.buffer);
            s = {};
        }
        if (bytes_.capacity() > kPvStagingKeep) std::vector<std::uint8_t>().swap(bytes_);
    }
    bytes_.clear();
    copies_.clear();
    PvBatch batch{bytes_, copies_};
    uploads_.clear();
    // The first frame of a set takes the coarse level of everything, so no surface goes without light, and a chunk that
    // comes in later has its coarse level at once too (up to a quarter of the pool a frame, what the coarse level takes at
    // most); the fine one and every later change are spread out. A capture by command takes all at once (complete()).
    const int coarse = filling_ ? std::numeric_limits<int>::max() : residency_.pool() / 4;
    residency_.step(everyUpload_ ? std::numeric_limits<int>::max() : kPvUploadsPerFrame, uploads_, coarse);
    filling_ = false;
    everyUpload_ = false;
    queue_captures();
    write_blocks(batch);
    lastUploads_ = int(uploads_.size());

    // The hour and the sky of each volume: a row of the source. Compared as the half floats it holds, so what a row says is
    // a function of the present values alone, and a change too small to store costs nothing.
    reads_ = probe_volume_reads(world, volumes_, &skies_);
    for (std::size_t i = 0; i < volumes_.size() && i < std::size_t(kMaxProbeVolumes); ++i) {
        const ProbeVolumeData& v = *volumes_[i];
        const ProbeVolumeRead& read = reads_[i];
        std::array<float, kParamTexels * 4> row{};  // all zero for a live volume: a capture is the light as it is
        const std::size_t last = std::min(v.sets() - 1, std::size_t(kGiBlockH));
        const bool baked = !liveVolumes_[i];
        row[0] = baked ? float(std::min(read.hours.first, last)) : 0.0f;
        row[1] = baked ? float(std::min(read.hours.second, last)) : 0.0f;
        row[2] = baked ? read.hours.t : 0.0f;
        row[3] = baked && v.skySeparate ? 1.0f : 0.0f;
        if (baked && v.skySeparate) {
            for (std::size_t k = 0; k < 9; ++k)
                for (std::size_t j = 0; j < 9; ++j)
                    for (std::size_t c = 0; c < 3; ++c) row[4 * (1 + k * 9 + j) + c] = read.sky.m[k][j][c];
        }
        std::array<std::uint16_t, kParamTexels * 4> half{};
        for (std::size_t n = 0; n < row.size(); ++n) half[n] = half_of(row[n]);
        if (std::equal(half.begin(), half.end(), params_[i].begin(), params_[i].end())) continue;
        params_[i].assign(half.begin(), half.end());
        batch.add(row.data(), kParamTexels, 1, kParamRowBytes, 0, paramBase + int(i));
        for (int slot : residency_.slots(int(i)))
            if (filled_[std::size_t(slot)] && dirty_[std::size_t(slot)] == 0) dirty_[std::size_t(slot)] = 1;
    }

    if (!batch.copies.empty()) {
        gpu.begin_transient_writes();
        if (stagingFrame_ != gpu.frame()) {
            stagingFrame_ = gpu.frame();
            stagingUsed_ = 0;
        }
        if (stagingUsed_ >= staging_.size()) staging_.emplace_back();
        Staging& stage = staging_[stagingUsed_++];
        if (!stage.buffer.id || stage.capacity < batch.bytes.size()) {
            if (stage.buffer.id) device.destroy_buffer(stage.buffer);
            std::size_t capacity = 64 * 1024;
            while (capacity < batch.bytes.size()) capacity *= 2;
            gpu::BufferDesc bd{};
            bd.size = capacity;
            bd.usage.stagingBuffer = true;
            bd.usage.writeTransient = true;
            bd.usage.copySrc = true;
            bd.label = "probe-volume-staging";
            stage.buffer = device.make_buffer(bd);
            stage.capacity = capacity;
        }
        gpu::CommandList& cmd = gpu.commands();
        gpu::BufferWrite write;
        write.data = {batch.bytes.data(), batch.bytes.size()};
        write.buffer = stage.buffer;
        cmd.write_buffer(write);
        for (const PvCopy& c : batch.copies) {
            gpu::BufferImageCopy copy;
            copy.src = stage.buffer;
            copy.srcOffset = c.offset;
            copy.bytesPerRow = c.bytesPerRow;
            copy.bytesPerSlice = c.bytesPerRow * c.height;
            copy.dst.image = source_;
            copy.dst.x = c.x;
            copy.dst.y = c.y;
            copy.size.width = c.width;
            copy.size.height = c.height;
            copy.size.numSlices = 1;
            cmd.copy_buffer_to_image(copy);
        }
        gpu.note_work();
    }

    // The resolve: whole blocks after an upload, the SH row alone after a change of the hour or the sky. Blocks side by side
    // in a row of the atlas are one rectangle.
    rects_.clear();
    liveRects_.clear();
    int previous = -2;
    std::uint8_t previousKind = 0;
    for (int slot = 0; slot < pool; ++slot) {
        std::uint8_t kind = dirty_[std::size_t(slot)];
        if (kind == 0) continue;
        dirty_[std::size_t(slot)] = 0;
        const bool live = liveSlots_[std::size_t(slot)].part >= 0;
        std::vector<PvRect>& into = live ? liveRects_ : rects_;
        if (live) kind = std::uint8_t(kind + 2);  // blocks of the two images are not one rectangle
        if (slot == previous + 1 && kind == previousKind && (kPvFirstBlock + slot) % kGiBlocksPerRow != 0) {
            into.back().width += kGiBlockW;
        } else {
            PvRect r;
            r.atlas = gi_block_origin(kPvFirstBlock + slot);
            r.source = probe_volume_source_origin(slot, pool, false);
            r.width = kGiBlockW;
            r.height = kind == 2 || kind == 4 ? kGiBlockH : 1;
            if (r.height == 1) {
                r.atlas.y += kGiBlockH - 1;
                r.source.y += kGiBlockH - 1;
            }
            into.push_back(r);
        }
        previous = slot;
        previousKind = kind;
    }
    lastResolved_ = int(rects_.size() + liveRects_.size());
    if (!rects_.empty()) probes.pv_resolve(gpu, atlasTarget, sourceView_, rects_, regionRows, paramBase, drawCalls);
    // The captured image's parameter rows stay as it was made, zero: its blocks are the light as it is.
    if (!liveRects_.empty())
        probes.pv_resolve(gpu, atlasTarget, captured, liveRects_, regionRows, paramBase, drawCalls);

    build_tables();
}

// The blocks of this frame's uploads into the staging bytes. Slots side by side in a row of the source are one copy. Their
// places are laid out first; the texels are then made on the job system's threads, each block in its own bytes.
void PvSystem::write_blocks(PvBatch& batch) {
    const int pool = residency_.pool();
    struct Place {
        std::size_t at = 0, hourAt = 0;
        int rowBytes = 0;
        bool hours = false;
    };
    std::vector<Place> places(uploads_.size());
    auto with_hours = [&](std::size_t i) { return hours_ && residency_.data(uploads_[i].part).sets() > 1; };
    for (std::size_t first = 0, end = 0; first < uploads_.size(); first = end) {
        const GiTexel at = probe_volume_source_origin(uploads_[first].slot, pool, false);
        const bool hours = with_hours(first);
        for (end = first + 1; end < uploads_.size() && with_hours(end) == hours; ++end) {
            const GiTexel next = probe_volume_source_origin(uploads_[end].slot, pool, false);
            if (next.y != at.y || next.x != at.x + int(end - first) * kGiBlockW) break;
        }
        const int width = int(end - first) * kGiBlockW;
        const int rowBytes = (width * kBytesPerTexel + 255) / 256 * 256;
        const std::size_t first_at = batch.reserve(width, kGiBlockH, rowBytes, at.x, at.y);
        std::size_t more = 0;
        if (hours) {
            const GiTexel to = probe_volume_source_origin(uploads_[first].slot, pool, true);
            more = batch.reserve(width, kGiBlockH, rowBytes, to.x, to.y);
        }
        for (std::size_t i = first; i < end; ++i) {
            const std::size_t x = (i - first) * std::size_t(kGiBlockW * kBytesPerTexel);
            places[i] = {first_at + x, more + x, rowBytes, hours};
        }
    }
    rjobs::run("render.probe_blocks", rjobs::split(uploads_.size(), 64, 128), [&](const jobs::Chunk& chunk) {
        std::array<float, kPvBlockFloats> block{};
        for (std::size_t i = chunk.begin; i < chunk.end; ++i) {
            const PvResidency::Upload& u = uploads_[i];
            const ProbeVolumeData& v = residency_.data(u.part);
            const Place& p = places[i];
            probe_volume_block(v, u.probe, block.data());
            block[4 * ((kGiBlockH - 1) * kGiBlockW + 9) + 3] = float(u.volume + 1);  // the meta texel: whose parameters
            write_half(block.data(), kGiBlockW, kGiBlockH, batch.bytes.data() + p.at, p.rowBytes);
            if (p.hours) {
                probe_volume_hour_block(v, u.probe, block.data());
                write_half(block.data(), kGiBlockW, kGiBlockH, batch.bytes.data() + p.hourAt, p.rowBytes);
            }
        }
    });
    for (const PvResidency::Upload& u : uploads_) {
        filled_[std::size_t(u.slot)] = 1;
        dirty_[std::size_t(u.slot)] = 2;
    }
}

// The table of every volume whose shown bricks changed, each on its own.
void PvSystem::build_tables() {
    tables_.resize(volumes_.size());
    shapes_.resize(volumes_.size());
    built_.resize(volumes_.size(), 0);
    std::vector<std::size_t> stale;
    for (std::size_t i = 0; i < volumes_.size(); ++i) {
        if (built_[i] == residency_.version(int(i))) continue;
        built_[i] = residency_.version(int(i));
        stale.push_back(i);
    }
    rjobs::run("render.probe_tables", rjobs::split(stale.size(), 1, 2), [&](const jobs::Chunk& chunk) {
        for (std::size_t n = chunk.begin; n < chunk.end; ++n) {
            const std::size_t i = stale[n];
            tables_[i] = build_probe_table(residency_.shown(int(i)), volumes_[i]->maxLevel);
            // Inside out when nothing of the volume is in (a streamed one with every chunk out).
            shapes_[i] = {Vec3{1, 1, 1}, Vec3{}, volumes_[i]->minSpacing, volumes_[i]->maxDistance};
            residency_.bounds(int(i), shapes_[i].lo, shapes_[i].hi);
        }
    });
}

int PvSystem::view_region(const Vec3& eye, double originX, double originY, double originZ, bool capture,
                          std::vector<float>& out) const {
    if (!active_) return 0;
    const Vec3 baked{float(double(eye.x) + originX), float(double(eye.y) + originY), float(double(eye.z) + originZ)};
    std::array<std::pair<float, std::size_t>, kMaxProbeVolumes> found{};  // (distance, volume): no allocation a view
    std::size_t foundCount = 0;
    for (std::size_t i = 0; i < tables_.size() && i < shapes_.size() && i < reads_.size() && i < found.size(); ++i) {
        if (tables_[i].empty() || !reads_[i].enabled) continue;
        const Shape& v = shapes_[i];
        float distance = 0.0f;
        if (v.lo.x <= v.hi.x) {
            const float dx = std::max({v.lo.x - baked.x, baked.x - v.hi.x, 0.0f});
            const float dy = std::max({v.lo.y - baked.y, baked.y - v.hi.y, 0.0f});
            const float dz = std::max({v.lo.z - baked.z, baked.z - v.hi.z, 0.0f});
            distance = dx * dx + dy * dy + dz * dz;
        }
        found[foundCount++] = {distance, i};
    }
    std::sort(found.begin(), found.begin() + std::ptrdiff_t(foundCount));
    const std::span picks(found.data(), std::min(foundCount, std::size_t(kPvMaxViewVolumes)));
    // In the order of the volumes: of two bricks as fine at a point, the first volume's counts first (probe_light_at).
    std::sort(picks.begin(), picks.end(), [](const auto& a, const auto& b) { return a.second < b.second; });
    const std::size_t headers = picks.size() * std::size_t(kPvVolumeTexels);
    std::size_t table = headers;  // texels from the start of the region
    const double origin[3] = {originX, originY, originZ};
    for (const auto& [distance, i] : picks) {
        const Shape& v = shapes_[i];
        const PvTable& t = tables_[i];
        for (std::size_t a = 0; a < 3; ++a)
            out.push_back(float((double(t.origin[a]) + double(kProbeLatticeShift)) * double(v.minSpacing) - origin[a]));
        out.push_back(v.minSpacing);
        for (std::size_t a = 0; a < 3; ++a) out.push_back(float(t.dims[a]));
        out.push_back(float(t.rootLevel));
        out.push_back(float(table));
        out.push_back(v.maxDistance);
        out.push_back(reads_[i].intensity * (capture ? bounce_[i] : 1.0f));
        out.push_back(0.0f);
        // The box of its bricks, where the fog's march samples it; inside out (no sample) for a volume without one.
        const bool boxed = v.lo.x <= v.hi.x;
        const float lo[3] = {v.lo.x, v.lo.y, v.lo.z}, hi[3] = {v.hi.x, v.hi.y, v.hi.z};
        for (std::size_t a = 0; a < 3; ++a) out.push_back(boxed ? float(double(lo[a]) - origin[a]) : 1.0f);
        out.push_back(0.0f);
        for (std::size_t a = 0; a < 3; ++a) out.push_back(boxed ? float(double(hi[a]) - origin[a]) : 0.0f);
        out.push_back(0.0f);
        table += t.texels.size() / 4;
    }
    for (const auto& [distance, i] : picks) out.insert(out.end(), tables_[i].texels.begin(), tables_[i].texels.end());
    return int(picks.size());
}

void PvSystem::reset_chunks(const std::string& probesFile, int pool) {
    residency_.reset_streamed(int(volumes_.size()), pool);
    coarseLevel_ = probe_coarse_level(volumes_, pool);
    file_ = probesFile;
    if (!io_) io_ = std::make_unique<IoQueue>(nullptr, LoadTrace::kNoOwner);
    for (std::size_t i = 0; i < volumes_.size(); ++i) {
        const ProbeVolumeData& v = *volumes_[i];
        if (v.probe_count() > 0) {  // bricks of no world cell: whole, as in a scene that is not streamed
            residency_.add_whole(int(i), v, coarseLevel_, liveVolumes_[i] != 0);
            continue;
        }
        const auto header = std::make_shared<const ProbeVolumeData>(v);
        for (const ProbeChunkInfo& info : v.chunks) {
            Chunk c;
            c.volume = int(i);
            c.info = info;
            c.header = header;
            c.centre = Vec3{float(v.cellOriginX + (double(info.cell[0]) + 0.5) * v.cellSize), 0.0f,
                            float(v.cellOriginZ + (double(info.cell[1]) + 0.5) * v.cellSize)};
            chunks_.push_back(std::move(c));
        }
    }
}

void PvSystem::drop_chunks() {
    if (io_) io_->cancel_all();
    chunks_.clear();
    file_.clear();
    cellsVersion_ = 0;
}

void PvSystem::set_cells(const WorldCellSet* cells, bool exact) {
    exact_ = exact;
    hasCells_ = cells != nullptr;
    if (cells && cells->version != cells_.version) cells_ = *cells;
}

void PvSystem::want_chunks() {
    const std::uint64_t version = hasCells_ ? cells_.version : 0;
    if (version != cellsVersion_ || version == 0) {
        cellsVersion_ = version;
        for (Chunk& c : chunks_) c.wanted = !hasCells_ || cells_.wanted(c.info.cell[0], c.info.cell[1]);
    }
    for (Chunk& c : chunks_) {
        if (c.wanted) continue;
        if (c.state == Chunk::State::Reading) io_->cancel(c.ticket);  // the cell left before its chunk was in
        if (c.state == Chunk::State::In) residency_.remove_part(c.part);
        c.state = Chunk::State::Out;  // a failed one is tried again when its cell comes back
        c.part = -1;
    }
}

void PvSystem::submit_chunk(Chunk& c) {
    auto read = [file = file_, offset = c.info.offset, size = c.info.size]() -> Result<IoFile> {
        auto bytes = fs::read_range(file, offset, size);
        if (!bytes) return bytes.error();
        return IoFile{file, fs::FileView(std::move(*bytes))};
    };
    auto decode = [header = c.header, info = c.info, file = file_, coarse = coarseLevel_](IoFile& f) -> IoResult {
        IoResult r;
        auto data = decode_probe_chunk(*header, info, f.view.data(), f.view.size(), file);
        if (!data) {
            r.error = data.error().message;
            r.hint = data.error().hint;
            return r;
        }
        r.ok = true;
        r.bytes = f.view.size();
        r.value = prepare_probe_part(std::move(*data), coarse);
        return r;
    };
    c.ticket = io_->submit(std::move(read), std::move(decode));
    c.state = Chunk::State::Reading;
}

void PvSystem::take_chunk(Chunk& c) {
    IoResult result = io_->take(c.ticket);
    if (!result.ok || !result.value) {
        c.state = Chunk::State::Failed;
        FA_WARN(
            "render",
            "{}: the chunk of cell {},{} of volume '{}' could not be read: {} The cell is lit without its probes. {}",
            file_, c.info.cell[0], c.info.cell[1], c.header->id, result.error,
            result.hint.empty() ? "Bake the lightmap again (lightmap.bake)." : result.hint);
        return;
    }
    const std::shared_ptr<PvPart> part = std::static_pointer_cast<PvPart>(result.value);
    c.part = residency_.add_part(c.volume, &part->data, std::move(part->cells), std::move(part->sight), part,
                                 liveVolumes_[std::size_t(c.volume)] != 0);
    c.state = Chunk::State::In;
}

void PvSystem::stream(const World& world) {
    if (chunks_.empty()) return;
    if (&world != world_ || world.scene_generation() != sceneGeneration_) {
        drop_chunks();  // another scene: the next plan() starts over
        return;
    }
    want_chunks();
    // What the jobs have read, in the order of the chunks. Without job threads take() reads here, one chunk a frame. An
    // exact run takes the same count whether or not they are done, with or without threads: take() waits or reads here.
    const bool poll = !exact_ && io_->threaded();
    const int most = exact_ || io_->threaded() ? kPvChunksPerFrame : 1;
    int reading = 0, taken = 0;
    for (Chunk& c : chunks_) {
        if (c.state != Chunk::State::Reading) continue;
        if (taken < most && (!poll || io_->ready(c.ticket))) {
            take_chunk(c);
            ++taken;
        } else {
            ++reading;
        }
    }
    // The next reads, the cells nearest to the eyes first.
    while (reading < kPvReadsInFlight) {
        Chunk* next = nullptr;
        float best = 0.0f;
        for (Chunk& c : chunks_) {
            if (!c.wanted || c.state != Chunk::State::Out) continue;
            float d = lastEyes_.empty() ? 0.0f : std::numeric_limits<float>::max();
            for (const Vec3& e : lastEyes_) {
                const float dx = e.x - c.centre.x, dz = e.z - c.centre.z;
                d = std::min(d, dx * dx + dz * dz);
            }
            if (!next || d < best) {
                next = &c;
                best = d;
            }
        }
        if (!next) break;
        submit_chunk(*next);
        ++reading;
    }
}

int PvSystem::complete() {
    if (!active_) return 0;
    int missing = 0;
    if (!chunks_.empty()) {
        want_chunks();
        for (Chunk& c : chunks_) {
            if (!c.wanted || (c.state != Chunk::State::Out && c.state != Chunk::State::Reading)) continue;
            if (c.state == Chunk::State::Out) submit_chunk(c);
            take_chunk(c);
            ++missing;
        }
    }
    plan_residency();
    if (missing > 0 || !residency_.settled()) {
        everyUpload_ = true;
        ++missing;
    }
    return missing;
}

bool PvSystem::ready(const World& world, bool drawn) const {
    if (!active_ || &world != world_ || world.scene_generation() != sceneGeneration_) return true;
    for (const Chunk& c : chunks_)
        if (c.wanted && (c.state == Chunk::State::Out || c.state == Chunk::State::Reading)) return false;
    if (!chunks_.empty() && hasCells_ && cells_.version != cellsVersion_) return false;
    return !drawn || (residency_.settled() && queue_.fresh() == 0);
}

bool PvSystem::smallest() const { return residency_.pool() <= kPvPoolStep; }

void PvSystem::refused() {
    const int pool = residency_.pool();
    cap_ = pool > kPvPoolStep ? std::max(kPvPoolStep, pool / 2) : -1;
    capBake_ = bake_;
    capLimit_ = presetLimit_;
    if (cap_ > 0)
        FA_WARN(
            "render",
            "The GPU could not make the images for {} probe volume blocks: trying {}, so the far parts keep coarser "
            "probes. Hint: lower probeVolumeBlocks of the graphics preset, or bake with a larger minSpacing",
            pool, cap_);
    else
        FA_ERROR("render",
                 "The GPU could not make the images for {} probe volume blocks: the ProbeVolumes of the scene light no "
                 "pixel. Hint: lower the graphics preset, or bake with a larger minSpacing",
                 pool);
}

PvCounters PvSystem::counters() const {
    PvCounters c;
    if (!active_) return c;
    c.pool = residency_.pool();
    c.used = residency_.used();
    c.uploads = lastUploads_;
    c.resolved = lastResolved_;
    for (const PvTable& t : tables_) c.bricks += t.bricks;
    for (const ProbeVolumeData* v : volumes_) {
        if (v->chunks.empty()) c.wanted += v->probe_count();
        for (const ProbeChunkInfo& chunk : v->chunks) c.wanted += chunk.probes;
    }
    c.bytes = source_.id ? std::uint64_t(kPvSourceWidth) * std::uint64_t(sourceHeight_) * 8u : 0u;
    c.settled = residency_.settled() && queue_.pending() == 0;
    for (const LiveSlot& s : liveSlots_) c.captureBlocks += s.part >= 0 ? 1 : 0;
    c.captureFresh = queue_.fresh();
    c.capturePending = queue_.pending();
    c.captures = queue_.captures();
    c.chunks = int(chunks_.size());
    for (const Chunk& k : chunks_) {
        c.chunksIn += k.state == Chunk::State::In ? 1 : 0;
        c.pending += k.wanted && (k.state == Chunk::State::Out || k.state == Chunk::State::Reading) ? 1 : 0;
        c.failed += k.wanted && k.state == Chunk::State::Failed ? 1 : 0;
    }
    c.queued = io_ ? int(io_->queued()) : 0;
    return c;
}

void PvSystem::release_gpu(gpu::Device& device) {
    if (sourceView_.id) device.destroy_view(sourceView_);
    if (source_.id) device.destroy_image(source_);
    sourceView_ = {};
    source_ = {};
    sourceHeight_ = 0;
    for (Staging& s : staging_)
        if (s.buffer.id) device.destroy_buffer(s.buffer);
    staging_.clear();
    stagingUsed_ = 0;
}

void PvSystem::release(gpu::Device& device) {
    release_gpu(device);
    drop_chunks();
    residency_.clear();
    volumes_.clear();
    liveVolumes_.clear();
    settle_.clear();
    bounce_.clear();
    liveSlots_.clear();
    queue_.reset(0);
    serial_ = 0;
    world_ = nullptr;
    sceneGeneration_ = 0;
    limit_ = 0;
    active_ = false;
    mainPlanned_ = false;
    hours_ = false;
    reads_.clear();
    skies_ = ProbeSkyCache{};
    filled_.clear();
    dirty_.clear();
    params_.clear();
    tables_.clear();
    shapes_.clear();
    built_.clear();
    lastUploads_ = lastResolved_ = 0;
}

bool ProbeGpu::pv_ready() {
    if (pvState_ != 0) return pvState_ > 0;
    if (state_ <= 0 || !gpu_) return false;  // ready(gpu) first, and it said why when it failed
    gpu::Device& device = gpu_->device();
    const int at = int(Prog::PvResolve);
    bool ok = format_ == gpu::PixelFormat::Rgba16F;
    if (ok) {
        shaders_[at] =
            make_shader(device, gpu::generated_shader_desc(device, probe_pv_resolve_shader_desc), "probe_pv_resolve");
        ok = device.state(shaders_[at]) == gpu::ResourceState::Valid;
    }
    if (ok) {
        gpu::PipelineDesc d{};
        d.shader = shaders_[at];
        d.layout.attrs[ATTR_probe_face_pos].format = gpu::VertexFormat::Float2;
        d.depth.compare = gpu::CompareFunc::Always;
        d.depth.writeEnabled = false;
        d.depth.pixelFormat = gpu::PixelFormat::None;
        d.colorCount = 1;
        d.colors[0].pixelFormat = format_;
        d.sampleCount = 1;
        d.faceWinding = gpu::FaceWinding::Ccw;
        d.label = "probe-volume";
        pipelines_[at] = device.make_pipeline(d);
        ok = device.state(pipelines_[at]) == gpu::ResourceState::Valid;
    }
    pvState_ = ok ? 1 : -1;
    if (!ok)
        FA_ERROR("render",
                 "The ProbeVolumes cannot be drawn: the program that resolves their probes failed to compile "
                 "for this graphics backend (see the sokol log lines above). Hint: update the graphics driver");
    return ok;
}

void ProbeGpu::pv_resolve(Gpu& gpu, gpu::View atlasTarget, gpu::View source, const std::vector<PvRect>& rects,
                          int hourRows, int paramRow, int* drawCalls) {
    if (!atlasTarget.id || !source.id || pvState_ != 1 || rects.empty()) return;
    gpu::PassDesc pd;
    pd.label = "probe-volumes";
    pd.color = atlasTarget;
    pd.format = gpu::TargetFormat{format_, gpu::PixelFormat::None, 1};
    pd.colorLoad = gpu::LoadAction::Load;  // the rest of the atlas stays
    pd.colorStore = gpu::StoreAction::Store;
    gpu::CommandList& cmd = gpu.commands();
    cmd.begin_pass(pd);
    cmd.set_pipeline(pipelines_[int(Prog::PvResolve)]);
    gpu::Bindings b{};
    b.vertexBuffers[0] = gpu.fullscreen_triangle();
    b.views[VIEW_probe_probe_tex] = source;
    b.samplers[SMP_probe_probe_smp] = sampler_;
    cmd.set_bindings(b);
    for (const PvRect& r : rects) {
        // The rectangle in MEMORY rows: OpenGL counts its window from the bottom (see pass_rect).
        cmd.set_viewport(r.atlas.x, r.atlas.y, r.width, r.height, !isGl_);
        cmd.set_scissor(r.atlas.x, r.atlas.y, r.width, r.height, !isGl_);
        probe_probe_pv_params_t u{};
        u.dst[0] = float(r.atlas.x);
        u.dst[1] = float(r.atlas.y);
        u.dst[2] = float(hourRows);
        u.src[0] = float(r.source.x);
        u.src[1] = float(r.source.y);
        u.src[2] = float(paramRow);
        cmd.set_uniforms(UB_probe_probe_pv_params, gpu::Range{&u, sizeof(u)});
        cmd.draw(0, 3, 1);
        if (drawCalls) ++*drawCalls;
    }
    cmd.end_pass();
}

}  // namespace fa::render
