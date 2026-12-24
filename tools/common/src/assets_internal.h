// Private declarations shared by the sources of assets.import and assets.slice_sheet (assets_*.cpp) and by the asset
// checks of project.validate (validate_assets.cpp). Nothing here is part of the fa_tooling API (that is
// fa/tooling/asset_import.h).
//
//   assets_import.cpp    the command assets.import: where a file goes, what is recorded, the plain copy of the formats
//                        the engine reads as they are
//   assets_aseprite.cpp  Aseprite -> sprite sheet PNG with clips          assets_obj.cpp  OBJ (+ MTL) -> glTF
//   assets_vox.cpp       MagicaVoxel .vox -> a voxel document
//   assets_sheet.cpp     the command assets.slice_sheet                   assets_fbx.cpp  FBX -> glb (fbx_*.cpp)
//   assets_video.cpp     mp4/mov/webm... -> MPEG-1 .mpg through ffmpeg
//   assets_mmd.cpp       PMX, PMD -> glb (mmd_*.cpp)    assets_vmd.cpp  VMD -> a clip
//   assets_abc.cpp       Alembic -> glb or a .fageo geometry cache (abc_archive, abc_scene, GeoCacheWriter of fa_authoring)
//   assets_usd.cpp       USD (.usda, .usdc, .usdz) -> glb (usd_*.cpp)
#pragma once

#include <array>
#include <cstdint>
#include <filesystem>
#include <functional>
#include <initializer_list>
#include <map>
#include <memory>
#include <optional>
#include <set>
#include <span>
#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/import_limits.h"
#include "fa/core/math.h"
#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/runtime/project.h"
#include "fa/scene/gltf_validate.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/character_kit.h"
#include "fa/scene/model_uv.h"
#include "fa/tooling/model_morph.h"
#include "fa/tooling/validate.h"

