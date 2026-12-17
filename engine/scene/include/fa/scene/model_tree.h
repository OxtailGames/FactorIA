// The `tree` operation of a model document (M111): a tree, a bush, a palm or a tuft of grass grown from a few numbers. The grower is
// our own recursive one: every random choice comes from a hash of the seed and the path of the branch (child 3 of child 1 of the
// trunk), never from rand() or from the order the branches are made in, and the trigonometry is fa::det, so the same fields give the
// same bytes on every platform. model_doc.cpp lists the operation in the catalog and model_eval.cpp builds it.
//
// Parts of the result: `trunk`, `branches` (levels and twigs), `leaves` and `roots`. Materials a document usually has: `bark` (trunk,
// branches, roots) and `leaf` (leaves). Every vertex has a colour (bark or leaf tint). Bark uvs: u goes round the branch in whole
// turns, v along its length, so a square bark texture stays square at the base of each branch. Leaf cards map the whole `leaf` texture
// (v = 1 at the attached edge, 0 at the tip). With `windData` on, the mesh carries the wind channel of ModelMesh::windData (r trunk
// bend, g branch, b leaf flutter, a phase per branch), saved as COLOR_1 of the baked .glb (docs/MODELING.md, "Wind data").
#pragma once

#include <string>
#include <vector>

#include "fa/scene/model_doc.h"

namespace fa {

// One level of branching. Level 0 of `levels` grows on the trunk, level 1 on the branches of level 0, and so on.
struct ModelTreeLevel {
    int count = 6;           // branches of this level on each branch (or the trunk) of the level before
    float angle = 50;        // degrees from the direction of the parent
    float length = 0.6f;     // as a fraction of the parent's length
    float radius = 0.5f;     // as a fraction of the parent's radius where the branch starts
    float curl = 10;         // degrees of random bend added at every segment of the branch
    float gravity = 0;       // -1 (branches rise) to 1 (they droop)
    float lightPull = 0.2f;  // 0 to 1: how much the branch turns up towards the sky as it grows
    int children = 0;        // twigs that fork near the tip of each branch of this level and carry its leaves
};

struct ModelTreeLeaves {
    std::string mode;    // "cards" (crossed quads), "mesh" (a small leaf mesh), "none"; "" = the preset's
    float size = -1;     // metres: the side of a card, or the length of a leaf mesh (< 0: the preset's)
    float density = -1;  // leaves per metre of the thinnest branches (< 0: the preset's)
    int count = 0;       // 0: as many as `density` gives; above 0: at most this many in all
    int cross = -1;      // cards: 1 two crossed quads, 0 one quad (needs a double sided material); -1: the preset's
    std::string
        material;  // a key of the document's `materials`; "" = "leaf" when the document has it, else the node's own
    bool hasCut = false;    // `cut` was given: reserved for foliage.cut_cards, the grower ignores it
    int cutBudget = 8;      // `cut.budget`: vertices a card keeps when it is cut to its alpha outline
    float cutAlpha = 0.5f;  // `cut.alpha`: alpha above which a pixel is inside the outline
};

// A `tree` node read from its fields. The fields the preset decides (a negative number, or `has*` false) are filled in by the grower.
struct ModelTreeParams {
    std::string preset = "oak";  // "oak", "conifer", "palm", "bush", "dead" or "grass"
    int seed = 1;
    float height = -1;  // metres; < 0: the preset's
    float trunkRadius = -1;
    float trunkTaper = -1;
    std::vector<ModelTreeLevel> levels;  // empty: the preset's levels
    bool hasLevels = false;              // `levels` was given (an empty list then means a bare trunk)
    int rootCount = -1;                  // < 0: the preset's
    float rootSpread = -1;
    ModelTreeLeaves leaves;
    bool hasLeaves = false;  // `leaves` was given
    bool windData = true;
    int segments = 8;  // pieces along the trunk and along each branch
    int sides = 8;     // sides round the trunk (branches use fewer)
    std::string barkMaterial;
};

// The catalog entry (fields, defaults, ranges and doc strings).
ModelOpInfo model_tree_op_info();

// The node's `params` as the grower's parameters (defaults of the nested fields filled in).
ModelTreeParams model_tree_op_read(const Json& params);

// What is wrong in `levels` (a list of objects) or `leaves` (an object): each pointer is relative to the field ("/0/angle", "/mode").
std::vector<ModelIssue> model_tree_levels_problems(const Json& levels);
std::vector<ModelIssue> model_tree_leaves_problems(const Json& leaves);

// What the grower made, counted: branches (all levels, trunk not counted), twigs (the `children` forks), roots and leaves.
// The counts are the ones model_tree_estimate gives before anything is built.
struct ModelTreeStats {
    int branches = 0, twigs = 0, roots = 0, leaves = 0;
    std::size_t vertices = 0, triangles = 0;
};

// Most leaves and most branches (levels, twigs and roots) one tree node may make; the vertex count must also stay under
// kMaxProceduralVertices.
inline constexpr int kTreeMaxLeaves = 50000;
inline constexpr int kTreeMaxBranches = 20000;
// The parts of the result, in the order of ModelMesh::triParts before the evaluator maps them to its own groups.
inline constexpr const char* kTreePartNames[4] = {"trunk", "branches", "leaves", "roots"};

struct ModelTreeResult {
    ModelMesh mesh;  // triParts are indices into kTreePartNames
    ModelTreeStats stats;
};

// How big the tree will be, worked out from the numbers alone (no geometry): the counts are exactly the ones the grower makes
// (vertices and triangles include the leaves kept by `leaves.count`). Cheap even for huge levels, so a document is checked before
// the grower runs.
ModelTreeStats model_tree_estimate(const ModelTreeParams& params);

// What is wrong with the whole node: too many leaves or branches, a mesh that would pass kMaxProceduralVertices, a grass tuft without
// blades. Pointers are relative to the node ("/leaves/density", "/levels/1/count") and the hints say what to lower.
std::vector<ModelIssue> model_tree_problems(const ModelTreeParams& params);

// Grows the tree: the same params give the same bytes. Fails with the first model_tree_problems entry.
Result<ModelTreeResult> model_tree(const ModelTreeParams& params);

}  // namespace fa
