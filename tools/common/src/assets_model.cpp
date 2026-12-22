// model.info, model.create, model.edit and model.bake: model documents (`*.model.json`, docs/MODELING.md) as project files. The format, the
// kernel and the evaluator are fa_scene's (fa/scene/model_doc.h); baking and its recipe are model_doc_bake.cpp.
#include <algorithm>
#include <cmath>
#include <format>
#include <set>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/strings.h"
#include "fa/scene/model_select.h"
#include "fa/scene/model_game_ready.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/model_morph.h"
#include "fa/tooling/project_fs.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

double round_to(double v, int decimals) {
    const double k = std::pow(10.0, decimals);
    return std::round(v * k) / k;
}

Json obj(std::initializer_list<std::pair<const char*, Json>> props) {
    Json p = Json::object();
    for (const auto& [k, v] : props) p[k] = v;
    return p;
}
Json str(const char* what) { return Json::object({{"type", "string"}, {"description", what}}); }
Json boolean(const char* what, bool def) {
    return Json::object({{"type", "boolean"}, {"default", def}, {"description", what}});
}
Json object_arg(const char* what) { return Json::object({{"type", "object"}, {"description", what}}); }
Json vec3_json(Vec3 v) { return Json::array({round_to(v.x, 4), round_to(v.y, 4), round_to(v.z, 4)}); }

std::string doc_path(const std::string& arg, const char* what = "path") {
    auto norm = fs::normalize_checked(arg);
    if (!norm.ok() || norm->empty() || !starts_with(*norm, "assets/"))
        fail("invalid_argument", std::string("`") + what + "` '" + arg + "' is not a model document under assets/.",
             "Model documents live in assets/, e.g. \"assets/models/door.model.json\" (model.create writes one).");
    if (!ends_with(to_lower(*norm), kModelDocSuffix))
        fail("invalid_argument", "'" + *norm + "' does not end in .model.json.",
             "Name model documents <name>.model.json, e.g. \"assets/models/door.model.json\".");
    return *norm;
}

Json issues_json(const std::vector<ModelIssue>& issues) {
    Json list = Json::array();
    for (const ModelIssue& i : issues)
        list.push_back(Json::object({{"pointer", i.pointer}, {"message", i.message}, {"hint", i.hint}}));
    return list;
}

struct Loaded {
    std::string rel;
    Json json;
    ModelDoc doc;
};

[[noreturn]] void invalid_document(const std::string& rel, const Error& error, const std::vector<ModelIssue>& issues) {
    throw CommandError("invalid_document", error.message,
                       error.hint.empty()
                           ? "schemas/model.schema.json describes the format; model.info {} lists the operations."
                           : error.hint,
                       Json::object({{"path", rel}, {"issues", issues_json(issues)}}));
}

Json read_json_file(const std::string& projectDir, const std::string& rel) {
    auto text = tooling_detail::read_file(project_file(projectDir, rel));
    if (!text) {
        const std::vector<std::string> all = list_model_documents(projectDir);
        fail("not_found", "'" + rel + "' does not exist.",
             all.empty() ? "Make one with model.create {\"path\":\"" + rel + "\"}."
                         : did_you_mean(rel, all) + " Model documents: " + join(all, ", ") + ".");
    }
    auto json = parse_json(*text, rel);
    if (!json.ok())
        fail("invalid_document", json.error().message,
             json.error().hint.empty() ? "Fix the JSON syntax; schemas/model.schema.json describes the format."
                                       : json.error().hint);
    return std::move(*json);
}

Loaded load_document(const std::string& projectDir, const std::string& rel, const ModelKnobValues* knobs = nullptr) {
    Loaded out;
    out.rel = rel;
    out.json = read_json_file(projectDir, rel);
    std::vector<ModelIssue> issues;
    auto doc = parse_model_doc(out.json, rel, &issues, knobs);
    if (!doc.ok()) invalid_document(rel, doc.error(), issues);
    out.doc = std::move(*doc);
    return out;
}

// The document as the arguments give it: a file (`path`) or an inline `document` to check before writing.
Loaded document_arg(const char* command, const std::string& projectDir, const Json& a, bool& inlineDoc,
                    const ModelKnobValues* knobs = nullptr) {
    inlineDoc = false;
    const bool hasPath = a.contains("path"), hasDoc = a.contains("document");
    if (hasPath == hasDoc)
        fail("invalid_argument",
             std::string(command) + (hasPath ? ": give `path` or `document`, not both."
                                             : ": give `path` (a .model.json file) or `document` (the JSON itself)."),
             "Example: {\"path\":\"assets/models/door.model.json\"}.");
    if (hasPath) return load_document(projectDir, doc_path(tooling_detail::arg_string(a, "path", true)), knobs);
    Loaded out;
    if (!a["document"].is_object())
        fail("invalid_argument", std::string(command) + ": `document` must be an object.",
             "Start from {\"format\":\"factoria.model/1\",\"nodes\":[{\"op\":\"box\"}]}.");
    out.json = a["document"];
    if (!out.json.contains("format")) out.json["format"] = kModelDocFormat;
    std::vector<ModelIssue> issues;
    auto doc = parse_model_doc(out.json, "document", &issues, knobs);
    if (!doc.ok()) invalid_document("", doc.error(), issues);
    out.doc = std::move(*doc);
    inlineDoc = true;
    return out;
}

Json bake_json(const ModelBakeStatus& s) {
    return Json::object({{"state", model_bake_state_name(s.state)}, {"output", s.output}, {"reason", s.reason}});
}

// What a selection matched (model.select, and the edit nodes in model.info's measurements).
Json selection_json(const ModelSelectionReport& r) {
    Json parts = Json::array();
    for (const auto& [name, count] : r.parts) parts.push_back(Json::object({{"part", name}, {"count", count}}));
    Json out = Json::object({{"select", r.select}, {"matched", r.matched}, {"total", r.total}});
    if (!r.pointer.empty()) out["pointer"] = r.pointer;
    if (!r.op.empty()) out["op"] = r.op;
    out[r.select == "faces" ? "area" : "length"] = round_to(r.measure, 4);
    if (r.matched > 0)
        out["bounds"] = Json::object(
            {{"min", vec3_json(r.bmin)}, {"max", vec3_json(r.bmax)}, {"size", vec3_json(r.bmax - r.bmin)}});
    out["parts"] = parts;
    if (!r.warnings.empty()) out["warnings"] = r.warnings;
    return out;
}

// What an evaluation measured.
Json build_json(const ModelBuild& b) {
    Json parts = Json::array();
    for (const ModelPartInfo& p : b.parts) {
        Json item = Json::object({{"part", p.part},
                                  {"material", p.material},
                                  {"triangles", p.triangles},
                                  {"min", vec3_json(p.bmin)},
                                  {"max", vec3_json(p.bmax)}});
        parts.push_back(item);
    }
    const ModelMeshStats& s = b.stats;
    Json out = Json::object(
        {{"vertices", s.vertices},
         {"triangles", s.triangles},
         {"bounds",
          Json::object({{"min", vec3_json(s.bmin)}, {"max", vec3_json(s.bmax)}, {"size", vec3_json(s.bmax - s.bmin)}})},
         {"closed", s.closed()},
         {"boundaryEdges", s.boundaryEdges},
         {"nonManifoldEdges", s.nonManifoldEdges},
         {"degenerateTriangles", s.degenerateTriangles},
         {"volume", round_to(s.volume, 4)},
         {"area", round_to(s.area, 4)},
         {"parts", parts}});
    if (!b.trees.empty()) {
        Json trees = Json::array();
        for (const ModelTreeReport& t : b.trees)
            trees.push_back(Json::object({{"pointer", t.pointer},
                                          {"branches", t.branches},
                                          {"twigs", t.twigs},
                                          {"roots", t.roots},
                                          {"leaves", t.leaves},
                                          {"triangles", t.triangles}}));
        out["trees"] = trees;
    }
    if (b.uv) out["uv"] = model_build_uv_json(b);
    if (b.vertexColors) {
        const ModelVertexColorReport& v = *b.vertexColors;
        out["vertexColors"] = Json::object({{"paletteSize", v.paletteSize},
                                            {"coloredTriangles", v.coloredTriangles},
                                            {"distinctColors", v.distinctColors},
                                            {"verticesBefore", v.verticesBefore},
                                            {"verticesAfter", v.verticesAfter}});
        if (!v.warnings.empty()) out["vertexColors"]["warnings"] = v.warnings;
    }
    if (!b.warnings.empty()) out["warnings"] = b.warnings;
    if (!b.edits.empty()) {
        Json edits = Json::array();
        for (const ModelSelectionReport& r : b.edits) edits.push_back(selection_json(r));
        out["edits"] = edits;
    }
    return out;
}

// The tree as a compact outline: one entry per node with its pointer, op, id, part and material.
Json tree_json(const std::vector<ModelNode>& nodes) {
    Json list = Json::array();
    for (const ModelNode& n : nodes) {
        Json item = Json::object({{"pointer", n.pointer}, {"op", n.op}});
        if (!n.id.empty()) item["id"] = n.id;
        if (!n.enabled) item["enabled"] = false;
        if (n.part) item["part"] = *n.part;
        if (n.material) item["material"] = *n.material;
        if (!n.children.empty()) item["children"] = tree_json(n.children);
        list.push_back(item);
    }
    return list;
}

std::size_t count_nodes(const std::vector<ModelNode>& nodes) {
    std::size_t n = nodes.size();
    for (const ModelNode& c : nodes) n += count_nodes(c.children);
    return n;
}

Json field_json(const ModelFieldInfo& f) {
    Json item = Json::object({{"key", f.key}, {"type", f.type}, {"doc", f.doc}});
    if (f.required) item["required"] = true;
    if (f.min) item["min"] = *f.min;
    if (f.max) item["max"] = *f.max;
    if (f.def) item["default"] = *f.def;
    if (!f.choices.empty()) item["choices"] = f.choices;
    if (f.minItems) item["minItems"] = *f.minItems;
    if (f.maxItems) item["maxItems"] = *f.maxItems;
    if (f.innerMinItems) item["innerMinItems"] = *f.innerMinItems;
    if (f.innerMaxItems) item["innerMaxItems"] = *f.innerMaxItems;
    return item;
}

Json op_catalog() {
    Json list = Json::array();
    for (const ModelOpInfo& op : model_ops()) {
        Json fields = Json::array();
        for (const ModelFieldInfo& f : op.fields) fields.push_back(field_json(f));
        list.push_back(Json::object({{"op", op.op}, {"kind", op.kind}, {"doc", op.doc}, {"fields", fields}}));
    }
    return list;
}