namespace fa::assets_detail {

namespace stdfs = std::filesystem;

// ---- what an importer produces ---------------------------------------------------------------------------

// A large output an importer has already written next to where it goes (a geometry cache: gigabytes never sit in
// memory); assets.import moves it into place, and it is removed when that does not happen.
struct StagedFile {
    stdfs::path path;
    std::uint64_t bytes = 0;
    ~StagedFile();
};

struct OutFile {
    std::string path;  // project-relative destination, forward slashes
    std::vector<std::uint8_t> bytes;
    std::shared_ptr<StagedFile> staged{};  // set: the file is this one, and `bytes` is empty
    // One file for every import that needs it (the stock toon shader): one that is there is the project's and is kept.
    bool shared = false;
};

struct ImportOutput {
    std::vector<OutFile> files;  // files[0] is the asset itself, the others its sidecars (the textures of a model)
    Json sheet;                  // the `sheet` entry of files[0] (null = none)
    Json details;                // importer-specific facts for the result
    std::vector<std::string> warnings;
    std::vector<std::string> nextSteps;
    Json document;             // a layered image document to save (and bake) once the files are written; null = none
    std::string documentPath;  // where: project-relative, ending in .image.json; it bakes to files[0]
    Json provenance;           // what the file says about itself (author, licence), for assets.json; null = nothing
};

struct ImportRequest {
    stdfs::path source;             // absolute path of the file to import
    std::string dest;               // project-relative path of files[0] (the folder of the sidecars)
    int columns = 0;                // aseprite: columns of the sheet (0 = ceil(sqrt(frames)))
    bool flat = false;              // aseprite: one PNG sprite sheet and its `sheet` entry, no image document
    std::string clipName;           // gif: the name of the clip of the sheet ("" = the file's name)
    std::string timing;             // gif: "exact" (a frame that shows longer is repeated) or "average"; "" = "exact"
    std::string layer;              // exr: the layer, part or channel to keep ("" = the file as it is)
    double scale = 1.0;             // fbx, usd: multiplies the file's unit; abc: metres per unit
    std::string upAxis, frontAxis;  // fbx, abc, usd: "x", "-x", "y"... ("" = the file's; abc: up "y", front "z")
    std::vector<std::string> skip;  // fbx, usd: parts to leave out
    std::map<std::string, std::string> variants;  // usd: set name or "/Prim{set}" -> the variant to take
    ImportLimits
        limits;  // the project's "importLimits" (fa/core/import_limits.h): checked before anything is allocated
    // glTF, GLB: what the findings of the import compare a skinned model with (project_skin_budgets); empty = defaults.
    std::vector<GltfSkinBudget> skinBudgets;
    // Alembic (assets_abc.cpp, docs/assets/ASSETS_GEOMETRY_CACHE.md).
    double fps = 0.0;                                // sampling rate; 0 = the file's own
    std::optional<std::array<long long, 2>> frames;  // first and last frame number at that rate
    double precision = 1e-4;                         // metres: the position step of a geometry cache
    bool explicitDest = false;                       // the caller named `path`
    bool scaleGiven = false;                         // pmx, pmd: the caller gave `scale` (else 0.08)
    std::string model;                               // vmd: the project-relative .glb the motion is for
    std::string projectDir;                          // vmd: where `model` is read, as project_file takes it
    stdfs::path destFile;                            // absolute path of `dest`; empty: large outputs stay in memory
    // Without overwrite: whether a project-relative file is already there, asked as soon as the result is known.
    std::function<bool(const std::string&)> taken;
};

Result<ImportOutput> import_aseprite(const ImportRequest& request);
// import_aseprite on the bytes of the file (request.source only names it in errors): what the fuzz target `aseprite` calls.
Result<ImportOutput> import_aseprite_bytes(const std::vector<std::uint8_t>& bytes, const ImportRequest& request);
// A MagicaVoxel .vox file -> a voxel document `request.dest` (<name>.voxel.json; assets_vox.cpp, docs/assets/ASSETS_IMPORT.md, "MagicaVoxel").
Result<ImportOutput> import_vox(const ImportRequest& request);
// import_vox on the bytes of the file (request.source only names it in errors): what the fuzz target `vox` calls.
Result<ImportOutput> import_vox_bytes(const std::vector<std::uint8_t>& bytes, const ImportRequest& request);
// An animated GIF -> one PNG sprite sheet with a clip (assets_gif.cpp, docs/assets/ASSETS_IMPORT.md, "GIF").
Result<ImportOutput> import_gif(const ImportRequest& request);
// What assets.import does, for the commands that are an importer of one format (assets.import_gif): `a` has assets.import's keys.
Json import_asset_file(const std::string& projectDir, const Json& a);
Result<ImportOutput> import_obj(const ImportRequest& request);
// The OBJ reader without the file system: `objText` is the OBJ; a `mtllib` line reads `*mtlText` (and looks for no texture)
// when it is not null, otherwise the .mtl next to request.source. What import_obj runs; the fuzz target `obj` calls it.
Result<ImportOutput> import_obj_text(const std::string& objText, const ImportRequest& request,
                                     const std::string* mtlText);
// An FBX (binary or ASCII 7.x) -> a .glb, its textures and a prefab for its cameras and lights (assets_fbx.cpp,
// docs/assets/ASSETS_IMPORT.md, "FBX"). Textures are looked up next to request.source.
Result<ImportOutput> import_fbx(const ImportRequest& request);
// import_fbx on the bytes of the file (request.source only names it in errors, and its folder is where textures are
// looked for: a bare name reads no file): what the fuzz target `fbx` calls.
Result<ImportOutput> import_fbx_bytes(const std::vector<std::uint8_t>& bytes, const ImportRequest& request);
// A USD file (.usda text, .usdc binary or .usdz package) -> a .glb, its textures and a prefab for its cameras and
// lights (assets_usd.cpp, docs/assets/ASSETS_USD.md). Layers and textures are looked up next to request.source.
Result<ImportOutput> import_usd(const ImportRequest& request);
// import_usd on the bytes of the file (request.source only names it in errors, and its folder is where the files it
// names are looked for: a bare name reads no file): what the fuzz targets `usda`, `usdc` and `usdz` call.
Result<ImportOutput> import_usd_bytes(const std::vector<std::uint8_t>& bytes, const ImportRequest& request);
// A VRM character (.vrm, or a .glb with the VRM extension) -> a .glb at rest, its materials and a prefab
// (assets_vrm.cpp, docs/assets/ASSETS_CHARACTERS.md, "VRM").
Result<ImportOutput> import_vrm(const ImportRequest& request);
// import_vrm on the bytes of the file (request.source only names it in errors): what the fuzz target `vrm` calls.
Result<ImportOutput> import_vrm_bytes(const std::vector<std::uint8_t>& bytes, const ImportRequest& request);
// The JSON chunk of a binary glTF (.glb) held in `bytes`; `file` names it in the error (assets_import.cpp).
Result<std::string> glb_json(const std::vector<std::uint8_t>& bytes, const std::string& file);
// A MikuMikuDance motion (.vmd) -> a factoria.anim3d/1 clip for the imported model `request.model`, or the clip and
// prefab of a camera (assets_vmd.cpp, docs/assets/ASSETS_CHARACTERS.md, "MMD").
Result<ImportOutput> import_vmd(const ImportRequest& request);
// import_vmd on the bytes of the motion: `model` gives the JSON of the model's .glb and is called only when the motion
// moves bones or morphs. What the fuzz target `vmd` calls.
Result<ImportOutput> import_vmd_bytes(const std::vector<std::uint8_t>& bytes, const ImportRequest& request,
                                      const std::function<Result<Json>()>& model);
// A MikuMikuDance model (.pmx 2.0/2.1, .pmd 1.0) -> a .glb at rest, its toon materials and a prefab (assets_mmd.cpp,
// docs/assets/ASSETS_CHARACTERS.md, "MMD"). Textures are read from the model's folder.
Result<ImportOutput> import_pmx(const ImportRequest& request);
Result<ImportOutput> import_pmd(const ImportRequest& request);
// The same on the bytes of the file (request.source only names it in errors, and its folder is where textures are looked
// for): what the fuzz targets `pmx` and `pmd` call.
Result<ImportOutput> import_pmx_bytes(const std::vector<std::uint8_t>& bytes, const ImportRequest& request);
Result<ImportOutput> import_pmd_bytes(const std::vector<std::uint8_t>& bytes, const ImportRequest& request);
// The "Show it / Play it" line of a file of that kind (assets_import.cpp).
std::vector<std::string> default_next_steps(const std::string& path);
// An Alembic file -> a .glb with a clip when no mesh deforms, else a .fageo geometry cache (assets_abc.cpp).
Result<ImportOutput> import_abc(const ImportRequest& request);
// import_abc on the bytes of the file (request.source only names it in errors): what the fuzz target `abc` calls.
Result<ImportOutput> import_abc_bytes(const std::vector<std::uint8_t>& bytes, const ImportRequest& request);
Result<ImportOutput> import_video(const ImportRequest& request);
// Converts the video `source` (mp4, mov, webm, ... anything ffmpeg reads) to the MPEG-1 video + MP2 audio program stream the engine
// plays, written to `dest` (assets_video.cpp; the same call import_video makes). Needs ffmpeg (`set_video_ffmpeg` overrides the
// lookup in tests): without it the error says how to install it or convert by hand. A frame rate MPEG-1 lacks gets a second try at
// 30 fps; the picture is at most 1280 wide; the run is cut after 10 minutes. On failure `dest` is not left behind.
Result<void> convert_video_to_mpg(const stdfs::path& source, const stdfs::path& dest);

// ---- sprite sheets ---------------------------------------------------------------------------------------

struct SheetClip {
    std::string name;
    int firstFrame = 0;
    int lastFrame = 0;
    double fps = 10;
    bool loop = true;
    std::optional<std::array<double, 2>>
        pivot;  // [x, y] in 0..1 of the frame: this clip's own pivot (overrides the sheet's)
};

// The `sheet` entry of assets.json (schemas/assets.schema.json) for a grid of `frames` frames. `padding` is the transparent
// gutter around every cell (written only when above 0); `pivot` the pivot of every frame (written only when given).
Json sheet_entry(int columns, int rows, int frameWidth, int frameHeight, int frames,
                 const std::vector<SheetClip>& clips, int padding = 0,
                 std::optional<std::array<double, 2>> pivot = std::nullopt);
// How to play `sheet` (a sheet_entry) from the image `texture`: the Sprite and SpriteAnimator settings, one line each.
std::vector<std::string> sheet_next_steps(const std::string& texture, const Json& sheet, double fps);

// The colour of the four corners of `image` when they are all the same fully opaque colour (to within a few levels,
// which a JPEG-era solid background has): the sign of a background that should be transparent.
std::optional<std::array<std::uint8_t, 3>> opaque_corner_color(const Image& image);

// ---- rasterizing SVG text (assets_svg.cpp) ---------------------------------------------------------------

struct SvgRaster {
    Image image;          // straight-alpha RGBA, transparent where nothing is drawn
    double svgWidth = 0;  // the size the SVG declares
    double svgHeight = 0;
};
// The picture of the SVG `text` in a `w` x `h` image (the SVG fitted inside, aspect kept, centred; a 0 side follows the
// SVG's proportions, both 0 is the SVG's own size), then the painterly `style` ("none" or one of image_style_names()) at
// `styleStrength` with `seed`. The core of assets.rasterize_svg and assets.animate_svg. Warnings (features nanosvg does not
// draw) are appended to `warnings`. Throws CommandError for text that is not a drawable SVG, or ("too_large") one whose shapes
// and paths are more than maxNodes, or whose path points are more than maxVertices, of `limits` (the project's importLimits).
SvgRaster rasterize_svg_text(const std::string& text, int w, int h, const std::string& style, double styleStrength,
                             std::uint32_t seed, std::vector<std::string>& warnings, const ImportLimits& limits = {});

// ---- procedural textures (assets_texture.cpp) -----------------------------------------------------------

// The picture of a texture whose `args` are the picture arguments of assets.generate_texture (preset, width, height, seed,
// color, accent, scale, roughness, tileable, vignette, vignetteWidth, angle and the planks fields; no path, overwrite, author
// or normalMap): straight-alpha RGBA. An image document's procedural layer calls this. Errors (CommandError, code
// invalid_argument) read "<command> <pointer>/<key>: <what>"; the arguments the preset ignores are added to `warnings`.
Image procedural_texture_image(const Json& args, const std::string& command, const std::string& pointer,
                               std::vector<std::string>& warnings);
// Only the checks of procedural_texture_image, without painting (used when a document is loaded).
void check_procedural_texture_args(const Json& args, const std::string& command, const std::string& pointer);

void register_slice_sheet_command(CommandRegistry& registry, const std::string& projectDir);
void register_pack_atlas_command(CommandRegistry& registry, const std::string& projectDir);
void register_draw_icon_command(CommandRegistry& registry, const std::string& projectDir);
void register_draw_capsules_command(CommandRegistry& registry, const std::string& projectDir);
void register_synth_sound_command(CommandRegistry& registry, const std::string& projectDir);
void register_sfx_commands(
    CommandRegistry& registry,
    const std::string&
        projectDir);  // sfx.render, sfx.bake, sfx.tweak, sfx.family, sfx.preset, sfx.info (assets_sfx.cpp)
void register_vfx_commands(CommandRegistry& registry,
                           const std::string& projectDir);  // vfx.create, vfx.edit (assets_vfx.cpp, docs/PARTICLES.md)
void register_texture_command(CommandRegistry& registry, const std::string& projectDir);      // assets.generate_texture
void register_svg_command(CommandRegistry& registry, const std::string& projectDir);          // assets.rasterize_svg
void register_animate_svg_command(CommandRegistry& registry, const std::string& projectDir);  // assets.animate_svg
void register_preview_sheet_command(CommandRegistry& registry, const std::string& projectDir);  // assets.preview_sheet
void register_gif_commands(CommandRegistry& registry,
                           const std::string& projectDir);  // assets.export_gif, assets.import_gif
void register_check_art_command(CommandRegistry& registry, const std::string& projectDir);  // assets.check_art
void register_check_set_command(CommandRegistry& registry, const std::string& projectDir);  // assets.check_set
void register_style_commands(CommandRegistry& registry,
                             const std::string& projectDir);  // style.ignore, style.set_role (style_commands.cpp)
void register_reference_brief_command(
    CommandRegistry& registry,
    const std::string& projectDir);  // style.reference_brief (style_reference_brief.cpp)
void register_bake_sheet_command(CommandRegistry& registry, const std::string& projectDir);  // assets.bake_sheet
void register_bake_directions_command(CommandRegistry& registry,
                                      const std::string& projectDir);                        // assets.bake_directions
void register_bake_stack_command(CommandRegistry& registry, const std::string& projectDir);  // assets.bake_stack
void register_contact_sheet_command(CommandRegistry& registry, const std::string& projectDir);  // assets.contact_sheet
void register_review_commands(CommandRegistry& registry,
                              const std::string& projectDir);  // review.sheet, review.pick, review.list, review.info
void register_review_compare_command(CommandRegistry& registry,
                                     const std::string& projectDir);  // review.compare (review_compare.cpp)
void register_preview_scene_command(CommandRegistry& registry,
                                    const std::string& projectDir);  // assets.preview_in_scene
void register_music_commands(
    CommandRegistry& registry,
    const std::string& projectDir);  // music.* (assets_music.cpp, assets_music_edit.cpp, docs/MUSIC.md)
void register_audio_doc_commands(
    CommandRegistry& registry,
    const std::string&
        projectDir);  // audio.info, audio.render, audio.bake, audio.create, audio.edit (assets_audio_doc.cpp)
void register_model_commands(
    CommandRegistry& registry,
    const std::string& projectDir);  // model.info, model.bake, model.create, model.edit (assets_model.cpp)
void register_model_outline_command(CommandRegistry& registry,
                                    const std::string& projectDir);  // model.from_outline (assets_model_outline.cpp)
// The model.create command itself, for the commands that write a document they made (assets_model.cpp).
Json model_create_command(const std::string& projectDir, const Json& args);
void register_building_commands(
    CommandRegistry& registry,
    const std::string& projectDir);  // building.generate (assets_building.cpp, docs/modeling/MODELING_SHAPES.md)
void register_voxel_bake_commands(CommandRegistry& registry,
                                  const std::string& projectDir);  // voxel.bake (voxel_bake.cpp, docs/MODELING.md)
void register_level_bake_commands(
    CommandRegistry& registry,
    const std::string& projectDir);  // level.bake (level_bake.cpp, docs/modeling/MODELING_LEVELS.md)
void register_rock_commands(
    CommandRegistry& registry,
    const std::string& projectDir);  // rock.create_set (assets_rock.cpp, docs/modeling/MODELING_SHAPES.md)
void register_cliff_commands(
    CommandRegistry& registry,
    const std::string& projectDir);  // rock.cliff (assets_cliff.cpp, docs/modeling/MODELING_SHAPES.md)
void register_level_to_model_command(
    CommandRegistry& registry,
    const std::string& projectDir);  // level.to_model (level_to_model.cpp, docs/modeling/MODELING_LEVELS.md)
void register_spline_bake_commands(
    CommandRegistry& registry,
    const std::string& projectDir);  // spline.bake_mesh (assets_spline_bake.cpp, docs/modeling/MODELING_SPLINES.md)
void register_rig_commands(
    CommandRegistry& registry,
    const std::string&
        projectDir);  // rig.templates, rig.info, rig.create, rig.fit, rig.bake (assets_rig.cpp, docs/RIGGING.md)
void register_skin3d_commands(
    CommandRegistry& registry,
    const std::string&
        projectDir);  // skin3d.info, auto, set, add, smooth, normalize, limit, mirror, clear, preview (assets_skin3d.cpp, docs/RIGGING.md)
void register_anim3d_commands(
    CommandRegistry& registry,
    const std::string& projectDir);  // anim3d.* and ik3d.* (assets_anim3d.cpp, docs/ANIMATION.md)
void register_anim3d_extra_commands(
    CommandRegistry& registry,
    const std::string& projectDir);  // more anim3d.* commands (assets_anim3d_extra.cpp, docs/ANIMATION.md)
void register_rig2d_commands(
    CommandRegistry& registry,
    const std::string&
        projectDir);  // rig2d.templates, rig2d.create, rig2d.split (assets_rig2d.cpp, docs/animation/ANIMATION_2D.md)
void register_anim2d_commands(
    CommandRegistry& registry,
    const std::string&
        projectDir);  // anim2d.generators, anim2d.generate (assets_anim2d.cpp, docs/animation/ANIMATION_2D.md)
void register_kit_commands(
    CommandRegistry& registry,
    const std::string&
        projectDir);  // kit.check, kit.random, kit.compose (assets_kit.cpp, docs/animation/ANIMATION_KITS.md)
void register_sprite_commands(
    CommandRegistry& registry,
    const std::string& projectDir);  // sprite.generators, sprite.generate, sprite.restore (assets_sprite_generate.cpp)
void register_anim3d_clean_command(CommandRegistry& registry,
                                   const std::string& projectDir);  // anim3d.clean (assets_anim3d_clean.cpp)
void register_anim3d_additive_commands(
    CommandRegistry& registry,
    const std::string& projectDir);  // anim3d.make_additive, aim_offset (assets_anim3d_additive.cpp)
void register_anim3d_marker_commands(
    CommandRegistry& registry,
    const std::string& projectDir);  // anim3d.sync_markers, mirror, blend_space (assets_anim3d_markers.cpp)
void register_anim3d_motion_db_commands(
    CommandRegistry& registry,
    const std::string& projectDir);  // anim3d.motion_db, anim3d.motion_db_info (assets_anim3d_motion_db.cpp)
void register_model_uv_command(CommandRegistry& registry,
                               const std::string& projectDir);  // model.uv (assets_model_uv.cpp)
void register_model_face_command(CommandRegistry& registry,
                                 const std::string& projectDir);  // model.face (assets_model_face.cpp)
void register_model_morph_commands(CommandRegistry& registry,
                                   const std::string& projectDir);  // model.morph.* (assets_model_morph.cpp)
void register_model_morph_face_command(
    CommandRegistry& registry,
    const std::string& projectDir);  // model.morph.face (assets_model_morph_face.cpp)
// What model.morph.add and model.morph.face share (assets_model_morph.cpp).
namespace model_morph_detail {
std::string morph_doc_path(const std::string& arg);  // the model document under assets/, or a CommandError
Json read_document(const std::string& projectDir, const std::string& rel);
// Parses the document; `mentionNothingWritten` adds "Nothing was written." to the error.
ModelDoc parse_document(const Json& json, const std::string& rel, bool mentionNothingWritten);
ModelBuild build_base(const std::string& projectDir, const std::string& rel, const ModelDoc& doc);
Json info_json(const ModelMorphInfo& i);
Json budgets_json(std::size_t targets);
// A document with morphs and gameReady `merge` cannot bake (welding changes the vertex count): a CommandError naming `command`.
void reject_merge_with_morphs(const char* command, const ModelDoc& doc, const std::string& rel);
// Writes the document (the lock-free write the model.* commands use) and bakes an existing .glb again.
void write_and_bake(const std::string& projectDir, const std::string& rel, const Json& json, const Json& args,
                    Json& result, std::vector<std::string>& steps);
}  // namespace model_morph_detail
void register_model_texture_commands(
    CommandRegistry& registry,
    const std::string&
        projectDir);  // model.texture, model.decal, model.palette, model.bake_maps (assets_model_texture.cpp)
void register_model_eyes_commands(
    CommandRegistry& registry, const std::string& projectDir);  // model.preview, model.check (assets_model_preview.cpp)
// model.preview itself (a sheet of views of `a.path` or `a.document`), for a command that draws previews as part of its work.
Json model_preview_json(const std::string& projectDir, const Json& a);
// One shaded view (side x side px) of the model document `rel` with knob values `knobs` ({name: value}, may be empty), for the
// review sheet. A CommandError when the document cannot be built (invalid_document, failed, not_found).
struct ModelThumbnail {
    Image picture;
    std::size_t triangles = 0;
    Vec3 size{};
    Json knobs;  // {name: value} of every knob of the document, as drawn
};
ModelThumbnail render_model_thumbnail(const std::string& projectDir, const std::string& rel, const Json& knobs,
                                      int side);
// The mesh the game gets from the document of `a.path` (or `a.document`, with `a.knobs`), as model.preview draws it: the evaluated
// document with its gameReady origin and merge applied. `command` names the caller in errors. A CommandError when the document cannot
// be built (invalid_argument, invalid_document, failed, not_found).
struct LoadedModelMesh {
    std::string label;  // the path, or "document"
    MeshData mesh;
    Json knobs;            // {name: value} of every knob of the document, as drawn (null when it has none)
    bool shipped = false;  // the mesh is the one the document's gameReady settings give
};
LoadedModelMesh load_model_mesh(const char* command, const std::string& projectDir, const Json& a);
// model.compare_reference itself (`a` as the command's arguments), for a command that measures a model as part of its work.
Json model_compare_reference_json(const std::string& projectDir, const Json& a);
void register_model_compare_command(
    CommandRegistry& registry,
    const std::string& projectDir);  // model.compare_reference (assets_model_compare.cpp)
void register_model_hair_commands(CommandRegistry& registry,
                                  const std::string& projectDir);  // model.hair_cards (assets_model_hair.cpp)
void register_tree_command(CommandRegistry& registry, const std::string& projectDir);  // tree.create (assets_tree.cpp)
void register_model_variants_command(CommandRegistry& registry,
                                     const std::string& projectDir);  // model.variants (assets_model_variants.cpp)
void register_model_import_clean_command(
    CommandRegistry& registry, const std::string& projectDir);  // model.import_clean (assets_model_import.cpp)
// The `knobs` argument of model.bake, model.preview and model.info ({name: value}, replaces the defaults of the document's knobs); empty when
// absent. Fails with invalid_argument when it is not an object.
ModelKnobValues model_knobs_arg(const char* command, const Json& a);
// The document's knobs as JSON for the model.* results: name, type, default, value, range, choices, doc and where each is used.
Json model_knobs_json(const ModelDoc& doc);
// assets.validate_model (assets_validate_model.cpp): a glTF/GLB file checked for faults, each finding with a fix.
void register_validate_model_command(CommandRegistry& registry, const std::string& projectDir);
// The findings and counts of a validation as JSON ({errors, warnings, infos, findings}), for the command and for the import's `details`.
Json gltf_validate_json(const GltfValidateReport& report);
// validate_gltf on the bytes of the project's model `rel` (UTF-8, project-relative): the buffers a .gltf names are read
// from the project, under options.limits.
GltfValidateReport validate_model_bytes(const std::string& projectDir, const std::string& rel,
                                        const std::vector<std::uint8_t>& bytes, GltfValidateOptions options);
// The skin budgets (fa/scene/gltf_validate.h) of `platforms`, or of those factoria.json lists, or of every platform when
// it lists none: factoria.json "budgets" over the defaults of each platform's class.
std::vector<GltfSkinBudget> project_skin_budgets(const std::string& projectDir,
                                                 std::vector<std::string> platforms = {});
// A warning for each skin budget a model among `files` (project-relative) is over, and for a skin over the 512 joints the
// renderer draws: the message and fix of assets.validate_model. A model that cannot be read is skipped here.
void check_skin_budgets(const std::string& projectDir, const std::vector<GltfSkinBudget>& budgets,
                        const std::vector<std::string>& files, std::vector<ValidationIssue>& warnings);
void register_model_impostor_command(CommandRegistry& registry,
                                     const std::string& projectDir);  // model.bake_impostor (model_impostor.cpp)
Json model_uv_report_json(
    const ModelUvReport&
        report);  // the measurements of a uv section as JSON (model.uv, and `uv` in the model.* measurements)
// The same for the `uv` of a build (which must have one), with `seamInSight` measured on its mesh.
Json model_build_uv_json(const ModelBuild& build);
void register_audio_commands(CommandRegistry& registry,
                             const std::string& projectDir);  // assets.generate_loop, assets.convert_audio
void register_subset_font_command(CommandRegistry& registry, const std::string& projectDir);
void register_image_commands(CommandRegistry& registry,
                             const std::string& projectDir);  // image.bake, image.save (image_doc_commands.cpp)
// M114: each registers nothing until its package adds its commands.
void register_model_paint_commands(CommandRegistry& registry,
                                   const std::string& projectDir);  // model.paint.* (assets_model_paint.cpp)
void register_material_check_commands(
    CommandRegistry& registry, const std::string& projectDir);  // material.check, presets (material_check_commands.cpp)
void register_model_retopo_command(CommandRegistry& registry,
                                   const std::string& projectDir);  // model.retopo (assets_model_retopo.cpp)
void register_image_material_command(CommandRegistry& registry,
                                     const std::string& projectDir);  // image.to_material (image_material_commands.cpp)
void register_vector_commands(CommandRegistry& registry,
                              const std::string& projectDir);  // vector.* (vector_commands.cpp, docs/VECTOR.md)
void register_vector_rig_command(CommandRegistry& registry,
                                 const std::string& projectDir);  // vector.to_rig (vector_rig.cpp)
void register_vector_trace_command(CommandRegistry& registry,
                                   const std::string& projectDir);  // vector.trace (vector_trace.cpp)
void register_vector_edit_commands(
    CommandRegistry& registry, const std::string& projectDir);  // vector.add, nodes, set... (vector_edit_commands.cpp)

// Title text as a tightly cropped transparent image (assets_draw_icon.cpp: the rasterizer of assets.draw_icon's text
// layers), the largest that fits maxW x maxH; `outline` (or null) draws an outline around the letters. A project font is
// read from the VFS project root (hold a ProjectRootGuard). Throws CommandError for an unreadable font or empty text.
Image draw_title_logo(const std::string& text, const std::string& font, const Color& fill, const Color* outline,
                      int maxW, int maxH);

// ---- assets.optimize_skin (skin_optimize.cpp) -----------------------------------------------------------

// What to do to a model's skin: the command's arguments, assets.import's `skin` and the import setting of the same name.
struct SkinOptimize {
    int maxInfluences = 0;  // joints a vertex keeps at most; 0 = as they are
    bool pruneJoints = false;
    bool any() const { return maxInfluences > 0 || pruneJoints; }
};
// {"maxInfluences": 1..8, "pruneJoints": bool} (null = nothing), or a CommandError naming `command` and `pointer`.
SkinOptimize skin_optimize_setting(const char* command, const Json& v, const std::string& pointer);
// Every node name the project names somewhere (a component field, a clip track, a script string), with where.
std::map<std::string, std::string> skin_names_in_use(const std::string& projectDir);
struct SkinOptimizeOutput {
    bool changed = false;            // false: nothing to do, `file` is empty
    std::vector<std::uint8_t> file;  // the .glb or .gltf
    std::vector<std::uint8_t> bin;   // .gltf only: its one buffer, named `binName`
    Json report;                     // {skins, influences, verticesReduced, largestWeightDropped}
};
// The bytes of the buffer a .gltf names by `uri`, or nothing when it cannot be read.
using SkinSidecars = std::function<std::optional<std::vector<std::uint8_t>>(const std::string& uri)>;
// `rel` names the file in errors; `inUse` (skin_names_in_use) keeps joints from being pruned.
Result<SkinOptimizeOutput> optimize_skin_file(const std::vector<std::uint8_t>& bytes, const std::string& rel,
                                              const std::string& binName, const SkinOptimize& options,
                                              const std::map<std::string, std::string>& inUse,
                                              const ImportLimits& limits, const SkinSidecars& sidecar);
void register_optimize_skin_command(CommandRegistry& registry, const std::string& projectDir);

// ---- project.validate (validate_assets.cpp) --------------------------------------------------------------

// Texture sizes, file weights and the store limits, over the files an export ships. Adds warnings.
void check_shipped_assets(const std::string& projectDir, std::vector<ValidationIssue>& warnings);
// Every glTF/glb under assets/ must find the textures and buffers its uris name: adds errors.
void check_model_files(const std::string& projectDir, std::vector<ValidationIssue>& errors);
// The textures Sprites draw (project-relative): fully transparent images, and backgrounds that should be transparent.
void check_sprite_textures(const std::string& projectDir, const std::set<std::string>& textures,
                           std::vector<ValidationIssue>& warnings);

// ---- painterly styles (assets_style.cpp) -----------------------------------------------------------------

// The values of `style` of assets.rasterize_svg: "none", "watercolor", "ink", "inkwash", "paper".
const std::vector<std::string>& image_style_names();
// Paints the look of `style` onto a rasterized picture (straight-alpha RGBA): wobbling edges, pooled pigment, granulation,
// an ink line, paper tooth. `strength` is 0..1. Deterministic: the same pixels, style, strength and seed give the same result.
void apply_image_style(Image& image, const std::string& style, double strength, std::uint32_t seed);

// ---- recipes (assets_recipe.cpp) -------------------------------------------------------------------------

// The `provenance.recipe` of a made asset (schemas/assets.schema.json): `command`, the `args` that make the same bytes
// again (the caller makes paths project-relative and `seed` explicit) and the project files it read, `inputs`
// (project-relative), each with its SHA-256 now. Throws CommandError for an input that cannot be read.
Json make_recipe(const std::string& projectDir, const std::string& command, Json args,
                 const std::vector<std::string>& inputs);
// The `args` of a recipe from the arguments the command was called with: a copy of `a` without `overwrite` (assets.regenerate
// sets it itself) and with `set` applied on top (the normalized project-relative paths and the values the command chose: the
// seed actually used, the default path from factoria.json). A null value in `set` removes the key.
Json recipe_args(const Json& a, std::initializer_list<std::pair<const char*, Json>> set);
// `rel` as the project-relative path a recipe records (forward slashes, no "./"); `rel` itself when it is not a project path.
std::string recipe_path(const std::string& rel);

// What became of the files a recipe read, now: the paths whose hash differs from the recipe's (`changed`) and the ones that
// no longer exist or cannot be read (`missing`). An asset is stale when any input changed.
struct RecipeCheck {
    std::vector<std::string> changed;
    std::vector<std::string> missing;
    Json
        compared;  // array: every input the check read, {path, sha256} (the recorded hash, which the file still has unless it is in `changed`), and the style values it compared
    bool stale() const { return !changed.empty(); }
    bool ok() const { return changed.empty() && missing.empty(); }
};
// A recipe can also record `context`: values read from assets.json rather than from a file. Today `styleMusicLufs`, the loudness the style
// guide asked of music when a song was rendered with `mixer.master.loudness: "style"` (null: it set none). check_recipe reports it in
// `changed` as "assets.json (style.audio.loudnessLufs.music)" when the style guide says something else now. `styleTexelsPerUnit` is the same for the
// texel density a model document's `uv` section took from the style guide ("assets.json (style.texelsPerUnit)").
RecipeCheck check_recipe(const std::string& projectDir, const Json& recipe);
// style.audio.loudnessLufs.music of the project's assets.json, if the style guide sets it.
std::optional<double> style_music_loudness(const std::string& projectDir);
// Records `target` (null: none) as recipe.context.styleMusicLufs.
void add_style_loudness_context(Json& recipe, const std::optional<double>& target);
// style.texelsPerUnit of the project's assets.json, if the style guide sets it (a model document's `uv` section uses it as its density).
std::optional<double> style_texels_per_unit(const std::string& projectDir);
// Records `value` (null: none) as recipe.context.styleTexelsPerUnit; check_recipe reports "assets.json (style.texelsPerUnit)" in `changed` when the
// style guide says something else now.
void add_style_texels_context(Json& recipe, const std::optional<double>& value);
// style.palette of the project's assets.json as colours (empty when the style guide has none): the "style" palette of a model document's
// `vertexColors` section.
std::vector<Vec4> style_palette_colors(const std::string& projectDir);
// Records the palette (as "#rrggbb" strings; an empty one as null) as recipe.context.stylePalette; check_recipe reports "assets.json (style.palette)" in
// `changed` when the style guide has another palette now.
void add_style_palette_context(Json& recipe, const std::vector<Vec4>& palette);
// The recipe of an assets.json entry (`provenance.recipe`), or null when it has none or it is malformed (no command).
Json recipe_of(const Json& entry);

// ---- the recipe inside a baked PNG (assets_recipe.cpp) ----------------------------------------------------

// The PNG text key under which a baked picture carries its recipe: the same JSON as `provenance.recipe` in assets.json, so the
// picture says how it was made even when it is copied to another project (assets.inspect reads it, assets.regenerate uses it
// when assets.json has no recipe for the file).
inline constexpr const char* kPngRecipeKey = "factoria.recipe";
// Every maker of a picture writes the chunk. assets.regenerate runs a recipe taken from a picture only for the makers whose
// written files can be listed from the arguments alone (kPngRecipeMakers): a copied picture is not trusted to pick the command,
// nor the files it overwrites.
inline constexpr std::array<std::string_view, 15> kPngRecipeMakers = {
    "assets.bake_sheet",      "assets.slice_sheet",      "assets.pack_atlas", "assets.animate_svg",
    "assets.rasterize_svg",   "assets.generate_texture", "assets.draw_icon",  "image.bake",
    "assets.bake_directions", "image.tileset.extract",   "sprite.generate",   "kit.compose",
    "assets.bake_stack",      "image.make_seamless",     "image.synthesize"};
// Writers of the chunk whose recipe is shown by assets.inspect but never run from a picture: their output names (every
// store/capsules/** file, a rig's prefab and parts, a retopology's maps, which depend on what the source has)
// are not fixed by the arguments of one picture.
inline constexpr std::array<std::string_view, 3> kPngRecipeShownOnly = {"assets.draw_capsules", "vector.to_rig",
                                                                        "model.retopo"};
bool is_png_recipe_maker(std::string_view command);
// The arguments a recipe taken from a picture may carry for `command` (the rest is refused with its JSON pointer), and the ones the
// command has but that write more files (a prefab, extra layers) and so are refused too. A test keeps both equal to the command's
// input schema.
struct PngRecipeKeys {
    std::vector<std::string> allowed, refused;
};
PngRecipeKeys png_recipe_keys(std::string_view command);
// The largest PNG that assets.inspect and assets.regenerate read to find its chunk.
inline constexpr std::uintmax_t kPngRecipeMaxBytes = std::uintmax_t(1) << 30;
// Whether the recipe taken from the PNG `wanted` is safe to run: a command of kPngRecipeMakers, with only the arguments it lists, the
// files it writes (computed from the arguments with the maker's own defaults) include `wanted` and no other file that exists, and every
// path stays inside the project. Empty `reason` when it is; else what is wrong, the JSON pointer into the recipe and, for a command
// that must be run by hand, the hint.
struct PngRecipeRefusal {
    std::string reason;
    std::string pointer;
    std::string hint;
};
PngRecipeRefusal png_recipe_refusal(const std::string& projectDir, const Json& recipe, const std::string& wanted);

// Output paths the makers and png_recipe_refusal share, so a recipe is judged by what the maker would really write.
// A project path under assets/ ending in .png (what a sheet, picture or texture maker writes); fails like the maker, with `what`
// ("sheet") and an `example` in the message.
std::string checked_assets_png(const std::string& path, const char* command, const char* what, const char* example);
// A folder under assets/ (a set of pictures, sprite.generate kind creature_parts); fails like the maker. Not a .png path.
std::string checked_assets_folder(const std::string& path, const char* command, const char* what, const char* example);
// assets.pack_atlas: the picture and the frame table (`tableArg` empty: beside the picture, with .json).
struct AtlasPaths {
    std::string out, table;
};
AtlasPaths atlas_paths(const std::string& outArg, const std::string& tableArg);
// assets.bake_directions (assets_bake_directions.cpp): every file the arguments write, as {JSON pointer into the arguments, project path}:
// the sheet of each variant (`out`, or <out>_<variant>.png) and, with `prefab`, its prefab. Throws CommandError like the command when
// the arguments are not valid.
std::vector<std::pair<std::string, std::string>> directions_files_written(const Json& args);
// assets.bake_stack (assets_bake_stack.cpp): the sheet, the normal sheet (`normals`) and the prefab (`prefab`) the arguments write, as
// {JSON pointer into the arguments, project path}. Throws CommandError like the command when the arguments are not valid.
std::vector<std::pair<std::string, std::string>> stack_files_written(const Json& args);
// image.tileset.extract (image_tile_commands.cpp): the picture it cuts, the sheet it writes and the tilemap file (empty without one),
// with the command's defaults; throws CommandError for a path that is not valid.
struct ExtractPaths {
    std::string image, out, tilemap;
};
ExtractPaths tileset_extract_paths(const Json& args);
// image.make_seamless (image_synth_commands.cpp): the picture it writes, `out` or else <path>-seamless.png. Throws like the command.
std::string make_seamless_out(const std::string& path, const std::string& out);
// The key a tilemap file written by image.tileset.extract carries (a file without it was not made by the command).
inline constexpr const char* kTilesetExtractMarker = "extractedBy";
// assets.draw_icon: the icon and, unless `foreground` is false, the Android foreground (the given paths, else factoria.json's, else assets/icon.png and assets/icon_fg.png).
std::vector<std::string> draw_icon_outputs(const std::string& projectDir, const Json& args);
// The bytes of `png` carrying `recipe` as an iTXt chunk (fa::png_text_set). A null recipe, or one that cannot be stored, leaves the
// bytes as they are: the picture is still good without its note.
std::vector<std::uint8_t> png_with_recipe(std::vector<std::uint8_t> png, const Json& recipe);
// Writes `png` with `recipe` embedded (png_with_recipe) to `file` (folders are created); false and *err when it cannot be written.
// Every maker of a picture that records a recipe writes it through this, so the recipe in the file and in assets.json are one.
bool write_png_with_recipe(const stdfs::path& file, std::vector<std::uint8_t> png, const Json& recipe,
                           std::string* err = nullptr);
// Every maker of an asset file calls this right after it recorded the file's provenance in assets.json: the record (what assets.json
// says now, a person's license and author kept) goes into the file itself (fa::embed_source_for: PNG, WAV, OGG, glTF, GLB; any other
// file is left alone), so the file says where it came from when it is copied out of the project. Best effort: the file is good
// without the note, so a failure changes nothing and the command goes on; the failure is a `warnings` entry of the command's result
// ("<path> does not carry its source: <why> assets.json has the record.") once wrap_embed_warnings wrapped the command. Returns the
// size of the file afterwards (0 when it cannot be read), which a maker reports as `bytes`.
std::uintmax_t embed_recorded_source(const std::string& projectDir, const std::string& rel);
// What the records of `inputs` say about who made them, for a file built from them (model.bake, model.retopo): one AI-made
// input makes it AI-made, and their licenses and authors travel with it.
struct SourceRights {
    bool ai = false;
    std::string license,
        author;  // the distinct texts joined with "; " ("" = no record has one); licenseId counts as license
};
SourceRights joined_rights(const std::string& projectDir, const std::vector<std::string>& inputs);
// Collects, while it lives, what embed_recorded_source could not do on this thread (scopes nest: the innermost collects; with none the
// failure goes to the log). The wrapper of wrap_embed_warnings holds one per call; an export holds one around its bakes.
class EmbedWarningScope {
public:
    EmbedWarningScope();
    ~EmbedWarningScope();
    EmbedWarningScope(const EmbedWarningScope&) = delete;
    EmbedWarningScope& operator=(const EmbedWarningScope&) = delete;
    std::vector<std::string> warnings;

private:
    EmbedWarningScope* outer_ = nullptr;
};
// Wraps every command of `registry` that is not read-only and is not in `already` (the names before the asset commands were
// registered) so that what embed_recorded_source could not do during the call is added to its object result as `warnings`.
void wrap_embed_warnings(CommandRegistry& registry, const std::set<std::string>& already);
// Whether `file` holds `fresh` (the bytes a bake just made, without a source) once an embedded source is taken out of it: a bake of an
// unchanged document does not write its file again, and embed_recorded_source then only replaces the source when that changed.
bool file_holds_bytes_but_source(const stdfs::path& file, std::string_view fresh);
// The recipe a PNG carries (see kPngRecipeKey), or null when the bytes are not a PNG, have no such chunk, or the chunk is not a recipe
// (an object with a string `command` and an object `args`).
Json recipe_from_png(std::span<const std::uint8_t> png);
// recipe_from_png of the project file `rel`; null when the file is missing, not a PNG or over 1 GiB.
Json recipe_from_png_file(const std::string& projectDir, const std::string& rel);

// assets.regenerate (assets_regenerate.cpp): re-runs the recipe of a made asset through the registry, whatever the command.
void register_regenerate_command(CommandRegistry& registry, const std::string& projectDir);
// assets.inspect (assets_inspect.cpp): the recipe inside a baked PNG, compared with assets.json.
void register_inspect_command(CommandRegistry& registry, const std::string& projectDir);
// project.validate: the warnings for assets whose recipe inputs changed (stale) or went missing, with the regenerate command.
void check_recipes(const std::string& projectDir, std::vector<ValidationIssue>& warnings);
// project.validate: every *.image.json that does not load is an error (file, JSON pointer, fix); one never baked, or whose PNG
// assets.json does not record as its bake, is a warning with the image.bake command. (A stale bake is check_recipes' warning.)
void check_image_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                           std::vector<ValidationIssue>& warnings);
// project.validate: every *.audio.json that does not load (or would overwrite its own source) is an error with its JSON pointer and fix; one never
// baked, or whose sound assets.json does not record as its bake, is a warning with the audio.bake command. (A stale bake is check_recipes' warning.)
void check_audio_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                           std::vector<ValidationIssue>& warnings);
// project.validate: every *.world.json (the index of a streamed world) is read with load_world_index and every cell's scene file is
// checked (no cap): each problem is an error (or a warning) with the file, the JSON pointer and the fix.
void check_world_indexes(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                         std::vector<ValidationIssue>& warnings);
// project.validate: every *.model.json that does not load is an error (file, JSON pointer, fix); one never baked, or whose .glb assets.json does not record as its
// bake, is a warning with the model.bake command. (A stale bake is check_recipes' warning.)
void check_model_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                           std::vector<ValidationIssue>& warnings);
// project.validate: every *.rig.json that does not load or fit is an error (file, JSON pointer, fix); one never baked, or whose .glb assets.json does not
// record as its bake, is a warning with the rig.bake command.
void check_rig_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                         std::vector<ValidationIssue>& warnings);
// kit.check and project.validate: the problems of one *.kit.json (pointer, message, fix) and its warnings. `doc` is null when the file
// does not read or parse (the parser's issues are then the problems).
struct KitReport {
    std::shared_ptr<const KitDoc> doc;
    std::vector<KitIssue> problems;
    std::vector<KitIssue> warnings;
};
KitReport check_kit(const std::string& projectDir, const std::string& rel);
Json kit_issues_json(const std::vector<KitIssue>& v);
// project.validate: every *.kit.json of the project (not in hidden folders, node_modules or build/): the problems of check_kit are
// errors, its warnings (art that a ramp recolours badly) are warnings.
void check_kit_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                         std::vector<ValidationIssue>& warnings);
// project.validate: every *.vfx.json anywhere in the project (not in hidden folders, node_modules or build/) that does not load is an error (file,
// JSON pointer, fix), so is a sound clip it names that is not in the project; the parser's warnings (a rate that never emits, too many live
// particles) are warnings. `referenced`: the files the scenes and prefabs name in a Vfx.effect, checked too when their name does not end in .vfx.json
// (a file that does not exist is the asset check's to report).
void check_vfx_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                         std::vector<ValidationIssue>& warnings, const std::set<std::string>& referenced = {});
// project.validate: every *.timeline.json anywhere in the project (not in hidden folders, node_modules or build/) that does not parse is an
// error (file, JSON pointer, fix), so is a sound, music or font file it names that is not in the project; the parser's warnings are warnings.
void check_timeline_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                              std::vector<ValidationIssue>& warnings);
// project.validate: every *.voxel.json anywhere in the project (same folders as the timelines) that does not load is an error (file,
// JSON pointer, fix; docs/modeling/MODELING_VOXELS.md). The scene side (a VoxelVolume whose document is missing) is validate.cpp's.
void check_voxel_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                           std::vector<ValidationIssue>& warnings);
// project.validate: every *.level.json anywhere in the project (same folders as the timelines) that does not load is an error (file,
// JSON pointer, fix; docs/modeling/MODELING_LEVELS.md); a material slot whose texture or material file is missing is a warning. The scene
// side (a LevelGeometry whose document is missing) is validate.cpp's.
void check_level_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                           std::vector<ValidationIssue>& warnings);
// project.validate: every *.rewrite.json anywhere in the project (same folders as the timelines): a document that does not parse is an error
// (file, JSON pointer, fix); the parser's warnings and the rules that can never match are warnings. The names of the Tilemaps' rules.values
// in scenes and prefabs, except the names a document defines in its own "values" (`projectValues`, `projectNumbers`) count as known names: tilemap.rewrite takes them from the Tilemap it runs on.
// The start grid is not known, so a rule counts as able to match when it needs only 0, a value of the document, a value of those
// Tilemaps or a value an earlier rule writes. Values a script gives a Tilemap at run time are not seen here.
void check_rewrite_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                             std::vector<ValidationIssue>& warnings, const std::map<std::string, int>& projectValues,
                             const std::set<int>& projectNumbers);
