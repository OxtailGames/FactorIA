#pragma once
// The world the software rays trace (docs/design/ARCHITECTURE_SOFTWARE_RAYS.md, "The clipmaps"), CPU side: the distance fields of
// the scene's meshes merged into clipmaps round the camera. No GPU type here, so the tests run it without a device; soft_rays.cpp
// uploads what compose() rewrote. softrays.glsl reads these layouts: change both together.

#include <cstddef>
#include <cstdint>
#include <span>
#include <utility>
#include <unordered_map>
#include <vector>

#include "fa/core/math.h"
#include "fa/scene/mesh_sdf.h"
#include "fa/scene/terrain.h"

namespace fa::render::soft {

inline constexpr int kLevels = 4;
inline constexpr int kGrid = 16;        // pages per axis of a level's window
inline constexpr int kPageCells = 8;    // voxels per axis of a page
inline constexpr int kPageSamples = 9;  // its corners, the shared border included
inline constexpr int kPageValues = kPageSamples * kPageSamples * kPageSamples;
inline constexpr int kLevelEntries = kGrid * kGrid * kGrid;
inline constexpr int kTableEntries = kLevels * kLevelEntries;
inline constexpr int kHeaderWords = 16;
inline constexpr int kPageWords = kHeaderWords + kPageValues;
inline constexpr int kMaxPages = 4096;
inline constexpr int kMaxInstances = 2048;
inline constexpr int kInstanceWords = 32;
inline constexpr int kPageList = 8;  // lights one page names
inline constexpr int kMaxLights = 64;
inline constexpr int kPagesPerFrame = 96;       // pages composed per frame at most
inline constexpr int kCachePagesPerFrame = 48;  // pages whose lit points are computed again per frame at most
inline constexpr int kCacheUpdates = 48;        // updates after which a page rests
// set_follow: a page lit again for a small change that keeps coming (again within kFollowGap frames) goes back to
// kFollowAge only, and takes at least a quarter of each new value (softrays.glsl), so that a flickering lamp leaves no
// grain. A change on its own, and a big one, start it over.
inline constexpr int kFollowAge = 8;
inline constexpr int kFollowGap = 12;
// A change is big when a light (or a glowing mesh) jumps by more than three times, on and off included, and by more than
// this share of all the light where the camera is.
inline constexpr float kBigShare = 0.15f;
inline constexpr int kQuietFrames = 30;      // frames without a change before the pages far from it are lit again
inline constexpr int kFarFrames = 900;       // ... and at the latest, where something never stops moving
inline constexpr float kVoxel = 0.25f;       // level 0; each level doubles it (windows of 32, 64, 128 and 256 m)
inline constexpr float kRangeVoxels = 4.0f;  // the values of a page hold -4..4 voxels of its level
inline constexpr float kBandVoxels = 4.0f;   // instances this close to a page are composed into it
inline constexpr float kReachVoxels = 1.0f;  // a page exists when a surface can be this close to it
inline constexpr std::uint32_t kNoField = 0xffffffffu;
inline constexpr std::uint32_t kTerrainId = 0xffffu;
inline constexpr std::uint32_t kNoId = 0xfffeu;
inline constexpr std::uint64_t kEmitterId = std::uint64_t(1) << 63;  // a Light of type 3: its mesh's id with this bit
// Word 29 of an instance's row: what stands for its shape. Away: a mesh whose field is not in the field buffer now, or a
// row no mesh owns; the march does not read it (and never the field buffer), it steps by the pages there.
inline constexpr std::uint32_t kInstanceBox = 0;
inline constexpr std::uint32_t kInstanceField = 1;
inline constexpr std::uint32_t kInstanceAway = 2;
inline constexpr int kChangedBoxes = 32;   // boxes of one frame's changes kept apart for relighting
inline constexpr float kSunReach = 64.0f;  // how far a change's shadow from the sun is followed

// One mesh of the scene, handed over every frame it is part of the world.
struct Source {
    std::uint64_t id = 0;     // the entity
    std::uint64_t shape = 0;  // changes when the geometry (or the field's readiness) does
    Mat4 model;               // world matrix, in the local coordinates of this frame (after the floating origin)
    Vec3 bmin{0, 0, 0}, bmax{0, 0, 0};     // the mesh's own box
    const sdf::MeshSdf* field = nullptr;   // null: the box itself (cube, plane, quad)
    std::uint32_t fieldOffset = kNoField;  // where the field is in the GPU's field buffer (kNoField: not there)
    Vec3 albedo{0.5f, 0.5f, 0.5f}, emissive{0, 0, 0};  // linear
    bool sampled = false;  // its light is a Light of type 3: a bounce ray does not take it too
};

struct Ground {  // one terrain
    std::uint64_t id = 0;
    std::uint64_t version = 0;  // changes when its heights or holes do
    const TerrainSampler* sampler = nullptr;
    Vec3 bmin{0, 0, 0}, bmax{0, 0, 0};  // world box, local coordinates of this frame
};

struct Light {             // a point, spot or area light (an area light is a point at its centre)
    std::uint64_t id = 0;  // the entity
    Vec3 position{0, 0, 0};
    float range = 1.0f;
    Vec3 color{0, 0, 0};  // linear, intensity included
    int type = 1;         // 1 point, 2 spot, 3 a small mesh that glows: a ball of its area
    Vec3 direction{0, -1, 0};
    float cosOuter = 0.0f;  // of a ball: the half diagonal of its mesh's box
    float cosInner = 1.0f;  // of a ball: its radius squared (and the colour is its radiance times that)
};

struct CacheEntry {   // one page of this frame's lit point update (std430: two vec4)
    float origin[3];  // the page's min corner, local coordinates of this frame
    float voxel;
    std::uint32_t slot, age, level, pad;
};

struct Counts {
    int instances = 0;      // meshes in the world
    int pages = 0;          // pages of the pool in use
    int updated = 0;        // pages composed this frame
    int pending = 0;        // table entries still waiting to be composed
    int dropped = 0;        // surface pages waiting for room because the pool is full
    int unsettled = 0;      // pages whose lit points still change
    int instancesLost = 0;  // meshes over kMaxInstances
};

class ClipWorld {
public:
    // `maxPages`: the size of the pool (tests take a small one).
    explicit ClipWorld(int maxPages = kMaxPages);