Json query_catalog() {
    Json out = Json::object({{"faces", Json::array()}, {"edges", Json::array()}});
    for (const ModelQueryInfo& q : model_queries()) {
        Json fields = Json::array();
        for (const ModelFieldInfo& f : q.fields) fields.push_back(field_json(f));
        out[q.kind == ModelSelectKind::Faces ? "faces" : "edges"].push_back(
            Json::object({{"by", q.by}, {"doc", q.doc}, {"fields", fields}}));
    }
    Json names = Json::array();
    for (const auto& [n, d] : model_named_directions())
        names.push_back(Json::object({{"name", n}, {"vector", vec3_json(d)}}));
    out["directions"] = names;
    return out;
}

Json common_catalog() {
    Json list = Json::array();
    for (const ModelFieldInfo& f : model_common_fields()) list.push_back(field_json(f));
    for (const ModelFieldInfo& f : model_align_fields()) {
        Json item = field_json(f);
        item["doc"] = f.doc + " Primitives only.";
        list.push_back(item);
    }
    return list;
}

// Evaluates a loaded document, turning an error into a command failure.
ModelBuild evaluate_or_fail(const std::string& projectDir, const ModelDoc& doc, const std::string& rel) {
    ProjectRootGuard root(projectDir);
    auto build = evaluate_model(doc, model_project_eval_options(projectDir));
    if (!build.ok())
        fail("failed", (rel.empty() ? std::string() : rel + ": ") + build.error().message, build.error().hint);
    return std::move(*build);
}

// ---- model.info ----

Json model_info_command(const std::string& projectDir, const Json& a) {
    check_arg_keys("model.info", a, "", {"path", "document", "evaluate", "knobs"});
    if (!a.contains("path") && !a.contains("document")) {
        return Json::object(
            {{"operations", op_catalog()},
             {"commonFields", common_catalog()},
             {"selections",
              Json::object(
                  {{"doc", "The `faces` / `edges` fields of extrude_faces, inset_faces, bevel_edges, delete_faces and "
                           "assign_faces are queries by meaning, never indices: {\"by\": <kind>, ...fields}. They are "
                           "evaluated on the mesh below the node each time the document is evaluated. model.select "
                           "tries one and reports what it matched."},
                   {"queries", query_catalog()}})},
             {"document",
              Json::object({{"format", kModelDocFormat},
                            {"fields", Json::array({"format", "doc", "output", "knobs", "materials", "uv", "texturing",
                                                    "vertexColors", "gameReady", "face", "morphs", "nodes"})},
                            {"maxNodes", kModelDocMaxNodes},
                            {"maxKnobs", kModelDocMaxKnobs},
                            {"maxDepth", kModelDocMaxDepth}})},
             {"nextSteps",
              Json::array({"model.create "
                           "{\"path\":\"assets/models/"
                           "crate.model.json\",\"nodes\":[{\"op\":\"rounded_box\",\"size\":[1,1,1],\"radius\":0.08,"
                           "\"part\":\"body\"}]} writes a document and bakes it to a .glb.",
                           "model.info {\"path\":...} checks a document and measures what it builds."})}});
    }
    bool inlineDoc = false;
    Loaded loaded;
    const ModelKnobValues knobValues = model_knobs_arg("model.info", a);
    try {
        loaded = document_arg("model.info", projectDir, a, inlineDoc, knobValues.empty() ? nullptr : &knobValues);
    } catch (const CommandError& e) {
        if (e.code != "invalid_document") throw;
        Json r = Json::object({{"valid", false}, {"issues", e.data.value("issues", Json::array())}});
        if (e.data.contains("path") && !e.data["path"].get<std::string>().empty()) r["path"] = e.data["path"];
        r["nextSteps"] = Json::array({"Fix every issue (each has its JSON pointer and a hint), then call model.info "
                                      "again. model.info {} lists the operations and their fields."});
        return r;
    }
    Json result = Json::object({{"valid", true}});
    if (!inlineDoc) result["path"] = loaded.rel;
    result["output"] = model_document_output(loaded.doc, loaded.rel.empty() ? "document.model.json" : loaded.rel);
    result["nodeCount"] = count_nodes(loaded.doc.nodes);
    result["tree"] = tree_json(loaded.doc.nodes);
    Json materials = Json::array();
    for (const auto& [name, m] : loaded.doc.materials) materials.push_back(name);
    result["materials"] = materials;
    if (!loaded.doc.knobs.empty()) result["knobs"] = model_knobs_json(loaded.doc);
    if (!loaded.doc.warnings.empty()) result["knobWarnings"] = issues_json(loaded.doc.warnings);
    if (!inlineDoc) result["bake"] = bake_json(model_bake_status(projectDir, loaded.rel));
    if (!loaded.doc.gameReady.is_null()) result["gameReady"] = loaded.doc.gameReady;
    if (loaded.doc.face) result["face"] = model_face_to_json(*loaded.doc.face);
    if (!loaded.doc.morphs.empty()) {
        Json list = Json::array();
        for (const ModelMorph& m : loaded.doc.morphs) list.push_back(model_morph_to_json(m));
        result["morphs"] = list;
    }
    if (loaded.doc.texturing)
        result["texturing"] = model_texturing_json(*loaded.doc.texturing);  // with the defaults filled in
    if (loaded.doc.vertexColors) result["vertexColors"] = model_vertex_colors_json(*loaded.doc.vertexColors);
    if (tooling_detail::arg_bool(a, "evaluate", true)) {
        const ModelBuild build = evaluate_or_fail(projectDir, loaded.doc, loaded.rel);
        result["measurements"] = build_json(build);
        Json inputs = Json::array();
        for (const std::string& i : build.inputs) inputs.push_back(i);
        result["inputs"] = inputs;
    }
    result["nextSteps"] =
        Json::array({"model.edit adds, changes, moves or removes a node by its id; model.bake writes the .glb (" +
                         result["output"].get<std::string>() + ").",
                     "model.game_ready sets the origin, merge, LODs, collider and platform budgets that make it ready "
                     "for a game."});
    return result;
}

// ---- model.select ----

Json model_select_command(const std::string& projectDir, const Json& a) {
    check_arg_keys("model.select", a, "", {"path", "document", "node", "faces", "edges"});
    bool inlineDoc = false;
    const Loaded loaded = document_arg("model.select", projectDir, a, inlineDoc);
    const std::string ref = tooling_detail::arg_string(a, "node", true);
    std::string pointer, why;
    Json jsonCopy = loaded.json;
    if (!find_model_node(jsonCopy, ref, &pointer, &why))
        fail("not_found", "model.select: `node` '" + ref + "': " + why,
             "Name the node whose mesh to select on by its id or a JSON pointer such as /nodes/0; model.info lists "
             "them.");
    if (a.contains("faces") && a.contains("edges"))
        fail("invalid_argument", "model.select: give `faces` or `edges`, not both.",
             "Faces and edges are separate questions; call model.select twice.");
    const ModelNode* target = nullptr;
    std::vector<const ModelNode*> stack;
    for (const ModelNode& n : loaded.doc.nodes) stack.push_back(&n);
    while (!stack.empty()) {
        const ModelNode* n = stack.back();
        stack.pop_back();
        if (n->pointer == pointer) target = n;
        for (const ModelNode& c : n->children) stack.push_back(&c);
    }
    ModelSelectKind kind = ModelSelectKind::Faces;
    Json query;
    if (a.contains("faces"))
        query = a["faces"];
    else if (a.contains("edges")) {
        query = a["edges"];
        kind = ModelSelectKind::Edges;
    } else if (target && target->params.contains("faces"))
        query = target->params["faces"];
    else if (target && target->params.contains("edges")) {
        query = target->params["edges"];
        kind = ModelSelectKind::Edges;
    } else
        fail("invalid_argument", "model.select: give `faces` or `edges`, the query to try.",
             "Example: {\"path\":\"" + std::string(inlineDoc ? "..." : loaded.rel) + "\",\"node\":\"" + ref +
                 "\",\"faces\":{\"by\":\"normal\",\"direction\":\"top\"}}. model.info {} lists the queries.");
    std::vector<ModelIssue> issues;
    check_model_selection(query, kind, kind == ModelSelectKind::Faces ? "/faces" : "/edges", issues);
    if (!issues.empty()) {
        const ModelIssue& first = issues.front();
        throw CommandError("invalid_argument", "model.select: " + first.pointer + ": " + first.message, first.hint,
                           Json::object({{"issues", issues_json(issues)}}));
    }
    ModelEvalOptions options = model_project_eval_options(projectDir);
    std::optional<ModelSelectionReport> report;
    options.probe = [&](const ModelNode& n, const ModelMesh& input, const ModelEditContext& ctx) {
        if (report || n.pointer != pointer) return;
        report = model_select_report(input, query, kind, ctx);
    };
    {
        ProjectRootGuard root(projectDir);
        auto build = evaluate_model(loaded.doc, options);
        if (!build.ok() && !report)
            fail("failed", (loaded.rel.empty() ? std::string() : loaded.rel + ": ") + build.error().message,
                 build.error().hint);
    }
    if (!report)
        fail("failed", "model.select: node '" + ref + "' (" + pointer + ") made no mesh to select on",
             "The node is disabled, has no geometry under it, or is inside an sdf (whose shapes are not meshes). Pick "
             "a primitive, group or modifier that builds geometry.");
    report->pointer = pointer;
    report->op = target ? target->op : "";
    Json result = selection_json(*report);
    result["node"] = pointer;
    result["query"] = query;
    result["nextSteps"] = Json::array(
        {report->matched == 0
             ? "Nothing matched: read the warning, adjust the query and call model.select again before using it in an "
               "edit node."
             : "Use this query as the `" + std::string(kind == ModelSelectKind::Faces ? "faces" : "edges") +
                   "` of extrude_faces, inset_faces, bevel_edges, delete_faces or assign_faces with model.edit add."});
    return result;
}

// ---- model.bake ----

Json baked_item(const ModelBakeResult& b, const std::string& reason) {
    Json item = Json::object({{"document", b.document}, {"out", b.output}, {"reason", reason}, {"bytes", b.bytes}});
    if (b.written) item["measurements"] = build_json(b.build);
    if (!b.extras.empty()) item["extras"] = b.extras;
    if (!b.gameReady.is_null()) item["gameReady"] = b.gameReady;
    if (!b.texture.is_null()) item["texture"] = b.texture;
    if (!b.warnings.empty()) item["warnings"] = b.warnings;
    if (!b.knobs.empty()) {
        Json used = Json::object();
        for (const auto& [name, value] : b.knobs) used[name] = value;
        item["knobs"] = used;
    }
    return item;
}