// project.validate: every *.daycycle.json (docs/OUTDOORS.md): a curve name that does not exist, a key outside the hours 0..24, a value a
// field cannot take and anything the game's parser refuses are errors (file, JSON pointer, fix); keys out of order and a day that does not
// join up at midnight are warnings.
void check_daycycle_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                              std::vector<ValidationIssue>& warnings);
// project.validate: every *.visemes.json and *.moods.json (docs/animation/ANIMATION_FACES.md) with the game's parsers (parse_visemes, parse_moods):
// what they refuse is an error with the file and the JSON pointer; a visemes track whose `audio` clip is not in the project is a warning.
// The project-relative paths (sorted) of the files ending in `suffix` (lower case), outside hidden folders, node_modules and build/.
std::vector<std::string> find_files_with_suffix(const std::string& projectDir, const std::string& suffix);
void check_face_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                          std::vector<ValidationIssue>& warnings);
// project.validate: every *.worldmap.json and *.biomes.json (docs/BIG_WORLDS_WORLDMAP.md): what the game's parsers refuse (with the JSON
// pointer: a biome layer above 7, an unknown key with "did you mean"), a picture or biomes file a world map names that is not in the
// project (errors); an elevation or rainfall picture that is not grayscale (warning).
void check_world_map_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                               std::vector<ValidationIssue>& warnings);
// project.validate: every *.weather.json (docs/OUTDOORS.md, "Weather"): unknown keys (did you mean), a value of the wrong type or out of
// range, a bad precipitationKind, an ambience or thunder clip that is not in the project and anything the game's parser refuses are
// errors (file, JSON pointer, fix); a precipitation that falls nothing and thunder without lightning are warnings.
void check_weather_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                             std::vector<ValidationIssue>& warnings);
// Whether a project path written in a document stays inside the project: not empty, not absolute (a drive letter or a leading slash),
// no ".." part. Slashes and backslashes both separate parts.
bool path_inside_project(const std::string& path);
// project.validate: every *.dialogue under assets/: the parser's and the checker's errors and warnings (line, column, fix), two files with the
// same name, and the line ids against the locale tables and assets/voice (the same code as the command dialogue.check; docs/DIALOGUE.md).
void check_dialogue_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                              std::vector<ValidationIssue>& warnings);
// project.validate: every *.table.json under assets/: the parser's errors (JSON pointer, row, column, fix), a `row` cell whose row is not in its
// table, an `asset` cell whose file is missing or of another kind, two files or two tables with one name (the same code as the command
// data.check; docs/DATA_TABLES.md, "Checks"). With `localization` (and languages in it) the localized cells with no translation key are
// warnings too (`missing-localization`).
void check_table_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                           std::vector<ValidationIssue>& warnings, const LocalizationSettings* localization = nullptr);
// project.validate: every *.song.json that does not parse is an error (file, JSON pointer, line and column inside note text, fix), so is an
// instrument or drum-kit file it names that is missing or not a sound patch; the findings of the music checks that need no render (off-key
// notes, clashes, mud, a track that never plays...) are warnings (docs/MUSIC.md).
void check_song_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                          std::vector<ValidationIssue>& warnings);

