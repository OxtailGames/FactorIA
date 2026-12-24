// The meshes of the GeometryCache components: for every entity that plays one, the vertices of the frame of its `time` in
// buffers of their own, one MeshAsset per material slot of a track, made from the frames of geo_cache_stream.h. The track's
// transform (which may mirror or shear) is applied here, so the rest of the renderer draws them as any mesh. Main thread only.
// docs/assets/ASSETS_GEOMETRY_CACHE.md, "Playing a cache".
#pragma once

#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <set>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>

#include "fa/scene/components.h"
#include "fa/scene/geo_cache_player.h"
#include "geo_cache_stream.h"
#include "render_internal.h"

namespace fa::render {

// One material slot of one track, ready to be drawn.
struct GeoCacheDraw {
    MeshAsset* mesh = nullptr;
    const std::string* slot = nullptr;  // the slot's name in the cache
    bool moves = false;                 // its vertices can differ from the frame before's (motion vectors)
    GeoAnim* anim = nullptr;            // the track plays from the GPU: `mesh` holds its first frame
};

// What the player holds: GPU bytes are the vertex and index buffers, frame bytes the decoded frames waiting in memory.
struct GeoCacheStats {
    std::size_t instances = 0;
    std::uint64_t vertices = 0, triangles = 0;  // of what is built
    std::uint64_t gpuBytes = 0;
    std::uint64_t frameBytes = 0, peakFrameBytes = 0;
    std::uint64_t reads = 0;    // frames asked from a file
    std::uint64_t uploads = 0;  // times a track's vertices were written to the GPU
    // Tracks whose frames are all on the GPU (GeometryCache.playback), each held once however many entities play it, and
    // the ones kept for a while after the last of them stopped.
    std::size_t vertexAnimations = 0;
    std::size_t loadingAnimations = 0;       // tracks on their way there: they stream meanwhile
    std::uint64_t vertexAnimationBytes = 0;  // their textures and buffers, part of gpuBytes
};

// What Assets and the renderer call is virtual: a player without 3D meshes never makes one (Assets::geo_caches), so it links none
// of this.
class GeoCacheMeshes {
public:
    // `release` is called for every mesh before it is destroyed or its parts are replaced.
    GeoCacheMeshes(Gpu& gpu, const std::function<void(const MeshAsset*)>& release) : gpu_(gpu), release_(release) {}
    virtual ~GeoCacheMeshes() { GeoCacheMeshes::clear(); }
    GeoCacheMeshes(const GeoCacheMeshes&) = delete;
    GeoCacheMeshes& operator=(const GeoCacheMeshes&) = delete;

    // The most bytes of tracks held on the GPU (kGeoCacheTotalAnimBytes), and the builds one nobody plays is kept for.
    void set_anim_limits(std::uint64_t total, std::uint64_t keepBuilds) { total_ = total, keep_ = keepBuilds; }

    // True (the default): a build waits for the frame it asks for, so what is drawn is exact. False (a game window): it
    // never waits and shows the last frame that is ready, which follows the one asked for as soon as a worker has read it.
    void set_wait(bool wait) { wait_ = wait; }
    bool waits() const { return wait_; }
    GeoFrameStream& stream() { return stream_; }  // the decoded frames: its limits and counts

    // A build of the whole `world` starts (`build` counts them); sweep() after it frees what no entity of it asked for.
    virtual void begin_build() { stream_.begin_frame(); }
    virtual void sweep(const World* world, std::uint64_t build);
    // Brings the buffers of `e` to the frame of `gc.time` and appends what there is to draw. A track plays from the GPU
    // only when `canSampleFrames`: the materials it is drawn with have programs that read the delta image.
    virtual void update(const World& world, Entity e, const GeometryCache& gc, std::uint64_t build,
                        std::vector<GeoCacheDraw>& out, bool canSampleFrames = true);

    // Motion vectors: the offsets from the vertices drawn now to those of game frame `serial` - 1, as a morph target of
    // weight 1 in an image set on the part (and on the others of its track). False when there is nothing to blend.
    virtual bool motion(const SubMesh& part, std::uint64_t serial, bool prevHistory);

    // Some track shows another frame than the one its last build asked for: only without wait.
    virtual bool behind() const;
    // The box, in the entity's space, of what is on screen for `e`; false when nothing is.
    virtual bool bounds(const World& world, Entity e, Vec3& lo, Vec3& hi) const;