    // A frame: begin, add_* for everything that is there (what is not added again is taken out), set_lights, compose.
    void begin(const DVec3& origin, Vec3 eye);
    // False: it is not in the world (over kMaxInstances, counted in instancesLost, or a transform that is no place).
    bool add(const Source& s);
    int lost() const { return lost_; }      // of this frame so far
    void count_lost(int n) { lost_ += n; }  // sources a caller knows are over the cap without asking again
    void add_ground(const Ground& g, Vec3 albedo);
    // Takes any number of lights: over kMaxLights those that matter most where the camera is stay, in the order of their
    // ids whatever order they came in.
    void set_lights(std::span<const Light> lights, Vec3 sunDirection, Vec3 sunColor);
    // What the lit points take from the sky: another value lights every page again.
    void set_sky(std::uint64_t key, bool big = true);
    // Small changes (a light that varies or moves, a mesh that moves) light their pages again without starting them over.
    void set_follow(bool follow) { follow_ = follow; }
    // A light or a glowing mesh came, went or jumped this frame, by enough to matter where the camera is (kBigShare).
    bool big_change() const { return bigChange_; }
    // A mesh or a light came, went or moved this frame (colours and intensities that vary do not count).
    bool moved() const { return moved_; }
    // The instance words changed: the meshes did, or the place of a glowing mesh's light in the list.
    bool instances_upload() const { return instancesChanged_ || relinked_; }
    void compose(int maxPages = kPagesPerFrame);
    // Forgets everything (another scene).
    void clear();

    // What this frame rewrote, for the upload.
    std::span<const int> rewritten() const { return rewritten_; }  // pool slots whose words changed
    std::span<const int> headers() const { return headers_; }      // pool slots whose header alone changed
    std::span<const int> fresh() const { return fresh_; }  // pool slots newly taken: their lit points are cleared
    const std::uint32_t* page_words(int slot) const { return &pool_[std::size_t(slot) * kPageWords]; }
    std::span<const std::int32_t> table() const { return table_; }
    bool table_changed() const { return tableChanged_; }
    std::span<const std::uint32_t> instance_words() const { return instanceWords_; }
    bool instances_changed() const { return instancesChanged_; }
    std::span<const Light> lights() const { return lights_; }
    bool lights_changed() const { return lightsChanged_; }
    // A mesh came, left or changed its colour or its light this frame (a move alone is only instances_changed).
    bool surfaces_changed() const { return surfacesChanged_; }
    // The local position of the min corner of each level's window, and its toroidal base (min page & 15).
    Vec3 window_min(int level) const { return windowMin_[level]; }
    const int* window_base(int level) const { return windowBase_[level]; }
    Vec3 terrain_albedo() const { return groundAlbedo_; }
    Vec3 sun_direction() const { return sunDirection_; }  // toward the sun
    Vec3 sun_color() const { return sunColor_; }          // black: no sun

    // The pages to light again this frame, at most `maxPages`: never lit first, then the longest without an update, a page
    // far from the camera counting as more recently lit than a near one. Each one counts as lit.
    std::span<const CacheEntry> light_pages(int maxPages = kCachePagesPerFrame);

    Counts counts() const;
    std::size_t bytes() const;  // CPU memory held