// ---- command helpers -------------------------------------------------------------------------------------

[[noreturn]] void fail(const char* code, const std::string& message, const std::string& hint = {});

// Argument errors of the drawing commands (assets_draw_icon.cpp): "<command> <JSON pointer>: <what>" with a hint; unknown
// keys get a "did you mean"; colours are "#rrggbb", "#rrggbbaa", a name or [r, g, b].
[[noreturn]] void arg_error(const char* command, const std::string& pointer, const std::string& what,
                            const std::string& hint);
void check_arg_keys(const char* command, const Json& obj, const std::string& pointer,
                    const std::vector<std::string>& allowed);
Color colour_arg(const char* command, const Json& v, const std::string& pointer);

// The absolute path of the project-relative `rel` (sandboxed: it cannot leave the project), or a CommandError.
stdfs::path project_file(const std::string& projectDir, const std::string& rel);
// The same for a file a command WRITES at a path its caller gave: through fs::resolve_for_write_in, so the tools' own folders
// (`.git`, `.factoria/` except `.factoria/tmp`) are refused judged on the canonical path (a link into them counts). Inside the
// project for every caller, the command-line user too (these commands record project paths in assets.json). A CommandError.
stdfs::path project_write_file(const std::string& projectDir, const std::string& rel);
// The file a command writes ONLY when its caller passes a path (`out`, `pictureOut`: a picture to keep; the command is declared with
// the capabilities of its default behaviour, which writes nothing or an engine-chosen file under .factoria/): needs the caller to hold
// writeProject (capability_denied otherwise), then fa::resolve_write_path: inside the project, the tools' folders refused, and an
// absolute path only for a caller that may write anywhere (the command-line user). A CommandError. Call it BEFORE the expensive work.
stdfs::path caller_output_file(const std::string& projectDir, const std::string& path, const char* command);
// For the bakes that return a Result: the file a document says it writes. Inside the project for every caller, never in .git or .factoria.
inline Result<stdfs::path> project_write_path(const std::string& projectDir, const std::string& rel) {
    return fs::resolve_for_write_in(stdfs::path(projectDir), fs::WriteRoot::Project, rel, /*allowAnywhere=*/false,
                                    fs::ManagedFolders::Refuse);
}
// Refuses the picture a caller asks to keep (argument `pictureOut`, a .png) when `command` may not write it, before any work is done,
// and a `pictureOut` given when the picture is off (`picture` false, or absent where `pictureDefault` is false): it would be ignored.
void check_kept_picture(const std::string& projectDir, const Json& args, const char* command,
                        bool pictureDefault = true);
