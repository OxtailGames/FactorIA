// assets.optimize_report (M88.1): what the textures and meshes of a project cost on each platform, what to change and how
// much it saves, and an estimate of the GPU memory a scene needs. docs/performance/PERFORMANCE_BUDGETS.md.
//
// Everything here is an ESTIMATE made from file headers and the engine's own layouts, without a GPU: the numbers say so
// (`estimate: true`), and `measure` on the command puts the measured texture memory beside them.
#pragma once

#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"

namespace fa {

class CommandRegistry;

// A class of device a game plans its memory for. `gpuMemoryMB` is what a game may plan to use for its textures, meshes and
// render targets together (a planning figure, below the device's total memory), not a limit the hardware reports.
struct DeviceBudget {
    std::string id;                      // "phone-low", "phone-mid", ...
    std::string name;                    // "Low-end phone (2 GB RAM)"
    std::vector<std::string> platforms;  // the export platforms the class runs
    double gpuMemoryMB = 0;
    std::string doc;
};
const std::vector<DeviceBudget>& device_budgets();
// The class `platform` is judged against when the project sets no `budgets.sceneMemoryMB` for it.
const DeviceBudget& default_device_budget(std::string_view platform);

// How a texture is held in GPU memory on a platform: "rgba8" (4 bytes a pixel) or "uastc"/"etc1s" (the engine transcodes both
// to the GPU's block format, 16 bytes per 4x4 block).
// `compression` is the texture's import setting (auto, none, uastc, etc1s; "" = auto). The export writes KTX2 on the mobile
// platforms under `auto` and on any platform, the web included, under an explicit uastc or etc1s (a texture whose size is not a
// whole number of 4x4 blocks stays PNG). This function says what the GPU holds: the web always answers "rgba8", because WebGL2
// guarantees no compressed format and the loader transcodes the KTX2 file to RGBA8 when the browser has none.
std::string texture_memory_format(std::string_view platform, std::string_view compression, int width, int height);
// Bytes in GPU memory with the whole mip chain: RGBA8 is w*h*4 per level; a block format rounds each level up to whole blocks.
std::uint64_t texture_memory_bytes(int width, int height, std::string_view format);
// The bytes of a mesh in the renderer's buffers: 52 bytes per vertex (MeshVertex) and 4 per index (32-bit indices). Skin
// weights (20 bytes per vertex) and second UV sets are not counted: the real number is a little higher.
std::uint64_t mesh_memory_bytes(std::uint64_t vertices, std::uint64_t indices);

// One fix that saves something, as a finding lists it.
struct OptimizeFix {
    std::string command;  // the command or setting that does it ("model.generate_lods")
    std::string text;     // the sentence that says what to do
    std::uint64_t savedDiskBytes = 0;
    std::uint64_t savedMemoryBytes = 0;
};
struct MeshReportInfo {
    std::string path;
    std::uint64_t vertices = 0, triangles = 0;
    std::uint64_t fileBytes =
        0;  // on disk: a .gltf counts its JSON and its external .bin buffers (the export decides on the total)
    // What the project says for the model's export steps ("auto", "on" or "off", fa/tooling/export_settings.h): export.meshes of
    // factoria.json, or the import setting of the model in assets.json when it names one (then `...FromModel` is true).
    std::string quantize = "auto", compress = "auto";
    bool quantizeFromModel = false, compressFromModel = false;
};
// THE HOOK for the fixes that only the export can do for a mesh (geometry compression, `export.meshes`): the fixes a mesh
// can have on `platform` beyond simplifying it. A step that the export would not run for this mesh on `platform` (the setting
// is "off", or it is "auto" and the platform does not get it) gives a fix that names the setting to turn on and an ESTIMATE of
// the disk bytes it saves (from the vertex and triangle counts, no encoder runs: the real number is in the export report's
// geometry rows). Nothing when the export already runs the step, for a model under the size the export leaves alone, and for
// quantisation on a desktop platform (lossy, and the export's own default leaves it off there). The report adds whatever it
// returns to the mesh's findings. Keep this function the one place that knows about them.
std::vector<OptimizeFix> optimize_extra_mesh_fixes(const MeshReportInfo& mesh, std::string_view platform);

void register_optimize_report_command(CommandRegistry& registry, const std::string& projectDir);

}  // namespace fa
