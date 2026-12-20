// The voxel document (M107, "Sprite stacks and voxels"): `*.voxel.json`, a small model made of cubes of one palette colour. This
// file is plain data: it parses the document, writes it back (a parse of what a writer wrote is equal to the original), and
// composites its layers. It touches no World, no file but the one load_voxel_doc reads, and uses no clock or random numbers;
// the cells themselves are the VoxelGrid of voxel_grid.h (axes, cell order and limits are defined there).
//
// ---- the format ("factoria.voxel/1", schemas/voxel.schema.json) ----
//   {"format": "factoria.voxel/1",
//    "size": [16, 24, 16],                    // cells x, y, z; each 1..kVoxelMaxSide, the product at most kVoxelMaxCells
//    "voxelSize": 0.1,                        // world units of one cell side (default 0.1)
//    "pivot": [8, 0, 8],                      // where the model's origin sits, in cells (default [0, 0, 0])
//    "palette": ["#c0392b", "#2ecc71cc"],     // the colours of the indices 1, 2, ... (index 0 is empty and has no entry)
//    "materials": {"2": {"emissive": 0.6}},   // per palette index, only what differs from VoxelMaterial's defaults
//    "layers": [{"name": "body", "visible": true}],
//    "frames": [{"duration": 0.1,
//                "chunks": [ [ {"at": [0, 0, 0], "cells": "<base64>"} ] ]}]}   // chunks[layer] = the layer's chunks
// `layers` defaults to one layer "Layer 1" and `frames` to one frame of 0.1 s; a frame's `chunks` lists one array of chunks per
// layer (a shorter list leaves the last layers empty). A chunk is the box of 32 x 32 x 32 cells (kVoxelChunk) at chunk
// coordinates `at` (cell x = at[0] * 32 + local x, ...); a chunk on the ragged edge of the grid is smaller (the grid's size
// minus the chunk's origin, at most 32 per axis). Only chunks with at least one non-empty cell are written.
//
// ---- the RLE of a chunk ("cells") ----
// The chunk's cells are walked in the ORDER of voxel_grid.h restricted to the chunk: local index = lx + cw * (lz + cd * ly)
// where (cw, cd, ch) is the chunk's own extent (32 unless the chunk is cut by the grid's edge). The walk becomes a byte stream
// of PAIRS (n, v): the next n + 1 cells (1..256) all hold the palette index v. The pairs cover exactly cw * cd * ch cells
// (a stream that is short or runs past the chunk is an error); a writer joins equal neighbours and splits a run at 256, so
// the same cells always give the same text (the reader accepts other, non-canonical base64 and RLE with the same cells, so
// this holds for what the writer writes, not for every file). The stream is written as standard base64 with padding. A full chunk of one colour
// is 128 pairs = 256 bytes = 344 characters; the worst case (no two neighbours equal) is 65536 bytes.
//
// Errors are the engine's usual teaching errors: the file, the JSON pointer, what is wrong, how to fix it, and a "did you mean"
// for an unknown key. Every limit is checked before the memory it protects is allocated.
//
// ---- everything M107 adds, and who owns it ("planned" until the file exists) ----
// Document commands (write project files; tools/authoring/src/voxel_commands.cpp, package 107.2c, planned): voxel.create,
//   voxel.info, voxel.set, voxel.box, voxel.sphere, voxel.fill, voxel.extrude_face, voxel.mirror, voxel.paint, voxel.boolean,
//   voxel.from_heightmap, voxel.from_model, voxel.set_palette, voxel.add_layer, voxel.add_frame, voxel.restore, voxel.check. Each returns the
//   `restore` payload of its inverse.
// voxel.bake (the document to a .glb model with a palette texture and LOD files; tools/common/src/voxel_bake.cpp, 107.3c, planned).
// The edit kernel those commands call (voxel_ops.h / voxel_ops.cpp in engine/scene, 107.2a, planned); the voxeliser behind
//   voxel.from_model and assets.bake_stack (voxel_from_model.h, 107.2b, planned); the meshers, the box cover for colliders and
//   the marching cubes of `smooth` (voxel_mesh.h, voxel_smooth.cpp, 107.3a, planned).
// Runtime commands of a running VoxelVolume (engine/runtime/src/voxel_commands.cpp, 107.3d, planned): voxel.get_at, voxel.set_at,
//   voxel.dig, voxel.fill_sphere, voxel.raycast (and the `voxel` object of scripts).
// assets.bake_stack (a model or a voxel document to the slice sheet of a SpriteStack; tools/common/src/assets_bake_stack.cpp,
//   107.1b, planned).
// The import of MagicaVoxel `.vox` files into this document (tools/common/src/assets_vox.cpp, 107.2e, planned).
// Components: `SpriteStack` and `VoxelVolume` (components.h, declared and reflected by 107.0); SpriteStack is drawn by
//   engine/render/src/scene2d.cpp (107.1a, planned); VoxelVolume is run by engine/scene/src/voxel_volume.cpp (107.3d, planned)
//   and drawn and collided by engine/render/src/renderer_voxel.cpp and engine/physics/src/voxel_collider.cpp (107.3e, planned).
// The editor's Voxel panel and viewport tools (tools/editor, 107.4a and 107.4b, planned), the project hooks of the kind
//   (validate, project graph, docs page; tools/common, 107.2d, planned).
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/voxel_grid.h"