// A string property of an inputSchema that names a project path; `kind` is "read" or "write" (the "x-fa-path" annotation).
inline Json path_property(const char* kind, const std::string& description) {
    return Json::object({{"type", "string"}, {"x-fa-path", kind}, {"description", description}});
}
// Marks properties of a built inputSchema as project paths ("x-fa-path": kind "read" or "write"); a name the schema lacks is skipped.
inline void mark_paths(Json& schema, const char* kind, std::initializer_list<const char*> names) {
    if (!schema.is_object() || !schema.contains("properties") || !schema["properties"].is_object()) return;
    for (const char* name : names)
        if (schema["properties"].contains(name) && schema["properties"][name].is_object())
            schema["properties"][name]["x-fa-path"] = kind;
}
// How a result names an output path its caller gave: normalized when it is project-relative, as given otherwise (an absolute path).
inline std::string output_spelling(const std::string& path) {
    auto norm = fs::normalize_checked(path);
    return norm.ok() && !norm->empty() ? *norm : path;
}

// fa::assets works on the project of the VFS; this makes `projectDir` that project while it lives.
struct ProjectRootGuard {
    stdfs::path saved = fs::project_root();
    explicit ProjectRootGuard(const std::string& projectDir) { fs::set_project_root(projectDir); }
    ~ProjectRootGuard() { fs::set_project_root(saved); }
};

