// The files of fa_authoring that register commands. Each defines one function with this shape, in namespace fa, and
// src/authoring.cpp calls it from the extension. A command file moved here from engine/runtime/src keeps its code and its
// register_<area>_commands name; it includes "authoring_internal.h" (which pulls in "fa/runtime/internal/engine_impl.h": Engine::Impl, need_entity,
// set_component, read_ascii_sample; engine tools only) instead of "engine_impl.h".
#pragma once

#include "fa/runtime/internal/engine_impl.h"

namespace fa {

void register_scene_file_commands(Engine& engine,
                                  Engine::Impl& impl);  // scene_file_commands.cpp: prefab.save, scene.format
void register_prefab_override_commands(
    Engine& engine,
    Engine::Impl& impl);  // prefab_override_commands.cpp: prefab.overrides, prefab.revert, prefab.apply
// scene_file_commands.cpp: the entity JSON prefab.apply writes for a child added under an instance (see there).
Json prefab_child_json(const World& w, Entity child, std::vector<std::string>& notes);
void register_scene_clipboard_commands(
    Engine& engine,
    Engine::Impl& impl);  // scene_clipboard_commands.cpp: scene.copy_entities, scene.paste_entities
void register_ascii_level_commands(Engine& engine,
                                   Engine::Impl& impl);  // level_commands.cpp: scene.import_ascii, scene.ascii_edit
void register_map_import_commands(
    Engine& engine,
    Engine::Impl& impl);  // map_import_commands.cpp: scene.import_map (Tiled and LDtk maps)

void register_anim_commands(Engine& engine,
                            Engine::Impl& impl);  // anim_commands.cpp (+ anim_view_commands.cpp): anim.*
void register_animator_authoring_commands(
    Engine& engine,
    Engine::Impl& impl);  // animator_commands.cpp: animator.create, .set_state, ...
// The project files (scripts, scenes, prefabs, timelines) that write `word` as a string (anim_graph_check.cpp): a text
// search, so it says what mentions a name, not what uses it.
std::vector<std::string> project_files_quoting(const std::string& word);
// derived_provenance.cpp: completes the assets.json record of a file made out of the asset files `inputs` (vehicle.create,
// model.bake_cache) with what their records say: origin, ai, license, author, attribution, source, provider, model and
// date. An input with no record is "imported" and claims nothing else; names that are not files are skipped, and with
// none left the record stays as it was.
void inherit_provenance(Json& provenance, const std::vector<std::string>& inputs);
Json animator_graph_get(Engine::Impl& impl, const Json& args);  // animator_commands.cpp: animator.get
// anim_graph_check.cpp: anim.check's findings for {graph} or {entity}, each with a `fix` command where there is one.
Json check_animation_graph(Engine::Impl& impl, const Json& args);
void register_timeline_authoring_commands(
    Engine& engine,
    Engine::Impl& impl);  // timeline_commands.cpp: timeline.create, timeline.add_track, timeline.check, ...
// voxel_commands.cpp: voxel.create, voxel.set, voxel.box, ... They read and write project files; `world` (may be null)
// gives an import its limits.
void register_voxel_commands(CommandRegistry& registry, const World* world);
// level_doc_commands.cpp: level.create, level.add_brush, level.move, ... They read and write project files only.
void register_level_doc_commands(CommandRegistry& registry);
void register_world_map_doc_commands(Engine& engine,
                                     Engine::Impl& impl);  // world_map_doc_commands.cpp: biomes.create, worldmap.create
void register_daycycle_authoring_commands(Engine& engine,
                                          Engine::Impl& impl);  // daycycle_commands.cpp: daycycle.create
void register_weather_authoring_commands(Engine& engine,
                                         Engine::Impl& impl);  // weather_commands.cpp: weather.create
void register_dialogue_authoring_commands(
    Engine& engine,
    Engine::Impl& impl);  // dialogue_commands.cpp: dialogue.check, dialogue.fix_ids, dialogue.restore
void register_data_authoring_commands(
    Engine& engine,
    Engine::Impl&
        impl);  // data_commands.cpp: data.create, data.set, data.add, data.remove, data.rename_row, data.import_csv, ...
void register_bones_commands(Engine& engine, Engine::Impl& impl);    // bones_commands.cpp: bones.create, skin.*
void register_ragdoll_commands(Engine& engine, Engine::Impl& impl);  // ragdoll_commands.cpp: ragdoll.create
void register_vehicle_commands(Engine& engine,
                               Engine::Impl& impl);  // vehicle_commands.cpp: vehicle.create, vehicle.apply_preset
void register_soft_body_commands(Engine& engine,
                                 Engine::Impl& impl);  // soft_body_commands.cpp: softbody.outline_from_sprite
void register_vfx_review_commands(Engine& engine,
                                  Engine::Impl& impl);  // vfx_review_commands.cpp: vfx.check, vfx.budget, vfx.filmstrip
void register_crowd_budget_commands(Engine& engine, Engine::Impl& impl);  // crowd_budget_commands.cpp: crowd.budget
void register_level_progress_commands(Engine& engine,
                                      Engine::Impl& impl);  // level_progress_commands.cpp: level.check_progression
void register_level_roles_commands(Engine& engine, Engine::Impl& impl);  // level_roles_command.cpp: level.roles
void register_level_check_commands(Engine& engine, Engine::Impl& impl);  // level_check_command.cpp: level.check
void register_level_kit_commands(Engine& engine, Engine::Impl& impl);    // level_kit_commands.cpp: level.kit_fit
void register_mesh_commands(
    Engine& engine,
    Engine::Impl& impl);  // mesh_commands.cpp: mesh.create, mesh.update, mesh.destroy, mesh.save, mesh.list, mesh.info

void register_lightmap_commands(
    Engine& engine,
    Engine::Impl&
        impl);  // lightmap_commands.cpp: lightmap.bake, lightmap.bake_start, lightmap.bake_status, lightmap.bake_cancel

void register_project_secret_commands(
    Engine& engine,
    Engine::Impl& impl);  // project_secret_commands.cpp: project.create_storage_secret

void register_probe_commands(Engine& engine, Engine::Impl& impl);       // probe_commands.cpp: probe.bake
void register_bake_cache_commands(Engine& engine, Engine::Impl& impl);  // bake_cache_commands.cpp: model.bake_cache

// big_world_commands.cpp: registers the big-world authoring commands (terrain3d_commands.cpp, foliage_commands.cpp).
void register_big_world_commands(Engine& engine, Engine::Impl& impl);
// tilemap_split_commands.cpp: tilemap.split_cells (a tilemap cut into the chunk cells of a streamed 2D world).
void register_tilemap_split_commands(Engine& engine, Engine::Impl& impl);
// tilemap_from_map_commands.cpp: tilemap.from_map (a 2D overworld Tilemap from a painted map, M112).
void register_tilemap_from_map_commands(Engine& engine, Engine::Impl& impl);
// terrain_from_map_commands.cpp: terrain.from_map (a 3D Terrain, rivers, lakes and scatter rules from a painted map, M112; called by
// register_big_world_commands).
void register_terrain_from_map_commands(Engine& engine, Engine::Impl& impl);
// world_split_commands.cpp: world.split_cells, world.merge_cells (a scene cut into the cells of a streamed world and back).
void register_world_split_commands(Engine& engine, Engine::Impl& impl);
// hlod_commands.cpp: world.bake_hlod (the merged, simplified proxy mesh of a LodGroup), world.bake_cell_hlods (one proxy per cell
// of a world index).
void register_hlod_commands(Engine& engine, Engine::Impl& impl);
// terrain3d_commands.cpp: terrain.create, terrain.sculpt, terrain.paint, terrain.holes, terrain.generate, terrain.save,
// terrain.undo, terrain.redo.
void register_terrain3d_commands(Engine& engine, Engine::Impl& impl);
// spline_terrain_commands.cpp: terrain.apply_spline, terrain.remove_spline (a Spline flattens or carves a Terrain; called by register_big_world_commands).
void register_spline_terrain_commands(Engine& engine, Engine::Impl& impl);
// water_commands.cpp: water.add_river, water.add_lake, water.add_ocean (called by register_big_world_commands; the runtime has water.sample).
void register_water_commands_authoring(Engine& engine, Engine::Impl& impl);
// foliage_commands.cpp: foliage.scatter, foliage.paint, foliage.clear, foliage.undo, foliage.redo (called by register_big_world_commands).
void register_foliage_commands(Engine& engine, Engine::Impl& impl);
// foliage_atlas_commands.cpp: foliage.pack_atlas (leaf and grass textures of the Foliage species in one atlas; M111.3).
void register_foliage_atlas_commands(Engine& engine, Engine::Impl& impl);
// foliage_cut_commands.cpp: foliage.cut_cards (the quads of foliage cards of a .glb cut to the picture's alpha; M111.4a).
void register_foliage_cut_commands(Engine& engine, Engine::Impl& impl);
// foliage_wind_commands.cpp: foliage.paint_wind (the wind mask of a Foliage; M111.2c).
void register_foliage_wind_commands(Engine& engine, Engine::Impl& impl);
void register_displacement_commands(Engine& engine, Engine::Impl& impl);

}  // namespace fa