Json model_bake_command(const std::string& projectDir, const Json& a) {
    check_arg_keys("model.bake", a, "", {"path", "force", "dryRun", "overwrite", "knobs"});
    const bool force = tooling_detail::arg_bool(a, "force", false),
               dryRun = tooling_detail::arg_bool(a, "dryRun", false),
               overwrite = tooling_detail::arg_bool(a, "overwrite", false);
    std::vector<std::string> docs;
    const bool single = a.contains("path");
    const ModelKnobValues knobValues = model_knobs_arg("model.bake", a);
    if (!knobValues.empty() && !single)
        fail("invalid_argument",
             "model.bake: `knobs` set the values of one document's knobs, so it needs `path` (every document has its "
             "own knobs).",
             "Example: {\"path\":\"assets/models/house.model.json\",\"knobs\":{\"width\":6}}.");
    if (single)
        docs.push_back(doc_path(tooling_detail::arg_string(a, "path", true)));
    else
        docs = list_model_documents(projectDir);
    Json baked = Json::array(), unchanged = Json::array(), failed = Json::array();
    for (const std::string& rel : docs) {
        const ModelBakeStatus status = model_bake_status(projectDir, rel);
        std::string reason = model_bake_state_name(status.state);
        if (status.state == ModelBakeState::Fresh) {
            if (!force && !single) {
                unchanged.push_back(status.output);
                continue;
            }
            reason = "forced";
        }
        if (status.state == ModelBakeState::Broken) {
            if (single) {
                std::vector<ModelIssue> issues;
                {
                    ProjectRootGuard root(projectDir);
                    (void)load_model_doc(rel, &issues);
                }
                throw CommandError("invalid_document", status.reason, status.hint,
                                   Json::object({{"path", rel}, {"issues", issues_json(issues)}}));
            }
            failed.push_back(Json::object(
                {{"document", rel}, {"error", Json::object({{"message", status.reason}, {"hint", status.hint}})}}));
            continue;
        }
        if (!knobValues.empty()) {
            // a value the knobs do not allow is reported with its pointer before anything is built
            std::vector<ModelIssue> issues;
            Result<ModelDoc> withKnobs = [&] {
                ProjectRootGuard root(projectDir);
                return load_model_doc(rel, &issues, &knobValues);
            }();
            if (!withKnobs.ok()) invalid_document(rel, withKnobs.error(), issues);
        }
        if (dryRun) {
            baked.push_back(Json::object({{"document", rel}, {"out", status.output}, {"reason", reason}}));
            continue;
        }
        // `overwrite` is for one named document: a project-wide bake never replaces a file nothing made.
        // `knobs` absent keeps the values the last bake recorded (a stale bake stays the member it was); `knobs: {}` goes back to
        // the defaults. A project-wide bake always keeps them.
        const bool keepRecorded = !single || !a.contains("knobs") || a["knobs"].is_null();
        auto b = bake_model_document(projectDir, rel, {false, overwrite, knobValues, keepRecorded});
        if (!b.ok()) {
            if (single) fail("failed", b.error().message, b.error().hint);
            failed.push_back(
                Json::object({{"document", rel},
                              {"out", status.output},
                              {"error", Json::object({{"message", b.error().message}, {"hint", b.error().hint}})}}));
            continue;
        }
        baked.push_back(baked_item(*b, reason));
    }
    Json result =
        Json::object({{dryRun ? "wouldBake" : "baked", baked}, {"count", baked.size()}, {"unchanged", unchanged}});
    if (dryRun) result["dryRun"] = true;
    if (!failed.empty()) result["failed"] = failed;
    Json steps = Json::array();
    if (docs.empty())
        steps.push_back(
            "There are no model documents yet: model.create {\"path\":\"assets/models/crate.model.json\"} writes one.");
    if (!failed.empty())
        steps.push_back("Fix the documents in `failed` (model.info {\"path\":...} lists every issue with its JSON "
                        "pointer) and call model.bake again.");
    if (!baked.empty() && !dryRun)
        steps.push_back("Use a baked model as the `mesh` of a MeshRenderer: its parts are the submeshes of the .glb "
                        "(named in each primitive's extras.part).");
    result["nextSteps"] = steps;
    return result;
}

// ---- model.create and model.edit ----

void write_document(const std::string& projectDir, const std::string& rel, const Json& json) {
    std::string err;
    if (!tooling_detail::write_file(project_write_file(projectDir, rel), dump_json(json), &err))
        fail("failed", "Cannot write '" + rel + "': " + err, "Check that the folder is writable.");
}

// Checks the whole document; throws invalid_document with every issue (and writes nothing).
void checked(const Json& json, const std::string& rel) {
    std::vector<ModelIssue> issues;
    auto doc = parse_model_doc(json, rel, &issues);
    if (!doc.ok()) {
        Error e = doc.error();
        e.message += " Nothing was written.";
        invalid_document(rel, e, issues);
    }
}

// What is wrong with the morphs of an edited document ("" when it has none or they evaluate): removing a knob that a morph reads, or changing
// the segments of a node, can leave a morph that no longer evaluates, and with `bake: false` nothing else would say so.
std::string morph_problem(const std::string& projectDir, const std::string& rel, const Json& json) {
    auto doc = parse_model_doc(json, rel);
    if (!doc.ok() || doc->morphs.empty()) return {};
    auto built = evaluate_model(*doc, model_project_eval_options(projectDir));
    if (!built.ok()) return {};  // the model itself is the problem, not its morphs
    auto eval = evaluate_model_morphs(projectDir, rel, *doc, *built, {}, &json);
    if (eval.ok()) return {};
    return eval.error().message + (eval.error().hint.empty() ? "" : " " + eval.error().hint);
}

void collect_used_ids(const Json& nodes, std::set<std::string>& used) {
    if (!nodes.is_array()) return;
    for (const Json& n : nodes) {
        if (!n.is_object()) continue;
        if (n.contains("id") && n["id"].is_string()) used.insert(n["id"].get<std::string>());
        if (n.contains("children")) collect_used_ids(n["children"], used);
    }
}

// Gives every node without an id one ("box_1", "box_2"...), unique in the document, so that model.edit can address it later.
void assign_ids(Json& nodes, std::set<std::string>& used) {
    if (!nodes.is_array()) return;
    for (Json& n : nodes) {
        if (!n.is_object()) continue;
        if (!n.contains("id") && n.contains("op") && n["op"].is_string()) {
            const std::string op = n["op"].get<std::string>();
            for (int k = 1;; ++k) {
                const std::string id = op + "_" + std::to_string(k);
                if (used.insert(id).second) {
                    n["id"] = id;
                    break;
                }
            }
        }
        if (n.contains("children")) assign_ids(n["children"], used);
    }
}

Json written_result(const std::string& projectDir, const std::string& rel, const Json& json, bool bake, const Json& a) {
    const ModelDoc doc = *parse_model_doc(json, rel);
    Json result = Json::object({{"path", rel},
                                {"output", model_document_output(doc, rel)},
                                {"nodeCount", count_nodes(doc.nodes)},
                                {"tree", tree_json(doc.nodes)}});
    if (!doc.knobs.empty()) result["knobs"] = model_knobs_json(doc);
    if (!doc.warnings.empty()) result["knobWarnings"] = issues_json(doc.warnings);
    if (bake) {
        auto b = bake_model_document(projectDir, rel, {false, tooling_detail::arg_bool(a, "overwrite", false)});
        if (!b.ok()) {
            result["bake"] =
                Json::object({{"state", "failed"}, {"message", b.error().message}, {"hint", b.error().hint}});
            result["nextSteps"] = Json::array(
                {"The document was written but could not be baked: " + b.error().message + " " + b.error().hint});
            return result;
        }
        result["bytes"] = b->bytes;
        result["measurements"] = build_json(b->build);
        result["provenance"] = b->provenance;
        if (!b->extras.empty()) result["extras"] = b->extras;
        if (!b->gameReady.is_null()) result["gameReady"] = b->gameReady;
        if (!b->texture.is_null()) result["texture"] = b->texture;
        if (!b->warnings.empty()) result["warnings"] = b->warnings;
    } else {
        result["bake"] = bake_json(model_bake_status(projectDir, rel));
    }
    result["nextSteps"] = Json::array({"model.info {\"path\":\"" + rel +
                                       "\"} measures the model; model.edit changes one node by its id; the baked .glb "
                                       "is rebuilt by model.bake or factoria export."});
    return result;
}

}  // namespace

Json model_create_command(const std::string& projectDir, const Json& a) {
    check_arg_keys("model.create", a, "",
                   {"path", "nodes", "materials", "uv", "texturing", "vertexColors", "output", "doc", "overwrite",
                    "bake", "knobs"});
    const std::string rel = doc_path(tooling_detail::arg_string(a, "path", true));
    (void)project_write_file(projectDir, rel);  // refuse a path outside the project before anything else
    std::error_code ec;
    if (!tooling_detail::arg_bool(a, "overwrite", false) && stdfs::exists(project_file(projectDir, rel), ec))
        fail("exists", "'" + rel + "' already exists.",
             "Pass overwrite: true to replace it, or change its nodes with model.edit.");
    Json json = Json::object({{"format", kModelDocFormat}});
    if (a.contains("doc")) json["doc"] = a["doc"];
    if (a.contains("output")) json["output"] = a["output"];
    if (a.contains("knobs")) json["knobs"] = a["knobs"];
    if (a.contains("materials")) json["materials"] = a["materials"];
    if (a.contains("uv")) json["uv"] = a["uv"];
    if (a.contains("texturing")) json["texturing"] = a["texturing"];
    if (a.contains("vertexColors")) json["vertexColors"] = a["vertexColors"];
    json["nodes"] = a.contains("nodes")
                        ? a["nodes"]
                        : Json::array({Json::object({{"op", "box"}, {"size", Json::array({1, 1, 1})}})});
    std::set<std::string> used;
    collect_used_ids(json["nodes"], used);
    assign_ids(json["nodes"], used);
    checked(json, rel);
    require_usable_manifest(projectDir);
    write_document(projectDir, rel, json);
    return written_result(projectDir, rel, json, tooling_detail::arg_bool(a, "bake", true), a);
}

