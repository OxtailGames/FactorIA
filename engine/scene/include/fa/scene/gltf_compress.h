// Rewrites a glTF so that it takes less space on disk and in memory, with the two STANDARD extensions the engine reads at load
// (gltf_decode_compressed, gltf_file.h): KHR_mesh_quantization (positions, normals and tangents as normalised 16-bit integers,
// UVs and colours as normalised 16 and 8-bit ones, weights as normalised bytes) and EXT_meshopt_compression (vertex and index
// streams of meshoptimizer; normals and tangents go through its octahedral filter). The result is an ordinary .glb (or a .gltf
// with its .bin) that other tools open; nothing in it is private to the engine.
//
// GPU free and deterministic: the same input and options give the same bytes on every machine (one thread, no clock, no random).
// Used by the export step of `factoria export` (tools/common/src/export_meshes.cpp); the readers of the engine decode the result.
//
// What stays exact: the order of the vertices, the triangles (a triangle may start at another of its three corners: the index
// codec rotates it, the winding is kept), joints, animation, skins, images, materials and everything that is not a mesh stream.
// What changes, and by how much:
//  - quantize: static meshes get their positions as normalised int16 across the mesh's bounding box: the box's centre per axis and
//    ONE half size (the largest of the three, so that normals keep their direction under the node's inverse-transpose) are put
//    back by the node that holds the mesh (the node's own translation and scale when nothing else depends on them, else a child
//    node: children, animation, a skin joint or skeleton root), the error is at most half a step, largest extent / 65535 per axis.
//    Skinned meshes (a node transform does not apply to them), meshes with morph targets and instanced meshes keep float
//    positions. Normals and tangents: octahedral 8 bit with `compress` (about half a degree; a NORMAL is a VEC3 stored with a
//    stride of 4), normalised int16 without it. UVs inside 0..1: unorm16 (a texture of 4096 texels is hit to within 0.07 texel);
//    outside it they stay floats. Colours inside 0..1 and weights: unorm8, the weights of ALL the WEIGHTS_n sets of a vertex
//    renormalised together so that they add up to exactly 255. An attribute whose values do not fit (NaN, a normal that is not
//    unit length...) stays as it is and the result says so in `notes`.
//  - compress: every stream of a mesh (also the ones left as floats and the morph targets) is stored with the meshoptimizer codecs.
//    Lossless by itself.
// A file that already uses either extension, has more than one buffer, sparse accessors on mesh data (they are left alone), Draco
// meshes or no mesh data comes back unchanged with a note.
#pragma once

#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/types.h"

namespace fa {

struct GltfCompressOptions {
    bool quantize = false;  // KHR_mesh_quantization (see above)
    bool compress = false;  // EXT_meshopt_compression
    std::size_t minBytes =
        0;                // a file smaller than this is returned unchanged (the saving would not be worth the decode)
    std::string path;     // the file's name, for the errors
    ImportLimits limits;  // the project's import limits, checked against the file before anything is allocated
};

struct GltfCompressed {
    std::string bytes;  // compress_glb: the new .glb. compress_gltf: the new JSON text. Unchanged input when !changed
    std::string bin;    // compress_gltf: the new content of the .bin file. Empty otherwise
    bool changed = false;
    bool quantized = false;             // some attribute went to integers (KHR_mesh_quantization is in the file)
    bool compressed = false;            // meshopt streams are in the file (EXT_meshopt_compression is in the file)
    std::uint32_t meshesQuantized = 0;  // meshes whose positions are integers now
    std::vector<std::string> notes;     // what was left as it was and why, at most 8, sorted by first occurrence
};

// `glb` is a whole binary glTF (one BIN chunk or none). An error (the file, a JSON pointer, the fix) says why the file cannot be
// read as a glTF; a file that is fine but has nothing to do comes back unchanged (changed false) with the reason in notes.
Result<GltfCompressed> compress_glb(std::string_view glb, const GltfCompressOptions& options);

// `json` is the text of a .gltf with ONE buffer whose uri is a file next to it (`bin` holds that file). The result has the new JSON
// in `bytes` and the new content of the .bin in `bin`: the uri and every other name stay, so the pair replaces the old files.
Result<GltfCompressed> compress_gltf(std::string_view json, std::string_view bin, const GltfCompressOptions& options);

}  // namespace fa
