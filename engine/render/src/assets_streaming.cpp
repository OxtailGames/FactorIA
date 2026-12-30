#include "assets_streaming.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <utility>

#include "fa/core/asset_manifest.h"
#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/image.h"
#include "fa/core/log.h"
#include "fa/render/ktx2.h"
#include "assets_virtual.h"
#include "ktx2_levels.h"

namespace fa::render {

namespace {

constexpr std::size_t kMaxReads = 8;    // in flight at once: what a frame's upload budget can use
constexpr std::size_t kMaxDerives = 2;  // pictures decoded at once to make their levels: each takes memory

// Where the file with the levels of the picture `path` is kept in the project.
std::string derived_file(const std::string& path) {
    return ".factoria/cache/mips/" + sha256_hex(path).substr(0, 32) + ".ktx2";
}

// What the derived file was made from, kept in it: another size or time of the picture, or another colour space of the
// scene, and it is made again.
std::string derived_note(const std::string& path, bool srgb) {
    return std::format("{}:{}:{}", fs::file_size(path), fs::modified_time(path), srgb ? "srgb" : "linear");
}

// The pictures a file with levels is made for: those that decode to 8 bits a channel.
bool derivable(const std::string& path) {
    const std::string ext = fs::extension(path);
    return ext == ".png" || ext == ".jpg" || ext == ".jpeg" || ext == ".bmp" || ext == ".tga";
}

// The bytes of a file from `base` on, read in one go: the reader of the levels serves them from memory and reads the
// rest (the header tables of a Basis file) from the file.
struct StagedRange {
    std::uint64_t base = 0;
    std::vector<std::uint8_t> bytes;
};

}  // namespace

AssetStreaming::AssetStreaming(Assets& assets) : assets_(assets), io_(nullptr, LoadTrace::kNoOwner) {}

AssetStreaming::~AssetStreaming() {
    io_.cancel_all();
    for (auto& [t, s] : entries_) {
        s->asset->stream = nullptr;
        s->asset->streamSerial = 0;
    }
}

void AssetStreaming::set_budget(std::uint64_t bytes, std::uint64_t uploadPerFrame) {
    streamer_.set_budget(bytes);
    uploadPerFrame_ = uploadPerFrame;
}

bool AssetStreaming::import_settings(const std::string& path, int& priority) {
    const std::uint64_t version = assets::manifest_version();
    if (!defaultsRead_ || version != manifestVersion_) {  // once per change of assets.json, not per texture
        const Json manifest = assets::manifest();
        const Json settings = assets::import_settings(manifest, "");
        defaultMode_.clear();
        defaultPriority_ = 0;
        if (const auto d = manifest.find("defaults"); d != manifest.end() && d->is_object())
            if (const auto k = d->find("texture"); k != d->end() && k->is_object()) {
                if (const auto m = k->find("streaming"); m != k->end() && m->is_string())
                    defaultMode_ = m->get<std::string>();
                if (const auto p = k->find("streamingPriority"); p != k->end() && p->is_number())
                    defaultPriority_ = int(std::clamp(p->get<double>(), -100.0, 100.0));
            }
        manifestVersion_ = version;
        defaultsRead_ = true;
    }
    std::string mode = defaultMode_;
    priority = defaultPriority_;
    const Json entry = assets::entry(path);
    if (const auto i = entry.find("import"); i != entry.end() && i->is_object()) {
        if (const auto m = i->find("streaming"); m != i->end() && m->is_string()) mode = m->get<std::string>();
        if (const auto p = i->find("streamingPriority"); p != i->end() && p->is_number())
            priority = int(std::clamp(p->get<double>(), -100.0, 100.0));
    }
    return mode != "never";
}

Result<TranscodedTexture> AssetStreaming::read_levels(const Ktx2Reader& read, const Ktx2Info& info, int first,
                                                      gpu::PixelFormat format, const ImportLimits& limits,
                                                      const std::string& name) {
    if (info.raw()) return read_raw_texture(read, info, first, limits, name);
    auto slice = slice_ktx2(read, info, first, name);
    if (!slice) return slice.error();
    return transcode_ktx2_as(slice->data(), slice->size(), format, limits, name);
}

Result<TranscodedTexture> AssetStreaming::read_pages(const Ktx2Reader& read, const VtInfo& info, int base, int first,
                                                     bool srgb, const ImportLimits& limits, const std::string& name) {
    auto chain = vt_page_chain(read, info, base, first, srgb, limits, name);
    if (!chain) return chain.error();
    TranscodedTexture out;
    out.width = chain->front().width;
    out.height = chain->front().height;
    out.smallest = chain->back();
    out.levels.reserve(chain->size());
    for (Image& level : *chain) out.levels.push_back(std::move(level.rgba));
    return out;
}

bool AssetStreaming::adopt_pages(TextureAsset& t, const std::string& path, const std::string& file,
                                 std::shared_ptr<const VtInfo> info, int base, bool srgb) {
    int priority = 0;
    if (!import_settings(path, priority)) return false;
    auto s = std::make_unique<StreamedTexture>();
    s->key = path;
    s->width = info->level_width(base);
    s->height = info->level_height(base);
    s->levels = full_mip_levels(s->width, s->height);
    s->priority = priority;
    set_level_bytes(*s, 0);
    s->resident = s->tail;
    s->asset = &t;
    s->file = file;
    s->pages = std::move(info);
    s->base = base;
    s->srgb = srgb;
    t.stream = s.get();
    t.streamSerial = ++serial_;
    streamer_.add(*s);
    entries_[&t] = std::move(s);
    return true;
}

std::string AssetStreaming::levels_file(const std::string& path, std::string& note) {
    std::string file = fs::extension(path) == kTextureTwinExtension ? path : path + kTextureTwinExtension;
    if (usable_texture_twin(file)) return file;
    if (!assets_.shaderCompiler_ || !derivable(path)) return {};
    file = derived_file(path);
    if (!fs::exists(file)) return {};
    note = derived_note(path, assets_.gpu_.texture_format(gpu::PixelFormat::Rgba8) != gpu::PixelFormat::Rgba8);
    return file;
}

bool AssetStreaming::load(TextureAsset& t, const std::string& path) {
    std::string note;
    const std::string file = levels_file(path, note);
    int priority = 0;
    return !file.empty() && import_settings(path, priority) && attach(t, path, file, note, priority, false);
}

void AssetStreaming::adopt_whole(TextureAsset& t, const std::string& path) {
    if (t.stream || t.placeholder || t.atlas) return;
    std::string note;
    const std::string file = levels_file(path, note);
    int priority = 0;
    if (!file.empty() && import_settings(path, priority)) attach(t, path, file, note, priority, true);
}

bool AssetStreaming::attach(TextureAsset& t, const std::string& path, const std::string& file, const std::string& note,
                            int priority, bool whole) {
    const auto size = fs::file_size(file);
    if (size < 0) return false;  // the whole load says what is wrong with it
    const Ktx2Reader read = ktx2_file_reader(file);
    const ImportLimits& limits = assets_.importLimits_;
    auto info = read_ktx2_info(read, std::uint64_t(size), limits, path);
    if (!info || (!note.empty() && info->source != note)) return false;
    const int levels = int(info->levels.size());
    if (std::max(info->width, info->height) <= kStreamTailSide || levels != full_mip_levels(info->width, info->height))
        return false;
    gpu::Device& device = assets_.gpu_.device();
    gpu::PixelFormat format = gpu::PixelFormat::Rgba8;
    if (info->raw()) {
        // Mips averaged for the other colour space are made again from the whole picture, which a tail does not have.
        const bool linear = assets_.gpu_.texture_format(gpu::PixelFormat::Rgba8) != gpu::PixelFormat::Rgba8;
        if (info->srgb() != linear) return false;
    } else {
        if (!feature_on(player_features(), Feature::KTX2)) return false;
        format = ktx2_target_format(device);
    }

    auto s = std::make_unique<StreamedTexture>();
    s->key = path;
    s->width = info->width;
    s->height = info->height;
    s->levels = levels;
    s->priority = priority;
    set_level_bytes(*s, format == gpu::PixelFormat::Rgba8 ? 0 : 16);  // every block format picked has 16 bytes
    if (whole) {
        if (t.width != info->width || t.height != info->height) return false;
        s->resident = 0;
    } else {
        s->resident = s->tail;
        auto pixels = read_levels(read, *info, s->tail, format, limits, path);
        if (!pixels || !swap(t, *pixels)) return false;
        t.width = info->width;  // the picture's, whatever is resident: regions, sprite sizes and uv() work with it
        t.height = info->height;
    }
    s->asset = &t;
    s->file = file;
    s->info = std::move(*info);
    s->format = format;
    t.stream = s.get();
    t.streamSerial = ++serial_;
    streamer_.add(*s);
    entries_[&t] = std::move(s);
    return true;
}

void AssetStreaming::derive(TextureAsset& t, const std::string& path) {
    // A build with one thread would stop the frame for it; its textures come with their levels from the export.
    if (!assets_.shaderCompiler_ || !io_.threaded() || t.stream || t.placeholder || t.atlas || !derivable(path)) return;
    if (assets_.virtual_->holds(t)) return;  // its levels come from its page file
    if (std::max(t.width, t.height) <= kStreamTailSide) return;
    int priority = 0;
    if (!import_settings(path, priority)) return;
    if (usable_texture_twin(path + kTextureTwinExtension)) return;  // it has its levels: it cannot stream from them
    Derive d;
    d.asset = &t;
    d.path = path;
    d.file = derived_file(path);
    d.srgb = assets_.gpu_.texture_format(gpu::PixelFormat::Rgba8) != gpu::PixelFormat::Rgba8;
    d.note = derived_note(path, d.srgb);
    derives_.push_back(std::move(d));
}

bool AssetStreaming::deriving(const TextureAsset& t) const {
    return std::any_of(derives_.begin(), derives_.end(), [&](const Derive& d) { return d.asset == &t && !d.pinned; });
}

void AssetStreaming::update_derives() {
    for (std::size_t i = 0; i < derives_.size();) {
        Derive& d = derives_[i];
        if (i >= kMaxDerives) break;
        if (d.ticket == 0) {
            // One job at a time writes a file: that of the picture before, let go by forget(), could end after this one.
            if (std::any_of(derives_.begin(), derives_.end(),
                            [&](const Derive& o) { return &o != &d && o.ticket != 0 && o.file == d.file; })) {
                ++i;
                continue;
            }
            IoRead read = [path = d.path]() -> Result<IoFile> {
                IoFile out;
                out.path = path;
                return out;
            };
            IoDecode decode = [path = d.path, file = d.file, note = d.note, srgb = d.srgb,
                               limits = assets_.importLimits_](IoFile&) {
                IoResult r;
                auto image = load_image(path, limits);
                if (!image) {
                    r.error = image.error().message;
                    r.hint = image.error().hint;
                    return r;
                }
                RawKtx2Options options;
                options.srgb = srgb;
                options.source = note;
                const auto bytes = encode_ktx2_rgba(mip_chain(std::move(*image), srgb), options);
                if (derived_note(path, srgb) != note) {  // update_derives() asks again, of the new picture
                    r.error = "the picture changed while its levels were made";
                    return r;
                }
                const fs::UnflushedWrites unflushed;  // it is made again when it is lost
                const Result<void> written =
                    bytes ? fs::write_bytes(file, bytes->data(), bytes->size()) : Result<void>(bytes.error());
                if (!written) {
                    r.error = written.error().message;
                    r.hint = written.error().hint;
                    return r;
                }
                r.ok = true;
                return r;
            };
            d.ticket = io_.submit(std::move(read), std::move(decode));
        }
        if (!io_.ready(d.ticket)) {
            ++i;
            continue;
        }
        const IoResult r = io_.take(d.ticket);
        if (d.asset) {
            std::string now = derived_note(d.path, d.srgb);
            if (now != d.note && fs::exists(d.path)) {
                d.note = std::move(now);
                d.ticket = 0;  // the picture changed: again, of the new one
                continue;
            }
        }
        const Derive done = std::move(d);
        derives_.erase(derives_.begin() + std::ptrdiff_t(i));
        if (!done.asset) continue;  // forgotten while its job ran
        if (!r.ok) {
            FA_WARN("render", "texture '{}' stays whole: the file with its mip levels could not be made: {}. {}",
                    done.path, r.error, r.hint);
            continue;
        }
        int priority = 0;
        if (import_settings(done.path, priority) &&
            attach(*done.asset, done.path, done.file, done.note, priority, true) && done.pinned)
            streamer_.pin(*done.asset->stream);
    }
}

void AssetStreaming::forget(TextureAsset& t) {
    std::erase_if(derives_, [&](const Derive& d) { return d.asset == &t && d.ticket == 0; });
    for (Derive& d : derives_)  // its job may be writing the file: it stays until it ends, for nobody
        if (d.asset == &t) d.asset = nullptr;
    const auto it = entries_.find(&t);
    if (it == entries_.end()) return;
    cancel(*it->second);
    streamer_.remove(*it->second);
    t.stream = nullptr;
    t.streamSerial = 0;
    entries_.erase(it);
}

const StreamedTexture* AssetStreaming::find(const TextureAsset& t) const {
    const auto it = entries_.find(&t);
    return it == entries_.end() ? nullptr : it->second.get();
}

void AssetStreaming::want(StreamedTexture& s, float uvPerPixel) {
    int level = 0;
    const float texels = uvPerPixel * float(std::max(s.width, s.height));  // of level 0, under one pixel
    if (texels >= 2.0f) level = int(std::floor(std::log2(std::min(texels, 1e6f))));
    streamer_.want(s, level);
}

void AssetStreaming::pin(TextureAsset& t) {
    if (!t.stream) {
        for (Derive& d : derives_)
            if (d.asset == &t) d.pinned = true;
        return;
    }
    StreamedTexture& s = *t.stream;
    if (s.pinned) return;
    streamer_.pin(s);
    if (s.resident > 0) load_now(s, 0);
}

bool AssetStreaming::swap(TextureAsset& t, const TranscodedTexture& levels) {
    TextureAsset next;
    next.path = t.path;
    if (!assets_.upload_transcoded(next, levels)) return false;
    gpu::Device& device = assets_.gpu_.device();
    // The device keeps an image until the frames that use it are done.
    if (t.view.id) device.destroy_view(t.view);
    if (t.image.id) device.destroy_image(t.image);
    t.image = next.image;
    t.view = next.view;
    t.bytes = next.bytes;
    t.format = next.format;
    t.enc = next.enc;
    std::copy(next.average, next.average + 3, t.average);
    return true;
}

void AssetStreaming::failed(StreamedTexture& s, const std::string& message, const std::string& hint) {
    streamer_.fail(s);
    assets_.note_failure("texture", s.key,
                         std::format("texture '{}': its finer mip levels could not be read from '{}': {}. It keeps the "
                                     "levels it has.",
                                     s.key, s.file, message),
                         hint.empty() ? "Export the project again, or set \"streaming\": \"never\" for this texture."
                                      : hint);
}

void AssetStreaming::cancel(StreamedTexture& s) {
    if (s.pending < 0) return;
    io_.cancel(s.ticket);
    streamer_.cancelled(s);
    std::erase(loading_, &s);
}

bool AssetStreaming::load_now(StreamedTexture& s, int level) {
    cancel(s);
    if (s.failed) return false;
    const Ktx2Reader bytes = ktx2_file_reader(s.file);
    const auto pixels = s.pages ? read_pages(bytes, *s.pages, s.base, level, s.srgb, assets_.importLimits_, s.key)
                                : read_levels(bytes, s.info, level, s.format, assets_.importLimits_, s.key);
    if (!pixels) {
        failed(s, pixels.error().message, pixels.error().hint);
        return false;
    }
    if (!swap(*s.asset, *pixels)) {
        failed(s, "the GPU rejected the texture", "");
        return false;
    }
    streamer_.force(s, level);
    return true;
}

void AssetStreaming::start(StreamedTexture& s) {
    const int first = s.target;
    if (s.pages) {
        IoRead read = [file = s.file]() -> Result<IoFile> { return IoFile{file, {}}; };
        IoDecode decode = [file = s.file, info = s.pages, base = s.base, first, srgb = s.srgb,
                           limits = assets_.importLimits_, name = s.key](IoFile&) {
            IoResult r;
            auto pixels = read_pages(ktx2_file_reader(file), *info, base, first, srgb, limits, name);
            if (!pixels) {
                r.error = pixels.error().message;
                r.hint = pixels.error().hint;
                return r;
            }
            r.ok = true;
            r.value = std::make_shared<TranscodedTexture>(std::move(*pixels));
            return r;
        };
        streamer_.loading(s, first);
        s.ticket = io_.submit(std::move(read), std::move(decode));
        loading_.push_back(&s);
        return;
    }
    // The levels [first, end) lie together in the file (KTX2 stores the smallest first).
    std::uint64_t lo = s.info.levels[std::size_t(first)].offset, hi = 0;
    for (std::size_t i = std::size_t(first); i < s.info.levels.size(); ++i) {
        const Ktx2Info::Level& l = s.info.levels[i];
        lo = std::min(lo, l.offset);
        hi = std::max(hi, l.offset + l.length);
    }
    auto staged = std::make_shared<StagedRange>();
    staged->base = lo;
    IoRead read = [staged, file = s.file, size = hi - lo]() -> Result<IoFile> {
        auto bytes = ktx2_file_reader(file)(staged->base, size);
        if (!bytes) return bytes.error();
        staged->bytes = std::move(*bytes);
        IoFile out;
        out.path = file;
        return out;
    };
    IoDecode decode = [staged, file = s.file, info = s.info, first, format = s.format, limits = assets_.importLimits_,
                       name = s.key](IoFile&) {
        const Ktx2Reader fallback = ktx2_file_reader(file);
        const Ktx2Reader reader = [&](std::uint64_t offset, std::uint64_t count) -> Result<std::vector<std::uint8_t>> {
            const std::uint64_t have = staged->bytes.size();
            if (offset < staged->base || offset - staged->base > have || count > have - (offset - staged->base))
                return fallback(offset, count);
            const auto begin = staged->bytes.begin() + std::ptrdiff_t(offset - staged->base);
            return std::vector<std::uint8_t>(begin, begin + std::ptrdiff_t(count));
        };
        IoResult r;
        auto pixels = read_levels(reader, info, first, format, limits, name);
        if (!pixels) {
            r.error = pixels.error().message;
            r.hint = pixels.error().hint;
            return r;
        }
        r.ok = true;
        r.value = std::make_shared<TranscodedTexture>(std::move(*pixels));
        return r;
    };
    streamer_.loading(s, first);
    s.ticket = io_.submit(std::move(read), std::move(decode));
    loading_.push_back(&s);
}

void AssetStreaming::update() {
    std::uint64_t uploaded = 0;
    for (std::size_t i = 0; i < loading_.size();) {
        StreamedTexture& s = *loading_[i];
        // Without an IO thread (one-threaded web build) a read happens when it is taken: one a frame.
        if (io_.threaded() ? !io_.ready(s.ticket) : uploaded > 0) {
            ++i;
            continue;
        }
        if (uploaded > 0 && uploaded >= uploadPerFrame_) break;
        const int level = s.pending;
        IoResult r = io_.take(s.ticket);
        loading_.erase(loading_.begin() + std::ptrdiff_t(i));
        if (!r.ok) {
            failed(s, r.error, r.hint);
            continue;
        }
        const auto& pixels = *std::static_pointer_cast<TranscodedTexture>(r.value);
        if (!swap(*s.asset, pixels)) {
            failed(s, "the GPU rejected the texture", "");
            continue;
        }
        uploaded += s.asset->bytes;
        streamer_.loaded(s, level);
    }
    update_derives();
    streamer_.begin_frame();
    std::uint64_t started = 0;
    while (loading_.size() < kMaxReads) {
        StreamEntry* e = streamer_.next(started, uploadPerFrame_);
        if (!e) break;
        started += e->from[std::size_t(e->target)];
        start(static_cast<StreamedTexture&>(*e));
    }
}

int AssetStreaming::complete() {
    int changed = 0;
    for (StreamEntry* e : streamer_.touched())
        if (e->resident > 0 && load_now(static_cast<StreamedTexture&>(*e), 0)) ++changed;
    return changed;
}

void AssetStreaming::release_all() {
    for (auto& [t, s] : entries_) {
        if (s->resident > 0) load_now(*s, 0);
        cancel(*s);
        streamer_.remove(*s);
        s->asset->stream = nullptr;
    }
    entries_.clear();
    loading_.clear();
}

}  // namespace fa::render
