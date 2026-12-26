// The shader step of an export (docs/design/CUSTOM_SHADERS.md, "Where and when it runs"): the player has no shader compiler,
// so every shipped *.material.json gets its compiled twins, one per shader dialect of the platform
// (materials/water.material.json -> materials/water.material.json.glsl300es.shader), and the GLSL snippets the materials
// name stay home. Twins come from compile_material, so an unchanged material is served from .factoria/shader-cache and
// starts no process; the shipped copies are written to <cacheDir>/shaders/.
#include <algorithm>

#include "export_internal.h"
#include "fa/render/rt_custom.h"
#include "fa/runtime/project.h"
#include "fa/tooling/shaders.h"
#include "fa/tooling/validate.h"
#include "util.h"

namespace fa::export_detail {

namespace {

// Why the exported game may trace rays, "" when nothing that ships can turn ray tracing on. With the project's setting off,
// only the command render.ray_tracing turns it on (a graphics preset just caps it), so a script, scene, UI screen or data
// file that names it counts, and so does a native plugin, which cannot be read. In doubt the answer is yes: the twins are
// small text, and a game that turns ray tracing on without them shows its materials' constants.
std::string ray_tracing_reason(const ExportAssets& ea, bool enabled) {
    if (enabled) return "factoria.json render.rayTracing.enabled is true";
    if (!ea.project.plugins.empty()) return "a native plugin can turn ray tracing on";
    for (const std::string& f : ea.files) {
        if (!f.ends_with(".js") && !f.ends_with(".mjs") && !f.ends_with(".json")) continue;
        const auto text = read_file(ea.project.dir / fs::path_from_utf8(f));
        if (text && text->find("ray_tracing") != std::string::npos) return f + " names ray_tracing";
    }
    return {};
}

}  // namespace

Result<void> convert_shaders(ExportAssets& ea) {
    std::vector<std::string> materials;
    for (const std::string& f : ea.files)
        if (f.ends_with(".material.json")) materials.push_back(f);
    if (materials.empty()) return {};
    std::sort(materials.begin(), materials.end());
    auto dialects = shader_dialects_for({ea.platform}, ea.vulkan);
    if (!dialects.ok()) return dialects.error();

    ShaderCompileOptions options;
    options.setup = ea.setup;
    options.dialects = *dialects;
    // Where the exported game may trace rays, each material's surface() also travels as the compute shader of a ray hit.
    const std::string& shipRays = ea.project.settings.rayTracingShaders;
    std::string raysBecause;
    if (shipRays == "on") {
        raysBecause = "export.rayTracingShaders is \"on\"";
    } else if (shipRays != "off") {
        const auto settings = load_project(generic(ea.project.dir));
        raysBecause = ray_tracing_reason(ea, settings.ok() && settings->rayTracing.enabled);
    }
    const bool rays = !raysBecause.empty();
    for (const std::string& path : materials) {
        auto compiled = compile_material(ea.project.dir.string(), path, options);
        if (!compiled.ok())
            return err("export: the shaders of " + path + " cannot be compiled: " + compiled.error().message,
                       compiled.error().hint);
        if (!compiled->ok) {
            std::string message = "export: the material " + path + " does not compile, so the game cannot be exported:";
            for (const ValidationIssue& i : shader_validation_issues(*compiled)) message += "\nerror: " + i.to_string();
            return err(message, "Fix it and export again; `factoria validate` lists the same errors.");
        }
        // spirv_vk alone is no shader the platform's own player can run (a compute material has it on android and the web has none).
        const bool ownTwin = std::any_of(compiled->twins.begin(), compiled->twins.end(),
                                         [](const auto& t) { return t.first != kShaderDialectVulkan; });
        if (!compiled->skippedDialects.empty() && !ownTwin)
            ea.report.warnings.push_back(
                "the " + compiled->material.kind + " material " + path + " has no shader for " + ea.platform +
                ": that platform has no compute shaders and no storage buffers in the vertex stage (" +
                join(compiled->skippedDialects, ", ") +
                "), so it is exported without one (compute.* calls fail there with an error, and a MeshRenderer with a "
                "material with buffers is drawn with the error material). Check "
                "render.supports computeShaders before using it, or leave the material out of this platform's export "
                "(it runs on " +
                join(shader_platforms_of_kind(compiled->material.kind, !compiled->material.buffers.empty()), ", ") +
                ").");
        for (const auto& [slang, twin] : compiled->twins) {
            const std::string shipped = path + "." + slang + ".shader";
            const stdfs::path source = ea.cacheDir / "shaders" / shipped;
            std::string e;
            if (!write_file(source, twin.dump(), &e)) return err("export: " + e);
            ea.replace("", shipped, source);
        }
        // A project with ray tracing also ships the compute shader that runs each material's surface() where a ray hits
        // it ("<material>.<dialect>.rt.shader"), for the dialects whose players trace rays.
        if (rays && rt_surface_supported(compiled->material)) {
            ShaderCompileOptions rt = options;
            rt.rtSurface = true;
            std::erase_if(rt.dialects,
                          [](const std::string& d) { return !d.starts_with("metal_") && d != kShaderDialectVulkan; });
            if (!rt.dialects.empty()) {
                auto hit = compile_material(ea.project.dir.string(), path, rt);
                if (!hit.ok())
                    return err("export: the ray-hit shader of " + path + " cannot be compiled: " + hit.error().message,
                               hit.error().hint);
                std::string why;
                if (!hit->ok) {  // the surface() uses what a hit does not have: its constants, and the player says why
                    for (const ShaderIssue& e : hit->errors) why += (why.empty() ? "" : "\n") + e.to_string();
                    ea.report.warnings.push_back("the surface() of " + path +
                                                 " cannot run at a ray hit, so reflections and per-pixel GI show its "
                                                 "constants: " +
                                                 why);
                }
                for (const std::string& slang : rt.dialects) {
                    const Json twin =
                        hit->ok
                            ? hit->twins.at(slang)
                            : Json::object(
                                  {{"format", kShaderTwinFormat}, {"slang", slang}, {"rtSurface", 0}, {"reason", why}});
                    const std::string shipped = path + "." + slang + render::kRtCustomDialectSuffix + ".shader";
                    const stdfs::path source = ea.cacheDir / "shaders" / shipped;
                    std::string e;
                    const std::string text = twin.dump();
                    if (!write_file(source, text, &e)) return err("export: " + e);
                    ea.replace("", shipped, source);
                    ++ea.report.rayShaderFiles;
                    ea.report.rayShaderBytes += text.size();
                    ea.report.rayShadersBecause = raysBecause;
                }
            }
        }
        std::erase(ea.files, compiled->material.shader);  // `materials` is a copy
        ea.project.staged.erase(compiled->material.shader);
        ea.report.materials.push_back(path);
    }
    return {};
}

}  // namespace fa::export_detail
