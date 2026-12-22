// scene.export_usd: reads the scene (the open one, or a scene or prefab file), builds the Document and writes it as a .usda
// with its textures beside it, or as one .usdz. Every refusal comes before the first file is written.
#include <algorithm>
#include <cmath>
#include <format>

#include "assets_internal.h"
#include "export_zip.h"
#include "fa/core/strings.h"
#include "fa/runtime/project.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"
#include "fa/tooling/project_fs.h"
#include "usd_export.h"
#include "util.h"

namespace fa::usdx {

namespace {

namespace stdfs = std::filesystem;
using assets_detail::fail;

constexpr const char* kCommand = "scene.export_usd";

// What one file holds: the .usda next to textures, or the .usdz.
struct Output {
    std::string shown;  // as the result names it
    stdfs::path file;
    const std::string* text = nullptr;
    const std::vector<std::uint8_t>* bytes = nullptr;
};

Json run_command(const std::string& name, const CommandRegistry& registry, const Json& args, const char* why) {
    if (!registry.has(name))
        fail("invalid_argument", std::string(kCommand) + " /path: " + why,
             "Pass `path`: a .scene.json or .prefab.json of the project, e.g. {\"path\": \"scenes/main.scene.json\"}.");
    CommandResult r = registry.call(name, args);
    if (!r.ok)
        fail("failed", std::string(kCommand) + ": " + name + " failed: " + r.error.value("message", std::string()),
             r.error.value("hint", std::string()));
    return std::move(r.result);
}

// The open scene as a scene document: what scene.copy_entities gives for every root (animated fields at their rest values).
Json open_scene(const CommandRegistry& registry) {
    const char* why = "there is no open scene here.";
    const Json list = run_command("scene.list_entities", registry,
                                  Json::object({{"limit", static_cast<std::int64_t>(kMaxPrims)}}), why);
    if (list.value("total", std::size_t{0}) > kMaxPrims)
        fail("too_large",
             std::format("{}: the open scene has more than {} entities, more than one export writes.", kCommand,
                         kMaxPrims),
             "Export a part of it: save that part as a prefab and pass it as `path`.");
    Json ids = Json::array();
    for (const Json& e : list.at("entities"))
        if (!e.contains("parent")) ids.push_back(e.at("id"));
    if (ids.empty())
        fail("invalid_argument", std::string(kCommand) + " /path: the open scene has no entities to export.",
             "Open a scene (game.load_scene) or pass `path`: a .scene.json or .prefab.json of the project.");
    const Json copied =
        run_command("scene.copy_entities", registry, Json::object({{"ids", std::move(ids)}}), why);
    auto payload = parse_json(copied.at("text").get<std::string>(), "the open scene");
    if (!payload.ok()) fail("failed", std::string(kCommand) + ": " + payload.error().message);
    Json entities = Json::array();
    for (Json& entry : (*payload)["entities"]) entities.push_back(std::move(entry["entity"]));
    return Json::object({{"format", "factoria.scene/1"}, {"entities", std::move(entities)}});
}

// A scene or prefab file of the project as a scene document; `rel` gets its normalized path.
Json scene_file(const std::string& projectDir, std::string& rel, const ImportLimits& limits) {
    const stdfs::path file = assets_detail::project_file(projectDir, rel);
    rel = assets_detail::output_spelling(rel);
    std::error_code ec;
    if (!stdfs::is_regular_file(file, ec))
        fail("not_found", std::format("{} /path: there is no file '{}'.", kCommand, rel),
             "Pass a .scene.json or .prefab.json of the project (fs.search lists them), or omit `path` to export the "
             "open scene.");
    if (auto size = assets_detail::check_file_size(file, limits); !size.ok())
        fail("too_large", size.error().message, size.error().hint);
    auto bytes = assets_detail::read_bytes(file);
    if (!bytes.ok()) fail("failed", bytes.error().message, bytes.error().hint);
    std::string_view text(reinterpret_cast<const char*>(bytes->data()), bytes->size());
    if (starts_with(text, "\xEF\xBB\xBF")) text.remove_prefix(3);
    auto json = parse_json(text, rel);
    if (!json.ok()) fail("invalid_argument", json.error().message, json.error().hint);
    if (json->is_object() && json->contains("format") && (*json)["format"] == "factoria.prefab/1") {
        if (!json->contains("entity"))
            fail("invalid_argument", std::format("{}: /entity: the prefab has no entity.", rel),
                 "A prefab is {\"format\": \"factoria.prefab/1\", \"entity\": {...}}.");
        return Json::object(
            {{"format", "factoria.scene/1"}, {"entities", Json::array({(*json)["entity"]})}});
    }
    return std::move(*json);
}

// True when writing `target` would write onto the project file `source`, however either is spelled.
bool same_file(const stdfs::path& target, const std::string& projectDir, const std::string& source) {
    std::error_code ec;
    const bool same = stdfs::equivalent(fs::os_path(target),
                                        fs::os_path(stdfs::path(projectDir) / fs::path_from_utf8(source)), ec);
    return same && !ec;
}

Json export_usd(const CommandRegistry& registry, const std::string& projectDir, const Json& args) {
    assets_detail::check_arg_keys(kCommand, args, "", {"path", "out", "overwrite"});
    const std::string out = args.contains("out") && args["out"].is_string() ? args["out"].get<std::string>() : "";
    const std::string outExtension = to_lower(fs::extension(out));
    if (outExtension != ".usda" && outExtension != ".usdz")
        fail("invalid_argument", std::format("{} /out: '{}' does not end in .usda or .usdz.", kCommand, out),
             "Example: {\"out\": \"exports/level.usdz\"}. A .usda is text with its textures in a folder beside it; a "
             ".usdz is one file.");
    const bool overwrite = tooling_detail::arg_bool(args, "overwrite", false);
    const bool zipped = outExtension == ".usdz";
    auto target = resolve_write_path(projectDir, out);
    if (!target.ok()) {
        const std::string code(fs::path_error_code(target.error()));
        fail(code.empty() ? "invalid_argument" : code.c_str(), target.error().message, target.error().hint);
    }

    assets_detail::ProjectRootGuard root(projectDir);
    BuildOptions options;
    options.limits = assets_detail::project_import_limits_or_default(projectDir);
    if (auto project = load_project(projectDir); project.ok() && project->width > 0 && project->height > 0) {
        options.aspect = static_cast<float>(project->width) / static_cast<float>(project->height);
        options.designHeight = static_cast<float>(project->height);
    }
    const std::string stem = fs::path_to_utf8(target->stem());
    options.rootName = stem;

    std::set<std::string> sources;
    std::string path = args.contains("path") && args["path"].is_string() ? args["path"].get<std::string>() : "";
    Json scene;
    if (path.empty()) {
        scene = open_scene(registry);
    } else {
        scene = scene_file(projectDir, path, options.limits);
        sources.insert(path);
    }
    ensure_builtin_components();
    World world;
    const LoadReport report = load_scene(world, scene, path.empty() ? "the open scene" : path);
    if (!report.ok())
        fail("invalid_argument", std::format("{}: the scene does not load:\n{}", kCommand, report.summary()),
             "Fix the file (project.validate lists every problem), then export again.");
    auto document = build_document(world, options, sources);
    if (!document.ok()) fail("failed", document.error().message, document.error().hint);

    // '@' ends an asset path in USD text.
    std::string safeStem = stem;
    std::replace(safeStem.begin(), safeStem.end(), '@', '_');
    const std::string textureFolder = zipped ? "textures" : safeStem + "_textures";
    const std::string text = write_usda(*document, textureFolder + "/");

    const std::string shown = assets_detail::output_spelling(out);
    const std::size_t slash = shown.find_last_of("/\\");
    const std::string shownFolder = slash == std::string::npos ? std::string() : shown.substr(0, slash + 1);
    std::vector<Output> outputs;
    if (!zipped)
        for (const Image& image : document->images)
            outputs.push_back({shownFolder + textureFolder + "/" + image.file,
                               target->parent_path() / fs::path_from_utf8(textureFolder) /
                                   fs::path_from_utf8(image.file),
                               nullptr, &image.bytes});
    outputs.push_back({shown, *target, &text, nullptr});

    for (const Output& o : outputs) {
        std::error_code ec;
        if (!stdfs::exists(fs::os_path(o.file), ec)) continue;
        if (stdfs::is_directory(fs::os_path(o.file), ec))
            fail("invalid_argument", std::format("{} /out: '{}' is a folder.", kCommand, o.shown),
                 "Choose another `out`; nothing was written.");
        for (const std::string& source : sources)
            if (same_file(o.file, projectDir, source))
                fail("invalid_argument",
                     std::format("{} /out: '{}' is '{}', which the export reads.", kCommand, o.shown, source),
                     "Choose another `out`; nothing was written.");
        if (!overwrite)
            fail("already_exists", std::format("{} /out: '{}' exists.", kCommand, o.shown),
                 "Pass \"overwrite\": true to replace it, or choose another `out`; nothing was written.");
    }

    Json written = Json::array();
    if (zipped) {
        std::error_code ec;
        stdfs::create_directories(fs::os_path(target->parent_path()), ec);
        stdfs::path partial = *target;
        partial += ".partial";
        {
            // usdz: stored entries, each file's bytes at a multiple of 64, the scene first.
            export_detail::ZipWriter zip(partial, export_detail::ZipStyle::plain, 64);
            std::string inner = safeStem + ".usda";
            Result<void> added = zip.add(inner, text, false);
            for (const Image& image : document->images) {
                if (!added.ok()) break;
                added = zip.add(textureFolder + "/" + image.file,
                                std::string_view(reinterpret_cast<const char*>(image.bytes.data()), image.bytes.size()),
                                false);
            }
            if (added.ok()) added = zip.finish();
            if (!added.ok()) fail("failed", added.error().message, added.error().hint);
        }
        fs::replace_file(fs::os_path(partial), fs::os_path(*target), ec);
        if (ec) {
            std::error_code ignored;
            stdfs::remove(fs::os_path(partial), ignored);
            fail("failed", std::format("{}: cannot write '{}': {}", kCommand, shown, ec.message()),
                 "Close whatever holds the file open and export again.");
        }
        written.push_back(shown);
    } else {
        for (const Output& o : outputs) {
            const void* data = o.text ? static_cast<const void*>(o.text->data())
                                      : static_cast<const void*>(o.bytes->data());
            const std::size_t size = o.text ? o.text->size() : o.bytes->size();
            if (auto w = fs::write_bytes(fs::path_to_utf8(o.file), data, size); !w.ok())
                fail("failed", w.error().message, w.error().hint);
            written.push_back(o.shown);
        }
    }

    Json notExpressed = Json::array();
    for (const std::string& note : document->notExpressed) notExpressed.push_back(note);
    return Json::object({{"out", shown},
                         {"format", zipped ? "usdz" : "usda"},
                         {"written", std::move(written)},
                         {"entities", document->entities},
                         {"meshes", document->meshes.size()},
                         {"materials", document->materials.size()},
                         {"textures", document->images.size()},
                         {"skeletons", document->skeletons.size()},
                         {"animations", document->animations.size()},
                         {"cameras", document->cameras.size()},
                         {"lights", document->lights.size()},
                         {"seconds", std::round(document->endTime / kTimeCodesPerSecond * 1000.0) / 1000.0},
                         {"notExpressed", std::move(notExpressed)}});
}

}  // namespace

void register_usd_export_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "scene";
    info.readOnly = false;
    info.summary = "Write the open scene, or a scene or prefab file, as USD (.usda with textures, or .usdz).";
    info.description =
        "Hierarchy, meshes, materials (as UsdPreviewSurface), skeletons with their clips, blend shapes, cameras and "
        "lights, in metres with Y up. What USD text cannot say is listed in `notExpressed`: read it. Same input, same "
        "bytes. Example: scene.export_usd {\"path\":\"scenes/main.scene.json\",\"out\":\"exports/main.usdz\"}";
    info.details =
        "Without `path` it exports the open scene, animated fields at their rest values. A .usda writes its textures to "
        "<name>_textures/ beside it; a .usdz holds them inside. Nothing is written when any of those files exists "
        "(pass overwrite: true), and never onto a file the export reads. Sprites, text, UI, particles, terrain, "
        "scripts and physics are not written (docs/assets/ASSETS_USD.md, \"Export\").";
    Json props = Json::object(
        {{"path", assets_detail::path_property(
                      "read", "A .scene.json or .prefab.json of the project. Omit it for the open scene.")},
         {"out", assets_detail::path_property("write", "The file to write, ending in .usda or .usdz.")},
         {"overwrite", Json::object({{"type", "boolean"},
                                     {"default", false},
                                     {"description", "Replace files that exist (never one the export reads)."}})}});
    info.inputSchema = Json::object({{"type", "object"},
                                     {"required", Json::array({"out"})},
                                     {"additionalProperties", false},
                                     {"properties", props}});
    registry.add(info, [&registry, projectDir](const Json& args) {
        return export_usd(registry, projectDir, args.is_null() ? Json::object() : args);
    });
    using namespace capability_sets;
    declare_command_capabilities(registry, {{kCommand, writes_project()}});
}

}  // namespace fa::usdx
