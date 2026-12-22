// Model documents (`*.model.json`, format "factoria.model/1", schemas/model.schema.json, docs/MODELING.md): a 3D model written as a tree of
// operations instead of a mesh file. The tree is parametric primitives (box, rounded_box, cylinder, cone, sphere, capsule, torus,
// grid, stairs, arch, pipe, text, and the generators lathe, sweep and loft), groups, MODIFIERS (a node that wraps the nodes below it and
// changes their combined mesh: mirror, array, bevel, subdivide, boolean... model_modifiers.h), and a transform on any node; a node may name a PART (a labelled piece of the model that
// ends up as its own submesh) and a MATERIAL (an entry of the document's `materials`) and give VERTEX COLOURS, all inherited by
// the nodes below it. Evaluating the document gives a mesh in the form MeshStore and `mesh.save` take, so a model can be baked to
// a .glb (tools/common: model.bake), used as a procedural mesh, or checked.
//
// Determinism. The same document gives the same bytes on every platform: the kernel (model_kernel.h) uses only + - * / sqrt and fa::det
// trigonometry, nodes are evaluated in document order and the only outside input is the font of a `text` node, which is data the
// engine ships (or a project file the recipe records).
//
// This file is the document: the catalog of operations, reading and checking (every problem listed with its JSON pointer and the fix),
// editing helpers and evaluation. GPU-free, in fa_scene.
#pragma once

#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/model_face.h"
#include "fa/scene/model_kernel.h"
#include "fa/scene/model_morph.h"
#include "fa/scene/model_texture.h"
#include "fa/scene/model_uv.h"

