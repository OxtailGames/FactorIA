#include "fa/core/virtual_texture_plan.h"

#include <algorithm>
#include <cstdint>
#include <format>
#include <set>

#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/core/strings.h"
#include "fa/core/virtual_texture_file.h"

namespace fa {
namespace {

// The mark an export leaves in its folder (fa/tooling/export.h, kExportMarkerFile).
constexpr const char* kExportedFolderMark = ".factoria-export";

std::string tidy(const std::string& reference) {
    std::string out = fs::normalize(reference);
    return out.empty() ? reference : out;
}

bool left_out(const std::string& file) {
    const std::string lower = to_lower(file);
    if (lower == "assets.json" || lower == "scripts/autoplay.js") return true;
    if (lower.starts_with(".") || lower.find("/.") != std::string::npos) return true;
    const std::size_t slash = lower.find('/');
    if (slash == std::string::npos) return false;
    const std::string first = lower.substr(0, slash);
    return first == "build" || first == "types" || first == "node_modules" || first == "tools" || first == "tests";
}

bool text_file(const std::string& extension) {
    static const std::set<std::string> known = {".js",  ".mjs",  ".cjs",  ".ts",   ".tmx", ".tsx",
                                                ".csv", ".txt",  ".xml",  ".yml",  ".css", ".html",
                                                ".svg", ".yaml", ".glsl", ".ldtk", ".ink"};
    return known.count(extension) > 0;
}

std::string percent_decoded(const std::string& in) {
    const auto digit = [](char c) {
        if (c >= '0' && c <= '9') return c - '0';
        if (c >= 'a' && c <= 'f') return c - 'a' + 10;
        if (c >= 'A' && c <= 'F') return c - 'A' + 10;
        return -1;
    };
    std::string out;
    for (std::size_t i = 0; i < in.size(); ++i) {
        if (in[i] == '%' && i + 2 < in.size() && digit(in[i + 1]) >= 0 && digit(in[i + 2]) >= 0) {
            out.push_back(static_cast<char>(digit(in[i + 1]) * 16 + digit(in[i + 2])));
            i += 2;
        } else {
            out.push_back(in[i]);
        }
    }
    return out;
}

struct Scan {
    const std::string& path;
    VtUses uses;
    bool colour = false, data = false;  // the textures of shader materials

    bool mentions(const std::string& text) const { return text.find(path) != std::string::npos; }

    // A scene, a prefab or a data file: what a MeshRenderer or a GeometryCache names is a mesh's, the rest is not.
    void walk(const Json& j) {
        if (j.is_string()) {
            if (mentions(j.get_ref<const std::string&>())) uses.other = true;
        } else if (j.is_object()) {
            for (auto it = j.begin(); it != j.end(); ++it) {
                if ((it.key() == "MeshRenderer" || it.key() == "GeometryCache") && it->is_object())
                    component(*it);
                else
                    walk(*it);
            }
        } else if (j.is_array()) {
            for (const Json& v : j) walk(v);
        }
    }

    void component(const Json& fields) {
        for (auto it = fields.begin(); it != fields.end(); ++it) {
            const bool picture = it.key() == "texture" || it.key() == "normalMap";
            if (picture && it->is_string() && tidy(it->get<std::string>()) == path)
                uses.mesh = true;
            else
                walk(*it);
        }
    }

    // A shader material: its textures are read whole.
    void material(const Json& doc) {
        const auto textures = doc.is_object() ? doc.find("textures") : doc.end();
        for (auto it = doc.begin(); it != doc.end(); ++it) {
            if (it != textures || !it->is_object()) {
                walk(*it);
                continue;
            }
            for (const Json& t : *it) {
                const auto value = t.is_object() ? t.find("default") : t.end();
                if (!t.is_object() || value == t.end() || !value->is_string() || !mentions(value->get<std::string>()))
                    continue;
                const auto flag = t.find("data");
                (flag != t.end() && flag->is_boolean() && flag->get<bool>() ? data : colour) = true;
                uses.other = true;
            }
        }
    }

    // The images of a model, their names relative to it.
    void model(const std::string& json, const std::string& folder) {
        const Json doc = Json::parse(json, nullptr, false);
        if (!doc.is_object()) return;
        const auto images = doc.find("images");
        if (images == doc.end() || !images->is_array()) return;
        for (const Json& image : *images) {
            if (!image.is_object()) continue;
            const auto uri = image.find("uri");
            if (uri == image.end() || !uri->is_string()) continue;
            const std::string name = percent_decoded(uri->get<std::string>());
            if (name.starts_with("data:")) continue;
            if (tidy(folder.empty() ? name : fs::join(folder, name)) == path) uses.mesh = true;
        }
    }

