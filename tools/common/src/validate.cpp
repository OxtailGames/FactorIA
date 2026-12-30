#include "fa/tooling/validate.h"

#include <algorithm>
#include <array>
#include <cctype>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <map>
#include <memory>
#include <set>
#include <sstream>

#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/palette.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "fa/core/video.h"
#include "fa/physics/physics.h"
#include "fa/platform/input.h"
#include "fa/render/builtin_fonts.h"
#include "fa/render/hdri.h"
#include "fa/scene/aircraft.h"
#include "fa/scene/camera_mask.h"
#include "fa/scene/components.h"
#include "fa/scene/geo_cache.h"
#include "fa/scene/light_advice.h"
#include "fa/runtime/plugins.h"
#include "fa/runtime/project.h"
#include "fa/scene/mesh_geometry.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/vehicle.h"
#include "fa/scene/rich_text.h"
#include "fa/scene/sprite_animator.h"
#include "fa/scene/serialize.h"
#include "fa/scene/thrust.h"
#include "fa/scene/tilemap.h"
#include "fa/scene/ui_rect.h"
#include "fa/scene/weather.h"
#include "fa/scene/world.h"
#include "fa/scene/xr_origin.h"
#include "fa/ui/xr_layout.h"
#include "fa/services/network.h"
#include "fa/services/platform.h"
#include "fa/tooling/ads_release.h"
#include "fa/tooling/audio_analysis.h"
#include "fa/tooling/export_settings.h"
#include "fa/tooling/feedback.h"
#include "fa/tooling/feedback_check.h"
#include "fa/tooling/art_check.h"
#include "fa/tooling/icons.h"
#include "fa/tooling/level_bake.h"
#include "fa/tooling/publish.h"
#include "fa/tooling/secret_scan.h"
#include "fa/tooling/skills.h"
#include "fa/tooling/shaders.h"
#include "fa/ui/ui.h"
#include "assets_internal.h"
#include "validate_anim.h"
#include "localization_check.h"
#include "fa/audio/snapshots.h"
#include "js_scan.h"
#include "shaders_internal.h"
#include "player_commands.h"
#include "project_refs.h"
#include "script_lint.h"
#include "util.h"

