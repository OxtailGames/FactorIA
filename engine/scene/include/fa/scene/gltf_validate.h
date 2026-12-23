// Validating a glTF/GLB model file (assets.validate_model, docs/assets/ASSETS_IMPORT.md, "Checking a model file: assets.validate_model"): what is wrong with the FILE, found by
// reading it, with a fix for each finding. GPU-free, deterministic and safe on hostile input.
//
// The loaders refuse a file whose accessors run out of their buffers (gltf_check) with one error. This validator runs on those
// files too and reports instead of failing: it parses with cgltf, loads the buffers through `readSidecar`, checks every accessor's
// bounds and alignment ITSELF, and only reads the elements of an accessor that passed, so a broken file is described, never read
// out of bounds. Work is bounded by the ImportLimits: gltf_check_limits first (every reader applies it), node walks are O(nodes), and the
// element scans share one budget of 8 x maxVertices elements (then a `truncated` finding).
//
// Findings (errors first, then warnings, then information; inside a group in the order below):
//   unreadable             error    the file does not parse, a limit of the project is exceeded or a buffer's data URI is short
//   buffer_missing         error    a .bin buffer is not next to the model (or its uri is not a file inside the folder)
//   accessor_bounds        error    an accessor, or its buffer view, reaches past the end of its buffer, or its stride is smaller than an element
//   accessor_alignment     error    an accessor starts or strides at an address its components cannot be read from
//   attribute_count        error    the attributes of one primitive do not have the same number of elements
//   index_out_of_range     error    an index names a vertex that does not exist
//   non_finite             error    NaN or infinity in POSITION, NORMAL or TEXCOORD data
//   joint_out_of_range     error    a vertex is bound (weight above 0) to a joint its skin does not have
//   node_cycle             error    the node hierarchy contains a loop
//   bounds_mismatch        warning  a POSITION accessor's min/max are not the bounds of its data
//   normals_not_unit       warning  normals that are zero or not of length 1 (the renderer assumes unit normals)
//   weights_not_normalised warning  joint weights that do not sum to 1 (the loader renormalises them)
//   too_many_influences    warning  a vertex follows more than 8 joints (the loader keeps the 8 heaviest)
//   texcoord_missing       warning  a textured material is used by a primitive that has no TEXCOORD_n for it
//   degenerate             warning  triangles with no area, or that repeat a vertex
//   mirrored_node          warning  a node with a negative scale (mirrored: its triangles wind the other way)
//   units                  warning  the whole model is smaller than 2 cm or larger than 100 m
//   skin_joints            warning  a skin with more than 512 joints (the renderer draws that mesh in bind pose)
//   tangents_missing       info     a normal-mapped material on a primitive without TANGENT (the loader computes them)
//   skin_joints_heavy      info     a skin with more than 64 joints
//   root_scale             info     a root node that scales its model (the file was probably exported in other units)
//   up_axis                info     the model is longest along Z and flat in Y: probably Z-up
//   unused_meshes, unused_materials, unused_textures, unused_images, unused_accessors, unused_buffer_views
//                          info     data in the file nothing refers to
//   compressed_data        info     EXT_meshopt_compression views and KHR_draco_mesh_compression primitives were not looked into (opaque: not a fault)
//   sparse_skipped         info     sparse accessors were not looked into
//   truncated              info     the element checks used up their budget (8 x importLimits.maxVertices elements read in one run)
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/import_limits.h"

namespace fa {

struct GltfFinding {
    std::string code;  // see the list above
    std::string
        severity;  // "error" (the file is broken or the game will not load it), "warning" (probably wrong), "info"
    std::string message;               // what is wrong and where
    std::string hint;                  // how to fix it (names the command that does it when one exists)
    std::size_t count = 0;             // elements involved (vertices, triangles, accessors, nodes ...)
    std::vector<std::string> samples;  // where: JSON pointers into the file ("/accessors/3", "/meshes/0/primitives/1")
};

struct GltfValidateOptions {
    ImportLimits limits;              // checked before anything is allocated
    std::size_t maxSamples = 6;       // samples listed per finding
    std::vector<std::string> ignore;  // finding codes not to report
    // Gives an external buffer: `uri` is relative to the model's folder, decoded, and never absolute or containing "..". Return the
    // bytes (they must stay valid until validate_gltf returns: nothing is copied), or nullptr with `why` set (too big, unreadable;
    // empty = not there). Without it external buffers count as missing. The callback checks the size against the limits.
    std::function<const std::vector<std::uint8_t>*(const std::string& uri, std::string& why)> readSidecar;
};

struct GltfValidateStats {
    bool parsed = false;  // the file could be read as glTF
    std::size_t nodes = 0, meshes = 0, primitives = 0, materials = 0, textures = 0, images = 0, skins = 0,
                animations = 0;
    std::size_t vertices = 0, triangles = 0;  // of the meshes, each counted once
    bool compressed = false;                  // some buffer view uses EXT_meshopt_compression
    bool quantized = false;                   // the file lists KHR_mesh_quantization
    bool hasBounds = false;                   // `bmin`/`bmax` are the world bounds of the nodes that show a mesh
    double bmin[3] = {0, 0, 0}, bmax[3] = {0, 0, 0};
    std::vector<std::string> extensionsUsed;
};

struct GltfValidateReport {
    std::vector<GltfFinding> findings;
    GltfValidateStats stats;
    std::size_t errors = 0, warnings = 0, infos = 0;
    bool ok() const { return errors == 0; }
};

// Validates the bytes of a .glb or .gltf. `path` only names the file in messages and hints. Never fails: a file that cannot be read
// gives an `unreadable` error finding.
GltfValidateReport validate_gltf(const std::vector<std::uint8_t>& bytes, std::string_view path,
                                 const GltfValidateOptions& options = {});

// The codes in the order a report lists them, with one line each (what assets.validate_model's catalog returns).
struct GltfValidateKind {
    std::string code, severity, doc;
};
const std::vector<GltfValidateKind>& gltf_validate_kinds();

}  // namespace fa
