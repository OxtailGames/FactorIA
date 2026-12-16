// The `tree` operation of a model document (M111): a tree, a bush, a palm or a tuft of grass grown from a few numbers. Its fields are
// fixed here so the other parts of the milestone (the commands, the editor, the examples) can name them; the grower itself is a later
// package, so model_tree() returns an error that says so. This file is the part of the operation that lives next to the kernel;
// model_doc.cpp lists it in the catalog and model_eval.cpp builds it.
//
// Parts of the result: `trunk`, `branches`, `leaves`, `roots`. Materials a document usually has: `bark` (trunk, branches, roots) and
// `leaf` (leaves). With `windData` on, the mesh carries the wind channel of ModelMesh::windData (r trunk bend, g branch, b leaf
// flutter, a phase per branch), saved as COLOR_1 of the baked .glb (docs/MODELING.md, "Wind data").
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
    std::string mode = "cards";  // "cards" (crossed quads), "mesh" (a small leaf mesh), "none"
    float size = 0.3f;           // metres: the side of a card, or the length of a leaf mesh
    float density = 20;          // leaves per metre of the thinnest branches
    int count = 0;               // 0: as many as `density` gives; above 0: at most this many in all
    std::string material;        // a key of the document's `materials`; "" = "leaf" when the document has it, else the node's own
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

// Grows the tree. Until the grower lands (a later package of M111) this returns an error that says so.
Result<ModelMesh> model_tree(const ModelTreeParams& params);

}  // namespace fa
