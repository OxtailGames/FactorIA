#include "fa/core/import_limits.h"
#include "fa/core/import_limits_json.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/strings.h"

namespace fa {

static_assert(kMaxImagePixels == ImportLimits{}.maxImagePixels,
              "the default pixel limit is the decoders' old constant");

namespace {

const ImportLimitInfo kTable[] = {
    {ImportLimit::ImageSide, "maxImageSide", "the longest side of one picture, in pixels", false,
     &ImportLimits::maxImageSide},
    {ImportLimit::ImagePixels, "maxImagePixels", "width x height of one picture or layer, in pixels", false,
     &ImportLimits::maxImagePixels},
    {ImportLimit::Layers, "maxLayers", "the layers of a PSD or Aseprite file and the frames of an Aseprite file", false,
     &ImportLimits::maxLayers},
    {ImportLimit::Nodes, "maxNodes", "the nodes, meshes, materials, images and buffers of a model file", false,
     &ImportLimits::maxNodes},
    {ImportLimit::Vertices, "maxVertices", "the vertices of a model", false, &ImportLimits::maxVertices},
    {ImportLimit::DecompressedBytes, "maxDecompressedBytes",
     "the bytes a compressed stream, a decoded picture or a transcoded texture level takes", true,
     &ImportLimits::maxDecompressedBytes},
    {ImportLimit::FileBytes, "maxFileBytes", "the bytes of a source file an importer reads", true,
     &ImportLimits::maxFileBytes},
    {ImportLimit::VirtualTexturePixels, "maxVirtualTexturePixels",
     "width x height of a picture, or of one tile of a set, that is cut into pages", false,
     &ImportLimits::maxVirtualTexturePixels},
};

std::string short_form(std::uint64_t v, bool bytes) {
    const double d = double(v);
    if (bytes) {
        if (v >= (std::uint64_t(1) << 30)) return std::format("{:.1f} GiB", d / double(std::uint64_t(1) << 30));
        if (v >= (std::uint64_t(1) << 20)) return std::format("{:.1f} MiB", d / double(std::uint64_t(1) << 20));
        if (v >= 1024) return std::format("{:.1f} KiB", d / 1024.0);
        return std::format("{} bytes", v);
    }
    if (v >= 1'000'000'000) return std::format("{:.1f} G", d / 1e9);
    if (v >= 1'000'000) return std::format("{:.1f} M", d / 1e6);
    if (v >= 10'000) return std::format("{:.1f} K", d / 1e3);
    return std::to_string(v);
}

}  // namespace

std::span<const ImportLimitInfo> import_limit_table() { return kTable; }

const ImportLimitInfo& import_limit_info(ImportLimit which) { return kTable[std::size_t(which)]; }

std::uint64_t import_limit_value(const ImportLimits& limits, ImportLimit which) {
    return limits.*(import_limit_info(which).field);
}

namespace {

// The one phrasing of every import-limit error: `what` is what was measured, already worded (and with its short form when it
// has one); the limit's own short form follows the limit.
Error limit_error(const ImportLimitInfo& info, std::uint64_t limit, const std::string& what, std::string_view file) {
    const std::string brief = short_form(limit, info.bytes);
    const std::string shown =
        brief == std::to_string(limit) ? std::to_string(limit) : std::to_string(limit) + " (" + brief + ")";
    return make_error(
        std::format("{}: {} is over the import limit {} = {} ({}).",
                    file.empty() ? std::string("the file") : std::string(file), what, info.name, shown, info.measures),
        std::format("Raise \"importLimits.{}\" in factoria.json if the file is meant to be this large, or "
                    "make the file smaller.",
                    info.name));
}

}  // namespace

Result<void> check_import_limit(const ImportLimits& limits, ImportLimit which, std::uint64_t asked,
                                std::string_view file, std::string_view detail) {
    const ImportLimitInfo& info = import_limit_info(which);
    const std::uint64_t limit = limits.*(info.field);
    if (asked <= limit) return {};
    // "40000 x 30000 pixels (1.2 G)": the short form follows only where it says something the number does not.
    const std::string brief = short_form(asked, info.bytes);
    const std::string text = detail.empty() ? std::to_string(asked) : std::string(detail);
    return limit_error(info, limit, brief == std::to_string(asked) ? text : text + " (" + brief + ")", file);
}

Error import_limit_reached(const ImportLimits& limits, ImportLimit which, std::string_view file,
                           std::string_view what) {
    const ImportLimitInfo& info = import_limit_info(which);
    return limit_error(info, limits.*(info.field), std::string(what), file);
}

bool is_import_limit_error(const Error& error) {
    return error.hint.rfind("Raise \"importLimits.", 0) == 0 &&
           error.message.find(" is over the import limit ") != std::string::npos;
}

Result<void> check_image_size(const ImportLimits& limits, std::int64_t width, std::int64_t height,
                              std::string_view file) {
    const std::uint64_t w = std::uint64_t(width < 0 ? -width : width), h = std::uint64_t(height < 0 ? -height : height);
    const std::string detail = std::format("{} x {} pixels", w, h);
    if (auto r = check_import_limit(limits, ImportLimit::ImageSide, std::max(w, h), file, detail); !r.ok()) return r;
    // w and h are at most 2^63 each in theory; saturate so the product never wraps.
    const std::uint64_t pixels = (h != 0 && w > UINT64_MAX / h) ? UINT64_MAX : w * h;
    return check_import_limit(limits, ImportLimit::ImagePixels, pixels, file, detail);
}

Result<void> check_inflate_size(const ImportLimits& limits, std::uint64_t expected, std::uint64_t compressed,
                                std::string_view file, std::string_view detail) {
    if (auto r = check_import_limit(limits, ImportLimit::DecompressedBytes, expected, file, detail); !r.ok()) return r;
    const std::uint64_t most = compressed > (UINT64_MAX - 64) / 1032 ? UINT64_MAX : compressed * 1032 + 64;
    if (expected > most)
        return make_error(
            std::format("{}: a compressed stream of {} bytes claims to hold {} bytes, which no deflate stream of that "
                        "size can (at most {} times its size).",
                        file.empty() ? std::string("the file") : std::string(file), compressed, expected, 1032),
            "The file is damaged or not what its extension says: export it again from the program that made it.");
    return {};
}

Result<void> import_limits_from_json(const Json& object, ImportLimits& out, std::string_view where) {
    const std::string base = std::string(where) + "#/importLimits";
    std::vector<std::string> keys;
    for (const ImportLimitInfo& i : kTable) keys.push_back(i.name);
    if (!object.is_object())
        return make_error(base + ": expected an object like {\"maxImagePixels\": 268435456}, got " +
                              describe_json_value(object),
                          "Fix the value in factoria.json (schema: schemas/project.schema.json).");
    ImportLimits v = out;
    for (auto e = object.begin(); e != object.end(); ++e) {
        const ImportLimitInfo* info = nullptr;
        for (const ImportLimitInfo& i : kTable)
            if (e.key() == i.name) info = &i;
        if (!info)
            return make_error(base + "/" + e.key() + ": '" + e.key() + "' is not an import limit",
                              did_you_mean(e.key(), keys));
        const Json& val = e.value();
        if (val.is_null()) continue;
        const bool whole = val.is_number() && std::floor(val.get<double>()) == val.get<double>();
        const double d = val.is_number() ? val.get<double>() : 0.0;
        if (!whole || d < 1.0 || d > 9007199254740992.0)
            return make_error(base + "/" + e.key() + ": expected a whole number from 1 to 9007199254740992 (" +
                                  info->measures + "), got " + describe_json_value(val),
                              "Remove the key to use the default.");
        v.*(info->field) = std::uint64_t(d);
    }
    out = v;
    return {};
}

Json import_limits_to_json(const ImportLimits& limits) {
    Json j = Json::object();
    const ImportLimits defaults;
    for (const ImportLimitInfo& i : kTable)
        if (limits.*(i.field) != defaults.*(i.field)) j[i.name] = limits.*(i.field);
    return j;
}

}  // namespace fa
