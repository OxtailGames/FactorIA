// Shared cgltf setup: every glTF reader of the engine (skeleton.h, the renderer's mesh loader) reads the file and its
// external buffers through fa::fs, so a packed game works.
#pragma once

#include <cgltf.h>

#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/types.h"
#include "fa/scene/material_layers.h"

namespace fa {

// Points opts.file.read / release at fa::fs. Call before cgltf_parse / cgltf_load_buffers.
void gltf_use_fs(cgltf_options& opts);

// The project's import limits (fa/core/import_limits.h) against what the file says about itself, read from its JSON text BEFORE
// cgltf_parse allocates anything for it: the file size (maxFileBytes), the number of nodes, meshes, materials, images, skins,
// animations, textures, samplers, scenes, cameras, accessors, buffers and buffer views (maxNodes each), every buffer's and buffer
// view's byteLength, byteOffset and byteStride (maxFileBytes), every accessor's count (maxVertices), the bytes of all buffers
// together (maxDecompressedBytes) and the vertices of all the nodes that use a mesh (maxVertices; a mesh shared by many nodes counts
// once per node, as the readers build a copy per node). A count, offset or size that is not a whole number of 0 or more
// ("count": 5000.0, 5000.5, -1) is refused with its JSON pointer: cgltf would truncate or wrap it. The error is the one of
// check_import_limit (its hint names importLimits.<name>). A file whose JSON this cannot read passes: cgltf_parse says why not.
// Every reader of a glTF calls it first, with the limits of the project (a default ImportLimits = the defaults).
Result<void> gltf_check_limits(const std::uint8_t* bytes, std::size_t size, std::string_view path,
                               const ImportLimits& limits);

// Refuses a glTF whose base64 data URI buffer declares more bytes than its payload can decode to (cgltf allocates the
// declared byteLength before decoding, so a few KB of file could ask for any size). Error: the file, /buffers/N, declared
// versus available bytes, how to fix. External .bin files are read whole by opts.file.read (its size wins over the
// declared one) and the GLB BIN chunk is compared with byteLength by cgltf, so only data URIs need this. Every reader of a
// glTF calls it between cgltf_parse and cgltf_load_buffers.
Result<void> gltf_check_buffer_sizes(const cgltf_data* data, std::string_view path);

// Decodes the buffer views a glTF stores with EXT_meshopt_compression (or KHR_meshopt_compression: the same streams) so that every
// accessor reads them like plain data: each such view gets its decoded bytes in cgltf_buffer_view::data (allocated with the file's
// own allocator, released by cgltf_free; the fallback buffer a file may carry is never read for it). The three stream kinds
// (ATTRIBUTES, TRIANGLES, INDICES) and the four filters (OCTAHEDRAL, QUATERNION, EXPONENTIAL, COLOR) are handled. A file without the
// extension is untouched (nothing allocated, nothing read). Before anything is allocated each view is checked: a valid mode, stride
// and filter, the stream inside its buffer, count x byteStride equal to the view's byteLength, a size a stream could expand to, and
// all the decoded views together within limits.maxDecompressedBytes. A damaged or cut-short stream, and an index that names a vertex
// the primitive does not have, are refused. The error names `path`, the JSON pointer of the buffer view and the fix. Every reader
// of a glTF calls it between cgltf_load_buffers and gltf_check (which then checks the decoded views like any other). Quantised
// geometry (KHR_mesh_quantization: normalised or plain 8 and 16-bit integers) needs no decoding: cgltf reads it as floats, and the
// file's node transform puts positions and UVs back. Reentrant: loader threads call it on their own cgltf_data.
Result<void> gltf_decode_compressed(cgltf_data* data, std::string_view path, const ImportLimits& limits);

// Reads the x, y and z of element `index` of a NORMAL (or the xyz of a TANGENT) accessor into `out`. Unlike
// cgltf_accessor_read_float(accessor, index, out, 3) it also reads an accessor of four components, which is what a normal comes
// back as after the octahedral filter of meshopt compression (normalised 8 or 16-bit integers, the fourth component unused), and a
// quantised normal of three. Returns false when the element cannot be read.
bool gltf_read_vec3(const cgltf_accessor* accessor, cgltf_size index, float out[3]);

// Checks a parsed glTF whose buffers are loaded (cgltf_load_buffers) before anything reads its accessors: every accessor,
// buffer view, index, sparse block and texture reference lies inside what it points at. cgltf_parse checks the JSON's shape,
// not the numbers, so a file whose accessor runs past its buffer would be read out of bounds. The error names `path` and
// the first thing wrong. It also refuses an accessor whose start in its buffer, or whose stride, is not a multiple of its
// component size (the specification forbids it, and cgltf reads floats and indices through typed pointers). Every reader of
// a glTF calls it once, after cgltf_load_buffers.
Result<void> gltf_check(cgltf_data* data, std::string_view path);

// Reads the five extensions of `m` into `out` (a material without them gives the defaults). A value outside its range, or not a
// number, is clamped (NaN becomes the default) and says so in `warnings`: "<what>: ior 7 is outside 1..3, clamped to 3". `what`
// names the file and the material, e.g. "assets/car.glb: material 'paint'". With `data` (the file `m` belongs to) it also reads the hair
// factors of the material's extras ({"factoriaHair": {"strength", "shift", "secondaryShift", "secondaryColor", "wrap", "flowMap"}},
// the same ranges and the same clamp with a report) and the leaf factors ({"factoriaLeaf": {"transmission", "color", "falloff"}}, M111.2);
// without it the hair and the leaf transmission stay off.
void read_material_layers(const cgltf_material& m, const std::string& what, MaterialLayers& out,
                          std::vector<std::string>& warnings, const cgltf_data* data = nullptr);

}  // namespace fa
