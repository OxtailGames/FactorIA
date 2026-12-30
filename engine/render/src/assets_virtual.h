// Virtual textures of the asset cache (docs/design/ARCHITECTURE_RENDERING_VIRTUAL.md): which textures are virtual, their
// page files (made in the background by a dev run), the atlases on the GPU and the pages read into them. The bookkeeping
// of pages is VirtualCache (virtual_texture.h).
#pragma once

#include <array>
#include <atomic>
#include <cstdint>
#include <deque>
#include <set>
#include <functional>
#include <memory>
#include <string>
#include <unordered_map>
#include <vector>

#include "fa/core/background_io.h"
#include "fa/core/jobs.h"
#include "fa/core/json.h"
#include "fa/core/virtual_texture_plan.h"
#include "fa/render/texture_streaming_settings.h"
#include "gpu/device.h"
#include "render_internal.h"
#include "virtual_texture.h"

namespace fa::render {

inline constexpr int kVtCoarsePaged = 1024;  // the whole copy a paged texture keeps beside its pages
inline constexpr int kVtCoarseMany = 256;    // ... once those copies fill a quarter of the budget
inline constexpr int kVtCoarseWhole = 4096;  // and the copy of a device that cannot page
inline constexpr int kVtUploadsPerFrame = 16;
inline constexpr int kVtMaxInFlight = 32;
inline constexpr std::uint64_t kVtAreaUpdates = 1800;  // how long a preloaded area waits
inline constexpr std::size_t kVtAreas = 64;            // areas that wait at once (the oldest goes)

// Where the draws of a virtual texture read it from.
struct VtView {
    std::uint32_t id = 0;  // in the cache (table(), want())
    gpu::View atlas{};
    int atlasTexels = 0;  // the atlas's side
    int width = 0, height = 0;
};

// Level `base + first` of the picture of a page file and every level under it (the levels the file does not have, under
// one page, are averaged from its last one). Any thread.
Result<std::vector<Image>> vt_page_chain(const Ktx2Reader& read, const VtInfo& info, int base, int first, bool srgb,
                                         const ImportLimits& limits, const std::string& name);

// The pixels of one page: kVtPageBytes of RGBA8, or the blocks of the atlas's compressed format. Called on any thread.
using VtPageProvider = std::function<Result<std::vector<std::uint8_t>>(int level, int x, int y)>;

class AssetVirtual {
public:
    explicit AssetVirtual(Assets& assets);
    ~AssetVirtual();
    // Stops what is being made or read and waits for it (the jobs hold names of files of this project): before the cache
    // is emptied, and before the engine goes.
    void close();

    // Pages are streamed (`paging`, where the GPU can) within a quarter of `budget` bytes per atlas.
    void configure(bool paging, std::uint64_t budget);
    static bool device_can_page(gpu::Device& device);
    // Tests: the ways of a device that cannot page, on any device.
    void refuse_paging() {
        refused_ = true;
        configure(false, budget_);
    }
    bool paging() const { return paging_; }
    // A virtual texture was seen: without one, a frame looks no further.
    bool any() const { return any_; }

    // load_texture: true when `path` is virtual and its page file is there: `t` then holds its small whole copy. A tile set
    // whose page file is still to be made holds a white picture meanwhile. `data`: read as linear values (a normal map).
    bool load(TextureAsset& t, const std::string& path, bool data);
    // True when load() takes `path`: a preload then reads nothing ahead of it, neither the picture (which may be over what a
    // whole texture holds) nor its pages (read as they are wanted).
    bool claims(const std::string& path);
    // The loaded tile sets that `file` is a tile of (a changed file reloads them).
    std::vector<std::string> sets_with(const std::string& file) const;
    // A file of the project changed: what is cut into pages is asked again (a picture's size, who names it).
    void forget_plans() {
        plans_.clear();
        noPages_.clear();
        usesFresh_ = false;
    }
    // What a mesh that draws `t` binds; null while it is not virtual or has nothing resident (it draws `t` as it is).
    // The first call of a virtual picture whose page file is missing starts making it.
    const VtView* view(TextureAsset& t);
    // Reads the pages of a part of the virtual texture at `path` over the next updates, before a draw asks for them
    // (assets.preload "area"; vt_area_pages says which). Kept until they are resident, kVtAreaUpdates at most: the texture
    // may still be loading. Nothing on a device that cannot page. False when `path` is virtual and its page file is not
    // made yet: the area waits for it.
    bool preload_area(const std::string& path, const std::array<float, 4>& uv, int level);
    // `t` holds the small whole copy of a virtual texture.
    bool is_virtual(const TextureAsset& t) const {
        const auto it = entries_.find(&t);
        return it != entries_.end() && it->second.attached;
    }
    // `t` was loaded as a virtual texture (its pages may not be there yet).
    bool holds(const TextureAsset& t) const { return entries_.count(&t) > 0; }
    // The texture, or its file, is going away.
    void forget(TextureAsset& t);

