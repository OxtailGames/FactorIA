// glTF / GLB files through cgltf: the skeleton and animation reader (parse_skeleton), the mesh reader behind the model
// importer (read_gltf_mesh_bytes) and the validator behind assets.validate_model (validate_gltf: it runs on files the other two
// refuse and must report them without reading outside a buffer). The readers must refuse a file whose accessors point outside its buffers, and neither may build
// a mesh or a skeleton of unbounded size from a small file.
#include <cstddef>
#include <cstdint>
#include <vector>

#include "fa/scene/gltf_mesh.h"
#include "fa/scene/gltf_validate.h"
#include "fa/scene/skeleton.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), fa::fuzz::empty_project(), true);
    (void)once;
    const std::vector<std::uint8_t> bytes(data, data + size);
    (void)fa::parse_skeleton(bytes, "fuzz.glb");
    (void)fa::read_gltf_mesh_bytes(bytes, "fuzz.glb");
    fa::GltfValidateOptions options;
    static const std::vector<std::uint8_t> shortBuffer(64,
                                                       0);  // an external buffer that is shorter than most files say
    options.readSidecar = [](const std::string&, std::string&) { return &shortBuffer; };
    (void)fa::validate_gltf(bytes, "fuzz.glb", options);
    return 0;
}
