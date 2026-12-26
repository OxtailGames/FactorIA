// Loading font files (built-in or from the project) and decoding UTF-8 text.
#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <format>

#include "embedded_fonts.h"
#include "fa/render/builtin_fonts.h"
#include "fa/core/fs.h"
#include "fa/core/load_trace.h"
#include "fa/core/strings.h"
#include "fa/core/utf8.h"
#include "font_internal.h"

namespace fa::render {

namespace {
const std::vector<std::string>& builtin_names() {
    static const std::vector<std::string> names = [] {
        std::vector<std::string> out;
        for (const BuiltinFont& f : builtin_fonts()) out.push_back(f.name);
        return out;
    }();
    return names;
}
}  // namespace

FontFace::~FontFace() {
    if (hbFont) hb_font_destroy(hbFont);
    if (hbFace) hb_face_destroy(hbFace);
    if (blob) hb_blob_destroy(blob);
}

namespace {
// floor(-v * scale) as an int: a huge scale or coordinate must not make the float-to-int conversion undefined.
int floor_clamped(float v, float scale) {
    constexpr float kLimit = float(1 << 24);
    return int(std::clamp(std::floor(-v * scale), -kLimit, kLimit));
}
}  // namespace

void FontFace::bitmap_box(int stbGlyph, float scale, float shiftX, int& x0, int& y0, int& x1, int& y1) const {
    stbtt_GetGlyphBitmapBoxSubpixel(&info, stbGlyph, scale, scale, shiftX, 0.0f, &x0, &y0, &x1, &y1);
    if (y0 != 0 || x1 <= x0 || y1 <= y0) return;  // at another row stb_truetype clamps what rises above the bitmap
    stbtt_vertex* vertices = nullptr;
    const int count = stbtt_GetGlyphShape(&info, stbGlyph, &vertices);
    int top = 0;
    for (int i = 0; i < count; ++i) {
        const stbtt_vertex& v = vertices[i];
        top = std::min(top, floor_clamped(float(v.y), scale));
        if (v.type == STBTT_vcurve || v.type == STBTT_vcubic) top = std::min(top, floor_clamped(float(v.cy), scale));
        if (v.type == STBTT_vcubic) top = std::min(top, floor_clamped(float(v.cy1), scale));
    }
    if (vertices) stbtt_FreeShape(&info, vertices);
    y0 = top;
}

void FontFace::draw_glyph(unsigned char* out, int w, int h, int stride, float scale, float shiftX, int stbGlyph) const {
    if (w <= 0 || h <= 0) return;
    int x0 = 0, y0 = 0, x1 = 0, y1 = 0;
    bitmap_box(stbGlyph, scale, shiftX, x0, y0, x1, y1);
    stbtt_vertex* vertices = nullptr;
    const int count = stbtt_GetGlyphShape(&info, stbGlyph, &vertices);
    stbtt__bitmap bitmap{w, h, stride, out};
    stbtt_Rasterize(&bitmap, 0.35f, vertices, count, scale, scale, shiftX, 0.0f, x0, y0, 1, info.userdata);
    if (vertices) stbtt_FreeShape(&info, vertices);
}

void embolden_bitmap(unsigned char* pixels, int stride, int w0, int w, int h, float extra) {
    const int extraWhole = int(extra);
    const float frac = extra - float(extraWhole);
    for (int y = 0; y < h; ++y) {
        unsigned char* row = pixels + std::size_t(y) * std::size_t(stride);
        for (int x = w - 1; x >= 0; --x) {  // right to left: what is read has not been written yet
            float v = 0;
            for (int k = 0; k <= extraWhole; ++k)
                if (x - k >= 0 && x - k < w0) v = std::max(v, float(row[x - k]));
            if (frac > 0 && x - extraWhole - 1 >= 0 && x - extraWhole - 1 < w0)
                v = std::max(v, frac * float(row[x - extraWhole - 1]));
            row[x] = static_cast<unsigned char>(std::min(255.0f, v + 0.5f));
        }
    }
}

bool FontFace::has_glyph(std::uint32_t cp) const {
    hb_codepoint_t glyph = 0;
    return hbFont && hb_font_get_nominal_glyph(hbFont, cp, &glyph) && glyph != 0;
}

// Parses the bytes of `f` (data and size are set) with stb_truetype and HarfBuzz; `ok` is set when both accept them. The one place
// that reads a font file's content, whether the file came from the project, from the built-in set or from memory.
namespace {
std::unique_ptr<FontFace> finish_font_face(std::unique_ptr<FontFace> f, int face = 0) {
    // A collection lists one offset per face after its 12-byte header: stb_truetype reads that list without a length.
    const bool listed = face >= 0 && face < 4096 && std::uint64_t(f->size) >= 16 + 4 * std::uint64_t(face);
    const int offset = f->data && listed ? stbtt_GetFontOffsetForIndex(f->data, face)
                                         : -1;  // -1: not a font file at all (and stb would read before it)
    if (offset >= 0) {
        FontCheck check = check_font_bytes(f->data, f->size, offset);
        f->unsafeGlyphs = std::move(check.unsafeGlyphs);
        if (!check.problem.empty()) {
            f->error = std::format("'{}' is damaged: {}", f->key, check.problem);
            f->hint = "Get the font file again from where you downloaded it, or re-save it with a font editor "
                      "(FontForge, fontTools).";
            return f;
        }
    }
    if (offset < 0 || !stbtt_InitFont(&f->info, f->data, offset)) {
        f->error = std::format("'{}' is not a usable TrueType font (stb_truetype cannot parse it)", f->key);
        f->hint = "Only .ttf (and TrueType-flavoured .otf) files are supported; convert other formats.";
        return f;
    }
    f->blob = hb_blob_create(reinterpret_cast<const char*>(f->data), static_cast<unsigned>(f->size),
                             HB_MEMORY_MODE_READONLY, nullptr, nullptr);
    f->hbFace = hb_face_create(f->blob, unsigned(face));
    if (hb_face_get_glyph_count(f->hbFace) == 0) {
        f->error = std::format("'{}' is not a usable font (HarfBuzz finds no glyphs in it)", f->key);
        f->hint = "Only .ttf (and TrueType-flavoured .otf) files are supported; convert other formats.";
        return f;
    }
    f->unitsPerEm = std::max(16, int(hb_face_get_upem(f->hbFace)));
    f->hbFont = hb_font_create(f->hbFace);
    hb_font_set_scale(f->hbFont, f->unitsPerEm, f->unitsPerEm);
    f->ok = true;
    return f;
}
}  // namespace

std::unique_ptr<FontFace> load_font_face(const std::string& keyIn) {
    auto f = std::make_unique<FontFace>();
    f->key = keyIn.empty() ? "builtin" : keyIn;
    const std::string& font = f->key;
    AssetLoadScope trace("font",
                         font);  // the load trace's read and parse time (fa/core/load_trace.h); free without one
    auto init_builtin = [&](const char* name) {
        for (const auto& file : fa_render_fonts::files()) {
            // The path is relative to assets/fonts: "web/DejaVuSans.ttf" is the cut-down copy of the web player built for size.
            const std::string_view path = file.path;
            const std::size_t slash = path.rfind('/');
            if (path.substr(slash == std::string_view::npos ? 0 : slash + 1) == name) {
                f->data = reinterpret_cast<const unsigned char*>(file.data.data());
                f->size = file.data.size();
                return true;
            }
        }
        return false;
    };
    // "builtin:serif#bold" names one face of a family (Fonts::variant_face); users write the family name only.
    std::string familyName = font;
    bool wantBold = false, wantItalic = false;
    if (const auto hash = font.find('#'); hash != std::string::npos && font.rfind("builtin:", 0) == 0) {
        familyName = font.substr(0, hash);
        const std::string v = font.substr(hash + 1);
        wantBold = v == "bold" || v == "bolditalic";
        wantItalic = v == "italic" || v == "bolditalic";
    }
    const BuiltinFont* builtin =
        font == "builtin" || font.rfind("builtin:", 0) == 0 ? find_builtin_font(familyName) : nullptr;
    if (builtin && builtin->embedded) {
        init_builtin(builtin->name == "builtin" ? "DejaVuSans.ttf" : "PressStart2P-Regular.ttf");
    } else if (builtin) {
        const std::string file = builtin_variant_file(*builtin, wantBold, wantItalic);
        if (file.empty()) {
            f->error = std::format("font '{}' has no such face", font);
            f->hint = std::format("{} has {}; use '{}' instead.", builtin->family,
                                  builtin->hasBold || builtin->hasItalic ? "some faces only" : "one face only",
                                  builtin->name);
            return f;
        }
        // The developer tools hold the files; a player finds them where the export put them.
        if (auto bytes = builtin_font_file(file)) {
            f->ownedData.assign(bytes->begin(), bytes->end());
        } else if (auto disk = fs::read_bytes(std::string(kBuiltinFontDir) + "/" + file)) {
            f->ownedData = std::move(*disk);
        } else {
            f->error = std::format("font '{}' ({}) is not in this build: {}/{} was not found", builtin->name,
                                   builtin->family, kBuiltinFontDir, file);
            f->hint = "An exported game carries the built-in fonts it names in builtin-fonts/: export again with "
                      "`factoria export`. "
                      "The name must appear literally in a scene, prefab, script or factoria.json (the export looks "
                      "for it there).";
            return f;
        }
        f->data = f->ownedData.data();
        f->size = f->ownedData.size();
    } else if (font.rfind("builtin:", 0) == 0) {
        f->error = std::format("unknown built-in font '{}'", font);
        f->hint = "The built-in fonts are " + builtin_font_list() + ". " +
                  (closest_match(familyName, builtin_names()).empty()
                       ? std::string()
                       : "Did you mean '" + closest_match(familyName, builtin_names()) + "'? ") +
                  "Or use a .ttf path inside the project, e.g. assets/fonts/MyFont.ttf.";
        return f;
    } else {
        auto bytes = fs::read_bytes(font);
        if (!bytes) {
            f->error = std::format("font '{}' not found: {}", font, bytes.error().message);
            f->hint = "Use \"\" (DejaVu Sans), a built-in font (" + builtin_font_list() +
                      ") or a .ttf path inside the project, e.g. assets/fonts/MyFont.ttf.";
            return f;
        }
        f->ownedData = std::move(*bytes);
        f->data = f->ownedData.data();
        f->size = f->ownedData.size();
    }
    return finish_font_face(std::move(f));
}

std::unique_ptr<FontFace> load_font_face_from_memory(std::vector<unsigned char> bytes, const std::string& key,
                                                     int face) {
    auto f = std::make_unique<FontFace>();
    f->key = key.empty() ? "memory" : key;
    f->ownedData = std::move(bytes);
    f->data = f->ownedData.empty() ? nullptr : f->ownedData.data();
    f->size = f->ownedData.size();
    return finish_font_face(std::move(f), face);
}

std::unique_ptr<FontFace> load_font_face_mapped(std::shared_ptr<const MappedFile> file, const std::string& key,
                                                int face) {
    auto f = std::make_unique<FontFace>();
    f->key = key;
    f->data = file->data();
    f->size = file->size();
    f->mapped = std::move(file);
    return finish_font_face(std::move(f), face);
}

// ---- text ------------------------------------------------------------------------------------------------------------

std::u32string decode_text(std::string_view utf8, std::vector<std::uint32_t>* offsets) {
    std::u32string out;
    for (std::size_t i = 0; i < utf8.size();) {
        const auto at = std::uint32_t(i);
        const char32_t cp = utf8_next(utf8, i);
        if (cp == '\n' || cp == 0x85 || cp == 0x2028 || cp == 0x2029)
            out.push_back('\n');
        else if (cp == '\t')
            out.append(4, U' ');
        else if (cp < 0x20 || (cp >= 0x7F && cp < 0xA0))
            continue;  // '\r' and the other controls draw nothing
        else
            out.push_back(cp);
        // CR LF is one line break: its '\n' starts at the '\r', so no place in the text is between the two.
        if (offsets) offsets->resize(out.size(), cp == '\n' && at > 0 && utf8[at - 1] == '\r' ? at - 1 : at);
    }
    return out;
}

bool is_visible(char32_t cp) {
    return cp > 32 && !(cp >= 0x7F && cp < 0xA0) && cp != 0xAD && cp != 0x34F && !(cp >= 0x200B && cp <= 0x200F) &&
           !(cp >= 0x2028 && cp <= 0x202E) && !(cp >= 0x2060 && cp <= 0x206F) && !(cp >= 0xFE00 && cp <= 0xFE0F) &&
           cp != 0xFEFF && !(cp >= 0xE0100 && cp <= 0xE01EF);
}

std::u32string_view composed_parts(char32_t cp) {
    if (cp == 0x0E33) return U"\u0E4D\u0E32";
    if (cp == 0x0EB3) return U"\u0ECD\u0EB2";
    return {};
}

bool is_cjk(char32_t cp) {
    return (cp >= 0x1100 && cp <= 0x11FF) || (cp >= 0x2E80 && cp <= 0x9FFF) || (cp >= 0xA960 && cp <= 0xA97F) ||
           (cp >= 0xAC00 && cp <= 0xD7FF) || (cp >= 0xF900 && cp <= 0xFAFF) || (cp >= 0xFF00 && cp <= 0xFFEF) ||
           (cp >= 0x20000 && cp <= 0x3FFFF);
}

bool is_emoji(char32_t cp) { return (cp >= 0x1F000 && cp <= 0x1FAFF) || (cp >= 0x2600 && cp <= 0x27BF); }

}  // namespace fa::render
