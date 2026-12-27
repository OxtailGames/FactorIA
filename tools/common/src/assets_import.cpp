// assets.import: brings a file made elsewhere into assets/ and records its provenance in assets.json.
// The importers of the formats that need converting live in assets_aseprite.cpp, assets_obj.cpp and assets_fbx.cpp; the
// formats the engine reads as they are are handled here; a PSD becomes an image document with its layers (image_psd.cpp).
#include <algorithm>
#include <cmath>
#include <cctype>
#include <format>
#include <map>
#include <set>

#include "assets_clusters.h"
#include "assets_internal.h"
#include "assets_model_views.h"
#include "fa/tooling/optimize_report.h"
#include "image_edit.h"
#include "music_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/hash.h"
#include "fa/core/strings.h"
#include "fa/core/image_exr.h"
#include "fa/core/image_float.h"
#include "fa/core/import_limits_json.h"
#include "fa/render/cube_lut.h"
#include "fa/render/ies.h"
#include "fa/render/hdri.h"
#include "fa/tooling/asset_import.h"
#include "fa/tooling/asset_source.h"
#include "fa/tooling/image_doc.h"
#include "fa/tooling/project_fs.h"
#include "util.h"

namespace fa {

using namespace assets_detail;
using tooling_detail::arg_bool;
using tooling_detail::arg_string;

namespace assets_detail {

[[noreturn]] void fail(const char* code, const std::string& message, const std::string& hint) {
    throw CommandError(code, message, hint);
}

stdfs::path project_file(const std::string& projectDir, const std::string& rel) {
    auto path = resolve_project_path(projectDir, rel);
    if (!path.ok()) fail("invalid_argument", path.error().message, path.error().hint);
    return *path;
}

stdfs::path project_write_file(const std::string& projectDir, const std::string& rel) {
    // Inside the project for every caller, the command-line user too: these commands record the project-relative path in
    // assets.json, so an absolute one has no meaning for them. Refuses the tools' folders on the canonical path.
    auto path = fs::resolve_for_write_in(stdfs::path(projectDir), fs::WriteRoot::Project, rel, /*allowAnywhere=*/false,
                                         fs::ManagedFolders::Refuse);
    if (!path.ok()) fail("invalid_argument", path.error().message, path.error().hint);
    return *path;
}

stdfs::path caller_output_file(const std::string& projectDir, const std::string& path, const char* command) {
    require_capability(Capability::WriteProject, command, "keeping the picture at the path you gave");
    auto resolved = resolve_write_path(projectDir, path);
    if (!resolved.ok()) {
        const std::string code(fs::path_error_code(resolved.error()));
        throw CommandError(code.empty() ? "invalid_argument" : code, resolved.error().message, resolved.error().hint);
    }
    return *resolved;
}

void check_kept_picture(const std::string& projectDir, const Json& args, const char* command, bool pictureDefault) {
    const std::string out = arg_string(args, "pictureOut", false);
    if (out.empty()) return;
    if (!tooling_detail::arg_bool(args, "picture", pictureDefault))
        fail("invalid_argument",
             "`pictureOut` asks to keep the picture, but no picture is made " +
                 std::string(args.contains("picture") ? "(`picture` is false)."
                                                      : "(`picture` defaults to false for this command)."),
             "Add \"picture\": true to keep the picture at pictureOut, or drop `pictureOut`.");
    if (to_lower(fs::extension(out)) != ".png")
        fail("invalid_argument", "`pictureOut` must end in .png.",
             "Example: \"pictureOut\": \"assets/music/theme.png\".");
    (void)caller_output_file(projectDir, out, command);
}

void require_usable_manifest(const std::string& projectDir) {
    const auto text = tooling_detail::read_file(stdfs::path(projectDir) / assets::kManifestFile);
    if (!text) return;
    auto parsed = parse_json(*text, assets::kManifestFile);
    if (!parsed.ok() || !parsed->is_object())
        fail("failed",
             std::string(assets::kManifestFile) + " is not valid, so it cannot record this asset: " +
                 (parsed.ok() ? "it must be a JSON object." : parsed.error().message),
             "Run project.validate and fix the file (schemas/assets.schema.json), then try again.");
}

std::string safe_file_name(const std::string& name, const char* fallback) {
    std::string out = name;
    for (char& c : out)
        if (!std::isalnum(static_cast<unsigned char>(c)) && c != '.' && c != '-' && c != '_') c = '_';
    return out.empty() ? fallback : out;
}

Result<std::vector<std::uint8_t>> read_bytes(const stdfs::path& path) {
    auto text = tooling_detail::read_file(path);
    if (!text) return make_error("cannot read '" + fs::path_to_utf8(path) + "'");
    return std::vector<std::uint8_t>(text->begin(), text->end());
}

Result<void> check_file_size(const stdfs::path& file, const ImportLimits& limits) {
    std::error_code ec;
    const std::uintmax_t size = stdfs::file_size(file, ec);
    if (ec) return {};
    return check_import_limit(limits, ImportLimit::FileBytes, std::uint64_t(size), fs::path_to_utf8(file.filename()));
}

void require_source_size(const stdfs::path& file, const ImportLimits& limits) {
    if (auto fit = check_file_size(file, limits); !fit.ok()) fail("too_large", fit.error().message, fit.error().hint);
}

Result<Image> load_image(const stdfs::path& file, const ImportLimits& limits) {
    if (auto fit = check_file_size(file, limits); !fit.ok()) return fit.error();
    auto bytes = read_bytes(file);
    if (!bytes.ok()) return bytes.error();
    return decode_image(bytes->data(), bytes->size(), limits, fs::path_to_utf8(file.filename()));
}

ImportLimits project_import_limits(const std::string& projectDir) {
    return project_import_limits(stdfs::path(projectDir));
}

ImportLimits project_import_limits(const stdfs::path& projectDir) {
    ImportLimits limits;
    const auto text = tooling_detail::read_file(projectDir / "factoria.json");
    if (!text) return limits;
    auto parsed = parse_json(*text, "factoria.json");
    if (!parsed.ok() || !parsed->is_object() || !parsed->contains("importLimits"))
        return limits;  // project.validate says why
    auto r = import_limits_from_json((*parsed)["importLimits"], limits, "factoria.json");
    if (!r.ok()) fail("invalid_argument", r.error().message, r.error().hint);
    return limits;
}

ImportLimits project_import_limits_or_default(const std::string& projectDir) {
    return project_import_limits_or_default(fs::path_from_utf8(projectDir));
}

ImportLimits project_import_limits_or_default(const stdfs::path& projectDir) {
    try {
        return project_import_limits(projectDir);
    } catch (const CommandError&) {
        return {};
    }
}

}  // namespace assets_detail

ImportLimits import_limits_of_project(const std::string& projectDir) {
    return assets_detail::project_import_limits_or_default(projectDir);
}

ImportLimits import_limits_of_project(const std::filesystem::path& projectDir) {
    return assets_detail::project_import_limits_or_default(projectDir);
}

namespace {

struct Route {
    const char* importer;  // named in the result
    const char* outExt;    // the extension of the file that lands in the project
    Result<ImportOutput> (*run)(const ImportRequest& request);
};

std::string default_folder(const std::string& outExt) {
    if (outExt == ".cube") return "assets/luts/";
    if (outExt == ".ies") return "assets/lights/";
    if (outExt == ".anim.json") return "assets/anim/";
    switch (assets::kind_of("x" + outExt)) {
        case assets::AssetKind::Model:
        case assets::AssetKind::GeometryCache: return "assets/models/";
        case assets::AssetKind::Audio: return "assets/audio/";
        case assets::AssetKind::Font: return "assets/fonts/";
        case assets::AssetKind::Video: return "assets/video/";
        case assets::AssetKind::Hdri: return "assets/hdri/";
        default: return "assets/";
    }
}

// The project-relative path the asset lands at.
std::string plan_destination(const std::string& arg, const stdfs::path& source, const Route& route) {
    const std::string srcExt = to_lower(source.extension().string());
    const std::string stem = fs::path_to_utf8(source.stem());
    std::string safe = safe_file_name(stem, "asset");
    // MikuMikuDance files mostly have Japanese names, which would all become the same underscores: a short hash of the
    // name (its UTF-8 bytes as they are) tells them apart. The other formats keep the names they always had.
    if (srcExt == ".pmx" || srcExt == ".pmd" || srcExt == ".vmd") {
        bool lost = false;
        for (std::size_t k = 0; k < stem.size() && k < safe.size(); ++k)
            lost = lost || (static_cast<unsigned char>(stem[k]) >= 0x80 && safe[k] != stem[k]);
        if (lost) safe += "_" + sha256_hex(stem).substr(0, 8);
    }
    const std::string name = safe + route.outExt;
    std::string dest = default_folder(route.outExt) + name;
    if (!arg.empty()) {
        auto norm = fs::normalize_checked(arg);
        if (!norm.ok() || norm->empty())
            fail("invalid_argument", "Invalid path '" + arg + "'.",
                 "Use a project-relative path such as \"assets/hero.png\".");
        dest = ends_with(arg, "/") || ends_with(arg, "\\") ? *norm + "/" + name : *norm;
    }
    if (!starts_with(dest, "assets/"))
        fail("invalid_argument", "Imported files go under assets/, and '" + dest + "' is not there.",
             "Use a path such as \"" + default_folder(route.outExt) + name + "\".");
    // An Alembic file becomes a .fageo or a .glb: either name is accepted, and the importer checks the choice.
    if (!ends_with(to_lower(dest), route.outExt) && !(srcExt == ".abc" && ends_with(to_lower(dest), ".glb")))
        fail("invalid_argument",
             std::format("A {} file is imported as '{}', so `path` must end in '{}' (got '{}').", srcExt, route.outExt,
                         route.outExt, dest),
             "Change the extension, or leave `path` out for assets/" + name + ".");
    return dest;
}

stdfs::path resolve_source(const std::string& projectDir, const std::string& arg, const ImportLimits& limits) {
    if (arg.find("://") != std::string::npos)
        fail("invalid_argument", "assets.import reads files on this machine, and '" + arg + "' is a URL.",
             "Download the file first, then import its local path. Pass the page it came from as `sourceUrl` so the "
             "credits keep it.");
    const stdfs::path given = fs::path_from_utf8(arg);  // UTF-8 text: a plain stdfs::path reads it as ANSI on Windows
    stdfs::path path = given.is_absolute() ? given : project_file(projectDir, arg);
    std::error_code ec;
    if (!stdfs::is_regular_file(path, ec))
        fail("not_found",
             "The file '" + arg + "' does not exist" + (stdfs::is_directory(path, ec) ? " (it is a folder)." : "."),
             "Pass the absolute path of the file, or a path relative to the project folder.");
    // An .abc file is read by ranges, never whole (caches are gigabytes), so maxFileBytes does not apply to it.
    if (const auto size = stdfs::file_size(path, ec); !ec && to_lower(path.extension().string()) != ".abc")
        if (auto fit = check_import_limit(limits, ImportLimit::FileBytes, size, arg); !fit.ok())
            fail("too_large", fit.error().message, fit.error().hint);
    return path;
}

// ---- the formats that are copied -----------------------------------------------------------------------------

Result<ImportOutput> import_copy(const ImportRequest& request) {
    auto bytes = read_bytes(request.source);
    if (!bytes.ok()) return bytes.error();
    ImportOutput out;
    out.details = Json::object();
    if (assets::kind_of(request.dest) == assets::AssetKind::Texture) {
        auto image =
            decode_image(bytes->data(), bytes->size(), request.limits, fs::path_to_utf8(request.source.filename()));
        if (!image.ok() && is_import_limit_error(image.error())) return image.error();
        if (!image.ok())
            return make_error("'" + fs::path_to_utf8(request.source.filename()) +
                                  "' is not an image the engine can read: " + image.error().message,
                              "Open it in an image editor and save it again as PNG.");
        out.details = Json::object({{"width", image->width}, {"height", image->height}});
    }
    out.files.push_back({request.dest, std::move(*bytes)});
    return out;
}

// A .cube 3D colour lookup table (PostProcess.colorGradingLut): checked with the parser the renderer uses, so a file that would be
// skipped at run time is refused here with the line that is wrong, then copied as it is.
Result<ImportOutput> import_lut(const ImportRequest& request) {
    auto bytes = read_bytes(request.source);
    if (!bytes.ok()) return bytes.error();
    if (bytes->size() > kCubeLutMaxFileBytes)
        return make_error(std::format("'{}' is larger than {} MB, more than a 3D table of {} entries per side needs",
                                      fs::path_to_utf8(request.source.filename()), kCubeLutMaxFileBytes >> 20,
                                      kCubeLutMaxSize),
                          "Export the table with 32 or 64 entries per side.");
    const std::string text(bytes->begin(), bytes->end());
    auto lut = parse_cube_lut(text, fs::path_to_utf8(request.source.filename()));
    if (!lut.ok()) return lut.error();
    ImportOutput out;
    out.details = Json::object({{"size", lut->size}, {"title", lut->title}});
    out.files.push_back({request.dest, std::move(*bytes)});
    return out;
}

// An .ies photometric file (Light.ies): parsed with the reader the renderer uses, so a file that would not draw at run time is refused
// here with the line that is wrong, then copied as it is.
Result<ImportOutput> import_ies(const ImportRequest& request) {
    auto bytes = read_bytes(request.source);
    if (!bytes.ok()) return bytes.error();
    if (bytes->size() > kIesMaxFileBytes)
        return make_error(
            std::format("'{}' is larger than {} MB, more than a photometric table needs",
                        fs::path_to_utf8(request.source.filename()), kIesMaxFileBytes >> 20),
            "An IES file is a few kilobytes of text: this is probably not one. Export the profile again from the "
            "manufacturer's tool.");
    const std::string text(bytes->begin(), bytes->end());
    auto profile = parse_ies(text, fs::path_to_utf8(request.source.filename()));
    if (!profile.ok()) return profile.error();
    ImportOutput out;
    out.details = Json::object({{"name", profile->name},
                                {"verticalAngles", int(profile->vertical.size())},
                                {"horizontalAngles", int(profile->horizontal.size())},
                                {"peakCandela", std::round(double(profile->maxCandela))}});
    if (profile->lampLumens > 0) out.details["lampLumens"] = std::round(profile->lampLumens);
    out.files.push_back({request.dest, std::move(*bytes)});
    return out;
}

// A .hdr Radiance panorama (SceneSettings.environmentMap): checked with the code the renderer loads it with (hdri_check), so a file
// the renderer would refuse is refused here, with the layout it has named and how to convert it, then the pixels are decoded once
// to prove the file is not cut short. The file is copied as it is: the renderer shrinks a picture wider than the GPU takes when it
// loads it.
Result<ImportOutput> import_hdri(const ImportRequest& request) {
    auto bytes = read_bytes(request.source);
    if (!bytes.ok()) return bytes.error();
    const std::string name = fs::path_to_utf8(request.source.filename());
    auto check = hdri_check(bytes->data(), bytes->size(), name);
    if (!check.ok()) return check.error();
    auto pixels = decode_hdr(bytes->data(), bytes->size());
    if (!pixels.ok()) return make_error(name + ": " + pixels.error().message, pixels.error().hint);
    ImportOutput out;
    out.details = Json::object({{"width", check->width},
                                {"height", check->height},
                                {"gpuWidth", check->gpuWidth},
                                {"gpuHeight", check->gpuHeight},
                                {"shrunkForTheGpu", check->shrunk()},
                                {"gpuMegabytes", double(check->gpuBytes >> 20)}});
    out.files.push_back({request.dest, std::move(*bytes)});
    return out;
}

// An .exr: a panorama the renderer takes as an environment map is described as one (as import_hdri does), any other picture is
// a texture of linear values. The file is decoded once, to prove that it reads, and copied as it is; with `layer`, what
// lands in the project is that layer alone, written again as a scanline ZIP file.
Result<ImportOutput> import_exr(const ImportRequest& request) {
    auto bytes = read_bytes(request.source);
    if (!bytes.ok()) return bytes.error();
    const std::string name = fs::path_to_utf8(request.source.filename());
    ExrReadOptions options;
    options.layer = request.layer;
    options.maxBytes = std::min(request.limits.maxDecompressedBytes, kMaxImageFloatBytes);
    auto header = exr_info(bytes->data(), bytes->size(), options);
    if (header.ok())
        if (auto fit = check_image_size(request.limits, header->width, header->height, name); !fit.ok())
            return fit.error();
    ExrInfo info;
    auto pixels = decode_exr(bytes->data(), bytes->size(), options, &info);
    if (!pixels.ok()) return make_error(name + ": " + pixels.error().message, pixels.error().hint);
    ImportOutput out;
    out.warnings = info.notes;
    if (!info.otherParts.empty())
        out.warnings.push_back("The file holds " + std::to_string(info.otherParts.size() + 1) +
                               " parts; the engine reads one of them (`layer` picks another).");
    out.details = Json::object({{"width", info.width},
                                {"height", info.height},
                                {"channels", pixels->channels},
                                {"pixelType", info.pixelType},
                                {"compression", std::string(exr_compression_name(info.compression))}});
    if (info.layers.size() > 1) {
        Json layers = Json::array();
        for (const std::string& layer : info.layers) layers.push_back(layer);
        out.details["layers"] = std::move(layers);
    }
    if (!request.layer.empty()) {
        ExrWriteOptions write;
        write.type = info.pixelType == "half" ? ExrPixelType::Half : ExrPixelType::Float;
        auto file = encode_exr(*pixels, write);
        if (!file.ok()) return make_error(name + ": " + file.error().message, file.error().hint);
        *bytes = std::move(*file);
    }
    auto environment = hdri_check(bytes->data(), bytes->size(), name);
    out.details["environmentMap"] = environment.ok();
    if (environment.ok()) {
        out.details["gpuWidth"] = environment->gpuWidth;
        out.details["gpuHeight"] = environment->gpuHeight;
        out.details["shrunkForTheGpu"] = environment->shrunk();
        out.details["gpuMegabytes"] = double(environment->gpuBytes >> 20);
    } else {
        out.nextSteps = {"Use it as a texture of linear values: a MeshRenderer or material \"texture\": \"" +
                         request.dest + "\". It is not an environment map: " + environment.error().message};
    }
    out.files.push_back({request.dest, std::move(*bytes)});
    return out;
}

std::string uri_decode(const std::string& uri) {
    std::string out;
    for (std::size_t i = 0; i < uri.size(); ++i) {
        if (uri[i] == '%' && i + 2 < uri.size() && std::isxdigit(static_cast<unsigned char>(uri[i + 1])) &&
            std::isxdigit(static_cast<unsigned char>(uri[i + 2]))) {
            out += char(std::stoi(uri.substr(i + 1, 2), nullptr, 16));
            i += 2;
        } else {
            out += uri[i];
        }
    }
    return out;
}

// The counts a glTF file declares against the project's limits, from its JSON alone, before any buffer is read: the
// arrays of nodes, meshes, materials, images and buffers (maxNodes) and the vertices of every primitive (maxVertices,
// from the `count` of the POSITION accessor it names).
Result<void> check_gltf_limits(const Json& doc, const ImportLimits& limits, const std::string& file) {
    for (const char* key : {"nodes", "meshes", "materials", "images", "buffers"})
        if (doc.contains(key) && doc[key].is_array())
            if (auto fit = check_import_limit(limits, ImportLimit::Nodes, doc[key].size(), file,
                                              std::format("{} {}", doc[key].size(), key));
                !fit.ok())
                return fit;
    if (!doc.contains("meshes") || !doc["meshes"].is_array() || !doc.contains("accessors") ||
        !doc["accessors"].is_array())
        return {};
    const Json& accessors = doc["accessors"];
    std::uint64_t vertices = 0;
    for (const Json& mesh : doc["meshes"]) {
        if (!mesh.is_object() || !mesh.contains("primitives") || !mesh["primitives"].is_array()) continue;
        for (const Json& prim : mesh["primitives"]) {
            if (!prim.is_object() || !prim.contains("attributes") || !prim["attributes"].is_object()) continue;
            const Json& attrs = prim["attributes"];
            if (!attrs.contains("POSITION") || !attrs["POSITION"].is_number_unsigned()) continue;
            const std::uint64_t index = attrs["POSITION"].get<std::uint64_t>();
            if (index >= accessors.size() || !accessors[index].is_object() || !accessors[index].contains("count") ||
                !accessors[index]["count"].is_number_unsigned())
                continue;
            const std::uint64_t count = accessors[index]["count"].get<std::uint64_t>();
            vertices = count > UINT64_MAX - vertices ? UINT64_MAX : vertices + count;
            if (auto fit = check_import_limit(limits, ImportLimit::Vertices, vertices, file,
                                              std::format("{} vertices", vertices));
                !fit.ok())
                return fit;
        }
    }
    return {};
}

// The file checked for faults (assets.validate_model): the errors and warnings join the warnings, all findings go to
// `details`. The buffers come from the files the import is about to write, so a model with a missing .bin never gets here.
void validate_import(const ImportRequest& request, ImportOutput& out) {
    GltfValidateOptions vopts;
    vopts.limits = request.limits;
    vopts.budgets = request.skinBudgets;
    const std::string dir = fs::parent(out.files[0].path);
    vopts.readSidecar = [&](const std::string& uri, std::string&) -> const std::vector<std::uint8_t>* {
        const std::string want = dir + "/" + fs::normalize(uri);
        for (std::size_t i = 1; i < out.files.size(); ++i)
            if (out.files[i].path == want) return &out.files[i].bytes;  // no copy: out.files stays as it is
        return nullptr;
    };
    const GltfValidateReport report = validate_gltf(out.files[0].bytes, request.dest, vopts);
    for (const GltfFinding& f : report.findings)
        if (f.severity != "info")
            out.warnings.push_back("assets.validate_model " + f.code + " (" + f.severity + "): " + f.message +
                                   " Fix: " + f.hint);
    if (!report.findings.empty()) out.details["validate"] = gltf_validate_json(report);
}

// A .gltf (or .glb) with the .bin buffers and images it refers to, which sit next to it (or in subfolders) and are copied along.
Result<ImportOutput> import_gltf_text(const ImportRequest& request, std::vector<std::uint8_t> bytes,
                                      const std::string& jsonText) {
    const std::string file = fs::path_to_utf8(request.source.filename());
    auto doc = parse_json(jsonText, file);
    if (!doc.ok())
        return make_error("'" + file + "' is not valid JSON: " + doc.error().message,
                          "A .gltf is a JSON file; for a binary model use a .glb.");
    if (!doc->is_object() || !doc->contains("asset"))
        return make_error("'" + file + "' is not a glTF file (it has no \"asset\" section).",
                          "Export the model as glTF 2.0 (.gltf or .glb) from your 3D tool.");
    if (auto fit = check_gltf_limits(*doc, request.limits, file); !fit.ok()) return fit.error();
    ImportOutput out;
    out.files.push_back({request.dest, std::move(bytes)});
    const stdfs::path from = request.source.parent_path();
    const std::string toDir = fs::parent(request.dest);
    std::set<std::string> seen;
    int buffers = 0, images = 0;
    for (const char* key : {"buffers", "images"}) {
        if (!doc->contains(key) || !(*doc)[key].is_array()) continue;
        for (const Json& item : (*doc)[key]) {
            if (!item.is_object() || !item.contains("uri") || !item["uri"].is_string()) continue;
            const std::string raw = item["uri"].get<std::string>();
            if (starts_with(raw, "data:")) continue;
            const std::string uri = uri_decode(raw);
            const bool buffer = std::string(key) == "buffers";
            if (uri.find("://") != std::string::npos || fs::normalize(uri).empty() ||
                fs::path_from_utf8(uri).is_absolute() || starts_with(uri, "/"))
                return make_error("'" + file + "' refers to '" + raw + "', which is not a file next to the model.",
                                  "Put the file in the folder of the .gltf (or a subfolder) and make the uri relative, "
                                  "e.g. \"textures/wood.png\".");
            const std::string norm = fs::normalize(uri);
            // `norm` is UTF-8 text: the host path is built from it (never `from / norm`, which reads it in the ANSI code page on Windows).
            const stdfs::path sidePath = fs::os_path(from / fs::path_from_utf8(norm));
            std::error_code ec;
            if (!stdfs::is_regular_file(sidePath, ec)) {
                if (buffer)
                    return make_error("'" + file + "' needs the buffer '" + raw + "', which is not next to it.",
                                      "Copy the .bin file next to the .gltf and import again.");
                out.warnings.push_back("The texture '" + raw +
                                       "' is not next to the model, so it was not imported: the model will show the "
                                       "missing-texture checker.");
                continue;
            }
            if (!seen.insert(norm).second) continue;
            if (const auto sideSize = stdfs::file_size(sidePath, ec); !ec)
                if (auto fit = check_import_limit(request.limits, ImportLimit::FileBytes, sideSize, raw); !fit.ok())
                    return fit.error();
            auto side = read_bytes(sidePath);
            if (!side.ok()) return side.error();
            out.files.push_back({toDir + "/" + norm, std::move(*side)});
            ++(buffer ? buffers : images);
        }
    }
    out.details = Json::object({{"buffers", buffers}, {"images", images}});
    return out;
}

Result<ImportOutput> import_gltf(const ImportRequest& request) {
    auto bytes = read_bytes(request.source);
    if (!bytes.ok()) return bytes.error();
    std::string text(reinterpret_cast<const char*>(bytes->data()), bytes->size());
    return import_gltf_text(request, std::move(*bytes), text);
}

Result<ImportOutput> import_glb(const ImportRequest& request) {
    auto bytes = read_bytes(request.source);
    if (!bytes.ok()) return bytes.error();
    auto json = glb_json(*bytes, fs::path_to_utf8(request.source.filename()));
    if (!json.ok()) return json.error();
    // A VRM character under the name .glb gets what a .vrm gets.
    if (json->find("VRM") != std::string::npos)
        if (auto doc = parse_json(*json); doc.ok() && doc->is_object())
            if (auto e = doc->find("extensions");
                e != doc->end() && e->is_object() && (e->contains("VRMC_vrm") || e->contains("VRM")))
                return import_vrm_bytes(*bytes, request);
    return import_gltf_text(request, std::move(*bytes), *json);
}

// The layers of a PSD as an image document (documentPath) with one PNG per layer in <name>.layers/. files[0] stays the PNG the file
// always imported to (its merged image, which the document's bake replaces with the same picture drawn from the layers).
void psd_layer_json(const imgedit::PsdLayer& l, const std::string& layersDir, std::set<std::string>& usedNames,
                    std::set<std::string>& usedFiles, std::vector<OutFile>& files, Json& out,
                    std::vector<std::string>& warnings, bool bottom) {
    std::string name = l.name;
    for (int n = 2; usedNames.count(to_lower(name)); ++n) name = l.name + " " + std::to_string(n);
    usedNames.insert(to_lower(name));
    Json j = Json::object({{"kind", l.isGroup ? "group" : "pixels"}, {"name", name}});
    if (l.isGroup) {
        Json kids = Json::array();
        bool first = true;
        for (const imgedit::PsdLayer& c : l.children) {
            psd_layer_json(c, layersDir, usedNames, usedFiles, files, kids, warnings, first);
            if (kids.size() > 0) first = false;
        }
        if (kids.empty()) {
            warnings.push_back("Group '" + name + "' has no layers with pixels and was left out.");
            return;
        }
        j["layers"] = kids;
    } else {
        std::string base = safe_file_name(name, "layer"), file = base;
        for (int n = 2; usedFiles.count(to_lower(file)); ++n) file = base + "-" + std::to_string(n);
        usedFiles.insert(to_lower(file));
        const std::string path = layersDir + file + ".png";
        files.push_back({path, encode_png(l.pixels)});
        j["source"] = path;
        if (l.x) j["x"] = l.x;
        if (l.y) j["y"] = l.y;
    }
    if (l.opacity < 0.9999f) j["opacity"] = std::round(double(l.opacity) * 10000.0) / 10000.0;
    if (!l.visible) j["visible"] = false;
    if (l.blend != "normal") j["blend"] = l.blend;
    if (l.clip) {
        if (bottom)
            warnings.push_back(
                "Layer '" + name +
                "' was clipped to a layer below it that is not in the same group; it was imported unclipped.");
        else
            j["clip"] = true;
    }
    out.push_back(std::move(j));
}

Result<ImportOutput> import_psd(const ImportRequest& request) {
    auto bytes = read_bytes(request.source);
    if (!bytes.ok()) return bytes.error();
    const std::string file = fs::path_to_utf8(request.source.filename());
    if (bytes->size() < 4 || std::string_view(reinterpret_cast<const char*>(bytes->data()), 4) != "8BPS")
        return make_error("'" + file + "' is not a Photoshop (.psd) file.",
                          "Large documents (.psb) are not supported: flatten and save a PNG.");
    auto merged = decode_image(bytes->data(), bytes->size(), request.limits, file);
    if (!merged.ok() && is_import_limit_error(merged.error())) return merged.error();
    auto layered = imgedit::read_psd_layers(*bytes, file, request.limits);
    if (!layered.ok() && is_import_limit_error(layered.error())) return layered.error();
    ImportOutput out;
    if (layered.ok() && !layered->layers.empty()) {
        const imgedit::PsdDocument& psd = *layered;
        const std::string stem = request.dest.substr(0, request.dest.size() - fs::extension(request.dest).size());
        const std::string layersDir = stem + ".layers/";
        std::set<std::string> names, files;
        std::vector<OutFile> layerFiles;
        Json layers = Json::array();
        std::vector<std::string> warnings = psd.warnings;
        bool first = true;
        for (const imgedit::PsdLayer& l : psd.layers) {
            psd_layer_json(l, layersDir, names, files, layerFiles, layers, warnings, first);
            if (layers.size() > 0) first = false;
        }
        if (!layers.empty()) {
            Image placeholder;
            if (merged.ok() && merged->width == psd.width && merged->height == psd.height) {
                placeholder = std::move(*merged);
            } else {
                placeholder.width = psd.width;
                placeholder.height = psd.height;
                placeholder.rgba.assign(std::size_t(psd.width) * psd.height * 4, 0);
            }
            out.files.push_back({request.dest, encode_png(placeholder)});
            for (OutFile& f : layerFiles) out.files.push_back(std::move(f));
            out.documentPath = stem + ".image.json";
            out.document = Json::object({{"width", psd.width},
                                         {"height", psd.height},
                                         {"description", "Imported from " + file + "."},
                                         {"layers", layers}});
            out.details = Json::object({{"width", psd.width},
                                        {"height", psd.height},
                                        {"layers", out.files.size() - 1},
                                        {"document", out.documentPath}});
            out.warnings = warnings;
            out.nextSteps.push_back(
                "The layers are an image document: image.info {\"path\":\"" + out.documentPath +
                "\"} lists them, image.layer.set / image.edit / image.paint change them, and the PNG at \"" +
                request.dest + "\" is baked from it (a Sprite can use that PNG).");
            return out;
        }
    }
    if (!merged.ok())
        return make_error(
            "Cannot read the merged image of '" + file + "': " + merged.error().message,
            "Only 8 and 16 bit RGB PSDs are read, from their saved merged image. In Photoshop turn on "
            "Edit > Preferences > File Handling > Maximize PSD and PSB File Compatibility and save again, convert the "
            "mode to RGB, or export a PNG (File > Export > Quick Export as PNG).");
    out.files.push_back({request.dest, encode_png(*merged)});
    out.details = Json::object({{"width", merged->width}, {"height", merged->height}, {"layersFlattened", true}});
    if (!layered.ok())
        out.warnings.push_back(layered.error().message + " " +
                               layered.error().hint);  // already one sentence, with how to fix it
    else
        out.warnings.push_back("The file has no layers, so the PNG is its merged image.");
    return out;
}

// A glTF uri resolved against the model's folder, relative to the project root.
struct ModelUri {
    std::string path;               // project-relative, normalized; "" when it climbs out
    int climbs = 0;                 // '..' segments left over above the project root
    int depth = 0;                  // folder levels of the model (how many '..' reach the root)
    std::vector<std::string> rest;  // the segments that follow the last '..'
};

ModelUri resolve_model_uri(const std::string& modelDir, const std::string& uri) {
    ModelUri r;
    std::vector<std::string> stack = split(modelDir, '/');
    r.depth = static_cast<int>(stack.size());
    std::string norm = uri;
    std::replace(norm.begin(), norm.end(), '\\', '/');
    for (const std::string& part : split(norm, '/')) {
        if (part == ".") continue;
        if (part == "..") {
            if (stack.empty())
                ++r.climbs;
            else
                stack.pop_back();
            r.rest.clear();
            continue;
        }
        stack.push_back(part);
        r.rest.push_back(part);
    }
    if (r.climbs == 0) r.path = join(stack, "/");
    return r;
}

std::string encode_uri_path(const std::string& p) {
    std::string out;
    for (char c : p) {
        if (c == ' ')
            out += "%20";
        else if (c == '%')
            out += "%25";
        else if (c == '#')
            out += "%23";
        else if (c == '?')
            out += "%3F";
        else
            out += c;
    }
    return out;
}

// "Did you mean 'x'? " (with the trailing space), a short list of same-named files, or "": the uri that would work
// from the model's folder.
std::string suggest_model_uri(const stdfs::path& root, const std::string& modelDir, const ModelUri& res,
                              const std::string& fileName) {
    std::error_code ec;
    auto uri_to = [&](const std::string& target) {
        return encode_uri_path(stdfs::relative(root / target, root / modelDir, ec).generic_string());
    };
    // (a) Too many leading '..': read what follows them from the project root.
    if (res.climbs > 0 && !res.rest.empty()) {
        const std::string fromRoot = join(res.rest, "/");
        if (stdfs::is_regular_file(root / fromRoot, ec))
            return "Did you mean '" + uri_to(fromRoot) + "' (" + fromRoot + ")? ";
    }
    // (b) The same file name elsewhere under assets/.
    if (fileName.empty()) return "";
    std::vector<std::string> found;
    const std::string lower = to_lower(fileName);
    for (stdfs::recursive_directory_iterator it(root / "assets", stdfs::directory_options::skip_permission_denied, ec),
         end;
         !ec && it != end; it.increment(ec))
        if (it->is_regular_file(ec) && to_lower(fs::path_to_utf8(it->path().filename())) == lower)
            found.push_back(fs::path_to_utf8(stdfs::relative(it->path(), root, ec)));
    if (found.empty()) return "";
    const std::string wanted = res.path.empty() ? join(res.rest, "/") : res.path;
    std::sort(found.begin(), found.end(), [&](const std::string& x, const std::string& y) {
        const auto dx = edit_distance(x, wanted), dy = edit_distance(y, wanted);
        return dx != dy ? dx < dy : x < y;
    });
    if (found.size() == 1) return "Did you mean '" + uri_to(found[0]) + "' (" + found[0] + ")? ";
    std::string out = "Files with that name: ";
    for (std::size_t n = 0; n < found.size() && n < 3; ++n) out += (n ? ", '" : "'") + uri_to(found[n]) + "'";
    return out + (found.size() > 3 ? ", ..." : "") + ". ";
}

// Validate: every file (texture or buffer) a glTF/glb under assets/ refers to must exist next to it.
void check_model_files_impl(const std::string& projectDir, std::vector<ValidationIssue>& errors) {
    const stdfs::path root = stdfs::path(projectDir);
    std::error_code ec;
    if (!stdfs::is_directory(root / "assets", ec)) return;
    std::vector<stdfs::path> models;
    for (stdfs::recursive_directory_iterator it(root / "assets", stdfs::directory_options::skip_permission_denied, ec),
         end;
         !ec && it != end; it.increment(ec)) {
        const std::string ext = to_lower(it->path().extension().string());
        if ((ext == ".gltf" || ext == ".glb") && it->is_regular_file(ec)) models.push_back(it->path());
    }
    std::sort(models.begin(), models.end());
    for (const stdfs::path& model : models) {
        const std::string rel = stdfs::relative(model, root, ec).generic_string();
        auto bytes = read_bytes(model);
        if (!bytes.ok()) continue;
        std::string text(reinterpret_cast<const char*>(bytes->data()), bytes->size());
        if (to_lower(model.extension().string()) == ".glb") {
            auto chunk = glb_json(*bytes, rel);
            if (!chunk.ok()) continue;
            text = std::move(*chunk);
        }
        auto doc = parse_json(text, rel);
        if (!doc.ok() || !doc->is_object()) continue;
        for (const char* key : {"images", "buffers"}) {
            if (!doc->contains(key) || !(*doc)[key].is_array()) continue;
            int index = 0;
            for (const Json& item : (*doc)[key]) {
                const int i = index++;
                if (!item.is_object() || !item.contains("uri") || !item["uri"].is_string()) continue;
                const std::string raw = item["uri"].get<std::string>();
                if (starts_with(raw, "data:") || raw.find("://") != std::string::npos) continue;
                const bool image = std::string(key) == "images";
                const std::string where = fs::parent(rel);
                const ModelUri res = resolve_model_uri(where, uri_decode(raw));
                if (res.climbs == 0 && !res.path.empty() && stdfs::is_regular_file(root / res.path, ec)) continue;
                const std::string what = image ? "texture" : "buffer";
                const std::string folder = where.empty() ? "the project folder" : "'" + where + "/'";
                std::string message;
                if (res.climbs > 0) {
                    message = "This model refers to the " + what + " '" + raw +
                              "', which climbs out of the project folder: " + std::to_string(res.climbs + res.depth) +
                              " '..' from " + folder + " reach " + std::to_string(res.climbs) + " level" +
                              (res.climbs == 1 ? "" : "s") + " above the project.";
                } else {
                    message = "This model refers to the " + what + " '" + raw + "', and '" + res.path +
                              "' does not exist: it draws untextured or fails to load.";
                }
                const std::string suggestion = suggest_model_uri(
                    root, where, res, fs::path_to_utf8(stdfs::path(fs::path_from_utf8(uri_decode(raw))).filename()));
                const std::string hint = suggestion + "Copy the file there (assets.import of the model copies the "
                                                      "files its uris point at), or edit the uri in the model.";
                errors.push_back({rel, std::string("/") + key + "/" + std::to_string(i) + "/uri", message, hint});
            }
        }
    }
}

const std::map<std::string, Route>& routes() {
    static const std::map<std::string, Route> r = {{".aseprite", {"aseprite", ".png", import_aseprite}},
                                                   {".ase", {"aseprite", ".png", import_aseprite}},
                                                   {".psd", {"psd", ".png", import_psd}},
                                                   {".gif", {"gif", ".png", import_gif}},
                                                   {".vox", {"vox", ".voxel.json", import_vox}},
                                                   {".obj", {"obj", ".gltf", import_obj}},
                                                   {".fbx", {"fbx", ".glb", import_fbx}},
                                                   {".abc", {"abc", ".fageo", import_abc}},
                                                   {".usd", {"usd", ".glb", import_usd}},
                                                   {".usda", {"usd", ".glb", import_usd}},
                                                   {".usdc", {"usd", ".glb", import_usd}},
                                                   {".usdz", {"usd", ".glb", import_usd}},
                                                   {".gltf", {"gltf", ".gltf", import_gltf}},
                                                   {".glb", {"glb", ".glb", import_glb}},
                                                   {".vrm", {"vrm", ".glb", import_vrm}},
                                                   {".pmx", {"pmx", ".glb", import_pmx}},
                                                   {".pmd", {"pmd", ".glb", import_pmd}},
                                                   {".vmd", {"vmd", ".anim.json", import_vmd}},
                                                   {".png", {"copy", ".png", import_copy}},
                                                   {".jpg", {"copy", ".jpg", import_copy}},
                                                   {".jpeg", {"copy", ".jpeg", import_copy}},
                                                   {".tga", {"copy", ".tga", import_copy}},
                                                   {".bmp", {"copy", ".bmp", import_copy}},
                                                   {".wav", {"copy", ".wav", import_copy}},
                                                   {".ogg", {"copy", ".ogg", import_copy}},
                                                   {".mp3", {"copy", ".mp3", import_copy}},
                                                   {".ttf", {"copy", ".ttf", import_copy}},
                                                   {".otf", {"copy", ".otf", import_copy}},
                                                   {".qoa", {"copy", ".qoa", import_copy}},
                                                   {".cube", {"lut", ".cube", import_lut}},
                                                   {".ies", {"ies", ".ies", import_ies}},
                                                   {".hdr", {"hdri", ".hdr", import_hdri}},
                                                   {".exr", {"hdri", ".exr", import_exr}},
                                                   {".mpg", {"video", ".mpg", import_video}},
                                                   {".mpeg", {"video", ".mpeg", import_video}},
                                                   {".mp4", {"video", ".mpg", import_video}},
                                                   {".m4v", {"video", ".mpg", import_video}},
                                                   {".mov", {"video", ".mpg", import_video}},
                                                   {".webm", {"video", ".mpg", import_video}},
                                                   {".mkv", {"video", ".mpg", import_video}},
                                                   {".avi", {"video", ".mpg", import_video}}};
    return r;
}

std::string supported_extensions() {
    std::vector<std::string> list;
    for (const auto& [ext, route] : routes()) list.push_back(ext);
    list.push_back(".mid");
    list.push_back(".midi");
    return join(list, ", ");
}

// ---- the command ----------------------------------------------------------------------------------------------

// The options of the formats that hold a scene (.fbx, .abc, USD). Their importers check the values.
void read_scene_options(const Json& a, ImportRequest& request) {
    const auto number = [&](const char* key, double& out) {
        if (!a.contains(key) || a[key].is_null()) return;
        if (!a[key].is_number()) fail("invalid_argument", std::string("`") + key + "` must be a number.");
        out = a[key].get<double>();
    };
    number("scale", request.scale);
    request.scaleGiven = a.contains("scale") && !a["scale"].is_null();
    number("fps", request.fps);
    number("precision", request.precision);
    request.upAxis = arg_string(a, "upAxis", false);
    request.frontAxis = arg_string(a, "frontAxis", false);
    if (a.contains("variants") && !a["variants"].is_null()) {
        if (!a["variants"].is_object())
            fail("invalid_argument", "`variants` is an object: {\"<set name>\": \"<variant>\"}.");
        for (const auto& [set, variant] : a["variants"].items()) {
            if (!variant.is_string())
                fail("invalid_argument", "/variants/" + set + ": the variant is a text (its name).");
            request.variants[set] = variant.get<std::string>();
        }
    }
    if (!a.contains("frames") || a["frames"].is_null()) return;
    const Json& frames = a["frames"];
    std::array<long long, 2> range{0, 0};
    bool ok = frames.is_array() && frames.size() == 2;
    for (std::size_t i = 0; ok && i < 2; ++i) {
        const double v = frames[i].is_number() ? frames[i].get<double>() : 0.5;
        ok = v == std::floor(v) && std::fabs(v) <= 1e9;
        if (ok) range[i] = static_cast<long long>(v);
    }
    if (!ok) fail("invalid_argument", "`frames` is two whole frame numbers: [first, last].");
    request.frames = range;
}

// The `skin` of the call, else the import setting "skin" of the destination (assets.json: its entry, or defaults.model),
// done to the model an import is about to write (skin_optimize.cpp): its bytes, its buffer and details.skin.
void optimize_imported_skin(const std::string& projectDir, const Json& a, const ImportRequest& request,
                            ImportOutput& out) {
    const bool asked = a.contains("skin") && !a["skin"].is_null();
    const std::string main = out.files[0].path;
    const std::string lower = to_lower(main);
    const bool gltf = ends_with(lower, ".gltf");
    if (!gltf && !ends_with(lower, ".glb")) {
        if (asked)
            fail("invalid_argument",
                 "/skin: only a model written as .glb or .gltf has one; this import writes '" + main + "'.",
                 "Leave `skin` out.");
        return;
    }
    SkinOptimize options;
    if (asked) {
        options = skin_optimize_setting("assets.import", a["skin"], "/skin");
    } else {
        ProjectRootGuard root(projectDir);
        const Json settings = assets::import_settings(main);
        if (settings.contains("skin"))
            options =
                skin_optimize_setting("assets.import (the import setting of assets.json)", settings["skin"], "/skin");
    }
    if (!options.any()) return;
    const std::string dir = fs::parent(main);
    const std::string binName = fs::path_to_utf8(fs::path_from_utf8(main).stem()) + ".skin.bin";
    std::set<std::string> buffers;
    const SkinSidecars sidecar = [&](const std::string& uri) -> std::optional<std::vector<std::uint8_t>> {
        const std::string want = dir + "/" + fs::normalize(uri);
        for (std::size_t i = 1; i < out.files.size(); ++i)
            if (out.files[i].path == want) {
                buffers.insert(want);
                return out.files[i].bytes;
            }
        return std::nullopt;
    };
    const std::map<std::string, std::string> inUse =
        options.pruneJoints ? skin_names_in_use(projectDir) : std::map<std::string, std::string>();
    auto done = optimize_skin_file(out.files[0].bytes, main, binName, options, inUse, request.limits, sidecar);
    if (!done.ok()) {
        // A call that asked for it fails; a standing setting must not keep a model out of the project.
        if (asked) fail("failed", done.error().message, done.error().hint);
        out.warnings.push_back("The import setting \"skin\" was not applied: " + done.error().message);
        return;
    }
    out.details["skin"] = done->report;
    if (!done->changed) return;
    out.files[0].bytes = std::move(done->file);
    if (gltf) {
        std::erase_if(out.files, [&](const OutFile& f) { return buffers.contains(f.path); });
        out.files.push_back({dir + "/" + binName, std::move(done->bin)});
    }
}

// optimize_imported_skin, and the faults of the model that is about to be written. A mistake in the standing setting (or
// a project file that cannot be read) is a warning: only a call that asks for `skin` fails for it.
void finish_imported_model(const std::string& projectDir, const Json& a, const ImportRequest& request,
                           ImportOutput& out) {
    if (out.files.empty() || out.files[0].staged) return;
    try {
        optimize_imported_skin(projectDir, a, request, out);
    } catch (const CommandError& e) {
        if (a.contains("skin") && !a["skin"].is_null()) throw;
        out.warnings.push_back("The import setting \"skin\" was not applied: " + std::string(e.what()) + " " + e.hint);
    }
    const std::string lower = to_lower(out.files[0].path);
    if (ends_with(lower, ".glb") || ends_with(lower, ".gltf")) validate_import(request, out);
}

Json import_asset(const std::string& projectDir, const Json& a) {
    const std::string sourceArg = arg_string(a, "source", true);
    const ImportLimits limits = project_import_limits(projectDir);
    const stdfs::path source = resolve_source(projectDir, sourceArg, limits);
    const std::string ext = to_lower(source.extension().string());
    // A MIDI file becomes a song document (the same as music.import_midi, which has the options).
    if (ext == ".mid" || ext == ".midi") {
        Json args = Json::object();
        for (const char* key : {"overwrite", "license", "author", "sourceUrl", "quantize", "soundfont", "loop"})
            if (a.contains(key)) args[key] = a[key];
        const std::string dest = arg_string(a, "path", false);
        Json result = music::import_midi_file(projectDir, source, replace_all(sourceArg, "\\", "/"), args, dest);
        result["importer"] = "midi";
        return result;
    }
    const auto route = routes().find(ext);
    if (route == routes().end()) {
        std::string hint = "Supported: " + supported_extensions() + ".";
        if (ext == ".blend")
            hint = "Export the model from Blender as glTF (File > Export > glTF 2.0) and import that. " + hint;
        else if (ext == ".svg")
            hint = "Rasterize it with assets.rasterize_svg {\"source\": <the .svg in the project>, \"path\": "
                   "\"assets/<name>.png\"} (copy the file into the project first). " +
                   hint;
        else if (ext == ".webp" || ext == ".psb")
            hint = "Convert it to PNG first. " + hint;
        else if (ext == ".flv" || ext == ".wmv")
            hint = "Convert it to .mp4 with ffmpeg first (factoria setup ffmpeg). " + hint;
        else if (ext == ".flac" || ext == ".m4a" || ext == ".aac")
            hint = "Convert it to OGG or WAV first. " + hint;
        fail("invalid_argument", "assets.import cannot read '" + ext + "' files.", hint);
    }
    ImportRequest request;
    request.source = source;
    request.limits = limits;
    request.skinBudgets = project_skin_budgets(projectDir);
    const std::string pathArg = arg_string(a, "path", false);
    request.dest = plan_destination(pathArg, source, route->second);
    // Refused before the importer (ffmpeg, a converter) runs: managed folders, links out.
    request.destFile = project_write_file(projectDir, request.dest);
    request.explicitDest = !pathArg.empty() && !ends_with(pathArg, "/") && !ends_with(pathArg, "\\");
    read_scene_options(a, request);
    request.model = arg_string(a, "model", false);
    request.projectDir = projectDir;
    request.columns = int(tooling_detail::arg_int(a, "columns", 0));
    request.flat = arg_bool(a, "flat", false);
    request.clipName = arg_string(a, "name", false);
    request.timing = arg_string(a, "timing", false);
    if (!request.model.empty() && ext != ".vmd")
        fail("invalid_argument", "/model: only a .vmd file moves a model; '" + ext + "' files do not.",
             "Leave `model` out.");
    request.layer = arg_string(a, "layer", false);
    if (!request.layer.empty() && ext != ".exr")
        fail("invalid_argument", "/layer: only an .exr file holds layers; '" + ext + "' files do not.",
             "Leave `layer` out.");
    if (a.contains("skip") && a["skip"].is_array())
        for (const Json& part : a["skip"])
            if (part.is_string()) request.skip.push_back(part.get<std::string>());
    const bool overwrite = arg_bool(a, "overwrite", false);
    auto exists = [&](const std::string& rel) {
        std::error_code ec;
        return stdfs::exists(project_file(projectDir, rel), ec);
    };
    if (ext == ".abc" && !overwrite) request.taken = exists;
    // (Which of the two files an .abc becomes is known only once it is read: its importer asks `taken` then.)
    if (!overwrite && (ext != ".abc" || request.explicitDest) && exists(request.dest))
        fail("exists", "'" + request.dest + "' already exists.",
             "Pass overwrite: true to replace it, or choose another `path`.");
    require_usable_manifest(projectDir);

    Result<ImportOutput> done = route->second.run(request);
    if (!done.ok()) fail("failed", done.error().message, done.error().hint);
    ImportOutput& out = *done;
    finish_imported_model(projectDir, a, request, out);

    // The asset itself must not overwrite a file silently. Its textures often share a name with another model's (every
    // Kenney kit has Textures/colormap.png): an identical file is shared, a different one is kept and warned about, so the
    // models already in the project keep their textures. A different buffer (.bin) is a clash: the model cannot load
    // another model's geometry.
    std::vector<std::string> clashes;
    auto same_bytes = [&](const std::string& rel, const std::vector<std::uint8_t>& bytes) {
        auto old = read_bytes(project_file(projectDir, rel));
        return old.ok() && *old == bytes;
    };
    // A stock file is text, which a checkout may turn into CRLF lines: that is still the stock file.
    auto same_text = [&](const std::string& rel, std::vector<std::uint8_t> bytes) {
        auto old = read_bytes(project_file(projectDir, rel));
        if (!old.ok()) return false;
        std::erase(*old, std::uint8_t('\r'));
        std::erase(bytes, std::uint8_t('\r'));
        return *old == bytes;
    };
    std::vector<OutFile> toWrite;
    for (std::size_t i = 0; i < out.files.size(); ++i) {
        OutFile& f = out.files[i];
        if (f.shared && exists(f.path)) {  // the project's copy, edited or not, stays
            if (!same_text(f.path, f.bytes))
                out.warnings.push_back("'" + f.path + "' differs from the stock file and was kept.");
            continue;
        }
        if (!overwrite && exists(f.path)) {
            if (i == 0) {
                clashes.push_back(f.path);
            } else if (same_bytes(f.path, f.bytes)) {
            } else if (to_lower(fs::extension(f.path)) == ".bin" || ends_with(f.path, ".prefab.json") ||
                       !out.documentPath.empty()) {
                clashes.push_back(f.path);
            } else {
                out.warnings.push_back(
                    "'" + f.path +
                    "' already exists and is a DIFFERENT file (another model's?), so it was kept and the "
                    "model will draw with that one. Import this model into its own folder (`path`, e.g. "
                    "\"" +
                    fs::parent(f.path) + "/<pack>/\") or pass overwrite: true to replace it.");
            }
            continue;
        }
        toWrite.push_back(std::move(f));
    }
    if (!clashes.empty())
        fail("exists", "These files already exist: " + join(clashes, ", ") + ".",
             "Pass overwrite: true to replace them, or choose another `path` (the files next to a model follow its "
             "folder).");
    out.files = std::move(toWrite);
    if (!out.documentPath.empty() && !overwrite && exists(out.documentPath))
        fail("exists", "'" + out.documentPath + "' already exists.",
             "Pass overwrite: true to replace it, or choose another `path`.");

    // What the caller passed wins; a file that carries its own source (assets.import of a file another FactorIA project made) fills in
    // the rest, then the import's own defaults (origin imported, today, where it came from) fill in what is still missing.
    const std::string sourceUrl = arg_string(a, "sourceUrl", false);
    const std::string localSource = replace_all(sourceArg, "\\", "/");
    Json explicitFields = Json::object();
    if (!sourceUrl.empty()) explicitFields["source"] = sourceUrl;
    for (const char* key : {"license", "author"})
        if (const std::string v = arg_string(a, key, false); !v.empty()) explicitFields[key] = v;
    if (a.contains("ai") && a["ai"].is_boolean()) explicitFields["ai"] = a["ai"].get<bool>();
    auto plain_provenance = [&] {
        Json p = Json::object({{"origin", "imported"}, {"date", assets::today()}});
        p["source"] = sourceUrl.empty() ? localSource : sourceUrl;
        for (const char* key : {"license", "author", "ai"})
            if (explicitFields.contains(key)) p[key] = explicitFields[key];
        // What the file says about itself fills in the rest; a `license` of the caller replaces its whole licence.
        if (out.provenance.is_object())
            for (auto it = out.provenance.begin(); it != out.provenance.end(); ++it) {
                const bool licence = it.key() == "license" || it.key() == "licenseId" || it.key() == "attribution";
                if (!p.contains(it.key()) && !(licence && explicitFields.contains("license"))) p[it.key()] = it.value();
            }
        return p;
    };
    std::vector<Json> provenances;  // one per file of out.files: each file may carry a source of its own
    Json embeddedSources = Json::array();
    for (const OutFile& f : out.files) {
        if (source_format_for(f.path) == SourceFormat::None) {
            provenances.push_back(plain_provenance());
            continue;
        }
        SourceFromFile sf = provenance_from_file(f.path, f.bytes, explicitFields);
        if (!sf.warning.empty()) out.warnings.push_back("'" + f.path + "': " + sf.warning);
        if (!sf.carried) {
            provenances.push_back(plain_provenance());
            continue;
        }
        Json p = std::move(sf.provenance);
        if (!p.contains("origin")) p["origin"] = "imported";
        if (!p.contains("date")) p["date"] = assets::today();
        if (!p.contains("source")) p["source"] = localSource;
        Json info = Json::object({{"path", f.path}, {"fields", sf.fromFile}});
        if (sf.claimed.is_object()) info["claimed"] = sf.claimed;
        if (sf.recipeLeftOut)
            info["recipe"] =
                "carried by the file and not recorded: its paths and inputs belong to the project that made it";
        embeddedSources.push_back(std::move(info));
        provenances.push_back(std::move(p));
    }
    const Json provenance = provenances.empty() ? plain_provenance() : provenances.front();

    const std::string mainPath = out.files.empty() ? request.dest : out.files.front().path;
    Json written = Json::array();
    for (const OutFile& f : out.files) {
        const stdfs::path target = project_write_file(projectDir, f.path);
        std::uint64_t size = f.bytes.size();
        std::string err;
        if (f.staged) {  // the importer wrote it next to where it goes
            size = f.staged->bytes;
            std::error_code ec;
            fs::replace_file(fs::os_path(f.staged->path), fs::os_path(target), ec);
            if (ec)
                fail("failed", "Cannot replace '" + f.path + "': " + ec.message(),
                     "Is it a folder, read-only, or open in another program? The file there was left as it was.");
        } else if (!tooling_detail::write_file(
                       target, std::string_view(reinterpret_cast<const char*>(f.bytes.data()), f.bytes.size()), &err)) {
            fail("failed", err);
        }
        written.push_back(
            Json::object({{"path", f.path}, {"bytes", size}, {"kind", assets::kind_name(assets::kind_of(f.path))}}));
    }
    {
        ProjectRootGuard root(projectDir);
        for (std::size_t i = 0; i < out.files.size(); ++i) {
            if (out.files[i].shared) continue;  // the engine's own file, not an asset of this import
            auto r = assets::update_entry(out.files[i].path, [&](Json& e) {
                // Importing a file again keeps what it is for (the style role of its old record).
                Json role;
                if (e.contains("provenance") && e["provenance"].is_object() && e["provenance"].contains("role"))
                    role = e["provenance"]["role"];
                e["provenance"] = provenances[i];
                if (!role.is_null()) e["provenance"]["role"] = role;
                if (i == 0 && !out.sheet.is_null()) e["sheet"] = out.sheet;
                if (i == 0 && a.contains("skin") && a["skin"].is_object()) {
                    if (!e.contains("import") || !e["import"].is_object()) e["import"] = Json::object();
                    e["import"]["skin"] = a["skin"];
                }
            });
            if (!r.ok())
                fail("failed", "The files were written, but assets.json was not updated: " + r.error().message,
                     r.error().hint);
        }
    }

    if (!out.documentPath.empty()) {
        auto saved = save_image_document(projectDir, out.documentPath, out.document, true);
        if (!saved.ok())
            fail("failed",
                 "The layers were written, but the image document could not be saved: " + saved.error().message,
                 saved.error().hint);
        written.push_back(Json::object({{"path", out.documentPath}, {"kind", "image document"}}));
        for (const std::string& w : saved->warnings) out.warnings.push_back(w);
        if (out.sheet.is_null() && saved->sheet.is_object()) {
            // An animated document bakes a sprite sheet: report it and how to play it, like an importer that makes a sheet.
            out.sheet = saved->sheet;
            if (out.nextSteps.empty()) out.nextSteps = default_next_steps(request.dest);
            for (const std::string& step : sheet_next_steps(request.dest, out.sheet, 10)) out.nextSteps.push_back(step);
        }
    }

    // M129.2: the cluster file of a dense model, and the report of why there is none.
    if (!out.files.empty()) report_imported_clusters(projectDir, out.files[0].path, out.details, out.warnings);

    Json result = Json::object({{"importer", route->second.importer},
                                {"path", out.files.empty() || ext != ".abc" ? request.dest : mainPath},
                                {"written", written},
                                {"provenance", provenance}});
    if (!embeddedSources.empty()) result["embeddedSource"] = embeddedSources;
    if (!out.sheet.is_null()) result["sheet"] = out.sheet;
    if (out.details.is_object() && !out.details.empty()) result["details"] = out.details;
    if (!out.warnings.empty()) result["warnings"] = out.warnings;
    std::vector<std::string> steps =
        out.nextSteps.empty() ? default_next_steps(result["path"].get<std::string>()) : out.nextSteps;
    steps.push_back(a.contains("license") || provenance.contains("license") || provenance.contains("licenseId")
                        ? "Credits: the license and author are in assets.json (provenance)."
                        : "Record the license: pass `license` (and `author`) when you import a file "
                          "you did not make, e.g. \"CC0\" or \"CC-BY 4.0\"; "
                          "the credits and store disclosures read assets.json.");
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

namespace assets_detail {

// The JSON chunk of a binary glTF (.glb), or an error that says what is wrong with the file.
Result<std::string> glb_json(const std::vector<std::uint8_t>& b, const std::string& file) {
    auto u32 = [&](std::size_t at) {
        return std::uint32_t(b[at]) | (std::uint32_t(b[at + 1]) << 8) | (std::uint32_t(b[at + 2]) << 16) |
               (std::uint32_t(b[at + 3]) << 24);
    };
    if (b.size() < 20 || std::string_view(reinterpret_cast<const char*>(b.data()), 4) != "glTF")
        return make_error("'" + file + "' is not a binary glTF (.glb) file.",
                          "Export the model as glTF Binary (.glb) or glTF Separate (.gltf).");
    if (u32(16) != 0x4E4F534Au || 20 + std::size_t(u32(12)) > b.size())
        return make_error("'" + file + "' has no readable JSON chunk.", "Export the model again as glTF 2.0.");
    return std::string(reinterpret_cast<const char*>(b.data()) + 20, u32(12));
}

std::vector<std::string> default_next_steps(const std::string& path) {
    if (to_lower(fs::extension(path)) == ".cube")
        return {"Use it: a PostProcess with \"colorGradingEnabled\": true and \"colorGradingLut\": \"" + path +
                "\" (\"colorGradingLutContribution\" blends it in; docs/rendering/RENDERING_POSTPROCESS.md, \"Colour "
                "grading with a LUT\")."};
    if (to_lower(fs::extension(path)) == ".ies")
        return {"Use it: a Light (point or spot) with \"ies\": \"" + path +
                "\". The table is divided by its peak, so \"intensity\" stays the brightness; the profile's nadir "
                "points along the "
                "light's forward direction (docs/rendering/RENDERING_LIGHTING.md, \"IES profiles\")."};
    switch (assets::kind_of(path)) {
        case assets::AssetKind::Texture:
            return {"Draw it: a Sprite with \"texture\": \"" + path +
                    "\" (or a MeshRenderer \"texture\", a Tilemap \"tileset\"). A sheet of several frames needs "
                    "assets.slice_sheet first."};
        case assets::AssetKind::Model: return {"Show it: a MeshRenderer with \"mesh\": \"" + path + "\"."};
        case assets::AssetKind::GeometryCache:
            return {"Play it: a GeometryCache with \"cache\": \"" + path +
                    "\" (docs/assets/ASSETS_GEOMETRY_CACHE.md, "
                    "\"Playing a cache\"); assets.inspect shows what is inside."};
        case assets::AssetKind::Audio:
            return {"Play it: audio.play(\"" + path +
                    "\") in a script, an AudioSource \"clip\", or SceneSettings \"music\"."};
        case assets::AssetKind::Font: return {"Use it: a Text with \"font\": \"" + path + "\"."};
        case assets::AssetKind::Hdri:
            return {"Use it: SceneSettings \"environmentMap\": \"" + path +
                    "\" (it lights the meshes and is the background; \"environmentRotation\", \"environmentIntensity\" "
                    "and \"environmentBackground\" tune it; docs/rendering/RENDERING_LIGHTING.md, \"The environment "
                    "map\")."};
        case assets::AssetKind::Video:
            return {"Show it: a Video component with \"path\": \"" + path +
                    "\" and a \"size\"; entity.video.play() / seek() / on(\"ended\") in a script."};
        default: return {};
    }
}
Json import_asset_file(const std::string& projectDir, const Json& a) { return import_asset(projectDir, a); }
void check_model_files(const std::string& projectDir, std::vector<ValidationIssue>& errors) {
    check_model_files_impl(projectDir, errors);
}
}  // namespace assets_detail

std::vector<AssetImporterInfo> asset_importers() {
    std::vector<AssetImporterInfo> list;
    for (const auto& [ext, route] : routes()) list.push_back({ext, route.importer});
    list.push_back({".mid", "midi"});
    list.push_back({".midi", "midi"});
    std::sort(list.begin(), list.end(),
              [](const AssetImporterInfo& a, const AssetImporterInfo& b) { return a.extension < b.extension; });
    return list;
}

void register_asset_commands(CommandRegistry& registry, const std::string& projectDir) {
    std::set<std::string> already;
    for (const CommandInfo* c : registry.list()) already.insert(c->name);
    CommandInfo info;
    info.name = "assets.import";
    info.category = "assets";
    info.readOnly = false;
    info.summary =
        "Bring a file made elsewhere (Aseprite, PSD, MagicaVoxel, OBJ, FBX, VRM, Alembic, USD, PNG, WAV, glTF, "
        "MP4...) into the "
        "project's assets/ folder and record where it came from.";
    info.description =
        "Copies or converts `source` (an absolute path on this machine, or relative to the project) into "
        "assets/ and writes its provenance (origin imported, source, license, author, ai, date) in "
        "assets.json, so credits and store disclosures can be made later. The importer is chosen by the "
        "extension:\n"
        "- .png .jpg .tga .bmp, .wav .ogg .mp3 .qoa, .ttf .otf: copied as they are (images are checked to "
        "decode).\n"
        "- .gltf and .glb: copied with the .bin buffers and images their uris point at, which must sit next "
        "to the model or below it (a missing buffer is an error, a missing image a warning). An identical "
        "file already there is shared; a DIFFERENT image with the same name is kept and the result warns "
        "(kits ship different Textures/colormap.png files: import each kit into its own folder with `path`, "
        "or pass overwrite), and a DIFFERENT buffer is an `exists` error. project.validate reports a model "
        "whose texture or buffer is missing.\n"
        "A glTF model (also one converted from another format) gets `details.clusters`: the numbers of its cluster "
        "file, or why it has none and the fix (docs/assets/ASSETS_MESH_CLUSTERS.md).\n"
        "\n"
        "Example: {\"source\":\"C:/art/hero.aseprite\",\"license\":\"CC0\",\"author\":\"Ana\"}." FA_COMMAND_DETAILS
        "- .gif: an animated GIF becomes ONE PNG sprite sheet with a `sheet` entry and one clip (its frames in a "
        "grid, the frame delays kept as repeated frames or as the average speed; `name` names the clip, `timing` "
        "\"exact\" or \"average\"; assets.import_gif is the same importer; assets.export_gif goes the other way).\n"
        "- .aseprite .ase: becomes an image document (<name>.image.json, one PNG per layer and changing cel "
        "in <name>.layers/) and the sprite sheet is baked from it: layers (hidden ones kept hidden; groups "
        "are flattened, their visibility and opacity kept), cels (a cel the file links to an earlier frame "
        "is a `link`), frame durations, tags (name, range, direction, repeat count) and blend modes. An "
        "indexed file stays an INDEXED document with its palette when the colors fit (opaque, at most 81); "
        "otherwise the layers are pixels layers and the result says why. Tags become the clips of the baked "
        "sheet's `sheet` entry (frames in a grid, `columns` per row, default ceil(sqrt(cells)); a reverse, "
        "ping-pong or repeated tag gets extra cells so it plays that way), so a SpriteAnimator plays a tag "
        "by clip name. A file with one frame and no tags bakes a plain PNG. Edit the result with image.* "
        "(image.pixel, image.draw, image.edit and image.paint take a `frame`; image.frame.* and image.tag.* "
        "change the animation). Not kept: tilemap layers, reference layers, cel z-indexes, the blend mode of "
        "a group and the 'divide' blend mode (the result warns). Pass flat: true for the old result: ONE PNG "
        "sprite sheet and the `sheet` entry of assets.json (columns, rows, frameWidth, frameHeight, frames "
        "and a clip per tag, fps from the frame durations), no document and no layers; hidden layers are "
        "left out, blend modes other than normal are drawn as normal and ping-pong or reverse tags become "
        "forward clips (the result says so). The result lists the Sprite and SpriteAnimator settings that "
        "play the sheet.\n"
        "- .vox: a MagicaVoxel model becomes a voxel document (<name>.voxel.json): the palette (the file's, or "
        "MagicaVoxel's default), the models placed by the scene's transforms (all 48 turns and mirrors of the "
        "`_r` byte) in one grid, layers (hidden ones stay hidden), animation keyframes as frames and the "
        "materials' metal, rough and emit. MagicaVoxel's Z-up becomes the engine's Y-up without mirroring; "
        "hidden objects are left out and the result warns. Versions 150 and 200 are read.\n"
        "- .psd: the layers become an image document (<name>.image.json, one PNG per layer in "
        "<name>.layers/; names, opacity, visibility, blend modes, clipping, groups and layer masks are kept) "
        "and the PNG is baked from it; a file whose layers cannot be read imports its merged image as a PNG "
        "with a warning.\n"
        "- .obj (with its .mtl and textures): becomes a .gltf with an embedded buffer and the textures next "
        "to it; polygons are triangulated, objects/groups/materials become separate meshes, missing normals "
        "give flat shading, and the result has the bounds so you can scale it.\n"
        "- .fbx (binary or ASCII 7.x): read by FactorIA itself into one .glb (meshes, materials and textures, "
        "skeletons, blend shapes, animation), its textures next to it and, when it has cameras or lights, a "
        "<name>.prefab.json that places them. `scale`, `upAxis`, `frontAxis` and `skip` adjust it; the result's "
        "`details` count what came in and `warnings` say what did not.\n"
        "- .vrm (0.x and 1.0, and a .glb with those extensions): a character as a .glb facing +Z with no turns in "
        "its rest pose (so clips of other humanoids play on it), its humanoid bones tagged for anim3d.retarget, "
        "each expression one named morph target, its pictures, toon materials and a <name>.prefab.json with "
        "Animator, Face and SpringBones. The licence the file states goes into assets.json. `details` count what "
        "came in and `warnings` say what did not (docs/assets/ASSETS_CHARACTERS.md, \"VRM\").\n"
        "- .pmx (2.0 and 2.1) and .pmd (1.0): a MikuMikuDance model as a .glb facing +Z at its own rest pose, "
        "its morphs as morph targets, humanoid bones tagged for anim3d.retarget, toon materials, the pictures of "
        "its folder and a <name>.prefab.json. `scale` is in metres per unit (default 0.08). The licence is "
        "recorded as undetermined: the format states none (docs/assets/ASSETS_CHARACTERS.md, \"MMD\").\n"
        "- .vmd: a MikuMikuDance motion. For a model give `model`, the .glb imported from its .pmx or .pmd: the "
        "motion is evaluated on its bones (appended transforms, IK with its limits and switches, bone morphs) and "
        "baked to a factoria.anim3d/1 clip at 30 fps for Animator.clips, to 0.05 degrees and 0.5 mm. A camera "
        "motion becomes a 2D clip and a prefab with a camera. Light and shadow keys are not imported "
        "(docs/assets/ASSETS_CHARACTERS.md, \"MMD\").\n"
        "- .abc: an Alembic file in its Ogawa container (HDF5 files are refused), read by the engine's own "
        "reader. When no mesh deforms it becomes a .glb (meshes, hierarchy and a clip of the animated "
        "transforms); when a mesh deforms, changes its faces, appears or vanishes it becomes a .fageo geometry "
        "cache, which a GeometryCache component plays and assets.inspect describes. Transforms, polygon and "
        "subdivision meshes (the cage), normals, uvs, one vertex colour set, velocities, face sets (material "
        "slots) and visibility are read; curves, points, NURBS, cameras and lights are left out with a warning. "
        "Options: `scale`, `upAxis`, `frontAxis`, `frames`, `fps`, `precision` "
        "(docs/assets/ASSETS_GEOMETRY_CACHE.md).\n"
        "- .usd .usda .usdc .usdz: a USD stage (text, binary or package), read and composed by the engine's own "
        "readers (sublayers, references, payloads, inherits, specializes, variant sets; only files inside the "
        "source's folder or the package) into one .glb (meshes, materials from UsdPreviewSurface and their "
        "textures, skeletons, blend shapes, animation), its textures next to it and, when it has cameras or "
        "lights, a <name>.prefab.json that places them. `scale`, `upAxis`, `frontAxis` and `skip` adjust it, "
        "`variants` picks variants; `details` count what came in and list the variant sets, `warnings` say what "
        "did not come in (docs/assets/ASSETS_USD.md).\n"
        "- .cube: a 3D colour lookup table for PostProcess.colorGradingLut, checked and copied to "
        "assets/luts/ (LUT_3D_SIZE 2 to 65, the 0 to 1 domain; a malformed file is an error that names the "
        "line; a 1D table is refused).\n"
        "- .ies: an IES photometric file (LM-63, type C) for Light.ies on a point or spot light, checked and copied to "
        "assets/lights/ (a malformed or unsupported file is an error that names the line; the result has the name, the "
        "angle counts and the peak candela).\n"
        "- .hdr: a Radiance HDR panorama for SceneSettings.environmentMap, checked and copied to assets/hdri/. "
        "Only an equirectangular picture (twice as wide as it is tall) is read: a cube cross, a strip of six "
        "faces or a mirror-ball light probe is refused with the layout named and how to convert it. A picture "
        "wider than 4096 is shrunk for the GPU when it is loaded; one over 8192 x 4096 is refused from its "
        "header. A file that is cut short is an error.\n"
        "- .exr: OpenEXR (scanline or tiled, half, float or uint; none, RLE, ZIPS, ZIP, PIZ or PXR24; B44 and DWA are "
        "refused), checked and copied to assets/hdri/. An equirectangular one is an environment map like a .hdr; any "
        "picture is a texture of linear values. `layer` takes one layer of a file with several.\n"
        "- .mid .midi: becomes a song document (assets/music/<name>.song.json, or `path`): tracks, patterns, "
        "sections from markers, drums as grids (music.import_midi has the options `quantize` and "
        "`soundfont`; docs/MUSIC.md, \"MIDI\").\n"
        "- .mp4 .mov .webm .mkv .avi .m4v: converted to an MPEG-1 video with MP2 audio in an .mpg (the only "
        "video the engine plays, the same on every platform) by ffmpeg, at most 1280 px wide, quality 4, 30 "
        "fps when the frame rate is not one MPEG-1 has. ffmpeg is found through $FACTORIA_FFMPEG, PATH or "
        "the copy `factoria setup ffmpeg` installs; without it the error names that command. A source with "
        "no audio track gives a silent video (the result warns). The result has width, height, fps and "
        "duration and the Video component that plays it. An .mpg or .mpeg is checked to be MPEG-1 and "
        "copied.\n"
        "A PNG, WAV, Ogg Vorbis, glTF or GLB that carries its own source (who made it, its licence, its prompt: "
        "docs/ASSETS.md, \"Embedded source\") is recorded with it: what you pass (`license`, `author`, `ai`, "
        "`sourceUrl`) wins, the file fills in the rest, and the result's `embeddedSource` names the fields it gave; "
        "the "
        "file's licence is what its maker claims, not checked: your `license` replaces it as a whole, and the origin "
        "stays "
        "\"imported\" (the file's claim is shown in `embeddedSource.claimed`); "
        "a source that cannot be read is a warning and the file still imports.\n"
        "Files land in assets/ (models in assets/models/, sounds in assets/audio/, fonts in assets/fonts/, "
        "videos in assets/video/ by default) or at `path`, which must be under assets/. An existing file is "
        "an error unless overwrite is true.";
    info.inputSchema = Json::parse(R"({
      "type":"object","required":["source"],
      "properties":{
        "source":{"type":"string","description":"The file to import: an absolute path on this machine, or a path relative to the project folder. Not a URL: download it first."},
        "path":{"type":"string","description":"Where it lands, under assets/ (a path ending in / is a folder). Default: assets/<name>.<ext>, or assets/models/, assets/audio/, assets/fonts/, assets/video/, assets/luts/, assets/lights/ or assets/anim/ for those kinds. The extension is the importer's output (.png for Aseprite and PSD, .gltf for OBJ, .glb for FBX, VRM, USD, PMX and PMD, .fageo or .glb for Alembic, .mpg for a video, .voxel.json for MagicaVoxel, .anim.json for a .vmd motion)."},
        "license":{"type":"string","description":"License or terms of the file, e.g. \"CC0\", \"CC-BY 4.0\", \"bought from itch.io, single project\". Recorded in assets.json."},
        "author":{"type":"string","description":"Who made it. Recorded in assets.json for the credits."},
        "sourceUrl":{"type":"string","description":"Where the file came from (a page URL). Recorded as the provenance source instead of the local path."},
        "ai":{"type":"boolean","description":"Set true when AI made the content elsewhere (Steam's AI disclosure reads it). Leave out when unknown."},
        "columns":{"type":"integer","minimum":1,"description":"Aseprite only: frames per row of the baked sprite sheet (default ceil(sqrt(frames))); recorded as `sheet.columns` of the document."},
        "flat":{"type":"boolean","default":false,"description":"Aseprite only: skip the image document and write ONE PNG sprite sheet with its `sheet` entry (the layers are flattened, a ping-pong or reverse tag becomes a forward clip)."},
        "name":{"type":"string","description":".gif only: the name of the clip in the sheet entry. Default: the file's name."},
        "layer":{"type":"string","description":".exr only: the layer (\"diffuse\"), part or channel to take from a file that holds several; the file written then holds that picture alone (scanlines, ZIP). Without it the file is copied as it is and the engine reads its own R, G, B or Y."},
        "timing":{"type":"string","enum":["exact","average"],"default":"exact","description":".gif only: exact repeats a frame that shows longer so one fps plays the delays as they were; average keeps every frame once at the average speed."},
        "scale":{"type":"number","exclusiveMinimum":0,"description":"Default 1; 0.08 for .pmx, .pmd and a .vmd camera (metres per unit of the file; a .vmd of a model takes the model's). .fbx and USD: multiplies the file's unit (1 = as the file says, so centimetres become metres). .abc: metres per unit of the file, which does not say it (0.01 for a file in centimetres)."},
        "upAxis":{"type":"string","enum":["x","-x","y","-y","z","-z"],"description":".fbx, .abc and USD: the file's up axis, which becomes +Y. Default: the one an .fbx or a USD stage declares; y for an .abc."},
        "frontAxis":{"type":"string","enum":["x","-x","y","-y","z","-z"],"description":".fbx, .abc and USD: the file's axis a model faces along, which becomes +Z. Default: the one an .fbx declares; for an .abc or a USD stage z, or -y when up is z."},
        "model":{"type":"string","description":".vmd only: the .glb in the project that assets.import wrote for the .pmx or .pmd the motion moves. A .vmd of the camera alone needs none."},
        "skip":{"type":"array","items":{"type":"string","enum":["meshes","materials","skins","blendShapes","animations","cameras","lights"]},"description":".fbx and USD: parts of the file to leave out."},
        "variants":{"type":"object","additionalProperties":{"type":"string"},"description":"USD only: which variant of a variant set to take, {\"<set>\": \"<variant>\"} for every set of that name or {\"/Prim{<set>}\": \"<variant>\"} for one prim. Default: the file's own selection; details.variants lists the sets."},
        "frames":{"type":"array","items":{"type":"integer"},"minItems":2,"maxItems":2,"description":".abc only: [first, last] frame numbers to import, counted at `fps` (frame n is at n / fps seconds). Default: the whole animation."},
        "fps":{"type":"number","minimum":0.001,"maximum":1000,"description":".abc only: frames per second to sample at. Default: the file's own rate, or its sample times when they are not evenly spaced."},
        "precision":{"type":"number","minimum":0.0000001,"maximum":1000,"default":0.0001,"description":".abc only, geometry caches: the step positions are quantised to, in metres; the error of a position is below it."},
        "skin":{"type":"object","additionalProperties":false,"properties":{"maxInfluences":{"type":"integer","minimum":1,"maximum":8,"description":"Joints a vertex keeps at most, the heaviest (4 for phones)."},"pruneJoints":{"type":"boolean","default":false,"description":"Drop the joints with no weight that nothing names."}},"description":"Models only: what assets.optimize_skin does, to the .glb or .gltf this import writes; recorded as the import setting \"skin\" of the asset, which a later import of it uses. Without it that setting (or defaults.model.skin of assets.json) applies."},
        "overwrite":{"type":"boolean","default":false,"description":"Replace files that already exist."}
      }})");
    mark_paths(info.inputSchema, "read", {"source", "model"});
    mark_paths(info.inputSchema, "write", {"path"});
    registry.add(info, [projectDir](const Json& args) { return import_asset(projectDir, args); });
    // Capabilities (capability.h): the imported files and their assets.json entries are project files; a video is converted by a
    // child process (ffmpeg), hence process.
    declare_command_capabilities(registry,
                                 {{"assets.import", capability_sets::writes_project().with(Capability::Process)}});
    register_slice_sheet_command(registry, projectDir);
    register_pack_atlas_command(registry, projectDir);
    register_draw_icon_command(registry, projectDir);
    register_draw_capsules_command(registry, projectDir);
    register_synth_sound_command(registry, projectDir);
    register_sfx_commands(registry, projectDir);
    register_vfx_commands(registry, projectDir);
    register_audio_doc_commands(registry, projectDir);
    register_model_commands(registry, projectDir);
    register_optimize_report_command(registry, projectDir);  // assets.optimize_report (assets_optimize_report.cpp)
    register_optimize_skin_command(registry, projectDir);    // assets.optimize_skin (skin_optimize.cpp)
    register_compare_models_command(registry, projectDir);   // assets.compare_models (assets_compare_models.cpp)
    register_rig_commands(registry, projectDir);
    register_skin3d_commands(registry, projectDir);
    register_anim3d_commands(registry, projectDir);
    register_anim3d_extra_commands(registry, projectDir);
    register_rig2d_commands(registry, projectDir);
    register_anim2d_commands(registry, projectDir);
    register_kit_commands(registry, projectDir);
    register_sprite_commands(registry, projectDir);
    register_music_commands(registry, projectDir);
    register_texture_command(registry, projectDir);
    register_svg_command(registry, projectDir);
    register_animate_svg_command(registry, projectDir);
    register_preview_sheet_command(registry, projectDir);
    register_gif_commands(registry, projectDir);
    register_check_art_command(registry, projectDir);
    register_check_set_command(registry, projectDir);
    register_style_commands(registry, projectDir);
    register_reference_brief_command(registry, projectDir);
    register_bake_sheet_command(registry, projectDir);
    register_bake_directions_command(registry, projectDir);
    register_bake_stack_command(registry, projectDir);
    register_contact_sheet_command(registry, projectDir);
    register_review_commands(registry, projectDir);
    register_preview_scene_command(registry, projectDir);
    register_audio_commands(registry, projectDir);
    register_subset_font_command(registry, projectDir);
    register_image_commands(registry, projectDir);
    register_vector_commands(registry, projectDir);
    register_model_paint_commands(registry, projectDir);
    register_material_check_commands(registry, projectDir);
    register_model_retopo_command(registry, projectDir);
    register_image_material_command(registry, projectDir);
    register_regenerate_command(registry, projectDir);
    register_inspect_command(registry, projectDir);
    assets_detail::wrap_embed_warnings(registry, already);  // after every capability declaration above
}

}  // namespace fa