namespace {

// True for the operations that hold `children`: groups and modifiers.
bool holds_children(const std::string& op) {
    for (const ModelOpInfo& o : model_ops())
        if (o.op == op) return o.kind == "group" || o.kind == "modifier" || o.kind == "sdf" || o.kind == "sdf_group";
    return false;
}

// The array a node list lives in: the document's `nodes` (ref empty), or the `children` of the group or modifier `ref`.
Json& list_of(Json& json, const std::string& ref, const char* what, std::string* pointer) {
    if (ref.empty()) {
        if (pointer) *pointer = "/nodes";
        return json["nodes"];
    }
    std::string at, why;
    Json* node = find_model_node(json, ref, &at, &why);
    if (!node)
        fail("not_found", std::string("model.edit: `") + what + "` '" + ref + "': " + why,
             "Nodes are named by their id (model.info lists them) or by a JSON pointer such as /nodes/0.");
    if (!holds_children(node->value("op", std::string())))
        fail("invalid_argument",
             std::string("model.edit: `") + what + "` '" + ref + "' is a " + node->value("op", std::string("node")) +
                 ", not a group or a modifier: only those have children.",
             "Name a group or a modifier (boolean, mirror, array...), or leave it out to use the top level.");
    if (!node->contains("children") || !(*node)["children"].is_array()) (*node)["children"] = Json::array();
    if (pointer) *pointer = at + "/children";
    return (*node)["children"];
}

// Removes the node tagged with `tag` (anywhere in the tree). True when found.
bool erase_tagged(Json& nodes, const char* tag) {
    if (!nodes.is_array()) return false;
    for (std::size_t i = 0; i < nodes.size(); ++i) {
        if (nodes[i].is_object() && nodes[i].contains(tag)) {
            nodes.erase(nodes.begin() + static_cast<std::ptrdiff_t>(i));
            return true;
        }
        if (nodes[i].is_object() && nodes[i].contains("children") && erase_tagged(nodes[i]["children"], tag))
            return true;
    }
    return false;
}

Json model_edit_command(const std::string& projectDir, const Json& a) {
    check_arg_keys("model.edit", a, "",
                   {"path",         "op",        "target", "node",   "parent",    "index", "values",
                    "bake",         "overwrite", "doc",    "output", "materials", "uv",    "texturing",
                    "vertexColors", "gameReady", "knobs",  "knob",   "param",     "scale", "offset"});
    const std::string rel = doc_path(tooling_detail::arg_string(a, "path", true));
    (void)project_write_file(projectDir, rel);
    const std::string op = tooling_detail::arg_string(a, "op", false, "");
    const std::vector<std::string> ops = {"add", "set", "remove", "move", "document", "knob", "remove_knob", "bind"};
    if (std::find(ops.begin(), ops.end(), op) == ops.end())
        fail("invalid_argument",
             "model.edit: `op` must be one of " + join(ops, ", ") +
                 (op.empty() ? "." : ", got '" + op + "'. " + did_you_mean(op, ops)),
             "add inserts `node` into `parent` (a group or modifier id or pointer; default the top level) at `index` "
             "(default the end); set changes fields of `target` with `values` (a null value removes a field); remove "
             "deletes `target`; move takes `target` to `parent` at `index`; document changes `doc`, `output` or "
             "`materials`; knob adds or changes the knob `knob` with `values`; remove_knob deletes it; bind points the "
             "`param` of `target` at the knob `knob`. A node is named by its id or a JSON pointer.");
    Json json = read_json_file(projectDir, rel);
    if (!json.is_object())
        fail("invalid_document", rel + ": the document is not an object.",
             "Fix it by hand or write it again with model.create overwrite: true.");
    if (!json.contains("nodes") || !json["nodes"].is_array()) json["nodes"] = Json::array();
    const std::string target = tooling_detail::arg_string(a, "target", false, "");
    const std::string parent = tooling_detail::arg_string(a, "parent", false, "");
    auto need_target = [&]() -> Json& {
        if (target.empty())
            fail("invalid_argument", "model.edit " + op + ": `target` (the node's id or JSON pointer) is required.",
                 "model.info {\"path\":\"" + rel + "\"} lists the nodes with their ids and pointers.");
        std::string at, why;
        Json* node = find_model_node(json, target, &at, &why);
        if (!node)
            fail("not_found", "model.edit " + op + ": `target` '" + target + "': " + why,
                 "Nodes are named by their id or by a JSON pointer such as /nodes/0.");
        return *node;
    };
    auto index_in = [&](const Json& list, bool allowEnd) -> std::size_t {
        if (!a.contains("index")) return list.size();
        if (!a["index"].is_number_integer())
            fail("invalid_argument", "model.edit " + op + ": `index` must be a whole number.",
                 "Positions count from 0 in the list the node goes into.");
        const long long i = a["index"].get<long long>();
        const long long max = static_cast<long long>(list.size()) - (allowEnd ? 0 : 1);
        if (i < 0 || i > max)
            fail("invalid_argument",
                 "model.edit " + op + ": `index` " + std::to_string(i) + " is outside the " +
                     std::to_string(list.size()) + " node" + (list.size() == 1 ? "" : "s") + " of that list.",
                 "Use 0 to " + std::to_string(std::max<long long>(max, 0)) + ", or leave `index` out for the end.");
        return static_cast<std::size_t>(i);
    };
    Json what = Json::object({{"op", op}});
    std::set<std::string> used;
    if (op == "add") {
        if (!a.contains("node") || !a["node"].is_object())
            fail("invalid_argument",
                 "model.edit add: `node` must be an object such as "
                 "{\"op\":\"cylinder\",\"radius\":0.2,\"position\":[0,1,0]}.",
                 "model.info {} lists the operations and their fields.");
        Json node = a["node"];
        collect_used_ids(json["nodes"], used);
        Json wrapper = Json::array({node});
        assign_ids(wrapper, used);
        node = wrapper[0];
        std::string listPointer;
        Json& list = list_of(json, parent, "parent", &listPointer);
        const std::size_t at = index_in(list, true);
        list.insert(list.begin() + static_cast<std::ptrdiff_t>(at), node);
        what["pointer"] = listPointer + "/" + std::to_string(at);
        if (node.contains("id")) what["id"] = node["id"];
    } else if (op == "set") {
        Json& node = need_target();
        if (!a.contains("values") || !a["values"].is_object() || a["values"].empty())
            fail("invalid_argument", "model.edit set: `values` must say what to change, e.g. {\"radius\": 0.3}.",
                 "A null value removes the field (back to its default). The node's op cannot be changed: remove it and "
                 "add another.");
        if (a["values"].contains("op") && a["values"]["op"] != node.value("op", Json()))
            fail("invalid_argument", "model.edit set: the op of a node cannot be changed.",
                 "Remove the node and add the one you want at the same index.");
        for (auto it = a["values"].begin(); it != a["values"].end(); ++it) {
            if (it.value().is_null())
                node.erase(it.key());
            else
                node[it.key()] = it.value();
        }
        what["target"] = target;
    } else if (op == "remove") {
        Json& node = need_target();
        what["removed"] = node.value("op", std::string());
        constexpr const char* tag = "__removing";
        node[tag] = true;
        erase_tagged(json["nodes"], tag);
        what["target"] = target;
    } else if (op == "move") {
        Json& node = need_target();
        std::string at, why;
        find_model_node(json, target, &at, &why);
        if (!parent.empty()) {
            std::string parentAt;
            find_model_node(json, parent, &parentAt, &why);
            if (!parentAt.empty() && (parentAt == at || starts_with(parentAt, at + "/")))
                fail("invalid_argument", "model.edit move: '" + target + "' cannot move into itself.",
                     "Pick a group or modifier that is not inside the node you are moving.");
        }
        constexpr const char* tag = "__moving";
        Json copy = node;
        node[tag] = true;
        std::string listPointer;
        Json& list = list_of(json, parent, "parent", &listPointer);
        const std::size_t position = index_in(list, true);
        list.insert(list.begin() + static_cast<std::ptrdiff_t>(position), copy);
        erase_tagged(json["nodes"], tag);
        what["target"] = target;
        what["parent"] = parent;
    } else if (op == "knob" || op == "remove_knob" || op == "bind") {
        const std::string name = tooling_detail::arg_string(a, "knob", false, "");
        if (name.empty())
            fail("invalid_argument", "model.edit " + op + ": `knob` (the knob's name) is required.",
                 "model.info {\"path\":\"" + rel + "\"} lists the document's knobs.");
        if (json.contains("knobs") && !json["knobs"].is_object())
            fail("invalid_document", rel + ": `knobs` is not an object.",
                 "Fix it by hand (it is {name: {default, doc, ...}}), or replace it with model.edit document.");
        std::vector<std::string> declared;
        if (json.contains("knobs"))
            for (auto it = json["knobs"].begin(); it != json["knobs"].end(); ++it) declared.push_back(it.key());
        const bool exists = std::find(declared.begin(), declared.end(), name) != declared.end();
        what["knob"] = name;
        if (op == "knob") {
            if (!a.contains("values") || !a["values"].is_object() || a["values"].empty())
                fail(
                    "invalid_argument",
                    "model.edit knob: `values` must give the knob's fields, e.g. {\"default\": 4, \"min\": 2, "
                    "\"max\": 8, \"doc\": \"House width in metres\"}.",
                    "A new knob needs `default` and `doc`; for an existing one only the fields to change (a null value "
                    "removes a field).");
            if (!exists) {
                if (!json.contains("knobs")) json["knobs"] = Json::object();
                json["knobs"][name] = Json::object();
            }
            Json& knob = json["knobs"][name];
            if (!knob.is_object()) knob = Json::object();
            for (auto it = a["values"].begin(); it != a["values"].end(); ++it) {
                if (it.value().is_null())
                    knob.erase(it.key());
                else
                    knob[it.key()] = it.value();
            }
            what["created"] = !exists;
        } else if (op == "remove_knob") {
            if (!exists)
                fail("not_found", "model.edit remove_knob: the document has no knob '" + name + "'.",
                     declared.empty() ? "The document declares no knobs."
                                      : did_you_mean(name, declared) + " Knobs: " + join(declared, ", ") + ".");
            json["knobs"].erase(name);
            if (json["knobs"].empty()) json.erase("knobs");
        } else {
            Json& node = need_target();
            const std::string param = tooling_detail::arg_string(a, "param", false, "");
            if (param.empty())
                fail("invalid_argument",
                     "model.edit bind: `param` (the field of the node to point at the knob) is required.",
                     "Example: {\"op\":\"bind\",\"target\":\"wall\",\"param\":\"size\",\"knob\":\"width\"}; \"size/0\" "
                     "binds only the first number of a list.");
            Json reference = Json::object({{"$knob", name}});
            for (const char* key : {"scale", "offset"}) {
                if (!a.contains(key)) continue;
                if (!a[key].is_number())
                    fail("invalid_argument", std::string("model.edit bind: `") + key + "` must be a number.",
                         "The param gets knob * scale + offset.");
                reference[key] = a[key];
            }
            const std::size_t slash = param.find('/');
            if (slash == std::string::npos) {
                node[param] = reference;
            } else {
                const std::string field = param.substr(0, slash), index = param.substr(slash + 1);
                const bool digits =
                    !index.empty() && index.size() < 6 &&
                    std::all_of(index.begin(), index.end(), [](char c) { return c >= '0' && c <= '9'; });
                if (!digits || !node.contains(field) || !node[field].is_array() ||
                    std::stoul(index) >= node[field].size())
                    fail("invalid_argument",
                         "model.edit bind: `param` '" + param + "' is not an entry of a list the node has.",
                         "Write the field alone (\"size\") to bind the whole value, or field/index for one entry of a "
                         "list the node already gives, e.g. \"size/0\".");
                node[field][std::stoul(index)] = reference;
            }
            what["target"] = target;
            what["param"] = param;
        }
    } else {
        bool any = false;
        for (const char* key : {"doc", "output", "materials", "uv", "texturing", "vertexColors", "gameReady", "knobs"})
            if (a.contains(key)) {
                if (a[key].is_null())
                    json.erase(key);
                else
                    json[key] = a[key];
                any = true;
            }
        if (!any)
            fail(
                "invalid_argument",
                "model.edit document: give `doc`, `output`, `materials`, `knobs`, `uv`, `texturing`, `vertexColors` or "
                "`gameReady`.",
                "Example: {\"op\":\"document\",\"materials\":{\"wood\":{\"color\":[0.6,0.4,0.2,1]}}}. `materials` "
                "replaces the whole table; send the ones to keep too. `uv` replaces the whole uv section (null "
                "removes it); model.uv merges single fields.");
    }
    checked(json, rel);
    require_usable_manifest(projectDir);
    write_document(projectDir, rel, json);
    const bool bake = tooling_detail::arg_bool(a, "bake", true);
    Json result = written_result(projectDir, rel, json, bake, a);
    result["edit"] = what;
    if (!bake)  // a bake reports a morph that fails; without it the edit would pass silently
        if (const std::string problem = morph_problem(projectDir, rel, json); !problem.empty())
            result["warnings"] =
                Json::array({"The document's morph targets no longer evaluate after this edit: " + problem +
                             " Remove the morph with model.morph.remove or change the document back (model.morph.list "
                             "shows them)."});
    return result;
}

// ---- model.game_ready ----

Json model_game_ready_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(
        "model.game_ready", a, "",
        {"path", "origin", "merge", "lods", "lodChain", "collider", "platforms", "clear", "bake", "overwrite"});
    const std::string rel = doc_path(tooling_detail::arg_string(a, "path", true));
    Loaded loaded = load_document(projectDir, rel);
    const bool clear = tooling_detail::arg_bool(a, "clear", false);
    bool change = clear;
    for (const char* key : {"origin", "merge", "lods", "lodChain", "collider", "platforms"})
        if (a.contains(key)) change = true;
    Json json = loaded.json;
    if (change) {
        Json settings = Json::object();
        if (!clear && json.contains("gameReady") && json["gameReady"].is_object()) settings = json["gameReady"];
        for (const char* key : {"origin", "merge", "lods", "lodChain", "collider", "platforms"})
            if (a.contains(key)) {
                if (a[key].is_null())
                    settings.erase(key);
                else
                    settings[key] = a[key];
            }
        if (settings.empty())
            json.erase("gameReady");
        else
            json["gameReady"] = settings;
        checked(json, rel);
        require_usable_manifest(projectDir);
        write_document(projectDir, rel, json);
        Json result = written_result(projectDir, rel, json, tooling_detail::arg_bool(a, "bake", true), a);
        result["gameReadySettings"] = json.contains("gameReady") ? json["gameReady"] : Json();
        return result;
    }
    // nothing to change: measure what the stored settings (or none: just the full mesh against the budgets) give
    const ModelDoc doc = loaded.doc;
    const ModelBuild build = evaluate_or_fail(projectDir, doc, rel);
    ModelGameReady settings;
    if (!doc.gameReady.is_null()) {
        auto g = parse_game_ready(doc.gameReady, "/gameReady");
        if (!g.ok()) fail("invalid_document", g.error().message, g.error().hint);
        settings = *g;
    }
    auto made = make_game_ready(build.data, settings);
    if (!made.ok()) fail("failed", made.error().message, made.error().hint);
    Json result = Json::object({{"path", rel},
                                {"settings", game_ready_to_json(settings)},
                                {"report", game_ready_report_json(*made, settings)}});
    result["bake"] = bake_json(model_bake_status(projectDir, rel));
    result["nextSteps"] = Json::array(
        {"Set lods, collider, origin, merge or platforms (e.g. {\"path\":\"" + rel +
         "\",\"lods\":[{\"ratio\":0.5},{\"ratio\":0.2}],\"collider\":{\"shape\":\"convex\"}}); that writes the "
         "settings into the document and bakes the .glb, the LODs, the collider and a prefab. Nothing was changed by "
         "this call."});
    return result;
}

