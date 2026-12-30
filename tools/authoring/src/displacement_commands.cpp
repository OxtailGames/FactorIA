// assets.bake_displacement (M129.5a, docs/assets/ASSETS_DISPLACEMENT.md): makes the cluster files of the meshes with a
// displacement map ahead of time, with their numbers. The renderer, the colliders and the export make the same files by
// themselves when they need them.
#include <chrono>
#include <cmath>
#include <format>
#include <map>

#include "authoring_internal.h"
#include "fa/core/capability.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/mesh_clusters.h"
#include "fa/scene/mesh_displacement.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

struct Pair {
    displacement::Settings settings;
    Json entities = Json::array();
};

double rounded(double v) { return std::floor(v * 100000.0 + 0.5) / 100000.0; }

Json do_bake(Engine::Impl& I, const Json& args) {
    const std::string only = args.value("entity", "");
    Entity chosen = kNullEntity;
    if (!only.empty()) chosen = need_entity(I.world, args, "entity");

    std::map<std::string, Pair> pairs;  // by name: entities with the same fields share a file
    Json skipped = Json::array();
    I.world.each<MeshRenderer>([&](Entity e, const MeshRenderer& mr) {
        if (chosen != kNullEntity && e != chosen) return;
        if (mr.displacementMap.empty()) return;
        const auto skip = [&](std::string why, std::string fix) {
            skipped.push_back({{"entity", I.world.id_of(e)}, {"why", std::move(why)}, {"fix", std::move(fix)}});
        };
        if (displacement::material_moves_vertices(mr.material.empty() ? mr.material : fs::normalize(mr.material)))
            return skip("its material has vertex(), which moves the vertices itself",
                        "Put the relief in the material's vertex(), or use a material without one.");
        const auto settings = displacement::settings_of(mr);
        if (!settings)
            return skip("its displacementScale is 0, or its mesh is not a primitive or a glTF model",
                        "Set a displacementScale in metres, on a .glb, a .gltf or a built-in primitive.");
        Pair& pair = pairs[displacement::name_of(*settings)];
        pair.settings = *settings;
        pair.entities.push_back(I.world.id_of(e));
    });
    if (pairs.empty() && skipped.empty())
        throw CommandError("not_found",
                           only.empty() ? std::string("No entity of the scene has a displacement map.")
                                        : "'" + only + "' has no MeshRenderer with a displacement map.",
                           "Set MeshRenderer.displacementMap (a height picture) and displacementScale (metres).");

    displacement::Options options;
    options.limits = I.world.import_limits();
    options.maxTriangles = std::uint64_t(I.project.renderDisplacementTriangles);
    options.cancel = command_cancel_flag();

    Json baked = Json::array();
    std::size_t done = 0;
    for (const auto& [name, pair] : pairs) {
        if (command_cancelled())
            throw CommandError("cancelled", "assets.bake_displacement was cancelled.",
                               "The files made so far stay; call it again for the rest.");
        report_command_progress(std::format("displacement {}/{}: {}", ++done, pairs.size(), pair.settings.mesh));
        const auto start = std::chrono::steady_clock::now();
        const auto made = displacement::bake_to_cache(pair.settings, options);
        if (!made || made->bytes) {  // the command's work is the file: made and not written is not baked
            skipped.push_back({{"entities", pair.entities},
                               {"mesh", pair.settings.mesh},
                               {"why", made ? made->unwritten : made.error().message},
                               {"fix", made ? "Check that the project's .factoria folder can be written and the disk "
                                              "has room."
                                            : made.error().hint}});
            continue;
        }
        const double seconds = std::chrono::duration<double>(std::chrono::steady_clock::now() - start).count();
        Json entry = {{"entities", pair.entities},
                      {"mesh", pair.settings.mesh},
                      {"displacementMap", pair.settings.map},
                      {"file", made->file},
                      {"built", made->built},
                      {"fileBytes", made->fileBytes},
                      {"triangles", made->triangles},
                      {"seconds", std::floor(seconds * 100.0 + 0.5) / 100.0}};
        if (made->built) {
            entry["sourceTriangles"] = made->stats.sourceTriangles;
            entry["displacementError"] = rounded(made->stats.target);
            entry["errorReached"] = rounded(made->stats.reached);
            entry["limited"] = made->stats.limited;
            if (made->stats.limited)
                entry["note"] = options.maxTriangles < clusters::kMaxSourceTriangles
                                    ? std::format("The limit of {} triangles stopped the subdivision. Set a larger "
                                                  "displacementError, or raise render.displacementTriangles in "
                                                  "factoria.json.",
                                                  options.maxTriangles)
                                    : std::format("The limit of {} triangles, the most a mesh can have, stopped the "
                                                  "subdivision. Set a larger displacementError or use a coarser mesh.",
                                                  clusters::kMaxSourceTriangles);
        }
        baked.push_back(std::move(entry));
    }
    return Json::object({{"baked", std::move(baked)}, {"skipped", std::move(skipped)}});
}

}  // namespace

void register_displacement_commands(Engine&, Engine::Impl& I) {
    I.commands.add(
        {"assets.bake_displacement",
         "Make the geometry of the meshes with a displacement map now, and report its triangles and size.",
         "Subdivides and moves every mesh of the scene whose MeshRenderer has a displacementMap (or of `entity` only) "
         "and writes its cluster file into .factoria/cache/displacement/. A file that is current is kept. The "
         "renderer, "
         "Collider3D.displaced and export make the same files by themselves: use this to see the numbers, or to pay "
         "the "
         "time beforehand." FA_COMMAND_DETAILS
         "Result: {baked: [{entities, mesh, displacementMap, file, built, fileBytes, triangles, seconds, and when "
         "built sourceTriangles, displacementError, errorReached (metres), limited}], skipped: [{entity or entities, "
         "why, fix}]}. Not displaced: skinned or morph-target models and materials with vertex(). The limit of "
         "triangles is render.displacementTriangles of factoria.json. Docs: docs/assets/ASSETS_DISPLACEMENT.md.",
         parse_schema(R"({"type":"object","properties":{
             "entity":{"type":"string","description":"Only this entity's mesh (id or name). Omitted: every one of the scene."}}})"),
         false, "assets"},
        [&I](const Json& a) { return do_bake(I, a); });
    declare_command_capabilities(I.commands, {{"assets.bake_displacement", capability_sets::edits_project()}});
}

}  // namespace fa
