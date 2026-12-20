// The game's commands on a VoxelVolume (M107.3d2): voxel.get_at, voxel.set_at, voxel.dig, voxel.fill_sphere and voxel.raycast. They
// are the `voxel` API of scripts (`fa.voxel` in "factoria"), so the player has them. The commands that create and edit a
// *.voxel.json DOCUMENT (voxel.create, voxel.set, voxel.sphere, ...) are in tools/authoring; the names here are different on purpose.
// Every edit goes through fa/scene/voxel_volume.h (the first one copies the document's frame into VoxelVolume.voxels); the meshes
// are built by Engine::fixed_step (update_voxel_volumes in engine.cpp), never here.
#include <array>
#include <cmath>
#include <format>

#include "engine_impl.h"
#include "fa/core/strings.h"
#include "fa/scene/voxel_volume.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

double round4(double v) { return std::round(v * 10000.0) / 10000.0; }
Json vec_json(Vec3 v) { return Json::array({round4(double(v.x)), round4(double(v.y)), round4(double(v.z))}); }
Json cell_json(VoxelCoord c) { return Json::array({c.x, c.y, c.z}); }

constexpr double kMaxCoord =
    1.0e9;  // cells and world numbers a command takes: beyond it is a mistake, never an overflow
constexpr double kMaxWorld = 1.0e7;

// The VoxelVolume of the argument `entity`.
Entity volume_entity(Engine::Impl& I, const Json& a, const char* command) {
    const Entity e = need_entity(I.world, a, "entity");
    if (!I.world.get<VoxelVolume>(e))
        throw CommandError(
            "invalid_argument", std::format("{}: '{}' has no VoxelVolume component.", command, I.world.id_of(e)),
            "Add one: scene.add_component {\"id\": \"" + I.world.id_of(e) +
                "\", \"component\": \"VoxelVolume\", \"data\": {\"document\": \"assets/models/castle.voxel.json\"}}.");
    return e;
}

// Throws the teaching error of a volume that has no cells to read (a document that cannot be loaded, no document and no cells), the
// one voxel.set_at gives. Call it after the volume was read once (voxel_volume_get syncs it).
void need_cells(Engine::Impl& I, Entity e, const char* command) {
    const VoxelVolumeInfo info = voxel_volume_info(*I.world.get<VoxelVolume>(e));
    if (info.valid) return;
    if (!info.error.empty())
        throw CommandError("invalid_argument", std::format("{}: {}", command, info.error),
                           "Fix the `document` path of the VoxelVolume of '" + I.world.id_of(e) +
                               "', or give it cells (a `voxels` array with sizeX, sizeY, sizeZ).");
    throw CommandError(
        "invalid_argument",
        std::format("{}: the VoxelVolume of '{}' has no cells to read: it has no document and no voxels.", command,
                    I.world.id_of(e)),
        "Set `document` to a *.voxel.json file (scene.set_component).");
}

// A [x, y, z] of finite numbers (|n| <= limit) in the argument `key`.
std::array<double, 3> triple_arg(const Json& a, const char* key, const char* command, double limit,
                                 const char* example) {
    const auto it = a.find(key);
    if (it == a.end() || !it->is_array() || it->size() != 3)
        throw CommandError("invalid_argument",
                           std::format("{}: `{}` must be [x, y, z], three numbers (/{}).", command, key, key), example);
    std::array<double, 3> v{};
    for (std::size_t i = 0; i < 3; ++i) {
        const Json& n = (*it)[i];
        if (!n.is_number() || !std::isfinite(n.get<double>()) || std::fabs(n.get<double>()) > limit)
            throw CommandError("invalid_argument",
                               std::format("{}: `{}`[{}] must be a finite number of at most {}, got {} (/{}/{}).",
                                           command, key, i, limit, describe_json_value(n), key, i),
                               example);
        v[i] = n.get<double>();
    }
    return v;
}

