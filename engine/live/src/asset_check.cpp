#include "asset_check.h"

#include <string>

#include "fa/audio/analysis.h"
#include "fa/core/image.h"
#include "fa/core/json.h"
#include "fa/core/strings.h"
#include "fa/render/fonts.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/skeleton.h"

namespace fa::live {
namespace {

bool ends_with_any(const std::string& path, std::initializer_list<const char*> suffixes) {
    for (const char* suffix : suffixes)
        if (ends_with(path, suffix)) return true;
    return false;
}

}  // namespace

Result<void> check_asset(std::string_view path, const std::vector<std::uint8_t>& bytes, const ImportLimits& limits) {
    const std::string p = to_lower(path);
    if (ends_with_any(p, {".png", ".jpg", ".jpeg", ".tga", ".bmp"})) {
        const auto image = decode_image(bytes.data(), bytes.size(), limits, path);
        if (!image) return image.error();
    } else if (ends_with_any(p, {".wav", ".ogg", ".mp3", ".qoa"})) {
        const auto audio = decode_audio(bytes, p.substr(p.rfind('.')), 0.0, true);
        if (!audio) return audio.error();
    } else if (ends_with_any(p, {".glb", ".gltf"})) {
        const std::string name(path);
        const auto mesh = read_gltf_mesh_bytes(bytes, name, limits);
        // A file of clips or a skeleton alone has no triangles and is still good.
        if (!mesh && !parse_skeleton(bytes, name, limits)) return mesh.error();
    } else if (ends_with_any(p, {".ttf", ".otf"})) {
        const auto text = rasterize_text("Ag", bytes, 16.0f);
        if (!text) return text.error();
    } else if (ends_with(p, ".ktx2")) {
        const auto size = ktx2_size(bytes.data(), bytes.size());
        if (!size) return size.error();
    } else if (ends_with_any(p, {".json", ".shader"})) {
        const auto json =
            parse_json(std::string_view(reinterpret_cast<const char*>(bytes.data()), bytes.size()), std::string(path));
        if (!json) return json.error();
    }
    return {};
}

}  // namespace fa::live
