#include "fa/authoring/authoring.h"

#include "authoring_internal.h"
#include "fa/runtime/command_extension.h"

namespace fa::authoring {

namespace {

// What every Engine gets: one call per file of commands, in this order. A file that moves here from the runtime adds its line
// to the group of its area.
void register_authoring_commands(Engine& engine) {
    Engine::Impl& impl = engine.runtime_impl();

    // project settings
    register_project_secret_commands(engine, impl);  // project.create_storage_secret

    // scenes, prefabs
    register_scene_file_commands(engine, impl);
    register_prefab_override_commands(engine, impl);  // prefab.overrides, prefab.revert, prefab.apply
    register_scene_clipboard_commands(engine, impl);  // scene.copy_entities, scene.paste_entities

    // animation, rigs
    register_anim_commands(engine, impl);                // anim.create_clip, anim.set_keys, anim.list, anim.check, ...
    register_animator_authoring_commands(engine, impl);  // animator.create, animator.get, animator.set_state, ...
    register_bones_commands(engine, impl);               // bones.create, skin.bind, skin.auto_weights, skin.set_weights
    register_soft_body_commands(engine, impl);           // softbody.outline_from_sprite
    register_ragdoll_commands(engine, impl);             // ragdoll.create
    register_vehicle_commands(engine, impl);             // vehicle.create, vehicle.apply_preset
    register_timeline_authoring_commands(
        engine,
        impl);  // timeline.create, timeline.add_track, timeline.set_keys, timeline.check, ...
    register_voxel_commands(impl.commands, &impl.world);  // voxel.create, voxel.set, voxel.box, voxel.restore, ...
    register_level_doc_commands(impl.commands);     // level.create, level.add_brush, level.move, level.restore, ...
    register_world_map_doc_commands(engine, impl);  // biomes.create, worldmap.create
    register_daycycle_authoring_commands(engine, impl);  // daycycle.create
    register_weather_authoring_commands(engine, impl);   // weather.create
    register_dialogue_authoring_commands(engine, impl);  // dialogue.check, dialogue.fix_ids, dialogue.restore
    register_data_authoring_commands(
        engine,
        impl);  // data.create, data.set, data.add, data.remove, data.import_csv, data.check, ...
    // effects, meshes
    register_vfx_review_commands(engine, impl);    // vfx.check, vfx.budget, vfx.filmstrip
    register_crowd_budget_commands(engine, impl);  // crowd.budget
    register_mesh_commands(engine, impl);  // mesh.create, mesh.update, mesh.destroy, mesh.save, mesh.list, mesh.info
    register_bake_cache_commands(engine, impl);  // model.bake_cache
    // reflection probes
    register_probe_commands(engine, impl);  // probe.bake
    // lightmaps
    register_lightmap_commands(engine,
                               impl);  // lightmap.bake, lightmap.bake_start, lightmap.bake_status, lightmap.bake_cancel
    // big worlds (M75 stubs)
    register_big_world_commands(engine, impl);         // terrain.*, foliage.*, ...
    register_foliage_atlas_commands(engine, impl);     // foliage.pack_atlas
    register_foliage_cut_commands(engine, impl);       // foliage.cut_cards
    register_foliage_wind_commands(engine, impl);      // foliage.paint_wind
    register_displacement_commands(engine, impl);      // assets.bake_displacement
    register_tilemap_split_commands(engine, impl);     // tilemap.split_cells
    register_tilemap_from_map_commands(engine, impl);  // tilemap.from_map
    register_world_split_commands(engine, impl);       // world.split_cells, world.merge_cells
    register_hlod_commands(engine, impl);              // world.bake_hlod, world.bake_cell_hlods
    // levels
    register_ascii_level_commands(engine, impl);
    register_map_import_commands(engine, impl);
    register_level_progress_commands(engine, impl);  // level.check_progression
    register_level_roles_commands(engine, impl);     // level.roles
    register_level_check_commands(engine, impl);     // level.check
    register_level_kit_commands(engine, impl);       // level.kit_fit
}

}  // namespace

void install() { register_command_extension("authoring", register_authoring_commands); }

void register_document_commands(CommandRegistry& registry) {
    register_voxel_commands(registry, nullptr);
    register_level_doc_commands(registry);
}

}  // namespace fa::authoring
