// The palette readers of fa/core/palette.h on bytes somebody else wrote (a .pal, .gpl or .hex file, or a picture): every input is
// a palette of 1 to 256 colours or an error that says what is wrong, never a crash or a read past the input. A palette that was
// accepted is used the way the engine uses it: every colour is found again by the nearest-colour search, and an indexed PNG made
// from it decodes to the same colours, and a plane of arbitrary floats (NaN, infinities) quantized with it keeps its indices inside it.
//
// Input: byte 0 picks the entry point (0 and 4: the content decides, with a file name that has no extension or a .pal, .gpl, .hex or
// .png one; 1: the JASC reader; 2: the GIMP reader; 3: the hex reader), the rest is the file.
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <string>
#include <vector>

#include "fa/core/dither.h"
#include "fa/core/image.h"
#include "fa/core/palette.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    if (size < 1) return 0;
    const std::uint8_t pick = data[0];
    const std::uint8_t* body = data + 1;
    const std::size_t bodySize = size - 1;
    const std::string_view text = fa::fuzz::as_text(body, bodySize);

    static const char* const hints[] = {"", "p.pal", "p.gpl", "p.hex", "p.png"};
    fa::Result<fa::Palette> palette = fa::make_error("unused");
    switch (pick % 5) {
        case 1: palette = fa::parse_palette_jasc(text, "fuzz.pal"); break;
        case 2: palette = fa::parse_palette_gpl(text, "fuzz.gpl"); break;
        case 3: palette = fa::parse_palette_hex(text, "fuzz.hex"); break;
        default: palette = fa::load_palette({body, bodySize}, hints[(pick / 5) % 5]); break;
    }
    if (!palette) {
        if (palette.error().message.empty()) fa::fuzz::fail("a palette reader failed without a message");
        return 0;
    }
    if (palette->empty() || palette->size() > fa::kMaxPaletteColors)
        fa::fuzz::fail("a palette of 0 or more than 256 colours was accepted");
    for (std::size_t i = 0; i < palette->size(); ++i) {
        const fa::PaletteColor& c = palette->colors[i];
        const int found = fa::nearest_index(*palette, c.r, c.g, c.b);
        if (found < 0 || std::size_t(found) > i ||
            !(palette->colors[std::size_t(found)].r == c.r && palette->colors[std::size_t(found)].g == c.g &&
              palette->colors[std::size_t(found)].b == c.b))
            fa::fuzz::fail("a colour of the palette is not its own nearest colour (or its first twin)");
    }
    std::vector<std::uint8_t> indices(4);
    for (std::size_t i = 0; i < indices.size(); ++i)
        indices[i] = std::uint8_t((bodySize > i ? body[i] : i) % palette->size());
    const auto png = fa::encode_png_indexed(2, 2, indices, *palette);
    if (png.empty()) fa::fuzz::fail("an indexed PNG of a valid palette was not written");
    const auto img = fa::decode_image(png.data(), png.size());
    if (!img) fa::fuzz::fail("the indexed PNG does not decode");
    for (std::size_t i = 0; i < indices.size(); ++i) {
        const fa::PaletteColor& c = palette->colors[indices[i]];
        const std::uint8_t* px = &img->rgba[i * 4];
        if (px[0] != c.r || px[1] != c.g || px[2] != c.b || px[3] != c.a)
            fa::fuzz::fail("the indexed PNG decodes to other colours");
    }
    // Quantize a small plane whose floats are the input's own bytes (so NaN, infinities and huge numbers occur) with a method and a
    // strength taken from the input: every index must stay inside the palette, and a pixel that was written has its entry's colour.
    constexpr int kW = 6, kH = 4;
    std::vector<float> plane(std::size_t(kW) * kH * 4, 0.5f);
    for (std::size_t i = 0; i < plane.size() && (i + 1) * 4 <= bodySize; ++i) std::memcpy(&plane[i], body + i * 4, 4);
    fa::QuantizeParams params;
    params.method = fa::DitherMethod(pick % (int(fa::DitherMethod::Stucki) + 1));
    if (bodySize >= 4) std::memcpy(&params.strength, body, 4);
    std::vector<std::int16_t> out(std::size_t(kW) * kH, std::int16_t(-1));
    const std::vector<float> before = plane;
    fa::quantize_plane(plane, kW, kH, *palette, params, out);
    for (std::size_t i = 0; i < out.size(); ++i) {
        if (out[i] >= std::int16_t(palette->size())) fa::fuzz::fail("quantize_plane gave an index outside the palette");
        // A pixel with alpha > 0 is always mapped, even when its colour is NaN; any other pixel (alpha <= 0 or NaN) is left alone
        // by every method (dither.cpp skips !(alpha > 0)).
        const bool visible = before[i * 4 + 3] > 0.0f;
        if (visible && out[i] < 0) fa::fuzz::fail("quantize_plane left a visible pixel (alpha > 0) unmapped");
        if (!visible && out[i] >= 0) fa::fuzz::fail("quantize_plane mapped a pixel whose alpha is not above 0");
    }
    return 0;
}