// ---- model.generate_lods ----

Json manifest_record(const std::string& projectDir, const std::string& rel) {
    ProjectRootGuard root(projectDir);
    return assets::entry(rel);  // the manifest's own lookup, so path case follows the platform's rules
}

// The model document `arg` names: the document itself, or the .glb a document baked.
std::string lods_document(const std::string& projectDir, const std::string& arg) {
    auto norm = fs::normalize_checked(arg);
    if (!norm.ok() || norm->empty())
        fail("invalid_argument", "/model: '" + arg + "' is not a project-relative path.",
             "Example: \"assets/models/rock.model.json\" or the .glb it bakes to, \"assets/models/rock.glb\".");
    if (ends_with(to_lower(*norm), kModelDocSuffix)) return doc_path(*norm, "model");
    const Json recipe = recipe_of(manifest_record(projectDir, *norm));
    const std::string command = recipe.is_object() ? recipe.value("command", std::string()) : std::string();
    if (command == "model.bake" && recipe["args"].is_object() && recipe["args"].contains("path") &&
        recipe["args"]["path"].is_string())
        return doc_path(recipe["args"]["path"].get<std::string>(), "model");
    if (starts_with(command, "rig."))
        fail("unsupported",
             "/model: '" + *norm + "' is a skinned mesh (baked by " + command +
                 "); an LOD chain of a skinned mesh is not supported, because the simplifier moves vertices and the "
                 "skin weights would not follow.",
             "Make the chain on the static model the rig is fitted to (model.generate_lods on its .model.json) and "
             "use the rig's skinned .glb without LODs.");
    std::error_code ec;
    if (stdfs::is_regular_file(project_file(projectDir, *norm), ec))
        fail("invalid_argument",
             "/model: '" + *norm +
                 "' is a mesh file that no model document baked, so there is nothing to attach the LOD files and "
                 "settings to (a skinned mesh is not supported either).",
             "model.import_clean {\"source\":\"" + *norm +
                 "\"} makes a model document from it; then run model.generate_lods on that document.");
    const std::vector<std::string> all = list_model_documents(projectDir);
    fail("not_found", "/model: '" + *norm + "' does not exist.",
         all.empty() ? "Make a model document with model.create or model.import_clean first."
                     : did_you_mean(*norm, all) + " Model documents: " + join(all, ", ") + ".");
}

