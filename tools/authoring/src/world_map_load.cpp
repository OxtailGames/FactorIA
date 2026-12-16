// The shared readers of the painted-map commands (world_map_load.h).
#include "world_map_load.h"

#include <algorithm>
#include <cmath>

#include "fa/core/command.h"
#include "fa/core/fs.h"

namespace fa {

namespace {

[[noreturn]] void bad(const std::string& pointer, const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", pointer + ": " + message, hint);
}

}  // namespace

std::string world_map_read_path(const Json& a, const char* key, const char* extension) {
    const std::string pointer = std::string("/") + key;
    if (!a.contains(key) || !a[key].is_string() || a[key].get<std::string>().empty())
        bad(pointer,
            "'" + std::string(key) + "' is " + (a.contains(key) ? describe_json_value(a[key]) : "missing") +
                ", not a path",
            std::string("Give a project path such as assets/maps/island") + extension + ".");
    auto norm = fs::normalize_checked(a[key].get<std::string>());
    if (!norm.ok()) bad(pointer, norm.error().message, norm.error().hint);
    if (fs::is_absolute(*norm))
        bad(pointer, "'" + *norm + "' is an absolute path",
            "Use a project-relative path such as assets/maps/island.png.");
    return *norm;
}

int world_map_whole_arg(const Json& a, const char* key, int lo, int hi, int fallback) {
    if (!a.contains(key) || a[key].is_null()) return fallback;
    const Json& v = a[key];
    if (!v.is_number() || v.get<double>() != std::floor(v.get<double>()) || v.get<double>() < lo ||
        v.get<double>() > hi)
        bad(std::string("/") + key,
            std::string("'") + key + "' is " + describe_json_value(v) + ", not a whole number " + std::to_string(lo) +
                ".." + std::to_string(hi),
            "Use an integer in that range.");
    return int(v.get<double>());
}

Result<WorldGrid> load_painted_grid(const std::string& path, const ImportLimits& limits) {
    auto bytes = fs::read_bytes(path);
    if (!bytes.ok())
        return make_error(path + ": cannot read the picture: " + bytes.error().message,
                          bytes.error().hint.empty() ? "Check the path: maps are gray PNG files of the project."
                                                     : bytes.error().hint);
    auto img = decode_gray16(bytes->data(), bytes->size(), limits, path);
    if (!img.ok()) return img.error();
    return world_grid_from_u16(img->samples, img->width, img->height, 1.0f);
}

WorldGrid resample_grid(const WorldGrid& src, int w, int h, float cellSize) {
    WorldGrid out = make_world_grid(w, h, cellSize);
    for (int r = 0; r < h; ++r)
        for (int c = 0; c < w; ++c)
            out.v[std::size_t(r) * std::size_t(w) + std::size_t(c)] =
                src.sample(w > 1 ? float(c) / float(w - 1) : 0.5f, h > 1 ? float(r) / float(h - 1) : 0.5f);
    return out;
}

Result<BiomesDoc> load_biomes_or_default(const std::string& path) {
    if (path.empty()) return default_biomes();
    return load_biomes(path);
}

Result<void> add_sculpt_layer(const std::string& path, const ImportLimits& limits, float heightScale,
                              WorldGrid& heights) {
    auto bytes = fs::read_bytes(path);
    if (!bytes.ok())
        return make_error(path + ": cannot read the sculpt picture: " + bytes.error().message,
                          bytes.error().hint.empty()
                              ? "Check the worldmap's \"sculpt\" path: it is a 16-bit gray PNG of the project."
                              : bytes.error().hint);
    auto img = decode_gray16(bytes->data(), bytes->size(), limits, path);
    if (!img.ok()) return img.error();
    // Whole units from the neutral value, so a sample of 32768 is exactly 0 whatever the bilinear weights are.
    WorldGrid units = make_world_grid(img->width, img->height, 1.0f);
    if (auto r = validate_world_grid(units, "sculpt"); !r.ok()) return r.error();
    for (std::size_t i = 0; i < img->samples.size(); ++i)
        units.v[i] = float(int(img->samples[i]) - int(kSculptNeutral));
    const float perUnit = heightScale / 65535.0f;
    for (int r = 0; r < heights.h; ++r)
        for (int c = 0; c < heights.w; ++c) {
            float& v = heights.v[std::size_t(r) * std::size_t(heights.w) + std::size_t(c)];
            const float u = heights.w > 1 ? float(c) / float(heights.w - 1) : 0.5f;
            const float t = heights.h > 1 ? float(r) / float(heights.h - 1) : 0.5f;
            v = std::max(v + units.sample(u, t) * perUnit, 0.0f);
        }
    return {};
}

}  // namespace fa