namespace fa {

inline constexpr const char* kModelDocFormat = "factoria.model/1";
inline constexpr const char* kModelDocSuffix = ".model.json";
inline constexpr std::size_t kModelDocMaxNodes = 2048;  // nodes in one document, groups included
inline constexpr int kModelDocMaxDepth = 16;            // levels of nested groups and modifiers
inline constexpr std::size_t kModelDocMaxKnobs = 256;   // knobs in one document

// One problem of a document: where (a JSON pointer such as "/nodes/2/radius"), what is wrong, and how to fix it.
struct ModelIssue {
    std::string pointer;
    std::string message;
    std::string hint;
};

// One field of an operation, as the catalog lists it and as the reader checks it. `type`:
//   "number", "integer", "boolean", "string", "choice" (one of `choices`), "vec3" ([x, y, z]), "size3" (a number for all three, or
//   [x, y, z]), "count3" (an integer for all three, or [x, y, z]), "count2" (an integer for both, or [x, z]), "color" ([r, g, b] or
//   [r, g, b, a] in 0..1, or "#rrggbb" / "#rrggbbaa"), "points2" (a list of [a, b] pairs), "points3" (a list of [x, y, z]), "splinepoints" (the points of a Spline component: a list of objects, checked by spline_problems), "strata" (the layers of an sdf node, checked by model_strata_problems), "treelevels" / "treeleaves" (the branch levels and the leaf settings of a tree node, checked by model_tree_levels_problems / model_tree_leaves_problems), "rings" (a list
//   of lists of [x, y, z]: the sections of a loft), "loops" (a list of closed loops, each a list of [a, b] pairs: the holes of an outline), "profile" (one of `choices`, or a curve [[t, h], ...]: an outline's height), "nodes" (a list of nodes), "faces" / "edges" (a selection query, an object with a `by`:
//   model_select.h, docs/modeling/MODELING_EDITING.md "Selections and edits").
// `min` / `max` bound every number inside a vec / points field; `minItems` / `maxItems` bound the length of a points list or of the list of
// sections of "rings" and loops of "loops", and `innerMinItems` / `innerMaxItems` the points of each section or loop.
struct ModelFieldInfo {
    std::string key;
    std::string type;
    std::string doc;
    bool required = false;
    std::optional<double> min, max;  // numbers and integers; for size3 / count3 / count2 / vec3 each entry
    std::optional<Json>
        def;  // the default; absent when the field has none (left out = the kernel's own rule, said in `doc`)
    std::vector<std::string> choices;
    std::optional<int> minItems, maxItems;            // points2, points3, rings: how many entries
    std::optional<int> innerMinItems, innerMaxItems;  // rings: how many points in each section
};
struct ModelOpInfo {
    std::string op;
    std::string
        kind;  // "primitive" (makes geometry; takes `align`), "modifier" (changes the mesh of its `children`), "group", "sdf" (meshes its signed-distance children; takes `align`), "sdf_group" or "sdf_shape" (the nodes inside an sdf)
    std::string doc;                     // what it makes, with its orientation and size
    std::vector<ModelFieldInfo> fields;  // the fields of this operation (not the common ones)
};
// Every operation the format knows, primitives first, in the order the docs describe them.
const std::vector<ModelOpInfo>& model_ops();
// The fields every node takes (op, id, note, enabled, part, material, color, position, rotation, scale), then `align` which only the
// primitives take.
const std::vector<ModelFieldInfo>& model_common_fields();
const std::vector<ModelFieldInfo>& model_align_fields();
// The JSON schema of the whole format, built from the catalog; schemas/model.schema.json is this, written out (a test keeps them equal).
Json model_doc_schema();

// A node of the tree. `params` has every field of the operation with its default filled in and checked (an optional field with no default
// is present only when the document gave it); vec fields are normalised to arrays ([x, y, z]).
struct ModelNode {
    std::string op;
    std::string id;  // "" = none; unique in the document when given
    std::string note;
    bool enabled = true;
    std::optional<std::string> part;      // the part this node and the nodes below it belong to
    std::optional<std::string> material;  // a key of ModelDoc::materials
    std::optional<Vec4> color;            // vertex colours
    Vec3 position{0, 0, 0};
    Vec3 rotation{0, 0, 0};  // degrees, Euler (pitch x, yaw y, roll z), applied roll, pitch, then yaw
    Vec3 scale{1, 1, 1};
    std::string align = "center";  // primitives: "center", "bottom" or "top"
    Json params = Json::object();
    std::vector<ModelNode> children;  // groups and modifiers
    std::string pointer;              // where it is in the document: "/nodes/0/children/1"
};

// One knob of a document's `knobs` section: a named, documented value that node params (and material values) refer to with
// {"$knob": "<name>"}, so a kit (a house, a crate, a tree) is one document with a few settings. `type` is taken from the default:
// "number", "boolean", "color" (an [r, g, b] list or "#rrggbb") or "string" (a part or material name, a text).
struct ModelKnob {
    std::string name;
    std::string type;
    std::string doc;  // what the knob changes (required in the document)
    Json def;         // the declared default
    Json value;       // what the references got: the override when parse_model_doc was given one, else `def`
    bool overridden = false;
    std::optional<double> min, max,
        step;                       // numbers: the range (checked) and the step a slider moves by (a hint, not checked)
    std::vector<Json> choices;      // the only values allowed; empty = any in range
    std::vector<std::string> uses;  // the JSON pointers of the references, in document order
};
// Knob values that replace the defaults: {name: value}. The names must be knobs the document declares.
using ModelKnobValues = std::map<std::string, Json>;
// Reads `{name: value}` (the `knobs` argument of model.bake and model.preview). Fails, naming `what` (an argument path such as "/knobs"),
// when it is not an object.
Result<ModelKnobValues> model_knob_values_from_json(const Json& json, std::string_view what = "/knobs");

struct ModelDoc {
    std::string doc;
    std::string outputPath;  // where bake writes the .glb (project-relative); "" = next to the document
    Json
        gameReady;  // the "gameReady" object, checked and with its defaults filled in (null = the document has none); read it with parse_game_ready (model_game_ready.h)
    std::vector<std::pair<std::string, MeshMaterial>> materials;  // in document order; the key is the material's name
    std::vector<ModelNode> nodes;
    std::optional<ModelUvSettings> uv;        // the `uv` section (model_uv.h): none = every primitive keeps its own uvs
    std::optional<ModelTexturing> texturing;  // the `texturing` section (model_texture.h): none = no texture is baked
    std::optional<ModelVertexColors>
        vertexColors;  // the `vertexColors` section (model_texture.h): none = the nodes' own colours
    std::vector<std::pair<std::string, ModelMaterialTexturing>>
        materialTexturing;  // per material of `materials`, same order: mapping, textureScale...
    const ModelMaterialTexturing* texturing_of(const std::string& material) const;  // nullptr for "" or an unknown name
    std::vector<ModelKnob> knobs;  // the `knobs` section, in declared order
    std::optional<ModelFace>
        face;  // the `face` section (model_face.h): where the eyes, mouth and jaw are; none = the model has none
    std::vector<ModelMorph>
        morphs;  // the `morphs` section (model_morph.h): the blend shapes the .glb carries; their sources are evaluated by the tools
    std::vector<ModelIssue>
        warnings;  // what is valid but probably not meant (a knob no node refers to); the errors are parse_model_doc's `issues`
    const ModelKnob* knob(const std::string& name) const;  // nullptr for an unknown name
};

// Reads the `uv` section of a document (the JSON under "uv"). Problems go to `issues` with pointers starting at "/uv"; none is returned
// when there were any.
std::optional<ModelUvSettings> parse_model_uv(const Json& json, std::vector<ModelIssue>& issues);
// The JSON schema of the `uv` section, which model_doc_schema() embeds.
Json model_uv_schema();

// Reads a document. Every problem found is listed in `issues` (not only the first), each with its JSON pointer, what is wrong and the
// fix, and "did you mean" for names. `file` only names the document in the message of the error that is returned for the first.
// Knobs: every {"$knob": ...} is replaced by the knob's value before the nodes are read, so each param keeps its own checks and
// defaults, and a problem is reported at the pointer of the reference. `knobs` (optional) replaces defaults; a name the document does
// not declare, or a value of the wrong type, outside the range or not among the choices, is an issue at "/knobs/<name>". A document
// with no `knobs` section and no reference is read exactly as before.
Result<ModelDoc> parse_model_doc(const Json& json, std::string_view file = {},
                                 std::vector<ModelIssue>* issues = nullptr, const ModelKnobValues* knobs = nullptr);
// parse_model_doc of a file read through the VFS (project-relative).
Result<ModelDoc> load_model_doc(std::string_view path, std::vector<ModelIssue>* issues = nullptr,
                                const ModelKnobValues* knobs = nullptr);

// The node at `ref` in a document's JSON: a node id ("door_frame"), or a JSON pointer ("/nodes/0/children/1"). nullptr when nothing is
// there; `why` (optional) gets the teaching message, with the ids that exist.
Json* find_model_node(Json& documentJson, std::string_view ref, std::string* pointer = nullptr,
                      std::string* why = nullptr);
// The ids of the nodes of a document's JSON, in document order, with their pointers.
std::vector<std::pair<std::string, std::string>> model_node_ids(const Json& documentJson);

// ---- evaluation ------------------------------------------------------------------------------------------------------------

// The glyph outlines of a `text` node, asked from the caller because fonts live above this module (fa_render): the text, the font name
// ("" = the built-in default, "builtin:serif", or a project .ttf), the anchor ("start", "middle", "end") and spacing.
struct ModelTextRequest {
    std::string text;
    std::string font;
    std::string anchor = "middle";
    float letterSpacing = 0, lineSpacing = 1;
};
using ModelTextSource = std::function<Result<ModelTextOutline>(const ModelTextRequest&)>;

// What the edit operations (model_select.h: extrude_faces, inset_faces, loop_cut, bevel_edges, delete_faces, assign_faces) need to know about the
// place of the tree they run in. `partNames` is indexed by the part number each triangle carries (triParts); `toModel` takes a point of the
// node's own space (where its children's meshes are) to the model's space through the transforms of the nodes above it (modifiers above do not
// count); `group_with` gives the part number of "source part, with this part and/or material instead" (a new one when it does not exist yet).
struct ModelEditContext {
    std::vector<std::string> partNames;
    std::vector<std::string> materialNames;  // the document's materials
    Mat4 toModel = Mat4::identity();
    std::function<std::uint32_t(std::uint32_t source, const std::optional<std::string>& part,
                                const std::optional<std::string>& material)>
        group_with;
};

// What a selection matched, for the AI that wrote it to check (model.info lists one per edit node, model.select answers it for a query).
struct ModelSelectionReport {
    std::string pointer;  // the node ("" for model.select)
    std::string op;
    std::string select;       // "faces" or "edges"
    std::size_t matched = 0;  // faces or edges selected
    std::size_t total = 0;    // faces or edges the mesh had at that point
    double measure = 0;       // their area (faces, m2) or length (edges, m)
    Vec3 bmin{}, bmax{};      // bounds of what matched, in the node's space
    std::vector<std::pair<std::string, std::size_t>>
        parts;                          // faces per part name ("" = no part); for edges the faces beside them
    std::vector<std::string> warnings;  // empty selection and the like, each with what to try
};

struct ModelEvalOptions {
    ModelTextSource text;  // none: a `text` node fails with an error saying the evaluator has no font source
    std::vector<Vec4>
        stylePalette;  // the project's style palette, for a `vertexColors` section with "palette": "style" (empty: the project has none)
    float defaultTexelsPerMeter =
        0;  // the texel density of a `uv` section that gives none (the project's style guide); 0 = 128
    // Called for every enabled node that reaches its operation, with the mesh the operation receives (the merged children of a group or
    // modifier, or the mesh a primitive made) and its place in the tree. model.select uses it to try a query on the mesh at a node.
    std::function<void(const ModelNode& node, const ModelMesh& input, const ModelEditContext& context)> probe;
    // The project's importLimits (fa/core/import_limits.h) for the glTF files a `mesh` node reads. The tools fill it from factoria.json.
    ImportLimits importLimits;
    // The cut of another build (ModelBuild::uvSplit), for the source of a morph target: the finished mesh is cut like that
    // one, with its uvs, and the document's own `uv` section (if it has one) is not applied.
    std::shared_ptr<const ModelUvSplit> uvSplit;
};

// One submesh of the result: a part with a material.
struct ModelPartInfo {
    std::string part;      // "" = the nodes that name no part
    std::string material;  // "" = the default material
    std::size_t triangles = 0;
    Vec3 bmin{}, bmax{};
};

// What one `tree` node grew (model_tree.h): branches of all levels, twigs, roots and leaves.
struct ModelTreeReport {
    std::string pointer;  // the node, e.g. "/nodes/0"
    int branches = 0, twigs = 0, roots = 0, leaves = 0;
    std::size_t triangles = 0;
};

struct ModelBuild {
    MeshData data;  // ready for MeshStore / mesh_to_glb; one submesh per entry of `parts`, in the same order
    std::vector<ModelPartInfo> parts;
    ModelMeshStats stats;  // vertices, triangles, bounds, welded surface checks (closed, volume...)
    std::vector<std::string> warnings;
    std::vector<ModelTreeReport> trees;  // one per enabled `tree` node, in evaluation order
    MorphSummary
        morphs;  // the morph targets of the `mesh` nodes' source files (`data` keeps none: model.check reports them)
    std::vector<ModelSelectionReport>
        edits;  // one per edit node (extrude_faces...), in evaluation order: what its selection matched
    std::vector<std::string> inputs;  // project files the evaluation read (fonts, material textures), sorted
    std::optional<ModelUvReport> uv;  // the measurements of the document's `uv` section; none when it has none
    // How the `uv` section cut the mesh, for the sources of the morph targets; null without the section.
    std::shared_ptr<const ModelUvSplit> uvSplit;
    // ModelEvalOptions::uvSplit was given and the mesh is not the one it cuts (another vertex count, other triangles or
    // parts): nothing was cut.
    bool uvSplitRefused = false;
    std::size_t verticesBeforeUv = 0;  // of the finished mesh, before any `uv` section or cut
    std::optional<ModelVertexColorReport>
        vertexColors;  // what the document's `vertexColors` section did; none when it has none
};

// Evaluates the tree in document order. Fails (with the node's pointer in the message) when a text node cannot be made, or the mesh has
// no triangles or more than MeshStore allows.
Result<ModelBuild> evaluate_model(const ModelDoc& doc, const ModelEvalOptions& options = {});

}  // namespace fa
