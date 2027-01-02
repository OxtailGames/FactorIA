// The components of the big worlds of M75: reflection (the doc strings are the documentation AIs read) and the validators the
// scene loader calls. The data is in fa/scene/components_world.h; nothing here draws or simulates anything yet.
#include "fa/scene/components_world.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstring>
#include <format>

#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "fa/scene/component_features.h"
#include "fa/scene/shells.h"
#include "fa/scene/terrain_relief.h"

namespace fa {

namespace {

std::string num(double v) { return std::format("{:g}", v); }

// Pushes an error or a warning (the arguments after `pointer` are the message and the hint).
void problem(std::vector<WorldProblem>& out, bool error, std::string pointer, std::string message, std::string hint) {
    out.push_back({error, std::move(pointer), std::move(message), std::move(hint)});
}

// The keys of `entry` that are not in `known`, each as a warning with a "did you mean".
void unknown_keys(std::vector<WorldProblem>& out, const Json& entry, const std::string& pointer,
                  const std::vector<std::string>& known, const std::string& what) {
    for (auto it = entry.begin(); it != entry.end(); ++it) {
        if (std::find(known.begin(), known.end(), it.key()) != known.end()) continue;
        problem(out, false, pointer + "/" + it.key(),
                what + " has an unknown key \"" + it.key() + "\", which is ignored", did_you_mean(it.key(), known));
    }
}

// A number in [lo, hi] at `entry[key]`, when it is present; pushes an error when it has another type or is out of range.
void check_number(std::vector<WorldProblem>& out, const Json& entry, const char* key, const std::string& pointer,
                  double lo, double hi, const std::string& what) {
    if (!entry.contains(key)) return;
    const Json& v = entry[key];
    if (!v.is_number()) {
        problem(out, true, pointer + "/" + key,
                what + " \"" + key + "\" must be a number, got " + describe_json_value(v),
                std::string("Write ") + key + " as a number between " + num(lo) + " and " + num(hi) + ".");
        return;
    }
    const double d = v.get<double>();
    if (!(d >= lo && d <= hi))
        problem(out, true, pointer + "/" + key,
                what + " \"" + key + "\" is " + num(d) + ", outside " + num(lo) + ".." + num(hi),
                std::string("Use a ") + key + " between " + num(lo) + " and " + num(hi) + ".");
}

void check_path(std::vector<WorldProblem>& out, const Json& entry, const char* key, const std::string& pointer,
                bool required, const std::string& what, const char* example) {
    if (!entry.contains(key)) {
        if (required)
            problem(out, true, pointer, what + " has no \"" + key + "\"",
                    std::string("Add it, for example ") + example + ".");
        return;
    }
    if (!entry[key].is_string())
        problem(out, true, pointer + "/" + key,
                what + " \"" + key + "\" must be a path string, got " + describe_json_value(entry[key]),
                std::string("Write a project-relative path, for example ") + example + ".");
    else if (required && entry[key].get<std::string>().empty())
        problem(out, true, pointer + "/" + key, what + " \"" + key + "\" is empty",
                std::string("Write a project-relative path, for example ") + example + ".");
}

void check_ordered_pair(std::vector<WorldProblem>& out, const Vec2& v, const char* field, const char* component) {
    if (v.x > v.y)
        problem(out, true, std::string("/") + field,
                std::string(component) + "." + field + " is [" + num(v.x) + ", " + num(v.y) +
                    "], but the minimum is above the maximum",
                "Write [min, max] with min <= max.");
}

}  // namespace

// ---------------------------------------------------------------- validators ----
std::vector<WorldProblem> lod_group_problems(const LodGroup& g) {
    std::vector<WorldProblem> out;
    const bool screen = g.mode == LodMode::ScreenSize;
    if (g.thresholds.size() > std::size_t(kMaxLodThresholds))
        problem(out, true, "/thresholds",
                "LodGroup.thresholds has " + std::to_string(g.thresholds.size()) +
                    " numbers, but a group has at most " + std::to_string(kMaxLodThresholds) + " (so " +
                    std::to_string(kMaxLodThresholds + 1) + " levels)",
                "Merge the last levels, or split the group in two.");
    for (std::size_t i = 0; i < g.thresholds.size(); ++i) {
        const float t = g.thresholds[i];
        const std::string at = "/thresholds/" + std::to_string(i);
        if (!(t > 0.0f)) {
            problem(out, true, at,
                    "LodGroup.thresholds[" + std::to_string(i) + "] is " + num(t) + ", but a threshold is above 0",
                    screen ? "Write the screen fraction 0..1 where the next level takes over, for example 0.3."
                           : "Write the distance in metres where the next level takes over, for example 25.");
            continue;
        }
        if (screen && t > 1.0f)
            problem(out, true, at,
                    "LodGroup.thresholds[" + std::to_string(i) + "] is " + num(t) +
                        " in mode \"screenSize\", where a threshold is a screen fraction 0..1",
                    "Use a fraction such as 0.3 (the level changes when the group covers 30% of the screen's height), "
                    "or set \"mode\": \"distance\".");
        if (i > 0) {
            const float prev = g.thresholds[i - 1];
            if (screen ? !(t < prev) : !(t > prev))
                problem(out, true, at,
                        "LodGroup.thresholds[" + std::to_string(i) + "] is " + num(t) + ", not " +
                            (screen ? "below " : "above ") + "the one before it (" + num(prev) + ")",
                        screen ? "Screen sizes shrink with each level: write them from the largest to the smallest, "
                                 "for example [0.5, 0.2, 0.05]."
                               : "Distances grow with each level: write them from the nearest to the farthest, for "
                                 "example [15, 40, 90].");
        }
    }
    if (!g.hlodProxy.empty() && !(g.hlodThreshold > 0.0f))
        problem(out, true, "/hlodThreshold",
                "LodGroup.hlodProxy is \"" + g.hlodProxy + "\" but hlodThreshold is " + num(g.hlodThreshold) +
                    ", so the proxy never takes over",
                screen
                    ? "Set hlodThreshold to the screen fraction 0..1 below which the proxy is drawn, for example 0.02."
                    : "Set hlodThreshold to the distance in metres from which the proxy is drawn, for example 300.");
    else if (g.hlodProxy.empty() && g.hlodThreshold > 0.0f)
        problem(out, false, "/hlodThreshold",
                "LodGroup.hlodThreshold is " + num(g.hlodThreshold) + " but hlodProxy is empty, so it has no effect",
                "Set hlodProxy to the mesh that stands for the whole group from far away, or set hlodThreshold to 0.");
    if (!g.hlodProxy.empty() && screen && g.hlodThreshold > 1.0f)
        problem(out, true, "/hlodThreshold",
                "LodGroup.hlodThreshold is " + num(g.hlodThreshold) +
                    " in mode \"screenSize\", where it is a screen fraction 0..1",
                "Use a fraction such as 0.02, or set \"mode\": \"distance\".");
    if (!g.hlodProxy.empty() && !g.thresholds.empty() && g.hlodThreshold > 0.0f) {
        const float last = g.thresholds[g.thresholds.size() - 1];
        if (screen ? !(g.hlodThreshold < last) : !(g.hlodThreshold > last))
            problem(out, false, "/hlodThreshold",
                    "LodGroup.hlodThreshold " + num(g.hlodThreshold) + " is not " + (screen ? "below" : "above") +
                        " the last threshold (" + num(last) +
                        "), so the proxy would replace levels that were never drawn",
                    screen ? "Make hlodThreshold smaller than the last threshold."
                           : "Make hlodThreshold larger than the last threshold.");
    }
    return out;
}

std::vector<WorldProblem> mesh_lod_problems(const std::string& mesh, const Json& lods, LodMode mode, float impostorAt,
                                            const std::string& impostor) {
    (void)mesh;
    std::vector<WorldProblem> out;
    const bool screen = mode == LodMode::ScreenSize;
    if (lods.is_array()) {
        float previous = -1.0f;
        for (std::size_t i = 0; i < lods.size(); ++i) {
            const Json& e = lods[i];
            const std::string at = "/lods/" + std::to_string(i);
            if (!e.is_object()) {
                problem(out, false, at,
                        "MeshRenderer.lods[" + std::to_string(i) + "] is " + describe_json_value(e) +
                            ", not an object, so it is ignored",
                        "Write {\"mesh\": \"assets/lamp.lod1.glb\", \"distance\": 12} (or \"screenSize\": 0.25 with "
                        "lodMode \"screenSize\").");
                continue;
            }
            const bool hasScreen = e.contains("screenSize"), hasDistance = e.contains("distance");
            if (screen && hasScreen) {
                check_number(out, e, "screenSize", at, 0.0, 1.0, "MeshRenderer.lods[" + std::to_string(i) + "]");
                if (e["screenSize"].is_number()) {
                    const float s = e["screenSize"].get<float>();
                    if (previous >= 0.0f && !(s < previous))
                        problem(out, false, at + "/screenSize",
                                "MeshRenderer.lods[" + std::to_string(i) + "].screenSize " + num(s) +
                                    " is not below the entry before it (" + num(previous) + ")",
                                "List the screen sizes from the largest to the smallest: the nearest LOD first.");
                    previous = s;
                }
            } else if (screen && !hasScreen) {
                problem(out, false, at,
                        "MeshRenderer.lodMode is \"screenSize\" but lods[" + std::to_string(i) +
                            "] has no \"screenSize\"" + (hasDistance ? ", so its \"distance\" is not used" : ""),
                        "Write \"screenSize\": 0.25 (a fraction 0..1 of the screen's height), or set lodMode to "
                        "\"distance\".");
            } else if (!screen && hasScreen && !hasDistance) {
                problem(out, false, at,
                        "MeshRenderer.lods[" + std::to_string(i) +
                            "] has \"screenSize\" but lodMode is \"distance\", so the entry is ignored",
                        "Set \"lodMode\": \"screenSize\", or write \"distance\": 12 (metres) instead.");
            }
            if (hasScreen && !e["screenSize"].is_number() && !screen)
                check_number(out, e, "screenSize", at, 0.0, 1.0, "MeshRenderer.lods[" + std::to_string(i) + "]");
        }
    }
    if (!impostor.empty() && !(impostorAt > 0.0f))
        problem(
            out, false, "/impostorDistance",
            "MeshRenderer.impostor is \"" + impostor + "\" but impostorDistance is 0, so the impostor is never drawn",
            screen
                ? "Set impostorDistance to the screen fraction 0..1 below which the impostor takes over, for example "
                  "0.05."
                : "Set impostorDistance to the distance in metres from which the impostor is drawn, for example 120.");
    else if (impostor.empty() && impostorAt > 0.0f)
        problem(out, false, "/impostorDistance",
                "MeshRenderer.impostorDistance is " + num(impostorAt) + " but impostor is empty, so it has no effect",
                "Bake one with `model.bake_impostor` and set impostor to its *.impostor.json, or set impostorDistance "
                "to 0.");
    if (screen && impostorAt > 1.0f)
        problem(out, true, "/impostorDistance",
                "MeshRenderer.impostorDistance is " + num(impostorAt) +
                    " in lodMode \"screenSize\", where it is a screen fraction 0..1",
                "Use a fraction such as 0.05, or set lodMode to \"distance\".");
    return out;
}

std::vector<WorldProblem> occluder_problems(const Occluder& o, bool hasMeshRenderer) {
    std::vector<WorldProblem> out;
    if (o.shape == OccluderShape::Box) {
        if (!(o.size.x > 0.0f) || !(o.size.y > 0.0f) || !(o.size.z > 0.0f))
            problem(out, true, "/size",
                    "Occluder.size is [" + num(o.size.x) + ", " + num(o.size.y) + ", " + num(o.size.z) +
                        "], but every side must be above 0",
                    "Write the box in metres, for example \"size\": [10, 6, 0.5] for a wall, or remove the component.");
        if (!o.mesh.empty())
            problem(out, false, "/mesh",
                    "Occluder.mesh is \"" + o.mesh + "\" but shape is \"box\", so the mesh is ignored",
                    "Set \"shape\": \"mesh\" to rasterise the mesh, or remove mesh.");
    } else if (o.mesh.empty() && !hasMeshRenderer) {
        problem(
            out, true, "/mesh",
            "Occluder.shape is \"mesh\" but mesh is empty and the entity has no MeshRenderer to take one from",
            "Set mesh to a model path (a low-poly stand-in is best), add a MeshRenderer, or use \"shape\": \"box\".");
    }
    return out;
}

std::vector<WorldProblem> occlusion_area_problems(const OcclusionArea& a) {
    std::vector<WorldProblem> out;
    if (a.areaId < 1 || a.areaId > 65535)
        problem(out, false, "/areaId",
                "OcclusionArea.areaId is " + std::to_string(a.areaId) +
                    ", but an area id is 1..65535 (0 is \"outside every area\"): the area is ignored",
                "Give the room an id from 1 up, and name it in OcclusionPortal.areaA and areaB.");
    if (!(a.size.x > 0.0f) || !(a.size.y > 0.0f) || !(a.size.z > 0.0f))
        problem(out, true, "/size",
                "OcclusionArea.size is [" + num(a.size.x) + ", " + num(a.size.y) + ", " + num(a.size.z) +
                    "], but every side must be above 0",
                "Write the room's box in metres, for example \"size\": [10, 4, 10], or remove the component.");
    return out;
}

std::vector<WorldProblem> occlusion_portal_problems(const OcclusionPortal& p) {
    std::vector<WorldProblem> out;
    if (!(p.size.x > 0.0f) || !(p.size.y > 0.0f) || !(p.size.z > 0.0f))
        problem(
            out, true, "/size",
            "OcclusionPortal.size is [" + num(p.size.x) + ", " + num(p.size.y) + ", " + num(p.size.z) +
                "], but every side must be above 0",
            "Write the opening in metres, for example \"size\": [2, 2.5, 0.2] for a door, or remove the component.");
    if (p.areaA == p.areaB)
        problem(out, false, "/areaB",
                "OcclusionPortal.areaA and areaB are both " + std::to_string(p.areaA) +
                    ", so the portal connects an area to itself and does nothing",
                "Set areaA and areaB to the areaId of the OcclusionArea on each side (0 = outside every area).");
    return out;
}

std::vector<WorldProblem> streaming_anchor_problems(const StreamingAnchor& a) {
    std::vector<WorldProblem> out;
    if (!(a.unloadRadius > a.loadRadius))
        problem(out, true, "/unloadRadius",
                "StreamingAnchor.unloadRadius is " + num(a.unloadRadius) + ", not above loadRadius (" +
                    num(a.loadRadius) + "), so a cell on the border would load and unload every frame",
                "Keep a margin: unloadRadius at least about 25% above loadRadius, for example loadRadius 256 and "
                "unloadRadius 320.");
    return out;
}

std::vector<WorldProblem> streamed_world_problems(const StreamedWorld& w) {
    std::vector<WorldProblem> out;
    if (w.world.empty())
        problem(out, false, "/world", "StreamedWorld.world is empty, so no cell is ever loaded",
                "Set it to the world index, for example \"worlds/town.world.json\" (world.split_cells writes one).");
    else if (!ends_with(w.world, ".world.json"))
        problem(out, false, "/world", "StreamedWorld.world \"" + w.world + "\" does not end in .world.json",
                "The index is a file named <name>.world.json (docs/BIG_WORLDS_STREAMING.md, \"The world index\").");
    if (w.cameraUnloadRadius > 0.0f && !(w.cameraLoadRadius > 0.0f))
        problem(out, false, "/cameraUnloadRadius",
                "StreamedWorld.cameraUnloadRadius is " + num(w.cameraUnloadRadius) +
                    " but cameraLoadRadius is 0, so the camera is not an anchor and the radius does nothing",
                "Set cameraLoadRadius (metres) to make the active camera load cells, or put a StreamingAnchor on the "
                "player.");
    if (w.cameraUnloadRadius > 0.0f && w.cameraLoadRadius > 0.0f && !(w.cameraUnloadRadius > w.cameraLoadRadius))
        problem(out, true, "/cameraUnloadRadius",
                "StreamedWorld.cameraUnloadRadius is " + num(w.cameraUnloadRadius) + ", not above cameraLoadRadius (" +
                    num(w.cameraLoadRadius) + "), so a cell on the border would load and unload every frame",
                "Leave cameraUnloadRadius at 0 (1.25 times the load radius) or keep a margin of about 25%.");
    if (w.hlodDistance < 0.0f || !std::isfinite(w.hlodDistance))
        problem(out, true, "/hlodDistance",
                "StreamedWorld.hlodDistance is " + num(w.hlodDistance) + ", which is not a distance",
                "Use metres from 0 (no proxy is drawn) to 1000000, for example 1500.");
    return out;
}

std::vector<WorldProblem> terrain_problems(const Terrain3D& t) {
    std::vector<WorldProblem> out;
    if (!(t.size.x > 0.0f) || !(t.size.y > 0.0f))
        problem(out, true, "/size",
                "Terrain.size is [" + num(t.size.x) + ", " + num(t.size.y) + "], but both sides must be above 0",
                "Write the area in metres, for example \"size\": [512, 512].");
    if (!(t.heightScale > 0.0f) && !t.heightmap.empty())
        problem(out, false, "/heightScale",
                "Terrain.heightScale is " + num(t.heightScale) + ", so the heightmap " + "\"" + t.heightmap +
                    "\" gives a flat terrain",
                "Set heightScale to the metres of height of a white sample, for example 100.");
    if (!t.splatMaps.is_array()) {
        problem(out, true, "/splatMaps",
                "Terrain.splatMaps must be an array of image paths, got " + describe_json_value(t.splatMaps),
                "Example: [\"terrain/splat0.png\"]; each RGBA map weights 4 layers.");
    } else {
        if (t.splatMaps.size() > std::size_t(kMaxTerrainSplatMaps))
            problem(out, true, "/splatMaps",
                    "Terrain.splatMaps has " + std::to_string(t.splatMaps.size()) + " maps, but the most is " +
                        std::to_string(kMaxTerrainSplatMaps) + " (8 layers)",
                    "Keep two maps at most; paint fewer layers.");
        for (std::size_t i = 0; i < t.splatMaps.size(); ++i)
            if (!t.splatMaps[i].is_string() || t.splatMaps[i].get<std::string>().empty())
                problem(out, true, "/splatMaps/" + std::to_string(i),
                        "Terrain.splatMaps[" + std::to_string(i) + "] must be an image path, got " +
                            describe_json_value(t.splatMaps[i]),
                        "Write a project-relative RGBA PNG, for example \"terrain/splat0.png\".");
    }
    if (!t.layers.is_array()) {
        problem(out, true, "/layers",
                "Terrain.layers must be an array of layer objects, got " + describe_json_value(t.layers),
                "Example: [{\"albedo\": \"terrain/grass.png\", \"tileSize\": 4}].");
    } else {
        if (t.layers.size() > std::size_t(kMaxTerrainLayers))
            problem(out, true, "/layers",
                    "Terrain.layers has " + std::to_string(t.layers.size()) + " layers, but the most is " +
                        std::to_string(kMaxTerrainLayers),
                    "Merge layers: a terrain paints up to 8, 4 per splat map.");
        const std::vector<std::string> known = {"albedo",
                                                "normal",
                                                "tileSize",
                                                "roughness",
                                                "metallic",
                                                "normalScale",
                                                "surface",
                                                "displacementMap",
                                                "displacementChannel",
                                                "displacementScale",
                                                "displacementMiddle"};
        for (std::size_t i = 0; i < t.layers.size(); ++i) {
            const Json& l = t.layers[i];
            const std::string at = "/layers/" + std::to_string(i), what = "Terrain.layers[" + std::to_string(i) + "]";
            if (!l.is_object()) {
                problem(out, true, at, what + " must be an object, got " + describe_json_value(l),
                        "Write {\"albedo\": \"terrain/grass.png\", \"tileSize\": 4}.");
                continue;
            }
            check_path(out, l, "albedo", at, true, what, "\"terrain/grass.png\"");
            check_path(out, l, "normal", at, false, what, "\"terrain/grass_n.png\"");
            if (l.contains("tileSize") && l["tileSize"].is_number() && !(l["tileSize"].get<double>() > 0.0))
                problem(out, true, at + "/tileSize",
                        what + " \"tileSize\" is " + num(l["tileSize"].get<double>()) +
                            ", but it is the metres one repeat of the textures covers and must be above 0",
                        "Write for example \"tileSize\": 4 (a texture repeat every 4 metres).");
            else
                check_number(out, l, "tileSize", at, 0.01, 100000.0, what);
            check_number(out, l, "roughness", at, 0.0, 1.0, what);
            check_number(out, l, "metallic", at, 0.0, 1.0, what);
            check_number(out, l, "normalScale", at, 0.0, 4.0, what);
            check_path(out, l, "displacementMap", at, false, what, "\"terrain/grass_h.png\"");
            check_number(out, l, "displacementScale", at, -100.0, 100.0, what);
            check_number(out, l, "displacementMiddle", at, 0.0, 1.0, what);
            if (l.contains("displacementChannel") &&
                (!l["displacementChannel"].is_string() ||
                 terrain_relief_channel(l["displacementChannel"].get<std::string>()) < 0))
                problem(out, true, at + "/displacementChannel",
                        what + " \"displacementChannel\" must be \"r\", \"g\", \"b\" or \"a\", got " +
                            describe_json_value(l["displacementChannel"]),
                        "Write for example \"displacementChannel\": \"r\".");
            if (l.contains("surface") && !l["surface"].is_string())
                problem(out, true, at + "/surface",
                        what + " \"surface\" must be the name of a surface, got " + describe_json_value(l["surface"]),
                        "Write for example \"surface\": \"grass\" (docs/VEHICLES.md).");
            unknown_keys(out, l, at, known, what);
        }
        if (t.splatMaps.is_array() && !t.splatMaps.empty() && t.layers.size() > 4 * t.splatMaps.size())
            problem(out, false, "/layers",
                    "Terrain.layers has " + std::to_string(t.layers.size()) + " layers but " +
                        std::to_string(t.splatMaps.size()) + " splat map(s) weight only " +
                        std::to_string(4 * t.splatMaps.size()) + ", so the last layers are never painted",
                    "Add a second splat map to Terrain.splatMaps, or remove the extra layers.");
        if (t.splatMaps.is_array() && !t.splatMaps.empty() && t.layers.empty())
            problem(out, false, "/splatMaps",
                    "Terrain.splatMaps is set but layers is empty, so the splat maps weight nothing",
                    "Add the layers the map channels paint: layers[0] is the red channel of the first map, layers[1] "
                    "the green.");
    }
    return out;
}

std::string foliage_impostor_name(const std::string& mesh) {
    for (const char* ext : {".glb", ".gltf"}) {
        const std::size_t n = std::strlen(ext);
        if (mesh.size() <= n) continue;
        bool same = true;
        for (std::size_t i = 0; i < n && same; ++i)
            same = std::tolower(static_cast<unsigned char>(mesh[mesh.size() - n + i])) == ext[i];
        if (same) return mesh.substr(0, mesh.size() - n) + ".impostor.json";
    }
    return {};
}

std::vector<WorldProblem> foliage_problems(const Foliage& f) {
    std::vector<WorldProblem> out;
    if (!f.meshes.is_array()) {
        problem(out, true, "/meshes",
                "Foliage.meshes must be an array of mesh paths, got " + describe_json_value(f.meshes),
                "Example: [\"assets/models/grass.glb\", \"assets/models/flower.glb\"].");
    } else {
        if (f.meshes.empty())
            problem(out, true, "/meshes", "Foliage.meshes is empty, so there is nothing to draw at the instances",
                    "List a primitive (\"cube\") or a model path such as \"assets/models/grass.glb\".");
        if (f.meshes.size() > std::size_t(kMaxScatterMeshes))
            problem(out, true, "/meshes",
                    "Foliage.meshes has " + std::to_string(f.meshes.size()) + " meshes, but the most is " +
                        std::to_string(kMaxScatterMeshes),
                    "Keep the 16 that matter, or use two Foliage entities.");
        for (std::size_t i = 0; i < f.meshes.size(); ++i)
            if (!f.meshes[i].is_string() || f.meshes[i].get<std::string>().empty())
                problem(out, true, "/meshes/" + std::to_string(i),
                        "Foliage.meshes[" + std::to_string(i) + "] must be a mesh path, got " +
                            describe_json_value(f.meshes[i]),
                        "Write a primitive name (\"cube\") or a model path such as \"assets/models/grass.glb\".");
    }
    if (!(f.fadeEnd > f.fadeStart))
        problem(out, true, "/fadeEnd",
                "Foliage.fadeEnd is " + num(f.fadeEnd) + ", not above fadeStart (" + num(f.fadeStart) + ")",
                "Instances fade out between fadeStart and fadeEnd metres, so fadeEnd is the larger, for example 80 and "
                "100.");
    if (!f.windMask.empty() && !(f.windMask.size() > 4 && (f.windMask.compare(f.windMask.size() - 4, 4, ".png") == 0 ||
                                                           f.windMask.compare(f.windMask.size() - 4, 4, ".PNG") == 0)))
        problem(out, false, "/windMask", "Foliage.windMask '" + f.windMask + "' is not a .png file",
                "foliage.paint_wind writes a PNG; point windMask at it, e.g. \"scenes/main.forest.windmask.png\".");
    if (f.pushRadius > 0.0f && !(f.pushStrength > 0.0f))
        problem(out, false, "/pushStrength",
                "Foliage.pushStrength is " + num(f.pushStrength) + ", so pushRadius " + num(f.pushRadius) +
                    " moves nothing",
                "Raise pushStrength (0..2, default 0.5), or set pushRadius to 0.");
    if (f.lodDistance > f.fadeEnd)
        problem(out, false, "/lodDistance",
                "Foliage.lodDistance " + num(f.lodDistance) + " is beyond fadeEnd (" + num(f.fadeEnd) +
                    "), where the instances are no longer drawn, so the next LOD is never used",
                "Make lodDistance smaller than fadeEnd.");
    if (f.impostorDistance < 0.0f || !std::isfinite(f.impostorDistance))
        problem(out, true, "/impostorDistance",
                "Foliage.impostorDistance is " + num(f.impostorDistance) + ", not a distance in metres",
                "Use 0 (no impostors) or the metres beyond which an instance is drawn as its impostor, for example "
                "60.");
    else if (f.impostorDistance > 0.0f && f.impostorDistance >= f.fadeEnd)
        problem(out, false, "/impostorDistance",
                "Foliage.impostorDistance " + num(f.impostorDistance) + " is not below fadeEnd (" + num(f.fadeEnd) +
                    "), where the instances are no longer drawn, so the impostors are never used",
                "Make impostorDistance smaller than fadeEnd, or raise fadeEnd.");
    else if (f.impostorDistance > 0.0f && f.impostorDistance < f.lodDistance)
        problem(out, false, "/impostorDistance",
                "Foliage.impostorDistance " + num(f.impostorDistance) + " is below lodDistance (" + num(f.lodDistance) +
                    "), so the next LOD of the meshes is never drawn: the impostor takes over first",
                "Make impostorDistance larger than lodDistance, or lodDistance smaller than impostorDistance.");
    if (f.impostorDistance > 0.0f && f.impostorDistance < f.fadeEnd && std::isfinite(f.impostorDistance)) {
        // The mesh -> card cross-fade runs from impostorDistance over max(a tenth of it, 1 m); the distance fade (fadeStart..fadeEnd) takes
        // over where it starts, and cuts the cross-fade short.
        const float bandEnd = f.impostorDistance + std::max(f.impostorDistance * 0.1f, 1.0f);
        if (bandEnd > f.fadeStart)
            problem(out, false, "/impostorDistance",
                    "Foliage.impostorDistance " + num(f.impostorDistance) + " plus its cross-fade band (" +
                        num(bandEnd - f.impostorDistance) + " m, up to " + num(bandEnd) + ") reaches past fadeStart (" +
                        num(f.fadeStart) + "), where the distance fade starts, so the mesh pops into the card",
                    "Make impostorDistance at most " +
                        num(std::max(std::min(f.fadeStart / 1.1f, f.fadeStart - 1.0f), 0.0f)) +
                        " so that its band ends at fadeStart, or raise fadeStart.");
    }
    if (f.impostorDistance > 0.0f && f.meshes.is_array()) {
        bool any = false;
        for (const Json& m : f.meshes)
            any = any || (m.is_string() && !foliage_impostor_name(m.get<std::string>()).empty());
        if (!any)
            problem(out, false, "/impostorDistance",
                    "Foliage.impostorDistance is " + num(f.impostorDistance) +
                        " but no mesh of Foliage.meshes is a .glb or .gltf model, so there is no impostor to draw",
                    "Bake one per model with `model.bake_impostor` (it writes <model>.impostor.json next to the "
                    "model), or set impostorDistance to 0.");
    }
    return out;
}

std::vector<WorldProblem> scatter_rule_problems(const ScatterRule& r) {
    std::vector<WorldProblem> out;
    if (!r.meshes.is_array()) {
        problem(out, true, "/meshes", "ScatterRule.meshes must be an array, got " + describe_json_value(r.meshes),
                "Example: [{\"mesh\": \"assets/models/pine.glb\", \"weight\": 3}, {\"mesh\": "
                "\"assets/models/bush.glb\"}].");
    } else {
        if (r.meshes.empty())
            problem(out, false, "/meshes", "ScatterRule.meshes is empty, so foliage.scatter has nothing to place",
                    "Add at least one {\"mesh\": path, \"weight\": 1}.");
        if (r.meshes.size() > std::size_t(kMaxScatterMeshes))
            problem(out, true, "/meshes",
                    "ScatterRule.meshes has " + std::to_string(r.meshes.size()) + " entries, but the most is " +
                        std::to_string(kMaxScatterMeshes),
                    "Keep the 16 that matter, or use two ScatterRule entities.");
        const std::vector<std::string> known = {"mesh", "weight"};
        for (std::size_t i = 0; i < r.meshes.size(); ++i) {
            const Json& m = r.meshes[i];
            const std::string at = "/meshes/" + std::to_string(i),
                              what = "ScatterRule.meshes[" + std::to_string(i) + "]";
            if (!m.is_object()) {
                problem(out, true, at, what + " must be an object, got " + describe_json_value(m),
                        "Write {\"mesh\": \"assets/models/pine.glb\", \"weight\": 1}.");
                continue;
            }
            check_path(out, m, "mesh", at, true, what, "\"assets/models/pine.glb\"");
            if (m.contains("weight") && m["weight"].is_number() && !(m["weight"].get<double>() > 0.0))
                problem(out, true, at + "/weight",
                        what + " \"weight\" is " + num(m["weight"].get<double>()) +
                            ", but a weight is the relative chance of the mesh and must be above 0",
                        "Write \"weight\": 1, or remove the entry to never use that mesh.");
            else
                check_number(out, m, "weight", at, 0.0, 1000000.0, what);
            unknown_keys(out, m, at, known, what);
        }
    }
    check_ordered_pair(out, r.slopeRange, "slopeRange", "ScatterRule");
    check_ordered_pair(out, r.heightRange, "heightRange", "ScatterRule");
    check_ordered_pair(out, r.scaleRange, "scaleRange", "ScatterRule");
    if (!(r.scaleRange.x > 0.0f))
        problem(out, true, "/scaleRange",
                "ScatterRule.scaleRange starts at " + num(r.scaleRange.x) + ", but a scale must be above 0",
                "Write [min, max] above 0, for example [0.8, 1.2].");
    return out;
}

// ------------------------------------------------------------- reflection ----
// Feature::Mesh3D: the levels of detail and the occlusion of meshes.
static void register_mesh_world_components(TypeRegistry& r) {
    r.add<LodGroup>(
         "LodGroup",
         "The levels of detail of a model made of several meshes, and the far-away stand-in of a whole area. The "
         "entity's CHILDREN are the levels: child 0 is the most detailed and child i + 1 replaces child i from "
         "thresholds[i] on; only the meshes in the subtree of the child of the current level are drawn (the "
         "meshes of the other children and their descendants are skipped; lights, particles and the rest of a "
         "skipped child are not touched). The camera of the main view chooses the "
         "level; the shadows and the probe and GI captures draw the level it chose, a split-screen camera chooses for "
         "its own view. A child's own MeshRenderer.lods switch with no fade while the group fades. With hlodProxy "
         "set, the whole group is drawn as that one mesh beyond hlodThreshold (a hierarchical LOD: one draw for a "
         "cell of a streamed world): the proxy is drawn with the group's matrix, with the same cross-fade as a level "
         "switch, casts the shadow, and the children are skipped (world.bake_hlod makes the mesh). A proxy that "
         "cannot be read leaves the children drawn, with one warning. The proxy of a streamed cell that is not "
         "loaded is not drawn. The units of every "
         "threshold are set by `mode`. Drawn since M75.1 by the 3D renderer (docs/BIG_WORLDS_LOD.md, \"Levels of "
         "detail\").",
         "3D")
        .enum_field(
            "mode", &LodGroup::mode, {"distance", "screenSize"},
            "What thresholds and hlodThreshold measure. distance (default): metres between the camera and the "
            "entity's origin. screenSize: the diameter of the world-space bounding sphere of the whole group "
            "(every child) divided by the height of the view at that distance (2 * d * tan(fovY / 2) in "
            "perspective, 2 * orthoSize in orthographic): 1 = as tall as the screen, 0.1 = a tenth of it. It is "
            "a fraction, so a threshold means the same at every resolution; it does change with the field of "
            "view, the zoom and the size of the object. The distance d is the one to the group entity's origin.")
        .field("thresholds", &LodGroup::thresholds,
               "One number for each child but the first: thresholds[i] is where child i + 1 replaces child i. In mode "
               "distance they grow (metres, nearest first: [15, 40, 90]); in mode screenSize they shrink (fractions "
               "0..1: [0.5, 0.2, 0.05]). At most 8 numbers, each above 0. Fewer numbers than children leave the "
               "last children unused. [] (default) = the first child is always drawn.")
        .range(0, 100000)
        .field(
            "crossFade", &LodGroup::crossFade,
            "Seconds a switch between two levels fades over (a dithered cross-fade, no pop): both subtrees are "
            "drawn, each on a complementary screen-space dither, and the shadow passes draw the new one only. A mesh "
            "whose material is a full shader or a custom material that is not alphaMode \"clip\", or that has "
            "subsurface scattering, switches at once. 0 (default) = a hard switch. 0..5. See "
            "MeshRenderer.lodCrossFade.")
        .range(0, 5)
        .asset_field(
            "hlodProxy", &LodGroup::hlodProxy, "mesh",
            "Project-relative path of the one mesh (a baked low-poly merge of the group) drawn instead of "
            "every child beyond hlodThreshold, in the local space of this entity (the group's matrix is applied). "
            "\"\" (default) = no proxy. The children stop being drawn, in the main pass and in the shadows, "
            "and their draw calls with them; the proxy casts the shadow. world.bake_hlod writes it.")
        .field(
            "hlodThreshold", &LodGroup::hlodThreshold,
            "Where the proxy takes over, in the unit of `mode`: metres from the camera in mode distance, a screen "
            "fraction 0..1 below which the proxy is drawn in mode screenSize, measured on the group's whole "
            "bounds like thresholds. It should be beyond the last thresholds entry (the farthest child level), so the "
            "proxy replaces the last level and not a nearer one. Needs hlodProxy; 0 (default) with a proxy is an "
            "error.")
        .range(0, 100000);

    r.add<Occluder>(
         "Occluder",
         "A solid that hides what is behind it from the camera, for the occlusion culling of dense scenes (a wall, a "
         "hill, the body of a building): the renderer rasterises it into a small depth buffer and does not draw the "
         "objects that the depth proves hidden. A cheap box is best; a mesh costs more. It hides, it is not drawn: "
         "give the entity a MeshRenderer to see it. The culling (M75.2) is described in docs/BIG_WORLDS_LOD.md, "
         "\"Occlusion\".",
         "3D")
        .enum_field("shape", &Occluder::shape, {"box", "mesh"},
                    "box (default): the box `size` and `center`. mesh: the triangles of `mesh` (or of the entity's "
                    "MeshRenderer.mesh when `mesh` is empty); keep it low-poly, under about 200 triangles.")
        .field("size", &Occluder::size,
               "Box shape: metres along the entity's local axes before Transform.scale, each above 0. Default [1, 1, "
               "1]. Make it a little smaller than the visible solid, so nothing visible is ever hidden.")
        .range(0, 100000)
        .field("center", &Occluder::center,
               "Box shape: where the box's centre is, in metres from the entity's origin along its local axes. "
               "Default [0, 0, 0].")
        .range(-100000, 100000)
        .asset_field("mesh", &Occluder::mesh, "mesh",
                     "Mesh shape: the mesh that is rasterised, a primitive name or a model path. \"\" (default) = the "
                     "entity's MeshRenderer.mesh. Ignored by the box shape.")
        .field("enabled", &Occluder::enabled, "false = this occluder hides nothing. Default true.");

    r.add<OcclusionArea>(
         "OcclusionArea",
         "A room of an interior, for portal culling (M75.2): a mesh whose world bounds touch this box belongs to the "
         "area (and also to area 0, \"outside\", unless its bounds lie wholly inside one box), and is drawn in the "
         "main pass only when one of its areas is reached: the camera is in it, or a chain of open OcclusionPortal "
         "entities in view leads to it. Area 0 is an area like any other. The camera starts in every area whose box "
         "holds it, and in both sides of every open portal whose box holds it. A scene with no OcclusionArea draws "
         "everything as usual. Shadows and Foliage are not culled. renderStats.portalsVisited and meshesCulledByArea "
         "count it (docs/BIG_WORLDS_LOD.md, \"Areas and portals\").",
         "3D")
        .field("size", &OcclusionArea::size,
               "Metres along the entity's local axes before Transform.scale, each above 0. Default [10, 4, 10].")
        .range(0, 100000)
        .field("areaId", &OcclusionArea::areaId,
               "1..65535: the id that OcclusionPortal.areaA and areaB name (0 is outside every area and is not valid "
               "here: the area is ignored with a warning). Two boxes with the same id count as one area (a room of "
               "several boxes). Default 1.")
        .range(1, 65535);

    r.add<OcclusionPortal>(
         "OcclusionPortal",
         "An opening between two OcclusionArea rooms (M75.2; a door, a window, an archway): what is seen through it "
         "from "
         "the first room is drawn in the second. The opening is a box of `size` centred on the entity; its -Z side "
         "faces areaA and its +Z side areaB. The camera's view walks (the same from both sides: areaA and areaB are "
         "informative) through the open portals whose box is in view, "
         "narrowing to each portal's screen rectangle. A portal with open false (a shut door) lets nothing "
         "through (docs/BIG_WORLDS_LOD.md, \"Areas and portals\").",
         "3D")
        .field("size", &OcclusionPortal::size,
               "Metres along the entity's local axes before Transform.scale: width, height and depth of the opening's "
               "box, each above 0. Default [2, 2, 0.2].")
        .range(0, 100000)
        .field("areaA", &OcclusionPortal::areaA,
               "The OcclusionArea.areaId on the entity's -Z side; 0 (default) = outside every area. An id that no "
               "OcclusionArea has is reported once in the log and the portal connects nothing.")
        .range(0, 65535)
        .field("areaB", &OcclusionPortal::areaB,
               "The OcclusionArea.areaId on the entity's +Z side; 0 (default) = outside every area. A portal with "
               "areaA equal to areaB does nothing.")
        .range(0, 65535)
        .field("open", &OcclusionPortal::open,
               "true (default) = the portal lets the view through. false = shut (a closed door): the areas behind it "
               "are hidden. A script opens and closes it at run time.");
}

// Feature::Terrain
static void register_terrain_components(TypeRegistry& r) {
    r.add<StreamingAnchor>(
         "StreamingAnchor",
         "Makes the world around this entity load and unload as it moves: a streamed scene is cut into cells (the "
         "`world.cells` command lists them), and the cells nearer than loadRadius to any enabled anchor are loaded, "
         "those farther than unloadRadius from all of them are unloaded. Put it on the player or on the camera. A "
         "scene with no anchor loads every cell. Streaming (M75.3): see "
         "docs/BIG_WORLDS_STREAMING.md, "
         "\"Streaming\".",
         "World")
        .field("loadRadius", &StreamingAnchor::loadRadius,
               "Metres: a cell whose bounds are nearer than this to the anchor is loaded. Measured on the plane of the "
               "streamed world: x and z for a world index whose dimension is \"3d\", x and y for \"2d\". Distances use "
               "absolute positions (the floating origin plus the local position), so a rebase of the floating origin "
               "never changes what is loaded. 1..1000000. Default 256.")
        .range(1, 1000000)
        .field("unloadRadius", &StreamingAnchor::unloadRadius,
               "Metres: a loaded cell whose bounds are farther than this from every anchor is unloaded. Must be above "
               "loadRadius (the gap keeps a cell on the border from flickering). 1..1000000. Default 320.")
        .range(1, 1000000)
        .field("priority", &StreamingAnchor::priority,
               "-100..100: when two anchors want cells loaded, the anchor with the higher priority gets its cells "
               "first. Default 0.")
        .range(-100, 100)
        .field("enabled", &StreamingAnchor::enabled, "false = this anchor loads nothing and keeps nothing loaded.");

    r.add<StreamedWorld>(
         "StreamedWorld",
         "Turns this scene into a streamed world: `world` names an index file (<name>.world.json: the cell size and, "
         "for "
         "each cell, its bounds and its scene file). The engine loads the cells near the enabled StreamingAnchor "
         "entities "
         "on the IO thread (a BackgroundLoader job per cell, several at once), adds each to the scene under a root "
         "entity "
         "named \"cell i,j\" and, when the anchors move away, destroys that root. Put it on ONE entity (the first "
         "enabled "
         "one is used). The cells' files are separate from this scene: scene.save never writes them. `world.cells` and "
         "`world.stream_status` say what is loaded; scripts hear the game events `cellLoaded` and `cellUnloaded` "
         "(world.on(\"cellLoaded\", (data, root) => ...); docs/BIG_WORLDS_STREAMING.md, \"Streaming\").",
         "World")
        .asset_field("world", &StreamedWorld::world, "any",
                     "Project-relative path of the world index, a *.world.json file. Read once when the scene starts "
                     "(or when this field changes). \"\" (default) = nothing is streamed.")
        .field(
            "enabled", &StreamedWorld::enabled,
            "true (default) = cells load around the anchors. false = no cell loads and the loaded ones are unloaded.")
        .field("maxLoadsInFlight", &StreamedWorld::maxLoadsInFlight,
               "1..16: how many cells are read at once; the rest wait, nearest to the highest-priority anchor first. "
               "Each cell is a BackgroundLoader job, so its files also share the frame's load budget "
               "(project loadBudgetMs; headless runs and tests count 4 units a frame). Default 2.")
        .range(1, 16)
        .field(
            "maxAppliesPerFrame", &StreamedWorld::maxAppliesPerFrame,
            "1..64: how many cells are added to the scene, plus cells removed from it, in one frame, on the main "
            "thread "
            "(a cell with thousands of entities costs milliseconds to add; unloads go first). Counts cells only: the "
            "frame's load budget limits the reading, not this. Default 1.")
        .range(1, 64)
        .field("keepLoaded", &StreamedWorld::keepLoaded,
               "Debug: true loads every cell and never unloads one, whatever the anchors say (to look at the whole "
               "world). It costs O(cells) per fixed tick, so leave it off in a game with a big index. "
               "Default false.")
        .field(
            "cameraLoadRadius", &StreamedWorld::cameraLoadRadius,
            "Metres, 0..1000000. Above 0 the active camera (the one with the lowest depth) is an anchor with this load "
            "radius and priority 0, besides the StreamingAnchor entities. Default 0: the camera is not an anchor.")
        .range(0, 1000000)
        .field(
            "cameraUnloadRadius", &StreamedWorld::cameraUnloadRadius,
            "Metres, 0..1000000: the unload radius of the camera anchor; must be above cameraLoadRadius. 0 (default) = "
            "1.25 times cameraLoadRadius.")
        .range(0, 1000000)
        .field("hlodDistance", &StreamedWorld::hlodDistance,
               "Metres, 0..1000000: a cell that is NOT loaded and lies within this distance of an anchor (or of the "
               "camera anchor) draws its HLOD proxy, the simplified mesh its index entry names (\"hlod\", written by "
               "world.bake_cell_hlods), so the horizon is not empty beyond the load radius. The proxy goes the frame "
               "the cell's entities appear and returns when they unload; it is a transient entity (\"hlod i,j\"): "
               "never saved. A cell's own hlod.maxDistance can only shorten this range. Proxies "
               "are read in the background; at most 512 are prepared at once (the nearest cells). It must exceed the "
               "load radius to show anything. 0 (default) = no proxy is drawn.")
        .range(0, 1000000);

    r.add<Terrain3D>(
         "Terrain",
         "A large landscape: a heightmap drawn as a mesh that coarsens with distance, painted with up to 8 material "
         "layers weighted by splat maps, with holes (caves, wells) and an automatic collider. It covers `size` metres "
         "centred on the entity. `terrain.create` makes one with its files, `terrain.sculpt`, `terrain.paint` and "
         "`terrain.holes` edit them. The renderer draws the heightmap as a quadtree of tiles (one 33 x 33 patch "
         "instanced per tile, coarser with distance, morphed so no crack shows), lit and shadowed like a MeshRenderer: "
         "each pixel blends the layers (albedo, normal map, roughness, metallic, normalScale, tileSize) by the "
         "weights of the splat maps (no map = layers[0] everywhere; a layer without a texture is a neutral grey), the "
         "holes are cut out of the surface, its shadow and its collider, and a ray passes through them. "
         "`render.supports` lists the limits of the GPU (\"limits\"). docs/BIG_WORLDS_TERRAIN.md, \"Terrain (M75.5)\".",
         "3D")
        .asset_field("heightmap", &Terrain3D::heightmap, "any",
                     "Project-relative 16-bit greyscale PNG or .r16 file (raw little-endian 16-bit): black is the "
                     "lowest sample, white (65535) is heightScale metres higher. A .r16 file is square: its side is "
                     "sqrt(bytes / 2) samples (1025 x 1025 is 2 101 250 bytes). The heightmap's resolution and `size` "
                     "are independent: a 1025-sample map over 2048 m gives a sample every 2 m, stretched over `size`. "
                     "\"\" (default) = a flat terrain at heightOffset.")
        .field("size", &Terrain3D::size,
               "[x, z] metres the heightmap covers, centred on the entity, before Transform.scale; each above 0 and "
               "at most 100000. Default [512, 512].")
        .range(0, kMaxTerrainSize)
        .field("heightScale", &Terrain3D::heightScale,
               "Metres of height of a white heightmap sample, 0..100000. Default 100.")
        .range(0, 100000)
        .field("heightOffset", &Terrain3D::heightOffset,
               "Metres added to every height after the scale (the height of a black sample), -100000..100000. "
               "Default 0.")
        .range(-100000, 100000)
        .field("splatMaps", &Terrain3D::splatMaps,
               "Array of at most 2 project-relative RGBA PNG paths (each its own size, 16 to 4096 a side): channel c "
               "(r, g, b, a) of map m weights layers[4 * m + c]. [] (default) = no painting, layer 0 covers the whole "
               "terrain. Drawn: the weights of the 8 channels are normalised to add up to 1 at every pixel and blended "
               "bilinearly.")
        .elements("string")
        .field("layers", &Terrain3D::layers,
               "Array of at most 8 material layers: {\"albedo\": \"terrain/grass.png\", \"normal\": "
               "\"terrain/grass_n.png\", \"tileSize\": 4, \"roughness\": 0.9, \"metallic\": 0, \"normalScale\": 1}. "
               "`albedo` (required) and `normal` are project-relative textures; `tileSize` is the metres one repeat of "
               "the textures covers (default 4, above 0); roughness and metallic 0..1 (defaults 0.9 and 0); "
               "normalScale 0..4 (default 1). `surface` names the ground a wheel meets on the layer (grass, gravel... "
               "as Collider3D.surface; none = asphalt). "
               "`displacementMap` (a height map), `displacementChannel` (\"r\"), `displacementScale` (metres from 0 to "
               "1, -100..100, default 0.05) and `displacementMiddle` (the value that does not move, 0.5) as "
               "MeshRenderer's: with Terrain.displacement the layer moves the ground. "
               "All the albedo textures must share one size (at most 4096 x 4096), and "
               "so must all "
               "the normal textures: the layers are packed into texture arrays (8 layers of separate textures would "
               "need more than the 16 sampler pairs a shader stage can read). A size that differs from the first "
               "layer's is an error naming both sizes (\"/layers/3/albedo\"); a texture that is missing or unreadable "
               "is said once and that layer stays a neutral grey (albedo) or flat (normal). Mipmaps are made. "
               "[] (default) = a plain grey terrain.")
        .elements("object")
        .asset_field(
            "holes", &Terrain3D::holes, "texture",
            "Project-relative greyscale PNG with one pixel per CELL of the terrain (the heightmap's samples - 1 a "
            "side, so a 513-sample terrain has a 512 x 512 mask; other sizes are resampled nearest): where a pixel is "
            "128 or more the terrain is cut open (no surface, no shadow, no collider; a ray, a ball or a character "
            "passes through; `terrain_sample` and `terrain_height_at` report no ground there): a cave mouth, a well. "
            "At a coarse level of detail a hole is decided per quad of cells, so a far hole can be a little larger or "
            "smaller. terrain.holes cuts and fills them and writes this file (255 = hole). \"\" (default) = no holes.")
        .field("lodQuality", &Terrain3D::lodQuality,
               "Multiplier of the distances where the terrain coarsens, measured in the terrain's own space (before "
               "Transform.scale): 2 = every level of detail reaches twice as far, so more and finer tiles are drawn; "
               "below 1 the finest level is not drawn at 0.5, the two finest at 0.25 (a coarser terrain at any "
               "distance). 0.1..4. Default 1.")
        .range(0.1f, 4)
        .field("castShadows", &Terrain3D::castShadows,
               "Cast shadows from shadow-casting lights. Tiles outside the camera still cast: the cascades see "
               "the whole terrain, at the levels of detail the camera chose. Default true.")
        .field("collision", &Terrain3D::collision,
               "true (default) = the terrain is a static physics body made from the heights it draws (a ray and a "
               "falling body meet the same surface, triangle for triangle), and a sculpt moves it. It needs no "
               "Collider3D; an entity that has its own Collider3D keeps that one. A RigidBody3D that is not static "
               "on the entity is refused. false = visual only. The collider copies the heights as 32-bit floats: "
               "67 MB at 4097 x 4097 samples.")
        .field("displacedCollision", &Terrain3D::displacedCollision,
               "true: the collider's samples (and so what a body rests on and a ray hits) include the relief of the "
               "layers' displacementMap, with heightBlend. It has the heightmap's resolution: each map is averaged to "
               "the spacing of the samples, so detail smaller than that is not there. The same on every platform. "
               "The relief is added whether displacement is on or not; false (default) = the heightmap alone.")
        .field("weatherResponse", &Terrain3D::weatherResponse,
               "0..1: how much the Weather's look shows on the ground (default 1): the layers darken and get shiny "
               "when wet (Weather wetness) and snow whitens the slopes that look up (snowCover, the same smooth ramp "
               "as every mesh: it starts at about 70 degrees from vertical and is full at 41). 0 turns the look off, "
               "0.5 is half as strong. The lightning flash is not scaled. With no Weather in the scene nothing "
               "changes. Drawn since M109.")
        .range(0, 1)
        .field(
            "lightChannels", &Terrain3D::lightChannels,
            "Bit mask of the light channels of the ground, bits 0..7 (-1 = every channel), as "
            "MeshRenderer.lightChannels: a Light lights the terrain only when its lightChannels share a bit with it. "
            "Default 1, the channel every light is on by default.")
        .range(-1, 255)
        .enum_field(
            "groundTexture", &Terrain3D::groundTexture, {"off", "on"},
            "on: the layers, the roads and the decals marked inGroundTexture are composed once into pages of a "
            "texture and the terrain reads them with one lookup, instead of blending its layers in every pixel "
            "every frame; a mesh with groundBlend fades into it. Only the pages a camera needs are made, a few a "
            "frame, and again where the terrain or what lies on it changes. Needs lit 3D. Default off "
            "(docs/rendering/RENDERING_GROUND.md).")
        .field("groundTexelsPerMetre", &Terrain3D::groundTexelsPerMetre,
               "Texels per metre of the ground texture at its finest (groundTexture on). Closer than that, the layers "
               "are blended per pixel again, faded in over one level. A terrain's texture has at most 16384 texels a "
               "side, which lowers it for a large terrain (512 m: 32). Default 32 (about 3 cm a texel).")
        .range(1, 256)
        .field("displacement", &Terrain3D::displacement,
               "true: the layers that have a displacementMap move the ground up and down near the camera: the tiles "
               "there get finer vertex grids (up to 32 times), and the height fades out from 0.7 to 1 times "
               "displacementDistance. Shadows, the depth prepass and foliage follow; the collider only with "
               "displacedCollision. The project setting render.terrainDisplacementTriangles limits the triangles it "
               "adds. Needs lodQuality 0.71 or more. Default false.")
        .field("displacementDistance", &Terrain3D::displacementDistance,
               "Metres from the camera, in the terrain's local space, within which displacement moves the ground, "
               "4 to 90 (at most half of the finest level's reach). Default 24.")
        .range(4, 90)
        .field("heightBlend", &Terrain3D::heightBlend,
               "0..1: how much the height of the layers' displacementMap shapes their blend (a layer without a map "
               "counts as the middle height): 0 (default) = the splat weights alone, 1 = the layer that stands out "
               "wins with a short transition, so stones show through sand. Colour and relief follow the same weights.")
        .range(0, 1);

    r.add<Foliage>(
         "Foliage",
         "Thousands of copies of a few meshes (grass, flowers, rocks) drawn with GPU instancing from a data file of "
         "positions, rotations, scales and mesh indices, with wind, a fade-out and LODs. `foliage.paint` and "
         "`foliage.scatter` write the file, `foliage.clear` empties it. One entity holds up to 16 meshes (every "
         "instance picks one by index): use several entities for kinds that need different settings (wind, fade). The "
         "renderer (M75.6) reads the file in the background and draws what it holds as soon as it is loaded (the "
         "format, the "
         "culling and the limits: docs/BIG_WORLDS_TERRAIN.md, \"Foliage\"). `foliage.undo` and `foliage.redo` step "
         "back and forward through the last edits of the three (an in-memory history).",
         "3D")
        .field("meshes", &Foliage::meshes,
               "Array of 1..16 meshes, each a primitive name or a project-relative model path (its LODs are used): "
               "[\"assets/models/grass.glb\", \"assets/models/flower.glb\"]. The instances file stores, for every "
               "instance, the index of its mesh in this array, so reordering the array changes which mesh each "
               "instance shows; an index past the end makes the file invalid. `foliage.scatter` writes "
               "all "
               "the meshes of its rule here. Default [\"cube\"].")
        .elements("string")
        .asset_field(
            "instances", &Foliage::instances, "any",
            "Project-relative data file with the instances (position, yaw, scale, mesh index and up direction of each; "
            "little-endian, versioned, up to 2000000 instances, docs/BIG_WORLDS_TERRAIN.md). Loaded in the background "
            "and again when the file changes on disk; a missing or invalid file draws nothing and is reported once. "
            "\"\" (default) = no instances, nothing drawn.")
        .field(
            "density", &Foliage::density,
            "0..1: the share of the instances that are drawn, thinned out in a fixed pseudo-random order by instance "
            "index (a quality setting: lowering it only removes instances and raising it brings the same ones "
            "back, so nothing flickers). Default 1.")
        .range(0, 1)
        .field("windStrength", &Foliage::windStrength,
               "Metres the top of an instance sways in the wind, 0..10; the base stays put (the mesh is sheared in its "
               "height, so a flat mesh sways its top edge). The phase depends on the instance position. 0 (default) = "
               "no wind.")
        .range(0, 10)
        .field("windFrequency", &Foliage::windFrequency, "Swings per second of the wind sway, 0..20. Default 0.5.")
        .range(0, 20)
        .field("sceneWind", &Foliage::sceneWind,
               "How much the scene's wind (SceneSettings.wind, with its gusts) bends the instances, 0..4. 1 (default) "
               "= the top of an instance leans 0.04 m for every m/s of wind at its place (at most 3 m), along the "
               "wind's horizontal direction, and flutters by a third of that at windFrequency swings per second; it "
               "adds to windStrength. 0 = the foliage ignores the wind. With no wind in the scene nothing changes. "
               "docs/OUTDOORS.md, \"Wind\".")
        .range(0, 4)
        .field("branchWind", &Foliage::branchWind,
               "How much the branches of a mesh with the wind channel (COLOR_1 of a model whose `tree` op wrote it) "
               "swing, 0..4 times the default (1). Meshes without the channel keep the shear of windStrength and "
               "sceneWind. The graphics preset's vegetationQuality draws it only at full. docs/OUTDOORS.md, "
               "\"Wind\".")
        .range(0, 4)
        .field("leafWind", &Foliage::leafWind,
               "How much the leaves of a mesh with the wind channel flutter, 0..4 times the default (1). The "
               "graphics preset's vegetationQuality draws it only at full.")
        .range(0, 4)
        .field("windStiffness", &Foliage::windStiffness,
               "0..1: how much of the sway the instances resist: 0 (default) = all of it, 1 = they stay still. "
               "Applies to both the shear of a mesh without the wind channel and the three levels of one with it.")
        .range(0, 1)
        .asset_field(
            "windMask", &Foliage::windMask, "any",
            "Project-relative 8-bit greyscale PNG with the wind of each 2 m cell of the entity's local x/z plane "
            "(foliage.paint_wind writes it next to the instances file): 255 = the full wind, 0 = still air; the "
            "wind-driven sway of an instance (windStrength, sceneWind, the branches and leaves) is multiplied by the "
            "cell it stands in. Pixel (i, j) covers local x from (i - width/2) * 2 and z from (j - height/2) * 2 "
            "metres; "
            "ground outside the picture has the full wind. Read once per load and again when the file changes, never "
            "per "
            "frame; at most 1024 x 1024 pixels. \"\" (default) = no mask. docs/BIG_WORLDS_TERRAIN.md, \"Foliage "
            "commands\".")
        .field(
            "pushRadius", &Foliage::pushRadius,
            "Metres around an actor (an entity with Foliage.pushTag, or with a CharacterController3D when the tag is "
            "empty) within which the plants bend away from it, 0..20. The lean is a pure function of the distance "
            "between the instance and the actor in that frame, smooth down to 0 at the radius: no state, so a replay "
            "shows the same picture. At most the 8 actors nearest to the camera push. 0 (default) = off. The "
            "graphics preset's vegetationQuality off holds every plant still. docs/BIG_WORLDS_TERRAIN.md, \"Wind "
            "zones and plants that step aside\".")
        .range(0, 20)
        .field("pushStrength", &Foliage::pushStrength,
               "How far the top of a plant bends away at the actor, in plant heights, 0..2: 0.5 (default) = the top "
               "moves half its height sideways (a flat lean of about 27 degrees). 0 = off. Needs pushRadius above 0.")
        .range(0, 2)
        .field("pushTag", &Foliage::pushTag,
               "The tag of the entities that push the plants (EntityInfo tags). \"\" (default) = every entity with a "
               "CharacterController3D.")
        .field(
            "impostorDistance", &Foliage::impostorDistance,
            "Metres from the camera beyond which an instance is drawn as the baked impostor of its mesh: for "
            "`meshes[i]` = \"assets/models/pine.glb\" the atlas `assets/models/pine.impostor.json` that "
            "`model.bake_impostor` writes next to the model (the same one MeshRenderer.impostor names); a mesh "
            "without that file keeps being drawn as a mesh. The switch cross-fades over a tenth of this distance "
            "(at least 1 m: from impostorDistance to impostorDistance + max(0.1 * impostorDistance, 1)) with the same "
            "dither as MeshRenderer, and the card then fades out between fadeStart and "
            "fadeEnd like a mesh; keep the band's end (impostorDistance + that) at or below fadeStart, or the "
            "distance fade cuts the cross-fade short and `factoria validate` warns. The impostor is a picture of the "
            "mesh at rest: it does not sway in the wind. "
            "Shadows follow castShadows, as for a MeshRenderer impostor. 0 (default) = never; above lodDistance "
            "and below fadeEnd, or `factoria validate` warns. 0..100000. docs/BIG_WORLDS_LOD.md, \"Impostors\".")
        .range(0, 100000)
        .field("lodDistance", &Foliage::lodDistance,
               "Metres from the camera beyond which an instance uses the next LOD of its mesh: for `meshes[i]` = "
               "\"assets/models/grass.glb\" the file `assets/models/grass.lod1.glb` (the name the model LOD chain bake "
               "gives its first level); "
               "without that file the instance keeps its mesh. 0.1..100000. Default 40.")
        .range(0.1f, 100000)
        .field("fadeStart", &Foliage::fadeStart,
               "Metres from the camera where instances start to fade out (a dithered fade in 8 steps), 0..100000. "
               "Default 80.")
        .range(0, 100000)
        .field("fadeEnd", &Foliage::fadeEnd,
               "Metres from the camera beyond which instances are not drawn at all; above fadeStart. 0..100000. "
               "Default 100.")
        .range(0, 100000)
        .field("castShadows", &Foliage::castShadows,
               "Whether the instances cast shadows. false (default): grass seldom needs them and they cost a lot.")
        .enum_field("cutoutShadow", &Foliage::cutoutShadow, {"hard", "soft", "auto"},
                    "The shadow-map shadow of the instances' cut-out parts, as MeshRenderer.cutoutShadow: hard "
                    "(default), soft, or auto (soft where alpha to coverage smooths the picture's edges). It needs "
                    "castShadows.");

    r.add<ScatterRule>(
         "ScatterRule",
         "The recipe `foliage.scatter` follows to fill the Foliage of this entity (or of the entity named by "
         "`terrain`'s) with instances: which meshes, how dense, on which slopes, heights and painted layers. The "
         "result depends only on the rule, the seed and the terrain, so the same rule scatters the same instances. "
         "The rule does nothing by itself; foliage.scatter runs it and foliage.paint takes its placement rules "
         "(M75.6, docs/BIG_WORLDS_TERRAIN.md, "
         "\"Foliage\").",
         "3D")
        .field("meshes", &ScatterRule::meshes,
               "Array of at most 16 {\"mesh\": path, \"weight\": number}: the meshes to scatter and their relative "
               "chances (weight above 0, default 1). The path is a primitive name or a model path. [] (default) = "
               "nothing to scatter.")
        .elements("object")
        .field("density", &ScatterRule::density,
               "Instances per square metre of ground, 0..100. Default 0.1 (one per 10 square metres).")
        .range(0, 100)
        .field("minSpacing", &ScatterRule::minSpacing,
               "Metres kept between two instances (a tree's crown); 0 (default) = they may touch. 0..1000.")
        .range(0, 1000)
        .field("slopeRange", &ScatterRule::slopeRange,
               "[min, max] degrees of the ground's slope where instances grow (0 is flat, 90 a wall), 0..90, min at "
               "most max. Default [0, 45].")
        .range(0, 90)
        .field("heightRange", &ScatterRule::heightRange,
               "[min, max] metres of the ground's height (world y) where instances grow, min at most max. Default "
               "[-100000, 100000] (everywhere).")
        .range(-100000, 100000)
        .field("scaleRange", &ScatterRule::scaleRange,
               "[min, max] of the random uniform scale of an instance, each above 0, min at most max. Default [0.8, "
               "1.2].")
        .range(0, 1000)
        .field("alignToNormal", &ScatterRule::alignToNormal,
               "0..1: how far an instance leans to the ground's normal. 0 (default) = upright, 1 = its up is the "
               "normal (moss on a cliff).")
        .range(0, 1)
        .field("layerMask", &ScatterRule::layerMask,
               "Bit mask of the Terrain.layers the ground must be painted with for an instance to grow (bit 0 = layer "
               "0 ... bit 7 = layer 7); -1 (default) = anywhere. -1..255.")
        .range(-1, 255)
        .field("seed", &ScatterRule::seed,
               "The random seed: the same rule and seed give the same instances. Default 1.")
        .field("terrain", &ScatterRule::terrain,
               "The entity with the Terrain to scatter on. Empty (default) = this entity's Terrain, or its parent's.");
}

void register_world_components(TypeRegistry& r, FeatureSet fs) {
    if (feature_on(fs, Feature::Mesh3D)) {
        register_mesh_world_components(r);
        register_shells_components(r);  // shells.cpp (M111.5)
    } else
        mark_feature_components_unavailable(r, Feature::Mesh3D);
    if (feature_on(fs, Feature::Terrain))
        register_terrain_components(r);
    else
        mark_feature_components_unavailable(r, Feature::Terrain);
}

}  // namespace fa