// True on a thread whose caller already made the VFS project root this project and keeps it so (the editor's Model compare window,
// which loads on a worker thread): load_subject then leaves the root alone instead of setting it, which from a worker would race with
// the UI thread's reads.
inline thread_local bool tl_project_root_held = false;

// Throws unless assets.json is absent or a JSON object: the assets.* commands edit it, and fa::assets::update_entry
// refuses a broken one, so they check before they write any file.
void require_usable_manifest(const std::string& projectDir);

// A file name that is safe in a path, a glTF uri and a JSON key on every OS: "My Hero (2)" -> "My_Hero__2_".
std::string safe_file_name(const std::string& name, const char* fallback);
Result<std::vector<std::uint8_t>> read_bytes(const stdfs::path& path);
// Ok when the file is within limits.maxFileBytes (or its size cannot be read: opening it says why); otherwise the import-limit
// error that names the file. For a source file an importer is about to read whole: checked BEFORE it is read.
Result<void> check_file_size(const stdfs::path& file, const ImportLimits& limits);
// The same check for a text source a command reads whole (an SVG): throws a CommandError ("too_large") with the limit error, so
// the file is refused before it is read into memory. A file whose size cannot be read passes (reading it says why).
void require_source_size(const stdfs::path& file, const ImportLimits& limits);
// The pixels of an image file, or the error that says why they cannot be read. An image over `limits` is refused from its
// header, before the pixels are allocated; the error names the file's name.
Result<Image> load_image(const stdfs::path& file, const ImportLimits& limits = {});
// The "importLimits" of the project's factoria.json (the defaults when the project has none or no factoria.json). A value that
// is not valid throws a CommandError that says where, so an import never runs with limits the user did not mean.
ImportLimits project_import_limits(const std::string& projectDir);
ImportLimits
project_import_limits(const stdfs::path& projectDir);  // for a folder held as a path (no string round trip)
// The same, for a check that reports and goes on: an invalid "importLimits" gives the defaults here (project.validate
// names the problem; the commands that import refuse it).
ImportLimits project_import_limits_or_default(const std::string& projectDir);
ImportLimits project_import_limits_or_default(const stdfs::path& projectDir);

}  // namespace fa::assets_detail