    // The reference of the shader's march over the pages: the first surface along `dir` (unit) before `tmax`.
    bool trace(Vec3 from, Vec3 dir, float tmax, float& t) const;
    // The stored distance at `p` in metres and the level read; false where no page is.
    bool sample(Vec3 p, float& distance, int& level) const;

private:
    struct Record {
        std::uint64_t id = 0, shape = 0;
        std::uint64_t seen = 0;
        bool used = false;
        DVec3 position;       // absolute
        float basis[9] = {};  // the columns of the model matrix
        DVec3 lo, hi;         // absolute box
        Vec3 albedo, emissive;
        bool sampled = false;
        int light = -1;  // sampled: the place of its Light in lights()
        Vec3 bmin, bmax;
        Mat4 model, inverse;  // local coordinates of the frame that last added it
        const sdf::MeshSdf* field = nullptr;
        std::uint32_t fieldOffset = kNoField;
        float minScale = 1.0f;
        Vec3 axisScale{1, 1, 1};
    };
    struct GroundRecord {
        Ground g;
        std::uint64_t seen = 0;
        DVec3 lo, hi;
    };
    struct Page {
        bool used = false;
        int level = 0;
        std::int64_t x = 0, y = 0, z = 0;  // absolute page coordinates
        int age = 0;                       // updates its lit points have had
        int todo = 0;                      // updates they still get
        std::uint64_t lit = 0;             // when they were last computed (0: never)
        std::uint32_t updates = 0;         // of its whole life: picks the rays
        bool follow = false;               // lit again for a small change that keeps coming
        std::uint64_t relit = 0;           // the frame of the last change that reached it (0: none)
    };

    void dirty_box(const DVec3& lo, const DVec3& hi);
    void write_instance(std::size_t index);
    void move_window(int level);
    void compose_page(int level, int entry, std::int64_t x, std::int64_t y, std::int64_t z);
    void write_header(int slot, bool complete);
    void page_lights(const Page& p, std::uint32_t* header) const;
    void release(int level, int entry);
    void changed(const DVec3& lo, const DVec3& hi);  // a box whose content changed, for relight
    void changed_light(const Light& l);
    void light_far();  // the pages at rest once more: a bounce may have reached them
    void relight();
    void start_over(Page& p, bool big) const;
    float power_at(const Light& l) const;
    float power_of(const Record& r, Vec3 emissive) const;
    void judge(float before, float after, float total);  // sets bigChange_
    void judge_surfaces();                               // of the glowing meshes that are not lights of the grid
    void link_emitters();
    void retry_waiting();
    void choose_lights(std::span<const Light> lights);
    float instance_distance(const Record& r, Vec3 local) const;

    DVec3 origin_;
    DVec3 eye_;  // absolute
    std::uint64_t frame_ = 0;
    std::vector<Record> records_;
    std::vector<std::uint32_t> freeRecords_;
    std::unordered_map<std::uint64_t, std::uint32_t> byId_;
    std::vector<std::uint32_t> instanceWords_;
    std::vector<GroundRecord> grounds_;
    Vec3 groundAlbedo_{0.25f, 0.22f, 0.17f};
    std::vector<Light> lights_;
    Vec3 sunDirection_{0, 1, 0}, sunColor_{0, 0, 0};

    std::vector<std::int32_t> table_;     // per entry: the pool slot, or -1
    std::vector<std::uint8_t> dirty_;     // per entry: 0 clean, 1 to compose, 2 waiting for room in the pool
    std::vector<std::uint32_t> dirtyAt_;  // per entry: the frame it was first marked
    int dirtyCount_ = 0, waiting_ = 0;
    int maxPages_ = kMaxPages;
    std::vector<std::pair<std::uint64_t, int>> levelOrder_[kLevels];  // scratch of compose: (turn, offset)
    std::int64_t windowPage_[kLevels][3] = {};
    bool windowSet_[kLevels] = {};
    Vec3 windowMin_[kLevels] = {};
    int windowBase_[kLevels][3] = {};
    std::vector<std::uint16_t> order_;  // the offsets of a window, nearest the middle first

    std::vector<std::uint32_t> pool_;
    std::vector<Page> pages_;
    std::vector<int> freePages_;
    std::vector<int> rewritten_, headers_, fresh_;
    std::vector<CacheEntry> lightList_;
    std::vector<int> candidates_;                          // scratch of compose_page
    std::vector<std::pair<std::uint64_t, int>> litOrder_;  // scratch of light_pages: (turn, slot)
    std::uint64_t litClock_ = 0;
    // What changed since the last relight: boxes (absolute) and the spheres of lights.
    std::vector<std::pair<DVec3, DVec3>> boxes_;
    std::vector<std::pair<DVec3, float>> spheres_;
    bool relightAll_ = false;
    bool farStale_ = false;  // something changed whose bounced light may reach pages at rest
    bool farNow_ = false;    // a light came or went: they do not wait
    int quiet_ = 0;          // frames without a change while farStale_
    int farWait_ = 0;        // frames farStale_ has lasted
    std::uint64_t skyKey_ = 0;
    std::vector<Light> chosen_;  // scratch of set_lights
    std::vector<std::pair<float, int>> scores_;
    bool tableChanged_ = false, instancesChanged_ = false, lightsChanged_ = false;
    bool surfacesChanged_ = false;
    bool follow_ = false, bigChange_ = false, relinked_ = false, moved_ = false;
    bool farBig_ = false;                            // farStale_ comes from a big change
    float lightPower_ = 0.0f, surfacePower_ = 0.0f;  // of the lights and the sun, and of the glowing meshes
    std::vector<std::pair<float, float>> jumps_;     // glowing meshes that changed: power before and after
    int updated_ = 0, lost_ = 0, unsettled_ = 0;
};

}  // namespace fa::render::soft
