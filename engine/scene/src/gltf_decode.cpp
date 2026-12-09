// EXT_meshopt_compression (and its twin KHR_meshopt_compression): the buffer views a glTF stores as meshoptimizer streams are
// decoded once, right after cgltf_load_buffers, into memory the view owns (cgltf_buffer_view::data, freed by cgltf_free), so every
// reader of the engine reads them like any other view. KHR_mesh_quantization needs no code here: cgltf reads normalised and plain
// 8 and 16-bit integers as floats, and the node transform the file carries puts the positions back (see gltf_read_vec3 for the
// normals that come back as four components).
#include <algorithm>
#include <cstdint>
#include <cstring>
#include <format>
#include <string>
#include <string_view>
#include <vector>

#include <meshoptimizer.h>

#include "fa/core/import_limits.h"
#include "fa/scene/gltf_file.h"

namespace fa {

namespace {

// No stream decodes to more than this many bytes per byte it holds. Vertex stream version 1 (the encoder's default) codes a block
// of 256 vertices whose deltas are all zero with only its control bits: stride / 4 bytes for 256 * stride decoded ones, 1024 : 1
// (a constant colour, joint, weight or a morph target of zeros). A triangle costs at least one byte (12 : 1), an index of a
// sequence at least one byte (4 : 1). A view that claims more cannot be valid, and is refused before the memory for it is asked
// for; kExpansionSlack covers the header and the first vertex of a stream.
constexpr std::uint64_t kMaxExpansion = 1024;
constexpr std::uint64_t kExpansionSlack = 4096;

const char* mode_name(cgltf_meshopt_compression_mode m) {
    switch (m) {
        case cgltf_meshopt_compression_mode_attributes: return "ATTRIBUTES";
        case cgltf_meshopt_compression_mode_triangles: return "TRIANGLES";
        case cgltf_meshopt_compression_mode_indices: return "INDICES";
        default: return "?";
    }
}

Error refuse(std::string_view path, const std::string& pointer, const std::string& what, const std::string& fix) {
    return make_error(std::format("'{}': {}: {}", path, pointer, what), fix);
}

// What a stream may be, before anything is allocated. Returns the decoded size in bytes (count * stride).
Result<std::uint64_t> check_view(const cgltf_buffer_view& view, std::string_view path, const std::string& pointer) {
    const cgltf_meshopt_compression& mc = view.meshopt_compression;
    const std::string kEncoder =
        "Export the model again from the tool that made it (gltfpack, glTF-Transform, meshoptimizer).";
    if (mc.mode != cgltf_meshopt_compression_mode_attributes && mc.mode != cgltf_meshopt_compression_mode_triangles &&
        mc.mode != cgltf_meshopt_compression_mode_indices)
        return refuse(path, pointer + "/mode", "the mode is missing or unknown",
                      "\"mode\" must be \"ATTRIBUTES\", \"TRIANGLES\" or \"INDICES\". " + kEncoder);
    if (!mc.buffer || !mc.buffer->data)
        return refuse(
            path, pointer + "/buffer", "the buffer that holds the compressed stream is not in the file",
            "Point \"buffer\" at a buffer with data (the GLB chunk, a .bin file next to the model or a data: URI), "
            "not at the fallback buffer that has no uri. " +
                kEncoder);
    const std::uint64_t bufferSize = mc.buffer->size;
    if (mc.offset > bufferSize || mc.size > bufferSize - mc.offset)
        return refuse(path, pointer,
                      std::format("the stream (byteOffset {}, byteLength {}) reaches past its buffer of {} bytes",
                                  std::size_t(mc.offset), std::size_t(mc.size), std::size_t(bufferSize)),
                      "Make byteOffset + byteLength fit inside the buffer. " + kEncoder);
    const bool vertices = mc.mode == cgltf_meshopt_compression_mode_attributes;
    if (vertices ? !(mc.stride >= 4 && mc.stride <= 256 && mc.stride % 4 == 0) : (mc.stride != 2 && mc.stride != 4))
        return refuse(path, pointer + "/byteStride",
                      std::format("byteStride {} is not valid for mode {}", std::size_t(mc.stride), mode_name(mc.mode)),
                      vertices ? "ATTRIBUTES needs a byteStride that is a multiple of 4 from 4 to 256."
                               : "TRIANGLES and INDICES need a byteStride of 2 or 4 (the size of one index).");
    if (mc.mode == cgltf_meshopt_compression_mode_triangles && mc.count % 3 != 0)
        return refuse(path, pointer + "/count",
                      std::format("{} indices are not a whole number of triangles", std::size_t(mc.count)),
                      "A TRIANGLES stream holds a multiple of 3 indices.");
    if (!vertices && mc.filter != cgltf_meshopt_compression_filter_none)
        return refuse(path, pointer + "/filter", "a filter is only valid on ATTRIBUTES streams",
                      "Remove \"filter\" or use mode \"ATTRIBUTES\".");
    const std::size_t stride = mc.stride;
    if ((mc.filter == cgltf_meshopt_compression_filter_octahedral && stride != 4 && stride != 8) ||
        (mc.filter == cgltf_meshopt_compression_filter_quaternion && stride != 8) ||
        (mc.filter == cgltf_meshopt_compression_filter_color && stride != 4 && stride != 8))
        return refuse(path, pointer + "/filter", std::format("this filter cannot work on elements of {} bytes", stride),
                      "OCTAHEDRAL and COLOR take 4 or 8 bytes per element, QUATERNION 8.");
    if (mc.count != 0 && stride > UINT64_MAX / mc.count)
        return refuse(path, pointer + "/count", "count * byteStride does not fit in 64 bits", kEncoder);
    const std::uint64_t decoded = std::uint64_t(mc.count) * stride;
    if (decoded != view.size)
        return refuse(path, pointer,
                      std::format("count {} x byteStride {} = {} bytes, but the buffer view's byteLength is {}",
                                  std::size_t(mc.count), stride, std::size_t(decoded), std::size_t(view.size)),
                      "Set the byteLength of the buffer view to count * byteStride, as the extension requires.");
    if (decoded > mc.size * kMaxExpansion + kExpansionSlack)
        return refuse(
            path, pointer,
            std::format("{} bytes cannot be the decoded form of a stream of {} bytes (a stream expands at most "
                        "{} times)",
                        std::size_t(decoded), std::size_t(mc.size), kMaxExpansion),
            "The stream is cut short or the count is wrong. " + kEncoder);
    return decoded;
}

// Applies the stream's filter in place.
void apply_filter(cgltf_meshopt_compression_filter filter, void* bytes, std::size_t count, std::size_t stride) {
    switch (filter) {
        case cgltf_meshopt_compression_filter_octahedral: meshopt_decodeFilterOct(bytes, count, stride); break;
        case cgltf_meshopt_compression_filter_quaternion: meshopt_decodeFilterQuat(bytes, count, stride); break;
        case cgltf_meshopt_compression_filter_exponential: meshopt_decodeFilterExp(bytes, count, stride); break;
        case cgltf_meshopt_compression_filter_color: meshopt_decodeFilterColor(bytes, count, stride); break;
        default: break;
    }
}

// Every index of a primitive must name a vertex it has. cgltf_validate checks that only for data in a buffer, and a decoded view
// lives outside the buffers, so the check is made here, once per index accessor (a few hundred primitives that share one big
// index accessor cost one scan).
Result<void> check_decoded_indices(const cgltf_data* data, std::string_view path) {
    std::vector<std::uint64_t> maxIndex(data->accessors_count, UINT64_MAX);  // UINT64_MAX = not scanned yet
    for (cgltf_size m = 0; m < data->meshes_count; ++m) {
        const cgltf_mesh& mesh = data->meshes[m];
        for (cgltf_size p = 0; p < mesh.primitives_count; ++p) {
            const cgltf_primitive& prim = mesh.primitives[p];
            const cgltf_accessor* idx = prim.indices;
            if (!idx || !idx->buffer_view || !idx->buffer_view->data || idx->is_sparse) continue;
            const std::string pointer = std::format("/meshes/{}/primitives/{}/indices", m, p);
            const cgltf_size comp = cgltf_component_size(idx->component_type);
            if (idx->type != cgltf_type_scalar || (comp != 1 && comp != 2 && comp != 4) || idx->stride != comp)
                return refuse(
                    path, pointer,
                    "the index accessor must be SCALAR with an unsigned 8, 16 or 32-bit component and no stride",
                    "Export the model again from the tool that made it.");
            const cgltf_buffer_view& view = *idx->buffer_view;
            if (idx->offset > view.size || idx->count > (view.size - idx->offset) / comp)
                return refuse(path, pointer, "the index accessor reaches past its buffer view",
                              "Export the model again from the tool that made it.");
            std::uint64_t& bound = maxIndex[std::size_t(idx - data->accessors)];
            if (bound == UINT64_MAX) {
                bound = 0;
                const auto* bytes = static_cast<const std::uint8_t*>(view.data) + idx->offset;
                for (cgltf_size i = 0; i < idx->count; ++i) {
                    std::uint64_t v = 0;
                    if (comp == 1) {
                        v = bytes[i];
                    } else if (comp == 2) {
                        std::uint16_t x;
                        std::memcpy(&x, bytes + i * 2, 2);
                        v = x;
                    } else {
                        std::uint32_t x;
                        std::memcpy(&x, bytes + i * 4, 4);
                        v = x;
                    }
                    bound = std::max(bound, v);
                }
            }
            const cgltf_size vertices = prim.attributes_count ? prim.attributes[0].data->count : 0;
            if (idx->count != 0 && bound >= vertices)
                return refuse(
                    path, pointer,
                    std::format("an index is {} but the primitive has {} vertices", std::size_t(bound),
                                std::size_t(vertices)),
                    "The compressed index stream is damaged or does not belong to these vertices: export the model "
                    "again from the tool that made it.");
        }
    }
    return {};
}

}  // namespace

Result<void> gltf_decode_compressed(cgltf_data* data, std::string_view path, const ImportLimits& limits) {
    std::uint64_t total = 0;
    bool any = false;
    for (cgltf_size i = 0; i < data->buffer_views_count; ++i) {
        cgltf_buffer_view& view = data->buffer_views[i];
        if (!view.has_meshopt_compression) continue;
        if (view.data) {  // decoded by an earlier call
            any = true;
            continue;
        }
        const cgltf_meshopt_compression& mc = view.meshopt_compression;
        const std::string pointer = std::format("/bufferViews/{}/extensions/{}", i,
                                                mc.is_khr ? "KHR_meshopt_compression" : "EXT_meshopt_compression");
        auto size = check_view(view, path, pointer);
        if (!size.ok()) return size.error();
        if (*size == 0) continue;
        total = *size > UINT64_MAX - total ? UINT64_MAX : total + *size;
        if (auto fit = check_import_limit(
                limits, ImportLimit::DecompressedBytes, total, path,
                std::format("{}: the compressed buffer views decode to {} bytes in all", pointer, total));
            !fit.ok())
            return fit;
        void* memory = data->memory.alloc_func(data->memory.user_data, std::size_t(*size));
        if (!memory)
            return refuse(path, pointer,
                          std::format("cannot allocate {} bytes for the decoded stream", std::size_t(*size)),
                          "Free memory, or split the model into several files.");
        const auto* in = static_cast<const unsigned char*>(mc.buffer->data) + mc.offset;
        int rc = 0;
        switch (mc.mode) {
            case cgltf_meshopt_compression_mode_attributes:
                rc = meshopt_decodeVertexBuffer(memory, mc.count, mc.stride, in, mc.size);
                break;
            case cgltf_meshopt_compression_mode_triangles:
                rc = meshopt_decodeIndexBuffer(memory, mc.count, mc.stride, in, mc.size);
                break;
            default: rc = meshopt_decodeIndexSequence(memory, mc.count, mc.stride, in, mc.size); break;
        }
        if (rc != 0) {
            data->memory.free_func(data->memory.user_data, memory);
            return refuse(
                path, pointer,
                std::format("the {} stream of {} bytes is damaged or cut short (it does not decode to {} elements)",
                            mode_name(mc.mode), std::size_t(mc.size), std::size_t(mc.count)),
                "Export the model again from the tool that made it; if the file was copied or downloaded, copy it "
                "again.");
        }
        apply_filter(mc.filter, memory, mc.count, mc.stride);
        view.data = memory;  // cgltf_free releases it with the rest of the file
        any = true;
    }
    if (!any) return {};
    return check_decoded_indices(data, path);
}

bool gltf_read_vec3(const cgltf_accessor* accessor, cgltf_size index, float out[3]) {
    float v[4] = {0, 0, 0, 0};
    if (!accessor || !cgltf_accessor_read_float(accessor, index, v, 4)) return false;
    out[0] = v[0];
    out[1] = v[1];
    out[2] = v[2];
    return true;
}

}  // namespace fa