// The palette index in `key`: an integer 0..255 (1..255 when `allowZero` is false).
std::uint8_t value_arg(const Json& a, const char* key, const char* command, bool allowZero, bool required,
                       int fallback) {
    const auto it = a.find(key);
    if (it == a.end() || it->is_null()) {
        if (required)
            throw CommandError("invalid_argument", std::format("{}: `{}` is required (/{}).", command, key, key),
                               std::format("Example: \"{}\": 3 (a palette index, {}..255).", key, allowZero ? 0 : 1));
        return std::uint8_t(fallback);
    }
    const double v = it->is_number() ? it->get<double>() : std::nan("");
    if (!std::isfinite(v) || v != std::floor(v) || v < (allowZero ? 0.0 : 1.0) || v > 255.0)
        throw CommandError("invalid_argument",
                           std::format("{}: `{}` must be a whole palette index {}..255, got {} (/{}).", command, key,
                                       allowZero ? 0 : 1, describe_json_value(*it), key),
                           allowZero ? "0 removes the cell, 1..255 is a colour of the palette."
                                     : "To remove cells use voxel.dig; to fill with a colour give 1..255.");
    return std::uint8_t(v);
}

// The cell a command acts on: `cell` [x, y, z] (whole numbers), or `position`, the world point whose cell it is. Exactly one.
VoxelCoord cell_of(Engine::Impl& I, Entity e, const Json& a, const char* command) {
    const bool hasCell = a.contains("cell") && !a["cell"].is_null();
    const bool hasPos = a.contains("position") && !a["position"].is_null();
    if (hasCell == hasPos)
        throw CommandError(
            "invalid_argument",
            std::format("{}: give exactly one of `cell` and `position`, got {}.", command,
                        hasCell ? "both" : "neither"),
            std::format("`position` is a world point, `cell` the cell numbers. Example: {} {{\"entity\": \"wall\", "
                        "\"position\": [4, 1.5, -2]}}.",
                        command));
    const char* example = "Example: \"cell\": [3, 10, 4] (whole numbers).";
    if (hasCell) {
        const auto v = triple_arg(a, "cell", command, kMaxCoord, example);
        for (std::size_t i = 0; i < 3; ++i)
            if (v[i] != std::floor(v[i]))
                throw CommandError("invalid_argument",
                                   std::format("{}: `cell`[{}] must be a whole number, got {} (/cell/{}).", command, i,
                                               describe_json_value(a["cell"][i]), i),
                                   "A cell is addressed by whole numbers; use `position` for a point in the world.");
        return {int(v[0]), int(v[1]), int(v[2])};
    }
    const auto p = triple_arg(a, "position", command, kMaxWorld, "Example: \"position\": [4, 1.5, -2] (world metres).");
    VoxelVolume& vol = *I.world.get<VoxelVolume>(e);
    voxel_volume_get(vol, {0, 0, 0});  // reads the document: the space below knows its voxel size and pivot
    const VoxelSpace space = voxel_volume_space(vol, I.world.world_matrix(e));
    if (!space.valid)
        throw CommandError("invalid_argument",
                           std::format("{}: the transform of '{}' cannot be inverted.", command, I.world.id_of(e)),
                           "Give the entity a non-zero scale.");
    return voxel_world_to_voxel(space, Vec3{float(p[0]), float(p[1]), float(p[2])});
}

// The edit of a sphere: centre `position` (world), `radius` in world units.
Json sphere_edit(Engine::Impl& I, const Json& a, const char* command, bool dig) {
    const Entity e = volume_entity(I, a, command);
    const auto c = triple_arg(
        a, "position", command, kMaxWorld,
        std::format("Example: {} {{\"entity\": \"wall\", \"position\": [4, 1.5, -2], \"radius\": 0.5}}.", command)
            .c_str());
    const auto rit = a.find("radius");
    if (rit == a.end() || !rit->is_number() || !std::isfinite(rit->get<double>()) || rit->get<double>() < 0.0 ||
        rit->get<double>() > kMaxWorld)
        throw CommandError("invalid_argument",
                           std::format("{}: `radius` must be a number of world units from 0, got {} (/radius).",
                                       command, rit == a.end() ? std::string("nothing") : describe_json_value(*rit)),
                           "Example: \"radius\": 0.5. One cell is the VoxelVolume's voxelSize wide (0.1 by default).");
    const std::uint8_t value = dig ? std::uint8_t(0) : value_arg(a, "value", command, false, true, 1);
    VoxelVolume& vol = *I.world.get<VoxelVolume>(e);
    voxel_volume_get(vol, {0, 0, 0});
    const VoxelSpace space = voxel_volume_space(vol, I.world.world_matrix(e));
    const Vec3 centre{float(c[0]), float(c[1]), float(c[2])};
    Result<int> r = voxel_volume_sphere_world(vol, space, centre, float(rit->get<double>()), value);
    if (!r.ok())
        throw CommandError("invalid_argument", std::format("{}: {}", command, r.error().message), r.error().hint);
    return Json::object({{"changed", r.value()}, {"cell", cell_json(voxel_world_to_voxel(space, centre))}});
}

}  // namespace

