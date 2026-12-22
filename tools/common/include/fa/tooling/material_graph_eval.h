#pragma once

// A node graph material evaluated on the CPU, one point of a surface at a time, so that a model bake can paint it into a
// texture (texturing.fills). The nodes compute what their GLSL computes, in float, with the engine's own math: the
// picture looks like the GPU's, it is not equal to it bit for bit (and the noise hashes differ in the last digits from
// one GPU to another as well). Nodes that need a camera, the clock or a sprite or post pass cannot be evaluated: the
// error names the node and says what to do.

#include "fa/core/image.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"

#include <functional>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

namespace fa {

// What bounds the work: a graph file of more is refused, and so is a graph whose nodes cost more than this per point
// (a math node 1, a texture or a noise 4 to 6, fbm 5 per octave, voronoi and triplanar 12).
inline constexpr std::size_t kGraphEvalMaxNodes = 256;
inline constexpr std::size_t kGraphEvalMaxLinks = 1024;
inline constexpr int kGraphEvalMaxCost = 400;

// What a graph is given at one point. Position and normal are what `position.world` and `normal.world` read (a model
// bake gives the model's own space). uv (0, 0) is the top left of a texture.
struct GraphPoint {
    Vec2 uv;
    Vec3 position;
    Vec3 normal{0, 1, 0};
    Vec4 vertexColor{1, 1, 1, 1};
};

// The values of the output node at a point, every number finite (a division by zero and the like give 0). One that the
// graph does not set keeps the value here. Colours are as the graph computes them, not clamped and not converted.
struct GraphSample {
    Vec3 albedo;
    float alpha = 1;
    Vec3 emission;
    float metallic = 0;
    float roughness = 0;
};

struct GraphEvalProgram;  // the compiled graph

class GraphEvaluator {
public:
    // A project picture for a `texture`, `texture.normal` or `triplanar` node.
    using ImageSource = std::function<Result<Image>(const std::string&)>;

    // Reads `<projectDir>/<material>`, a material of kind mesh with a graph, with `params` over the defaults of its
    // params ({"name": number or array, or "#rrggbb" for a colour}). Fails, naming the file and the node, when the
    // material is not one, when a node that feeds the output cannot be evaluated, when a param is unknown or has the
    // wrong value and when a texture is missing.
    static Result<GraphEvaluator> load(const std::string& projectDir, const std::string& material, const Json& params,
                                       const ImageSource& images);

    // The output node has a link or a constant for "albedo", "alpha", "emission", "metallic" or "roughness".
    bool sets(std::string_view output) const;
    // The other fields of the output node the graph sets (occlusion, normal, tangentNormal, vertexOffset): no sample
    // holds them.
    const std::vector<std::string>& ignored() const;
    // Thread safe. `vertexColor` is read by the node `vertex.color` only.
    GraphSample sample(const GraphPoint& point) const;
    // The material file and the textures read, project-relative.
    const std::vector<std::string>& files() const;

private:
    std::shared_ptr<const GraphEvalProgram> program_;
};

}  // namespace fa