Json model_generate_lods_command(const std::string& projectDir, const Json& a) {
    static const std::vector<std::string> chainKeys = {"levels",       "ratios",     "errors",       "screenSizes",
                                                       "minTriangles", "lockBorder", "normalWeight", "uvWeight"};
    std::vector<std::string> allowed = chainKeys;
    for (const char* k : {"model", "maxError", "dryRun", "bake", "overwrite"}) allowed.push_back(k);
    check_arg_keys("model.generate_lods", a, "", allowed);
    const std::string rel = lods_document(projectDir, tooling_detail::arg_string(a, "model", true));
    Loaded loaded = load_document(projectDir, rel);
    Json json = loaded.json;
    Json settings = json.contains("gameReady") && json["gameReady"].is_object() ? json["gameReady"] : Json::object();
    if (settings.contains("lods") && settings["lods"].is_array() && !settings["lods"].empty())
        fail("invalid_argument",
             "/gameReady/lods of '" + rel +
                 "' already lists LODs drawn by distance, and a lodChain is a second way to make the same levels.",
             "Remove them first (model.game_ready {\"path\":\"" + rel + "\",\"lods\":null}), then run this again.");
    if (a.contains("maxError") && a.contains("errors"))
        fail("invalid_argument", "/maxError and /errors both set the error limit.",
             "Give maxError (one limit for every level) or errors (one per level), not both.");
    Json chain =
        settings.contains("lodChain") && settings["lodChain"].is_object() ? settings["lodChain"] : Json::object();
    Json notes = Json::array();
    for (const std::string& key : chainKeys)
        if (a.contains(key)) {
            if (a[key].is_null())
                chain.erase(key);
            else
                chain[key] = a[key];
        }
    if (a.contains("levels") && a["levels"].is_number_integer()) {
        // a per-level list kept from an earlier run no longer has one entry per level: drop it (and say so)
        const long levels = std::clamp(a["levels"].get<long>(), 0L, 64L);
        for (const char* key : {"ratios", "errors", "screenSizes"})
            if (!a.contains(key) && chain.contains(key) && chain[key].is_array() &&
                chain[key].size() != std::size_t(levels)) {
                chain.erase(key);
                notes.push_back(std::string("The stored ") + key + " list had another length than levels " +
                                std::to_string(levels) + " and was removed (defaults apply).");
            }
    }
    if (a.contains("maxError")) {
        if (!a["maxError"].is_number() || a["maxError"].get<double>() < 0)
            fail("invalid_argument", "/maxError must be a number of metres, 0 or more.",
                 "Example: \"maxError\": 0.02.");
        const long levels = chain.contains("levels") && chain["levels"].is_number_integer()
                                ? std::clamp(chain["levels"].get<long>(), 1L, 64L)
                                : 3L;
        chain["errors"] = Json::array();
        for (long i = 0; i < levels; ++i) chain["errors"].push_back(a["maxError"]);
    }
    chain["enabled"] = true;
    settings["lodChain"] = chain;
    json["gameReady"] = settings;
    checked(json, rel);  // every problem with its JSON pointer; nothing written
    const ModelDoc doc = *parse_model_doc(json, rel);
    const ModelGameReady parsed = *parse_game_ready(doc.gameReady, "/gameReady");
    const ModelBuild build = evaluate_or_fail(projectDir, doc, rel);
    auto made = make_game_ready(build.data, parsed);
    if (!made.ok()) fail("failed", rel + ": " + made.error().message, made.error().hint);
    Json report = game_ready_report_json(*made, parsed);
    std::string output = model_document_output(doc, rel);
    const bool dryRun = tooling_detail::arg_bool(a, "dryRun", false);
    std::vector<std::string> extras;
    Json bakeJson = Json::object({{"state", "not_written"}});
    if (!dryRun) {
        require_usable_manifest(projectDir);
        write_document(projectDir, rel, json);
        if (tooling_detail::arg_bool(a, "bake", true)) {
            auto b = bake_model_document(projectDir, rel, {false, tooling_detail::arg_bool(a, "overwrite", false)});
            if (!b.ok())
                throw CommandError(
                    "failed", "The settings were written to '" + rel + "' but the bake failed: " + b.error().message,
                    b.error().hint);
            report = b->gameReady;
            extras = b->extras;
            output = b->output;
            bakeJson = Json::object({{"state", "baked"}, {"output", b->output}, {"bytes", b->bytes}});
        } else {
            bakeJson = bake_json(model_bake_status(projectDir, rel));
        }
    }
    const std::string stem = output.size() > 4 && to_lower(output.substr(output.size() - 4)) == ".glb"
                                 ? output.substr(0, output.size() - 4)
                                 : output;
    Json levels = Json::array();
    if (report.contains("lods") && report["lods"].is_array())
        for (const Json& l : report["lods"]) {
            if (!l.contains("lod") || l["lod"].get<int>() == 0) continue;
            levels.push_back(Json::object({{"level", l["lod"]},
                                           {"file", stem + ".lod" + std::to_string(l["lod"].get<int>()) + ".glb"},
                                           {"triangles", l["triangles"]},
                                           {"vertices", l["vertices"]},
                                           {"ratio", l.value("ratio", 0.0)},
                                           {"error", l.value("error", 0.0)},
                                           {"screenSize", l.value("screenSize", 0.0)}}));
        }
    Json result = Json::object({{"path", rel},
                                {"output", output},
                                {"fullTriangles", report["lods"][0]["triangles"]},
                                {"levels", levels},
                                {"written", !dryRun},  // the document; the files are `bake`'s
                                {"bake", bakeJson},
                                {"settings", game_ready_to_json(parsed)["lodChain"]}});
    if (!levels.empty()) result["prefab"] = stem + ".prefab.json";
    if (!extras.empty()) result["extras"] = extras;
    if (report.contains("notes"))
        for (const Json& n : report["notes"]) notes.push_back(n);
    if (!notes.empty()) result["notes"] = notes;
    if (report.contains("warnings")) result["warnings"] = report["warnings"];
    Json steps = Json::array();
    if (levels.empty())
        steps.push_back("No level was made (see notes): lower minTriangles or use a model with more triangles.");
    else if (dryRun)
        steps.push_back("Nothing was written. Run again without dryRun to write the .lodN.glb files and the prefab.");
    else if (bakeJson["state"] != "baked")
        steps.push_back("Only the settings in '" + rel + "' were written; model.bake {\"path\":\"" + rel +
                        "\"} writes the .lodN.glb files and the prefab.");
    else
        steps.push_back(
            "Instantiate " + stem +
            ".prefab.json: its MeshRenderer has lodMode \"screenSize\" and one {mesh, screenSize} per level.");
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

Json create_model_document(const std::string& projectDir, const Json& args) {
    return model_create_command(projectDir, args);
}

// For spline.bake_mesh (assets_spline_bake.cpp): the LOD chain of a document, and the path rules of a document argument.
Json generate_model_lods(const std::string& projectDir, const Json& args) {
    return model_generate_lods_command(projectDir, args);
}
std::string model_document_path_arg(const std::string& arg, const char* what) { return doc_path(arg, what); }

ModelKnobValues model_knobs_arg(const char* command, const Json& a) {
    if (!a.contains("knobs") || a["knobs"].is_null()) return {};
    auto values = model_knob_values_from_json(a["knobs"], "/knobs");
    if (!values.ok())
        fail("invalid_argument", std::string(command) + ": `knobs` " + values.error().message, values.error().hint);
    return std::move(*values);
}

Json model_knobs_json(const ModelDoc& doc) {
    Json list = Json::array();
    for (const ModelKnob& k : doc.knobs) {
        Json knob = Json::object({{"name", k.name}, {"type", k.type}, {"default", k.def}, {"value", k.value}});
        if (k.overridden) knob["overridden"] = true;
        if (k.min) knob["min"] = *k.min;
        if (k.max) knob["max"] = *k.max;
        if (k.step) knob["step"] = *k.step;
        if (!k.choices.empty()) knob["choices"] = k.choices;
        knob["doc"] = k.doc;
        Json uses = Json::array();
        for (const std::string& u : k.uses) uses.push_back(u);
        knob["usedBy"] = uses;
        list.push_back(knob);
    }
    return list;
}

void register_model_commands(CommandRegistry& registry, const std::string& projectDir) {
    auto pathArg = [] { return str("The model document, project-relative, under assets/, ending in .model.json."); };
    {
        CommandInfo info;
        info.name = "model.info";
        info.category = "assets";
        info.readOnly = true;
        info.summary = "Check a model document and measure what it builds; with no arguments, list the operations "
                       "(primitives, modifiers, group) and their fields.";
        info.description =
            "A model document (`*.model.json`, docs/MODELING.md) is a 3D model written as a tree of operations: "
            "primitives (box, rounded_box, cylinder, cone, sphere, capsule, torus, grid, stairs, arch, pipe, text, "
            "lathe, sweep, loft, building), groups, "
            "modifiers that wrap their children and change the mesh they make (boolean, mirror, array, bevel, "
            "subdivide, solidify, bend and more: the catalog lists them), "
            "edits on a selection chosen by meaning (extrude_faces, inset_faces, loop_cut, bevel_edges, delete_faces, "
            "assign_faces, hair_cards: model.select), "
            "and a transform, a part name, a material and a vertex colour on any node. With `path` (or an inline "
            "`document`) this checks it: a document with mistakes returns valid false and ALL its issues, each with "
            "the JSON pointer, "
            "what is wrong and the fix; a valid one returns the tree (pointer, op, id, part, material per node), where "
            "it bakes to and whether that .glb is fresh or stale, and (unless evaluate is false) builds it: "
            "vertices, triangles, bounds and size in metres, whether the surface is closed, volume, and the triangles "
            "and bounds of every part. Example: {\"path\":\"assets/models/door.model.json\"}" FA_COMMAND_DETAILS
            "With no argument it returns the catalog: every operation and field, its range, default and doc string. "
            "A document with `knobs` (named, documented settings that node params refer to with {\"$knob\": "
            "\"name\"}) also returns them under `knobs`: name, type, default, current value, range, choices, doc and "
            "the JSON pointers that use each; `knobs` here ({name: value}) shows the document with other values, and "
            "a knob nothing uses is listed in `knobWarnings` (docs/MODELING.md, \"Knobs\").";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"additionalProperties", false},
             {"properties",
              obj({{"path", pathArg()},
                   {"document",
                    object_arg(
                        "The document itself, as JSON, to check before writing it to a file (format is filled in).")},
                   {"evaluate",
                    boolean("Build the mesh in memory for the measurements. Turn it off to only check the document.",
                            true)},
                   {"knobs",
                    object_arg("Knob values that replace the document's defaults, {name: value}; a name the "
                               "document does not declare, or a value its knob does not allow, is an issue.")}})}});
        mark_paths(info.inputSchema, "read", {"path"});
        registry.add(info, [projectDir](const Json& args) {
            return model_info_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    {
        CommandInfo info;
        info.name = "model.select";
        info.category = "assets";
        info.readOnly = true;
        info.summary = "Try a selection of faces or edges chosen by meaning (normal direction, part, region, "
                       "top/bottom, border, sharp, seam) on the mesh a node receives, and report what it matched.";
        info.description = "The edit operations extrude_faces, inset_faces, bevel_edges, delete_faces and assign_faces "
                           "(and `region` of hair_cards) take a selection written as a query, never as indices: "
                           "{\"by\": \"normal\", \"direction\": "
                           "\"top\"}, {\"by\": \"part\", \"part\": \"lid\"}, "
                           "{\"by\": \"box\", \"min\": [...], \"max\": [...]}, combined with and / or / not / grow / "
                           "shrink; edges: border (of a face selection), sharp (over an angle), between_parts, loop "
                           "(round an axis at a height or ratio). "
                           "This evaluates the document up to `node` and runs the query on the mesh that node receives "
                           "(its merged children, or the mesh a primitive made; in the node's own space, before its "
                           "transform), then answers: how many faces (or edges) "
                           "matched out of how many, their total area (or length), their bounds and how many belong to "
                           "each part. An empty selection returns a warning that says why (what the mesh spans, the "
                           "parts that exist, how close the nearest face was). "
                           "Without `faces` / `edges` the node's own selection is used, so model.select on an edit "
                           "node tells what it will edit. Because a query is evaluated on every build, it keeps "
                           "meaning the same faces when the model below changes. "
                           "Example: "
                           "{\"path\":\"assets/models/"
                           "crate.model.json\",\"node\":\"body\",\"faces\":{\"by\":\"normal\",\"direction\":\"top\"}}";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"node"})},
             {"additionalProperties", false},
             {"properties",
              obj({{"path", pathArg()},
                   {"document", object_arg("The document itself, as JSON, instead of a file.")},
                   {"node", str("The node whose mesh is selected on, by id or JSON pointer.")},
                   {"faces", Json::object({{"type", "object"},
                                           {"description", "A face query, e.g. {\"by\": \"normal\", \"direction\": "
                                                           "\"top\"}. model.info {} lists them."}})},
                   {"edges",
                    Json::object({{"type", "object"},
                                  {"description", "An edge query, e.g. {\"by\": \"sharp\", \"angle\": 60}."}})}})}});
        mark_paths(info.inputSchema, "read", {"path"});
        registry.add(info, [projectDir](const Json& args) {
            return model_select_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    {
        CommandInfo info;
        info.name = "model.bake";
        info.category = "assets";
        info.readOnly = false;
        info.summary = "Build model documents into .glb files next to them (only the missing or stale ones unless "
                       "forced), with their recipe in assets.json.";
        info.description =
            "Without `path` this bakes every *.model.json of the project whose .glb is missing or out of date (its "
            "document or a file it reads changed: the recipe's hashes), like audio.bake. With `path` it bakes that "
            "document. "
            "The .glb goes to `output.path` of the document, else next to it as <name>.glb, written the way mesh.save "
            "writes a mesh (one primitive per part and material, the part name in the primitive's extras, vertex "
            "colours as COLOR_0); "
            "the same document gives the same bytes. assets.json records provenance (a CC0 license, or the licenses of "
            "the fonts and textures it read) and the recipe, so assets.regenerate and project.validate know when it is "
            "stale. "
            "A file that nothing baked is never replaced unless overwrite is true. `factoria export` bakes the stale "
            "documents first. With `path`, `knobs` ({name: value}) replaces the defaults of the document's knobs for "
            "this bake; the values are recorded in the recipe, so assets.regenerate and a later bake of the stale "
            "document use them again. A bake with no `knobs` keeps the values the last bake recorded; `knobs: {}` goes "
            "back to the defaults. "
            "Example: {} or {\"path\":\"assets/models/door.model.json\"}";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"additionalProperties", false},
             {"properties",
              obj({{"path", str("Bake only this document (project-relative, ending in .model.json). Leave out for "
                                "every document.")},
                   {"force", boolean("Bake documents that are fresh too.", false)},
                   {"dryRun", boolean("List what would be baked and why, and write nothing.", false)},
                   {"overwrite", boolean("Replace a file at the output that no model document baked.", false)},
                   {"knobs",
                    object_arg("Needs `path`. Values for the document's knobs, {name: value}, replacing their "
                               "defaults for this bake and recorded in the recipe. Left out: the values the last "
                               "bake recorded; {} bakes the defaults. model.info lists the knobs with their "
                               "ranges.")}})}});
        mark_paths(info.inputSchema, "write", {"path"});
        registry.add(info, [projectDir](const Json& args) {
            return model_bake_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    {
        CommandInfo info;
        info.name = "model.create";
        info.category = "assets";
        info.readOnly = false;
        info.summary = "Write a new model document (a tree of primitives, modifiers, groups and transforms) and bake "
                       "it to a .glb.";
        info.description =
            "Writes `path` (*.model.json under assets/) with the format, the `nodes` (a list of node objects; "
            "model.info {} lists the operations and fields; left out: one box named box_1 to start from), "
            "the optional `materials` ({name: {color, texture, metallic, roughness, emissive, doubleSided, blend, "
            "alphaMode, alphaCutoff, hair}}), "
            "`knobs` ({name: {default, min, max, step, choices, doc}}: settings the nodes refer to with "
            "{\"$knob\": \"name\"}), "
            "`output` ({path: where the .glb goes}) and `doc` note. Nodes without an `id` get one (box_1, "
            "cylinder_2...), so model.edit "
            "can address them later. The document is checked first: a mistake returns every issue (JSON pointer, what "
            "is wrong, how to fix it) and writes nothing. Then it is baked (unless bake is false) and the result holds "
            "the measurements. Example: "
            "{\"path\":\"assets/models/"
            "door.model.json\",\"materials\":{\"wood\":{\"color\":[0.55,0.35,0.2,1]},\"brass\":{\"color\":[0.8,0.65,0."
            "3,1],\"metallic\":1}},"
            "\"nodes\":[{\"op\":\"box\",\"id\":\"panel\",\"size\":[1,2,0.08],\"part\":\"door\",\"material\":\"wood\"},{"
            "\"op\":\"sphere\",\"id\":\"knob\",\"radius\":0.05,\"position\":[0.4,0,0.07],\"part\":\"knob\","
            "\"material\":\"brass\"}]}";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"path"})},
             {"additionalProperties", false},
             {"properties",
              obj({{"path", pathArg()},
                   {"nodes", Json::object({{"type", "array"},
                                           {"items", Json::object({{"type", "object"}})},
                                           {"description", "The tree, in order. Each node is {\"op\": ..., fields}; "
                                                           "groups and modifiers hold `children`."}})},
                   {"materials",
                    object_arg(
                        "Named materials the nodes refer to with `material`: {name: {color, "
                        "texture, metallic, roughness, emissive, doubleSided, blend, alphaMode, alphaCutoff, hair}}.")},
                   {"knobs",
                    object_arg("Named settings of the model: {name: {default, doc, min?, max?, step?, "
                               "choices?}}. A node param written {\"$knob\": \"name\"} (numbers also "
                               "\"scale\" and \"offset\") takes the knob's value; docs/MODELING.md, \"Knobs\".")},
                   {"uv", object_arg("The uv section: how the model gets its UVs ({method, layout, texelsPerUnit, "
                                     "...}; docs/MODELING.md, \"UVs\"). model.uv changes it field by field.")},
                   {"texturing", object_arg("The texturing section: bake a texture for the model ({size, ao, maps, "
                                            "wear, decals, ...}; docs/MODELING.md, \"Texturing\"). Needs a uv section "
                                            "with the atlas layout. model.texture changes it field by field.")},
                   {"vertexColors",
                    object_arg("The vertexColors section: low-poly colour without a texture ({palette, parts, flat, "
                               "variation, ...}; docs/MODELING.md, \"Texturing\"). model.palette changes it.")},
                   {"output", object_arg("{path: where to bake, under assets/, ending in .glb}.")},
                   {"doc", str("A note on what the model is for.")},
                   {"overwrite",
                    boolean("Replace the document when it exists (and the .glb when nothing baked it).", false)},
                   {"bake", boolean("Bake the .glb after writing.", true)}})}});
        mark_paths(info.inputSchema, "write", {"path"});
        registry.add(info, [projectDir](const Json& args) {
            return model_create_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    {
        CommandInfo info;
        info.name = "model.edit";
        info.category = "assets";
        info.readOnly = false;
        info.summary = "Add, change, remove or move one node of a model document by its id (or JSON pointer), or "
                       "change its materials, output or note; then bake it.";
        info.description =
            "`op` is one of: add (insert `node`, an object, into the group or modifier `parent` at `index`, default "
            "the end of the top level; a node without an id gets one), set (change the fields of `target` with "
            "`values`; a null value removes a field, "
            "back to its default), remove (delete `target` and everything below it), move (take `target` to the group "
            "or modifier `parent`, or the top level, at `index`), document (change `materials`, `knobs`, `output`, "
            "`gameReady` or `doc`; `materials` and `knobs` replace the whole table), knob, remove_knob and bind (the "
            "knobs of a kit, below). "
            "`target` and `parent` are a node id (stable when the tree changes) or a JSON pointer such as "
            "/nodes/1/children/0. The result document is checked as a whole before anything is written, so a bad value "
            "returns every issue with its "
            "JSON pointer and writes nothing; the file keeps the other nodes as written. Then the .glb is baked again "
            "(unless bake is false) and the measurements tell what the edit did. "
            "Example: "
            "{\"path\":\"assets/models/"
            "door.model.json\",\"op\":\"set\",\"target\":\"knob\",\"values\":{\"radius\":0.07}}" FA_COMMAND_DETAILS
            "Knobs (docs/MODELING.md, \"Knobs\"): knob adds the knob named `knob`, or changes its fields, with "
            "`values`: {default, doc, min, max, step, choices} (a new knob needs `default` and `doc`); remove_knob "
            "deletes it (refused, and nothing written, while a param still refers to it); bind points the field "
            "`param` of `target` at the knob `knob`, with optional `scale` and `offset`: the param is knob * scale + "
            "offset, and \"size/0\" is one entry of a list.";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"path", "op"})},
             {"additionalProperties", false},
             {"properties",
              obj({{"path", pathArg()},
                   {"op", Json::object({{"type", "string"},
                                        {"enum", Json::array({"add", "set", "remove", "move", "document", "knob",
                                                              "remove_knob", "bind"})},
                                        {"description", "What to do."}})},
                   {"target", str("set, remove, move: the node to act on, by id or JSON pointer.")},
                   {"node", object_arg("add: the new node, {\"op\": ..., fields}.")},
                   {"parent", str("add, move: the group or modifier to put the node in, by id or JSON pointer. Left "
                                  "out: the top level.")},
                   {"index",
                    Json::object({{"type", "integer"},
                                  {"minimum", 0},
                                  {"description",
                                   "add, move: the position in the list the node goes into. Left out: the end."}})},
                   {"values", object_arg("set: fields to change; null removes a field. knob: the knob's fields "
                                         "({default, doc, min, max, step, choices}); null removes one.")},
                   {"knob", str("knob, remove_knob, bind: the name of the knob (letters, digits, _).")},
                   {"param", str("bind: the field of `target` to point at the knob, e.g. \"size\", or \"size/0\" for "
                                 "the first entry of a list the node already gives.")},
                   {"scale", Json::object({{"type", "number"},
                                           {"description", "bind: the param is knob * scale + offset (default 1)."}})},
                   {"offset", Json::object({{"type", "number"},
                                            {"description", "bind: the param is knob * scale + offset (default 0)."}})},
                   {"knobs", object_arg("document: the whole knobs table; null removes it.")},
                   {"doc", str("document: the new note.")},
                   {"output", object_arg("document: the new output settings ({path}); null removes them.")},
                   {"materials", object_arg("document: the new materials table; null removes it.")},
                   {"uv",
                    Json::object(
                        {{"type", Json::array({"object", "null"})},
                         {"description",
                          "document: the new uv section, whole; null removes it. model.uv changes single fields."}})},
                   {"texturing", Json::object({{"type", Json::array({"object", "null"})},
                                               {"description", "document: the new texturing section, whole; null "
                                                               "removes it. model.texture changes single fields."}})},
                   {"vertexColors", Json::object({{"type", Json::array({"object", "null"})},
                                                  {"description", "document: the new vertexColors section, whole; null "
                                                                  "removes it. model.palette changes it."}})},
                   {"gameReady", object_arg("document: the whole game-ready settings object (model.game_ready changes "
                                            "single settings); null removes it.")},
                   {"bake", boolean("Bake the .glb after writing.", true)},
                   {"overwrite", boolean("Replace a .glb that no model document baked.", false)}})}});
        mark_paths(info.inputSchema, "write", {"path"});
        registry.add(info, [projectDir](const Json& args) {
            return model_edit_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    {
        auto num = [](const char* what, double lo, double hi, double def) {
            return Json::object(
                {{"type", "number"}, {"minimum", lo}, {"maximum", hi}, {"default", def}, {"description", what}});
        };
        auto numList = [](const char* what, bool positive, double lowest = 0.001) {
            Json item = Json::object({{"type", "number"}, {"maximum", positive ? 1.0 : 1000.0}});
            item["minimum"] = positive ? lowest : 0.0;
            return Json::object({{"type", "array"}, {"maxItems", 7}, {"items", item}, {"description", what}});
        };
        CommandInfo info;
        info.name = "model.generate_lods";
        info.category = "assets";
        info.readOnly = false;
        info.summary = "Generate a chain of simplified LOD meshes of a model and wire it for screen-size LOD.";
        info.description =
            "Turns on the `gameReady.lodChain` of a model document (docs/BIG_WORLDS_LOD.md, \"Automatic LOD chain\"): "
            "`levels` "
            "(1..7) simplified copies of the mesh, deterministic (meshoptimizer), each keeping `ratios[i]` of the "
            "triangles of the level above (default 0.5) within `errors[i]` metres (`maxError` for all), drawn when "
            "the model covers less than `screenSizes[i]` of the view (default 0.5, 0.25, 0.12, 0.06, 0.03, 0.015, "
            "0.008). Writes the settings into the document, then bakes <name>.lodN.glb and <name>.prefab.json whose "
            "MeshRenderer has lodMode screenSize and {mesh, screenSize} entries. Levels that would have fewer than "
            "`minTriangles` triangles are skipped with a note. `model` is the .model.json or the .glb it baked to; "
            "skinned meshes (a rig's .glb) are refused. Seams between parts are always kept; `lockBorder` also locks "
            "open edges; `normalWeight` "
            "and `uvWeight` make a collapse that smears normals or UVs cost more. `dryRun` only reports. Result: "
            "{levels: "
            "[{level, file, triangles, error, screenSize}], notes}. Example: model.generate_lods "
            "{\"model\":\"assets/models/rock.model.json\",\"levels\":3}";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"model"})},
             {"additionalProperties", false},
             {"properties",
              obj({{"model", str("The model document (.model.json) or the .glb it baked to, project-relative.")},
                   {"levels", Json::object({{"type", "integer"},
                                            {"minimum", 1},
                                            {"maximum", 7},
                                            {"default", 3},
                                            {"description", "How many lower levels to make."}})},
                   {"ratios",
                    numList("Per level, the share of the level above's triangles it keeps (default 0.5 each).", true)},
                   {"errors", numList("Per level, the most the surface may move in metres (0 = no limit).", false)},
                   {"maxError",
                    Json::object({{"type", "number"},
                                  {"minimum", 0},
                                  {"description", "The same limit for every level, metres. Exclusive with errors."}})},
                   {"screenSizes",
                    numList("Per level, falling: the screen size below which the level is drawn.", true, 0.0001)},
                   {"minTriangles",
                    Json::object(
                        {{"type", "integer"},
                         {"minimum", 1},
                         {"default", 32},
                         {"description", "A level with fewer triangles, and the ones after it, is not made."}})},
                   {"lockBorder",
                    boolean(
                        "Open edges (borders of the surface) do not move; the seams between parts are kept either way.",
                        true)},
                   {"normalWeight", num("How much bending a normal costs a collapse.", 0, 100, 1)},
                   {"uvWeight", num("How much smearing a UV seam costs a collapse.", 0, 100, 0.5)},
                   {"dryRun", boolean("Only report what would be made; write nothing.", false)},
                   {"bake", boolean("Bake the .glb, the LOD files and the prefab after writing the settings.", true)},
                   {"overwrite", boolean("Replace a .glb that no model document baked.", false)}})}});
        mark_paths(info.inputSchema, "write", {"model"});
        registry.add(info, [projectDir](const Json& args) {
            return model_generate_lods_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    register_model_outline_command(registry, projectDir);
    register_model_uv_command(registry, projectDir);
    register_model_face_command(registry, projectDir);
    register_model_morph_commands(registry, projectDir);
    register_model_morph_face_command(registry, projectDir);
    register_model_texture_commands(registry, projectDir);
    register_model_eyes_commands(registry, projectDir);
    register_model_compare_command(registry, projectDir);
    register_model_variants_command(registry, projectDir);
    register_tree_command(registry, projectDir);
    register_model_hair_commands(registry, projectDir);
    register_model_import_clean_command(registry, projectDir);
    register_model_impostor_command(registry, projectDir);
    register_validate_model_command(registry, projectDir);
    {
        CommandInfo info;
        info.name = "model.game_ready";
        info.category = "assets";
        info.readOnly = false;
        info.summary = "Make a model document game-ready: origin, merged submeshes, LODs, a collider and a triangle "
                       "budget report per platform; the settings live in the document.";
        info.description =
            "Reads or changes the `gameReady` settings of a model document (docs/MODELING.md, \"Game-ready "
            "models\"), then bakes. `origin`: keep, center, bottom or bottom_center (where the model's "
            "origin sits). `merge`: true joins submeshes with the same material (fewer draw calls) and welds "
            "identical vertices. `lods`: a list (at most 4) of {ratio (fraction of triangles to keep), "
            "triangles (at most that many), error (largest surface movement in metres), distance (metres "
            "from which the game draws it; automatic: the model's largest dimension times 4, 8, 16, 32)}; "
            "made with meshoptimizer, each submesh simplified with its border locked, so parts stay apart. "
            "`collider`: {shape: none, box, sphere, capsule, convex or decomposed (V-HACD), maxHulls, "
            "maxVertices, resolution, part, radius, height}. `platforms`: which budgets to check (desktop 100000 "
            "triangles / 16 "
            "draw calls, mobile 20000 / 8, web 40000 / 10). Each value you give replaces that setting as a "
            "whole (null removes it back to its default; `clear` removes them all). Example: "
            "{\"path\":\"assets/models/"
            "tree.model.json\",\"origin\":\"bottom_center\",\"merge\":true,\"lods\":[{\"ratio\":0.5},{\"ratio\":0.15}],"
            "\"collider\":{\"shape\":\"convex\"}}" FA_COMMAND_DETAILS
            "`lodChain`: an automatic chain by screen size instead of `lods` (not both; null removes it): {enabled, "
            "levels, ratios, errors, screenSizes, minTriangles, lockBorder, normalWeight, "
            "uvWeight} (docs/BIG_WORLDS_LOD.md, \"Automatic LOD chain\"). "
            "`collider.part` fits the collider to the submeshes of that named part only (a pine's \"trunk\", so the "
            "canopy does not block; "
            "it works with `merge`; an unknown name lists the parts); `collider.radius` (sphere, capsule) and "
            "`collider.height` (capsule, total) "
            "are metres that replace the fitted value. "
            "The result is checked before anything is written, then the bake writes <name>.glb, "
            "<name>.lod1.glb..., <name>.collider.glb (or collider1.glb... for a decomposition) and "
            "<name>.prefab.json (a MeshRenderer with `lods` and a Collider3D; a decomposed collider is one "
            "static child collider per piece), all recorded in assets.json. With no setting given nothing is "
            "written and the result reports the triangles of every LOD against each platform, the collider's "
            "fit and the warnings.";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"path"})},
             {"additionalProperties", false},
             {"properties",
              obj({{"path", pathArg()},
                   {"origin", Json::object({{"type", "string"},
                                            {"enum", Json::array({"keep", "center", "bottom", "bottom_center"})},
                                            {"description", "Where the model's origin sits."}})},
                   {"merge", Json::object({{"type", "boolean"},
                                           {"description", "Join submeshes with the same material and weld identical "
                                                           "vertices (left out: unchanged)."}})},
                   {"lods", Json::object({{"type", Json::array({"array", "null"})},
                                          {"maxItems", 4},
                                          {"items", Json::object({{"type", "object"}})},
                                          {"description",
                                           "LOD1.. as {ratio, triangles, error, distance}; replaces the list."}})},
                   {"lodChain",
                    Json::object({{"type", Json::array({"object", "null"})},
                                  {"description", "An automatic LOD chain drawn by screen size instead of `lods` (not "
                                                  "both): {enabled, levels, ratios, errors, screenSizes, minTriangles, "
                                                  "lockBorder, normalWeight, uvWeight}; replaces the setting, null "
                                                  "removes it (model.generate_lods sets it with defaults)."}})},
                   {"collider", object_arg("{shape: none|box|sphere|capsule|convex|decomposed, maxHulls, maxVertices, "
                                           "resolution, part, radius, height}.")},
                   {"platforms", Json::object({{"type", "array"},
                                               {"items", Json::object({{"type", "string"}})},
                                               {"description", "Budgets to check: desktop, mobile, web."}})},
                   {"clear", boolean("Remove every game-ready setting first.", false)},
                   {"bake", boolean("Bake after writing.", true)},
                   {"overwrite", boolean("Replace a .glb that no model document baked.", false)}})}});
        mark_paths(info.inputSchema, "write", {"path"});
        registry.add(info, [projectDir](const Json& args) {
            return model_game_ready_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    register_building_commands(registry, projectDir);
    register_spline_bake_commands(registry, projectDir);
    register_rock_commands(registry, projectDir);
    register_voxel_bake_commands(registry, projectDir);
    register_level_bake_commands(registry, projectDir);
    register_cliff_commands(registry, projectDir);
    register_level_to_model_command(registry, projectDir);
    // Capabilities (capability.h): the documents and the .glb files they bake to are project files; info and select only look.
    using namespace capability_sets;
    declare_command_capabilities(registry,
                                 {{"model.info", reads()},
                                  {"model.select", reads()},
                                  {"model.bake", writes_project()},
                                  {"voxel.bake", writes_project()},
                                  {"level.bake", writes_project()},
                                  {"model.create", writes_project()},
                                  {"model.edit", writes_project()},
                                  {"model.game_ready", writes_project()},
                                  {"model.generate_lods", writes_project()},
                                  // `apply` also changes the open scene (state), so it is not a files-only writer
                                  {"model.bake_impostor", edits_project()}});
}

}  // namespace fa::assets_detail
