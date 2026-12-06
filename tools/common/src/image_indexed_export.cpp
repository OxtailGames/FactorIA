// image.export {indexed: true}: the picture as an indexed PNG (colour type 3) whose palette order is the one an artist or a runtime
// palette lookup expects. Which palette: the one given to the command, else the document's own, else the picture's colours.
#include <format>
#include <unordered_map>

#include "fa/core/dither.h"
#include "fa/core/strings.h"
#include "image_edit.h"

namespace fa::imgedit {

namespace {

std::uint32_t key_of(std::uint8_t r, std::uint8_t g, std::uint8_t b, std::uint8_t a) {
    return (std::uint32_t(r) << 24) | (std::uint32_t(g) << 16) | (std::uint32_t(b) << 8) | a;
}

int bit_depth_for(std::size_t colours) { return colours <= 2 ? 1 : colours <= 4 ? 2 : colours <= 16 ? 4 : 8; }

}  // namespace

IndexedExport make_indexed_png(const Image& img, const Palette* docPalette, const Palette* argPalette,
                               DitherMethod method, float strength, const char* cmd) {
    const std::size_t pixels = std::size_t(img.width) * std::size_t(img.height);
    std::size_t transparent = 0;
    for (std::size_t i = 0; i < pixels; ++i) transparent += img.rgba[i * 4 + 3] == 0 ? 1 : 0;

    Palette palette;
    std::vector<std::uint8_t> indices(pixels, 0);
    IndexedExport out;

    const auto add_transparent = [&](const char* pointer) -> std::uint8_t {
        if (palette.colors.size() >= kMaxPaletteColors)
            assets_detail::arg_error(
                cmd, pointer,
                "the palette already has 256 colours and the picture has transparent pixels, which need an entry of "
                "their own (an indexed PNG holds 256).",
                "Use a palette of at most 255 colours, or export without `indexed`.");
        palette.colors.push_back({0, 0, 0, 0});
        return std::uint8_t(palette.colors.size() - 1);
    };

    if (argPalette != nullptr) {
        palette = *argPalette;
        palette.colors.resize(std::min(palette.colors.size(), kMaxPaletteColors));
        if (argPalette->colors.size() > kMaxPaletteColors)
            assets_detail::arg_error(cmd, "/palette", "the palette has more than 256 colours.",
                                     "An indexed PNG holds 256 colours; use a smaller palette.");
        auto mapped = quantize_indices(img, palette, method, strength);
        if (!mapped) assets_detail::arg_error(cmd, "/palette", mapped.error().message, mapped.error().hint);
        std::uint8_t clear = 0;
        if (transparent > 0) clear = add_transparent("/palette");
        for (std::size_t i = 0; i < pixels; ++i) indices[i] = (*mapped)[i] < 0 ? clear : std::uint8_t((*mapped)[i]);
        out.source = "palette argument";
    } else if (docPalette != nullptr && !docPalette->empty()) {
        palette = *docPalette;
        std::unordered_map<std::uint32_t, std::uint8_t> exact;
        for (std::size_t i = palette.colors.size(); i-- > 0;)  // the first of two equal entries wins
            exact[key_of(palette.colors[i].r, palette.colors[i].g, palette.colors[i].b, 255)] = std::uint8_t(i);
        std::uint8_t clear = 0;
        if (transparent > 0) clear = add_transparent("/indexed");
        std::size_t outside = 0, firstAt = 0;
        for (std::size_t i = 0; i < pixels; ++i) {
            const std::uint8_t* p = &img.rgba[i * 4];
            if (p[3] == 0) {
                indices[i] = clear;
                continue;
            }
            const auto it = exact.find(key_of(p[0], p[1], p[2], p[3]));
            if (it == exact.end()) {
                if (outside++ == 0) firstAt = i;
                continue;
            }
            indices[i] = it->second;
        }
        if (outside > 0) {
            const std::uint8_t* p = &img.rgba[firstAt * 4];
            assets_detail::arg_error(
                cmd, "/indexed",
                std::format("{} pixels are not a colour of the document's palette (the first, at {},{}, is "
                            "#{:02x}{:02x}{:02x} with alpha {}); an indexed PNG can only hold the palette's colours.",
                            outside, firstAt % std::size_t(img.width), firstAt / std::size_t(img.width), p[0], p[1],
                            p[2], p[3]),
                "Export with `palette` (a built-in name, \"style\" or a list of colours) to map the picture to a "
                "palette, with `dither` if wanted, or use scale 1 / filter nearest and no half-transparent pixels.");
        }
        out.source = "document palette";
    } else {
        std::unordered_map<std::uint32_t, std::uint8_t> seen;
        for (std::size_t i = 0; i < pixels; ++i) {
            const std::uint8_t* p = &img.rgba[i * 4];
            const std::uint32_t key = p[3] == 0 ? 0u : key_of(p[0], p[1], p[2], p[3]);
            auto it = seen.find(key);
            if (it == seen.end()) {
                if (palette.colors.size() >= kMaxPaletteColors) {
                    std::size_t distinct = palette.colors.size();
                    std::unordered_map<std::uint32_t, bool> all;
                    for (std::size_t k = 0; k < pixels; ++k) {
                        const std::uint8_t* q = &img.rgba[k * 4];
                        all[q[3] == 0 ? 0u : key_of(q[0], q[1], q[2], q[3])] = true;
                    }
                    distinct = all.size();
                    assets_detail::arg_error(
                        cmd, "/indexed",
                        std::format("the picture has {} different colours and an indexed PNG holds 256.", distinct),
                        "Quantize first: pass `palette` here (a built-in name such as \"pc16\", \"style\" or a list of "
                        "colours) with an optional `dither`, or add {\"type\":\"quantize\",\"maxColors\":256} to the "
                        "layer's adjustments (image.layer.set).");
                }
                palette.colors.push_back(p[3] == 0 ? PaletteColor{0, 0, 0, 0} : PaletteColor{p[0], p[1], p[2], p[3]});
                it = seen.emplace(key, std::uint8_t(palette.colors.size() - 1)).first;
            }
            indices[i] = it->second;
        }
        out.source = "picture colours";
    }
    out.colours = int(palette.colors.size());
    out.bitDepth = bit_depth_for(palette.colors.size());
    out.palette = std::move(palette);
    out.png = encode_png_indexed(img.width, img.height, indices, out.palette);
    if (out.png.empty()) assets_detail::fail("failed", "The indexed PNG could not be encoded.", "Report this picture.");
    return out;
}

}  // namespace fa::imgedit