    // The file changed: opened again. What is on screen stays until the new one is read.
    virtual void reload(const std::string& path);
    virtual void clear();
    virtual GeoCacheStats stats() const;

private:
    // The frames a track shows at one moment of its cache: `a` alone, or `b` blended over it by `alpha`, or `a` moved along
    // its velocities for `offset` seconds.
    struct Wanted {
        std::size_t a = 0, b = 0;
        float alpha = 0.0f, offset = 0.0f;
        double time = 0.0;  // of the cache
    };
    // Frames a worker was asked for, without wait.
    struct Pending {
        Wanted want;
        GeoFrameStream::Request a, b;
        bool superseded = false;  // something newer was shown since: these are not shown any more
    };
    // The frames of a track as they are read for the GPU (geo_cache_draw.cpp): filled by a job at a time, which holds
    // it, so a Baked or the player may go while one runs.
    struct BakeData;
    // A track with every frame on the GPU: the vertices of the first one and, in an image, what every stored frame
    // adds to them (positions, normals, tangents), as morph targets. Shared by the entities that play it.
    struct Baked {
        std::shared_ptr<const GeoCache> cache;
        gpu::Buffer vb{}, ib{};
        gpu::Image image{};
        gpu::View view{};
        std::vector<std::unique_ptr<MeshAsset>> slots;  // none: it is not on the GPU (yet), the track streams
        GeoCacheAnimPlan anim;
        std::size_t track = 0;
        int vertices = 0, width = 0, height = 0, flags = 0;
        std::uint64_t indices = 0, bytes = 0;
        std::uint64_t reserved = 0;      // counted against the total from the first ask
        std::uint64_t used = 0;          // the last build that asked for it
        std::shared_ptr<BakeData> data;  // set while it is read and uploaded
        jobs::Handle job;                // the read of `data` in flight
        std::uint64_t stepped = 0;       // Gpu::frame() + 1 of the last step without wait
        gpu::Buffer stage{};             // an upload spread over frames goes through it
        int row = 0;                     // ... and this many rows of the image are written
        bool failed = false;             // it cannot be made: tried (and reported) once
    };
    using TrackKey = std::pair<const GeoCache*, std::pair<std::size_t, bool>>;  // cache, track, with tangents
    struct Plan {
        std::shared_ptr<const GeoCache> cache;  // keeps the key's address its own
        GeoCacheAnimPlan plan;
    };
    struct Track {
        gpu::Buffer vb{}, ib{}, vbStage{}, ibStage{};
        std::size_t vbCap = 0, ibCap = 0;
        std::uint64_t stagedFrame = 0;                  // Gpu::frame() + 1 of the last write into the staging buffers
        std::vector<std::unique_ptr<MeshAsset>> slots;  // one per material of the track
        bool built = false;                             // the buffers hold a frame
        bool stale = true;                              // ... which has to be made again whatever it was made from
        bool visible = false;
        // What the buffers were made from.
        std::uint32_t geo0 = 0, geo1 = 0, topo = 0;
        float alpha = 0.0f, offset = 0.0f;
        Mat4 transform0, transform1;
        bool mirrored = false, tangents = false;
        std::uint64_t vertexCount = 0, indexCount = 0;
        // Motion vectors: the positions (entity space) or, where the topology changes, the velocities of what is built.
        std::shared_ptr<const std::vector<Vec3>> positions, velocities;
        double time = 0.0;  // of the cache
        std::shared_ptr<const std::vector<Vec3>> historyCur, historyPrev;
        double historyTime = 0.0, historyPrevTime = 0.0;
        std::uint64_t serial = 0;
        std::uint64_t motionFrame = 0, motionSerial = 0;  // what `motionView` was written for
        gpu::View motionView{};
        bool motionMoves = false;
        std::uint32_t id = 0;
        std::optional<Pending> pending;  // one at most: what bounds the reads in flight
        bool behind = false;             // the last build could not show the frame it asked for
        std::ptrdiff_t asked = -1;       // the cache frame of the last build, for reading ahead
        std::shared_ptr<Baked> baked;    // set: it plays from the GPU, as `anim` says, and has no buffers of its own
        std::shared_ptr<Baked> wanted;   // the one of the GPU it asked for last, ready or not
        GeoAnim anim;
    };
    struct Instance {
        std::shared_ptr<const GeoCache> cache;
        std::string path;
        std::vector<std::unique_ptr<Track>> tracks;
        std::uint64_t seen = 0;
    };
    using Key = std::pair<const World*, std::uint64_t>;