namespace fa {

inline constexpr const char* kVoxelFormat = "factoria.voxel/1";
inline constexpr int kVoxelMaxLayers = 64;
inline constexpr int kVoxelMaxFrames = 256;
// The cells of every grid of one document together (frames x layers x the document's size): 64 Mi, one byte each.
inline constexpr std::size_t kVoxelDocMaxCells = std::size_t{1} << 26;
inline constexpr float kVoxelDefaultSize = 0.1f;
inline constexpr float kVoxelDefaultDuration = 0.1f;

// What a palette index looks like beyond its colour. Only the entries that differ from these defaults are written.
struct VoxelMaterial {
    float emissive = 0.0f;      // 0..1: how much of the colour the cell gives out as light (0 = none)
    float roughness = 0.8f;     // 0..1: 0 = a mirror, 1 = fully rough
    float metalness = 0.0f;     // 0..1
    float transparency = 0.0f;  // 0..1: 0 = opaque, 1 = invisible (the colour's own alpha is separate)
    friend bool operator==(const VoxelMaterial&, const VoxelMaterial&) = default;
};

struct VoxelLayer {
    std::string name;  // non-empty and unique in the document
    bool visible = true;
    friend bool operator==(const VoxelLayer&, const VoxelLayer&) = default;
};

struct VoxelFrame {
    float duration = kVoxelDefaultDuration;  // seconds this frame shows in an animation, 0 < d <= 3600
    friend bool operator==(const VoxelFrame&, const VoxelFrame&) = default;
};

struct VoxelDoc {
    VoxelCoord size{1, 1, 1};             // cells; voxel_grid_size_ok
    float voxelSize = kVoxelDefaultSize;  // world units per cell side, 0.0001..1000
    Vec3 pivot{0, 0, 0};                  // cells: the model's origin
    VoxelPalette palette{};               // index 0 is never used (stays the default colour)
    std::array<VoxelMaterial, 256> materials{};
    std::vector<VoxelLayer> layers;  // 1..kVoxelMaxLayers
    std::vector<VoxelFrame> frames;  // 1..kVoxelMaxFrames
    // One grid of `size` per (frame, layer): grids[frame * layers.size() + layer]. Always frames x layers entries.
    std::vector<VoxelGrid> grids;

    // These do not check their indices (frame < frames.size(), layer < layers.size()). Removing or inserting a layer or a frame
    // means laying `grids` out again, because the grid of (frame, layer) is at frame * layers.size() + layer.
    VoxelGrid& grid(std::size_t frame, std::size_t layer) { return grids[frame * layers.size() + layer]; }
    const VoxelGrid& grid(std::size_t frame, std::size_t layer) const { return grids[frame * layers.size() + layer]; }
};

bool operator==(const VoxelDoc& a, const VoxelDoc& b);

// A document of one visible layer "Layer 1", one frame and empty cells, or an Error when `size` is not allowed.
Result<VoxelDoc> make_voxel_doc(VoxelCoord size);

// Parses a document. `file` names it in errors (its path). Nothing is allocated before the size, the layer and frame counts
// and the total number of cells have been checked.
Result<VoxelDoc> parse_voxel_doc(const Json& json, std::string_view file);
// The canonical JSON of a document: every key, in a fixed order, the chunks in the order of their coordinates (y, z, x). Equal
// documents give the same text; parse_voxel_doc(voxel_doc_to_json(d)) == d.
Json voxel_doc_to_json(const VoxelDoc& doc);

// The RLE of one chunk of `grid` (the format above) as base64, or "" when the chunk holds no cell. `cx, cy, cz` are chunk
// coordinates inside the grid. Exposed for the tests and for tools that patch one chunk.
std::string voxel_encode_chunk(const VoxelGrid& grid, int cx, int cy, int cz);
// Reads the cells of one chunk into `grid`. An Error (no JSON pointer; the caller adds it) names what is wrong.
Result<void> voxel_decode_chunk(std::string_view base64, VoxelGrid& grid, int cx, int cy, int cz);

// Reads and parses `path` (through fa::fs, so a packed game reads it too). The result is cached by path, modification time
// and size: a file touched in the last two seconds is compared by content, an older one is trusted without reading. A file
// that cannot be read or parsed gives its Error and leaves the cached document as it was. Thread safe.
Result<std::shared_ptr<const VoxelDoc>> load_voxel_doc(std::string_view path);
// load_voxel_doc with the clock given (nanoseconds since 1970, as fs::file_time_ns): for tests, so they decide between trusting
// the cache and comparing content without waiting for the wall clock.
Result<std::shared_ptr<const VoxelDoc>> load_voxel_doc_at(std::string_view path, std::int64_t nowNs);
void clear_voxel_doc_cache();  // forgets every cached document (tests)

// The frame that shows for a requested one (VoxelVolume.frame): a number past the last frame shows the last, a negative one 0.
int voxel_doc_clamp_frame(const VoxelDoc& doc, int frame);

// The visible layers of `frame` drawn into one grid of the document's size: a later layer wins over an earlier one wherever
// it is not empty (index != 0). A frame outside the document gives an empty grid.
VoxelGrid voxel_doc_flatten(const VoxelDoc& doc, int frame);

// The JSON Schema of the format (schemas/voxel.schema.json is this, written by the test `voxel schema` when run with
// FA_REGENERATE_VOXEL_SCHEMA=1).
Json voxel_schema();

}  // namespace fa
