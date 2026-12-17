// The Shells component (M111.5): reflection (the doc strings are the documentation AIs read), the layer count by distance and the
// validator the scene loader calls. The drawing is in engine/render/src/renderer_shells.cpp.
#include "fa/scene/shells.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/reflect.h"

namespace fa {

int shells_layers_at(const Shells& s, float distance, float quality) {
    if (std::isnan(distance)) return 0;
    const int layers = std::clamp<int>(s.layers, kShellsMinLayers, kShellsMaxLayers);
    const float q = std::isnan(quality) ? 1.0f : std::clamp(quality, 0.0f, 1.0f);
    if (q <= 0.0f) return 0;
    const float fadeEnd = s.fadeEnd;
    if (!(distance < fadeEnd)) return 0;
    float share = 1.0f;
    const float lod = std::min(s.lodDistance, fadeEnd);
    if (distance > lod) share = std::clamp(1.0f - (distance - lod) / std::max(fadeEnd - lod, 1e-6f), 0.0f, 1.0f);
    const float scaled = float(layers) * share * q;
    return std::clamp(int(std::lround(scaled)), kShellsMinLayers, kShellsMaxLayers);
}

std::vector<WorldProblem> shells_problems(const Shells& s) {
    std::vector<WorldProblem> out;
    if (!(s.fadeEnd > s.lodDistance))
        out.push_back(
            {true, "/fadeEnd",
             std::format("Shells.fadeEnd is {:g}, not above lodDistance ({:g}), so the layers cannot thin out "
                         "between them",
                         s.fadeEnd, s.lodDistance),
             "Set fadeEnd above lodDistance, e.g. lodDistance 12 and fadeEnd 30."});
    if (s.castShadows && s.layers > 32)
        out.push_back(
            {false, "/castShadows",
             std::format("Shells.castShadows with {} layers draws every layer into every shadow map", s.layers),
             "Lower layers (16 is usually enough) or leave castShadows false: the fur shades itself with its "
             "own darker roots."});
    return out;
}

void register_shells_components(TypeRegistry& r) {
    r.add<Shells>(
         "Shells",
         "Fur, short grass or moss drawn as shells: the mesh of the entity's MeshRenderer is drawn `layers` more "
         "times, "
         "each copy pushed a little further out along the surface normal (up to `height` metres), and every layer "
         "keeps only the pixels a strand passes through, so the stack reads as thousands of strands on a mesh with no "
         "hair geometry. The strands are a procedural pattern over the mesh's UVs (`density`, `thickness`, `noise`), "
         "coloured from `rootColor` to `tipColor`, pulled by `gravity` and `curl`, and moved by the wind. Fewer layers "
         "are drawn with distance (`lodDistance`, `fadeEnd`), and the layers are skipped past `fadeEnd`: only the "
         "entity's own mesh is left, so give the MeshRenderer a colour near `rootColor` (or `tipColor`) for the "
         "distance. For a mesh with a MeshRenderer on the same entity: a static mesh, or a skinned one, whose layers "
         "follow the bones of its Animator (a mesh that blends morph targets gets no layers yet); it needs the "
         "Mesh3D feature. The layers are opaque cut-outs: a lot of overdraw, so keep "
         "`layers` low and the entity small on screen (the overdraw and cost debug views leave the layers out). Layers "
         "do not cast shadows "
         "unless `castShadows` is on, and ray tracing does not see them. docs/OUTDOORS.md, \"Shells\".",
         "3D")
        .field("layers", &Shells::layers,
               "How many shell copies of the mesh are drawn up to lodDistance, 2..64. More layers make a smoother, "
               "denser coat and cost more (each is a full draw of the mesh). Default 16.")
        .range(2, 64)
        .field("height", &Shells::height,
               "Metres from the surface to the tip of the longest strand, 0.001..2: the layers are spread evenly over "
               "this height along the surface normal, in world metres whatever the entity's scale. Default 0.05.")
        .range(0.001f, 2)
        .field("density", &Shells::density,
               "Strands per UV unit along each side of the mesh's UV square (so density 100 on a mesh whose UVs cover "
               "0..1 once is 100 x 100 strands); a mesh whose UVs repeat or are small shows more or fewer strands per "
               "metre. 1..4000. Past about 8 strands per screen pixel the pattern turns to noise: lower it or give the "
               "mesh larger UVs. Default 120.")
        .range(1, 4000)
        .field("thickness", &Shells::thickness,
               "The width of a strand at its root as a share of its cell, 0.05..1: strands taper to a point at their "
               "tips. Thin strands look like hair, 1 fills the layer like moss. Default 0.6.")
        .range(0.05f, 1)
        .field("rootColor", &Shells::rootColor,
               "Colour of the strands at the surface (the alpha is not used). The roots are also shaded darker, as the "
               "light does not reach them. Default a dark brown.")
        .field("tipColor", &Shells::tipColor,
               "Colour of the strands at their tips; each strand also varies a little around the blend. Default a "
               "light brown.")
        .field("noise", &Shells::noise,
               "Seed of the strand pattern (which cell has which strand, its length, its slight offset and shade): "
               "the same seed on the same mesh always gives the same coat. Default 1.")
        .field("gravity", &Shells::gravity,
               "World-space metres the strand tips are pulled by, [x, y, z], -10..10: the top layer moves by the whole "
               "vector, the layers below by the square of their share of the height, so the strands bend and the roots "
               "stay put. [0, -0.02, 0] (default) droops slightly; [0, 0, 0] stands straight.")
        .range(-10, 10)
        .field("curl", &Shells::curl,
               "0..1: how far the strands wave sideways along the surface (a wave around the strand's height, in "
               "phase with its place), as a share of `height`. 0 (default) = straight.")
        .range(0, 1)
        .field("lodDistance", &Shells::lodDistance,
               "Metres from the camera up to which every layer is drawn, 0..100000; from there to fadeEnd the number "
               "of layers falls linearly (never below 2). The height of the coat does not change, the layers just "
               "get further apart. Default 12.")
        .range(0, 100000)
        .field("fadeEnd", &Shells::fadeEnd,
               "Metres from the camera beyond which no layer is drawn, 0..100000; above lodDistance (an error "
               "otherwise). Default 30.")
        .range(0, 100000)
        .field("castShadows", &Shells::castShadows,
               "Whether the layers cast shadows (each into every shadow map: expensive, and the cut-out strands make "
               "a noisy shadow). false (default): the fur darkens toward its roots instead, and the entity's own mesh "
               "keeps the MeshRenderer.castShadows it has.")
        .field("windStrength", &Shells::windStrength,
               "Metres the tips sway in a breeze of the component's own, 0..2, with a phase that follows the surface "
               "so neighbouring strands move together; the roots stay put. 0 (default) = no sway of its own.")
        .range(0, 2)
        .field("sceneWind", &Shells::sceneWind,
               "How much the scene's wind (SceneSettings.wind, with its gusts: the same noise as the plants) leans the "
               "strands, 0..4: at 1 (default) the tips lean 0.02 m for every m/s of wind at the entity (at most 60% of "
               "`height`), along the wind's horizontal direction, the roots staying put; the graphics preset's "
               "vegetationQuality full adds a swing across it and a small flutter of the tips, cheap only the lean, "
               "off draws no layers. It adds to windStrength. 0 = ignores the wind. docs/OUTDOORS.md, \"Wind\".")
        .range(0, 4);
}

}  // namespace fa
