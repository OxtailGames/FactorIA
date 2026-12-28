#include "image_layer_thumb.h"

#include <algorithm>
#include <bit>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <functional>
#include <map>
#include <vector>

#include "fa/tooling/asset_import.h"
#include "fa/tooling/pixel_art.h"
#include "fa/tooling/project_fs.h"

namespace fa::editor {

namespace {

// Kinds whose picture scales: the rest (text, vectors, gradients, tiles, anything with masks or operations, whose numbers
// are in pixels) is composed at full size.
bool scales(const ImageLayer& l) {
    if (!l.masks.empty() || !l.adjustments.empty() || !l.effects.empty()) return false;
    switch (l.kind) {
        case ImageLayerKind::Pixels:
        case ImageLayerKind::Provider:
        case ImageLayerKind::Indexed:
        case ImageLayerKind::Fill: return true;
        case ImageLayerKind::Group:
            return std::all_of(l.children.begin(), l.children.end(), [](const ImageLayer& c) { return scales(c); });
        default: return false;
    }
}

int scaled(int v, double scale) { return static_cast<int>(std::lround(static_cast<double>(v) * scale)); }

// The area average of `source` at `width` x `height`, weighted by alpha.
Image shrunk(const Image& source, int width, int height) {
    Image out;
    out.width = width;
    out.height = height;
    out.rgba.assign(std::size_t(width) * std::size_t(height) * 4, 0);
    for (int y = 0; y < height; ++y) {
        const int y0 = int(std::int64_t(y) * source.height / height);
        const int y1 = std::max(y0 + 1, int(std::int64_t(y + 1) * source.height / height));
        for (int x = 0; x < width; ++x) {
            const int x0 = int(std::int64_t(x) * source.width / width);
            const int x1 = std::max(x0 + 1, int(std::int64_t(x + 1) * source.width / width));
            std::uint64_t sum[3] = {0, 0, 0}, alpha = 0;
            for (int sy = y0; sy < y1; ++sy) {
                const std::uint8_t* p = &source.rgba[(std::size_t(sy) * source.width + x0) * 4];
                for (int sx = x0; sx < x1; ++sx, p += 4) {
                    for (int c = 0; c < 3; ++c) sum[c] += std::uint64_t(p[c]) * p[3];
                    alpha += p[3];
                }
            }
            if (alpha == 0) continue;
            std::uint8_t* d = &out.rgba[(std::size_t(y) * width + x) * 4];
            for (int c = 0; c < 3; ++c) d[c] = static_cast<std::uint8_t>((sum[c] + alpha / 2) / alpha);
            const std::uint64_t count = std::uint64_t(x1 - x0) * std::uint64_t(y1 - y0);
            d[3] = static_cast<std::uint8_t>((alpha + count / 2) / count);
        }
    }
    return out;
}

// The layers of the small document, with the pictures that stand in for their sources.
struct Shrinker {
    const ImageDocument& doc;  // the shell
    const ImageRenderOptions& options;
    double scale = 1;
    int frame = 0;
    std::map<std::string, Image> pictures;
    bool failed = false;

    Image load(const std::string& rel) {
        if (options.pictures) {
            const auto found = options.pictures->find(rel);
            if (found != options.pictures->end()) return found->second;
        }
        const auto path = resolve_project_path(options.projectDir, rel);
        const ImportLimits limits = import_limits_of_project(options.projectDir);
        std::error_code ec;
        const std::uintmax_t size = path.ok() ? std::filesystem::file_size(*path, ec) : 0;
        if (!path.ok() || ec || size == 0 || size > limits.maxFileBytes) return {};
        std::vector<std::uint8_t> bytes(static_cast<std::size_t>(size));
        std::ifstream in(*path, std::ios::binary);
        if (!in.read(reinterpret_cast<char*>(bytes.data()), static_cast<std::streamsize>(bytes.size()))) return {};
        auto image = decode_image(bytes.data(), bytes.size(), limits, rel);
        return image ? std::move(*image) : Image{};
    }

    // The layer's source becomes `image`, already at the thumbnail's scale. An empty one draws nothing.
    void stand_in(ImageLayer& l, Image image) {
        if (image.empty()) image = Image{1, 1, {0, 0, 0, 0}};
        l.kind = ImageLayerKind::Pixels;
        l.source = "thumb:" + std::to_string(pictures.size());
        pictures.emplace(l.source, std::move(image));
    }

