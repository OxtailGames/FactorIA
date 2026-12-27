#include "assets_virtual.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>
#include <utility>

#include "fa/core/asset_manifest.h"
#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/image.h"
#include "fa/core/log.h"
#include "fa/core/perf.h"
#include "fa/core/virtual_texture_file.h"
#include "assets_streaming.h"
#include "fa/render/ktx2.h"

namespace fa::render {
namespace {

constexpr int kMaxEncodes = 1;  // a page file at a time: the picture is decoded whole
constexpr int kMaxReads = 4;    // whole copies read from page files at once

std::string cache_file(const std::string& path) {
    return ".factoria/cache/vt/" + sha256_hex(path).substr(0, 32) + ".fvt";
}

// What a dev page file was made from: the sizes and times of its pictures and the colour space of its mips.
std::string source_note(const std::vector<std::vector<std::string>>& tiles, bool srgb) {
    // The layout too: the same files as two columns or two rows are another picture.
    std::string all = std::format("{}x{};", tiles.empty() ? 0 : tiles.front().size(), tiles.size());
    for (const auto& row : tiles)
        for (const std::string& f : row)
            all += f.empty() ? std::string("-;") : std::format("{}:{};", fs::file_size(f), fs::modified_time(f));
    return std::format("{}:{}", sha256_hex(all).substr(0, 32), srgb ? "srgb" : "linear");
}

std::uint64_t page_key(const VtLoad& p) {
    return std::uint64_t(p.texture) << 40 | std::uint64_t(p.level) << 32 | std::uint64_t(p.y) << 16 |
           std::uint64_t(p.x);
}

std::size_t page_bytes(gpu::PixelFormat format) {
    const bool blocks = gpu::pixel_format_compressed(format);
    return blocks ? std::size_t(kVtPageTexels / 4) * (kVtPageTexels / 4) * 16 : kVtPageBytes;
}

// The whole copy a page file holds: its finest level within `maxSide`. Any thread.
Result<Image> level_image(const Ktx2Reader& read, const VtInfo& info, int level, const ImportLimits& limits,
                          const std::string& name) {
    if (info.encoding != VtEncoding::Ktx2) return assemble_vt_level(read, info, level, name);
    Image out;
    out.width = info.level_width(level);
    out.height = info.level_height(level);
    out.rgba.resize(std::size_t(out.width) * std::size_t(out.height) * 4);
    for (int py = 0; py < info.pages_y(level); ++py)
        for (int px = 0; px < info.pages_x(level); ++px) {
            auto bytes = read_vt_page(read, info, info.page_index(level, px, py), name);
            if (!bytes) return bytes.error();
            const auto page = decode_ktx2(bytes->data(), bytes->size(), limits, name);
            if (!page || page->width != kVtPageTexels || page->height != kVtPageTexels)
                return Error{"a page is not a page", "Export the project again."};
            const int x0 = px * kVtPageSize, y0 = py * kVtPageSize;
            const int w = std::min(kVtPageSize, out.width - x0), h = std::min(kVtPageSize, out.height - y0);
            for (int y = 0; y < h; ++y)
                std::memcpy(out.rgba.data() + (std::size_t(y0 + y) * out.width + x0) * 4,
                            page->rgba.data() + (std::size_t(y + kVtBorder) * kVtPageTexels + kVtBorder) * 4,
                            std::size_t(w) * 4);
        }
    return out;
}

}  // namespace

Result<std::vector<Image>> vt_page_chain(const Ktx2Reader& read, const VtInfo& info, int base, int first, bool srgb,
                                         const ImportLimits& limits, const std::string& name) {
    const int level = std::min(base + first, info.levels() - 1);
    auto top = level_image(read, info, level, limits, name);
    if (!top) return top.error();
    std::vector<Image> chain = mip_chain(std::move(*top), srgb);
    chain.erase(chain.begin(), chain.begin() + std::min<std::ptrdiff_t>(base + first - level, std::ssize(chain) - 1));
    return chain;
}

AssetVirtual::AssetVirtual(Assets& assets)
    : assets_(assets), cancel_(std::make_shared<std::atomic<bool>>(false)), io_(&owner_, LoadTrace::kNoOwner) {
    cache_.begin_frame(frame_);
}

void AssetVirtual::close() {
    cancel_->store(true);
    io_.cancel_all();  // what has not started does not; what runs is waited for below
    if (const auto done = owner_.wait(); !done) FA_WARN("render", "virtual textures: {}", done.error().message);
    cancel_ = std::make_shared<std::atomic<bool>>(false);
    builds_.clear();
    for (const Load& load : loading_) cache_.failed(load.page);
    for (const auto& [page, value] : ready_) cache_.failed(page);
    loading_.clear();
    ready_.clear();
}

AssetVirtual::~AssetVirtual() {
    close();
    gpu::Device& device = assets_.gpu_.device();
    for (Pool& p : pools_) {
        if (p.view.id) device.destroy_view(p.view);
        if (p.image.id) device.destroy_image(p.image);
    }
    if (stage_.id) device.destroy_buffer(stage_);
}

bool AssetVirtual::device_can_page(gpu::Device& device) {
    return device.features().compute && device.async_read_supported();
}

void AssetVirtual::configure(bool paging, std::uint64_t budget) {
    const bool on = paging && !refused_ && device_can_page(assets_.gpu_.device());
    const bool resize = budget != budget_;
    budget_ = budget;
    if (on == paging_) {
        if (on && resize) resize_atlases();
        return;
    }
    paging_ = on;
    // The loaded ones take the copy and the pages of the new way.
    for (auto& [t, e] : entries_) {
        if (!e.attached) continue;
        TextureAsset& asset = const_cast<TextureAsset&>(*t);
        if (e.view.id) remove(e.view.id);
        e.view = {};
        queue(asset, e, probe(e));
    }
}

std::string AssetVirtual::setting(const std::string& path) {
    const std::uint64_t version = assets::manifest_version();
    if (!defaultsRead_ || version != manifestVersion_) {
        const Json manifest = assets::manifest();
        defaultMode_ = "auto";
        if (const auto d = manifest.find("defaults"); d != manifest.end() && d->is_object())
            if (const auto k = d->find("texture"); k != d->end() && k->is_object())
                if (const auto m = k->find("virtual"); m != k->end() && m->is_string())
                    defaultMode_ = m->get<std::string>();
        manifestVersion_ = version;
        defaultsRead_ = true;
        plans_.clear();
        noPages_.clear();
    }
    std::string mode = defaultMode_;
    const Json entry = assets::entry(path);
    if (const auto i = entry.find("import"); i != entry.end() && i->is_object())
        if (const auto m = i->find("virtual"); m != i->end() && m->is_string()) mode = m->get<std::string>();
    if (!vt_mode_known(mode) && hinted_.insert("virtual:" + path).second)
        FA_WARN("render",
                "{}: \"virtual\": \"{}\" in its import settings is not one of auto, on, off; \"auto\" is used", path,
                mode);
    return mode;
}

namespace {

// A project file for VtUseIndex. Of a GLB only its JSON, which comes first: the meshes and pictures after it can be
// hundreds of megabytes.
std::optional<std::string> read_names(const std::string& file) {
    if (!fs::exists(file)) return std::nullopt;
    if (fs::extension(file) != ".glb") {
        auto text = fs::read_text(file);
        if (!text) return std::nullopt;
        return std::move(*text);
    }
    const auto head = fs::read_range(file, 0, 20);
    if (!head || head->size() < 20) return std::nullopt;
    std::uint64_t length = 0;
    for (int i = 0; i < 4; ++i) length |= std::uint64_t((*head)[std::size_t(12 + i)]) << (8 * i);
    if (length + 20 > std::uint64_t(std::max<std::int64_t>(fs::file_size(file), 0))) return std::nullopt;
    const auto bytes = fs::read_range(file, 0, 20 + length);
    if (!bytes) return std::nullopt;
    return std::string(bytes->begin(), bytes->end());
}

}  // namespace

const VtPlan& AssetVirtual::plan(const std::string& path, const std::string& mode, int width, int height) {
    if (const auto it = plans_.find(path); it != plans_.end()) return it->second;
    VtQuestion q;
    q.path = path;
    q.mode = mode;
    const Json entry = assets::entry(path);
    if (const auto i = entry.find("import"); i != entry.end() && i->is_object())
        if (const auto m = i->find("virtual"); m != i->end() && m->is_string()) q.own = m->get<std::string>();
    q.exists = [](const std::string& f) { return fs::exists(f); };
    q.size = [&](const std::string& f) -> std::optional<std::pair<int, int>> {
        if (f == path && width > 0 && height > 0) return std::pair{width, height};
        if (!fs::exists(f)) return std::nullopt;
        auto head = fs::read_range(f, 0, std::uint64_t(std::min<std::int64_t>(fs::file_size(f), 1 << 18)));
        if (!head) return std::nullopt;
        const auto size = image_size(head->data(), head->size());
        if (!size) return std::nullopt;
        return std::pair{size->width, size->height};
    };
    q.uses = [&](const std::string& f) {
        if (!usesFresh_) {
            uses_.refresh(fs::list("", true), read_names, [](const std::string& file) {
                return std::format("{}:{}", fs::modified_time(file), fs::file_size(file));
            });
            usesFresh_ = true;
        }
        return uses_.uses_of(f);
    };
    VtPlan made = vt_plan(q);
    if (made.hint && hinted_.insert(path).second)
        FA_WARN("render",
                "{} has numbered tiles beside it and they are not joined: to draw them as one virtual texture, set "
                "\"virtual\": \"on\" in the import settings of {} in assets.json",
                path, path);
    return plans_.emplace(path, std::move(made)).first->second;
}

bool AssetVirtual::locate(const std::string& path, int width, int height, Entry& e) {
    e.path = path;
    const std::string mode = setting(path);
    if (mode == "off") return false;
    // An export ships the page file beside (instead of) the picture.
    const std::string shipped = path + kVirtualTextureExtension;
    if (fs::exists(shipped)) {
        e.file = shipped;
        return true;
    }
    // A player has what the export shipped; only a run that compiles makes page files.
    if (!assets_.shaderCompiler_ || !vt_source(path) || noPages_.count(path)) return false;
    const VtPlan& made = plan(path, mode, width, height);
    if (!made.pages) return false;
    if (const auto fits = vt_check_size(assets_.importLimits_, made.tileWidth, made.tileHeight, path); !fits.ok()) {
        ++failed_;
        assets_.note_failure("texture", path, std::format("virtual texture '{}': {}", path, fits.error().message),
                             fits.error().hint, true);
        noPages_.insert(path);
        return false;
    }
    e.width = made.width;
    e.height = made.height;
    e.joined = made.joined;
    e.tiles = made.tiles;
    if (!made.joined && !fs::exists(path)) return false;
    const bool srgb = !e.data && assets_.gpu_.texture_format(gpu::PixelFormat::Rgba8) != gpu::PixelFormat::Rgba8;
    e.file = cache_file(e.data ? path + "#data" : path);
    e.note = source_note(e.tiles, srgb);
    return true;
}

bool AssetVirtual::load(TextureAsset& t, const std::string& path, bool data) {
    Entry e;
    e.data = data;
    if (!locate(path, 0, 0, e)) return false;
    any_ = true;
    e.isVirtual = true;
    auto info = probe(e);
    if (!info && e.tiles.empty()) return false;  // a shipped file that cannot be read
    // A flat picture until the whole copy is there: a job reads it from the page file, which it makes first when there is
    // none. The picture itself is not decoded here (it may be over the pixel limit of a whole texture, or over what the
    // GPU takes); a normal map is left out meanwhile (`pending`).
    Image flat;
    flat.width = flat.height = 4;
    flat.rgba.assign(64, std::uint8_t{128});
    for (std::size_t i = 0; i < flat.rgba.size(); i += 4) {
        if (data) flat.rgba[i + 2] = 255;
        flat.rgba[i + 3] = 255;
    }
    if (!replace_picture(t, mip_chain(flat, false), data)) return false;
    t.width = info ? info->width : e.width;
    t.height = info ? info->height : e.height;
    t.pending = true;
    queue(t, e, std::move(info));
    entries_[&t] = std::move(e);
    return true;
}

bool AssetVirtual::claims(const std::string& path) {
    Entry e;
    return locate(path, 0, 0, e);
}

std::vector<std::string> AssetVirtual::sets_with(const std::string& file) const {
    // By name (name.1nnn beside name.1001), so that a tile that was not there when the set was loaded counts too.
    const std::size_t dot = file.rfind('.');
    if (dot == std::string::npos || dot < 5 || file[dot - 5] != '.' || file[dot - 4] != '1') return {};
    std::string first = file;
    first.replace(dot - 4, 4, "1001");
    if (first == file) return {};
    for (const auto& [t, e] : entries_)
        if (e.path == first) return {first};
    return {};
}

bool AssetVirtual::replace_picture(TextureAsset& t, const std::vector<Image>& chain, bool data) {
    TextureAsset next;
    next.path = t.path;
    assets_.upload_rgba(next, chain.front(), chain, data);
    if (!next.image.id) return false;
    if (assets_.streaming_) assets_.streaming_->forget(t);  // its levels stop streaming
    gpu::Device& device = assets_.gpu_.device();
    if (!t.placeholder && !t.atlas) {  // a failed load shares the checker's handles
        if (t.view.id) device.destroy_view(t.view);
        if (t.image.id) device.destroy_image(t.image);
    }
    t.atlas = nullptr;
    t.placeholder = false;
    t.pending = false;
    t.image = next.image;
    t.view = next.view;
    t.bytes = next.bytes;
    t.format = next.format;
    t.enc = next.enc;
    std::copy(next.average, next.average + 3, t.average);
    return true;
}

std::shared_ptr<const VtInfo> AssetVirtual::probe(const Entry& e) {
    if (!fs::exists(e.file)) return nullptr;
    const auto size = fs::file_size(e.file);
    if (size < 0) return nullptr;
    auto parsed = read_vt_info(ktx2_file_reader(e.file), std::uint64_t(size), e.path);
    if (!parsed) {
        failed(e.path, parsed.error().message, parsed.error().hint);
        return nullptr;
    }
    if (!e.note.empty() && parsed->source != e.note) return nullptr;  // made from another picture: again
    if (parsed->encoding == VtEncoding::Ktx2 && !feature_on(player_features(), Feature::KTX2)) return nullptr;
    return std::make_shared<const VtInfo>(std::move(*parsed));
}

bool AssetVirtual::finish(TextureAsset& t, Entry& e, const Coarse& c) {
    const std::shared_ptr<const VtInfo> info = c.info;
    const bool ktx2 = info->encoding == VtEncoding::Ktx2;
    const std::uint64_t before = e.coarse;
    if (!replace_picture(t, c.chain, e.data)) return false;
    gpu::Device& device = assets_.gpu_.device();
    t.width = info->width;  // the picture's: sprite sizes and uv() work with it
    t.height = info->height;
    e.coarse = t.bytes;
    if (c.base >= 0 && assets_.streaming_ && assets_.streaming_->adopt_pages(t, e.path, e.file, info, c.base, c.srgb))
        e.coarse = 0;  // the streaming budget counts it
    coarseBytes_ -= std::min(coarseBytes_, before);
    coarseBytes_ += e.coarse;
    e.attached = true;

    if (e.view.id) remove(e.view.id);
    e.view = {};
    if (!paging_) return true;
    const gpu::PixelFormat format = ktx2 ? ktx2_target_format(device) : t.format;
    // A colour read as sRGB by the whole copy is read so from the atlas too.
    const gpu::PixelFormat atlasFormat =
        ktx2 && t.enc == TexEncoding::Srgb ? assets_.gpu_.texture_format(format) : format;
    const int pool = pool_of(atlasFormat);
    if (pool < 0) return true;
    const std::uint32_t id = cache_.add_texture(*info, pool);
    Source source;
    source.pool = pool;
    source.provider = [read = ktx2_file_reader(e.file), info, limits = assets_.importLimits_, name = e.path, format,
                       ktx2](int l, int x, int y) -> Result<std::vector<std::uint8_t>> {
        auto bytes = read_vt_page(read, *info, info->page_index(l, x, y), name);
        if (!bytes || !ktx2) return bytes;
        auto page = transcode_ktx2_as(bytes->data(), bytes->size(), format, limits, name);
        if (!page) return page.error();
        if (page->levels.empty() || page->format != format) return Error{"a page could not be transcoded", ""};
        return std::move(page->levels.front());
    };
    sources_[id] = std::move(source);
    e.view = {id, pools_[std::size_t(pool)].view, cache_.pool_side(pool) * kVtPageTexels, info->width, info->height};
    return true;
}

int AssetVirtual::atlas_side(gpu::PixelFormat format) const {
    return std::clamp(int(std::sqrt(double(budget_ / 4) / double(page_bytes(format)))), 4, 4096 / kVtPageTexels);
}

bool AssetVirtual::make_atlas(Pool& pool, int side) {
    gpu::Device& device = assets_.gpu_.device();
    gpu::ImageDesc d;
    d.width = d.height = side * kVtPageTexels;
    d.pixelFormat = pool.format;
    d.usage.copyDst = true;
    d.label = "virtual-texture-atlas";
    const gpu::Image image = make_valid_image(device, d);
    if (!image.id) {
        FA_WARN("render", "virtual texturing: the GPU refused an atlas of {} x {} pixels; those textures stay coarse",
                d.width, d.height);
        return false;
    }
    if (pool.view.id) device.destroy_view(pool.view);
    if (pool.image.id) device.destroy_image(pool.image);
    pool.image = image;
    pool.view = make_texture_view(device, pool.image, "virtual-texture-atlas");
    pool.bytes = std::size_t(side) * std::size_t(side) * page_bytes(pool.format);
    return true;
}

int AssetVirtual::pool_of(gpu::PixelFormat format) {
    for (std::size_t i = 0; i < pools_.size(); ++i)
        if (pools_[i].format == format) return int(i);
    Pool pool;
    pool.format = format;
    const int side = atlas_side(format);
    if (!make_atlas(pool, side)) return -1;
    pools_.push_back(pool);
    cache_.add_pool(side);
    return int(pools_.size()) - 1;
}

void AssetVirtual::resize_atlases() {
    for (std::size_t i = 0; i < pools_.size(); ++i) {
        const int side = atlas_side(pools_[i].format), index = int(i);
        if (side == cache_.pool_side(index) || !make_atlas(pools_[i], side)) continue;
        // What was on its way was planned for the old slots.
        for (auto it = loading_.begin(); it != loading_.end();) {
            if (it->page.pool != index) {
                ++it;
                continue;
            }
            io_.cancel(it->ticket);
            it = loading_.erase(it);
        }
        std::erase_if(ready_, [index](const auto& page) { return page.first.pool == index; });
        cache_.resize_pool(index, side);
        const auto repoint = [&](VtView& view) {
            const auto source = sources_.find(view.id);
            if (source == sources_.end() || source->second.pool != index) return;
            view.atlas = pools_[std::size_t(index)].view;
            view.atlasTexels = side * kVtPageTexels;
        };
        for (auto& [t, e] : entries_) repoint(e.view);
        for (auto& [id, view] : generated_) repoint(view);
        missing_ = true;
    }
}

const VtView* AssetVirtual::view(TextureAsset& t) {
    TextureAsset* asset = &t;
    // A data texture that borrows the colour one of the same picture pages with it (a packed atlas never does).
    if (t.atlas && t.atlas->path == t.path) asset = t.atlas;
    if (asset->atlas || asset->placeholder || asset->live || Assets::is_runtime_id(asset->path)) return nullptr;
    const auto it = entries_.find(asset);
    if (it != entries_.end())
        return it->second.view.id && cache_.ready(it->second.view.id) ? &it->second.view : nullptr;
    Entry e;
    const auto d = assets_.dataTextures_.find(asset->path);
    e.data = d != assets_.dataTextures_.end() && d->second.get() == asset;
    if (locate(asset->path, asset->width, asset->height, e)) {
        e.isVirtual = true;
        any_ = true;
        queue(*asset, e, probe(e));
    }
    entries_[asset] = std::move(e);
    return nullptr;
}

void AssetVirtual::queue(TextureAsset& t, const Entry& e, std::shared_ptr<const VtInfo> info) {
    // Without a page file there is nothing to read; a player makes none (they come from the export).
    if (!info && (!assets_.shaderCompiler_ || e.tiles.empty())) return;
    Build b;
    b.asset = &t;
    b.path = e.path;
    b.file = e.file;
    b.note = e.note;
    b.tiles = e.tiles;
    b.width = e.width;
    b.height = e.height;
    b.joined = e.joined;
    b.data = e.data;
    b.srgb = !e.data && assets_.gpu_.texture_format(gpu::PixelFormat::Rgba8) != gpu::PixelFormat::Rgba8;
    b.info = std::move(info);
    builds_.push_back(std::move(b));
}

void AssetVirtual::submit(Build& b) {
    // What a copy of 1024 takes with its mips; with many textures the later ones keep a small one.
    constexpr std::uint64_t kPagedCopy = std::uint64_t(kVtCoarsePaged) * kVtCoarsePaged * 4 * 4 / 3;
    std::uint64_t coming = coarseBytes_;
    for (const Build& other : builds_)
        if (other.ticket) coming += other.reserve;
    const bool large = coming + kPagedCopy <= budget_ / 4;
    b.paging = paging_;
    b.reserve = large ? kPagedCopy : kPagedCopy / 16;
    const int reported = assets_.gpu_.device().limits().maxImageSize2d;
    const int most = reported > 0 ? reported : kVtCoarseWhole;
    const int maxSide = std::min(most, !paging_ ? kVtCoarseWhole : large ? kVtCoarsePaged : kVtCoarseMany);
    // A device that cannot page streams the whole copy like any picture (M128.1): the job reads its smallest levels only.
    b.stream = !paging_ && !b.data && assets_.streaming_ && assets_.streaming_->may_stream(b.path);
    if (b.stream) b.reserve = 0;  // the streaming budget counts it
    IoRead read = [path = b.path]() -> Result<IoFile> { return IoFile{path, {}}; };
    IoDecode decode = [tiles = b.tiles, file = b.file, note = b.note, name = b.path, info = b.info, srgb = b.srgb,
                       maxSide, stream = b.stream, limits = assets_.importLimits_, cancel = cancel_](IoFile&) {
        IoResult r;
        const auto fail = [&r](const Error& error) {
            r.error = error.message;
            r.hint = error.hint;
            return r;
        };
        std::shared_ptr<const VtInfo> made = info;
        if (!made) {
            VtWriteOptions options;
            options.srgb = srgb;
            options.source = note;
            options.cancel = cancel.get();
            const fs::UnflushedWrites unflushed;  // it is made again when it is lost
            const ImportLimits decodes = vt_import_limits(limits);
            const Result<void> written = fs::write_pieces(file, [&](const fs::Append& append) {
                return write_virtual_texture_tiles(
                    tiles, [&decodes](const std::string& f) { return load_image(f, decodes); }, options,
                    [&append](const std::uint8_t* data, std::size_t size, std::uint64_t) {
                        return append(data, size);
                    });
            });
            if (!written) return fail(written.error());
        }
        const Ktx2Reader bytes = ktx2_file_reader(file);
        if (!made) {
            auto parsed = read_vt_info(bytes, std::uint64_t(std::max<std::int64_t>(fs::file_size(file), 0)), name);
            if (!parsed) return fail(parsed.error());
            made = std::make_shared<const VtInfo>(std::move(*parsed));
        }
        auto out = std::make_shared<Coarse>();
        out->info = made;
        out->srgb = srgb && made->srgb;
        const int base = vt_level_within(*made, maxSide);
        int first = 0;
        if (stream) {
            const int w = made->level_width(base), h = made->level_height(base);
            first = stream_tail_level(w, h, full_mip_levels(w, h));
            if (first > 0) out->base = base;  // a picture this small is whole anyway
        }
        auto chain = vt_page_chain(bytes, *made, base, first, out->srgb, limits, name);
        if (!chain) return fail(chain.error());
        out->chain = std::move(*chain);
        r.value = std::move(out);
        r.ok = true;
        return r;
    };
    b.ticket = io_.submit(std::move(read), std::move(decode));
}

int AssetVirtual::update_builds(bool wait) {
    int made = 0, encodes = 0, reads = 0;
    for (std::size_t i = 0; i < builds_.size();) {
        Build& b = builds_[i];
        int& running = b.info ? reads : encodes;
        if (running >= (b.info ? kMaxReads : kMaxEncodes)) {
            ++i;
            continue;
        }
        ++running;
        if (b.ticket == 0) submit(b);
        if (!wait && io_.threaded() && !io_.ready(b.ticket)) {
            ++i;
            continue;
        }
        const IoResult r = io_.take(b.ticket);
        if (io_.threaded()) --running;  // its place is free for the next one now (without a thread take() ran it)
        Build done = std::move(b);
        builds_.erase(builds_.begin() + std::ptrdiff_t(i));
        if (!done.asset) continue;
        const auto it = entries_.find(done.asset);
        if (it == entries_.end()) continue;
        const auto* coarse = r.ok ? static_cast<const Coarse*>(r.value.get()) : nullptr;
        // The copy of the other way was asked for, or one to stream and streaming was turned off meanwhile.
        if (done.paging != paging_ || (done.stream && !assets_.streaming_)) {
            if (coarse) done.info = coarse->info;
            done.ticket = 0;
            builds_.push_back(std::move(done));
            continue;
        }
        if (coarse && finish(*done.asset, it->second, *coarse)) {
            ++made;
            continue;
        }
        if (!r.ok && done.info && !done.tiles.empty() && assets_.shaderCompiler_) {  // a damaged page file: made again
            done.info = nullptr;
            done.ticket = 0;
            builds_.push_back(std::move(done));
            continue;
        }
        if (!r.ok) failed(done.path, r.error, r.hint);
        no_pages(done);
    }
    return made;
}

// The pages of a picture could not be made: it is drawn whole where the GPU takes it, and not tried again until a file
// changes. A set, and a page file an export shipped, have no one picture to fall back to and stay flat.
void AssetVirtual::no_pages(const Build& build) {
    noPages_.insert(build.path);
    TextureAsset& t = *build.asset;
    if (!t.pending) return;  // it holds the whole picture already
    t.pending = false;
    const int reported = assets_.gpu_.device().limits().maxImageSize2d;
    const int most = reported > 0 ? reported : 4096;
    if (!build.joined && !build.tiles.empty() && std::max(build.width, build.height) <= most)
        assets_.load_texture(build.path, build.data, false);
}

void AssetVirtual::failed(const std::string& name, const std::string& message, const std::string& hint) {
    ++failed_;
    assets_.note_failure("texture", name, std::format("virtual texture '{}': {}", name, message), hint);
}

void AssetVirtual::forget(TextureAsset& t) {
    for (Build& b : builds_)
        if (b.asset == &t) b.asset = nullptr;
    std::erase_if(builds_, [](const Build& b) { return !b.asset && b.ticket == 0; });
    const auto it = entries_.find(&t);
    if (it == entries_.end()) return;
    coarseBytes_ -= std::min(coarseBytes_, it->second.coarse);
    if (it->second.view.id) remove(it->second.view.id);
    entries_.erase(it);
}

std::uint32_t AssetVirtual::add(const VtGeometry& geometry, gpu::PixelFormat format, VtPageProvider provider) {
    if (!paging_) return 0;
    const int pool = pool_of(format);
    if (pool < 0) return 0;
    any_ = true;
    const std::uint32_t id = cache_.add_texture(geometry, pool);
    sources_[id] = {std::move(provider), pool};
    generated_[id] = {id, pools_[std::size_t(pool)].view, cache_.pool_side(pool) * kVtPageTexels, geometry.width,
                      geometry.height};
    return id;
}

const VtView* AssetVirtual::generated(std::uint32_t id) const {
    const auto it = generated_.find(id);
    return it != generated_.end() && cache_.ready(id) ? &it->second : nullptr;
}

void AssetVirtual::remove(std::uint32_t id) {
    cache_.remove_texture(id);
    std::erase_if(bad_, [id](std::uint64_t k) { return k >> 40 == id; });
    sources_.erase(id);
    generated_.erase(id);
    for (auto it = loading_.begin(); it != loading_.end();) {
        if (it->page.texture != id) {
            ++it;
            continue;
        }
        io_.cancel(it->ticket);
        it = loading_.erase(it);
    }
}

void AssetVirtual::start_loads(int max) {
    if (max <= 0) return;
    for (const VtLoad& page : cache_.plan(max)) {
        const auto source = sources_.find(page.texture);
        if (source == sources_.end() || bad_.count(page_key(page))) {
            cache_.failed(page);
            continue;
        }
        IoRead read = []() -> Result<IoFile> { return IoFile{}; };
        const std::size_t need = page_bytes(pools_[std::size_t(page.pool)].format);
        IoDecode decode = [provider = source->second.provider, l = page.level, x = page.x, y = page.y, need](IoFile&) {
            IoResult r;
            auto bytes = provider(l, x, y);
            if (!bytes || bytes->size() != need) {
                r.error = bytes ? std::string("a page of another size") : bytes.error().message;
                r.hint = bytes ? std::string() : bytes.error().hint;
                return r;
            }
            r.value = std::make_shared<std::vector<std::uint8_t>>(std::move(*bytes));
            r.ok = true;
            return r;
        };
        loading_.push_back({page, io_.submit(std::move(read), std::move(decode))});
    }
}

// The pages whose bytes are there move to ready_ (all of them with `wait`), oldest first.
void AssetVirtual::collect(bool wait) {
    for (auto it = loading_.begin(); it != loading_.end() && int(ready_.size()) < kVtUploadsPerFrame;) {
        if (!wait && io_.threaded() && !io_.ready(it->ticket)) {
            ++it;
            continue;
        }
        IoResult r = io_.take(it->ticket);
        if (r.ok) {
            ready_.emplace_back(it->page, std::move(r.value));
        } else {
            bad_.insert(page_key(it->page));
            cache_.failed(it->page);
            const auto e = std::find_if(entries_.begin(), entries_.end(),
                                        [&](const auto& kv) { return kv.second.view.id == it->page.texture; });
            failed(e != entries_.end() ? e->second.path : std::string("(composed)"), r.error, r.hint);
        }
        it = loading_.erase(it);
    }
}

int AssetVirtual::upload(std::vector<std::pair<VtLoad, std::shared_ptr<void>>>& pages) {
    if (pages.empty()) return 0;
    std::size_t total = 0;
    for (const auto& [page, value] : pages) total += static_cast<std::vector<std::uint8_t>*>(value.get())->size();
    gpu::Device& device = assets_.gpu_.device();
    assets_.gpu_.begin_transient_writes();
    // A buffer copied from in this frame takes no second write (complete() uploads batch after batch in one frame).
    if (total > stageBytes_ || stageFrame_ == device.frame_index() + 1) {
        if (stage_.id) device.destroy_buffer(stage_);
        stageBytes_ = std::max(total, std::size_t(kVtUploadsPerFrame) * kVtPageBytes);
        stage_ = make_staging_buffer(device, stageBytes_, "virtual-texture-staging");
        if (!stage_.id) {
            stageBytes_ = 0;
            for (const auto& [page, value] : pages) cache_.failed(page);
            return 0;
        }
    }
    staged_.resize(total);
    std::size_t at = 0;
    for (const auto& [page, value] : pages) {
        const auto& bytes = *static_cast<std::vector<std::uint8_t>*>(value.get());
        std::memcpy(staged_.data() + at, bytes.data(), bytes.size());
        at += bytes.size();
    }
    gpu::CommandList& list = assets_.gpu_.commands();
    gpu::BufferWrite w;
    w.data = gpu::Range{staged_.data(), staged_.size()};
    w.buffer = stage_;
    list.write_buffer(w);
    stageFrame_ = device.frame_index() + 1;
    at = 0;
    int entered = 0;
    for (const auto& [page, value] : pages) {
        const Pool& pool = pools_[std::size_t(page.pool)];
        const std::size_t size = static_cast<std::vector<std::uint8_t>*>(value.get())->size();
        const bool blocks = gpu::pixel_format_compressed(pool.format);
        const int side = cache_.pool_side(page.pool);
        gpu::BufferImageCopy c;
        c.src = stage_;
        c.srcOffset = at;
        c.bytesPerRow = blocks ? (kVtPageTexels / 4) * 16 : kVtPageTexels * 4;
        c.bytesPerSlice = int(size);
        c.dst.image = pool.image;
        c.dst.x = (page.slot % side) * kVtPageTexels;
        c.dst.y = (page.slot / side) * kVtPageTexels;
        c.size.width = c.size.height = kVtPageTexels;
        c.size.numSlices = 1;
        at += size;
        if (cache_.loaded(page)) {
            list.copy_buffer_to_image(c);
            ++entered;
        }
    }
    uploads_ += std::uint64_t(entered);
    return entered;
}

bool AssetVirtual::preload_area(const std::string& path, const std::array<float, 4>& uv, int level) {
    if (!paging_) return true;
    if (areas_.size() >= kVtAreas) areas_.erase(areas_.begin());
    areas_.push_back({path, uv, level, frame_ + kVtAreaUpdates});
    Entry e;
    return !locate(path, 0, 0, e) || fs::exists(e.file);
}

void AssetVirtual::want_areas() {
    std::erase_if(areas_, [this](const Area& area) {
        bool found = false, whole = true;
        for (const auto& [t, e] : entries_) {  // the colour one and the data one
            if (e.path != area.path || !e.view.id) continue;
            const VtGeometry* g = cache_.geometry(e.view.id);
            if (!g) continue;
            found = true;
            const VtPageRange r = vt_area_pages(*g, area.uv, area.level);
            for (int y = r.y0; y < r.y1; ++y)
                for (int x = r.x0; x < r.x1; ++x) {
                    if (cache_.resident(e.view.id, r.level, x, y)) continue;
                    whole = false;
                    cache_.want(e.view.id, r.level, x, y);
                }
        }
        return (found && whole) || frame_ >= area.until;
    });
}

void AssetVirtual::update() {
    const double start = thread_cpu_seconds();
    update_builds(false);
    if (sources_.empty()) return;
    collect(false);
    upload(ready_);
    ready_.clear();
    want_areas();
    start_loads(std::min(kVtUploadsPerFrame, kVtMaxInFlight - int(loading_.size())));
    last_ = cache_.stats();
    if (last_.wanted > 0) missing_ = last_.missing > 0;  // a frame without feedback says nothing
    cache_.begin_frame(++frame_);
    updateMs_ = (thread_cpu_seconds() - start) * 1000.0;
}

int AssetVirtual::complete() {
    int changed = update_builds(true);
    while (!builds_.empty()) changed += update_builds(true);
    if (sources_.empty()) return changed;
    for (;;) {
        want_areas();
        start_loads(kVtUploadsPerFrame);
        if (loading_.empty()) break;
        collect(true);
        const bool read = !ready_.empty();
        changed += upload(ready_);
        ready_.clear();
        if (read && stageBytes_ == 0) break;  // no staging buffer: what is missing stays missing
    }
    last_ = cache_.stats();
    cache_.begin_frame(++frame_);
    return changed;
}

std::uint64_t AssetVirtual::atlas_bytes() const {
    std::uint64_t out = 0;
    for (const Pool& p : pools_) out += p.bytes;
    return out;
}

VirtualTextureStats AssetVirtual::stats() const {
    VirtualTextureStats out;
    const VtCacheStats c = cache_.stats();
    out.paging = paging_;
    for (const auto& [t, e] : entries_)
        if (e.attached) ++out.textures;
    out.textures += int(generated_.size());
    for (const Build& b : builds_)
        if (!b.info) ++out.building;  // the page files being made, not the reads of those that are there
    out.residentPages = c.resident;
    out.wantedPages = last_.wanted;
    out.missingPages = last_.missing;
    out.loadingPages = c.loading;
    out.capacityPages = c.capacity;
    out.uploads = uploads_;
    out.evictions = c.evictions;
    out.atlasBytes = atlas_bytes();
    out.coarseBytes = coarseBytes_;
    out.failed = failed_;
    return out;
}

}  // namespace fa::render