void register_voxel_volume_commands(Engine& /*engine*/, Engine::Impl& I) {
    I.commands.add(
        {"voxel.get_at",
         "Read the palette index of one cell of a VoxelVolume in the scene (0 = empty). For a *.voxel.json file use "
         "voxel.info.",
         "Reads the cell of the VoxelVolume of `entity` that holds the world point `position`, or the cell `cell` "
         "[x, y, z] (give one). Result: {value, cell, inside}: `value` is the palette index (0 = empty; 0 also for a "
         "cell "
         "outside the volume, then `inside` is false). A volume that still shows its document is read from the "
         "document; a "
         "volume with no cells (a document that cannot be loaded, or none at all) is an error, as for voxel.set_at. "
         "These voxel.get_at, "
         "set_at, dig, fill_sphere and raycast commands act on a VoxelVolume in the running scene; to edit a "
         "*.voxel.json file use "
         "voxel.set, voxel.box, voxel.sphere ... (docs/modeling/MODELING_VOXELS.md). "
         "Example: voxel.get_at {\"entity\":\"wall\",\"position\":[4,1.5,-2]}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["entity"],"properties":{
               "entity":{"type":"string","description":"The entity (id or name) with the VoxelVolume component."},
               "position":{"type":"array","items":{"type":"number"},"minItems":3,"maxItems":3,"description":"World point [x, y, z] in metres; the cell that contains it. Give this or `cell`."},
               "cell":{"type":"array","items":{"type":"integer"},"minItems":3,"maxItems":3,"description":"Cell numbers [x, y, z] of the volume (y up). Give this or `position`."}}})"),
         true, "game"},
        [&I](const Json& a) {
            const Entity e = volume_entity(I, a, "voxel.get_at");
            const VoxelCoord cell = cell_of(I, e, a, "voxel.get_at");
            VoxelVolume& vol = *I.world.get<VoxelVolume>(e);
            const std::uint8_t v = voxel_volume_get(vol, cell);
            need_cells(I, e, "voxel.get_at");
            const VoxelVolumeInfo info = voxel_volume_info(vol);
            const bool inside = info.valid && cell.x >= 0 && cell.y >= 0 && cell.z >= 0 && cell.x < info.size.x &&
                                cell.y < info.size.y && cell.z < info.size.z;
            return Json::object({{"value", int(v)}, {"cell", cell_json(cell)}, {"inside", inside}});
        });

    I.commands.add(
        {"voxel.set_at", "Set one cell of a VoxelVolume to a palette index (0 digs it).",
         "Writes `value` into the cell that holds the world point `position`, or the cell `cell` [x, y, z] (give one), "
         "of the VoxelVolume of `entity`. The first edit copies the document's frame into the component, so a scene "
         "saved afterwards keeps the change (the *.voxel.json file itself is not changed: to edit the file use "
         "voxel.set). A cell outside the volume changes nothing. The chunks it touches are meshed again by the fixed "
         "steps: "
         "the fixed step that runs the edit (a script's) or the first one after it (a call from outside) starts the "
         "meshing, and the next step adopts the result before its physics: the new mesh is drawn and the collider is "
         "in the physics from that next step on. The editor's edit mode runs no fixed steps and meshes once per frame. "
         "Result: {changed, cell}: changed is 1 when the "
         "cell really changed, else 0. Example: "
         "voxel.set_at {\"entity\":\"wall\",\"position\":[4,1.5,-2],\"value\":5}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["entity","value"],"properties":{
               "entity":{"type":"string","description":"The entity (id or name) with the VoxelVolume component."},
               "position":{"type":"array","items":{"type":"number"},"minItems":3,"maxItems":3,"description":"World point [x, y, z] in metres. Give this or `cell`."},
               "cell":{"type":"array","items":{"type":"integer"},"minItems":3,"maxItems":3,"description":"Cell numbers [x, y, z] of the volume (y up). Give this or `position`."},
               "value":{"type":"integer","minimum":0,"maximum":255,"description":"Palette index to write: 0 = empty, 1..255 = a colour of the palette."}}})"),
         false, "game"},
        [&I](const Json& a) {
            const Entity e = volume_entity(I, a, "voxel.set_at");
            const VoxelCoord cell = cell_of(I, e, a, "voxel.set_at");
            const std::uint8_t value = value_arg(a, "value", "voxel.set_at", true, true, 0);
            Result<int> r = voxel_volume_set(*I.world.get<VoxelVolume>(e), cell, value);
            if (!r.ok()) throw CommandError("invalid_argument", "voxel.set_at: " + r.error().message, r.error().hint);
            return Json::object({{"changed", r.value()}, {"cell", cell_json(cell)}});
        });

    I.commands.add(
        {"voxel.dig", "Dig a round hole in a VoxelVolume at a world point.",
         "Empties every cell of the VoxelVolume of `entity` within `radius` world units of `position` (a sphere, in "
         "the "
         "volume's own scale: the radius is rounded to whole cells, at most 127, and a radius under half a cell digs "
         "the one cell at `position`; the radius before rounding is at most 127 cells, so 127.3 is refused). The "
         "chunks it touches are meshed again by the fixed steps (and their colliders rebuilt): the fixed step that "
         "runs the edit (a script's) or the first one after it (a call from outside) starts the meshing, and the next "
         "step adopts the result before its physics: the new mesh is drawn and the collider is in the physics from "
         "that next step on. The editor's edit mode runs no fixed steps and meshes once per frame. To edit a "
         "*.voxel.json file use voxel.sphere with value 0. Result: "
         "{changed, cell}: the number of cells emptied and the cell of the centre. Example: "
         "voxel.dig {\"entity\":\"wall\",\"position\":[4,1.5,-2],\"radius\":0.5}",
         parse_schema(
             R"({"type":"object","additionalProperties":false,"required":["entity","position","radius"],"properties":{
               "entity":{"type":"string","description":"The entity (id or name) with the VoxelVolume component."},
               "position":{"type":"array","items":{"type":"number"},"minItems":3,"maxItems":3,"description":"World point [x, y, z] in metres: the centre of the hole."},
               "radius":{"type":"number","minimum":0,"description":"Radius of the hole in world units (metres); at most 127 cells of the volume."}}})"),
         false, "game"},
        [&I](const Json& a) { return sphere_edit(I, a, "voxel.dig", true); });

    I.commands.add(
        {"voxel.fill_sphere", "Fill a ball of a VoxelVolume with one palette colour at a world point.",
         "Sets every cell of the VoxelVolume of `entity` within `radius` world units of `position` to `value` "
         "(1..255), "
         "empty cells included: it builds, where voxel.dig removes. The radius is rounded to whole cells (before "
         "rounding at most 127 cells: 127.3 is refused); cells outside the volume are ignored. The chunks it touches "
         "are meshed again by the fixed steps: the fixed step that runs the edit (a script's) or the first one after "
         "it (a call from outside) starts the meshing, and the next step adopts the result before its physics: the new "
         "mesh is drawn and the collider is in the physics from that next step on. The editor's edit mode runs no "
         "fixed steps and meshes once per frame. "
         "To edit a *.voxel.json file use voxel.sphere. Result: {changed, cell}: "
         "the number of cells that changed and the cell of the centre. Example: "
         "voxel.fill_sphere {\"entity\":\"wall\",\"position\":[4,1.5,-2],\"radius\":0.5,\"value\":4}",
         parse_schema(
             R"({"type":"object","additionalProperties":false,"required":["entity","position","radius","value"],"properties":{
               "entity":{"type":"string","description":"The entity (id or name) with the VoxelVolume component."},
               "position":{"type":"array","items":{"type":"number"},"minItems":3,"maxItems":3,"description":"World point [x, y, z] in metres: the centre of the ball."},
               "radius":{"type":"number","minimum":0,"description":"Radius of the ball in world units (metres); at most 127 cells of the volume."},
               "value":{"type":"integer","minimum":1,"maximum":255,"description":"Palette index of the cells (1..255). To remove cells use voxel.dig."}}})"),
         false, "game"},
        [&I](const Json& a) { return sphere_edit(I, a, "voxel.fill_sphere", false); });

    I.commands.add(
        {"voxel.raycast", "Shoot a ray at a VoxelVolume and report the first filled cell it enters.",
         "Casts a ray in the world from `origin` along `direction` (any length) up to `maxDistance` world units "
         "against the "
         "cells of the VoxelVolume of `entity`. Result: {hit: false} on a miss; else {hit: true, cell, before, value, "
         "distance, "
         "point, normal}: the filled `cell` and its palette `value`, the `before` cell the ray was in (where a block "
         "would be "
         "added), the world `distance` and `point` of the face hit and the world `normal` of that face (zero when the "
         "ray starts "
         "inside the cell). A volume with no cells is an error. A game command on a VoxelVolume in the scene: a "
         "*.voxel.json file has no "
         "ray command. Example: voxel.raycast "
         "{\"entity\":\"wall\",\"origin\":[0,2,0],\"direction\":[0,-1,0],\"maxDistance\":10}",
         parse_schema(
             R"({"type":"object","additionalProperties":false,"required":["entity","origin","direction"],"properties":{
               "entity":{"type":"string","description":"The entity (id or name) with the VoxelVolume component."},
               "origin":{"type":"array","items":{"type":"number"},"minItems":3,"maxItems":3,"description":"World point [x, y, z] the ray starts at."},
               "direction":{"type":"array","items":{"type":"number"},"minItems":3,"maxItems":3,"description":"World direction [x, y, z]; any length but not [0, 0, 0]."},
               "maxDistance":{"type":"number","exclusiveMinimum":0,"default":100,"description":"Longest ray in world units."}}})"),
         true, "game"},
        [&I](const Json& a) {
            const Entity e = volume_entity(I, a, "voxel.raycast");
            const char* example =
                "Example: voxel.raycast {\"entity\":\"wall\",\"origin\":[0,2,0],\"direction\":[0,-1,0]}.";
            const auto o = triple_arg(a, "origin", "voxel.raycast", kMaxWorld, example);
            const auto d = triple_arg(a, "direction", "voxel.raycast", kMaxWorld, example);
            if (d[0] == 0.0 && d[1] == 0.0 && d[2] == 0.0)
                throw CommandError("invalid_argument",
                                   "voxel.raycast: `direction` is [0, 0, 0], a ray needs a direction (/direction).",
                                   "Example: \"direction\": [0, -1, 0] shoots down.");
            double maxDistance = 100.0;
            if (a.contains("maxDistance") && !a["maxDistance"].is_null()) {
                const Json& m = a["maxDistance"];
                maxDistance = m.is_number() ? m.get<double>() : std::nan("");
                if (!std::isfinite(maxDistance) || maxDistance <= 0.0 || maxDistance > kMaxWorld)
                    throw CommandError("invalid_argument",
                                       std::format("voxel.raycast: `maxDistance` must be a number above 0 (at most "
                                                   "{}), got {} (/maxDistance).",
                                                   kMaxWorld, describe_json_value(m)),
                                       "Example: \"maxDistance\": 50.");
            }
            VoxelVolume& vol = *I.world.get<VoxelVolume>(e);
            voxel_volume_get(vol, {0, 0, 0});
            need_cells(I, e, "voxel.raycast");
            const VoxelSpace space = voxel_volume_space(vol, I.world.world_matrix(e));
            if (!space.valid)
                throw CommandError(
                    "invalid_argument",
                    std::format("voxel.raycast: the transform of '{}' cannot be inverted.", I.world.id_of(e)),
                    "Give the entity a non-zero scale.");
            const VoxelVolumeHit h =
                voxel_volume_raycast(vol, space, Vec3{float(o[0]), float(o[1]), float(o[2])},
                                     Vec3{float(d[0]), float(d[1]), float(d[2])}, float(maxDistance));
            if (!h.hit) return Json::object({{"hit", false}});
            return Json::object({{"hit", true},
                                 {"cell", cell_json(h.cell)},
                                 {"before", cell_json(h.before)},
                                 {"value", int(h.value)},
                                 {"distance", round4(double(h.distance))},
                                 {"point", vec_json(h.point)},
                                 {"normal", vec_json(h.normal)}});
        });

    declare_command_capabilities(I.commands, {
                                                 {"voxel.get_at", capability_sets::reads()},
                                                 {"voxel.set_at", capability_sets::changes_state()},
                                                 {"voxel.dig", capability_sets::changes_state()},
                                                 {"voxel.fill_sphere", capability_sets::changes_state()},
                                                 {"voxel.raycast", capability_sets::reads()},
                                             });
}

}  // namespace fa
