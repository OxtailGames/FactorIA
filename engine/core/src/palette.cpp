// Palettes: built-ins, readers of the common palette file formats and the OKLab nearest-colour search (fa/core/palette.h).
#include "fa/core/palette.h"

#include <algorithm>
#include <charconv>
#include <cmath>
#include <format>
#include <unordered_map>
#include <unordered_set>

#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"

namespace fa {

namespace {

using Bytes = std::span<const std::uint8_t>;

constexpr const char* kAccepted = "Accepted palette files: JASC .pal (text), RIFF .pal (binary), GIMP .gpl, .hex (one "
                                  "RRGGBB or #RRGGBB per line) or a "
                                  "picture (PNG, JPG, BMP, TGA) with at most 256 colours.";

std::string where(std::string_view file) { return file.empty() ? std::string("the palette") : std::string(file); }

Error line_error(std::string_view file, std::size_t line, const std::string& what, const std::string& hint) {
    return make_error(std::format("{}:{}: {}", where(file), line, what), hint);
}

// A file name without its folders and extension: the default name of a palette read from it.
std::string stem_of(std::string_view path) {
    const auto slash = path.find_last_of("/\\");
    if (slash != std::string_view::npos) path.remove_prefix(slash + 1);
    const auto dot = path.find_last_of('.');
    if (dot != std::string_view::npos && dot > 0) path = path.substr(0, dot);
    return std::string(path);
}

// The lines of a text file (LF, CRLF or CR ends; a UTF-8 byte order mark dropped). Line numbers are 1-based = index + 1.
std::vector<std::string_view> lines_of(std::string_view text) {
    if (text.size() >= 3 && text.substr(0, 3) == "\xEF\xBB\xBF") text.remove_prefix(3);
    std::vector<std::string_view> out;
    std::size_t start = 0;
    for (std::size_t i = 0; i < text.size(); ++i) {
        if (text[i] != '\n' && text[i] != '\r') continue;
        out.push_back(text.substr(start, i - start));
        if (text[i] == '\r' && i + 1 < text.size() && text[i + 1] == '\n') ++i;
        start = i + 1;
    }
    if (start < text.size()) out.push_back(text.substr(start));
    return out;
}

bool is_space(char c) { return c == ' ' || c == '\t'; }

// The next whitespace-separated word of `s` (advancing it); empty at the end.
std::string_view next_word(std::string_view& s) {
    while (!s.empty() && is_space(s.front())) s.remove_prefix(1);
    std::size_t n = 0;
    while (n < s.size() && !is_space(s[n])) ++n;
    const std::string_view word = s.substr(0, n);
    s.remove_prefix(n);
    return word;
}

// A whole decimal number of 0..max; false for anything else (sign, letters, empty, too large).
bool parse_int(std::string_view s, int max, int& out) {
    if (s.empty()) return false;
    int v = 0;
    const auto r = std::from_chars(s.data(), s.data() + s.size(), v);
    if (r.ec != std::errc() || r.ptr != s.data() + s.size() || v < 0 || v > max) return false;
    out = v;
    return true;
}

int hex_digit(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

// "r g b" at the start of `rest`: three numbers 0..255. `what` says which one is wrong.
bool parse_rgb_words(std::string_view& rest, PaletteColor& c, std::string& what) {
    static const char* names[3] = {"red", "green", "blue"};
    std::uint8_t* const channels[3] = {&c.r, &c.g, &c.b};
    for (int i = 0; i < 3; ++i) {
        const std::string_view word = next_word(rest);
        int v = 0;
        if (word.empty()) {
            what = std::format("the {} value is missing", names[i]);
            return false;
        }
        if (!parse_int(word, 255, v)) {
            what = std::format("the {} value '{}' is not a whole number from 0 to 255", names[i], word);
            return false;
        }
        *channels[i] = std::uint8_t(v);
    }
    return true;
}

Result<void> check_count(std::size_t count, std::string_view file) {
    if (count == 0)
        return make_error(std::format("{} has no colours", where(file)),
                          std::string("A palette needs at least one colour. ") + kAccepted);
    if (count > kMaxPaletteColors)
        return make_error(
            std::format("{} has {} colours, more than the {} a palette holds", where(file), count, kMaxPaletteColors),
            "Keep at most 256 colours (the indexed picture and the runtime palette pass stop there).");
    return {};
}

// ---- built-in palettes -----------------------------------------------------------------------------------------------

std::uint8_t level(int i, int max) { return std::uint8_t((i * 255 + max / 2) / max); }

std::vector<Palette> make_builtins() {
    std::vector<Palette> all;
    auto hex = [](std::uint32_t v) {
        return PaletteColor{std::uint8_t(v >> 16), std::uint8_t(v >> 8), std::uint8_t(v), 255};
    };
    {
        Palette p{"1bit", {}};
        p.colors = {hex(0x000000), hex(0xffffff)};
        all.push_back(std::move(p));
    }
    {
        Palette p{"handheld4", {}};
        p.colors = {hex(0x0f380f), hex(0x306230), hex(0x8bac0f), hex(0x9bbc0f)};
        all.push_back(std::move(p));
    }
    {
        Palette p{"grey4", {}};
        for (int i = 0; i < 4; ++i) p.colors.push_back({level(i, 3), level(i, 3), level(i, 3), 255});
        all.push_back(std::move(p));
    }
    {
        Palette p{"grey8", {}};
        for (int i = 0; i < 8; ++i) p.colors.push_back({level(i, 7), level(i, 7), level(i, 7), 255});
        all.push_back(std::move(p));
    }
    {
        Palette p{"pc16", {}};
        for (std::uint32_t v : {0x000000u, 0x0000aau, 0x00aa00u, 0x00aaaau, 0xaa0000u, 0xaa00aau, 0xaa5500u, 0xaaaaaau,
                                0x555555u, 0x5555ffu, 0x55ff55u, 0x55ffffu, 0xff5555u, 0xff55ffu, 0xffff55u, 0xffffffu})
            p.colors.push_back(hex(v));
        all.push_back(std::move(p));
    }
    {
        Palette p{"rgb332", {}};
        for (int i = 0; i < 256; ++i)
            p.colors.push_back({level((i >> 5) & 7, 7), level((i >> 2) & 7, 7), level(i & 3, 3), 255});
        all.push_back(std::move(p));
    }
    {
        Palette p{"websafe216", {}};
        for (int r = 0; r < 6; ++r)
            for (int g = 0; g < 6; ++g)
                for (int b = 0; b < 6; ++b) p.colors.push_back({level(r, 5), level(g, 5), level(b, 5), 255});
        all.push_back(std::move(p));
    }
    return all;
}

const std::vector<Palette>& builtins() {
    static const std::vector<Palette> all = make_builtins();
    return all;
}

// ---- OKLab -----------------------------------------------------------------------------------------------------------

float clamp01(float v) { return v < 0.0f ? 0.0f : v > 1.0f ? 1.0f : v; }

float srgb_to_linear(float c) { return c <= 0.04045f ? c / 12.92f : std::pow((c + 0.055f) / 1.055f, 2.4f); }

std::array<double, 3> oklab_from_bytes(std::uint8_t r8, std::uint8_t g8, std::uint8_t b8) {
    auto lin = [](double c) { return c <= 0.04045 ? c / 12.92 : std::pow((c + 0.055) / 1.055, 2.4); };
    const double r = lin(r8 / 255.0), g = lin(g8 / 255.0), b = lin(b8 / 255.0);
    const double l = std::cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
    const double m = std::cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
    const double s = std::cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
    return {0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
            1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
            0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s};
}

}  // namespace

std::array<float, 3> oklab_from_srgb(const float* rgb) {
    const float r = srgb_to_linear(clamp01(rgb[0])), g = srgb_to_linear(clamp01(rgb[1])),
                b = srgb_to_linear(clamp01(rgb[2]));
    const float l = std::cbrt(0.4122214708f * r + 0.5363325363f * g + 0.0514459929f * b);
    const float m = std::cbrt(0.2119034982f * r + 0.6806995451f * g + 0.1073969566f * b);
    const float s = std::cbrt(0.0883024619f * r + 0.2817188376f * g + 0.6299787005f * b);
    return {0.2104542553f * l + 0.7936177850f * m - 0.0040720468f * s,
            1.9779984951f * l - 2.4285922050f * m + 0.4505937099f * s,
            0.0259040371f * l + 0.7827717662f * m - 0.8086757660f * s};
}

int nearest_index(const Palette& palette, std::uint8_t r, std::uint8_t g, std::uint8_t b) {
    const auto p = oklab_from_bytes(r, g, b);
    int best = palette.colors.empty() ? -1 : 0;  // entry 0 when nothing compares less (a NaN distance)
    double bestD = 1e30;
    for (std::size_t i = 0; i < palette.colors.size(); ++i) {
        const auto& c = palette.colors[i];
        const auto q = oklab_from_bytes(c.r, c.g, c.b);
        const double dl = p[0] - q[0], da = p[1] - q[1], db = p[2] - q[2], d = dl * dl + da * da + db * db;
        if (d < bestD) bestD = d, best = int(i);
    }
    return best;
}

PaletteMatcher::PaletteMatcher(const Palette& palette) {
    rgb_.reserve(palette.colors.size());
    lab_.reserve(palette.colors.size());
    labD_.reserve(palette.colors.size());
    for (const PaletteColor& c : palette.colors) {
        const std::array<float, 3> rgb = {c.r / 255.0f, c.g / 255.0f, c.b / 255.0f};
        rgb_.push_back(rgb);
        lab_.push_back(oklab_from_srgb(rgb.data()));
        labD_.push_back(oklab_from_bytes(c.r, c.g, c.b));
    }
}

int PaletteMatcher::nearest(const float* rgb) const {
    const auto p = oklab_from_srgb(rgb);
    int best = lab_.empty() ? -1 : 0;  // entry 0 when nothing compares less (a NaN input)
    float bestD = 1e30f;
    for (std::size_t i = 0; i < lab_.size(); ++i) {
        const float dl = p[0] - lab_[i][0], da = p[1] - lab_[i][1], db = p[2] - lab_[i][2],
                    dd = dl * dl + da * da + db * db;
        if (dd < bestD) bestD = dd, best = int(i);
    }
    return best;
}

int PaletteMatcher::nearest(std::uint8_t r, std::uint8_t g, std::uint8_t b) const {
    const auto p = oklab_from_bytes(r, g, b);
    int best = labD_.empty() ? -1 : 0;
    double bestD = 1e30;
    for (std::size_t i = 0; i < labD_.size(); ++i) {
        const double dl = p[0] - labD_[i][0], da = p[1] - labD_[i][1], db = p[2] - labD_[i][2],
                     d = dl * dl + da * da + db * db;
        if (d < bestD) bestD = d, best = int(i);
    }
    return best;
}

const std::vector<std::string>& builtin_palette_names() {
    static const std::vector<std::string> names = [] {
        std::vector<std::string> out;
        for (const Palette& p : builtins()) out.push_back(p.name);
        return out;
    }();
    return names;
}

const Palette* builtin_palette(std::string_view name) {
    const std::string lower = to_lower(name);
    for (const Palette& p : builtins())
        if (p.name == lower) return &p;
    return nullptr;
}

// ---- readers ---------------------------------------------------------------------------------------------------------

Result<Palette> parse_palette_jasc(std::string_view text, std::string_view file) {
    const auto lines = lines_of(text);
    const std::string form =
        "A JASC palette is the lines \"JASC-PAL\", \"0100\", the colour count, then one \"r g b\" line per colour.";
    if (lines.empty() || trim(lines[0]) != "JASC-PAL")
        return line_error(file, 1, "a JASC palette starts with the line \"JASC-PAL\"", form);
    if (lines.size() < 2 || trim(lines[1]) != "0100")
        return line_error(file, 2, "the second line of a JASC palette is the version \"0100\"", form);
    if (lines.size() < 3) return line_error(file, 3, "the colour count is missing", form);
    int count = 0;
    const std::string_view countWord = trim(lines[2]);
    if (!parse_int(countWord, 1 << 20, count) || count < 1)
        return line_error(file, 3, std::format("the colour count '{}' is not a whole number of 1 or more", countWord),
                          form);
    if (std::size_t(count) > kMaxPaletteColors)
        return line_error(
            file, 3,
            std::format("the palette declares {} colours, more than the {} a palette holds", count, kMaxPaletteColors),
            "Keep at most 256 colours.");
    Palette p;
    p.name = stem_of(file);
    for (std::size_t i = 3; i < lines.size(); ++i) {
        std::string_view rest = trim(lines[i]);
        if (rest.empty()) continue;
        if (int(p.colors.size()) == count)
            return line_error(file, i + 1, std::format("the palette declares {} colours but has more lines", count),
                              form);
        PaletteColor c;
        std::string what;
        if (!parse_rgb_words(rest, c, what)) return line_error(file, i + 1, what, form);
        if (!trim(rest).empty())
            return line_error(file, i + 1, std::format("unexpected text '{}' after the three values", trim(rest)),
                              form);
        p.colors.push_back(c);
    }
    if (int(p.colors.size()) != count)
        return line_error(file, lines.size(),
                          std::format("the palette declares {} colours but has {}", count, p.colors.size()), form);
    return p;
}

Result<Palette> parse_palette_riff(Bytes bytes, std::string_view file) {
    const std::string form =
        "A RIFF palette is \"RIFF\", a size, \"PAL \", \"data\", a size, the version 0x0300, the colour count, then "
        "four bytes (red, green, blue, flags) per colour.";
    auto fail = [&](std::size_t offset, const std::string& what) {
        return make_error(std::format("{}: byte {}: {}", where(file), offset, what), form);
    };
    auto tag = [&](std::size_t at, const char* t) {
        return bytes.size() >= at + 4 && std::equal(bytes.begin() + at, bytes.begin() + at + 4, t);
    };
    if (!tag(0, "RIFF")) return fail(0, "a RIFF palette starts with \"RIFF\"");
    if (!tag(8, "PAL ")) return fail(8, "the RIFF file is not a palette (its type is not \"PAL \")");
    if (!tag(12, "data")) return fail(12, "the first chunk of a RIFF palette is \"data\"");
    if (bytes.size() < 24) return fail(bytes.size(), "the file ends inside the header");
    const unsigned version = unsigned(bytes[20]) | unsigned(bytes[21]) << 8;
    if (version != 0x0300) return fail(20, std::format("the palette version is 0x{:04x}, not 0x0300", version));
    const std::size_t count = std::size_t(bytes[22]) | std::size_t(bytes[23]) << 8;
    if (auto ok = check_count(count, file); !ok.ok()) return ok.error();
    if (bytes.size() < 24 + count * 4)
        return fail(bytes.size(), std::format("the file ends inside the colours: {} are declared and it holds {}",
                                              count, (bytes.size() - 24) / 4));
    Palette p;
    p.name = stem_of(file);
    for (std::size_t i = 0; i < count; ++i) {
        const std::uint8_t* e = &bytes[24 + i * 4];
        p.colors.push_back({e[0], e[1], e[2], 255});
    }
    return p;
}

Result<Palette> parse_palette_gpl(std::string_view text, std::string_view file) {
    const auto lines = lines_of(text);
    const std::string form = "A GIMP palette is the line \"GIMP Palette\", optional \"Name:\" and \"Columns:\" lines, "
                             "then one \"r g b  name\" "
                             "line per colour (\"#\" starts a comment line).";
    if (lines.empty() || !starts_with(trim(lines[0]), "GIMP Palette"))
        return line_error(file, 1, "a GIMP palette starts with the line \"GIMP Palette\"", form);
    Palette p;
    p.name = stem_of(file);
    for (std::size_t i = 1; i < lines.size(); ++i) {
        std::string_view rest = trim(lines[i]);
        if (rest.empty() || rest.front() == '#') continue;
        if (starts_with(rest, "Name:")) {
            const std::string_view name = trim(rest.substr(5));
            if (!name.empty()) p.name = std::string(name);
            continue;
        }
        if (starts_with(rest, "Columns:")) continue;
        PaletteColor c;
        std::string what;
        if (!parse_rgb_words(rest, c, what)) return line_error(file, i + 1, what, form);
        if (p.colors.size() == kMaxPaletteColors)
            return line_error(file, i + 1, std::format("more than the {} colours a palette holds", kMaxPaletteColors),
                              "Keep at most 256 colours.");
        p.colors.push_back(c);  // the rest of the line is the colour's name
    }
    if (auto ok = check_count(p.colors.size(), file); !ok.ok()) return ok.error();
    return p;
}

Result<Palette> parse_palette_hex(std::string_view text, std::string_view file) {
    const auto lines = lines_of(text);
    const std::string form = "Write one colour per line as RRGGBB or #RRGGBB (RRGGBBAA with alpha); lines starting "
                             "with \";\", \"//\" or \"# \" "
                             "are comments.";
    Palette p;
    p.name = stem_of(file);
    for (std::size_t i = 0; i < lines.size(); ++i) {
        std::string_view rest = trim(lines[i]);
        if (rest.empty() || rest.front() == ';' || starts_with(rest, "//")) continue;
        std::string_view word = next_word(rest);
        const bool hash = word.front() == '#';
        if (hash) {
            if (word.size() == 1 || !(hex_digit(word[1]) >= 0)) continue;  // "# text": a comment
            word.remove_prefix(1);
        }
        bool digits = word.size() == 6 || word.size() == 8;
        for (char ch : word) digits = digits && hex_digit(ch) >= 0;
        if (!digits)
            return line_error(file, i + 1,
                              std::format("'{}' is not a colour of 6 hexadecimal digits (RRGGBB)",
                                          hash ? "#" + std::string(word) : std::string(word)),
                              form);
        rest = trim(rest);
        if (!rest.empty() && rest.front() != ';' && rest.front() != '#' && !starts_with(rest, "//"))
            return line_error(file, i + 1, std::format("unexpected text '{}' after the colour", rest), form);
        auto byte = [&](std::size_t at) { return std::uint8_t(hex_digit(word[at]) * 16 + hex_digit(word[at + 1])); };
        if (p.colors.size() == kMaxPaletteColors)
            return line_error(file, i + 1, std::format("more than the {} colours a palette holds", kMaxPaletteColors),
                              "Keep at most 256 colours.");
        p.colors.push_back({byte(0), byte(2), byte(4), word.size() == 8 ? byte(6) : std::uint8_t(255)});
    }
    if (auto ok = check_count(p.colors.size(), file); !ok.ok()) return ok.error();
    return p;
}

Result<Palette> palette_from_image(const Image& image, std::string_view file) {
    Palette p;
    p.name = stem_of(file);
    std::unordered_set<std::uint32_t> seen;
    const std::size_t pixels =
        image.empty() ? 0 : std::min(image.rgba.size() / 4, std::size_t(image.width) * std::size_t(image.height));
    for (std::size_t i = 0; i < pixels; ++i) {
        const std::uint8_t* px = &image.rgba[i * 4];
        if (px[3] < 128) continue;
        const std::uint32_t key =
            std::uint32_t(px[0]) << 24 | std::uint32_t(px[1]) << 16 | std::uint32_t(px[2]) << 8 | px[3];
        if (!seen.insert(key).second) continue;
        if (p.colors.size() == kMaxPaletteColors)
            return make_error(std::format("{} has more than {} different colours, so it is not a palette", where(file),
                                          kMaxPaletteColors),
                              "Use a picture with at most 256 distinct colours (one pixel per colour is enough), "
                              "reduce it first with a "
                              "quantize operation, or list the colours in a .hex file.");
        p.colors.push_back({px[0], px[1], px[2], px[3]});
    }
    if (auto ok = check_count(p.colors.size(), file); !ok.ok())
        return make_error(
            std::format("{} has no opaque pixels, so it holds no colours", where(file)),
            "Pixels with alpha below 128 are not colours of the palette; use a picture with opaque pixels.");
    return p;
}

// ---- N-colour quantization ---------------------------------------------------------------------------------------------

namespace {

// OKLab on an integer grid: 1/65536 per unit, so every later step is integer maths in a fixed order.
constexpr double kLabScale = 65536.0;

struct QEntry {
    std::uint32_t key = 0;  // r << 16 | g << 8 | b
    std::int64_t count = 0;
    std::int64_t c[3] = {0, 0, 0};  // L, a, b on the grid
};

std::int64_t div_round(std::int64_t n, std::int64_t d) {  // d > 0, half away from zero
    return n >= 0 ? (2 * n + d) / (2 * d) : -((-2 * n + d) / (2 * d));
}

std::uint64_t splitmix64(std::uint64_t x) {
    x += 0x9E3779B97F4A7C15ull;
    x = (x ^ (x >> 30)) * 0xBF58476D1CE4E5B9ull;
    x = (x ^ (x >> 27)) * 0x94D049BB133111EBull;
    return x ^ (x >> 31);
}

std::int64_t dist2(const std::int64_t* a, const std::int64_t* b) {
    const std::int64_t dl = a[0] - b[0], da = a[1] - b[1], db = a[2] - b[2];
    return dl * dl + da * da + db * db;
}

std::uint32_t rgb_from_oklab_grid(const std::int64_t* c) {
    const double L = double(c[0]) / kLabScale, a = double(c[1]) / kLabScale, b = double(c[2]) / kLabScale;
    const double l_ = L + 0.3963377774 * a + 0.2158037573 * b, m_ = L - 0.1055613458 * a - 0.0638541728 * b,
                 s_ = L - 0.0894841775 * a - 1.2914855480 * b;
    const double l = l_ * l_ * l_, m = m_ * m_ * m_, s = s_ * s_ * s_;
    const double lin[3] = {4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
                           -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
                           -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s};
    std::uint32_t out = 0;
    for (double v : lin) {
        v = v < 0 ? 0 : v > 1 ? 1 : v;
        const double e = v <= 0.0031308 ? 12.92 * v : 1.055 * std::pow(v, 1.0 / 2.4) - 0.055;
        out = out << 8 | std::uint32_t(std::lround(std::clamp(e, 0.0, 1.0) * 255.0));
    }
    return out;
}

}  // namespace

Palette quantize_colours(const Image& image, int maxColours, std::uint64_t seed, int alphaThreshold, int refineRounds) {
    constexpr std::size_t kMaxHistogramColours = 200000;
    Palette result;
    const std::size_t want = std::size_t(std::clamp(maxColours, 1, int(kMaxPaletteColors)));
    const int threshold = std::clamp(alphaThreshold, 0, 255);
    const std::size_t pixels =
        image.empty() ? 0 : std::min(image.rgba.size() / 4, std::size_t(image.width) * std::size_t(image.height));
    // A picture with very many distinct colours (a noisy photo) would cost a hash entry each and N*k in k-means: above
    // kMaxHistogramColours the channels are cut to 7, then 6 bits (the low bits set to the middle of the step), decided by
    // the picture alone, so the result stays the same on every run and machine.
    std::unordered_map<std::uint32_t, std::int64_t> histogram;
    for (int shift = 0; shift <= 2; ++shift) {
        histogram.clear();
        const auto reduce = [shift](std::uint8_t v) -> std::uint32_t {
            if (shift == 0) return v;
            return std::min<std::uint32_t>(255, (std::uint32_t(v >> shift) << shift) + (1u << shift) / 2);
        };
        bool tooMany = false;
        for (std::size_t i = 0; i < pixels; ++i) {
            const std::uint8_t* px = &image.rgba[i * 4];
            if (px[3] < threshold) continue;
            ++histogram[reduce(px[0]) << 16 | reduce(px[1]) << 8 | reduce(px[2])];
            if (shift < 2 && histogram.size() > kMaxHistogramColours) {
                tooMany = true;
                break;
            }
        }
        if (!tooMany) break;
    }
    std::vector<QEntry> e;
    e.reserve(histogram.size());
    for (const auto& [key, count] : histogram) {
        QEntry q;
        q.key = key;
        q.count = count;
        e.push_back(q);
    }
    std::sort(e.begin(), e.end(), [](const QEntry& a, const QEntry& b) { return a.key < b.key; });
    if (e.empty()) return result;
    auto push_colour = [&](std::uint32_t key) {
        result.colors.push_back({std::uint8_t(key >> 16), std::uint8_t(key >> 8), std::uint8_t(key), 255});
    };
    if (e.size() <= want) {
        std::stable_sort(e.begin(), e.end(), [](const QEntry& a, const QEntry& b) { return a.count > b.count; });
        for (const QEntry& q : e) push_colour(q.key);
        return result;
    }
    for (QEntry& q : e) {
        const auto lab = oklab_from_bytes(std::uint8_t(q.key >> 16), std::uint8_t(q.key >> 8), std::uint8_t(q.key));
        for (int k = 0; k < 3; ++k) q.c[k] = std::int64_t(std::llround(lab[std::size_t(k)] * kLabScale));
    }

    // Median cut: boxes are runs of `e`; the box with the most weight x widest extent is cut at its weighted median.
    struct Box {
        std::size_t begin, end;
    };
    std::vector<Box> boxes{{0, e.size()}};
    auto extent = [&](const Box& b, int& axis, std::int64_t& weight) {
        std::int64_t lo[3], hi[3];
        weight = 0;
        for (int k = 0; k < 3; ++k) lo[k] = hi[k] = e[b.begin].c[k];
        for (std::size_t i = b.begin; i < b.end; ++i) {
            weight += e[i].count;
            for (int k = 0; k < 3; ++k) lo[k] = std::min(lo[k], e[i].c[k]), hi[k] = std::max(hi[k], e[i].c[k]);
        }
        axis = 0;
        std::int64_t widest = hi[0] - lo[0];
        for (int k = 1; k < 3; ++k)
            if (hi[k] - lo[k] > widest) widest = hi[k] - lo[k], axis = k;
        return widest;
    };
    while (boxes.size() < want) {
        std::size_t pick = boxes.size();
        std::int64_t bestPriority = 0;
        int pickAxis = 0;
        std::int64_t pickWeight = 0;
        for (std::size_t i = 0; i < boxes.size(); ++i) {
            if (boxes[i].end - boxes[i].begin < 2) continue;
            int axis = 0;
            std::int64_t weight = 0;
            const std::int64_t widest = extent(boxes[i], axis, weight);
            const std::int64_t priority = widest > 0 ? std::min<std::int64_t>(weight, INT64_MAX >> 20) * widest : 0;
            if (priority > bestPriority) bestPriority = priority, pick = i, pickAxis = axis, pickWeight = weight;
        }
        if (pick == boxes.size()) break;  // nothing left that two colours could split
        const Box b = boxes[pick];
        std::sort(e.begin() + std::ptrdiff_t(b.begin), e.begin() + std::ptrdiff_t(b.end),
                  [pickAxis](const QEntry& x, const QEntry& y) {
                      return x.c[pickAxis] != y.c[pickAxis] ? x.c[pickAxis] < y.c[pickAxis] : x.key < y.key;
                  });
        // The cut that leaves the least spread on both sides (the largest Wl * Wr / W * (meanR - meanL)^2). The means are rounded to
        // the grid first, so the only floating-point maths is a product and a division of exact integers: the same on every CPU.
        std::int64_t total = 0;
        for (std::size_t i = b.begin; i < b.end; ++i) total += e[i].count * e[i].c[pickAxis];
        std::size_t split = 0;
        double bestGain = 0;
        std::int64_t wl = 0, sl = 0;
        for (std::size_t i = b.begin; i + 1 < b.end; ++i) {
            wl += e[i].count;
            sl += e[i].count * e[i].c[pickAxis];
            const std::int64_t d = div_round(total - sl, pickWeight - wl) - div_round(sl, wl);
            const double gain = double(wl) * double(pickWeight - wl) / double(pickWeight) * double(d) * double(d);
            if (gain > bestGain) bestGain = gain, split = i + 1;
        }
        if (split == 0) {  // no cut separates the means: halve the weight
            std::int64_t cum = 0;
            split = b.begin + 1;
            for (std::size_t i = b.begin; i < b.end; ++i) {
                cum += e[i].count;
                if (cum * 2 >= pickWeight) {
                    split = i + 1;
                    break;
                }
            }
            split = std::clamp(split, b.begin + 1, b.end - 1);
        }
        boxes[pick] = {b.begin, split};
        boxes.push_back({split, b.end});
    }

    // k-means from the box means.
    const std::size_t k = boxes.size();
    std::vector<std::array<std::int64_t, 3>> centre(k);
    for (std::size_t i = 0; i < k; ++i) {
        std::int64_t sum[3] = {0, 0, 0}, weight = 0;
        for (std::size_t j = boxes[i].begin; j < boxes[i].end; ++j) {
            weight += e[j].count;
            for (int a = 0; a < 3; ++a) sum[a] += e[j].count * e[j].c[a];
        }
        for (int a = 0; a < 3; ++a) centre[i][std::size_t(a)] = div_round(sum[a], weight);
    }
    std::vector<std::size_t> owner(e.size(), k);
    std::vector<std::int64_t> weightOf(k, 0);
    auto assign = [&]() {
        bool moved = false;
        for (std::size_t i = 0; i < e.size(); ++i) {
            std::size_t best = 0;
            std::int64_t bestD = dist2(e[i].c, centre[0].data());
            for (std::size_t j = 1; j < k; ++j) {
                const std::int64_t d = dist2(e[i].c, centre[j].data());
                if (d < bestD) bestD = d, best = j;
            }
            if (owner[i] != best) owner[i] = best, moved = true;
        }
        return moved;
    };
    assign();
    for (int round = 0; round < std::clamp(refineRounds, 0, 64); ++round) {
        std::vector<std::array<std::int64_t, 3>> sum(k, {0, 0, 0});
        std::fill(weightOf.begin(), weightOf.end(), 0);
        for (std::size_t i = 0; i < e.size(); ++i) {
            weightOf[owner[i]] += e[i].count;
            for (std::size_t a = 0; a < 3; ++a) sum[owner[i]][a] += e[i].count * e[i].c[a];
        }
        for (std::size_t j = 0; j < k; ++j) {
            if (weightOf[j] > 0) {
                for (std::size_t a = 0; a < 3; ++a) centre[j][a] = div_round(sum[j][a], weightOf[j]);
                continue;
            }
            // an empty cluster takes the colour that is the farthest from its own centre (seed picks among equals)
            std::int64_t far = -1;
            std::vector<std::size_t> ties;
            for (std::size_t i = 0; i < e.size(); ++i) {
                const std::int64_t d = dist2(e[i].c, centre[owner[i]].data());
                if (d > far)
                    far = d, ties.assign(1, i);
                else if (d == far)
                    ties.push_back(i);
            }
            const std::size_t at = ties[std::size_t(splitmix64(seed + std::uint64_t(round) * 977 + j) % ties.size())];
            for (std::size_t a = 0; a < 3; ++a) centre[j][a] = e[at].c[a];
        }
        if (!assign()) break;
    }
    std::fill(weightOf.begin(), weightOf.end(), 0);
    for (std::size_t i = 0; i < e.size(); ++i) weightOf[owner[i]] += e[i].count;
    struct Out {
        std::int64_t weight;
        std::uint32_t key;
    };
    std::vector<Out> out;
    for (std::size_t j = 0; j < k; ++j)
        if (weightOf[j] > 0) out.push_back({weightOf[j], rgb_from_oklab_grid(centre[j].data())});
    std::sort(out.begin(), out.end(),
              [](const Out& a, const Out& b) { return a.weight != b.weight ? a.weight > b.weight : a.key < b.key; });
    for (const Out& o : out) {
        const PaletteColor c{std::uint8_t(o.key >> 16), std::uint8_t(o.key >> 8), std::uint8_t(o.key), 255};
        if (std::find(result.colors.begin(), result.colors.end(), c) == result.colors.end()) result.colors.push_back(c);
    }
    return result;
}

Result<Palette> load_palette(Bytes bytes, std::string_view pathHint) {
    if (bytes.empty()) return make_error(std::format("{} is empty", where(pathHint)), kAccepted);
    const std::string_view text(reinterpret_cast<const char*>(bytes.data()), bytes.size());
    const std::string_view body = text.size() >= 3 && text.substr(0, 3) == "\xEF\xBB\xBF" ? text.substr(3) : text;
    const std::string ext = fs::extension(pathHint);

    if (bytes.size() >= 12 && starts_with(text, "RIFF")) return parse_palette_riff(bytes, pathHint);
    if (starts_with(body, "JASC-PAL")) return parse_palette_jasc(text, pathHint);
    if (starts_with(body, "GIMP Palette")) return parse_palette_gpl(text, pathHint);
    const bool png = bytes.size() >= 4 && bytes[0] == 0x89 && bytes[1] == 'P' && bytes[2] == 'N' && bytes[3] == 'G';
    const bool jpeg = bytes.size() >= 3 && bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF;
    const bool pictureExt = ext == ".png" || ext == ".jpg" || ext == ".jpeg" || ext == ".bmp" || ext == ".tga";
    if (png || jpeg || pictureExt) {
        auto img = decode_image(bytes.data(), bytes.size(), ImportLimits{}, pathHint);
        if (!img)
            return make_error(
                std::format("{} cannot be read as a palette picture: {}", where(pathHint), img.error().message),
                kAccepted);
        return palette_from_image(*img, pathHint);
    }
    if (ext == ".pal")
        return make_error(
            std::format("{} is not a palette: a .pal file starts with \"JASC-PAL\" (text) or \"RIFF\" (binary)",
                        where(pathHint)),
            kAccepted);
    if (ext == ".gpl") return parse_palette_gpl(text, pathHint);
    auto hex = parse_palette_hex(text, pathHint);
    if (!hex && ext != ".hex" && ext != ".txt")
        return make_error(std::format("{} is not a palette file I know: {}", where(pathHint), hex.error().message),
                          kAccepted);
    return hex;
}

}  // namespace fa
