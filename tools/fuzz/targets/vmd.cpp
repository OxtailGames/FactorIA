// MikuMikuDance motions: assets.import of a .vmd (import_vmd_bytes) on a fixed model: an IK leg, an appended bone, a
// morph and a bone morph. Keys at any frame with any numbers and curves, names cut anywhere, counts larger than the file
// and camera motions come from any bytes; a motion too large to bake is refused before it is allocated.
#include <cstddef>
#include <cstdint>
#include <vector>

#include "assets_internal.h"
#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fuzz_support.h"

namespace {

// The data assets.import keeps in a model's .glb, its names those the seeds use.
constexpr const char* kModel =
    R"json({"nodes": [{"name": "Mesh", "extras": {"factoriaMmd": {"version": 1, "scale": 0.08,
 "bones": [
  {"name": "leg_l", "original": "leg", "position": [0, 10, 0], "parent": -1},
  {"name": "knee_l", "original": "knee", "position": [0, 5.5, -0.1], "parent": 0},
  {"name": "ankle_l", "original": "ankle", "position": [0, 1, 0], "parent": 1},
  {"name": "leg_ik_l", "original": "ik", "position": [0, 1, 0], "parent": -1, "translatable": true,
   "ik": {"target": 2, "loops": 8, "limit": 2,
          "links": [{"bone": 1, "min": [-3.14, 0, 0], "max": [-0.01, 0, 0]}, {"bone": 0}]}},
  {"name": "eye", "original": "eye", "position": [0, 12, 0], "parent": -1,
   "append": {"source": 0, "ratio": -0.5, "rotate": true, "translate": true}}
 ],
 "morphs": [{"name": "blink", "original": "blink"}],
 "boneMorphs": [{"name": "lift", "original": "lift", "bones": [{"bone": 4, "translation": [0, 1, 0],
                "rotation": [0, 0, 0, 1]}]}]}}}]})json";

}  // namespace

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    const std::vector<std::uint8_t> bytes(data, data + size);
    fa::assets_detail::ImportRequest request;
    request.source = "fuzz.vmd";
    request.dest = "assets/fuzz.anim.json";
    request.model = "assets/fuzz.glb";
    request.limits.maxDecompressedBytes = 8u << 20;  // of the baked samples
    try {
        auto out = fa::assets_detail::import_vmd_bytes(bytes, request, [] { return fa::parse_json(kModel, "model"); });
        if (out.ok()) (void)out->details.dump();
    } catch (const fa::CommandError&) {  // the one exception a command handler may throw
    }
    return 0;
}
