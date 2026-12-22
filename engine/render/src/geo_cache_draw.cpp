#include "geo_cache_draw.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>

#include "fa/core/fs.h"

namespace fa::render {

namespace {

constexpr int kAhead = 4;  // frames asked from the workers ahead of the one on screen
// Builds another world may go without drawing before its instances are freed (an editor preview, a capture).
constexpr std::uint64_t kForeignGraceBuilds = 600;
// A longer step between two drawn frames is a jump, not motion: the velocities say nothing about it.
constexpr double kMaxMotionSeconds = 0.25;

// The linear part of a frame's transform. `cofactor` takes normals: det times the inverse transpose, so it keeps them
// across the surface under a shear or a mirror once it is multiplied by the sign of det.
struct Linear {
    Vec3 x, y, z;           // columns
    Vec3 cx, cy, cz;        // columns of the cofactor matrix, with det's sign
    bool mirrored = false;  // det < 0: the triangles turn over

    explicit Linear(const Mat4& m)
        : x(m.transform_dir({1, 0, 0})), y(m.transform_dir({0, 1, 0})), z(m.transform_dir({0, 0, 1})) {
        mirrored = dot(x, cross(y, z)) < 0.0f;
        const float sign = mirrored ? -1.0f : 1.0f;
        cx = cross(y, z) * sign;
        cy = cross(z, x) * sign;
        cz = cross(x, y) * sign;
    }
    Vec3 direction(Vec3 v) const { return x * v.x + y * v.y + z * v.z; }
    Vec3 normal(Vec3 n) const {
        const Vec3 r = cx * n.x + cy * n.y + cz * n.z;
        const float l = length(r);
        return l > 0.0f ? r / l : n;  // a transform that flattens the mesh leaves no normal to compute
    }
};

bool same(const Mat4& a, const Mat4& b) { return std::memcmp(a.m, b.m, sizeof(a.m)) == 0; }

// The cache's own time that `seconds` of playback name: inside the cache, and its start when it is not a number.
double cache_time(const GeoCacheInfo& info, float seconds) {
    const double at = info.times.front() + static_cast<double>(seconds);
    if (!(at > info.times.front())) return info.times.front();
    return std::min(at, info.times.back());
}

// Area-weighted normals for a track that has none.
void face_normals(const std::vector<MeshVertex>& v, const std::vector<std::uint32_t>& idx, std::vector<Vec3>& out) {
    out.assign(v.size(), Vec3{});
    for (std::size_t i = 0; i + 2 < idx.size(); i += 3) {
        const MeshVertex &a = v[idx[i]], &b = v[idx[i + 1]], &c = v[idx[i + 2]];
        const Vec3 n = cross(Vec3{b.px - a.px, b.py - a.py, b.pz - a.pz}, Vec3{c.px - a.px, c.py - a.py, c.pz - a.pz});
        for (int k = 0; k < 3; ++k) out[idx[i + std::size_t(k)]] = out[idx[i + std::size_t(k)]] + n;
    }
}

}  // namespace

void GeoCacheMeshes::destroy_buffers(Track& k) {
    for (gpu::Buffer* b : {&k.vb, &k.ib, &k.vbStage, &k.ibStage}) {
        if (b->id) gpu_.device().destroy_buffer(*b);
        *b = {};
    }
    k.vbCap = k.ibCap = 0;
    k.stagedFrame = 0;
}

void GeoCacheMeshes::destroy(Instance& in) {
    for (const std::unique_ptr<Track>& k : in.tracks) {
        for (const std::unique_ptr<MeshAsset>& m : k->slots)
            if (release_) release_(m.get());
        destroy_buffers(*k);
        byId_.erase(k->id);
    }
    in.tracks.clear();
    in.cache.reset();
}

void GeoCacheMeshes::clear() {
    for (auto& [key, in] : instances_) destroy(in);
    instances_.clear();
    byId_.clear();
    stream_.clear();
    library_.clear();
}

// The frames of a cache no instance plays any more are of no use to anyone.
void GeoCacheMeshes::forget_unused(const std::vector<std::shared_ptr<const GeoCache>>& caches) {
    for (const std::shared_ptr<const GeoCache>& c : caches) {
        const bool used =
            std::any_of(instances_.begin(), instances_.end(), [&](const auto& kv) { return kv.second.cache == c; });
        if (!used) stream_.forget(*c);
    }
}

void GeoCacheMeshes::sweep(const World* world, std::uint64_t build) {
    std::vector<std::shared_ptr<const GeoCache>> gone;
    for (auto it = instances_.begin(); it != instances_.end();) {
        const bool drop =
            it->first.first == world ? it->second.seen != build : build - it->second.seen > kForeignGraceBuilds;
        if (!drop) {
            ++it;
            continue;
        }
        if (it->second.cache) gone.push_back(it->second.cache);
        destroy(it->second);
        it = instances_.erase(it);
    }
    forget_unused(gone);
}

void GeoCacheMeshes::reload(const std::string& path) {
    library_.forget(path);
    for (auto& [key, in] : instances_)
        if (in.path == path && in.cache) stream_.forget(*in.cache);
}

// Writes vertices_ (and indices_) into the buffers of `k`, without waiting for the GPU where the frame allows a copy.
bool GeoCacheMeshes::upload(Track& k, bool indicesChanged, std::size_t vbMost, std::size_t ibMost) {
    const std::size_t vbBytes = vertices_.size() * sizeof(MeshVertex);
    const std::size_t ibBytes = indices_.size() * sizeof(std::uint32_t);
    if (vbBytes == 0 || ibBytes == 0) return false;
    const bool canCopy = gpu_.commands().pass_state() == gpu::PassState::None;
    const std::uint64_t frameTag = gpu_.frame() + 1;
    gpu_.begin_transient_writes();
    ++uploads_;
    // A staging buffer is written once per frame: a second content in one frame goes into new buffers.
    const bool fits = k.vbStage.id && vbBytes <= k.vbCap && ibBytes <= k.ibCap && k.stagedFrame != frameTag;
    gpu::Device& device = gpu_.device();
    if (!canCopy) {
        destroy_buffers(k);
        gpu::BufferDesc d;
        d.size = vbBytes;
        d.usage.vertexBuffer = true;
        d.data = gpu::Range{vertices_.data(), vbBytes};
        d.label = "geocache-vb";
        k.vb = device.make_buffer(d);
        d = {};
        d.size = ibBytes;
        d.usage.indexBuffer = true;
        d.data = gpu::Range{indices_.data(), ibBytes};
        d.label = "geocache-ib";
        k.ib = device.make_buffer(d);
        k.vbCap = vbBytes;
        k.ibCap = ibBytes;
        return k.vb.id && k.ib.id;
    }
    if (!fits) {
        destroy_buffers(k);
        k.vbCap = (std::max(vbBytes, vbMost) + 3) & ~std::size_t(3);
        k.ibCap = (std::max(ibBytes, ibMost) + 3) & ~std::size_t(3);
        gpu::BufferDesc d;
        d.size = k.vbCap;
        d.usage.vertexBuffer = true;
        d.usage.copyDst = true;
        d.label = "geocache-vb";
        k.vb = device.make_buffer(d);
        d = {};
        d.size = k.ibCap;
        d.usage.indexBuffer = true;
        d.usage.copyDst = true;
        d.label = "geocache-ib";
        k.ib = device.make_buffer(d);
        d = {};
        d.size = k.vbCap;
        d.usage.stagingBuffer = true;
        d.usage.writeTransient = true;
        d.usage.copySrc = true;
        d.label = "geocache-vb-staging";
        k.vbStage = device.make_buffer(d);
        const bool separate = device.features().separateBufferTypes;
        d.size = k.ibCap;
        d.usage.stagingBuffer = !separate;
        d.usage.stagingIndexBuffer = separate;
        d.label = "geocache-ib-staging";
        k.ibStage = device.make_buffer(d);
        indicesChanged = true;
    }
    if (!k.vb.id || !k.ib.id || !k.vbStage.id || !k.ibStage.id) {
        destroy_buffers(k);
        return false;
    }
    gpu::CommandList& list = gpu_.commands();
    auto copy = [&](gpu::Buffer stage, gpu::Buffer dst, const void* data, std::size_t bytes) {
        gpu::BufferWrite w;
        w.buffer = stage;
        w.data = gpu::Range{data, bytes};
        list.write_buffer(w);
        gpu::BufferCopy c;
        c.src = stage;
        c.dst = dst;
        c.size = bytes;
        list.copy_buffer_to_buffer(c);
    };
    copy(k.vbStage, k.vb, vertices_.data(), vbBytes);
    if (indicesChanged) copy(k.ibStage, k.ib, indices_.data(), ibBytes);
    k.stagedFrame = frameTag;
    return true;
}

bool GeoCacheMeshes::shows(const Track& k, const GeoCache& cache, std::size_t track, const Wanted& want,
                           bool tangents) {
    const GeoCacheFrameRef& ra = cache.frame(track, want.a);
    const GeoCacheFrameRef& rb = cache.frame(track, want.b);
    return k.built && !k.stale && k.geo0 == ra.geometryChunk && k.geo1 == rb.geometryChunk &&
           k.topo == ra.topologyChunk && k.alpha == want.alpha && k.offset == want.offset &&
           same(k.transform0, ra.transform) && same(k.transform1, rb.transform) && k.tangents == tangents;
}

// Brings `k` to what `sample` shows. With wait, and the first time, the frames are read now. Otherwise nothing waits and the
// last ready frame is shown: what was asked for is built as soon as it is there, and only then is another moment asked for,
// so the picture advances however `time` moves, with the reads of one moment at most in flight per track.
void GeoCacheMeshes::build_track(Track& k, const std::shared_ptr<const GeoCache>& cache, std::size_t track,
                                 const GeometryCache& gc, const GeoCacheSample& sample, double time, bool tangents) {
    const GeoCacheInfo& info = cache->info();
    const GeoCacheTrackInfo& t = info.tracks[track];
    // Two frames of one topology blend; frames whose topology changes cannot, so the nearest one is shown.
    Wanted want{sample.frame0, sample.frame0, 0.0f, 0.0f, time};
    if (gc.interpolate && sample.frame1 != sample.frame0 && sample.alpha > 0.0f) {
        if (t.constantTopology) {
            want.b = sample.frame1;
            want.alpha = sample.alpha;
        } else if (sample.alpha > 0.5f) {
            want.a = want.b = sample.frame1;
        }
    }
    if (gc.interpolate && !t.constantTopology && t.hasVelocities)
        want.offset = static_cast<float>(time - info.times[want.a]);
    k.behind = false;
    if (!cache->frame(track, want.a).visible) {
        // Hidden twice in a row: what was asked for before is too old to come back with.
        if (!k.visible && k.pending) k.pending->superseded = true;
        k.visible = false;
        return;
    }
    if (shows(k, *cache, track, want, tangents)) {
        k.visible = true;
        if (k.pending) k.pending->superseded = true;
        return;
    }
    const auto build = [&](const Wanted& w, const GeoFrameStream::Request& a, const GeoFrameStream::Request& b) {
        const std::shared_ptr<const GeoCacheFrame> fa = stream_.frame(*cache, a);
        const std::shared_ptr<const GeoCacheFrame> fb = stream_.frame(*cache, b);
        return fa && fb && show(k, *cache, track, w, *fa, *fb, tangents);
    };
    const auto ask = [&](bool wait) {
        Pending p{want, stream_.request(cache, track, want.a, wait), {}, false};
        p.b = want.b == want.a ? p.a : stream_.request(cache, track, want.b, wait);
        return p;
    };
    if (wait_ || !k.built) {
        k.pending.reset();
        const Pending p = ask(true);
        (void)build(want, p.a, p.b);  // frames that cannot be read leave the track as it was
        return;
    }
    // Read ahead, or still kept: shown at once.
    const std::shared_ptr<const GeoCacheFrame> fa = stream_.ready(cache, track, want.a);
    const std::shared_ptr<const GeoCacheFrame> fb = want.b == want.a ? fa : stream_.ready(cache, track, want.b);
    if (fa && fb && show(k, *cache, track, want, *fa, *fb, tangents)) {
        if (k.pending) k.pending->superseded = true;
        return;
    }
    if (k.pending && k.pending->a.done() && k.pending->b.done()) {
        const Pending p = *k.pending;
        k.pending.reset();
        const bool current = p.want.a == want.a && p.want.b == want.b;
        if ((current || !p.superseded) && build(current ? want : p.want, p.a, p.b) && current) return;
    }
    if (!k.pending) {
        Pending p = ask(false);
        // Without a pool a job has run by the time it is asked for.
        if (p.a.done() && p.b.done() && build(want, p.a, p.b)) return;
        k.pending = std::move(p);
    }
    k.behind = true;
}

bool GeoCacheMeshes::show(Track& k, const GeoCache& cache, std::size_t track, const Wanted& want,
                          const GeoCacheFrame& a, const GeoCacheFrame& b, bool tangents) {
    const GeoCacheTrackInfo& t = cache.info().tracks[track];
    const GeoCacheFrameRef& ra = cache.frame(track, want.a);
    const GeoCacheFrameRef& rb = cache.frame(track, want.b);
    const float alpha = want.alpha, offset = want.offset;
    const GeoCacheFrame *fa = &a, *fb = &b;
    if (fb->positions.size() != fa->positions.size()) return false;

    const Linear la(ra.transform), lb(rb.transform);
    const std::size_t n = fa->positions.size();
    const bool hasNormals = fa->normals.size() == n && fb->normals.size() == n;
    const bool hasVelocities = fa->velocities.size() == n;
    const bool hasUvs = fa->uvs.size() == n;
    const bool hasColors = fa->colors.size() == n * 4;
    vertices_.resize(n);
    auto positions = std::make_shared<std::vector<Vec3>>(t.constantTopology ? n : 0);
    auto velocities = std::make_shared<std::vector<Vec3>>(!t.constantTopology && hasVelocities ? n : 0);
    Vec3 lo{}, hi{};
    for (std::size_t i = 0; i < n; ++i) {
        Vec3 p = ra.transform.transform_point(fa->positions[i]);
        Vec3 normal = hasNormals ? la.normal(fa->normals[i]) : Vec3{0, 0, 1};
        if (alpha > 0.0f) {
            p = p + (rb.transform.transform_point(fb->positions[i]) - p) * alpha;
            if (hasNormals) normal = normalize(normal + (lb.normal(fb->normals[i]) - normal) * alpha);
        }
        if (hasVelocities && !t.constantTopology) {
            const Vec3 v = la.direction(fa->velocities[i]);
            (*velocities)[i] = v;
            p = p + v * offset;
        }
        if (t.constantTopology) (*positions)[i] = p;
        MeshVertex& v = vertices_[i];
        v = {p.x, p.y, p.z, normal.x, normal.y, normal.z, hasUvs ? fa->uvs[i].x : 0.0f, hasUvs ? fa->uvs[i].y : 0.0f};
        if (hasColors) {
            const float* c = fa->colors.data() + i * 4;
            v.color = pack_vertex_color(c[0], c[1], c[2], c[3]);
        }
        lo = i ? min(lo, p) : p;
        hi = i ? max(hi, p) : p;
    }
    indices_ = fa->indices;
    if (la.mirrored)
        for (std::size_t i = 0; i + 2 < indices_.size(); i += 3) std::swap(indices_[i + 1], indices_[i + 2]);
    if (!hasNormals) {
        face_normals(vertices_, indices_, normals_);
        for (std::size_t i = 0; i < n; ++i) {
            const Vec3 f = length(normals_[i]) > 0.0f ? normalize(normals_[i]) : Vec3{0, 1, 0};
            vertices_[i].nx = f.x;
            vertices_[i].ny = f.y;
            vertices_[i].nz = f.z;
        }
    }
    if (tangents) {
        generate_tangents(vertices_, indices_);
    } else {
        for (MeshVertex& v : vertices_) {  // any direction across the normal: nothing reads more of it
            const Vec3 nr{v.nx, v.ny, v.nz};
            const Vec3 d = normalize(std::fabs(v.ny) < 0.9f ? cross(Vec3{0, 1, 0}, nr) : cross(Vec3{1, 0, 0}, nr));
            v.tx = d.x;
            v.ty = d.y;
            v.tz = d.z;
        }
    }
    submeshes_ = fa->submeshes;

    const bool indicesChanged =
        !k.built || k.stale || k.topo != ra.topologyChunk || k.mirrored != la.mirrored || !t.constantTopology;
    // The buffers are made for the largest frame of the track, once.
    const bool drawn = upload(k, indicesChanged, std::size_t(t.maxVertices) * sizeof(MeshVertex),
                              std::size_t(t.maxIndices) * sizeof(std::uint32_t));
    k.vertexCount = n;
    k.indexCount = indices_.size();
    k.built = true;
    k.stale = false;
    k.visible = drawn;
    k.geo0 = ra.geometryChunk;
    k.geo1 = rb.geometryChunk;
    k.topo = ra.topologyChunk;
    k.alpha = alpha;
    k.offset = offset;
    k.transform0 = ra.transform;
    k.transform1 = rb.transform;
    k.mirrored = la.mirrored;
    k.tangents = tangents;
    k.time = want.time;
    k.positions = t.constantTopology ? std::move(positions) : nullptr;
    k.velocities = velocities->empty() ? nullptr : std::move(velocities);
    k.motionSerial = 0;  // an image already written for this game frame is of the vertices before

    // A file that was reloaded may name fewer materials.
    for (std::size_t m = t.materials.size(); m < k.slots.size(); ++m)
        if (release_) release_(k.slots[m].get());
    k.slots.resize(t.materials.size());
    for (std::size_t m = 0; m < k.slots.size(); ++m) {
        if (!k.slots[m]) {
            k.slots[m] = std::make_unique<MeshAsset>();
            k.slots[m]->key = std::format("geocache:{}:{}", k.id, m);
        }
        MeshAsset& mesh = *k.slots[m];
        mesh.parts.clear();
        mesh.bmin = lo;
        mesh.bmax = hi;
        ++mesh.geometryVersion;
        if (!drawn) continue;
        for (const GeoCacheSubmesh& s : submeshes_) {
            if (s.material != m || s.count == 0) continue;
            SubMesh& part = mesh.parts.emplace_back();
            part.vb = k.vb;
            part.ib = k.ib;
            part.ibOffset = static_cast<int>(s.start * sizeof(std::uint32_t));
            part.indexCount = static_cast<int>(s.count);
            part.vertexCount = static_cast<int>(n);
            part.bmin = lo;
            part.bmax = hi;
            part.materialName = t.materials[m];
            part.hasUv = hasUvs;
            part.geoMotion = k.id;
        }
    }
    return true;
}

// Asks the workers for the frames this track is likely to show next: those ahead in the direction of play, or, when `time`
// is moved from outside, those further along the step it last took.
void GeoCacheMeshes::prefetch(Track& k, const std::shared_ptr<const GeoCache>& cache, std::size_t track,
                              const GeometryCache& gc, const GeoCacheSample& sample) {
    const auto now = static_cast<std::ptrdiff_t>(sample.frame0);
    const std::ptrdiff_t step = k.asked < 0 ? 0 : now - k.asked;
    k.asked = now;
    if (!gc.playing || gc.speed == 0.0f) {
        const auto count = static_cast<std::ptrdiff_t>(cache->info().frame_count());
        std::ptrdiff_t at = now + step;
        for (int i = 0; step != 0 && i < kAhead && at >= 0 && at < count; ++i, at += step)
            stream_.prefetch(cache, track, static_cast<std::size_t>(at));
        return;
    }
    const GeoCacheInfo& info = cache->info();
    const GeoCacheRange range = geometry_cache_range(gc, info.duration());
    const auto first = static_cast<std::ptrdiff_t>(cache->sample(info.times.front() + range.start).frame0);
    const auto last = static_cast<std::ptrdiff_t>(cache->sample(info.times.front() + range.end).frame1);
    bool forward = (gc.speed > 0.0f) != (gc.loop == GeometryCacheLoop::PingPong && gc.backwards);
    auto at = static_cast<std::ptrdiff_t>(forward ? sample.frame1 : sample.frame0);
    for (int i = 0; i < kAhead; ++i) {
        at += forward ? 1 : -1;
        if (at > last || at < first) {
            if (gc.loop == GeometryCacheLoop::Once) return;
            if (gc.loop == GeometryCacheLoop::Loop) {
                at = forward ? first : last;
            } else {
                forward = !forward;
                at = forward ? first + 1 : last - 1;
            }
        }
        if (at < first || at > last) return;
        stream_.prefetch(cache, track, static_cast<std::size_t>(at));
    }
}

void GeoCacheMeshes::update(const World& world, Entity e, const GeometryCache& gc, std::uint64_t build,
                            std::vector<GeoCacheDraw>& out) {
    if (gc.cache.empty()) return;
    std::string path = fs::normalize(gc.cache);
    if (path.empty()) path = gc.cache;
    const std::shared_ptr<const GeoCache> opened = library_.get(path);
    Instance& in = instances_[{&world, e.bits()}];
    in.seen = build;
    if (in.path != path) {
        destroy(in);
        in.path = path;
    }
    if (opened && opened != in.cache) {
        // Another cache of this path (the file changed): what is on screen stays until its frames are read.
        if (in.cache) stream_.forget(*in.cache);
        if (in.tracks.size() != opened->info().tracks.size()) destroy(in);
        in.cache = opened;
        in.tracks.resize(opened->info().tracks.size());
        for (std::unique_ptr<Track>& k : in.tracks) {
            if (!k) {
                k = std::make_unique<Track>();
                k->id = ++nextId_;
                byId_[k->id] = k.get();
            }
            k->stale = true;
            k->pending.reset();  // its frames are of the cache before
        }
    }
    if (!in.cache) return;
    const GeoCacheInfo& info = in.cache->info();
    if (info.times.empty()) return;
    const double time = cache_time(info, gc.time);
    const GeoCacheSample sample = in.cache->sample(time);
    const bool tangents = !gc.normalMap.empty() || !gc.material.empty() || !gc.materials.empty();
    for (std::size_t t = 0; t < info.tracks.size() && t < in.tracks.size(); ++t) {
        Track& k = *in.tracks[t];
        if (!gc.track.empty() && info.tracks[t].name != gc.track) {
            k.behind = false;
            continue;
        }
        if (opened) {  // a file that no longer opens keeps what is built
            build_track(k, in.cache, t, gc, sample, time, tangents);
            prefetch(k, in.cache, t, gc, sample);
        }
        if (!k.built || !k.visible) continue;
        const bool moves = info.tracks[t].constantTopology ? info.frame_count() > 1 : k.velocities != nullptr;
        for (std::size_t m = 0; m < k.slots.size() && m < info.tracks[t].materials.size(); ++m)
            if (!k.slots[m]->parts.empty()) out.push_back({k.slots[m].get(), &info.tracks[t].materials[m], moves});
    }
}

bool GeoCacheMeshes::behind() const {
    for (const auto& [key, in] : instances_)
        for (const std::unique_ptr<Track>& k : in.tracks)
            if (k->behind) return true;
    return false;
}

bool GeoCacheMeshes::bounds(const World& world, Entity e, Vec3& lo, Vec3& hi) const {
    const auto found = instances_.find({&world, e.bits()});
    if (found == instances_.end()) return false;
    bool any = false;
    for (const std::unique_ptr<Track>& k : found->second.tracks) {
        if (!k->built || !k->visible || k->slots.empty()) continue;
        const MeshAsset& mesh = *k->slots.front();  // every slot has the box of the whole track
        lo = any ? min(lo, mesh.bmin) : mesh.bmin;
        hi = any ? max(hi, mesh.bmax) : mesh.bmax;
        any = true;
    }
    return any;
}

bool GeoCacheMeshes::motion(const SubMesh& part, std::uint64_t serial, bool prevHistory) {
    const auto found = byId_.find(part.geoMotion);
    if (found == byId_.end() || !found->second->built) return false;
    Track& k = *found->second;
    if (k.serial != serial) {  // the first camera of this game frame: what was drawn becomes the frame before
        const bool next = k.serial != 0 && k.serial + 1 == serial;
        k.historyPrev = next ? k.historyCur : k.positions;
        k.historyPrevTime = next ? k.historyTime : k.time;
        k.historyCur = k.positions;
        k.historyTime = k.time;
        k.serial = serial;
    }
    if (!prevHistory) return false;
    const std::uint64_t frame = gpu_.frame() + 1;
    if (k.motionSerial == serial && k.motionFrame == frame) return k.motionMoves;
    k.motionSerial = serial;
    k.motionFrame = frame;
    k.motionMoves = false;

    const std::size_t n = k.vertexCount;
    const std::size_t width = kPrevPaletteWidth;
    const std::size_t rows = (n + width - 1) / width;
    if (rows == 0 || rows > static_cast<std::size_t>(gpu_.device().limits().maxImageSize2d)) return false;
    const double dt = k.time - k.historyPrevTime;
    const bool blends = k.positions && k.historyPrev && k.historyPrev != k.positions && k.historyPrev->size() == n &&
                        k.positions->size() == n;
    const bool drifts = k.velocities && k.velocities->size() == n && dt != 0.0 && std::fabs(dt) <= kMaxMotionSeconds;
    if (!blends && !drifts) return false;
    texels_.assign(rows * width * 4, 0.0f);
    bool moved = false;
    for (std::size_t i = 0; i < n; ++i) {
        const Vec3 d = blends ? (*k.historyPrev)[i] - (*k.positions)[i] : (*k.velocities)[i] * static_cast<float>(-dt);
        texels_[i * 4] = d.x;
        texels_[i * 4 + 1] = d.y;
        texels_[i * 4 + 2] = d.z;
        moved = moved || d.x != 0.0f || d.y != 0.0f || d.z != 0.0f;
    }
    if (!moved) return false;
    const Gpu::LightImage image = gpu_.write_palette_image(static_cast<int>(rows), texels_.data());
    k.motionView = image.view;
    k.motionMoves = true;
    for (const std::unique_ptr<MeshAsset>& mesh : k.slots)
        for (SubMesh& p : mesh->parts) {
            p.morphView = k.motionView;
            p.morphTexWidth = static_cast<int>(width);
        }
    return true;
}

GeoCacheStats GeoCacheMeshes::stats() const {
    GeoCacheStats s;
    s.instances = instances_.size();
    for (const auto& [key, in] : instances_)
        for (const std::unique_ptr<Track>& k : in.tracks) {
            s.gpuBytes += std::uint64_t(k->vbCap + k->ibCap) * (k->vbStage.id ? 2u : 1u);
            if (!k->built || !k->visible) continue;
            s.vertices += k->vertexCount;
            s.triangles += k->indexCount / 3;
        }
    s.frameBytes = stream_.bytes();
    s.peakFrameBytes = stream_.peak_bytes();
    s.reads = stream_.reads();
    s.uploads = uploads_;
    return s;
}

}  // namespace fa::render