namespace fa {

namespace stdfs = std::filesystem;

namespace {
struct PropsCheck {
    std::string file, pointer, module;
    Json props;
};

struct Ctx {
    std::string dir;
    ImportLimits importLimits;  // the project's, for the pictures the checks decode
    std::vector<PropsCheck> propChecks;
    std::set<std::string> spriteTextures;  // what Sprites draw, for the asset checks
    std::set<std::string>
        vfxEffects;         // the files scenes and prefabs name in a Vfx.effect (checked as effect documents)
    bool artRules = false;  // assets.json style sets a rule a picture can be measured against
    ProjectArtUse artUse;   // where the scenes draw each texture, for those rules (texelsPerUnit)
    std::map<std::string, Error>
        videoProblems;  // video path -> why the decoder refuses it (empty message = fine), each file is opened once
    std::map<std::string, std::string> hdriProblems;  // environment map path -> why hdri_check refuses it ("" = fine)
    std::vector<localization_detail::SceneText>
        sceneTexts;                  // what scenes and prefabs show, for the string-table and glyph checks
    LocalizationParse localization;  // the "localization" section of factoria.json
    bool analyticsDeclared = false;  // factoria.json "analytics" has an endpoint
    bool networkDeclared = false;    // factoria.json "network" lists at least one host
    std::vector<PlatformCatalog::TextKeyRef>
        catalogKeys;                         // locale keys the "platform" catalog names, checked with the string tables
    bool projectFileRead = false;            // factoria.json parsed as an object
    std::vector<std::string> exportExclude;  // "export.exclude" of factoria.json: what the export leaves out
    RichTextStyle richStyle;                 // the "text" section of factoria.json, for the markup checks
    std::set<std::string> boldSuggested;     // fonts already told to get a bold face (one warning per font)
    std::map<std::string, int>
        tilemapValues;  // Tilemap.rules.values of every scene and prefab (first one wins): names for rewrite documents
    std::set<int> tilemapValueNumbers;  // every number those values give, for the "can never match" check
    std::set<std::string> entityTags;   // every tag a scene or prefab entity carries, for Camera.showTags / hideTags
    struct CameraTags {
        std::string file, pointer;
        std::vector<std::string> show, hide;
    };
    std::vector<CameraTags> cameraTags;  // the lists of every Camera in a scene or prefab
    std::map<std::string, std::vector<std::string>>
        faceDocFiles;  // ".visemes.json" / ".moods.json" -> the project's files of that kind, found once per validate
    ValidationReport report;
    const std::vector<std::string>& face_doc_files(const std::string& suffix) {
        auto it = faceDocFiles.find(suffix);
        if (it == faceDocFiles.end())
            it = faceDocFiles.emplace(suffix, assets_detail::find_files_with_suffix(dir, suffix)).first;
        return it->second;
    }
    void error(std::string file, std::string pointer, std::string msg, std::string hint = {}) {
        report.errors.push_back({std::move(file), std::move(pointer), std::move(msg), std::move(hint)});
    }
    void warn(std::string file, std::string pointer, std::string msg, std::string hint = {}) {
        report.warnings.push_back({std::move(file), std::move(pointer), std::move(msg), std::move(hint)});
    }
};

bool is_builtin_mesh(const std::string& m) {
    static const std::set<std::string> v = {"cube", "sphere", "plane", "cylinder", "capsule", "cone", "quad"};
    return v.count(m) > 0;
}

// Restores the global VFS root on scope exit.
struct RootGuard {
    stdfs::path saved;
    explicit RootGuard(const stdfs::path& root) : saved(fs::project_root()) { fs::set_project_root(root); }
    ~RootGuard() { fs::set_project_root(saved); }
};

// The "kind" of a *.material.json ("mesh" when it names none); "" when the file cannot be read as a JSON object.
std::string material_kind_of_file(const std::string& dir, const std::string& rel) {
    auto text = tooling_detail::read_file(stdfs::path(dir) / rel);
    if (!text) return {};
    auto parsed = parse_json(*text, rel);
    if (!parsed.ok() || !parsed->is_object()) return {};
    const auto kind = parsed->find("kind");
    if (kind == parsed->end()) return "mesh";
    return kind->is_string() ? kind->get<std::string>() : std::string();
}

void check_asset_value(Ctx& c, const std::string& file, const std::string& pointer, const FieldInfo& f,
                       const Json& value, const std::string& typeName = std::string()) {
    if (!value.is_string()) return;
    std::string path = value.get<std::string>();
    if (path.empty()) return;
    if (f.assetType == "mesh" && is_builtin_mesh(path)) return;
    if (f.assetType == "palette" && builtin_palette(path)) return;  // a built-in palette name is not a file
    // "target:<name>" is the live picture of the Camera whose renderTarget is <name>, not a file (docs/RENDERING.md, "Render targets").
    if (f.assetType == "texture" && path.rfind("target:", 0) == 0) {
        Camera probe;
        probe.renderTarget = path.substr(7);
        const std::string problem =
            probe.renderTarget.empty() ? "it has no name after \"target:\"" : camera_render_target_problem(probe);
        if (!problem.empty())
            c.error(file, pointer, "The texture '" + path + "' names a render target, but " + problem + ".",
                    "Write \"target:\" and the name of a Camera.renderTarget: letters, digits, '_', '-' and '.', up to "
                    "64 characters, e.g. \"target:book\".");
        return;
    }
    // "compute:<n>" is compute image n (compute.create_image), made while the game runs: not a file, so it is never "missing".
    if (f.assetType == "texture" && path.rfind("compute:", 0) == 0) {
        const std::string number = path.substr(8);
        const bool digits = !number.empty() && number.size() <= 9 &&
                            std::all_of(number.begin(), number.end(), [](char ch) { return ch >= '0' && ch <= '9'; });
        if (!digits || std::stoi(number) < 1)
            c.error(file, pointer,
                    "The texture '" + path + "' names a compute image, but " +
                        (number.empty() ? std::string("it has no number after \"compute:\"")
                                        : "'" + number + "' is not an image number") +
                        ".",
                    "Write \"compute:\" and the textureId compute.create_image returned, e.g. \"compute:1\"; the image "
                    "exists only while the game runs, so set it from a script.");
        return;
    }
    if (f.assetType == "mesh" && MeshStore::is_id(path)) {
        // The ids of procedural meshes live in the World of a running scene only: a file that names one points to nothing.
        c.error(file, pointer,
                "'" + path + "' is a procedural mesh id: it exists only while the scene that built it runs.",
                "Set the mesh from a script (MeshRenderer.mesh = the id mesh.create returned), or write the mesh to a "
                "file with "
                "mesh.save(m, \"assets/models/name.glb\") (or the mesh.save command) and use that path here.");
        return;
    }
    // A built-in font ("builtin:serif", or one face of it, "builtin:serif#bold") is a file of the engine, not of the project.
    if (f.assetType == "font" && (path == "builtin" || path.rfind("builtin:", 0) == 0)) {
        const std::string family = path.substr(0, path.find('#'));
        if (find_builtin_font(family)) return;
        std::vector<std::string> names;
        for (const BuiltinFont& b : builtin_fonts()) names.push_back(b.name);
        const std::string m = closest_match(family, names);
        c.error(file, pointer, "Unknown built-in font '" + path + "'.",
                (m.empty() ? std::string() : "Did you mean '" + m + "'? ") + "The built-in fonts are " +
                    builtin_font_list() + "; or use a .ttf path inside the project, e.g. assets/fonts/MyFont.ttf.");
        return;
    }
    if (f.assetType == "material") {
        if (const std::string shape = shaders_detail::material_path_shape_problem(path); !shape.empty()) {
            std::string fixed = path;
            std::replace(fixed.begin(), fixed.end(), '\\', '/');
            const std::string m = closest_match(fixed, find_material_files(c.dir));
            c.error(file, pointer, "The material path '" + path + "' " + shape + ".",
                    "Write the path relative to the project, with forward slashes, inside the project: " +
                        (m.empty() ? std::string("\"materials/wave.material.json\"") : "'" + m + "'") + ".");
            return;
        }
    }
    // A material field (MeshRenderer.material, Sprite.material, SceneSettings.skyMaterial...) names a *.material.json:
    // anything else, or a file that is not there, is answered with the project's materials.
    if (f.assetType == "material" && (!path.ends_with(".material.json") || !stdfs::exists(stdfs::path(c.dir) / path))) {
        const std::vector<std::string> materials = find_material_files(c.dir);
        const std::string m = closest_match(path, materials);
        std::string hint = m.empty() ? std::string() : "Did you mean '" + m + "'? ";
        if (materials.empty())
            hint += "The project has no materials yet: create one (docs/SHADERS.md) or leave this empty.";
        else
            hint += "The project's materials are " +
                    join(std::vector<std::string>(materials.begin(),
                                                  materials.begin() + std::min<std::size_t>(materials.size(), 6)),
                         ", ") +
                    (materials.size() > 6 ? ", ..." : "") + ".";
        c.error(file, pointer,
                !path.ends_with(".material.json")
                    ? "'" + path + "' is not a material: a material path ends in .material.json."
                    : "Material '" + path + "' does not exist.",
                hint);
        return;
    }
    // A Light.function is drawn by a material of kind "light": any other kind is ignored at run time.
    if (f.assetType == "material" && f.name == "function") {
        const std::string kind = material_kind_of_file(c.dir, path);
        if (!kind.empty() && kind != "light") {
            std::vector<std::string> functions;
            for (const std::string& m : find_material_files(c.dir))
                if (material_kind_of_file(c.dir, m) == "light") functions.push_back(m);
            c.error(file, pointer,
                    "Material '" + path + "' is of kind \"" + kind +
                        "\", but Light.function needs kind \"light\": the light shines without it.",
                    (functions.empty() ? std::string("The project has no light function yet: ")
                                       : "The project's light functions are " +
                                             join(std::vector<std::string>(
                                                      functions.begin(),
                                                      functions.begin() + std::min<std::size_t>(functions.size(), 6)),
                                                  ", ") +
                                             (functions.size() > 6 ? ", ..." : "") + ". Or ") +
                        "set \"kind\": \"light\" in " + path + " (docs/rendering/RENDERING_LIGHT_FUNCTIONS.md).");
        }
    }
    // The sky of a scene is drawn by a material of kind "sky": any other kind is ignored at run time (the gradient is
    // drawn), which looks like a bug in the shader. A material that cannot be read is validate_materials' to report.
    if (f.assetType == "material" && f.name == "skyMaterial") {
        const std::string kind = material_kind_of_file(c.dir, path);
        if (!kind.empty() && kind != "sky") {
            std::vector<std::string> skies;
            for (const std::string& m : find_material_files(c.dir))
                if (material_kind_of_file(c.dir, m) == "sky") skies.push_back(m);
            c.error(file, pointer,
                    "Material '" + path + "' is of kind \"" + kind +
                        "\", but SceneSettings.skyMaterial needs kind \"sky\": the built-in sky gradient is drawn "
                        "instead.",
                    (skies.empty()
                         ? std::string("The project has no sky material yet: ")
                         : "The project's sky materials are " +
                               join(std::vector<std::string>(skies.begin(),
                                                             skies.begin() + std::min<std::size_t>(skies.size(), 6)),
                                    ", ") +
                               (skies.size() > 6 ? ", ..." : "") + ". Or ") +
                        "set \"kind\": \"sky\" in " + path + " (docs/SHADERS.md, \"Sky materials\").");
        }
    }
    // A LipSync.visemes or Face.moods field names a *.visemes.json / *.moods.json: another kind of file is answered with the project's.
    if (f.assetType == "visemes" || f.assetType == "moods") {
        const std::string suffix = f.assetType == "visemes" ? ".visemes.json" : ".moods.json";
        if (!ends_with(to_lower(path), suffix)) {
            const std::vector<std::string>& docs = c.face_doc_files(suffix);
            const std::string m = closest_match(path, docs);
            c.error(file, pointer,
                    "'" + path + "' is not a " + f.assetType + " document: its name does not end in " + suffix + ".",
                    (m.empty() ? std::string() : "Did you mean '" + m + "'? ") +
                        (docs.empty()
                             ? "The project has no " + suffix +
                                   " file yet: make one (audio.visemes makes a visemes track "
                                   "from a voice clip; docs/animation/ANIMATION_FACES.md)."
                             : "The project's are " +
                                   join(std::vector<std::string>(docs.begin(),
                                                                 docs.begin() + std::min<std::size_t>(docs.size(), 6)),
                                        ", ") +
                                   (docs.size() > 6 ? ", ..." : "") + "."));
            return;
        }
    }
    // VoxelVolume.document names a *.voxel.json and LevelGeometry.document a *.level.json of the project (the only "any" fields
    // called document).
    if (f.assetType == "any" && f.name == "document") {
        const bool level = typeName == "LevelGeometry";
        const std::string suffix = level ? ".level.json" : ".voxel.json";
        const std::string what = level ? "level document" : "voxel document";
        if (!ends_with(to_lower(path), suffix) || !stdfs::exists(stdfs::path(c.dir) / path)) {
            std::vector<std::string> docs;
            std::error_code vec;
            for (stdfs::recursive_directory_iterator it(c.dir, stdfs::directory_options::skip_permission_denied, vec),
                 end;
                 !vec && it != end && docs.size() < 500; it.increment(vec)) {
                const std::string name = it->path().filename().string();
                if (it->is_directory(vec) &&
                    ((it.depth() == 0 && name == "build") || name == "node_modules" || starts_with(name, "."))) {
                    it.disable_recursion_pending();
                    continue;
                }
                if (it->is_regular_file(vec) && ends_with(to_lower(name), suffix))
                    docs.push_back(stdfs::relative(it->path(), c.dir, vec).generic_string());
            }
            std::sort(docs.begin(), docs.end());
            const std::string m = closest_match(path, docs);
            c.error(file, pointer,
                    !ends_with(to_lower(path), suffix)
                        ? "'" + path + "' is not a " + what + ": its name does not end in " + suffix + "."
                        : "The " + what + " '" + path + "' does not exist.",
                    (m.empty() ? std::string() : "Did you mean '" + m + "'? ") +
                        (docs.empty()
                             ? "The project has no *" + suffix + " yet: make one with " +
                                   (level ? "level.create (docs/modeling/MODELING_LEVELS.md)."
                                          : "voxel.create (docs/modeling/MODELING_VOXELS.md).")
                             : "The project's are " +
                                   join(std::vector<std::string>(docs.begin(),
                                                                 docs.begin() + std::min<std::size_t>(docs.size(), 6)),
                                        ", ") +
                                   (docs.size() > 6 ? ", ..." : "") + "."));
            return;
        }
    }
    if (!stdfs::exists(stdfs::path(c.dir) / path)) {
        // Suggest a similar file in the same folder.
        std::string hint = "Create the file or fix the path (project-relative, forward slashes).";
        if (f.assetType == "palette" && path.find('.') == std::string::npos && path.find('/') == std::string::npos)
            hint = "'" + path + "' is not a built-in palette either. " + did_you_mean(path, builtin_palette_names()) +
                   " Or create the palette file (.pal, .gpl, .hex) and give its project-relative path.";
        stdfs::path parent = (stdfs::path(c.dir) / path).parent_path();
        std::error_code ec;
        if (stdfs::is_directory(parent, ec)) {
            std::vector<std::string> names;
            for (const auto& e : stdfs::directory_iterator(parent, ec)) names.push_back(e.path().filename().string());
            std::string m = closest_match(stdfs::path(path).filename().string(), names);
            if (!m.empty()) hint = "Did you mean '" + (stdfs::path(path).parent_path() / m).generic_string() + "'?";
        }
        c.error(file, pointer, "Asset '" + path + "' (" + f.assetType + ") does not exist.", hint);
        return;
    }
    if (f.assetType ==
        "hdri") {  // it exists: is it a picture the renderer reads? (a .png named .hdr, a cube cross, a light probe)
        auto seen = c.hdriProblems.find(path);
        if (seen == c.hdriProblems.end()) {
            std::string problem;
            const std::string extension = to_lower(stdfs::path(path).extension().generic_string());
            if (extension != ".hdr" && extension != ".exr") {
                problem = "'" + path +
                          "' is not a .hdr or .exr file: only Radiance .hdr and OpenEXR panoramas are read. Hint: "
                          "Convert it to an equirectangular .hdr or .exr and import it with assets.import.";
            } else {
                // The header is all hdri_check reads: not the whole panorama, which can be hundreds of megabytes.
                std::ifstream in(stdfs::path(c.dir) / stdfs::path(path), std::ios::binary);
                // hdr_info's own header limit; an .exr header may be larger (comments, many channels or parts).
                std::vector<char> head(extension == ".exr" ? std::size_t(1) << 20 : 16384);
                in.read(head.data(), std::streamsize(head.size()));
                auto check =
                    hdri_check(reinterpret_cast<const std::uint8_t*>(head.data()), std::size_t(in.gcount()), path);
                if (!check.ok())
                    problem =
                        check.error().message + (check.error().hint.empty() ? "" : " Hint: " + check.error().hint);
            }
            seen = c.hdriProblems.emplace(path, problem).first;
        }
        if (!seen->second.empty())
            c.error(
                file, pointer, "The environment map cannot be used: " + seen->second,
                "Import an equirectangular .hdr or .exr with assets.import (a panorama twice as wide as it is tall).");
    }
    if (f.assetType == "video") {  // it exists: can the engine play it? (a renamed .mp4 is the usual mistake)
        auto seen = c.videoProblems.find(path);
        if (seen == c.videoProblems.end()) {
            std::ifstream in(stdfs::path(c.dir) / path, std::ios::binary);
            auto bytes = std::make_shared<const std::vector<std::uint8_t>>((std::istreambuf_iterator<char>(in)),
                                                                           std::istreambuf_iterator<char>());
            auto decoder = VideoDecoder::open(bytes, path, c.importLimits);
            seen = c.videoProblems.emplace(path, decoder.ok() ? Error{} : decoder.error()).first;
        }
        if (!seen->second.message.empty())
            c.error(file, pointer, "The video cannot be played: " + seen->second.message,
                    seen->second.hint.empty() ? "Import it again with assets.import." : seen->second.hint);
    }
}

std::string color_text(const std::array<double, 4>& v, std::size_t n) {
    std::string out = "[";
    for (std::size_t i = 0; i < n; ++i) {
        std::ostringstream o;
        o << std::round(v[i] * 1000.0) / 1000.0;
        out += (i ? ", " : "") + o.str();
    }
    return out + "]";
}

// A colour written as numbers is read as 0..255 when ANY channel is over 1 (json_to<Color>), so [255, 255, 255, 1] is an
// alpha of 1/255 (nearly invisible) and [1, 1, 1, 255] a black of 1/255. All bytes ([255, 128, 0, 255]) or all 0..1 is fine, and
// a channel of 0 is the same in both. A colour whose channels are over 1 but none over 8 ([2, 2, 2], [1.5, 3, 0]) has no channel
// in 0..1 to make it a mix, and reads as under 4% bright: nobody writes bytes that dark on purpose, so it is warned too (the
// try at "brighter than white"). `strengthField` is the HDR multiplier of an emissive colour (MeshRenderer.emissiveStrength),
// named in the hint, or empty. A colour written 0..255 in every channel is read as meant; it is warned too (colours are
// written 0..1) unless the field may be brighter than white (`mayExceedWhite`: emissive and light colours).
void check_color_array(Ctx& c, const std::string& file, const std::string& pointer, const Json& v,
                       const std::string& strengthField = {}, bool mayExceedWhite = false) {
    if (!v.is_array() || v.size() < 3 || v.size() > 4) return;
    std::array<double, 4> ch{0, 0, 0, 1};
    bool over = false, small = false;
    double largest = 0.0;
    for (std::size_t i = 0; i < v.size(); ++i) {
        if (!v[i].is_number()) return;
        ch[i] = v[i].get<double>();
        over = over || ch[i] > 1.0;
        small = small || (ch[i] > 0.0 && ch[i] <= 1.0);
        largest = std::max(largest, ch[i]);
    }
    const std::string glow = strengthField.empty() ? std::string()
                                                   : " To glow brighter than white keep the colour in 0..1 and raise " +
                                                         strengthField + " (an HDR multiplier, 1 = as written).";
    if (over && !small && largest <= 8.0) {  // [2, 2, 2]: nobody writes a 0..255 colour this dark on purpose
        std::array<double, 4> bytes = ch;
        for (std::size_t i = 0; i < v.size(); ++i) bytes[i] = ch[i] / 255.0;
        c.warn(file, pointer,
               "The colour " + color_text(ch, v.size()) +
                   " has a channel over 1, so the engine reads it as 0..255 and divides every "
                   "channel by 255: it is " +
                   color_text(bytes, v.size()) +
                   " (0..1), almost black. A colour in 0..1 cannot be brighter than white." + glow,
               "Write every channel in 0..1 ([1, 1, 1, 1]) or every channel in 0..255 ([255, 255, 255, 255]), or use "
               "\"#rrggbbaa\". A colour brighter than white is an object: {\"r\": 2, \"g\": 2, \"b\": 2, \"a\": 1}.");
        return;
    }
    if (over && !small && !mayExceedWhite) {  // [255, 128, 0]
        std::array<double, 4> read = ch;
        for (std::size_t i = 0; i < v.size(); ++i) read[i] = ch[i] / 255.0;
        c.warn(file, pointer,
               "The colour " + color_text(ch, v.size()) +
                   " is written 0..255: the engine reads it that way (every channel divided by 255), but colours are "
                   "written 0..1, as " +
                   color_text(read, v.size()) + ".",
               "Write " + color_text(read, v.size()) + ", or use \"#rrggbb\".");
        return;
    }
    if (!over || !small) return;
    std::array<double, 4> bytes = ch, unit = ch;
    for (std::size_t i = 0; i < v.size(); ++i) {
        bytes[i] = ch[i] / 255.0;
        unit[i] = std::min(1.0, ch[i]);
    }
    c.warn(file, pointer,
           "The colour " + color_text(ch, v.size()) +
               " mixes channels over 1 with channels at most 1. The engine reads a colour as "
               "0..255 when any channel is over 1, so every channel is divided by 255: it is " +
               color_text(bytes, v.size()) + " (0..1). If you meant " + color_text(unit, v.size()) +
               " (the 0..1 reading of the small channels), it is not; if you "
               "meant bytes, a channel of 1 is 1/255, nearly zero, and this is fine." +
               glow,
           "Write every channel in 0..1 ([1, 1, 1, 1]) or every channel in 0..255 ([255, 255, 255, 255]), or use "
           "\"#rrggbbaa\".");
}

bool has_field(const TypeInfo& t, const std::string& name) {
    for (const FieldInfo& f : t.fields)
        if (f.name == name) return true;
    return false;
}

// A state a Weather names (Weather.state, a schedule or pool entry): a built-in name, or the project path of a weather state document.
// Neither is an error with the built-in names (did you mean) or the project's weather documents.
void check_weather_state_name(Ctx& c, const std::string& file, const std::string& pointer, const Json& value) {
    if (!value.is_string()) return;
    const std::string name = value.get<std::string>();
    if (name.empty() || builtin_weather_state(name)) return;
    const bool looksLikeFile = name.find('/') != std::string::npos || name.find('\\') != std::string::npos ||
                               ends_with(to_lower(name), ".json");
    if (!looksLikeFile) {
        c.error(file, pointer, "'" + name + "' is not a weather state: it is neither a built-in state nor a file.",
                did_you_mean(name, builtin_weather_state_names()) +
                    " The built-in states are clear, cloudy, rain, storm, snow, fog and sandstorm; your own state is "
                    "the path of a *.weather.json, e.g. \"assets/weather/monsoon.weather.json\" (weather.create "
                    "writes one).");
        return;
    }
    if (name.find('\\') != std::string::npos) {
        c.error(file, pointer, "'" + name + "' has a backslash: project paths are written with forward slashes.",
                "Write the path with '/', e.g. \"assets/weather/monsoon.weather.json\".");
        return;
    }
    if (!assets_detail::path_inside_project(name)) {
        c.error(file, pointer, "'" + name + "' is not a path inside the project.",
                "Write a project-relative path with forward slashes, e.g. \"assets/weather/monsoon.weather.json\"; an "
                "absolute path or one with '..' leaves the project and is not exported with it.");
        return;
    }
    const stdfs::path full = fs::os_path(fs::path_from_utf8(c.dir) / fs::path_from_utf8(name));
    std::error_code ec;
    if (!stdfs::exists(full, ec)) {
        std::string hint = "Create the file with weather.create or fix the path (project-relative, forward slashes).";
        const stdfs::path parent = full.parent_path();
        if (stdfs::is_directory(parent, ec)) {
            std::vector<std::string> names;
            for (const auto& e : stdfs::directory_iterator(parent, ec))
                names.push_back(fs::path_to_utf8(e.path().filename()));
            const std::size_t slash = name.find_last_of('/');
            const std::string leaf = slash == std::string::npos ? name : name.substr(slash + 1);
            const std::string m = closest_match(leaf, names);
            if (!m.empty())
                hint = "Did you mean '" + (slash == std::string::npos ? m : name.substr(0, slash + 1) + m) + "'?";
        }
        c.error(file, pointer, "The weather state file '" + name + "' does not exist.", hint);
        return;
    }
    if (!ends_with(to_lower(name), ".weather.json"))
        c.warn(file, pointer,
               "'" + name + "' is not named *.weather.json, so project.validate does not check its contents.",
               "Rename it to end in .weather.json (and update this path).");
}

void check_weather_refs(Ctx& c, const std::string& file, const std::string& pointer, const Json& fields) {
    if (!fields.is_object()) return;
    if (fields.contains("state")) check_weather_state_name(c, file, pointer + "/state", fields["state"]);
    for (const char* list : {"schedule", "pool"}) {
        if (!fields.contains(list) || !fields[list].is_array()) continue;
        const Json& entries = fields[list];
        for (std::size_t i = 0; i < entries.size(); ++i)
            if (entries[i].is_object() && entries[i].contains("state"))
                check_weather_state_name(c, file, pointer + "/" + list + "/" + std::to_string(i) + "/state",
                                         entries[i]["state"]);
    }
}

// A LevelGeometry that names a bake folder: the files are drawn only while they match the document, so a stale or missing bake is
// worth saying (the level is built live meanwhile, with one warning at run time).
void check_level_bake_ref(Ctx& c, const std::string& file, const std::string& pointer, const Json& fields) {
    if (!fields.is_object() || !fields.contains("baked") || !fields["baked"].is_string() ||
        !fields.contains("document") || !fields["document"].is_string())
        return;
    const std::string baked = fields["baked"].get<std::string>(), document = fields["document"].get<std::string>();
    if (baked.empty() || !ends_with(to_lower(document), ".level.json") || !stdfs::exists(stdfs::path(c.dir) / document))
        return;
    const LevelBakeStatus status = level_bake_status(c.dir, document, baked);
    if (status.state == LevelBakeState::Fresh || status.state == LevelBakeState::Broken)
        return;  // a broken document is reported itself
    const std::string state = status.state == LevelBakeState::Missing ? "missing" : "stale";
    c.warn(file, pointer + "/baked",
           "The bake of '" + document + "' in '" + baked + "' is " + state + ": " + status.reason +
               ". The level is built live from the document until it is baked again, and the game logs a warning.",
           "Bake it again with: factoria call level.bake '" +
               (baked == level_bake_default_folder(document) ? Json::object({{"path", document}})
                                                             : Json::object({{"path", document}, {"out", baked}}))
                   .dump() +
               "' (factoria export bakes the levels that were baked before).");
}

void check_component_assets(Ctx& c, const std::string& file, const std::string& pointer, const std::string& typeName,
                            const Json& fields) {
    if (typeName == "Weather") check_weather_refs(c, file, pointer, fields);
    if (typeName == "LevelGeometry") check_level_bake_ref(c, file, pointer, fields);
    const TypeInfo* t = TypeRegistry::global().find(typeName);
    if (!t || !fields.is_object()) return;
    for (const FieldInfo& f : t->fields)
        if (f.kind == FieldKind::Color && !f.multiplier && fields.contains(f.name))
            check_color_array(c, file, pointer + "/" + f.name, fields[f.name],
                              f.name == "emissive" && has_field(*t, "emissiveStrength") ? typeName + ".emissiveStrength"
                                                                                        : std::string(),
                              f.name == "emissive" || f.name == "ambientLight" ||
                                  (f.name == "color" && (typeName == "Light" || typeName == "Light2D")));
    tooling_detail::for_each_component_asset(typeName, fields, pointer,
                                             [&](const std::string& ptr, const FieldInfo& f, const Json& value) {
                                                 check_asset_value(c, file, ptr, f, value, typeName);
                                             });
}

// Tilemap.rules.values of the project (scenes and prefabs): the names a rewrite document may use when it runs on that Tilemap.
void collect_tilemap_values(Ctx& c, const Json& tilemap) {
    if (!tilemap.is_object() || !tilemap.contains("rules") || !tilemap["rules"].is_object()) return;
    const Json& rules = tilemap["rules"];
    if (!rules.contains("values") || !rules["values"].is_object()) return;
    for (auto it = rules["values"].begin(); it != rules["values"].end(); ++it) {
        if (!it.value().is_number_integer()) continue;
        const long long v = it.value().get<long long>();
        if (v < 1 || v > 65535) continue;
        c.tilemapValues.emplace(it.key(), int(v));
        c.tilemapValueNumbers.insert(int(v));
    }
}

// The structure of Tilemap data (tiles vs width*height, rows, solidTiles) is checked by the scene loader; here the tile
// indices are compared with the tileset image, which needs the file. `fields` is the Tilemap object as written.
void check_tilemap_tileset(Ctx& c, const std::string& file, const std::string& pointer, const Json& fields) {
    if (!fields.is_object() || !fields.contains("tileset") || !fields["tileset"].is_string() ||
        !fields.contains("tiles") || !fields["tiles"].is_array())
        return;
    const std::string path = fields["tileset"].get<std::string>();
    if (path.empty() || !stdfs::exists(stdfs::path(c.dir) / path))
        return;  // a missing file is reported as a missing asset
    auto img = load_image(path, c.importLimits);
    if (!img.ok()) return;
    Tilemap tm;
    if (fields.contains("tileSize") && fields["tileSize"].is_array() && fields["tileSize"].size() == 2 &&
        fields["tileSize"][0].is_number() && fields["tileSize"][1].is_number())
        tm.tileSize = {fields["tileSize"][0].get<float>(), fields["tileSize"][1].get<float>()};
    if (fields.contains("columns") && fields["columns"].is_number_integer()) tm.columns = fields["columns"].get<int>();
    if (fields.contains("margin") && fields["margin"].is_number_integer()) tm.margin = fields["margin"].get<int>();
    if (fields.contains("spacing") && fields["spacing"].is_number_integer()) tm.spacing = fields["spacing"].get<int>();
    const int count = tileset_tile_count(tm, img->width, img->height);
    if (count <= 0) return;
    // First offending tile (flat or rows form) and how many there are.
    std::string firstPointer;
    long long firstValue = 0, offenders = 0;
    auto visit = [&](const Json& v, const std::string& ptr) {
        if (!v.is_number() || v.get<double>() < 0)
            return;  // empty (-1) or not a tile; flip / rotate flags are not part of the index
        const long long index = static_cast<long long>(v.get<double>()) & kTileIndexMask;
        if (index < count) return;
        if (offenders++ == 0) {
            firstPointer = ptr;
            firstValue = index;
        }
    };
    const Json& tiles = fields["tiles"];
    for (std::size_t i = 0; i < tiles.size(); ++i) {
        if (tiles[i].is_array())
            for (std::size_t k = 0; k < tiles[i].size(); ++k)
                visit(tiles[i][k], "/tiles/" + std::to_string(i) + "/" + std::to_string(k));
        else
            visit(tiles[i], "/tiles/" + std::to_string(i));
    }
    if (offenders == 0) return;
    // `columns` unset (0) is derived from the image, so a mismatch can only come from an explicit value.
    const Tilemap packed = [&] {
        Tilemap p = tm;
        p.columns = 0;
        return p;
    }();
    const int tilesX = tileset_columns(packed, img->width);
    const int columns = tileset_columns(tm, img->width);
    std::string hint = "Tile indices count from 0, left-to-right then top-to-bottom, so valid indices are 0.." +
                       std::to_string(count - 1) + ".";
    if (tm.columns > 0 && tm.columns != tilesX && tilesX > 0)
        hint +=
            " The image has " + std::to_string(tilesX) + " tile columns but columns is " + std::to_string(tm.columns) +
            ": remove \"columns\" (it is derived from the image) or set \"columns\": " + std::to_string(tilesX) + ".";
    c.error(file, pointer + firstPointer,
            "Tile index " + std::to_string(firstValue) + " is outside the tileset '" + path + "' (" +
                std::to_string(img->width) + "x" + std::to_string(img->height) + " px, tileSize [" +
                std::to_string(int(tm.tileSize.x)) + ", " + std::to_string(int(tm.tileSize.y)) + "], columns " +
                std::to_string(columns) + " = " + std::to_string(count) + " tiles)" +
                (offenders > 1 ? "; " + std::to_string(offenders - 1) + " more tile(s) are outside too" : ""),
            hint);
}

// A texture of an atlas group (import setting `atlas`) is drawn from the packed atlas once the game is exported, which
// only 2D sprites and particles do: any other texture field (a tileset, a mesh texture) would show the whole atlas.
// The VFS root is the project (its assets.json is the one asked).
void check_atlas_use(Ctx& c, const std::string& file, const std::string& pointer, const std::string& typeName,
                     const Json& fields) {
    if (typeName != "Tilemap" && typeName != "MeshRenderer") return;  // the others draw through the atlas rectangle
    const TypeInfo* t = TypeRegistry::global().find(typeName);
    if (!t || !fields.is_object()) return;
    for (const FieldInfo& f : t->fields) {
        if (f.kind != FieldKind::Asset || f.assetType != "texture" || !fields.contains(f.name) ||
            !fields[f.name].is_string())
            continue;
        const std::string path = fields[f.name].get<std::string>();
        if (path.empty()) continue;
        const Json settings = assets::import_settings(path);
        const auto group = settings.find("atlas");
        if (group == settings.end() || !group->is_string() || group->get<std::string>().empty()) continue;
        c.warn(file, pointer + "/" + f.name,
               "Texture '" + path + "' is in atlas group \"" + group->get<std::string>() + "\" (assets.json), but " +
                   typeName + "." + f.name +
                   " cannot draw from an atlas: an exported game would show the whole atlas image here.",
               "Set the \"atlas\" import setting of '" + path + "' to \"\" in assets.json, or point " + f.name +
                   " at a copy of the image that is not in a group. Tilemap tilesets and MeshRenderer textures cannot "
                   "be packed.");
    }
}

// MeshRenderer.materialColors: each key must be a material name of the entity's glTF model, each value [r, g, b] or
// [r, g, b, a]. The VFS root is the project (the model is read through fa::fs).
void check_material_colors(Ctx& c, const std::string& file, const std::string& pointer, const Json& fields) {
    if (!fields.is_object() || !fields.contains("materialColors")) return;
    const Json& colors = fields["materialColors"];
    const std::string base = pointer + "/materialColors";
    if (!colors.is_object()) {
        c.error(file, base, "materialColors must be an object keyed by glTF material name.",
                "Write {\"Body\": [0.2, 0.8, 0.7, 1]}.");
        return;
    }
    for (auto it = colors.begin(); it != colors.end(); ++it) {
        const Json& v = it.value();
        bool ok = v.is_array() && (v.size() == 3 || v.size() == 4);
        if (ok)
            for (const Json& n : v) ok = ok && n.is_number();
        if (ok) check_color_array(c, file, base + "/" + it.key(), v);
        if (!ok)
            c.error(file, base + "/" + it.key(),
                    "The colour of material '" + it.key() + "' must be [r, g, b] or [r, g, b, a] numbers.",
                    "Example: [0.2, 0.8, 0.7, 1].");
    }
    if (colors.empty()) return;
    const std::string mesh =
        fields.contains("mesh") && fields["mesh"].is_string() ? fields["mesh"].get<std::string>() : "cube";
    if (MeshStore::is_id(mesh))
        return;  // a procedural mesh: its submesh material names are known at run time (reported as an id error)
    const std::string lower = to_lower(mesh);
    if (!lower.ends_with(".gltf") && !lower.ends_with(".glb")) {
        c.warn(file, base,
               "materialColors only applies to a glTF model, and mesh '" + mesh +
                   "' is a built-in shape: it is ignored.",
               "Use `color` to tint a built-in shape.");
        return;
    }
    if (!stdfs::exists(stdfs::path(c.dir) / mesh)) return;  // reported as a missing asset
    auto names = gltf_material_names(mesh, c.importLimits);
    if (!names.ok()) return;  // the model itself is not valid; the mesh asset check and the renderer say why
    for (auto it = colors.begin(); it != colors.end(); ++it) {
        if (std::find(names->begin(), names->end(), it.key()) != names->end()) continue;
        c.error(file, base + "/" + it.key(), "Model '" + mesh + "' has no material named '" + it.key() + "'.",
                names->empty() ? "The model's materials have no names; give them names in the modelling tool."
                               : did_you_mean(it.key(), *names));
    }
}

// MeshRenderer.materials: each key a material name of the entity's glTF model, each value a .material.json that exists.
void check_part_materials(Ctx& c, const std::string& file, const std::string& pointer, const Json& fields) {
    if (!fields.is_object() || !fields.contains("materials")) return;
    const Json& materials = fields["materials"];
    const std::string base = pointer + "/materials";
    if (!materials.is_object()) {
        c.error(file, base, "materials must be an object keyed by glTF material name.",
                "Write {\"Hair\": \"materials/hair.material.json\"}.");
        return;
    }
    for (auto it = materials.begin(); it != materials.end(); ++it) {
        const std::string path = it->is_string() ? it->get<std::string>() : std::string();
        if (!path.ends_with(".material.json"))
            c.error(file, base + "/" + it.key(),
                    "The material of '" + it.key() + "' must be the path of a .material.json file.",
                    "Example: \"materials/hair.material.json\".");
        else if (!stdfs::exists(fs::os_path(fs::path_from_utf8(c.dir) / fs::path_from_utf8(path))))
            c.error(file, base + "/" + it.key(), "Material '" + path + "' does not exist.",
                    "Create it (material.toon writes a toon one) or fix the path.");
    }
    if (materials.empty()) return;
    const std::string mesh =
        fields.contains("mesh") && fields["mesh"].is_string() ? fields["mesh"].get<std::string>() : "cube";
    if (MeshStore::is_id(mesh)) return;
    const std::string lower = to_lower(mesh);
    if (!lower.ends_with(".gltf") && !lower.ends_with(".glb")) {
        c.warn(file, base, "materials only applies to a glTF model, and mesh '" + mesh + "' is a built-in shape.",
               "Use `material` for a built-in shape.");
        return;
    }
    if (!stdfs::exists(stdfs::path(c.dir) / mesh)) return;  // reported as a missing asset
    auto names = gltf_material_names(mesh, c.importLimits);
    if (!names.ok()) return;
    for (auto it = materials.begin(); it != materials.end(); ++it) {
        if (std::find(names->begin(), names->end(), it.key()) != names->end()) continue;
        c.error(file, base + "/" + it.key(), "Model '" + mesh + "' has no material named '" + it.key() + "'.",
                names->empty() ? "The model's materials have no names; give them names in the modelling tool."
                               : did_you_mean(it.key(), *names));
    }
}

// A Panel with `fit` that is larger than the screen at the design size (text size 100 %, texts measured by the approximation
// the engine uses without a renderer): part of the menu would be off screen. The runtime logs the same at the player's text size.
void check_fit_panels(Ctx& c, const std::string& file, World& world) {
    if (!c.projectFileRead || !world.any<Panel>()) return;
    auto project = load_project(c.dir);
    const Vec2 design = project.ok() ? Vec2{float(project->width), float(project->height)} : Vec2{1280, 720};
    UiSystem ui;
    ui.layout(world, design, {});
    for (Entity e : world.entities_with(&World::type_of<Panel>())) {
        const Panel* p = world.get<Panel>(e);
        if (!p || !p->fit || !world.active_in_hierarchy(e) ||
            (p->size.x <= design.x + 0.5f && p->size.y <= design.y + 0.5f))
            continue;
        c.warn(file, "",
               "Panel '" + world.info(e).id + "' (fit) is " + std::to_string(int(std::ceil(p->size.x))) + " x " +
                   std::to_string(int(std::ceil(p->size.y))) + " px, larger than the " + std::to_string(int(design.x)) +
                   " x " + std::to_string(int(design.y)) + " px screen at the design size.",
               "Shorten its texts, lower the font sizes, or put a ScrollList with `fill` in the column so it takes the "
               "free height.");
    }
}

// A screen widget whose whole rectangle lies outside the design size: the player sees nothing of it. The usual cause is
// the two Y directions: `anchor` counts Y down from the top-left, `pivot` counts Y up (pivot [0.5, 1] is the top edge).
// Widgets inside a ScrollList are left out: scrolling brings them in. The rectangle is the one the layout gives at the
// design size, without a notch (`safeArea` insets are 0).
void check_offscreen_widgets(Ctx& c, const std::string& file, World& world) {
    if (!c.projectFileRead) return;
    bool any = false;
    for (Entity e : world.entities()) any = any || ui_box(world, e);
    if (!any) return;
    auto project = load_project(c.dir);
    const Vec2 design = project.ok() ? Vec2{float(project->width), float(project->height)} : Vec2{1280, 720};
    UiSystem ui;
    ui.layout(world, design, {});
    auto num = [](float v) { return std::to_string(int(std::lround(v))); };
    auto pair = [](Vec2 v) {
        std::ostringstream o;
        o << "[" << v.x << ", " << v.y << "]";
        return o.str();
    };
    for (Entity e : world.entities()) {
        const UiBox* b = ui_box(world, e);
        if (!b || !world.active_in_hierarchy(e) || !(b->size.x > 0.0f) || !(b->size.y > 0.0f)) continue;
        bool scrolled = false;
        for (Entity a = world.parent(e); a && !scrolled; a = world.parent(a)) scrolled = world.has<ScrollList>(a);
        if (scrolled) continue;
        const std::optional<Rect> r = ui_rect(world, e, design);
        if (!r) continue;
        if (r->x + r->w > 0.0f && r->y + r->h > 0.0f && r->x < design.x && r->y < design.y) continue;
        c.warn(file, "",
               std::string(ui_kind_name(ui_kind(world, e))) + " '" + world.info(e).id +
                   "' lies completely outside the screen: it covers x " + num(r->x) + " to " + num(r->x + r->w) +
                   ", y " + num(r->y) + " to " + num(r->y + r->h) + " (anchor " + pair(b->anchor) + ", pivot " +
                   pair(b->pivot) + ", size " + pair(b->size) + "), and the screen at the design size is " +
                   num(design.x) + " x " + num(design.y) + " px.",
               "Anchor Y counts down from the top-left (0 top, 1 bottom) but pivot Y counts up (0 is the widget's "
               "bottom edge, 1 its top "
               "edge): anchor [0.5, 1] with pivot [0.5, 0] sits on the bottom edge, with pivot [0.5, 1] it hangs below "
               "it. Fix the pivot "
               "or the position, or turn `active` off if the widget is meant to be hidden (docs/MENUS.md, \"Anchors "
               "and pivots\").");
    }
}

// A dynamic 3D body that starts inside a static collider: the first step pushes it out (or it sticks), which is never what
// the scene meant. The same check the first physics step warns about, run on the loaded scene.
void check_start_overlaps(Ctx& c, const std::string& file, World& world) {
    if (!world.any<RigidBody3D>() && !world.any<Joint3D>()) return;
    Physics physics;
    physics.init(PhysicsSettings{});
    const std::vector<StartOverlap> overlaps = physics.start_overlaps3d(world);
    for (const std::string& problem : physics.joint_problems3d())
        c.warn(file, "", problem, "Fix the Joint3D component; `factoria docs components` describes its fields.");
    for (const StartOverlap& o : overlaps) {
        c.warn(file, "", o.message,
               "Move the body or the collider apart in the scene, or make the body a trigger / the collider smaller.");
    }
}

void check_rich_text_use(Ctx& c, const std::string& file, const std::string& pointer, const std::string& typeName,
                         const Json& fields);

// An XROrigin that moves no camera, a second one, a player scaled unevenly.
void check_xr_origins(Ctx& c, const std::string& file, const World& world) {
    for (const XrOriginProblem& p : xr_origin_problems(world))
        c.warn(file, "", "Entity '" + p.entity + "': " + p.message, p.hint);
}

// The interface of a headset scene: text too small to read, targets too small to hit (fa/ui/xr_layout.h).
void check_xr_ui(Ctx& c, const std::string& file, World& world) {
    if (!world.any<XROrigin>()) return;
    Vec2 design{1280, 720};
    if (c.projectFileRead)
        if (auto project = load_project(c.dir); project.ok()) design = {float(project->width), float(project->height)};
    UiSystem ui;
    ui.layout(world, design, {});
    for (const XrUiFinding& f : xr_ui_findings(world, design))
        c.warn(file, "", "Entity '" + f.entity + "': " + f.message, f.fix + " (docs/UI_WORLD.md, \"Layout checks\").");
}

// Vehicles against the rest of the scene and the project (fa/scene/vehicle.h): wheels without a vehicle, a suspension too
// stiff for physics.fixedHz, surface names that do not exist.
void check_vehicles(Ctx& c, const std::string& file, World& world, bool prefab) {
    if (!world.any<Vehicle>() && !world.any<Wheel>() && !world.any<Propeller>() && !world.any<Sail>() &&
        !world.any<AeroSurface>() && !world.any<Rotor>() && !world.any<Aircraft>() && !world.any<Collider3D>() &&
        !world.any<Terrain3D>())
        return;
    SurfaceTable surfaces;
    float fixedHz = 60.0f;
    if (c.projectFileRead) {
        auto project = load_project(c.dir);
        if (!project.ok()) return;  // reported by check_project_file; its surfaces are unknown until then
        surfaces = surface_table(project->surfaces);
        if (project->fixedHz > 0) fixedHz = static_cast<float>(project->fixedHz);
    }
    for (const VehicleSceneProblem& p : vehicle_scene_problems(world, surfaces, 1.0f / fixedHz, prefab)) {
        const std::string message = "Entity '" + p.entity + "': " + p.message;
        if (p.error)
            c.error(file, "", message, p.hint);
        else
            c.warn(file, "", message, p.hint);
    }
}

// SpriteAnimator.clip must be a clip of the `sheet` entry of the texture of the Sprite on the same entity. An entity that
// gets its Sprite from a prefab is not checked here (the prefab file is). The VFS root is the project.
void check_animator_clip(Ctx& c, const std::string& file, const std::string& pointer, const Json& components) {
    const auto anim = components.find("SpriteAnimator");
    const auto sprite = components.find("Sprite");
    if (anim == components.end() || sprite == components.end() || !anim->is_object() || !sprite->is_object()) return;
    if (!anim->contains("clip") || !(*anim)["clip"].is_string() || (*anim)["clip"].get<std::string>().empty()) return;
    if (!sprite->contains("texture") || !(*sprite)["texture"].is_string() ||
        (*sprite)["texture"].get<std::string>().empty())
        return;
    const std::string texture = (*sprite)["texture"].get<std::string>(), clip = (*anim)["clip"].get<std::string>();
    const auto sheet = assets::sheet(texture);
    if (sheet && sheet->find(clip)) return;
    if (!stdfs::exists(stdfs::path(c.dir) / texture)) return;  // reported as a missing asset
    c.error(file, pointer + "/components/SpriteAnimator/clip", sprite_clip_error(texture, clip, sheet),
            sheet ? "Use one of the clips of the sheet, or empty the field to play the numeric firstFrame/lastFrame."
                  : "Record the sheet with assets.slice_sheet, assets.animate_svg or assets.bake_sheet, or drop `clip` "
                    "and set columns, rows, firstFrame, lastFrame and fps.");
}

// A Camera's showTags / hideTags as written: a malformed list and a tag in both lists are errors here; whether the tags exist
// is checked once every scene and prefab has been read (check_camera_tags).
void collect_camera_tags(Ctx& c, const std::string& file, const std::string& base, const Json& fields) {
    if (!fields.is_object()) return;
    Ctx::CameraTags ref{file, base, {}, {}};
    for (const char* field : {"showTags", "hideTags"}) {
        if (!fields.contains(field)) continue;
        const std::string problem = camera_tags_problem(fields[field], field);
        if (!problem.empty()) {
            c.error(file, base + "/" + field, problem,
                    std::string("Write an array of tag names, e.g. \"") + field +
                        "\": [\"page\"]; tags are the \"tags\" of entities.");
            continue;
        }
        (std::string(field) == "showTags" ? ref.show : ref.hide) = camera_tag_list(fields[field]);
    }
    for (const std::string& t : ref.show)
        if (std::find(ref.hide.begin(), ref.hide.end(), t) != ref.hide.end())
            c.error(file, base,
                    "The Camera lists the tag '" + t +
                        "' in both showTags and hideTags, so it would draw nothing with that tag.",
                    "Keep '" + t +
                        "' in one list: showTags to draw only entities with it, hideTags to leave them out.");
    if (!ref.show.empty() || !ref.hide.empty()) c.cameraTags.push_back(std::move(ref));
}

// A tag of showTags / hideTags that no entity of any scene or prefab carries: a typo (the camera would draw nothing, or hide
// nothing), or a tag a script adds with entity.addTag, which is why it is a warning.
void check_camera_tags(Ctx& c) {
    const std::vector<std::string> known(c.entityTags.begin(), c.entityTags.end());
    for (const Ctx::CameraTags& ref : c.cameraTags) {
        for (const char* field : {"showTags", "hideTags"}) {
            const bool show = std::string(field) == "showTags";
            for (const std::string& t : show ? ref.show : ref.hide) {
                if (c.entityTags.count(t)) continue;
                const std::string effect =
                    show ? "this camera draws nothing in world space" : "hiding it changes nothing";
                c.warn(ref.file, ref.pointer + "/" + field,
                       "No entity in any scene or prefab has the tag '" + t + "', so " + effect +
                           " (unless a script adds it with entity.addTag).",
                       known.empty() ? "Add \"tags\": [\"" + t + "\"] to the entities this camera is about."
                                     : did_you_mean(t, known));
            }
        }
    }
}

void check_entity_assets(Ctx& c, const std::string& file, const std::string& pointer, const Json& entity,
                         std::set<std::string>& scripts) {
    if (!entity.is_object()) return;
    if (entity.contains("tags") && entity["tags"].is_array())
        for (const Json& t : entity["tags"])
            if (t.is_string()) c.entityTags.insert(t.get<std::string>());
    if (entity.contains("prefab") && entity["prefab"].is_string()) {
        const std::string pf = tooling_detail::entity_prefab_path(entity);
        if (!stdfs::exists(stdfs::path(c.dir) / pf))
            c.error(file, pointer + "/prefab", "Prefab '" + pf + "' does not exist.",
                    "Create it under prefabs/ or fix the path.");
    }
    if (entity.contains("components") && entity["components"].is_object()) {
        check_animator_clip(c, file, pointer, entity["components"]);
        for (auto it = entity["components"].begin(); it != entity["components"].end(); ++it) {
            check_component_assets(c, file, pointer + "/components/" + it.key(), it.key(), it.value());
            check_atlas_use(c, file, pointer + "/components/" + it.key(), it.key(), it.value());
            check_rich_text_use(c, file, pointer + "/components/" + it.key(), it.key(), it.value());
            if (it.key() == "Sprite" && it.value().is_object() && it.value().contains("texture") &&
                it.value()["texture"].is_string() && !it.value()["texture"].get<std::string>().empty())
                c.spriteTextures.insert(it.value()["texture"].get<std::string>());
            if (it.key() == "Camera") collect_camera_tags(c, file, pointer + "/components/Camera", it.value());
            if (it.key() == "MeshRenderer") {
                check_material_colors(c, file, pointer + "/components/MeshRenderer", it.value());
                check_part_materials(c, file, pointer + "/components/MeshRenderer", it.value());
            }
            if (it.key() == "Tilemap") {
                check_tilemap_tileset(c, file, pointer + "/components/Tilemap", it.value());
                collect_tilemap_values(c, it.value());
            }
            if (it.key() == "Script" && it.value().is_object() && it.value().contains("path") &&
                it.value()["path"].is_string()) {
                scripts.insert(it.value()["path"].get<std::string>());
                if (it.value().contains("props") && it.value()["props"].is_object() && !it.value()["props"].empty())
                    c.propChecks.push_back({file, pointer + "/components/Script/props",
                                            it.value()["path"].get<std::string>(), it.value()["props"]});
            }
        }
    }
    localization_detail::collect_scene_texts(file, pointer, entity, c.sceneTexts);
    if (entity.contains("children") && entity["children"].is_array()) {
        int i = 0;
        for (const auto& ch : entity["children"])
            check_entity_assets(c, file, pointer + "/children/" + std::to_string(i++), ch, scripts);
    }
}

// A scene entity that carries a copy of a prefab's components instead of being an instance of it: the copy does not follow
// later changes of the prefab (SH/FB-0024). Prefabs whose root has a component besides Transform are indexed once; a scene
// entity is only compared (diff_entity_with_prefab, the comparison scene.save uses) with the few prefabs whose component
// keys it holds and that share its name or its exact component set.
struct PrefabShape {
    std::string path, name;
    std::set<std::string> components;
};

std::vector<PrefabShape> index_prefab_shapes(const Ctx& c, const std::vector<std::string>& prefabFiles) {
    std::vector<PrefabShape> out;
    for (const std::string& rel : prefabFiles) {
        auto text = tooling_detail::read_file(stdfs::path(c.dir) / rel);
        if (!text) continue;
        auto parsed = parse_json(*text, rel);
        if (!parsed.ok() || !parsed.value().is_object() || !parsed.value().contains("entity")) continue;
        const Json& root = parsed.value()["entity"];
        if (!root.is_object() || !root.contains("components") || !root["components"].is_object()) continue;
        PrefabShape s;
        s.path = rel;
        if (root.contains("name") && root["name"].is_string()) s.name = root["name"].get<std::string>();
        bool hasMore = false;
        for (auto it = root["components"].begin(); it != root["components"].end(); ++it) {
            s.components.insert(it.key());
            if (it.key() != "Transform") hasMore = true;
        }
        if (hasMore) out.push_back(std::move(s));
    }
    return out;
}

// Past this many copies in one file the warnings are not listed one by one: one more says how many were left out.
constexpr int kInlineCopyListed = 5;
struct InlineCopyCount {
    int warned = 0, unlisted = 0;
};

// The world entity that stands for `entry`, the JSON entry at position `index` of `siblings` (the world's roots or the
// children of its parent): entries and entities are in the same order, so no id is needed (an entry without one, or a
// duplicate id the world suffixed, still maps). A mismatch of ids means a skipped entry: null, nothing is compared.
Entity world_entity_of(const World& world, const Json& entry, const std::vector<Entity>& siblings, std::size_t index) {
    if (index >= siblings.size() || !entry.is_object()) return kNullEntity;
    const Entity e = siblings[index];
    if (entry.contains("id") && entry["id"].is_string()) {
        const std::string want = entry["id"].get<std::string>(), got = world.info(e).id;
        if (got != want &&
            !(got.size() > want.size() && got.compare(0, want.size(), want) == 0 && got[want.size()] == '_'))
            return kNullEntity;
    }
    return e;
}

void check_inline_prefab_copy(Ctx& c, const std::string& file, const std::string& pointer, const Json& entity, Entity e,
                              World& world, const std::vector<PrefabShape>& shapes, PrefabBaseCache& cache,
                              InlineCopyCount& count) {
    if (!entity.is_object()) return;
    const bool hasComps =
        entity.contains("components") && entity["components"].is_object() && !entity["components"].empty();
    PrefabDiffOptions opts;
    opts.cache = &cache;
    if (e != kNullEntity && hasComps) {
        if (entity.contains("prefab") && entity["prefab"].is_string()) {
            // An instance that also saves two or more components whose fields all equal the prefab's.
            opts.useMarks = true;
            PrefabDiff d = diff_entity_with_prefab(world, e, entity["prefab"].get<std::string>(), opts);
            if (d.expressible) {
                const Json* differing = d.entry.contains("components") ? &d.entry["components"] : nullptr;
                std::string list;
                int repeated = 0;
                for (auto it = entity["components"].begin(); it != entity["components"].end(); ++it)
                    if (!differing || !differing->contains(it.key())) {
                        list += (repeated++ ? ", " : "") + it.key();
                    }
                // One component repeated is usually a single override that happens to equal the prefab (scene.import_ascii
                // legends do that); two or more are the prefab's content written out again.
                if (repeated >= 2)
                    c.warn(file, pointer + "/components",
                           "This instance of '" + entity["prefab"].get<std::string>() + "' also saves " + list +
                               " with the prefab's own values, so a later change of the prefab does not reach it.",
                           "Delete the repeated component(s): an instance stores only what differs (scene.save writes "
                           "it that way).");
            }
        } else {
            const PrefabShape* best = nullptr;
            PrefabDiff bestDiff;
            const std::string name =
                entity.contains("name") && entity["name"].is_string() ? entity["name"].get<std::string>() : "";
            std::set<std::string> keys;
            for (auto it = entity["components"].begin(); it != entity["components"].end(); ++it) keys.insert(it.key());
            // At most three candidates are compared: the prefabs that share the entity's name first, then the ones with
            // exactly its component set.
            std::vector<const PrefabShape*> candidates;
            for (int pass = 0; pass < 2 && candidates.size() < 3; ++pass)
                for (const PrefabShape& s : shapes) {
                    if (candidates.size() >= 3) break;
                    if (!std::includes(keys.begin(), keys.end(), s.components.begin(), s.components.end())) continue;
                    const bool byName = !name.empty() && name == s.name;
                    if (pass == 0 ? !byName : (byName || s.components != keys)) continue;
                    candidates.push_back(&s);
                }
            for (const PrefabShape* sp : candidates) {
                PrefabDiff d = diff_entity_with_prefab(world, e, sp->path, opts);
                if (!d.expressible || d.changes > 2) continue;
                if (!best || d.changes < bestDiff.changes) {
                    best = sp;
                    bestDiff = std::move(d);
                }
            }
            if (best) {
                if (count.warned >= kInlineCopyListed) {
                    ++count.unlisted;
                    return;
                }
                ++count.warned;
                const std::string id = world.info(e).id;
                c.warn(file, pointer,
                       "Entity '" + id + "' repeats the components of '" + best->path + "' inline (" +
                           std::to_string(bestDiff.changes) +
                           " difference(s)), so it will not follow later changes of the prefab.",
                       "Make it an instance: replace the entry with " + bestDiff.entry.dump() +
                           " (scene.save keeps prefab instances in that form), or create it with scene.spawn "
                           "{\"prefab\": \"" +
                           best->path + "\"} and delete this one.");
                return;  // its children are the copy's parts
            }
        }
    }
    if (e != kNullEntity && entity.contains("children") && entity["children"].is_array()) {
        const std::vector<Entity>& kids = world.children(e);
        // An instance's own children come first and the entry's children are added after them.
        const std::size_t n = entity["children"].size();
        const bool instance = entity.contains("prefab");
        if (instance ? kids.size() < n : kids.size() != n) return;
        const std::size_t skip = instance ? kids.size() - n : 0;
        std::size_t i = 0;
        for (const auto& ch : entity["children"]) {
            check_inline_prefab_copy(c, file, pointer + "/children/" + std::to_string(i), ch,
                                     world_entity_of(world, ch, kids, skip + i), world, shapes, cache, count);
            ++i;
        }
    }
}

void note_unlisted_inline_copies(Ctx& c, const std::string& file, const std::string& pointer,
                                 const InlineCopyCount& count) {
    if (count.unlisted == 0) return;
    c.warn(file, pointer,
           std::to_string(count.unlisted) +
               " more entities of this file repeat the components of a prefab inline (the first " +
               std::to_string(kInlineCopyListed) + " are listed above).",
           "Replace the copies with prefab instances, or create them with scene.spawn {\"prefab\": ...}.");
}

// A scene or prefab file whose text differs from the layout the engine writes (scene.format's, shared through
// canonical_scene_layout). A file that cannot be read or parsed is reported elsewhere. The VFS root is the project.
void collect_if_not_canonical(std::vector<std::string>& handFormatted, const std::string& rel) {
    auto layout = canonical_scene_layout(rel);
    if (layout.ok() && !layout->same) handFormatted.push_back(rel);
}

// ONE note for all of them: they are valid, only the whitespace differs.
void note_hand_formatted(ValidationReport& report, const std::vector<std::string>& files) {
    if (files.empty()) return;
    constexpr std::size_t kListed = 10;
    std::string list;
    for (std::size_t i = 0; i < files.size() && i < kListed; ++i) list += (i ? ", " : "") + files[i];
    if (files.size() > kListed) list += ", and " + std::to_string(files.size() - kListed) + " more";
    ValidationIssue n;  // no `file`: the message lists them
    n.message = std::to_string(files.size()) + " scene/prefab file" + (files.size() == 1 ? " is" : "s are") +
                " formatted by hand: " + list + " (" + (files.size() == 1 ? "it is" : "they are") +
                " valid; only whitespace differs from what scene.save writes).";
    // A command the user can paste: the files themselves when there are a few, otherwise the whole project (which only
    // rewrites the files that are not canonical).
    std::string args = "{\"all\":true}";
    if (files.size() <= 3) {
        args = "{\"paths\":[";
        for (std::size_t i = 0; i < files.size(); ++i) args += (i ? "," : "") + std::string("\"") + files[i] + "\"";
        args += "]}";
    }
    n.hint = "Optional: `factoria call scene.format '" + args + "'` rewrites " +
             std::string(files.size() == 1 ? "it" : "them") + " so later diffs stay small.";
    report.notes.push_back(std::move(n));
}

// A prefab file loaded on its own into a scratch world, so that what the scene loader rejects (an unknown component or
// field, a value outside a field's range...) is reported even when no scene places the prefab. A scene that does place
// it reports the same problem at its own entity; this report names the prefab file, where it is fixed. An Entity field
// pointing at an id outside the prefab is not a problem here: the scene that places the prefab supplies the target.
void check_prefab_loads(Ctx& c, const std::string& rel) {
    World world;
    LoadReport lr;
    instantiate_prefab(world, rel, kNullEntity, lr);
    const std::string note =
        " (entity expanded from prefab '" + rel + "')";  // the loader adds it to hints; here it is the file itself
    for (const auto& m : lr.messages) {
        if (starts_with(m.message, "No entity with id")) continue;
        ValidationIssue issue{rel, m.pointer == "/prefab" ? std::string() : "/entity" + m.pointer, m.message, m.hint};
        if (ends_with(issue.hint, note)) issue.hint.resize(issue.hint.size() - note.size());
        (m.severity == LoadMessage::Severity::Error ? c.report.errors : c.report.warnings).push_back(std::move(issue));
    }
}

void check_binding(Ctx& c, const std::string& pointer, const std::string& binding) {
    if (Input::is_binding_name(binding)) return;
    c.error(kProjectFileName, pointer, "Unknown input binding '" + binding + "'.", Input::binding_problem(binding));
}

// An icon file named by factoria.json (`pointer` says which setting): it must exist and decode; a size or shape that
// will look bad is a warning. `path` is "" when the setting is absent (or was rejected by parse_export_settings).
void check_icon_file(Ctx& c, const std::string& pointer, const std::string& path,
                     int recommendedSize = kRecommendedIconSize) {
    if (path.empty()) return;
    std::vector<ExportSettingsIssue> warnings;
    auto img = load_icon_image(c.dir, path, pointer, &warnings, recommendedSize);
    if (!img.ok()) {
        std::string message = img.error().message;
        const std::string prefix =
            std::string(kProjectFileName) + "#" + pointer + ": ";  // the report prints the location itself
        if (starts_with(message, prefix)) message = message.substr(prefix.size());
        c.error(kProjectFileName, pointer, message, img.error().hint);
        return;
    }
    for (const auto& w : warnings) c.warn(kProjectFileName, w.pointer, w.message, w.hint);
}

// `icon` and `export` of factoria.json: wrong types and values (errors), unknown keys (warnings), icon files that are
// missing or unreadable. The schema reports the same wrong types, so schema errors at these pointers are dropped in
// favour of the settings' own messages (see check_project_file).
void check_export_settings(Ctx& c, const ExportSettingsParse& parsed) {
    for (const auto& e : parsed.errors) c.error(kProjectFileName, e.pointer, e.message, e.hint);
    for (const auto& w : parsed.warnings) c.warn(kProjectFileName, w.pointer, w.message, w.hint);
    const ProjectExportSettings& s = parsed.settings;
    check_icon_file(c, "/icon", s.icon);
    check_icon_file(c, "/export/windows/icon", s.windows.icon);
    if (s.windows.format ==
        "msix") {  // the Store gives the identity; without it the package only installs on your own PC
        const WindowsMsixSettings& m = s.windows.msix;
        std::vector<std::string> missing;
        if (m.identityName.empty()) missing.push_back("identityName");
        if (m.publisher.empty()) missing.push_back("publisher");
        if (m.publisherDisplayName.empty()) missing.push_back("publisherDisplayName");
        if (!missing.empty())
            c.warn(kProjectFileName, "/export/windows/msix",
                   "export.windows.format is \"msix\" but export.windows.msix has no " + join(missing, ", ") +
                       ": the package gets a placeholder identity, which installs on your own PC but is rejected by "
                       "the Microsoft Store.",
                   "Copy identityName, publisher and publisherDisplayName from Partner Center > your app > Product "
                   "management > Product identity "
                   "(the Package/Identity/Name, Package/Identity/Publisher and Package/Properties/PublisherDisplayName "
                   "values).");
    }
    check_icon_file(c, "/export/macos/icon", s.macos.icon);
    check_icon_file(c, "/export/linux/icon", s.linux.icon);
    check_icon_file(c, "/export/android/icon", s.android.icon);
    check_icon_file(c, "/export/ios/icon", s.ios.icon);
    constexpr int kLayerSize = 432;  // the xxxhdpi size of an adaptive icon layer
    check_icon_file(c, "/export/android/adaptiveIcon/foreground", s.android.adaptiveIcon.foreground, kLayerSize);
    const std::string& background = s.android.adaptiveIcon.background;
    if (!background.empty() && background[0] != '#')
        check_icon_file(c, "/export/android/adaptiveIcon/background", background, kLayerSize);
    check_icon_file(c, "/export/android/adaptiveIcon/monochrome", s.android.adaptiveIcon.monochrome, kLayerSize);
}

// `export.exclude`: a glob that matches no file is probably a typo (warning); one that matches the main scene would ship a
// game that cannot start (error).
void check_export_exclude(Ctx& c, const std::vector<std::string>& globs, const std::string& mainScene) {
    if (globs.empty()) return;
    std::vector<std::string> files;
    std::error_code ec;
    for (stdfs::recursive_directory_iterator it(c.dir, ec), end; !ec && it != end; it.increment(ec)) {
        const std::string name = it->path().filename().string();
        if (it->is_directory(ec) && (name == "build" || name == "node_modules" || (!name.empty() && name[0] == '.'))) {
            it.disable_recursion_pending();
            continue;
        }
        if (it->is_regular_file(ec)) files.push_back(stdfs::relative(it->path(), c.dir, ec).generic_string());
    }
    for (std::size_t i = 0; i < globs.size(); ++i) {
        const std::string ptr = "/export/exclude/" + std::to_string(i);
        const std::vector<std::string> one{globs[i]};
        if (tooling_detail::export_excluded(one, mainScene))
            c.error(kProjectFileName, ptr,
                    "'" + globs[i] + "' excludes the main scene '" + mainScene +
                        "', so the exported game cannot start.",
                    "Narrow the glob, or change mainScene.");
        else if (std::none_of(files.begin(), files.end(),
                              [&](const std::string& f) { return tooling_detail::export_excluded(one, f); }))
            c.warn(kProjectFileName, ptr, "'" + globs[i] + "' matches no file of the project, so it excludes nothing.",
                   "Globs are project-relative with forward slashes: '*' stays in one folder, '**' crosses folders "
                   "(\"store/**\").");
    }
}

// What an export would ship that should stay private (fa/tooling/secret_scan.h): the same scan `project.export` runs. A
// secret is an ERROR of a --release export, but validate does not know the kind of export that follows, so both kinds of
// finding are warnings here, each with the exact fix.
void check_secret_scan(Ctx& c) {
    auto found = scan_project_for_secrets(c.dir);
    if (!found.ok()) return;  // an unreadable project has its own errors
    for (const SecretFinding& f : found->findings) {
        const std::string exclude = "add " + dump_json(Json(f.exclude)) + " to export.exclude in factoria.json";
        const std::string hint =
            f.is_secret()
                ? "A --release export stops on it. Fix: " + exclude + ", or, if it is not a secret, add " + f.allow +
                      " to export.secretScan.allow."
                : "Fix: " + exclude + ", or to ship it anyway add " + f.allow + " to export.secretScan.allow.";
        c.warn(f.file, "",
               (f.is_secret() ? "Secret in what the export ships: " : "Source file in what the export ships: ") +
                   (f.line > 0 ? "line " + std::to_string(f.line) + ", " : std::string()) + f.rule + " (" + f.excerpt +
                   "): " + f.why + ".",
               hint);
    }
    for (const std::string& dir : found->earlierExports)
        c.warn(dir, "",
               "This folder holds an earlier export (it has a .factoria-export file), so an export does not pack it.",
               "Delete it, or move it out of the project.");
    if (!found->unreadable.empty()) {
        std::string files;
        for (std::size_t i = 0; i < found->unreadable.size() && i < 5; ++i) files += " " + found->unreadable[i];
        c.warn(kProjectFileName, "/export", "These files could not be opened: not scanned for secrets:" + files + ".",
               "Check that they are readable, or leave them out with export.exclude.");
    }
    if (found->truncated) {
        std::string files;
        for (std::size_t i = 0; i < found->notFullyScanned.size() && i < 5; ++i)
            files += " " + found->notFullyScanned[i];
        c.warn(kProjectFileName, "/export",
               "The scan for secrets stopped at a cap (32 MiB of text in all, 200 findings of a kind)" +
                   (files.empty() ? std::string() : "; not read to the end:" + files) + ".",
               "A secret in what was not read would not be found. Leave large text files out with export.exclude.");
    }
}

// The "platform" catalog: every problem with how to fix it (the messages of fa_services), and a "backend" that names a
// plugin the game does not declare. The schema checks the shape too; where the catalog has errors its messages replace the
// schema's, which cannot suggest anything.
void check_platform(Ctx& c, const Json& pj, const PlatformCatalogParse& parsed) {
    for (const PlatformIssue& i : parsed.issues) {
        if (i.warning)
            c.warn(kProjectFileName, i.pointer, i.message, i.hint);
        else
            c.error(kProjectFileName, i.pointer, i.message, i.hint);
    }
    std::vector<std::string> declared;
    if (auto it = pj.find("plugins"); it != pj.end() && it->is_object())
        for (auto p = it->begin(); p != it->end(); ++p) declared.push_back(p.key());
    for (const PlatformCatalog::BackendRef& ref : parsed.catalog.backendRefs) {
        if (std::find(declared.begin(), declared.end(), ref.name) != declared.end()) continue;
        c.error(kProjectFileName, ref.pointer,
                "\"" + ref.name + "\" is not a plugin of this game: factoria.json declares " +
                    (declared.empty() ? std::string("no plugins") : "the plugins " + join(declared, ", ")),
                declared.empty()
                    ? "Declare the store plugin under \"plugins\" (`factoria call project.new_plugin`, "
                      "docs/PLATFORM.md), or "
                      "remove \"backend\" to use \"auto\"."
                    : did_you_mean(ref.name, declared) + " Or use \"auto\" when only one plugin offers a backend.");
    }
}

// The "network" section (the hosts http.fetch may call): every problem of parse_network with its pointer and fix. The schema
// checks the shape too; where the section has errors its messages replace the schema's.
void check_network(Ctx& c, const NetworkParse& parsed) {
    for (const NetworkIssue& i : parsed.issues) {
        if (i.warning)
            c.warn(kProjectFileName, i.pointer, i.message, i.hint);
        else
            c.error(kProjectFileName, i.pointer, i.message, i.hint);
    }
    c.networkDeclared = parsed.ok() && !parsed.policy.hosts.empty();
}

// The "analytics" and "remoteConfig" sections (docs/ANALYTICS.md): their URLs must be https and their hosts declared in "network".
void check_services(Ctx& c, const AnalyticsParse& analytics, const RemoteConfigParse& remote) {
    for (const NetworkIssue& i : analytics.issues) {
        if (i.warning)
            c.warn(kProjectFileName, i.pointer, i.message, i.hint);
        else
            c.error(kProjectFileName, i.pointer, i.message, i.hint);
    }
    for (const NetworkIssue& i : remote.issues) {
        if (i.warning)
            c.warn(kProjectFileName, i.pointer, i.message, i.hint);
        else
            c.error(kProjectFileName, i.pointer, i.message, i.hint);
    }
    c.analyticsDeclared = analytics.settings.configured;
}

// The "localization" section (languages, default language, fonts): every problem of parse_localization with its pointer and fix.
// What the string tables (locales/<language>.json) and the texts of scenes hold is checked once the scenes are read
// (check_localization_content, validate_localization.cpp).
void check_localization(Ctx& c, const LocalizationParse& parsed) {
    for (const LocalizationIssue& i : parsed.issues) c.error(kProjectFileName, i.pointer, i.message, i.hint);
    for (const LocalizationIssue& w : parsed.warnings) c.warn(kProjectFileName, w.pointer, w.message, w.hint);
    c.localization = parsed;
}

// The "audio" section (the snapshot catalog): every problem of parse_audio_settings with its pointer and fix.
void check_audio(Ctx& c, const AudioSettingsParse& parsed) {
    for (const AudioIssue& i : parsed.issues) c.error(kProjectFileName, i.pointer, i.message, i.hint);
    for (const AudioIssue& w : parsed.warnings) c.warn(kProjectFileName, w.pointer, w.message, w.hint);
}

// The "text" section (rich text colours, icons and bold faces): its mistakes, and the files it names.
void check_text_settings(Ctx& c, const TextSettingsParse& parsed) {
    for (const TextSettingsIssue& i : parsed.issues) c.error(kProjectFileName, i.pointer, i.message, i.hint);
    for (const TextSettingsIssue& w : parsed.warnings) c.warn(kProjectFileName, w.pointer, w.message, w.hint);
    if (!parsed.ok()) return;
    for (const auto& [name, icon] : parsed.style.icons)
        if (!stdfs::exists(stdfs::path(c.dir) / icon.texture))
            c.error(kProjectFileName, "/text/icons/" + name + "/texture",
                    "The texture '" + icon.texture + "' of icon '" + name + "' does not exist.",
                    "Fix the path or add the image to the project: [icon:" + name + "] draws nothing without it.");
    for (const auto& [font, bold] : parsed.style.boldFonts)
        if (bold.rfind("builtin:", 0) != 0 && !stdfs::exists(stdfs::path(c.dir) / bold))
            c.error(kProjectFileName, "/text/fonts/" + font + "/bold", "The bold font '" + bold + "' does not exist.",
                    "Fix the path or add the .ttf to the project; until then [b] and Text.bold emulate bold from the "
                    "regular face.");
    for (const auto& [font, italic] : parsed.style.italicFonts)
        if (italic.rfind("builtin:", 0) != 0 && !stdfs::exists(stdfs::path(c.dir) / italic))
            c.error(kProjectFileName, "/text/fonts/" + font + "/italic",
                    "The italic font '" + italic + "' does not exist.",
                    "Fix the path or add the .ttf to the project; until then [i] text stays upright.");
}

// A Text, Button, Toggle, Slider or TouchButton that asks for markup or bold: the markup of its text must be clean, and a font
// without a bold face in "text.fonts" is emboldened by the engine (it works, it looks worse than a drawn bold face).
void check_rich_text_use(Ctx& c, const std::string& file, const std::string& pointer, const std::string& typeName,
                         const Json& fields) {
    static const std::map<std::string, std::string> textField = {
        {"Text", "text"}, {"Button", "text"}, {"Toggle", "label"}, {"Slider", "label"}, {"TouchButton", "text"}};
    const auto field = textField.find(typeName);
    if (field == textField.end() || !fields.is_object()) return;
    const bool markup = fields.value("markup", false), bold = fields.value("bold", false);
    if (!markup && !bold) return;
    if (markup)
        if (const auto t = fields.find(field->second); t != fields.end() && t->is_string())
            for (const std::string& problem : markup_problems(t->get<std::string>(), &c.richStyle))
                c.warn(file, pointer + "/" + field->second, "markup: " + problem,
                       "Write [[ for a literal '['. Tags: [b]..[/b], [i]..[/i], [c:name]..[/c], [icon:name] and the "
                       "character effects [wave], [shake], [pulse], [rainbow], [fade] (docs/TEXT.md, \"Character "
                       "effects\"); colours and icons are declared in factoria.json \"text\".");
    std::string font =
        fields.contains("font") && fields["font"].is_string() ? fields["font"].get<std::string>() : std::string();
    if (font == "builtin") font.clear();
    if (c.richStyle.boldFonts.count(font) || c.boldSuggested.count(font)) return;
    if (const BuiltinFont* family = font.rfind("builtin:", 0) == 0 ? find_builtin_font(font) : nullptr;
        family && family->hasBold)
        return;  // its own bold face
    c.boldSuggested.insert(font);
    const std::string shown = font.empty() ? "the built-in font" : "font '" + font + "'";
    c.warn(file, pointer + (markup ? "/markup" : "/bold"),
           std::string(markup ? "markup" : "bold") + " is used with " + shown +
               ", which has no bold face in factoria.json \"text.fonts\": [b] and Text.bold "
               "emulate it by thickening the regular glyphs.",
           "Add a bold file for it: \"text\": {\"fonts\": {\"" + font +
               "\": {\"bold\": \"assets/fonts/<Name>-Bold.ttf\"}}}.");
}

void check_project_file(Ctx& c, std::string& mainScene, std::string& feedbackFile) {
    auto text = tooling_detail::read_file(stdfs::path(c.dir) / kProjectFileName);
    if (!text) {
        c.error(kProjectFileName, "", "factoria.json not found in " + c.dir + ".",
                "Run from the project folder, or create a project with `factoria new <dir>`.");
        return;
    }
    auto parsed = parse_json(*text, kProjectFileName);
    if (!parsed.ok()) {
        c.error(kProjectFileName, "", parsed.error().message,
                parsed.error().hint.empty() ? "Fix the JSON syntax." : parsed.error().hint);
        return;
    }
    const Json& pj = parsed.value();
    const ExportSettingsParse exportSettings = parse_export_settings(pj);
    c.exportExclude = exportSettings.settings.exclude;
    const PublishSettingsParse publish = parse_publish_settings(pj);
    const PlatformCatalogParse platform =
        parse_platform_catalog(pj.is_object() && pj.contains(kPlatformKey) ? pj[kPlatformKey] : Json());
    const NetworkParse network = parse_network(pj.is_object() && pj.contains(kNetworkKey) ? pj[kNetworkKey] : Json());
    const AnalyticsParse analytics =
        parse_analytics(pj.is_object() && pj.contains(kAnalyticsKey) ? pj[kAnalyticsKey] : Json(), network.policy);
    const RemoteConfigParse remoteConfig = parse_remote_config(
        pj.is_object() && pj.contains(kRemoteConfigKey) ? pj[kRemoteConfigKey] : Json(), network.policy);
    const LocalizationParse localization =
        parse_localization(pj.is_object() && pj.contains("localization") ? pj["localization"] : Json());
    const AudioSettingsParse audio =
        parse_audio_settings(pj.is_object() && pj.contains("audio") ? pj["audio"] : Json());
    const TextSettingsParse textSettings =
        parse_text_settings(pj.is_object() && pj.contains("text") ? pj["text"] : Json());
    if (textSettings.ok()) c.richStyle = textSettings.style;
    Json schema = tooling_detail::load_schema("schemas/project.schema.json");
    if (!schema.is_null())
        for (const auto& e : validate_json(schema, pj)) {
            if (!platform.ok() && (e.pointer == "/platform" || e.pointer.rfind("/platform/", 0) == 0))
                continue;  // check_platform says it better
            if (!network.ok() && (e.pointer == "/network" || e.pointer.rfind("/network/", 0) == 0))
                continue;  // check_network says it better
            if (!analytics.ok() && (e.pointer == "/analytics" || e.pointer.rfind("/analytics/", 0) == 0))
                continue;  // check_services says it better
            if (!remoteConfig.ok() && (e.pointer == "/remoteConfig" || e.pointer.rfind("/remoteConfig/", 0) == 0))
                continue;
            if (!localization.ok() && (e.pointer == "/localization" || e.pointer.rfind("/localization/", 0) == 0))
                continue;  // check_localization too
            if (!audio.ok() && (e.pointer == "/audio" || e.pointer.rfind("/audio/", 0) == 0))
                continue;  // check_audio too
            if (!textSettings.ok() && (e.pointer == "/text" || e.pointer.rfind("/text/", 0) == 0))
                continue;  // check_text_settings too
            // `icon` / `export` problems are reported once, by check_export_settings, with a fix that names the setting.
            const auto sameSpot = [&](const ExportSettingsIssue& i) { return i.pointer == e.pointer; };
            const bool reportedBySettings =
                std::any_of(exportSettings.errors.begin(), exportSettings.errors.end(), sameSpot) ||
                std::any_of(publish.errors.begin(), publish.errors.end(), sameSpot);
            if (!reportedBySettings) c.error(kProjectFileName, e.pointer, e.message, e.hint);
        }
    if (!pj.is_object()) return;
    check_export_settings(c, exportSettings);
    for (const auto& e : publish.errors)
        c.error(kProjectFileName, e.pointer, e.message, e.hint);  // `publish`: the ids of the game in the stores
    for (const auto& w : publish.warnings) c.warn(kProjectFileName, w.pointer, w.message, w.hint);
    check_platform(c, pj, platform);
    if (platform.ok())
        for (const AdsIssue& i : check_ads(c.dir)) c.warn(kProjectFileName, i.pointer, i.message, i.hint);
    c.catalogKeys = platform.catalog.textKeyRefs;
    check_network(c, network);
    // The validator is a host the game calls: it must be declared like the hosts of http.fetch.
    if (platform.ok() && network.ok() && !platform.catalog.validatorUrl.empty()) {
        const Result<HttpUrl> reachable = check_http_url(platform.catalog.validatorUrl, network.policy);
        if (!reachable.ok())
            c.error(kProjectFileName, "/platform/validator/url", reachable.error().message,
                    reachable.error().hint.empty() ? "Add the validator's host to \"network\".\"hosts\"."
                                                   : reachable.error().hint);
    }
    check_services(c, analytics, remoteConfig);
    check_localization(c, localization);
    check_audio(c, audio);
    check_text_settings(c, textSettings);
    c.projectFileRead = true;
    mainScene = pj.value("mainScene", std::string("scenes/main.scene.json"));
    feedbackFile = pj.value("feedbackFile", std::string(kFeedbackFileName));
    if (!stdfs::exists(stdfs::path(c.dir) / mainScene))
        c.error(kProjectFileName, "/mainScene", "Main scene '" + mainScene + "' does not exist.",
                "Create it or point mainScene at an existing scene (see scenes/).");
    check_export_exclude(c, exportSettings.settings.exclude, mainScene);
    check_secret_scan(c);
    if (pj.contains("input") && pj["input"].is_object() && pj["input"].contains("actions") &&
        pj["input"]["actions"].is_object()) {
        for (auto it = pj["input"]["actions"].begin(); it != pj["input"]["actions"].end(); ++it) {
            if (!it.value().is_array()) continue;
            int i = 0;
            for (const auto& b : it.value()) {
                if (b.is_string())
                    check_binding(c, "/input/actions/" + it.key() + "/" + std::to_string(i), b.get<std::string>());
                ++i;
            }
            if (it.value().empty())
                c.warn(kProjectFileName, "/input/actions/" + it.key(), "Action '" + it.key() + "' has no bindings.",
                       "Add at least one key, e.g. [\"Space\"].");
        }
    }
}

// Native plugins: each one built for every platform it applies to. A missing build for this machine's platform is an
// error (scripts that use the plugin fail) unless the plugin is "optional" (then a warning: the game runs without it);
// one for another platform is a warning (only that export fails).
void check_plugins(Ctx& c) {
    auto project = load_project(c.dir);
    if (!project.ok()) return;  // a bad "plugins" value is reported by the schema check
    for (const PluginSettings& p : project->plugins)
        for (const std::string& platform : project->plugin_platforms(p))
            if (auto build = plugin_build(c.dir, p, platform); !build.ok()) {
                std::string message = build.error().message;
                message = message.substr(message.find(": ") + 2);  // the file and pointer go in their own fields
                if (platform == runtime_platform() && p.optional)
                    c.warn(kProjectFileName, "/plugins/" + p.name,
                           "optional plugin: the game runs without it on this computer (" + platform + "): " + message,
                           build.error().hint);
                else if (platform == runtime_platform())
                    c.error(kProjectFileName, "/plugins/" + p.name, message, build.error().hint);
                else
                    c.warn(kProjectFileName, "/plugins/" + p.name, "exporting for " + platform + " fails: " + message,
                           build.error().hint);
            }
}

// The project's skills (docs/SKILLS.md): every folder of skills/ and every skill folder its .factoria/extensions.json names must be
// a valid Agent Skill, because the AIs choose a skill by its frontmatter and read nothing of one that does not parse.
void check_skills(Ctx& c) {
    std::error_code ec;
    std::set<std::string> checked;
    auto check_folder = [&](const stdfs::path& dir) {
        const std::string rel = stdfs::relative(dir, c.dir, ec).generic_string();
        if (!checked.insert(rel).second) return;
        for (const SkillProblem& p : check_skill_folder(dir.string(), rel)) {
            ValidationIssue issue{p.file, "", p.message, p.hint};  // the message names the line
            (p.warning ? c.report.warnings : c.report.errors).push_back(std::move(issue));
        }
    };
    const stdfs::path skillsDir = stdfs::path(c.dir) / "skills";
    if (stdfs::is_directory(skillsDir, ec)) {
        std::vector<stdfs::path> children;
        for (const auto& entry : stdfs::directory_iterator(skillsDir, ec)) children.push_back(entry.path());
        std::sort(children.begin(), children.end());
        for (const stdfs::path& child : children) {
            const std::string name = child.filename().string();
            if (!name.empty() && name[0] == '.') continue;
            if (stdfs::is_directory(child, ec)) {
                check_folder(child);
            } else if (to_lower(name) == "skill.md") {
                c.error("skills/" + name, "", "skills/" + name + " is a SKILL.md outside a skill folder",
                        "A skill is a folder: move it to skills/<name>/SKILL.md, where <name> is the skill's `name`.");
            }
        }
    }
    // Skill folders named by the project's extensions file (a folder with a SKILL.md, or a folder of such folders).
    const stdfs::path extFile = stdfs::path(c.dir) / ".factoria" / "extensions.json";
    auto text = tooling_detail::read_file(extFile);
    if (!text) return;
    auto parsed = parse_json(*text, ".factoria/extensions.json");
    if (!parsed.ok() || !parsed.value().is_object()) return;
    const Json* group = parsed.value().contains("skills") ? &parsed.value()["skills"] : nullptr;
    if (!group || !group->is_object()) return;
    for (auto it = group->begin(); it != group->end(); ++it) {
        if (!it.value().is_object() || !it.value().contains("path") || !it.value()["path"].is_string()) continue;
        const std::string path = it.value()["path"].get<std::string>();
        if (path.empty() || path.rfind("engine:", 0) == 0 || path[0] == '~' || stdfs::path(path).is_absolute())
            continue;
        const stdfs::path dir = (stdfs::path(c.dir) / path).lexically_normal();
        if (!stdfs::is_directory(dir, ec)) continue;
        if (stdfs::is_regular_file(dir / "SKILL.md", ec)) {
            check_folder(dir);
        } else {
            std::vector<stdfs::path> children;
            for (const auto& entry : stdfs::directory_iterator(dir, ec))
                if (stdfs::is_regular_file(entry.path() / "SKILL.md", ec)) children.push_back(entry.path());
            std::sort(children.begin(), children.end());
            for (const stdfs::path& child : children) check_folder(child);
        }
    }
}

void check_feedback_file(Ctx& c, const std::string& file) {
    stdfs::path p = stdfs::path(c.dir) / file;
    if (!stdfs::exists(p)) {
        c.error(file, "", file + " is missing.",
                "Run `factoria feedback init` (or call feedback.report) to create it; every project must keep one.");
        return;
    }
    auto doc = load_feedback(p.string());
    if (!doc.ok()) {
        c.error(file, "", doc.error().message, "Fix the JSON syntax or recreate with `factoria feedback init`.");
        return;
    }
    for (const auto& e : validate_feedback(doc.value())) c.error(file, e.pointer, e.message, e.hint);
    // An open entry that calls missing something the engine already has (filed before the check existed, or by a tool that skips it).
    if (doc->is_object() && doc->contains("entries") && (*doc)["entries"].is_array()) {
        const Json& entries = (*doc)["entries"];
        for (std::size_t i = 0; i < entries.size(); ++i) {
            const Json& e = entries[i];
            if (!e.is_object() || e.value("status", std::string("open")) != "open" ||
                e.value("claimCheck", std::string()) == "dismissed")
                continue;
            const ClaimResult claim = check_feedback_entry_claim(e);
            if (!claim.refused()) continue;
            c.warn(file, "/entries/" + std::to_string(i),
                   "Entry " + e.value("id", std::string("?")) + " (\"" + e.value("title", std::string()) +
                       "\") says the engine lacks something it already has. " + claim.reason(),
                   "Close it: `factoria feedback update " + e.value("id", std::string("ID")) +
                       " --status rejected --reason \"...\"` (or `factoria feedback check --entries --reject` for all "
                       "of them). If the feature really fails, rewrite the entry as a bug that says what you tried.");
        }
    }
}

// assets.json (optional): the schema, and entries whose file no longer exists (renamed or deleted asset).
void check_assets_manifest(Ctx& c) {
    const char* file = assets::kManifestFile;
    auto text = tooling_detail::read_file(stdfs::path(c.dir) / file);
    if (!text) return;
    auto parsed = parse_json(*text, file);
    if (!parsed.ok()) {
        c.error(file, "", parsed.error().message, "Fix the JSON syntax (schemas/assets.schema.json).");
        return;
    }
    const Json& doc = parsed.value();
    Json schema = tooling_detail::load_schema("schemas/assets.schema.json");
    if (!schema.is_null())
        for (const auto& e : validate_json(schema, doc)) c.error(file, e.pointer, e.message, e.hint);
    if (!doc.is_object() || !doc.contains("assets") || !doc["assets"].is_object()) return;
    for (auto it = doc["assets"].begin(); it != doc["assets"].end(); ++it) {
        const stdfs::path path = stdfs::path(c.dir) / it.key();
        if (stdfs::exists(path)) continue;
        std::vector<std::string> siblings;  // a renamed file usually stays in its folder
        std::error_code ec;
        for (const auto& d : stdfs::directory_iterator(path.parent_path(), ec))
            if (d.is_regular_file(ec)) siblings.push_back(stdfs::relative(d.path(), c.dir, ec).generic_string());
        std::string m = closest_match(it.key(), siblings);
        c.warn(file, (Json::json_pointer("/assets") / it.key()).to_string(),
               "Entry for '" + it.key() + "', which does not exist (renamed or deleted?).",
               m.empty() ? "Remove the entry, or restore the file."
                         : "Did you mean '" + m + "'? Rename the key, or remove the entry.");
    }
}

// A .fageo geometry cache that does not open (cut short, edited, not one): only its header and tables are read.
void check_geometry_caches(Ctx& c) {
    std::vector<std::pair<std::string, stdfs::path>> files;
    std::error_code ec;
    stdfs::recursive_directory_iterator it(stdfs::path(c.dir) / "assets",
                                           stdfs::directory_options::skip_permission_denied, ec),
        end;
    for (; !ec && it != end; it.increment(ec)) {
        std::error_code type;
        if (!it->is_regular_file(type) || to_lower(fs::path_to_utf8(it->path().extension())) != ".fageo") continue;
        files.emplace_back(fs::path_to_utf8(it->path().lexically_relative(stdfs::path(c.dir))), it->path());
    }
    std::sort(files.begin(), files.end());
    for (const auto& [rel, path] : files) {
        auto cache = GeoCache::open(fs::path_to_utf8(path));
        if (!cache.ok()) c.error(rel, "", cache.error().message, cache.error().hint);
    }
}

// assets.json "style": mistakes the schema cannot see (a number out of range, a palette that is not one), and mixer buses
// style.audio names that the project does not have. The rules themselves are judged after the scenes are loaded.
void check_style_section(Ctx& c) {
    const char* file = assets::kManifestFile;
    StyleParse parsed = load_style_guide(c.dir);
    for (const StyleProblem& p : parsed.problems) {
        bool reported = false;  // the schema check already said it
        for (const ValidationIssue& e : c.report.errors)
            if (e.file == file && e.pointer == p.pointer) reported = true;
        if (!reported) c.error(file, p.pointer, p.message, p.hint);
    }
    c.artRules = parsed.guide.has_art_rules();
    if (c.artRules) read_art_display(c.dir, c.artUse);
    if (parsed.guide.audio && !parsed.guide.audio->loudnessLufs.empty()) {
        std::vector<std::string> buses = {"master", "sfx", "music", "ui"};
        if (auto text = tooling_detail::read_file(stdfs::path(c.dir) / kProjectFileName)) {
            Json pj = parse_json_lenient(*text);
            if (pj.is_object() && pj.contains("audio"))
                for (const AudioBusDef& b : parse_audio_settings(pj["audio"]).buses) buses.push_back(b.name);
        }
        for (const auto& [bus, lufs] : parsed.guide.audio->loudnessLufs) {
            if (std::find(buses.begin(), buses.end(), bus) != buses.end()) continue;
            c.warn(file, "/style/audio/loudnessLufs/" + tooling_detail::escape_token(bus),
                   "style.audio.loudnessLufs names the bus '" + bus + "', which the project does not have.",
                   "Use a bus that exists (" + join(buses, ", ") + ")." + did_you_mean(bus, buses));
        }
    }
}

}  // namespace

Json ValidationIssue::to_json() const {
    Json j = Json::object({{"file", file}});
    if (!pointer.empty()) j["pointer"] = pointer;
    j["message"] = message;
    if (!hint.empty()) j["hint"] = hint;
    return j;
}

std::string ValidationIssue::to_string() const {
    std::string s = file;
    if (!pointer.empty()) s += "#" + pointer;
    s += (s.empty() ? "" : ": ") + message;  // a note about several files names them in its message
    if (!hint.empty()) s += " (hint: " + hint + ")";
    return s;
}

Json ValidationReport::to_json() const {
    Json e = Json::array(), w = Json::array(), n = Json::array();
    for (const auto& i : notes) n.push_back(i.to_json());
    for (const auto& i : errors) e.push_back(i.to_json());
    for (const auto& i : warnings) w.push_back(i.to_json());
    return Json::object({{"ok", ok},
                         {"errors", e},
                         {"warnings", w},
                         {"notes", n},
                         {"scenesChecked", scenesChecked},
                         {"scriptsChecked", scriptsChecked},
                         {"materialsChecked", materialsChecked}});
}

std::string ValidationReport::to_text() const {
    std::ostringstream o;
    for (const auto& i : errors) o << "error: " << i.to_string() << "\n";
    for (const auto& i : warnings) o << "warning: " << i.to_string() << "\n";
    for (const auto& i : notes) o << "note: " << i.to_string() << "\n";
    o << (ok ? "OK" : "FAILED") << ": " << errors.size() << " error(s), " << warnings.size() << " warning(s), "
      << scenesChecked << " scene(s), " << scriptsChecked << " script(s)"
      << (materialsChecked ? ", " + std::to_string(materialsChecked) + " material(s)" : std::string()) << " checked.\n";
    return o.str();
}

ValidationReport validate_project(const std::string& projectDir, const ValidateOptions& options) {
    Ctx c;
    std::error_code ec;
    c.dir = stdfs::absolute(projectDir, ec).lexically_normal().string();
    c.importLimits = assets_detail::project_import_limits_or_default(projectDir);
    if (!c.dir.empty() && (c.dir.back() == '/' || c.dir.back() == '\\')) c.dir.pop_back();
    if (!stdfs::is_directory(c.dir, ec)) {
        c.error("", "", "Project directory '" + projectDir + "' does not exist.",
                "Pass the folder that contains factoria.json.");
        c.report.ok = false;
        return std::move(c.report);
    }

    std::string mainScene, feedbackFile = kFeedbackFileName;
    check_project_file(c, mainScene, feedbackFile);
    check_plugins(c);
    check_skills(c);
    check_feedback_file(c, feedbackFile);
    check_assets_manifest(c);
    check_geometry_caches(c);
    check_style_section(c);
    for (ValidationIssue& w : check_audio_loudness(c.dir)) c.report.warnings.push_back(std::move(w));
    assets_detail::check_shipped_assets(c.dir, c.report.warnings);
    assets_detail::check_model_files(c.dir, c.report.errors);
    assets_detail::check_recipes(c.dir, c.report.warnings);
    assets_detail::check_image_documents(c.dir, c.report.errors, c.report.warnings);
    assets_detail::check_audio_documents(c.dir, c.report.errors, c.report.warnings);
    assets_detail::check_world_indexes(c.dir, c.report.errors, c.report.warnings);
    assets_detail::check_model_documents(c.dir, c.report.errors, c.report.warnings);
    assets_detail::check_rig_documents(c.dir, c.report.errors, c.report.warnings);
    assets_detail::check_kit_documents(c.dir, c.report.errors, c.report.warnings);
    assets_detail::check_song_documents(c.dir, c.report.errors, c.report.warnings);

    std::set<std::string> scripts;
    if (options.checkScenes) {
        RootGuard guard(c.dir);
        // Every scene and prefab of the project, wherever it lives (scenes/, prefabs/, levels/...): the same files
        // scene.format formats (hidden folders, node_modules and a top-level build/ are skipped).
        std::vector<std::string> sceneFiles, prefabFiles, handFormatted;
        std::set<std::string> namedClips;   // the clip files Animators name (checked with the project's *.anim.json)
        std::set<std::string> namedGraphs;  // the same for their *.animgraph.json files
        for (const std::string& rel : project_scene_files())
            (ends_with(to_lower(rel), ".scene.json") ? sceneFiles : prefabFiles).push_back(rel);
        const std::vector<PrefabShape> prefabShapes = index_prefab_shapes(c, prefabFiles);
        PrefabBaseCache prefabCache;
        for (const auto& rel : sceneFiles) {
            ++c.report.scenesChecked;
            World world;  // registers built-in components
            LoadReport lr = load_scene_file(world, rel);
            prefabCache.forget_world();  // the cache serves one World at a time
            for (const auto& m : lr.messages) {
                ValidationIssue issue{m.source.empty() ? rel : m.source, m.pointer, m.message, m.hint};
                // Normalize absolute sources to project-relative.
                if (stdfs::path(issue.file).is_absolute())
                    issue.file = stdfs::relative(issue.file, c.dir, ec).generic_string();
                (m.severity == LoadMessage::Severity::Error ? c.report.errors : c.report.warnings)
                    .push_back(std::move(issue));
            }
            collect_if_not_canonical(handFormatted, rel);
            world.each<Vfx>([&](Entity, Vfx& v) {
                if (!v.effect.empty()) c.vfxEffects.insert(v.effect);
            });
            if (c.artRules) collect_art_use(world, rel, c.artUse);
            check_fit_panels(c, rel, world);
            check_offscreen_widgets(c, rel, world);
            check_start_overlaps(c, rel, world);
            check_vehicles(c, rel, world, false);
            check_xr_origins(c, rel, world);
            check_xr_ui(c, rel, world);
            for (const LightAdvice& a : light_advice(world)) c.warn(rel, "", a.message, a.hint);
            auto text = tooling_detail::read_file(stdfs::path(c.dir) / rel);
            if (!text) continue;
            auto parsed = parse_json(*text, rel);
            if (!parsed.ok()) continue;  // load_scene_file already reported it
            const Json& j = parsed.value();
            validate_detail::check_animator_clips(rel, world, j, namedClips, c.report, c.importLimits);
            validate_detail::check_animator_graphs(rel, world, j, namedGraphs, c.report, c.importLimits);
            validate_detail::check_ik3d(rel, world, j, c.report, c.importLimits);
            validate_detail::check_spring_bones(rel, world, j, c.report, c.importLimits);
            validate_detail::check_bone_constraints(rel, world, j, c.report, c.importLimits);
            validate_detail::check_puppet2d(rel, world, j, c.report);
            if (j.is_object() && j.contains("settings"))
                check_component_assets(c, rel, "/settings", "SceneSettings", j["settings"]);
            // Entries and roots are matched by position: a scene where an entry is not an object, or whose entries and roots
            // differ in number (the loader dropped one), is not compared.
            const bool alignedRoots =
                j.is_object() && j.contains("entities") && j["entities"].is_array() &&
                std::all_of(j["entities"].begin(), j["entities"].end(), [](const Json& x) { return x.is_object(); }) &&
                world.roots().size() == j["entities"].size();
            if (alignedRoots && !prefabShapes.empty()) {
                const std::vector<Entity> roots = world.roots();
                InlineCopyCount copies;
                std::size_t i = 0;
                for (const auto& e : j["entities"]) {
                    check_inline_prefab_copy(c, rel, "/entities/" + std::to_string(i), e,
                                             world_entity_of(world, e, roots, i), world, prefabShapes, prefabCache,
                                             copies);
                    ++i;
                }
                note_unlisted_inline_copies(c, rel, "/entities", copies);
            }
            if (j.is_object() && j.contains("entities") && j["entities"].is_array()) {
                int i = 0;
                for (const auto& e : j["entities"])
                    check_entity_assets(c, rel, "/entities/" + std::to_string(i++), e, scripts);
            }
        }
        for (const auto& rel : prefabFiles) {
            auto text = tooling_detail::read_file(stdfs::path(c.dir) / rel);
            auto parsed = text ? parse_json(*text, rel) : Result<Json>(make_error("cannot read " + rel));
            if (!parsed.ok()) {
                c.error(rel, "", parsed.error().message, "Fix the JSON syntax.");
                continue;
            }
            collect_if_not_canonical(handFormatted, rel);
            check_prefab_loads(c, rel);
            {
                World prefabWorld;
                LoadReport ignored;
                prefabCache.forget_world();
                const Entity prefabRoot = instantiate_prefab(prefabWorld, rel, kNullEntity, ignored);
                prefabWorld.each<Vfx>([&](Entity, Vfx& v) {
                    if (!v.effect.empty()) c.vfxEffects.insert(v.effect);
                });
                if (c.artRules) collect_art_use(prefabWorld, rel, c.artUse);
                validate_detail::check_animator_clips(rel, prefabWorld, parsed.value(), namedClips, c.report,
                                                      c.importLimits);
                validate_detail::check_animator_graphs(rel, prefabWorld, parsed.value(), namedGraphs, c.report,
                                                       c.importLimits);
                validate_detail::check_ik3d(rel, prefabWorld, parsed.value(), c.report, c.importLimits);
                validate_detail::check_spring_bones(rel, prefabWorld, parsed.value(), c.report, c.importLimits);
                validate_detail::check_bone_constraints(rel, prefabWorld, parsed.value(), c.report, c.importLimits);
                validate_detail::check_puppet2d(rel, prefabWorld, parsed.value(), c.report);
                check_vehicles(c, rel, prefabWorld, true);
                check_xr_origins(c, rel, prefabWorld);
                // The prefab's own parts that repeat another prefab (the root is the prefab itself, not a copy).
                const Json& pj = parsed.value();
                if (!prefabShapes.empty() && !prefabRoot.is_null() && pj.is_object() && pj.contains("entity") &&
                    pj["entity"].is_object() && pj["entity"].contains("children") &&
                    pj["entity"]["children"].is_array()) {
                    const std::vector<Entity>& kids = prefabWorld.children(prefabRoot);
                    const Json& entries = pj["entity"]["children"];
                    InlineCopyCount copies;
                    if (kids.size() == entries.size()) {
                        std::size_t i = 0;
                        for (const auto& ch : entries) {
                            check_inline_prefab_copy(c, rel, "/entity/children/" + std::to_string(i), ch,
                                                     world_entity_of(prefabWorld, ch, kids, i), prefabWorld,
                                                     prefabShapes, prefabCache, copies);
                            ++i;
                        }
                    }
                    note_unlisted_inline_copies(c, rel, "/entity/children", copies);
                }
            }
            if (parsed.value().is_object() && parsed.value().contains("entity"))
                check_entity_assets(c, rel, "/entity", parsed.value()["entity"], scripts);
        }
        note_hand_formatted(c.report, handFormatted);
        check_camera_tags(c);
        validate_detail::check_clip_files(namedClips, c.report);
        validate_detail::check_anim_graph_files(namedGraphs, c.report);
        validate_detail::check_motion_db_files(c.report);
        assets_detail::check_sprite_textures(c.dir, c.spriteTextures, c.report.warnings);
        if (c.artRules) check_art_style(c.dir, c.spriteTextures, c.artUse, c.report.warnings);
        if (sceneFiles.empty())
            c.warn("scenes", "", "No scenes found (scenes/*.scene.json).", "Create scenes/main.scene.json.");
        else if (!mainScene.empty() && std::find(sceneFiles.begin(), sceneFiles.end(), mainScene) == sceneFiles.end() &&
                 stdfs::exists(stdfs::path(c.dir) / mainScene))
            c.warn(kProjectFileName, "/mainScene",
                   "mainScene '" + mainScene +
                       "' is not named *.scene.json (or is in a hidden or build folder), so it is not validated.",
                   "Name it <something>.scene.json, e.g. scenes/main.scene.json.");
    }

    // Effect documents: all of the project's, and the ones scenes and prefabs name in a Vfx.effect.
    assets_detail::check_vfx_documents(c.dir, c.report.errors, c.report.warnings, c.vfxEffects);
    assets_detail::check_timeline_documents(c.dir, c.report.errors, c.report.warnings);
    assets_detail::check_voxel_documents(c.dir, c.report.errors, c.report.warnings);
    assets_detail::check_level_documents(c.dir, c.report.errors, c.report.warnings);
    assets_detail::check_daycycle_documents(c.dir, c.report.errors, c.report.warnings);
    assets_detail::check_weather_documents(c.dir, c.report.errors, c.report.warnings);
    assets_detail::check_face_documents(c.dir, c.report.errors, c.report.warnings);
    assets_detail::check_world_map_documents(c.dir, c.report.errors, c.report.warnings);
    assets_detail::check_dialogue_documents(c.dir, c.report.errors, c.report.warnings);
    assets_detail::check_rewrite_documents(c.dir, c.report.errors, c.report.warnings, c.tilemapValues,
                                           c.tilemapValueNumbers);
    assets_detail::check_table_documents(c.dir, c.report.errors, c.report.warnings,
                                         c.projectFileRead && c.localization.ok() ? &c.localization.settings : nullptr);

    // String tables, the `key`s scenes use, and whether the fonts have a glyph for every character (not with a broken section).
    if (c.projectFileRead && c.localization.ok())
        localization_detail::check_localization_content(c.dir, c.localization.settings, c.sceneTexts, c.catalogKeys,
                                                        c.report);

    // Custom materials: the *.material.json files and their snippets (all dialects).
    validate_materials(c.dir, options.shaderContext, c.report);

    // Scripts: everything under scripts/ and tools/ plus referenced paths.
    for (const char* folder : {"scripts", "tools"}) {
        stdfs::path base = stdfs::path(c.dir) / folder;
        if (!stdfs::is_directory(base, ec)) continue;
        for (stdfs::recursive_directory_iterator it(base, ec), end; !ec && it != end; it.increment(ec))
            if (it->is_regular_file(ec) && it->path().extension() == ".js")
                scripts.insert(stdfs::relative(it->path(), c.dir, ec).generic_string());
    }
    std::set<std::string> failedScripts;  // scripts the check reported on: their Script.props are not checked on top
    for (const auto& s : scripts) {
        if (!stdfs::exists(stdfs::path(c.dir) / s)) continue;  // missing referenced scripts were reported as assets
        ++c.report.scriptsChecked;
        if (!options.scriptCheck) continue;
        for (auto& issue : options.scriptCheck(c.dir, s)) {
            failedScripts.insert(s);
            // A broken file that several scripts import (a .json) is the same problem each time: report it once.
            auto same = [&](const ValidationIssue& o) {
                return o.file == issue.file && o.pointer == issue.pointer && o.message == issue.message;
            };
            if (std::none_of(c.report.errors.begin(), c.report.errors.end(), same))
                c.report.errors.push_back(std::move(issue));
        }
    }
    // The scripts against the engine's API (a text scan: names, members, literal component names, project.* calls), then each
    // module loaded the way the game loads it, which finds a top level that throws.
    {
        std::map<std::string, std::string> toolCommands;
        bool toolsRead = false;
        tooling_detail::PlayerCommandContext playerContext;
        bool playerContextRead = false;
        std::set<std::string> lintFailed;
        for (const auto& s : scripts) {
            if (failedScripts.count(s) || !stdfs::exists(stdfs::path(c.dir) / s)) continue;
            auto text = tooling_detail::read_file(stdfs::path(c.dir) / s);
            if (!text) continue;
            if (!options.scriptApi.is_null()) {
                tooling_detail::ScriptLintResult lint = tooling_detail::lint_script(s, *text, options.scriptApi);
                if (!lint.errors.empty()) lintFailed.insert(s);
                for (auto& i : lint.errors) c.report.errors.push_back(std::move(i));
                for (auto& i : lint.warnings) c.report.warnings.push_back(std::move(i));
            }
            if (s.rfind("tools/", 0) != 0 && text->size() <= tooling_detail::kMaxScanScriptBytes) {
                if (!toolsRead) {
                    toolCommands = tooling_detail::tool_commands(c.dir);
                    toolsRead = true;
                }
                for (const tooling_detail::ProjectCall& call : tooling_detail::literal_project_calls(*text)) {
                    const auto tool = toolCommands.find(call.name);
                    if (tool == toolCommands.end()) continue;
                    c.warn(s, "", tooling_detail::tool_only_call_message(s, call, tool->second),
                           "Tools are for working on the game and are not exported; move what the game needs into "
                           "scripts/.");
                }
            }
            // A command the exported player does not have (authoring commands, a misspelled name): the export stops on it.
            // Only the scripts the export ships: tools/, tests/, the autoplay bot and export.exclude stay out.
            if (!tooling_detail::dev_only_path(s) && !tooling_detail::export_excluded(c.exportExclude, s) &&
                text->size() <= tooling_detail::kMaxScanScriptBytes && text->find("call") != std::string::npos) {
                if (!playerContextRead) {
                    playerContext.plugins = tooling_detail::declared_plugin_names(c.dir);
                    playerContext.toolCommands = tooling_detail::tool_commands(c.dir);
                    playerContextRead = true;
                }
                for (const tooling_detail::PlayerCommandIssue& issue :
                     tooling_detail::player_command_issues(s, *text, playerContext))
                    c.warn(s, "", std::to_string(issue.line) + ":" + std::to_string(issue.column) + ": " + issue.detail,
                           issue.hint + " `factoria export` stops on this call.");
            }
        }
        if (options.loadCheck) {
            for (const auto& s : scripts) {
                if (failedScripts.count(s) || lintFailed.count(s) || !stdfs::exists(stdfs::path(c.dir) / s)) continue;
                Result<void> loaded = options.loadCheck(s);
                if (loaded.ok()) continue;
                failedScripts.insert(s);
                ValidationIssue issue{s, "", loaded.error().message, loaded.error().hint};
                // "scripts/util.js:12:5: ..." names the module that throws, which an importer shares: report it once.
                if (const std::size_t colon = issue.message.find(':');
                    colon != std::string::npos && colon + 1 < issue.message.size() &&
                    std::isdigit(static_cast<unsigned char>(issue.message[colon + 1])))
                    issue.file = issue.message.substr(0, colon);
                issue.message = "The module fails to load: " + issue.message;
                auto same = [&](const ValidationIssue& o) {
                    return o.file == issue.file && o.message == issue.message;
                };
                if (std::none_of(c.report.errors.begin(), c.report.errors.end(), same))
                    c.report.errors.push_back(std::move(issue));
            }
        }
    }
    if (!c.networkDeclared) {
        // A script that calls http.fetch or websocket.connect in a game that declares no host: every call throws (tests included).
        for (const auto& s : scripts) {
            auto text = tooling_detail::read_file(stdfs::path(c.dir) / s);
            if (!text) continue;
            const char* call = text->find("http.fetch") != std::string::npos          ? "http.fetch"
                               : text->find("websocket.connect") != std::string::npos ? "websocket.connect"
                                                                                      : nullptr;
            if (!call) continue;
            c.warn(s, "",
                   std::string("this script calls ") + call +
                       ", but factoria.json declares no \"network\" hosts: every call throws",
                   "Add \"network\": {\"hosts\": [\"api.example.com\"], \"purpose\": \"...\"} to factoria.json "
                   "(docs/NETWORKING.md).");
            break;  // once per project is enough
        }
    }
    if (!c.analyticsDeclared) {
        // A script that queues analytics events in a game without the section: every call throws.
        for (const auto& s : scripts) {
            auto text = tooling_detail::read_file(stdfs::path(c.dir) / s);
            if (!text || text->find("analytics.event(") == std::string::npos) continue;
            c.warn(s, "",
                   "this script calls analytics.event, but factoria.json has no \"analytics\" section with an "
                   "endpoint: every call throws",
                   "Add \"analytics\": {\"endpoint\": \"https://stats.example.com/events\"} and the host to "
                   "\"network\".\"hosts\" (docs/ANALYTICS.md).");
            break;
        }
    }
    if (options.propsCheck) {
        for (const PropsCheck& pc : c.propChecks) {
            if (!stdfs::exists(stdfs::path(c.dir) / pc.module) || failedScripts.count(pc.module)) continue;
            for (const std::string& msg : options.propsCheck(pc.module, pc.props))
                c.warn(pc.file, pc.pointer, msg,
                       "Fix the prop name, or declare the field in " + pc.module +
                           " (props only set existing fields).");
        }
    }
    if (options.hooksCheck) {
        for (const auto& s : scripts) {
            // tools/*.js export command objects, not behaviours
            if (s.rfind("tools/", 0) == 0 || failedScripts.count(s)) continue;
            for (const std::string& msg : options.hooksCheck(s))
                c.warn(s, "", msg,
                       "Rename the method to the suggested hook (all hooks: docs SCRIPTING.md, \"Lifecycle\").");
        }
    }
    if (auto dts = tooling_detail::read_file(stdfs::path(c.dir) / "types" / "factoria.d.ts");
        dts && dts->find("(placeholder)") != std::string::npos)
        c.warn("types/factoria.d.ts", "", "The script typings are a placeholder (everything is `any`).",
               "Run `factoria validate --fix-types` (or `factoria api --dts --project .`) to write the real typings.");
    if (!stdfs::exists(stdfs::path(c.dir) / "AGENTS.md"))
        c.warn("AGENTS.md", "", "AGENTS.md is missing.",
               "AI agents rely on it; create it with `factoria new` or copy from templates/common/AGENTS.md.");
    if (!stdfs::is_directory(stdfs::path(c.dir) / "tests", ec))
        c.warn("tests", "", "No tests/ folder.", "Add tests/*.test.js so `factoria test` can verify behaviour.");

    if (options.skippedToolNotes)
        for (ValidationIssue& n : options.skippedToolNotes()) c.report.notes.push_back(std::move(n));

    c.report.ok = c.report.errors.empty();
    return std::move(c.report);
}

void register_validate_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "project.validate";
    info.category = "project";
    info.readOnly = true;
    info.summary =
        "Check the whole project for errors: project file, scenes, assets, input bindings, scripts, feedback file.";
    info.description =
        "Run after every batch of edits. Returns {ok, errors[], warnings[], notes[], scenesChecked, "
        "scriptsChecked, materialsChecked}; each issue has file, JSON pointer, message and a fix hint. "
        "Example: {}" FA_COMMAND_DETAILS
        "Checks every *.scene.json and *.prefab.json of the project, wherever it is kept "
        "(scenes/, prefabs/, levels/...; folders starting with '.', node_modules and a top-level build/ are skipped, "
        "like scene.format). Loads every scene, and every prefab on its own, into a temporary world, so it does not "
        "disturb a running game; anything the loader refuses is an error with the JSON pointer, e.g. an unknown "
        "field or a value outside a field's range (\"Field 'sides': value 200 is outside the allowed range 3..64\"; "
        "the offending field keeps its default, nothing is clamped). "
        "Scene and prefab files whose whitespace differs from what scene.save writes are valid: they give ONE entry in "
        "`notes` (informational, not a warning; optional fix: scene.format). The result has `ok`, `errors`, "
        "`warnings`, "
        "`notes`, `scenesChecked`, `scriptsChecked`, `materialsChecked`. It reports "
        "a .json that a script imports and that is not valid JSON once, as that file with line and column. Warns about "
        "a scene entity "
        "that repeats a prefab's components inline instead of being an instance of it (the copy does not follow later "
        "changes of the prefab; the hint gives the {id, prefab, differences} entry that replaces it), and about an "
        "instance that also saves two or more components with the prefab's own values. It looks at the entities of "
        "scenes "
        "(children included) and at the parts of prefab files; it lists the first 5 copies of a file and counts the "
        "rest "
        "in one more warning.";
    registry.add(info, [projectDir](const Json&) { return validate_project(projectDir).to_json(); });
    declare_command_capabilities(registry, {{"project.validate", capability_sets::reads()}});
}

}  // namespace fa