    void build_track(Track& k, const std::shared_ptr<const GeoCache>& cache, std::size_t track, const GeometryCache& gc,
                     const GeoCacheSample& sample, double time, bool tangents);
    // Makes the buffers of `k` from the two frames of `want`; false, with `k` as it was, when they cannot be blended.
    bool show(Track& k, const GeoCache& cache, std::size_t track, const Wanted& want, const GeoCacheFrame& a,
              const GeoCacheFrame& b, bool tangents);
    // The buffers of `k` hold exactly `want`.
    static bool shows(const Track& k, const GeoCache& cache, std::size_t track, const Wanted& want, bool tangents);
    void prefetch(Track& k, const std::shared_ptr<const GeoCache>& cache, std::size_t track, const GeometryCache& gc,
                  const GeoCacheSample& sample);
    // `vbMost`/`ibMost`: the bytes of the largest frame of the track, what buffers are made for.
    bool upload(Track& k, bool indicesChanged, std::size_t vbMost, std::size_t ibMost);
    void destroy_buffers(Track& k);
    void destroy(Instance& in);
    // The plan of a track (geometry_cache_anim_plan), kept while its cache is in use.
    const GeoCacheAnimPlan& plan(const std::shared_ptr<const GeoCache>& cache, std::size_t track, bool tangents);
    // The GPU copy of a track, started at the first ask and not ready until step_baked has finished it. Null when this
    // device cannot make it and when it does not fit in the total (`mustSay`: the component asked for "gpu").
    std::shared_ptr<Baked> bake(const std::shared_ptr<const GeoCache>& cache, std::size_t track, bool tangents,
                                bool mustSay);
    bool start_baked(Baked& b, std::size_t track, bool tangents);
    // Without wait, at most once a frame: a few frames read by a worker, or a part of the upload. With wait, all of it.
    void step_baked(Baked& b);
    void upload_baked(Baked& b);
    // Without wait, all the tracks share what one frame uploads (kUploadChunk): false when `bytes` more have to wait
    // for the next one. The first ask of a frame always passes.
    bool take_turn(std::uint64_t bytes);
    void refuse_baked(Baked& b, const std::string& why);
    // Frees unused ones, the longest unused first, until `need` more bytes fit in the total; false when they cannot.
    bool make_room(std::uint64_t need);
    void destroy_baked(Baked& b);
    void drop_unused_baked(std::uint64_t build);
    // Frees what the streamed path holds for `k` / puts `k` on `baked` at `sample`.
    void leave_streaming(Track& k);
    void leave_gpu(Track& k);
    void pose_baked(Track& k, const GeometryCache& gc, const GeoCacheSample& sample);
    void forget_unused(const std::vector<std::shared_ptr<const GeoCache>>& caches);

    Gpu& gpu_;
    const std::function<void(const MeshAsset*)>& release_;
    GeoFrameStream stream_;
    GeoCacheLibrary library_;
    std::map<Key, Instance> instances_;
    std::unordered_map<std::uint32_t, Track*> byId_;
    std::map<TrackKey, Plan> plans_;
    std::map<TrackKey, std::shared_ptr<Baked>> baked_;
    std::set<TrackKey> overTotal_;  // the ones asked as "gpu" that did not fit, said once
    std::uint64_t total_ = kGeoCacheTotalAnimBytes, keep_ = 600;
    std::uint32_t nextId_ = 0;
    bool wait_ = true;
    std::uint64_t uploads_ = 0;
    std::uint64_t turnFrame_ = 0, turnBytes_ = 0;
    std::uint64_t reads_ = 0;  // frames read to put a track on the GPU
    // Scratch, kept between builds.
    std::vector<MeshVertex> vertices_;
    std::vector<std::uint32_t> indices_;
    std::vector<GeoCacheSubmesh> submeshes_;
    std::vector<Vec3> normals_;
    std::vector<float> texels_;
};

}  // namespace fa::render