    // A virtual texture whose pages `provider` makes (a composed surface); `format` is what the pages hold. 0 when this
    // device cannot page.
    std::uint32_t add(const VtGeometry& geometry, gpu::PixelFormat format, VtPageProvider provider);
    void remove(std::uint32_t id);
    const VtView* generated(std::uint32_t id) const;

    VirtualCache& cache() { return cache_; }
    const VirtualCache& cache() const { return cache_; }
    // Nothing is being made or read, and the last feedback that was read asked for nothing that is not there.
    bool idle() const { return !missing_ && builds_.empty() && loading_.empty() && ready_.empty(); }
    // Once a frame, outside any pass, after the feedback of earlier frames was given to cache(): uploads the pages that
    // are read and starts reading the wanted ones.
    void update();
    // Makes the missing page files, then reads and uploads everything wanted now (a capture). Returns how many pictures
    // changed: 0 means the next frame draws the same.
    int complete();

    std::uint64_t atlas_bytes() const;
    // What virtual textures take of the texture budget: the atlases and the whole copies.
    std::uint64_t budget_bytes() const { return atlas_bytes() + coarseBytes_; }
    VirtualTextureStats stats() const;
    // Main thread CPU time of the last update() that had pages to look after (the budget test).
    double last_update_ms() const { return updateMs_; }

private:
    struct Entry {
        std::string path;                             // of the texture
        std::string file;                             // of its pages
        std::string note;                             // what a dev page file must say it was made from
        std::vector<std::vector<std::string>> tiles;  // the files of a picture still in dev, tile row 0 first
        int width = 0, height = 0;                    // of that picture
        bool joined = false;                          // ... which is a set of numbered tiles
        bool data = false;
        bool isVirtual = false;
        bool attached = false;     // the texture holds the coarse copy and the cache knows it
        std::uint64_t coarse = 0;  // the bytes of that copy, counted in coarseBytes_
        VtView view;
    };
    struct Source {
        VtPageProvider provider;
        int pool = 0;
    };
    struct Build {
        TextureAsset* asset = nullptr;  // null: forgotten while its job runs
        std::string path, file, note;
        std::vector<std::vector<std::string>> tiles;  // rows of files, tile row 0 first
        int width = 0, height = 0;
        bool joined = false, data = false;
        bool srgb = false;
        std::shared_ptr<const VtInfo> info;  // of the page file that is there; null: the job makes it first
        bool paging = false;                 // the kind of copy the job was asked for
        bool stream = false;                 // ... its smallest levels only: the others stream (M128.1)
        std::uint64_t reserve = 0;           // of the budget, about what that copy takes
        IoQueue::Ticket ticket = 0;
    };
    struct Coarse {  // what a job gives back
        std::shared_ptr<const VtInfo> info;
        std::vector<Image> chain;
        int base = -1;  // `chain` is the smallest levels of the picture that is this level of the file
        bool srgb = false;
    };
    struct Area {
        std::string path;
        std::array<float, 4> uv{};
        int level = -1;
        std::uint64_t until = 0;
    };
    struct Load {
        VtLoad page;
        IoQueue::Ticket ticket = 0;
    };
    struct Pool {
        gpu::PixelFormat format = gpu::PixelFormat::Rgba8;
        gpu::Image image{};
        gpu::View view{};
        std::size_t bytes = 0;
    };

