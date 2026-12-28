// A software view of meshes (model.preview and the editor's Model panel): shaded or wireframe, from any side, no graphics device.
// Deterministic and cheap, so it runs in a headless session, a test and an editor frame alike.
//
// Back faces are drawn in a dark red so a triangle that faces the wrong way is visible at a glance. A mesh may carry a part to
// highlight (the part picked in the panel).
#pragma once

#include <atomic>
#include <map>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/math.h"
#include "fa/scene/mesh_store.h"

namespace fa {

// A picture drawn on a mesh through its uvs (the Modeler's paint view): uv (u, v) is the picture's point (u * width, v * height),
// read bilinearly. Only in the Shaded mode with `shaded` on; the item's colours are not used then.
struct ModelViewAtlas {
    const Image* picture = nullptr;  // straight alpha
    std::vector<Color>
        under;  // what shows where the picture is transparent, per submesh, as encoded values; missing: its colour
    bool grey = false;  // the picture's red is a value, drawn as a grey
    bool lit = true;    // shaded like a surface colour; false: the values themselves, with a light shading for the form
};

struct ModelViewItem {
    const MeshData* mesh = nullptr;
    Vec3 offset{};      // added to every position
    bool flat = false;  // ignore the materials and colors: one colour, shaded
    Color flatColor{0.6f, 0.65f, 0.75f, 1};
    bool wire = true;                       // take part in the wireframe overlay (the reference figure does not)
    std::string highlightPart;              // submeshes of this part are drawn in the accent colour ("" = none)
    const ModelViewAtlas* atlas = nullptr;  // ignored when the mesh has no uvs
};

// What a view paints (M88). The three analysis modes read like the GPU views of render.debug_view (docs/rendering/RENDERING_PASSES.md,
// "Overdraw, cost and texel density") and draw no ground, wireframe or highlight:
//   Shaded    today's picture.
//   Normals   the world normal as a colour: (x, y, z) * 0.5 + 0.5 in red, green, blue (a +Y surface is green).
//   UvDensity the texels of the base colour texture per screen pixel of each triangle, against a target of 1: blue 1/4 and less, green 1,
//             red 4 and more; a magenta and grey checker where the mesh has no texture coordinates, plain grey where it has no texture
//             (or its size is not in `textureSizes`).
//   Overdraw  the triangles covering each pixel, hidden and back faces included (no depth test): dark blue 1, green 2, yellow 4, red 8 and
//             more; black where none is drawn.
enum class ModelViewMode { Shaded, Normals, UvDensity, Overdraw };

// The heat palette of the counts: t = 0 dark blue, 1/3 green, 2/3 yellow, 1 red (the GPU view's `dv_heat`). t is clamped to 0..1.
Color model_view_heat_color(double t);
// The texel density palette: t = 0 blue, 1/2 green, 1 red (the GPU view's `dv_density`). t is clamped to 0..1.
Color model_view_density_color(double t);

struct ModelViewOptions {
    ModelViewMode mode = ModelViewMode::Shaded;
    // Size in pixels of the base colour textures, by MeshMaterial::texture: what UvDensity multiplies the uv area by.
    std::map<std::string, std::pair<int, int>> textureSizes;
    int width = 384, height = 384;
    double yawDeg = 30;    // 0 looks at the front (+Z side) of the model, 90 from its +X side
    double pitchDeg = 20;  // above the horizon
    bool orthographic = false;
    bool shaded = true;
    bool wireframe = false;  // edges over the shading (or alone, with `shaded` false: hidden edges stay hidden)
    bool ground = true;      // a grid on y = 0
    int supersample = 2;     // 1 to 3: samples per pixel side
    Vec3 center{};           // what the camera looks at and frames; radius <= 0 = frame the items
    double radius = 0;
    double zoom = 1;  // > 1 closer
    Color background{0.13f, 0.14f, 0.17f, 1};
};

struct ModelViewFrame {
    Vec3 center{};
    double radius = 1;
};
// The sphere around the items' bounds (offsets applied) that views frame; radius at least 0.05.
ModelViewFrame frame_model_items(const std::vector<ModelViewItem>& items);

// The camera render_model_view builds for `options` looking at (`center`, `radius`), at the size of the picture (width x height, no supersampling):
// what an overlay (bones, gizmos, handles drawn over the picture) projects with and what picking casts rays through. Pixels are the picture's, y down.
struct ModelViewCamera {
    Vec3 eye{}, right{}, up{}, forward{};
    bool orthographic = false;
    double focal = 1;       // pixels per unit at depth 1 (perspective) or per metre (orthographic)
    double cx = 0, cy = 0;  // the pixel the camera looks through
    // Where world point `p` falls: false when it is behind the camera. `depth` is the distance along `forward`.
    bool project(Vec3 p, double& sx, double& sy, double& depth) const;
    // The ray through pixel (sx, sy): its origin and unit direction.
    void ray(double sx, double sy, Vec3& origin, Vec3& direction) const;
};
ModelViewCamera model_view_camera(const ModelViewOptions& options, Vec3 center, double radius);

// The items seen from the camera of `options`. Always returns an image of options.width x options.height.
// Once `cancel` is set nobody wants the picture any more: what is left of it is not drawn.
Image render_model_view(const std::vector<ModelViewItem>& items, const ModelViewOptions& options,
                        const std::atomic<bool>* cancel = nullptr);

// A 1.8 m figure of simple parts, standing on y = 0, centred on x = z = 0, facing +Z: the scale reference beside a model.
const MeshData& model_reference_figure();

// Where the reference figure stands beside a model whose bounds are given: to the right (+X) of it with a gap, on the ground.
Vec3 reference_figure_offset(Vec3 modelMin, Vec3 modelMax);

}  // namespace fa