    // The maps of an OBJ material library: the last word of a map_ line, or all of it for a name with spaces.
    void library(const std::string& text, const std::string& folder) {
        std::size_t at = 0;
        while (at < text.size()) {
            std::size_t end = text.find('\n', at);
            if (end == std::string::npos) end = text.size();
            std::string line = text.substr(at, end - at);
            at = end + 1;
            while (!line.empty() && (line.back() == '\r' || line.back() == ' ')) line.pop_back();
            const std::size_t start = line.find_first_not_of(" \t");
            if (start == std::string::npos) continue;
            const std::string word = to_lower(line.substr(start, 4));
            if (word != "map_" && word != "bump" && word != "norm") continue;
            const std::size_t first = line.find_first_of(" \t", start);
            if (first == std::string::npos) continue;
            const std::string rest = line.substr(line.find_first_not_of(" \t", first));
            const std::string last = rest.substr(rest.find_last_of(" \t") + 1);
            for (const std::string& name : {rest, last})
                if (tidy(folder.empty() ? name : fs::join(folder, name)) == path) uses.mesh = true;
        }
    }
};

// The JSON chunk of a GLB file ("" when it is not one).
std::string glb_json(const std::string& bytes) {
    if (bytes.size() < 20 || bytes.compare(0, 4, "glTF") != 0 || bytes.compare(16, 4, "JSON") != 0) return {};
    std::uint32_t length = 0;
    for (int i = 0; i < 4; ++i)
        length |= std::uint32_t(static_cast<unsigned char>(bytes[std::size_t(12 + i)])) << (8 * i);
    if (length > bytes.size() - 20) return {};
    return bytes.substr(20, length);
}

}  // namespace

VtUses vt_texture_uses(const std::string& path, const std::vector<std::string>& files, const VtReadFile& read) {
    // Folders that hold an earlier export: what they hold is not the game.
    std::set<std::string> exported, seen;
    for (const std::string& f : files) {
        const std::size_t slash = f.find('/');
        if (slash == std::string::npos) continue;
        const std::string first = f.substr(0, slash);
        if (seen.insert(first).second && read(first + "/" + kExportedFolderMark)) exported.insert(first);
    }
    std::vector<const std::string*> kept;
    for (const std::string& f : files)
        if (f != path && !left_out(f) && !exported.count(f.substr(0, f.find('/')))) kept.push_back(&f);

    Scan scan{path, {}, false, false};
    bool plain = false;  // a use that is not a shader material's texture
    for (const std::string* f : kept) {
        if (scan.uses.mesh && scan.uses.other && plain) break;  // nothing changes any more
        const std::string extension = fs::extension(*f);
        const bool json = extension == ".json";
        const bool gltf = extension == ".gltf", glb = extension == ".glb", mtl = extension == ".mtl";
        if (!json && !gltf && !glb && !mtl && !text_file(extension)) continue;
        const auto text = read(*f);
        if (!text) continue;
        const bool before = scan.uses.other;
        scan.uses.other = false;
        bool material = false;
        if (gltf) {
            scan.model(*text, fs::parent(*f));
        } else if (glb) {
            scan.model(glb_json(*text), fs::parent(*f));
        } else if (mtl) {
            scan.library(*text, fs::parent(*f));
        } else if (json) {
            const Json doc = Json::parse(*text, nullptr, false);
            material = f->ends_with(".material.json") && doc.is_object();
            if (material)
                scan.material(doc);
            else if (!doc.is_discarded())
                scan.walk(doc);
            else if (scan.mentions(*text))
                scan.uses.other = true;
        } else if (scan.mentions(*text)) {
            scan.uses.other = true;
        }
        if (scan.uses.other && !material) plain = true;
        scan.uses.other = scan.uses.other || before;
    }
    scan.uses.data = scan.data && !scan.colour && !scan.uses.mesh && !plain;
    return scan.uses;
}

bool vt_mode_known(std::string_view mode) { return mode == "auto" || mode == "on" || mode == "off"; }

VtPlan vt_plan(const VtQuestion& q) {
    VtPlan plan;
    plan.tiles = {{q.path}};
    if (q.mode == "off" || !vt_source(q.path)) return plan;
    const auto tiles = vt_tile_set(q.path, q.exists);
    const bool numbered = tiles.size() > 1 || tiles.front().size() > 1;
    if (numbered && q.own == "on") {
        plan.joined = plan.pages = true;
        plan.tiles = tiles;
        for (const std::string& file : tiles.front()) {
            if (file.empty()) continue;
            if (const auto size = q.size(file)) {
                plan.tileWidth = size->first;
                plan.tileHeight = size->second;
                plan.width = static_cast<int>(
                    std::min<std::int64_t>(std::int64_t(size->first) * std::int64_t(tiles.front().size()), INT32_MAX));
                plan.height = static_cast<int>(
                    std::min<std::int64_t>(std::int64_t(size->second) * std::int64_t(tiles.size()), INT32_MAX));
            }
            break;
        }
        return plan;
    }
    if (numbered && q.own.empty()) plan.hint = q.uses(q.path).mesh;
    const auto size = q.size(q.path);
    if (!size) return plan;
    plan.width = plan.tileWidth = size->first;
    plan.height = plan.tileHeight = size->second;
    plan.pages = vt_wanted(q.mode, size->first, size->second);
    if (plan.pages && q.mode != "on") {
        const VtUses uses = q.uses(q.path);
        plan.pages = uses.mesh && !uses.other;
    }
    return plan;
}

ImportLimits vt_import_limits(const ImportLimits& limits) {
    ImportLimits out = limits;
    out.maxImagePixels = std::max(limits.maxImagePixels, limits.maxVirtualTexturePixels);
    constexpr std::uint64_t kMost = std::uint64_t(1) << 60;
    out.maxDecompressedBytes = std::max(limits.maxDecompressedBytes, std::min(out.maxImagePixels, kMost) * 4);
    return out;
}

Result<void> vt_check_size(const ImportLimits& limits, int width, int height, const std::string& file) {
    const std::uint64_t pixels = std::uint64_t(std::max(width, 0)) * std::uint64_t(std::max(height, 0));
    ImportLimits most = limits;
    most.maxVirtualTexturePixels = std::max(limits.maxImagePixels, limits.maxVirtualTexturePixels);
    Result<void> ok = check_import_limit(most, ImportLimit::VirtualTexturePixels, pixels, file,
                                         std::format("{} x {} pixels", width, height));
    if (ok.ok()) return ok;
    Error error = ok.error();
    error.hint += std::format(" Cutting it into pages takes about {} MB of memory; or split it into the tiles of a "
                              "set (name.1001.png, name.1002.png, ...), which are decoded one at a time.",
                              pixels / 125000);
    return error;
}

}  // namespace fa
