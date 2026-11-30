// Wavefront OBJ files: assets.import of an .obj (import_obj_text: faces with negative and missing indices, groups,
// usemtl) and of its .mtl. The input is the OBJ, then a NUL byte, then the text of the .mtl that the `mtllib` line of the OBJ
// reads; no file is looked for, so nothing outside the input is read and nothing is written.
#include <cstddef>
#include <cstdint>
#include <string>

#include "assets_internal.h"
#include "fa/core/command.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    const std::string_view all = fa::fuzz::as_text(data, size);
    const std::size_t nul = all.find('\0');
    const std::string obj(all.substr(0, nul));
    const std::string mtl(nul == std::string_view::npos ? std::string_view() : all.substr(nul + 1));
    fa::assets_detail::ImportRequest request;
    request.source = "fuzz.obj";
    request.dest = "assets/models/fuzz.gltf";
    try {
        (void)fa::assets_detail::import_obj_text(obj, request, &mtl);
    } catch (const fa::CommandError&) {
    }
    return 0;
}
