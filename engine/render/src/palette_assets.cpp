// The GPU side of the palette effect (PostProcess.palette*): the nearest-colour table of a palette and the matrix of an ordered dither,
// made on first use and released when no frame asks for them. The CPU side is post_palette.h.
#include <algorithm>
#include <format>

#include "fa/core/fs.h"
#include "fa/core/ktx2_file.h"
#include "fa/core/log.h"
#include "fa/core/palette.h"
#include "fa/core/strings.h"
#include "post_palette.h"
#include "render_internal.h"

namespace fa::render {

namespace {
// A palette file larger than this is refused before it is read (a .png palette is decoded, and a table of 256 colours needs a few KB).
constexpr std::int64_t kMaxPaletteFileBytes = std::int64_t(16) << 20;
}  // namespace

void Assets::destroy_palette(PaletteAsset& p) {
    if (p.view.id) gpu_.device().destroy_view(p.view);
    if (p.image.id) gpu_.device().destroy_image(p.image);
    p.view = {};
    p.image = {};
}

void Assets::destroy_dither(DitherAsset& d) {
    if (d.view.id) gpu_.device().destroy_view(d.view);
    if (d.image.id) gpu_.device().destroy_image(d.image);
    d.view = {};
    d.image = {};
}

void Assets::drop_idle_palettes() {
    for (auto it = palettes_.begin(); it != palettes_.end();) {
        if (it->second->view.id != 0 && useTick_ - it->second->tick > kPaletteKeepFrames) {
            destroy_palette(*it->second);
            it = palettes_.erase(it);
        } else {
            ++it;
        }
    }
    for (auto it = dithers_.begin(); it != dithers_.end();) {
        if (useTick_ - it->second->tick > kPaletteKeepFrames) {
            destroy_dither(*it->second);
            it = dithers_.erase(it);
        } else {
            ++it;
        }
    }
}

std::size_t Assets::palette_resources() const {
    std::size_t n = 0;
    for (const auto& [k, p] : palettes_) n += p->view.id != 0 ? 1 : 0;
    for (const auto& [k, d] : dithers_) n += d->view.id != 0 ? 1 : 0;
    return n;
}

const PaletteAsset* Assets::palette(const std::string& nameIn) {
    const std::string name = nameIn.empty() ? std::string(kDefaultPalette) : nameIn;
    const Palette* builtin = builtin_palette(name);
    std::string key = builtin ? to_lower(name) : fs::normalize(name);
    if (key.empty()) key = name;
    bool secondTry = false;  // the slot's first read or parse failed: this is the one retry, its failure is final
    PaletteAsset* slotPtr = nullptr;
    if (auto it = palettes_.find(key); it != palettes_.end()) {
        it->second->tick = useTick_;
        if (it->second->view.id) return it->second.get();
        if (!it->second->retryPending)
            return nullptr;  // a failed load stays in the cache: one error, no read every frame
        it->second->retryPending = false;
        secondTry = true;
        slotPtr = it->second.get();
    } else {
        auto slot = std::make_unique<PaletteAsset>();
        slotPtr = slot.get();
        slot->key = key;
        slot->tick = useTick_;
        palettes_[key] = std::move(slot);
    }
    PaletteAsset& p = *slotPtr;
    auto fail = [&](const std::string& message, const std::string& hint) -> const PaletteAsset* {
        note_failure("palette", key, message, hint);
        return nullptr;
    };
    Palette loaded;
    if (builtin) {
        loaded = *builtin;
    } else {
        const std::string file = picture_file(key);
        if (!fs::exists(file)) {
            const bool looksLikeFile = key.find('/') != std::string::npos || key.find('.') != std::string::npos;
            if (!looksLikeFile)
                return fail(
                    std::format("PostProcess.palette '{}' is not a built-in palette and no file has that name.", key),
                    did_you_mean(key, builtin_palette_names()) +
                        " Or set it to the project path of a .pal, .gpl, .hex or .png palette file.");
            return fail("palette " + missing_hint(key, fs::extension(key)),
                        "Set PostProcess.palette to a built-in palette name or to a .pal, .gpl, .hex or .png file in "
                        "the project.");
        }
        const std::int64_t bytes = fs::file_size(file);
        if (bytes > kMaxPaletteFileBytes)
            return fail(std::format("palette '{}' is {} MB, over the {} MB a palette file may have", key, bytes >> 20,
                                    kMaxPaletteFileBytes >> 20),
                        "A palette holds at most 256 colours: a .hex or .gpl file of a few KB, or a small .png.");
        // A file that is read or parses badly is tried once more on the next ask before it is an error (an editor that saves it may
        // still be writing it when the hot reload finds it), as the LUT of the grade does.
        auto retry_once = [&](const std::string& what) {
            if (secondTry) return false;
            p.retryPending = true;
            FA_WARN("render",
                    "palette '{}' {}; trying once more on the next frame (a file that is still being written).", key,
                    what);
            return true;
        };
        auto data = fs::read_bytes(file);
        if (!data) {
            if (retry_once("could not be read: " + data.error().message)) return nullptr;
            return fail(std::format("palette '{}' could not be read: {}", key, data.error().message),
                        data.error().hint);
        }
        auto parsed = load_palette(*data, key);
        if (!parsed) {
            const std::string message = parsed.error().message, hint = parsed.error().hint;
            if (retry_once("does not load: " + message)) return nullptr;
            return fail("palette " + message, hint);
        }
        loaded = std::move(*parsed);
    }
    const PaletteLut lut = build_palette_lut(loaded);
    if (lut.size <= 0)
        return fail(std::format("palette '{}' has no colours", key), "A palette needs at least one colour.");
    gpu::ImageDesc d;
    d.width = lut.width();
    d.height = lut.height();
    d.pixelFormat = gpu::PixelFormat::Rgba8;  // the palette's own bytes: never decoded as sRGB
    d.data.mipLevels[0] = gpu::Range{lut.rgba.data(), lut.rgba.size()};
    d.label = key.c_str();
    const gpu::Image image = gpu_.device().make_image(d);
    p.image = image;
    if (gpu_.device().state(image) != gpu::ResourceState::Valid) {
        destroy_palette(p);
        return fail(std::format("palette '{}': the GPU could not make its {}x{} table", key, lut.width(), lut.height()),
                    "The GPU is short of memory.");
    }
    gpu::ViewDesc vd;
    vd.texture.image = image;
    vd.label = key.c_str();
    p.view = gpu_.device().make_view(vd);
    p.size = lut.size;
    p.cols = lut.cols;
    p.colors = lut.colors;
    p.bytes = lut.bytes();
    failures_.erase(std::remove_if(failures_.begin(), failures_.end(),
                                   [&](const Failure& f) { return f.kind == "palette" && f.path == key; }),
                    failures_.end());
    return &p;
}

const DitherAsset* Assets::dither_matrix(int method) {
    // The cache first: the matrix is looked up every frame for each camera, and building its image copies up to 16 KB.
    if (auto it = dithers_.find(method); it != dithers_.end()) {
        it->second->tick = useTick_;
        return it->second->view.id ? it->second.get() : nullptr;
    }
    const DitherImage img = dither_image(DitherMethod(std::clamp(method, 0, int(DitherMethod::Stucki))));
    if (img.size <= 0) return nullptr;
    auto slot = std::make_unique<DitherAsset>();
    slot->tick = useTick_;
    gpu::ImageDesc d;
    d.width = img.size;
    d.height = img.size;
    d.pixelFormat = gpu::PixelFormat::Rgba8;
    d.data.mipLevels[0] = gpu::Range{img.rgba.data(), img.rgba.size()};
    d.label = "palette-dither";
    slot->image = gpu_.device().make_image(d);
    if (gpu_.device().state(slot->image) == gpu::ResourceState::Valid) {
        gpu::ViewDesc vd;
        vd.texture.image = slot->image;
        vd.label = "palette-dither";
        slot->view = gpu_.device().make_view(vd);
        slot->size = img.size;
        slot->bytes = img.rgba.size();
    } else {
        destroy_dither(*slot);
    }
    DitherAsset* out = slot.get();
    dithers_[method] = std::move(slot);
    return out->view.id ? out : nullptr;
}

}  // namespace fa::render
