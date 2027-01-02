// The asset steps of every export: what assets.json's import settings ask for, applied to the files that ship.
#include <algorithm>

#include "export_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/live/files.h"

namespace fa::export_detail {

void ExportAssets::replace(const std::string& original, const std::string& shipped, const stdfs::path& source) {
    if (!original.empty()) {
        files.erase(std::remove(files.begin(), files.end(), original), files.end());
        project.staged.erase(original);
    }
    if (std::find(files.begin(), files.end(), shipped) == files.end()) files.push_back(shipped);
    project.staged[shipped] = source;
}

Result<void> prepare_game_assets(Project& p, const std::string& platform, std::vector<std::string>& files,
                                 ExportReport& report, const SetupContext& setup, bool vulkan, bool liveIndex,
                                 bool server) {
    // The sources of the assets, before the steps below swap some for their converted forms.
    Json live = Json::object();
    if (liveIndex) {
        for (const std::string& file : files) {
            const std::string path = fs::path_to_utf8(stdfs::path(file));
            if (path != assets::kManifestFile && live::file_kind(path) != live::FileKind::Asset) continue;
            fs::ReadStream in(fs::os_path(p.dir / stdfs::path(file)), std::ios_base::binary);
            if (!in) return err("export: cannot read '" + path + "'");
            Sha256 sha;
            std::vector<char> chunk(64u << 10);
            while (in) {
                in.read(chunk.data(), static_cast<std::streamsize>(chunk.size()));
                sha.update(chunk.data(), static_cast<std::size_t>(in.gcount()));
            }
            live[path] = sha.finish_hex();
        }
    }
    ExportAssets ea{p, platform, files, p.dir / ".factoria" / "export-cache" / platform, Json(), report, setup, vulkan};
    const bool hasManifest = std::find(files.begin(), files.end(), assets::kManifestFile) != files.end();
    ea.manifest = Json::object({{"format", assets::kManifestFormat}});
    if (hasManifest) {
        auto text = read_file(p.dir / assets::kManifestFile);
        auto parsed = text ? parse_json(*text, assets::kManifestFile) : Result<Json>(err("cannot read assets.json"));
        if (!parsed.ok() || !parsed->is_object())
            return err(std::string("export: ") + assets::kManifestFile +
                           " is not valid: " + (parsed.ok() ? "it must be a JSON object" : parsed.error().message),
                       "Run `factoria validate` and fix the file.");
        ea.manifest = std::move(*parsed);
        // Authoring data stays home: the game needs the import settings, not who made what or the house style.
        ea.manifest.erase("style");
        if (auto a = ea.manifest.find("assets"); a != ea.manifest.end() && a->is_object()) {
            for (auto it = a->begin(); it != a->end(); ++it)
                if (it->is_object()) it->erase("provenance");
            for (auto it = a->begin(); it != a->end();)
                it = it->is_object() && it->empty() ? a->erase(it) : std::next(it);
        }
    }

    // A dedicated server draws and plays nothing: no shaders to compile and no formats for a GPU or a mixer. Its models
    // are converted as a client's are, so that both collide with the same triangles.
    if (!server)
        if (auto r = convert_shaders(ea); !r.ok())
            return r;  // first: a material that does not compile stops the export before slow steps
    if (auto r = convert_displacement(ea, server); !r.ok()) return r;  // before the textures: it drops maps
    if (!server)
        if (auto r = convert_textures(ea); !r.ok()) return r;
    if (auto r = convert_meshes(ea); !r.ok()) return r;
    if (!server)
        if (auto r = convert_clusters(ea); !r.ok()) return r;  // a server draws nothing
    if (auto r = server ? stand_in_client_assets(ea) : convert_audio(ea); !r.ok()) return r;
    if (auto r = stage_builtin_fonts(ea); !r.ok()) return r;
    if (auto r = strip_asset_sources(ea); !r.ok()) return r;
    if (auto r = strip_graph_editor_data(ea); !r.ok()) return r;

    if (liveIndex) {
        const stdfs::path index = ea.cacheDir / std::string(live::kAssetIndexFile);
        std::string e;
        const Json json = Json::object({{"format", std::string(live::kAssetIndexFormat)}, {"files", std::move(live)}});
        if (!write_file(index, dump_json(json), &e)) return err("export: " + e);
        ea.replace("", std::string(live::kAssetIndexFile), index);
    }

    if (hasManifest || ea.manifest.size() > 1) {
        const stdfs::path shipped = ea.cacheDir / assets::kManifestFile;
        std::string e;
        if (!write_file(shipped, dump_json(ea.manifest), &e)) return err("export: " + e);
        ea.replace(assets::kManifestFile, assets::kManifestFile, shipped);
    }
    std::sort(files.begin(), files.end());
    return {};
}

}  // namespace fa::export_detail