    // The "virtual" import setting of `path`: "auto", "on" or "off".
    std::string setting(const std::string& path);
    // Whether `path` is cut into pages and from which files (vt_plan), kept until a file or assets.json changes. `width` x
    // `height`: of the picture when the caller knows it (0: its header is read).
    const VtPlan& plan(const std::string& path, const std::string& mode, int width, int height);
    // The page file of `path`, its note, and whether `path` is virtual at `width` x `height` (0: not known yet).
    bool locate(const std::string& path, int width, int height, Entry& e);
    // The header of the page file of `e`, when it is there, made from the same pictures and usable here.
    std::shared_ptr<const VtInfo> probe(const Entry& e);
    void queue(TextureAsset& t, const Entry& e, std::shared_ptr<const VtInfo> info);
    void submit(Build& b);
    // Gives `t` the whole copy a job read and puts the texture in the cache.
    bool finish(TextureAsset& t, Entry& e, const Coarse& c);
    int update_builds(bool wait);
    // Gives `t` the picture `chain` in place of the one it holds.
    bool replace_picture(TextureAsset& t, const std::vector<Image>& chain, bool data);
    void collect(bool wait);
    void want_areas();
    int pool_of(gpu::PixelFormat format);           // -1: the GPU said no
    int atlas_side(gpu::PixelFormat format) const;  // of the budget, in pages
    bool make_atlas(Pool& pool, int side);          // false: the GPU said no, and `pool` is as it was
    // A budget that changed sizes the atlases again: a new image each, and the pages come back as they are asked for.
    void resize_atlases();
    void start_loads(int max);
    int upload(std::vector<std::pair<VtLoad, std::shared_ptr<void>>>& pages);
    void failed(const std::string& name, const std::string& message, const std::string& hint);
    void no_pages(const Build& build);

    Assets& assets_;
    VirtualCache cache_;
    std::vector<Pool> pools_;
    std::unordered_map<const TextureAsset*, Entry> entries_;
    std::unordered_map<std::string, VtPlan> plans_;
    VtUseIndex uses_;               // who names each picture (development runs)
    bool usesFresh_ = false;        // false: look at the files again before the next answer
    std::set<std::string> hinted_;  // numbered tiles the log has told how to join
    std::set<std::string>
        noPages_;  // over the limit, or the pages could not be made: loaded whole until a file changes
    std::unordered_map<std::uint32_t, Source> sources_;
    std::unordered_map<std::uint32_t, VtView> generated_;
    std::deque<Build> builds_;
    std::vector<Area> areas_;
    std::deque<Load> loading_;
    std::vector<std::pair<VtLoad, std::shared_ptr<void>>> ready_;
    std::set<std::uint64_t> bad_;  // pages that could not be made: not asked again
    std::vector<std::uint8_t> staged_;
    gpu::Buffer stage_{};
    std::size_t stageBytes_ = 0;
    std::uint64_t stageFrame_ = 0;               // device frame_index() + 1 of its last write
    std::shared_ptr<std::atomic<bool>> cancel_;  // of the page files being made
    jobs::Owner owner_{"virtual-textures"};      // of the jobs of io_
    IoQueue io_;
    bool any_ = false;
    bool paging_ = false;
    bool refused_ = false;  // refuse_paging()
    double updateMs_ = 0.0;
    std::uint64_t budget_ = 0;
    std::uint64_t frame_ = 2;
    std::uint64_t uploads_ = 0;
    VtCacheStats last_;     // as of the last plan
    bool missing_ = false;  // of the last plan that had feedback
    std::uint64_t coarseBytes_ = 0;
    int failed_ = 0;
    std::uint64_t manifestVersion_ = 0;
    std::string defaultMode_;
    bool defaultsRead_ = false;
};

}  // namespace fa::render
