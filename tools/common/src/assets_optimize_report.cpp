// assets.optimize_report (M88.1): the cost of the textures, meshes and scenes of a project per platform, what to change and how
// much it saves. See fa/tooling/optimize_report.h and docs/performance/PERFORMANCE_BUDGETS.md.
#include "fa/tooling/optimize_report.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <format>
#include <map>
#include <optional>
#include <set>

#include "assets_internal.h"
#include "fa/core/image_exr.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/render/texture_streaming_settings.h"
#include "fa/runtime/project.h"
#include "fa/scene/components.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/lightmap_manifest.h"
#include "fa/scene/model_game_ready.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"
#include "fa/tooling/export_settings.h"
#include "fa/script/script_budget.h"
#include "util.h"

namespace fa {
namespace stdfs = std::filesystem;

namespace {

constexpr const char* kCommand = "assets.optimize_report";
constexpr std::uint64_t kMiB = 1024ull * 1024ull;
constexpr std::uint64_t kMaxTextureFileBytes = 512ull * kMiB;  // a bigger file is listed as skipped, never read
constexpr std::size_t kMaxFilesVisited = 200000;               // directory entries looked at: a safety net
constexpr std::size_t kMaxMeshesRead = 2000;                   // glTF files decoded (a deterministic count, not a time)
constexpr std::uint64_t kMinUncompressedSavingBytes =
    kMiB;  // `texture_uncompressed` is only said for a texture this big
constexpr std::size_t kMaxSkippedListed = 10;
constexpr double kRenderTargetBytesPerPixel =
    32.0;  // HDR colour 8 + depth 4 + normal/depth 12 + albedo 8, with the post chain folded in: an estimate

bool is_mobile(std::string_view p) { return p == "android" || p == "ios"; }
bool is_desktop(std::string_view p) { return p == "windows" || p == "macos" || p == "linux"; }

std::uint64_t ceil_div(std::uint64_t a, std::uint64_t b) { return (a + b - 1) / b; }

double round2(double v) { return std::round(v * 100.0) / 100.0; }
double mb_of(std::uint64_t bytes) { return round2(double(bytes) / double(kMiB)); }

// Whether the export would write this texture as KTX2 on `platform` (before the block-size rule): the same rule as
// export_textures.cpp mode_of. An explicit uastc or etc1s is honoured on every platform, the web included; "auto" (or an
// unknown value: the export warns and uses auto) compresses on a phone only.
bool compression_wanted(std::string_view platform, std::string_view compression) {
    if (compression == "uastc" || compression == "etc1s") return true;
    if (compression == "none") return false;
    return is_mobile(platform);
}

std::string with_commas(std::uint64_t n) {
    std::string digits = std::to_string(n), out;
    for (std::size_t i = 0; i < digits.size(); ++i) {
        if (i > 0 && (digits.size() - i) % 3 == 0) out += ',';
        out += digits[i];
    }
    return out;
}

std::string human_bytes(std::uint64_t b) {
    if (b >= kMiB) return std::format("{:.1f} MB", double(b) / double(kMiB));
    if (b >= 1024) return std::format("{:.0f} KB", double(b) / 1024.0);
    return std::to_string(b) + " bytes";
}

// ---- the project's budgets, per platform ----------------------------------------------------------------------------------

// The value of `budgets.<key>` on `platform`, or `fallback` when the project sets none.
double budget_value(const Json& budgets, const char* key, std::string_view platform, double fallback) {
    if (!budgets.is_object()) return fallback;
    auto it = budgets.find(key);
    if (it == budgets.end()) return fallback;
    return resolve_per_platform_number(*it, platform, fallback);
}

// Whether the project sets `budgets.<key>` for `platform` (a number, or an entry of that platform or "default").
bool budget_set(const Json& budgets, const char* key, std::string_view platform) {
    return budget_value(budgets, key, platform, -1) >= 0;
}

double default_max_texture_side(std::string_view platform) { return is_desktop(platform) ? 4096.0 : 2048.0; }

const char* model_budget_class(std::string_view platform) {
    if (platform == "web") return "web";
    return is_mobile(platform) ? "mobile" : "desktop";
}

// ---- what one finding is ----------------------------------------------------------------------------------------------------

struct Saved {
    std::uint64_t disk = 0, memory = 0;
};
struct Finding {
    std::string kind, file, severity = "warn", message, fix, command;
    std::map<std::string, Saved> perPlatform;  // sorted by platform name: the output order never depends on the machine
    std::uint64_t score() const {
        std::uint64_t best = 0;
        for (const auto& [p, s] : perPlatform) best = std::max(best, s.memory + s.disk);
        return best;
    }
};

// One finding per (kind, file, message, fix) with the platforms it applies to.
struct Findings {
    std::map<std::string, Finding> byKey;
    void add(const std::string& platform, Finding f, Saved saved) {
        const std::string key = f.kind + '\n' + f.file + '\n' + f.message + '\n' + f.fix;
        auto it = byKey.try_emplace(key, std::move(f)).first;
        it->second.perPlatform[platform] = saved;
    }
};

Json finding_json(const Finding& f) {
    Json platforms = Json::array(), saved = Json::object();
    for (const auto& [p, s] : f.perPlatform) {
        platforms.push_back(p);
        saved[p] = Json::object({{"diskBytes", s.disk}, {"memoryBytes", s.memory}});
    }
    Json j = Json::object({{"kind", f.kind},
                           {"severity", f.severity},
                           {"file", f.file},
                           {"platforms", platforms},
                           {"message", f.message},
                           {"fix", f.fix},
                           {"saved", saved}});
    if (!f.command.empty()) j["command"] = f.command;
    return j;
}

// ---- the files --------------------------------------------------------------------------------------------------------------

struct TextureRow {
    std::string path;
    int width = 0, height = 0;
    std::uint64_t fileBytes = 0;
    std::string compression;  // the import setting ("" = auto)
    std::string hash;
};
struct MeshRow {
    MeshReportInfo info;
};

std::string compression_setting(const std::string& path) {
    const Json s = assets::import_settings(path);
    return tooling_detail::string_setting(s, "compression", "");
}

std::string generic_rel(const stdfs::path& root, const stdfs::path& p) {
    std::error_code ec;
    stdfs::path rel = stdfs::relative(p, root, ec);
    return ec ? std::string() : fs::path_to_utf8(rel);
}

constexpr std::size_t kHeaderBytes = 256 * 1024;

// SHA-256 of a file read in chunks (a texture can be 512 MB), "" when it cannot be read: such a file matches no other.
std::string hash_file(const stdfs::path& file) {
    fa::fs::ReadStream in(fs::os_path(file), std::ios::binary);
    if (!in) return std::string();
    Sha256 h;
    std::string chunk(1 << 20, '\0');
    while (in) {
        in.read(chunk.data(), std::streamsize(chunk.size()));
        if (in.gcount() > 0) h.update(chunk.data(), std::size_t(in.gcount()));
    }
    return in.eof() ? h.finish_hex() : std::string();
}

// The external buffers a .gltf names (its .bin files), as project paths; a data: URI is inside the JSON already.
std::vector<std::string> gltf_buffer_files(const stdfs::path& file, const std::string& rel) {
    std::vector<std::string> out;
    auto text = tooling_detail::read_file(file);
    if (!text) return out;
    const Json j = Json::parse(*text, nullptr, false);
    if (!j.is_object() || !j.contains("buffers") || !j["buffers"].is_array()) return out;
    const std::string dir = fs::parent(rel);
    for (const Json& b : j["buffers"]) {
        if (!b.is_object() || !b.contains("uri") || !b["uri"].is_string()) continue;
        const std::string uri = b["uri"].get<std::string>();
        if (uri.starts_with("data:")) continue;
        std::string decoded;  // a uri is percent-encoded ("my%20model.bin")
        for (std::size_t i = 0; i < uri.size(); ++i) {
            const auto hex = [](char c) {
                if (c >= '0' && c <= '9') return c - '0';
                const char lower = char(c | 32);
                return lower >= 'a' && lower <= 'f' ? lower - 'a' + 10 : -1;
            };
            if (uri[i] == '%' && i + 2 < uri.size() && hex(uri[i + 1]) >= 0 && hex(uri[i + 2]) >= 0) {
                decoded += char(hex(uri[i + 1]) * 16 + hex(uri[i + 2]));
                i += 2;
            } else {
                decoded += uri[i];
            }
        }
        auto norm = fs::normalize_checked(dir.empty() ? decoded : dir + "/" + decoded);
        if (norm.ok() && std::find(out.begin(), out.end(), *norm) == out.end()) out.push_back(*norm);
    }
    return out;
}

bool skip_directory(const std::string& name) {
    return name.empty() || name[0] == '.' || name == "node_modules" || name == "build";
}

struct Scan {
    std::vector<TextureRow> textures;
    std::vector<std::string> models;
    std::vector<Json> skipped;
    bool truncated = false;
};

void note_skipped(Scan& s, const std::string& path, const std::string& why) {
    if (s.skipped.size() < kMaxSkippedListed) s.skipped.push_back(Json::object({{"file", path}, {"reason", why}}));
}

Scan scan_project(const std::string& projectDir, const std::string& folder) {
    Scan scan;
    const stdfs::path root = fs::path_from_utf8(projectDir);
    std::vector<std::string> files;
    const std::string lowerFolder = to_lower(folder);
    std::size_t visited = 0;
    std::error_code ec;
    for (stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
         !ec && it != end; it.increment(ec)) {
        if (++visited > kMaxFilesVisited) {
            scan.truncated = true;
            break;
        }
        const std::string name = fs::path_to_utf8(it->path().filename());
        std::error_code e2;
        if (it->is_directory(e2)) {
            if (skip_directory(name)) it.disable_recursion_pending();
            continue;
        }
        if (!it->is_regular_file(e2)) continue;
        const std::string rel = generic_rel(root, it->path());
        if (rel.empty() || tooling_detail::dev_only_path(rel)) continue;
        const std::string lowerRel = folder.empty() ? std::string() : to_lower(rel);
        // Case-insensitive, like the file systems of Windows and macOS: "Assets/Models" names the folder "assets/models".
        if (!folder.empty() && !(lowerRel == lowerFolder || lowerRel.starts_with(lowerFolder + "/"))) continue;
        files.push_back(rel);
    }
    std::sort(files.begin(), files.end());
    std::size_t meshes = 0;
    for (const std::string& rel : files) {
        const assets::AssetKind kind = assets::kind_of(rel);
        const std::string ext = fs::extension(rel);
        if (kind == assets::AssetKind::Texture && ext != kTextureTwinExtension) {
            const stdfs::path file = root / fs::path_from_utf8(rel);
            std::error_code e2;
            const std::uint64_t size = stdfs::file_size(file, e2);
            if (e2) continue;
            if (size > kMaxTextureFileBytes) {
                note_skipped(scan, rel, "the file is over 512 MB");
                continue;
            }
            // The header is enough for the size; a file whose header is longer than the prefix (a JPEG with a big thumbnail
            // in its metadata) is read whole.
            auto bytes = tooling_detail::read_prefix(file, kHeaderBytes);
            if (!bytes) {
                note_skipped(scan, rel, "the file could not be read");
                continue;
            }
            auto dims = image_size(reinterpret_cast<const std::uint8_t*>(bytes->data()), bytes->size());
            if (!dims.ok() && size > bytes->size()) {
                bytes = tooling_detail::read_file(file);
                if (!bytes) {
                    note_skipped(scan, rel, "the file could not be read");
                    continue;
                }
                dims = image_size(reinterpret_cast<const std::uint8_t*>(bytes->data()), bytes->size());
            }
            if (!dims.ok() || dims->width <= 0 || dims->height <= 0) {
                note_skipped(scan, rel,
                             "not a picture the engine reads: " + (dims.ok() ? std::string() : dims.error().message));
                continue;
            }
            TextureRow t;
            t.path = rel;
            t.width = dims->width;
            t.height = dims->height;
            t.fileBytes = size;
            scan.textures.push_back(std::move(t));
        } else if (ext == ".glb" || ext == ".gltf") {
            if (meshes++ >= kMaxMeshesRead) {
                scan.truncated = true;
                continue;
            }
            scan.models.push_back(rel);
        }
    }
    // A copy has the size of the file it copies: only the files whose size another file shares are read and hashed.
    std::map<std::uint64_t, std::vector<TextureRow*>> bySize;
    for (TextureRow& t : scan.textures) bySize[t.fileBytes].push_back(&t);
    for (auto& [size, rows] : bySize) {
        if (rows.size() < 2) continue;
        for (TextureRow* t : rows) t->hash = hash_file(root / fs::path_from_utf8(t->path));
    }
    return scan;
}

// ---- the scene ----------------------------------------------------------------------------------------------------------------

// "-Y <height> +X <width>" of a Radiance .hdr: the size of an environment image, from its header.
bool hdr_size(const std::string& bytes, int& w, int& h) {
    const std::string head = bytes.substr(0, std::min<std::size_t>(bytes.size(), 512));
    const auto p = head.find("-Y ");
    if (p == std::string::npos) return false;
    int hh = 0, ww = 0;
    char axis[3] = {0, 0, 0};
    if (std::sscanf(head.c_str() + p, "-Y %d %2s %d", &hh, axis, &ww) != 3) return false;
    if (hh <= 0 || ww <= 0 || hh > 65536 || ww > 65536) return false;
    w = ww;
    h = hh;
    return true;
}

// The size of an environment image from its first bytes: a .hdr's size line, or an .exr's header.
bool environment_size(const std::string& bytes, int& w, int& h) {
    const auto* data = reinterpret_cast<const std::uint8_t*>(bytes.data());
    if (!is_exr(data, bytes.size())) return hdr_size(bytes, w, h);
    const auto info = float_picture_info(data, bytes.size());
    if (!info) return false;
    w = info->width;
    h = info->height;
    return true;
}

struct SceneUse {
    std::set<std::string> textures, meshes;
    std::uint64_t embeddedRgbaBytes = 0;  // pictures inside the .glb files, as RGBA8 with mips
    std::uint64_t environmentBytes = 0, lightmapBytes = 0, shadowBytes = 0;
    int displayW = 1280, displayH = 720;
    int entities = 0;
    std::vector<std::string> missing;
    std::vector<Json> notRead;           // {file, reason}: the file is there, but the report cannot read what it holds
    std::vector<std::string> loadNotes;  // what the scene load reported: the estimate is for what loaded
};

void add_texture(SceneUse& use, const std::string& path) {
    if (!path.empty()) use.textures.insert(fs::normalize(path));
}

Json scene_report(const std::string& projectDir, const std::string& scene, const std::vector<std::string>& platforms,
                  const Json& budgets, const ImportLimits& limits) {
    SceneUse use;
    tooling_detail::ProjectRootScope root(projectDir);
    World world;
    {
        LoadReport loaded;
        if (scene.ends_with(".prefab.json"))
            instantiate_prefab(world, scene, kNullEntity, loaded);
        else
            loaded = load_scene_file(world, scene);
        if (!loaded.ok())
            use.loadNotes.push_back(
                "'" + scene +
                "' did not load completely, so this estimate counts only what loaded: " + loaded.summary());
    }
    {  // the display the render targets are sized for
        if (auto text = tooling_detail::read_file(stdfs::path(fs::path_from_utf8(projectDir)) / "factoria.json")) {
            const Json j = Json::parse(*text, nullptr, false);
            if (j.is_object() && j.contains("display") && j["display"].is_object()) {
                use.displayW = int(std::clamp(j["display"].value("width", 1280), 1, 16384));
                use.displayH = int(std::clamp(j["display"].value("height", 720), 1, 16384));
            }
        }
    }
    world.each<Sprite>([&](Entity, Sprite& s) {
        ++use.entities;
        add_texture(use, s.texture);
        add_texture(use, s.normalMap);
        add_texture(use, s.emissiveMap);
    });
    world.each<MeshRenderer>([&](Entity, MeshRenderer& m) {
        ++use.entities;
        add_texture(use, m.texture);
        add_texture(use, m.normalMap);
        const std::string ext = fs::extension(m.mesh);
        if (ext == ".glb" || ext == ".gltf") use.meshes.insert(fs::normalize(m.mesh));
        if (m.lods.is_array())
            for (const Json& l : m.lods)
                if (l.is_object() && l.contains("mesh") && l["mesh"].is_string()) {
                    const std::string lp = fs::normalize(l["mesh"].get<std::string>());
                    const std::string le = fs::extension(lp);
                    if (le == ".glb" || le == ".gltf") use.meshes.insert(lp);
                }
    });
    const SceneSettings& st = world.settings();
    use.shadowBytes =
        std::uint64_t(std::clamp(st.shadowAtlasSize, 0, 16384)) * std::clamp(st.shadowAtlasSize, 0, 16384) * 4;
    if (!st.environmentMap.empty()) {
        const stdfs::path envFile = stdfs::path(fs::path_from_utf8(projectDir)) / fs::path_from_utf8(st.environmentMap);
        std::error_code envEc;
        int w = 0, h = 0;
        if (!stdfs::is_regular_file(envFile, envEc)) {
            use.missing.push_back(st.environmentMap);
        } else if (auto bytes = tooling_detail::read_prefix(envFile, 1 << 20);
                   bytes && environment_size(*bytes, w, h)) {                  // the header only
            use.environmentBytes = ceil_div(std::uint64_t(w) * h * 8 * 4, 3);  // RGBA16F with its mip chain
        } else {
            use.notRead.push_back(Json::object(
                {{"file", st.environmentMap},
                 {"reason", "neither a Radiance .hdr with a \"-Y <height> +X <width>\" size line in its first 512 "
                            "bytes nor a readable OpenEXR: its memory is not counted"}}));
        }
    }
    if (!st.lightmaps.empty()) {
        auto lm = load_lightmap_manifest(st.lightmaps);
        std::error_code lmEc;
        if (lm.ok())
            for (const LightmapPage& p : lm->pages) use.lightmapBytes += std::uint64_t(p.width) * p.height * 8;
        else if (!stdfs::is_regular_file(stdfs::path(fs::path_from_utf8(projectDir)) / fs::path_from_utf8(st.lightmaps),
                                         lmEc))
            use.missing.push_back(st.lightmaps);
        else
            use.notRead.push_back(Json::object({{"file", st.lightmaps},
                                                {"reason", "the lightmap manifest cannot be read, so its pages are not "
                                                           "counted: " +
                                                               lm.error().message}}));
    }
    // The meshes (and the pictures inside them), from the files.
    std::uint64_t meshBytes = 0;
    std::vector<std::string> meshList(use.meshes.begin(), use.meshes.end());
    for (const std::string& m : meshList) {
        auto g = read_gltf_mesh(m, limits);
        if (!g.ok()) {
            use.missing.push_back(m);
            continue;
        }
        meshBytes += mesh_memory_bytes(g->data.vertex_count(), g->data.indices.size());
        for (const GltfEmbeddedImage& e : g->embedded) {
            auto dims = image_size(e.bytes.data(), e.bytes.size());
            if (dims.ok()) use.embeddedRgbaBytes += texture_memory_bytes(dims->width, dims->height, "rgba8");
        }
        for (const MeshMaterial& mat : g->materials)
            for (MeshMap map : kMeshMaps) add_texture(use, mesh_map_path(mat, map));
    }
    const std::uint64_t targetBytes = std::uint64_t(double(use.displayW) * use.displayH * kRenderTargetBytesPerPixel);

    Json perPlatform = Json::object();
    std::map<std::string, std::string> compression;
    for (const std::string& t : use.textures) compression[t] = compression_setting(t);
    for (const std::string& p : platforms) {
        std::uint64_t tex = use.embeddedRgbaBytes;
        for (const std::string& t : use.textures) {
            auto size = texture_size(t);
            if (!size.ok()) {
                if (std::find(use.missing.begin(), use.missing.end(), t) == use.missing.end()) use.missing.push_back(t);
                continue;
            }
            tex += texture_memory_bytes(size->width, size->height,
                                        texture_memory_format(p, compression[t], size->width, size->height));
        }
        const std::uint64_t total =
            tex + meshBytes + use.environmentBytes + use.lightmapBytes + use.shadowBytes + targetBytes;
        const DeviceBudget& def = default_device_budget(p);
        const double limit = budget_value(budgets, "sceneMemoryMB", p, def.gpuMemoryMB);
        Json devices = Json::array();
        for (const DeviceBudget& d : device_budgets()) {
            if (std::find(d.platforms.begin(), d.platforms.end(), p) == d.platforms.end()) continue;
            devices.push_back(Json::object({{"device", d.id},
                                            {"gpuMemoryMB", d.gpuMemoryMB},
                                            {"fits", double(total) <= d.gpuMemoryMB * double(kMiB)}}));
        }
        perPlatform[p] =
            Json::object({{"textureMB", mb_of(tex)},
                          {"meshMB", mb_of(meshBytes)},
                          {"environmentMB", mb_of(use.environmentBytes)},
                          {"lightmapMB", mb_of(use.lightmapBytes)},
                          {"shadowAtlasMB", mb_of(use.shadowBytes)},
                          {"renderTargetsMB", mb_of(targetBytes)},
                          {"totalMB", mb_of(total)},
                          {"budgetMB", limit},
                          {"budgetFrom", budget_set(budgets, "sceneMemoryMB", p) ? "factoria.json budgets.sceneMemoryMB"
                                                                                 : "device class " + def.id},
                          {"overBudget", double(total) > limit * double(kMiB)},
                          {"devices", devices}});
    }
    std::sort(use.missing.begin(), use.missing.end());
    use.missing.erase(std::unique(use.missing.begin(), use.missing.end()), use.missing.end());
    Json missing = Json::array();
    for (const std::string& m : use.missing) missing.push_back(m);
    Json notRead = Json::array(), warnings = Json::array();
    for (const Json& n : use.notRead) notRead.push_back(n);
    for (const std::string& w : use.loadNotes) warnings.push_back(w);
    Json out = Json::object(
        {{"file", scene},
         {"estimate", true},
         {"basis",
          Json::array(
              {"Textures: header size x the platform's format (RGBA8 4 bytes a pixel, block formats 1 byte a pixel), "
               "with the whole mip chain (x4/3).",
               "Meshes: 52 bytes per vertex and 4 per index, as the renderer stores them (skin weights not counted).",
               "Environment map: RGBA16F with mips. Lightmap pages: RGBA16F. Shadow atlas: 4 bytes a texel, always "
               "counted.",
               "Render targets: " + std::format("{:.0f}", kRenderTargetBytesPerPixel) + " bytes a pixel at the " +
                   std::to_string(use.displayW) + "x" + std::to_string(use.displayH) +
                   " display of factoria.json: an average, real use depends on the effects switched on."})},
         {"counted", Json::array({"Sprite textures (texture, normalMap, emissiveMap)",
                                  "MeshRenderer meshes, lods, texture, normalMap",
                                  "the pictures and base colour textures of the .glb files",
                                  "SceneSettings environmentMap, lightmaps, shadowAtlasSize"})},
         {"notCounted",
          Json::array({"particle, tilemap, UI and decal textures", "custom material textures", "terrain and foliage",
                       "audio", "realtime GI, ray tracing and reflection probe buffers"})},
         {"entities", use.entities},
         {"textures", int(use.textures.size())},
         {"meshes", int(use.meshes.size())},
         {"missing", missing},
         {"notRead", notRead},
         {"platforms", perPlatform}});
    if (!warnings.empty()) out["warnings"] = warnings;
    return out;
}

Json measure_scene(const CommandRegistry& registry, const std::string& scene, const Json& report) {
    const CommandResult r = registry.call("perf.measure", Json::object({{"frames", 30}, {"scene", scene}}));
    if (!r.ok)
        return Json::object(
            {{"error",
              r.error.is_object() && r.error.contains("message") ? r.error["message"] : Json("perf.measure failed")},
             {"hint", "Run `factoria call --no-graphics perf.measure {\"scene\":\"" + scene + "\"}` to see why."}});
    const Json& s = r.result.contains("sample") ? r.result["sample"] : r.result;
    const double measured = s.value("textureMB", -1.0);
    const std::string host = script_platform_name();
    Json est = Json();
    if (report["platforms"].contains(host)) est = report["platforms"][host]["textureMB"];
    Json j = Json::object({{"hostPlatform", host},
                           {"measuredTextureMB", measured >= 0 ? Json(round2(measured)) : Json()},
                           {"estimatedTextureMB", est},
                           {"measuredDrawCalls", s.value("drawCalls", -1)},
                           {"measuredEntities", s.value("entities", -1)}});
    j["note"] =
        measured > 0
            ? "The measured number is what the renderer held after 30 frames of a headless run on this machine "
              "(textures only); the estimate is for the same platform. A large gap means the scene loads "
              "pictures the estimate does not count (script-spawned objects, UI) or the engine transcodes to RGBA8."
            : "This run had no GPU (or no textures loaded), so there is nothing to compare: run it on a machine with "
              "a GPU, without --no-graphics.";
    return j;
}

}  // namespace

// ---- the public functions -----------------------------------------------------------------------------------------------

const std::vector<DeviceBudget>& device_budgets() {
    static const std::vector<DeviceBudget> v = {
        {"phone-low",
         "Low-end phone (2 GB of RAM, shared GPU memory)",
         {"android", "ios"},
         256,
         "What a game may plan for textures, meshes and render targets together on a phone that cannot keep much "
         "in memory before the system closes the app."},
        {"phone-mid",
         "Mid-range phone or tablet (4 to 6 GB)",
         {"android", "ios"},
         512,
         "The usual target of a mobile game."},
        {"phone-high", "Recent phone or tablet (8 GB and more)", {"android", "ios"}, 1536, "A flagship device."},
        {"web",
         "Browser tab",
         {"web"},
         256,
         "A tab shares memory with the page and with other tabs; WebGL2 has no guaranteed compressed texture format."},
        {"desktop-integrated",
         "Desktop or laptop with an integrated GPU",
         {"windows", "macos", "linux"},
         1024,
         "A GPU that shares the system memory."},
        {"desktop-mid",
         "Desktop with a 6 to 8 GB graphics card",
         {"windows", "macos", "linux"},
         4096,
         "The usual PC player."},
        {"desktop-high",
         "Desktop with a 12 GB or larger card",
         {"windows", "macos", "linux"},
         8192,
         "A high-end card; also a good figure for a console."},
    };
    return v;
}

const DeviceBudget& default_device_budget(std::string_view platform) {
    const auto& all = device_budgets();
    const char* id = platform == "web" ? "web" : is_mobile(platform) ? "phone-mid" : "desktop-integrated";
    for (const DeviceBudget& d : all)
        if (d.id == id) return d;
    return all.front();
}

std::string texture_memory_format(std::string_view platform, std::string_view compression, int width, int height) {
    // The web loader transcodes a KTX2 file to RGBA8 when the browser has no compressed format of that kind (WebGL2
    // guarantees none), so the memory held there is counted as RGBA8 whatever the file on disk is.
    if (platform == "web" || !compression_wanted(platform, compression)) return "rgba8";
    if (std::min(width, height) < 4 || width % 4 != 0 || height % 4 != 0) return "rgba8";
    return compression == "etc1s" ? "etc1s" : "uastc";
}

std::uint64_t texture_memory_bytes(int width, int height, std::string_view format) {
    if (width <= 0 || height <= 0) return 0;
    const bool block = format != "rgba8";
    std::uint64_t w = std::uint64_t(width), h = std::uint64_t(height), total = 0;
    for (;;) {
        total += block ? ceil_div(w, 4) * ceil_div(h, 4) * 16 : w * h * 4;
        if (w == 1 && h == 1) break;
        w = std::max<std::uint64_t>(1, w / 2);
        h = std::max<std::uint64_t>(1, h / 2);
    }
    return total;
}

std::uint64_t mesh_memory_bytes(std::uint64_t vertices, std::uint64_t indices) { return vertices * 52 + indices * 4; }

std::vector<OptimizeFix> optimize_extra_mesh_fixes(const MeshReportInfo& mesh, std::string_view platform) {
    // The export leaves a model under this size alone (export_meshes.cpp kMinBytes).
    constexpr std::uint64_t kMinFileBytes = 4096;
    std::vector<OptimizeFix> fixes;
    if (mesh.fileBytes < kMinFileBytes || mesh.vertices == 0) return fixes;
    const std::string plat(platform);
    const std::uint64_t indices = mesh.triangles * 3;
    // Where to turn it on: the model's own import setting when that is what says "off", else the project's.
    auto where = [&](const char* key, bool fromModel) {
        return fromModel ? std::format("set \"{0}\": \"on\" in this model's import settings in assets.json", key)
                         : std::format("set export.meshes.{0} to \"on\" in factoria.json (or \"auto\")", key);
    };
    const bool compressOn = mesh_step_enabled(mesh.compress, false, plat);
    const bool quantizeOn = mesh_step_enabled(mesh.quantize, true, plat);
    // Compression (lossless): the vertex streams shrink by about 8 bytes a vertex and the indices from 2 or 4 bytes to about 1.
    if (!compressOn) {
        OptimizeFix f;
        f.command = "export.meshes.compress";
        f.savedDiskBytes = std::min(mesh.fileBytes, mesh.vertices * 8 + indices * 2);
        f.text = std::format(
            "The export would ship this mesh uncompressed on {}: {}. That stores the vertex and index streams with "
            "EXT_meshopt_compression (lossless, decoded when the game loads it), an ESTIMATED {} saved on disk; the "
            "export "
            "report's geometry rows give the real number.",
            plat, where("compress", mesh.compressFromModel), with_commas(f.savedDiskBytes) + " bytes");
        fixes.push_back(std::move(f));
    }
    // Quantisation (a little precision for size) matters where the export's auto turns it on: phones and browsers.
    if (!quantizeOn && (plat == "android" || plat == "ios" || plat == "web")) {
        OptimizeFix f;
        f.command = "export.meshes.quantize";
        f.savedDiskBytes = std::min(mesh.fileBytes, mesh.vertices * 12);
        f.text = std::format("The export would keep this mesh's positions, normals and UVs as 32-bit floats on {}: {}. "
                             "That stores them with "
                             "KHR_mesh_quantization (16-bit positions and UVs, packed normals; positions move by at "
                             "most 1/65535 of the mesh's "
                             "size, colliders built from the mesh included), an ESTIMATED {} saved on disk. The "
                             "renderer reads floats back, so "
                             "memory in the game does not change.",
                             plat, where("quantize", mesh.quantizeFromModel), with_commas(f.savedDiskBytes) + " bytes");
        fixes.push_back(std::move(f));
    }
    return fixes;
}

namespace {

int round_up_4(int v) { return (v + 3) / 4 * 4; }

Json run_report(const CommandRegistry& registry, const std::string& projectDir, const Json& a) {
    assets_detail::check_arg_keys(kCommand, a, "", {"platforms", "folder", "largest", "scene", "measure"});
    std::vector<std::string> allPlatforms = platform_names();
    std::vector<std::string> platforms;
    if (auto it = a.find("platforms"); it != a.end()) {
        if (!it->is_array() || it->empty())
            assets_detail::arg_error(
                kCommand, "/platforms", "platforms must be a non-empty list of platform names",
                "Example: [\"android\", \"web\"]. Leave it out for all six: " + join(allPlatforms, ", ") + ".");
        for (std::size_t i = 0; i < it->size(); ++i) {
            const Json& v = (*it)[i];
            const std::string name = v.is_string() ? v.get<std::string>() : std::string();
            if (std::find(allPlatforms.begin(), allPlatforms.end(), name) == allPlatforms.end())
                assets_detail::arg_error(kCommand, "/platforms/" + std::to_string(i),
                                         "unknown platform " + (v.is_string() ? "'" + name + "'" : v.dump()),
                                         v.is_string() ? did_you_mean(name, allPlatforms)
                                                       : "Use one of " + join(allPlatforms, ", ") + ".");
            if (std::find(platforms.begin(), platforms.end(), name) == platforms.end()) platforms.push_back(name);
        }
        std::sort(platforms.begin(), platforms.end());
    } else {
        platforms = allPlatforms;
        std::sort(platforms.begin(), platforms.end());
    }
    std::string folder = tooling_detail::arg_string(a, "folder", false);
    while (!folder.empty() && folder.back() == '/') folder.pop_back();
    if (!folder.empty()) {
        auto norm = fs::normalize_checked(folder);
        if (!norm.ok())
            assets_detail::arg_error(kCommand, "/folder",
                                     "folder is not a project-relative path: " + norm.error().message,
                                     "Example: \"assets/textures\".");
        folder = *norm;
        std::error_code ec;
        if (!stdfs::is_directory(assets_detail::project_file(projectDir, folder), ec))
            assets_detail::arg_error(kCommand, "/folder", "'" + folder + "' is not a folder of the project",
                                     "Leave `folder` out to look at the whole project.");
    }
    int largest = 20;
    if (auto it = a.find("largest"); it != a.end()) {
        if (!it->is_number_integer() || it->get<long long>() < 1 || it->get<long long>() > 200)
            assets_detail::arg_error(kCommand, "/largest", "largest must be a whole number from 1 to 200",
                                     "It is how many rows the lists of findings and textures keep (default 20).");
        largest = int(it->get<long long>());
    }
    const std::string scene = tooling_detail::arg_string(a, "scene", false);
    const bool measure = tooling_detail::arg_bool(a, "measure", false);
    if (measure && scene.empty())
        assets_detail::arg_error(kCommand, "/measure", "`measure` compares with a scene, and no `scene` is given",
                                 "Add `scene`: \"scenes/main.scene.json\".");
    if (!scene.empty()) {
        auto norm = fs::normalize_checked(scene);
        std::error_code ec;
        const bool ok = norm.ok() && (norm->ends_with(".scene.json") || norm->ends_with(".prefab.json")) &&
                        stdfs::is_regular_file(assets_detail::project_file(projectDir, *norm), ec);
        if (!ok) {
            tooling_detail::ProjectRootScope root(projectDir);
            assets_detail::arg_error(kCommand, "/scene", "'" + scene + "' is not a scene or prefab file of the project",
                                     did_you_mean(scene, project_scene_files()));
        }
    }

    // The project's budgets (factoria.json "budgets", checked when the project loads), read leniently here.
    Json budgets = Json::object();
    render::TextureStreamingSettings streaming;
    if (auto text = tooling_detail::read_file(stdfs::path(fs::path_from_utf8(projectDir)) / "factoria.json")) {
        const Json j = Json::parse(*text, nullptr, false);
        if (j.is_object() && j.contains("budgets") && j["budgets"].is_object()) budgets = j["budgets"];
        if (j.is_object() && j.contains("render") && j["render"].is_object() &&
            j["render"].contains("textureStreaming")) {
            auto parsed =
                render::parse_texture_streaming_settings(j["render"]["textureStreaming"], "/render/textureStreaming");
            if (parsed) streaming = *parsed;
        }
    }
    // export.meshes of factoria.json, read leniently like the budgets (project.validate reports a wrong value).
    MeshExportSettings meshSettings;
    if (auto text = tooling_detail::read_file(stdfs::path(fs::path_from_utf8(projectDir)) / "factoria.json")) {
        const Json j = Json::parse(*text, nullptr, false);
        if (j.is_object() && j.contains("export") && j["export"].is_object() && j["export"].contains("meshes") &&
            j["export"]["meshes"].is_object()) {
            for (const char* key : {"quantize", "compress"}) {
                const Json& m = j["export"]["meshes"];
                if (!m.contains(key) || !m[key].is_string()) continue;
                const std::string v = m[key].get<std::string>();
                if (v != "auto" && v != "on" && v != "off") continue;
                (std::string(key) == "quantize" ? meshSettings.quantize : meshSettings.compress) = v;
            }
        }
    }
    const ImportLimits limits = assets_detail::project_import_limits_or_default(projectDir);

    tooling_detail::ProjectRootScope root(projectDir);
    Scan scan = scan_project(projectDir, folder);

    Findings findings;
    std::map<std::string, std::uint64_t> texBytes, meshBytes, diskBytes;
    std::vector<Json> meshRows;
    std::uint64_t totalDisk = 0;

    // Textures
    for (TextureRow& t : scan.textures) {
        t.compression = compression_setting(t.path);
        totalDisk += t.fileBytes;
    }
    for (const TextureRow& t : scan.textures) {
        for (const std::string& p : platforms) {
            const std::string fmt = texture_memory_format(p, t.compression, t.width, t.height);
            const std::uint64_t mem = texture_memory_bytes(t.width, t.height, fmt);
            texBytes[p] += mem;
            // 1. longer than the platform should ship
            const double limit = budget_value(budgets, "maxTextureSize", p, default_max_texture_side(p));
            const int side = std::max(t.width, t.height);
            if (side > limit) {
                const double scale = limit / side;
                int nw = std::max(1, int(std::floor(t.width * scale))),
                    nh = std::max(1, int(std::floor(t.height * scale)));
                if (compression_wanted(p, t.compression)) {
                    nw = std::max(4, nw / 4 * 4);
                    nh = std::max(4, nh / 4 * 4);
                }
                const std::uint64_t newMem =
                    texture_memory_bytes(nw, nh, texture_memory_format(p, t.compression, nw, nh));
                Finding f;
                f.kind = "texture_oversized";
                f.file = t.path;
                f.command = "assets.import";
                f.message =
                    std::format("{}x{} is longer than the {} px a platform of this kind should ship ({})", t.width,
                                t.height, int(limit),
                                budget_set(budgets, "maxTextureSize", p) ? "factoria.json budgets.maxTextureSize"
                                                                         : "the engine's default for the platform");
                f.fix = std::format(
                    "Draw or export the picture at {}x{}, then replace the file with "
                    "assets.import {{\"source\":\"<the new picture>\",\"path\":\"{}\",\"overwrite\":true}}.",
                    nw, nh, t.path);
                const double ratio = double(nw) * nh / (double(t.width) * t.height);
                findings.add(p, std::move(f),
                             {std::uint64_t(double(t.fileBytes) * (1.0 - ratio)), mem > newMem ? mem - newMem : 0});
            }
            // 2. a compressed format was asked for, but the size is not a whole number of blocks
            if (compression_wanted(p, t.compression) && std::min(t.width, t.height) >= 4 &&
                (t.width % 4 != 0 || t.height % 4 != 0)) {
                const int nw = round_up_4(t.width), nh = round_up_4(t.height);
                const std::uint64_t newMem = texture_memory_bytes(nw, nh, "uastc");  // the KTX2 file's size
                const std::uint64_t newGpu =
                    texture_memory_bytes(nw, nh, texture_memory_format(p, t.compression, nw, nh));
                Finding f;
                f.kind = "texture_not_block_sized";
                f.file = t.path;
                f.command = "assets.import";
                f.message =
                    std::format("{}x{} is not a multiple of 4 pixels, so the export keeps it as an uncompressed PNG",
                                t.width, t.height);
                f.fix = std::format("Resize it to {}x{} (multiples of 4) and replace the file with assets.import "
                                    "{{\"source\":\"<the new picture>\",\"path\":\"{}\",\"overwrite\":true}}, or put "
                                    "it in an atlas group "
                                    "(import setting `atlas`), whose pages are always sized for compression.",
                                    nw, nh, t.path);
                findings.add(p, std::move(f),
                             {t.fileBytes > newMem ? t.fileBytes - newMem : 0, mem > newGpu ? mem - newGpu : 0});
            }
            // 3. uncompressed where the platform could compress (desktop and phones; never counted on the web)
            // (a texture set to compression "none" on purpose is left alone, and the web holds RGBA8 whatever it ships)
            if (p != "web" && t.compression != "none" && fmt == "rgba8" && !compression_wanted(p, t.compression) &&
                std::min(t.width, t.height) >= 4 && t.width % 4 == 0 && t.height % 4 == 0) {
                const std::uint64_t newMem = texture_memory_bytes(t.width, t.height, "uastc");
                if (mem > newMem && mem - newMem >= kMinUncompressedSavingBytes) {
                    Finding f;
                    f.kind = "texture_uncompressed";
                    f.file = t.path;
                    f.message = std::format("held as RGBA8, {} in video memory with its mips", human_bytes(mem));
                    f.fix = "Set its import setting `compression` to \"uastc\" in assets.json (\"" + t.path +
                            "\": {\"import\": {\"compression\": \"uastc\"}}): the export writes a KTX2 file the GPU "
                            "samples "
                            "compressed, a quarter of the video memory. The file on disk stays about as large as it "
                            "is in memory (UASTC is not entropy coded), so the gain is memory and upload time.";
                    findings.add(p, std::move(f), {0, mem - newMem});
                }
            }
        }
    }
    // 4. the same bytes under two names (every platform)
    {
        std::map<std::string, std::vector<const TextureRow*>> groups;
        for (const TextureRow& t : scan.textures)
            if (!t.hash.empty()) groups[t.hash].push_back(&t);
        for (auto& [hash, rows] : groups) {
            if (rows.size() < 2) continue;
            std::sort(rows.begin(), rows.end(),
                      [](const TextureRow* x, const TextureRow* y) { return x->path < y->path; });
            for (std::size_t i = 1; i < rows.size(); ++i) {
                for (const std::string& p : platforms) {
                    Finding f;
                    f.kind = "texture_duplicate";
                    f.file = rows[i]->path;
                    f.message = "byte for byte the same picture as " + rows[0]->path;
                    f.fix = "Keep one file: point the scenes, prefabs and scripts that use \"" + rows[i]->path +
                            "\" at \"" + rows[0]->path +
                            "\" and delete the copy (project.validate lists what refers to a missing file).";
                    const std::uint64_t mem = texture_memory_bytes(
                        rows[i]->width, rows[i]->height,
                        texture_memory_format(p, rows[i]->compression, rows[i]->width, rows[i]->height));
                    findings.add(p, std::move(f), {rows[i]->fileBytes, mem});
                }
            }
        }
    }

    // Meshes
    std::uint64_t meshesRead = 0;
    std::set<std::string> countedBuffers;
    for (const std::string& rel : scan.models) {
        auto g = read_gltf_mesh(rel, limits);
        std::error_code ec;
        const std::uint64_t fileBytes = stdfs::file_size(assets_detail::project_file(projectDir, rel), ec);
        if (!g.ok()) {
            note_skipped(scan, rel, g.error().message);
            continue;
        }
        ++meshesRead;
        // A .gltf is its JSON plus its .bin buffers: the export decides on the total (export_meshes.cpp), and the files are
        // what a download carries. A .bin two models share counts once in the project total.
        std::uint64_t modelBytes = ec ? 0 : fileBytes;
        totalDisk += modelBytes;
        if (fs::extension(rel) == ".gltf")
            for (const std::string& buf : gltf_buffer_files(assets_detail::project_file(projectDir, rel), rel)) {
                std::error_code bec;
                const std::uint64_t n = stdfs::file_size(assets_detail::project_file(projectDir, buf), bec);
                if (bec) continue;
                modelBytes += n;
                if (countedBuffers.insert(buf).second) totalDisk += n;
            }
        MeshReportInfo info;
        info.path = rel;
        info.quantize = meshSettings.quantize;
        info.compress = meshSettings.compress;
        {
            const Json imp = assets::import_settings(rel);
            for (const char* key : {"quantize", "compress"}) {
                const std::string v = tooling_detail::string_setting(imp, key, "");
                if (v != "auto" && v != "on" && v != "off") continue;
                (std::string(key) == "quantize" ? info.quantize : info.compress) = v;
                (std::string(key) == "quantize" ? info.quantizeFromModel : info.compressFromModel) = true;
            }
        }
        info.vertices = g->data.vertex_count();
        info.triangles = g->data.triangle_count();
        info.fileBytes = modelBytes;
        const std::uint64_t mem = mesh_memory_bytes(info.vertices, g->data.indices.size());
        for (const std::string& p : platforms) {
            meshBytes[p] += mem;
            double tris = 0;
            for (const ModelPlatformBudget& b : model_platform_budgets())
                if (b.platform == model_budget_class(p)) tris = double(b.triangles);
            tris = budget_value(budgets, "modelTriangles", p, tris);
            if (tris > 0 && double(info.triangles) > tris) {
                const double keep = tris / double(info.triangles);
                Finding f;
                f.kind = "mesh_over_budget";
                f.file = rel;
                f.command = "model.generate_lods";
                f.message = std::format("{} triangles, over the budget of {}", with_commas(info.triangles),
                                        with_commas(std::uint64_t(tris)));
                f.fix = std::format(
                    "Simplify it to about {} triangles. A mesh file no model document baked has nothing to attach LODs "
                    "to: run model.import_clean {{\"source\":\"{}\"}} first (it makes a model document from it), then "
                    "model.generate_lods {{\"model\":\"<that .model.json>\",\"levels\":3}} adds lighter copies "
                    "drawn when the model is small on screen; for the highest level, model.game_ready on the document "
                    "or a lower-poly source. A model that already has a document needs only model.generate_lods. "
                    "model.check {{\"path\":\"{}\"}} lists what else is wrong. The saving counted is for bringing the "
                    "top level down to the budget.",
                    with_commas(std::uint64_t(tris)), rel, rel);
                const std::uint64_t newMem = mesh_memory_bytes(std::uint64_t(double(info.vertices) * keep),
                                                               std::uint64_t(double(g->data.indices.size()) * keep));
                findings.add(p, std::move(f),
                             {std::uint64_t(double(info.fileBytes) * (1.0 - keep)), mem > newMem ? mem - newMem : 0});
            }
            for (const OptimizeFix& x : optimize_extra_mesh_fixes(info, p)) {
                Finding f;
                f.kind = "mesh_fix";
                f.file = rel;
                f.command = x.command;
                f.message = "the export can store this mesh smaller on " + p;
                f.fix = x.text;
                findings.add(p, std::move(f), {x.savedDiskBytes, x.savedMemoryBytes});
            }
        }
        meshRows.push_back(Json::object({{"file", rel},
                                         {"vertices", info.vertices},
                                         {"triangles", info.triangles},
                                         {"fileBytes", info.fileBytes},
                                         {"memoryBytes", mem}}));
    }

    // The project against its budgets, per platform
    Json platformsJson = Json::object();
    for (const std::string& p : platforms) {
        Json row = Json::object({{"textureMB", mb_of(texBytes[p])}, {"meshMB", mb_of(meshBytes[p])}});
        Json limits2 = Json::object();
        for (const BudgetKey& k : project_budget_keys()) {
            if (std::string(k.name) == "textureMemoryMB" || std::string(k.name) == "meshMemoryMB") {
                const double limit = budget_value(budgets, k.name, p, -1);
                if (limit <= 0) continue;
                const bool tex = std::string(k.name) == "textureMemoryMB";
                const std::uint64_t used = tex ? texBytes[p] : meshBytes[p];
                const bool over = double(used) > limit * double(kMiB);
                limits2[k.name] = Json::object({{"limitMB", limit}, {"usedMB", mb_of(used)}, {"over", over}});
                if (over) {
                    Finding f;
                    f.kind = tex ? "texture_memory_over_budget" : "mesh_memory_over_budget";
                    f.file = folder.empty() ? "(project)" : folder;
                    f.command = tex ? "assets.optimize_report" : "model.generate_lods";
                    f.message = std::format("{} MB of {} on {}, over the budget of {} MB (budgets.{})", mb_of(used),
                                            tex ? "textures" : "meshes", p, limit,
                                            k.name);  // one per platform: the numbers differ
                    f.fix = std::string(
                                "Apply the fixes of the largest files listed here, starting with the first row of ") +
                            (tex ? "`textures`" : "`meshes`") + ", until the total is under the budget.";
                    if (tex && !streaming.enabled)
                        f.fix += " Texture streaming (factoria.json render.textureStreaming: {\"enabled\": true}) "
                                 "keeps only "
                                 "the mip levels on screen in memory.";
                    findings.add(p, std::move(f), {0, used - std::uint64_t(limit * double(kMiB))});
                }
            }
        }
        row["budgets"] = limits2;
        // With texture streaming, the memory the streamed textures are kept within (textureMB counts every level).
        if (streaming.enabled)
            row["streamingBudgetMB"] = p == "web"                     ? streaming.webBudgetMB
                                       : p == "android" || p == "ios" ? streaming.mobileBudgetMB
                                                                      : streaming.budgetMB;
        platformsJson[p] = row;
    }

    std::vector<const Finding*> sorted;
    for (const auto& [key, f] : findings.byKey) sorted.push_back(&f);
    std::stable_sort(sorted.begin(), sorted.end(), [](const Finding* x, const Finding* y) {
        if (x->score() != y->score()) return x->score() > y->score();
        if (x->file != y->file) return x->file < y->file;
        return x->kind < y->kind;
    });
    Json findingsJson = Json::array();
    for (std::size_t i = 0; i < sorted.size() && int(i) < largest; ++i)
        findingsJson.push_back(finding_json(*sorted[i]));

    std::vector<const TextureRow*> byMem(scan.textures.size());
    for (std::size_t i = 0; i < byMem.size(); ++i) byMem[i] = &scan.textures[i];
    auto texMem = [](const TextureRow* t) { return texture_memory_bytes(t->width, t->height, "rgba8"); };
    std::stable_sort(byMem.begin(), byMem.end(), [&](const TextureRow* x, const TextureRow* y) {
        const auto mx = texMem(x), my = texMem(y);
        return mx != my ? mx > my : x->path < y->path;
    });
    Json texturesJson = Json::array();
    for (std::size_t i = 0; i < byMem.size() && int(i) < largest; ++i) {
        const TextureRow& t = *byMem[i];
        Json mem = Json::object(), fmt = Json::object();
        for (const std::string& p : platforms) {
            const std::string f = texture_memory_format(p, t.compression, t.width, t.height);
            fmt[p] = f;
            mem[p] = texture_memory_bytes(t.width, t.height, f);
        }
        texturesJson.push_back(Json::object({{"file", t.path},
                                             {"width", t.width},
                                             {"height", t.height},
                                             {"fileBytes", t.fileBytes},
                                             {"compression", t.compression.empty() ? "auto" : t.compression},
                                             {"format", fmt},
                                             {"memoryBytes", mem}}));
    }
    std::stable_sort(meshRows.begin(), meshRows.end(), [](const Json& x, const Json& y) {
        const auto mx = x["memoryBytes"].get<std::uint64_t>(), my = y["memoryBytes"].get<std::uint64_t>();
        return mx != my ? mx > my : x["file"].get<std::string>() < y["file"].get<std::string>();
    });
    if (int(meshRows.size()) > largest) meshRows.resize(std::size_t(largest));

    Json devices = Json::array();
    for (const DeviceBudget& d : device_budgets())
        devices.push_back(Json::object({{"id", d.id},
                                        {"name", d.name},
                                        {"platforms", d.platforms},
                                        {"gpuMemoryMB", d.gpuMemoryMB},
                                        {"doc", d.doc}}));
    Json skipped = Json::array();
    for (const Json& s : scan.skipped) skipped.push_back(s);

    Json result = Json::object(
        {{"estimate", true},
         {"platforms", platformsJson},
         {"summary", Json::object({{"textures", int(scan.textures.size())},
                                   {"meshes", meshesRead},
                                   {"diskBytes", totalDisk},
                                   {"findings", int(sorted.size())},
                                   {"findingsShown", int(findingsJson.size())},
                                   {"truncated", scan.truncated}})},
         {"findings", findingsJson},
         {"textures", texturesJson},
         {"meshes", meshRows},
         {"skipped", skipped},
         {"deviceBudgets", devices},
         {"notes",
          Json::array(
              {"Every number is an estimate made from file headers and the engine's layouts; nothing was run on a GPU. "
               "`saved` is what the fix would give on that platform (diskBytes: the file; memoryBytes: video "
               "memory), measured against the current state.",
               "Textures count their whole mip chain (x4/3). Block formats (UASTC/ETC1S) take 1 byte a pixel on "
               "the GPU. The web ships PNG unless a texture's import setting asks for uastc or etc1s, and it holds "
               "RGBA8 either way: WebGL2 has no guaranteed compressed format, so the loader decodes KTX2 to RGBA8 "
               "when the browser lacks one."})}});
    if (scan.truncated)
        result["warnings"] = Json::array(
            {"The project has more files than the report reads (" + std::to_string(kMaxFilesVisited) + " entries, " +
             std::to_string(kMaxMeshesRead) + " models): pass `folder` to look at one part at a time."});
    if (!scene.empty()) {
        result["scene"] = scene_report(projectDir, fs::normalize(scene), platforms, budgets, limits);
        if (measure) result["scene"]["measure"] = measure_scene(registry, fs::normalize(scene), result["scene"]);
    }
    Json steps = Json::array();
    if (sorted.empty())
        steps.push_back("Nothing to fix for the budgets in use. Set `budgets` in factoria.json "
                        "(docs/performance/PERFORMANCE_BUDGETS.md) to judge the project against your own limits.");
    else
        steps.push_back("Start with the first finding (the biggest saving); each `fix` says what to run or change. Run "
                        "the report again after.");
    if (scene.empty())
        steps.push_back("Add `scene` to estimate the GPU memory one scene needs, and `measure: true` to compare it "
                        "with a headless run.");
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

void register_optimize_report_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.readOnly = true;
    info.summary =
        "Report what the project's textures and meshes cost on each platform (disk and video memory), what to change "
        "and how much each change saves, against per-platform budgets; optionally estimate one scene's GPU memory.";
    info.description =
        "Reads every texture and glTF model of the project (or `folder`) and says, per platform, what each costs on "
        "disk "
        "and in video memory, what to change (`findings`: `kind`, `file`, `platforms`, `fix`, `saved`) and how much it "
        "saves, against the `budgets` of factoria.json. All numbers are ESTIMATES. Nothing is written. Details and "
        "example: docs/performance/PERFORMANCE_BUDGETS.md." FA_COMMAND_DETAILS
        "Reads every texture and glTF model of the project (or `folder`) and, for each platform (windows, macos, "
        "linux, ios, "
        "android, web), works out the video memory it takes there: textures by their size and the format the export "
        "gives "
        "them (RGBA8, or UASTC/ETC1S block formats on phones and by import setting; never on the web), meshes by the "
        "renderer's vertex layout (52 bytes a vertex, 4 an index). `findings` lists what to fix, biggest saving first, "
        "each "
        "with `kind` (texture_oversized, texture_not_block_sized, texture_uncompressed, texture_duplicate, "
        "mesh_over_budget, "
        "texture_memory_over_budget, mesh_memory_over_budget), the `file`, the `platforms` it applies to, `fix` (the "
        "command "
        "or import setting to use) and `saved` {platform: {diskBytes, memoryBytes}}. The limits are the `budgets` of "
        "factoria.json (maxTextureSize, textureMemoryMB, meshMemoryMB, sceneMemoryMB, modelTriangles; a number or one "
        "per "
        "platform), else the engine's defaults and the model budgets of model.check; `deviceBudgets` is the table of "
        "device "
        "classes. With factoria.json render.textureStreaming on, each platform also has `streamingBudgetMB`: the "
        "streamed "
        "textures are kept within it, whatever `textureMB` (every level of every texture) adds up to. With `scene` it "
        "also estimates the GPU memory of that scene (its textures, meshes, environment map, "
        "lightmaps, shadow atlas and render targets) per platform and says which device classes it fits; `measure` "
        "runs "
        "perf.measure on it and puts the measured texture memory beside the estimate. Every number is an ESTIMATE (the "
        "result "
        "says so and how it was made); nothing is written. Example: "
        "{\"platforms\":[\"android\",\"web\"],\"largest\":10,"
        "\"scene\":\"scenes/main.scene.json\"}. Docs: docs/performance/PERFORMANCE_BUDGETS.md.";
    info.inputSchema = Json::parse(R"({"type":"object","additionalProperties":false,"properties":{
        "platforms":{"type":"array","minItems":1,"items":{"type":"string","enum":["windows","macos","linux","ios","android","web"]},"description":"The platforms to report. Default: all six."},
        "folder":{"type":"string","x-fa-path":"read","description":"Project-relative folder to look at (default: the whole project). Use it on a big project to read one part at a time."},
        "largest":{"type":"integer","minimum":1,"maximum":200,"default":20,"description":"How many findings, textures and meshes to list (the biggest first)."},
        "scene":{"type":"string","x-fa-path":"read","description":"A scene or prefab file: estimate its GPU memory per platform (textures, meshes, environment map, lightmaps, shadow atlas, render targets)."},
        "measure":{"type":"boolean","default":false,"description":"With `scene`: run perf.measure on it (30 frames) and report the measured texture memory beside the estimate. Needs a GPU for a useful number."}}})");
    registry.add(info, [&registry, projectDir](const Json& args) {
        return run_report(registry, projectDir, args.is_null() ? Json::object() : args);
    });
    declare_command_capabilities(registry, {{kCommand, capability_sets::reads()}});
}

}  // namespace fa
