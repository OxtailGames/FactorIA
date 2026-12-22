// The project side of a model document's `texturing` section (docs/MODELING.md, "Texturing"): the layer pictures the bake writes next to the
// model, the layered image document (M52) they are composed in and that people and AIs paint on, and the material that makes the .glb (and
// its LODs) use the composed picture. The bake itself (maps, wear, decals, triplanar) is fa_scene's (fa/scene/model_texture.h).
#pragma once

#include <set>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/model_doc.h"

namespace fa::model_texture_detail {

// The names of the layers the bake owns in the texture's image document. A layer with one of these names is rewritten on every bake;
// every other layer is the user's and is never touched.
inline constexpr const char* kLayerBase = "model: base";
inline constexpr const char* kLayerDecals = "model: decals";
inline constexpr const char* kLayerWear = "model: wear";
inline constexpr const char* kLayerOcclusion = "model: occlusion";
inline constexpr const char* kLayerUv = "model: uv";
// Followed by the fill's name (texturing.fills): under the decals and the wear.
inline constexpr const char* kLayerFill = "model: fill ";
// What the fills and the wear entries paint on a channel other than the base colour are layers of the same names in that
// channel's document.

// True when a layer of the user's in that image document has something on it, or when the document has none of the
// model's layers (then all of it is the user's).
bool user_painted(const std::string& projectDir, const std::string& document);

// "assets/models/door.glb" -> "assets/models/door"
std::string output_stem(const std::string& output);
// The image document of the texture: texturing.document, else <stem>.texture.image.json.
std::string document_path(const ModelDoc& doc, const std::string& output);
// The picture files a bake of `doc` writes (the layers and the maps asked for), project-relative, in a fixed order; empty without `texturing`.
// They are the model's extras: made by the bake, removed with it. The image document and its PNG are not: they hold what people paint.
std::vector<std::string> layer_files(const ModelDoc& doc, const std::string& output);

// Before a bake writes anything: every file it is about to write (layer_files, the maps of painted channels and `extras`)
// must be missing or this model's by assets.json, unless `overwrite`, and every image document it is about to change must
// be readable and its channel's. Throws CommandError (assets_detail::fail) for a file that is somebody else's; returns an
// Error for a document that cannot be read. Answers the files of the list that do not exist yet. `keepLayers`: the bake
// keeps the last layer pictures. Hold a ProjectRootGuard.
Result<std::vector<std::string>> check_outputs(const std::string& projectDir, const ModelDoc& doc,
                                               const std::string& modelRel, const std::string& output,
                                               const std::vector<std::string>& extras, bool overwrite, bool keepLayers);
// Throws CommandError when one of `files` exists and assets.json does not say it is this model's. Hold a ProjectRootGuard.
void require_own_files(const std::string& projectDir, const std::string& modelRel, const std::string& output,
                       const std::vector<std::string>& files);
// True when require_own_files would throw.
bool any_foreign_file(const std::string& projectDir, const std::string& modelRel, const std::string& output,
                      const std::vector<std::string>& files);
// True when assets.json does not give `file` to anything but the bake of this model. Hold a ProjectRootGuard.
bool is_own_file(const std::string& modelRel, const std::set<std::string>& recorded, const std::string& file);

// The files in `gone` are about to be deleted: takes the bake's own layers and masks that name one of them off the image
// documents in `documents` and draws those again. Never a layer or mask of the user's. Returns the files of `gone` that
// something left in those documents still names: they have to stay. Hold a ProjectRootGuard.
std::set<std::string> release_files(const std::string& projectDir, const std::vector<std::string>& documents,
                                    const std::string& stem, const std::set<std::string>& gone,
                                    std::vector<std::string>& warnings);

struct TextureBake {
    std::string document;             // the image document, project-relative
    std::string png;                  // the picture it bakes to: what the .glb uses as base colour texture
    std::vector<std::string> files;   // the layer pictures written (project-relative)
    std::vector<std::string> inputs;  // project files read: material textures, decal images and the image document
    ModelTextureReport report;
    bool documentCreated = false;
    int size = 0;
    std::string layout;  // a fingerprint of the uv layout the layers were made for
    std::vector<std::string> warnings;
};

// Bakes the layers of `doc.texturing` over the evaluated `build`, writes them, creates or updates the image document and bakes it. Hold a
// ProjectRootGuard. `previousLayout` is the layout fingerprint the last bake recorded ("" if none). Throws CommandError (assets_detail::fail)
// for a project problem, like the other tools; returns an Error for a bake problem.
Result<TextureBake> bake_model_texture(const std::string& projectDir, const ModelDoc& doc, const ModelBuild& build,
                                       const std::string& output, const std::string& previousLayout);

// The texture as the last bake left it, for a change that only touched what was painted: the layer pictures and maps stay, the
// image document's picture is brought up to date. `lastInputs`: what that bake read. Hold a ProjectRootGuard.
Result<TextureBake> current_model_texture(const std::string& projectDir, const ModelDoc& doc, const ModelBuild& build,
                                          const std::string& output, const std::vector<std::string>& lastInputs);

// The side of the atlas of a textured model and the texels its islands bleed by.
void atlas_size(const ModelDoc& doc, const ModelBuild& build, int& size, int& bleed);

// Makes the mesh use the composed picture: every submesh gets `png` as its base colour texture (the material colour becomes white: it is
// in the picture), and the vertex colours are dropped when the picture holds them (texturing.vertexColors "bake"). The materials' other maps
// (normal, metal/roughness, occlusion, emissive) were made for the uvs the atlas replaces, so they are removed; returns a warning for each
// material that loses one.
std::vector<std::string> apply_texture(MeshData& mesh, const ModelDoc& doc, const std::string& png);

Json report_json(const ModelTextureReport& report);

}  // namespace fa::model_texture_detail