    ImageLayer shrink(const ImageLayer& from) {
        ImageLayer l = from;
        l.x = scaled(from.x, scale);
        l.y = scaled(from.y, scale);
        if (l.width > 0) l.width = std::max(1, scaled(from.width, scale));
        if (l.height > 0) l.height = std::max(1, scaled(from.height, scale));
        if (from.kind == ImageLayerKind::Group) {
            for (ImageLayer& child : l.children) child = shrink(child);
            return l;
        }
        if (from.kind == ImageLayerKind::Fill) return l;
        if (from.kind == ImageLayerKind::Provider) {  // one picture in every frame, no cels
            const Image full = load(from.source);
            if (full.empty()) failed = true;
            stand_in(l, full.empty() ? Image{}
                                     : shrunk(full, std::max(1, scaled(full.width, scale)),
                                              std::max(1, scaled(full.height, scale))));
            return l;
        }
        const ImageCelView cel = image_layer_cel(from, frame);
        l.cels.clear();
        l.hasCels = false;
        l.rows.clear();
        l.x = scaled(cel.x, scale);
        l.y = scaled(cel.y, scale);
        l.opacity *= cel.opacity;
        Image full;
        if (!cel.empty && from.kind == ImageLayerKind::Indexed && cel.rows && !cel.rows->empty()) {
            const std::vector<std::string>& rows = *cel.rows;
            full.width = static_cast<int>(rows.front().size());
            full.height = static_cast<int>(rows.size());
            full.rgba.assign(std::size_t(full.width) * std::size_t(full.height) * 4, 0);
            for (int y = 0; y < full.height; ++y)
                for (int x = 0; x < full.width && x < static_cast<int>(rows[std::size_t(y)].size()); ++x) {
                    const int index = pixel_char_index(rows[std::size_t(y)][std::size_t(x)]);
                    if (index < 0 || index >= static_cast<int>(doc.palette.size())) continue;
                    const auto& colour = doc.palette.entries[std::size_t(index)].rgb;
                    std::uint8_t* d = &full.rgba[(std::size_t(y) * full.width + x) * 4];
                    for (int c = 0; c < 3; ++c) d[c] = static_cast<std::uint8_t>(colour[std::size_t(c)]);
                    d[3] = 255;
                }
        } else if (!cel.empty && from.kind != ImageLayerKind::Indexed && cel.source && !cel.source->empty()) {
            full = load(*cel.source);
            if (full.empty()) failed = true;
        }
        if (full.empty())
            stand_in(l, Image{});
        else
            stand_in(l, shrunk(full, std::max(1, scaled(full.width, scale)), std::max(1, scaled(full.height, scale))));
        return l;
    }
};

ImageLayer alone(const ImageLayer& layer) {
    ImageLayer l = layer;
    l.visible = true;
    l.opacity = 1.0f;
    l.clip = false;
    l.blend = ImageBlend::Normal;
    return l;
}

std::uint64_t mixed(std::uint64_t seed, std::uint64_t value) {
    return seed ^ (value + 0x9e3779b97f4a7c15ull + (seed << 6) + (seed >> 2));
}

bool names_a_file(const std::string& s) {
    if (s.size() < 5 || s.size() > 1024) return false;
    std::string end = s.substr(s.size() - 4);
    for (char& c : end)
        if (c >= 'A' && c <= 'Z') c = static_cast<char>(c - 'A' + 'a');
    return end == ".png" || end == ".jpg" || end == "jpeg" || end == ".svg" || end == ".ttf" || end == ".otf" ||
           end == ".tga" || end == ".bmp";
}

void mix_files(const Json& value, const std::string& projectDir, std::uint64_t& stamp) {
    if (value.is_structured()) {
        for (const auto& item : value) mix_files(item, projectDir, stamp);
        return;
    }
    if (!value.is_string()) return;
    const std::string& text = value.get_ref<const std::string&>();
    if (!names_a_file(text)) return;
    const auto path = resolve_project_path(projectDir, text);
    if (!path.ok()) return;
    std::error_code ec;
    const auto time = std::filesystem::last_write_time(*path, ec);
    if (!ec) stamp = mixed(stamp, static_cast<std::uint64_t>(time.time_since_epoch().count()));
    const std::uintmax_t size = std::filesystem::file_size(*path, ec);
    if (!ec) stamp = mixed(stamp, static_cast<std::uint64_t>(size));
}

}  // namespace

Image image_layer_thumb(const ImageDocument& shell, const ImageLayer& layer, const ImageRenderOptions& options,
                        int maxSide) {
    ImageDocument doc = shell;
    ImageRenderOptions o = options;
    o.onion.reset();
    const int longest = std::max(shell.width, shell.height);
    if (scales(layer) && longest > maxSide && maxSide > 0) {
        Shrinker shrinker{shell, options};
        shrinker.scale = static_cast<double>(maxSide) / longest;
        shrinker.frame = options.frame;
        doc.layers = {shrinker.shrink(alone(layer))};
        if (shrinker.failed) return {};
        doc.width = std::max(1, scaled(shell.width, shrinker.scale));
        doc.height = std::max(1, scaled(shell.height, shrinker.scale));
        doc.frames.clear();
        o.frame = 0;
        o.pictures = &shrinker.pictures;
        Result<ImageRender> made = composite_image_document(doc, o);
        return made ? std::move(made.value().image) : Image{};
    }
    doc.layers = {alone(layer)};
    Result<ImageRender> made = composite_image_document(doc, o);
    return made ? std::move(made.value().image) : Image{};
}

std::uint64_t image_layer_seed(const ImageDocument& doc, int frame) {
    std::uint64_t seed = static_cast<std::uint64_t>(frame) * 1000003u + static_cast<std::uint64_t>(doc.width) * 65537u +
                         static_cast<std::uint64_t>(doc.height);
    for (const auto& entry : doc.palette.entries)
        for (const std::uint8_t c : entry.rgb) seed = seed * 31u + c;
    if (doc.background)
        for (const float c : {doc.background->r, doc.background->g, doc.background->b, doc.background->a})
            seed = seed * 31u + 1u + std::bit_cast<std::uint32_t>(c);
    return seed;
}

std::uint64_t image_layer_stamp(const Json& layer, const std::string& projectDir, std::uint64_t seed) {
    std::uint64_t stamp = mixed(seed, static_cast<std::uint64_t>(std::hash<Json>{}(layer)));
    mix_files(layer, projectDir, stamp);
    return stamp;
}

}  // namespace fa::editor
