// Evaluating the `morphs` section of a model document (fa/tooling/model_morph.h).
#include "fa/tooling/model_morph.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <map>
#include <mutex>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/render/graphics_preset.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/model_morph_face.h"
#include "fa/tooling/project_fs.h"
#include "model_eval_cache.h"
#include "util.h"

namespace fa {

namespace {

struct Registry {
    std::mutex mutex;
    std::map<std::string, ModelMorphGenerator> generators;
};
Registry& registry() {
    static Registry r;
    return r;
}

std::string norm(const std::string& p) {
    auto n = fs::normalize_checked(p);
    return n.ok() ? *n : std::string();
}

// "/morphs/2/from/ops": where the source of morph `i` is.
std::string at_of(std::size_t i, const std::string& kind) { return "/morphs/" + std::to_string(i) + "/from/" + kind; }

Error morph_error(const std::string& rel, std::size_t i, const ModelMorph& m, const std::string& what,
                  const std::string& hint) {
    return make_error(rel + " " + at_of(i, m.kind) + " (morph '" + m.name + "'): " + what, hint);
}

// The document's tree with `ops` (modifiers without children) wrapped around it, in order: ops[0] is the innermost.
Json wrapped_json(const Json& docJson, const Json& ops, std::size_t count) {
    Json out = docJson;
    out.erase("morphs");
    Json inner = out.contains("nodes") ? out["nodes"] : Json::array();
    for (std::size_t k = 0; k < count; ++k) {
        Json op = ops[k];
        op["children"] = inner;
        inner = Json::array({op});
    }
    out["nodes"] = inner;
    return out;
}

struct Context {
    const std::string& projectDir;
    const std::string& rel;
    const ModelDoc& doc;
    const ModelBuild& base;
    const ModelKnobValues& knobs;
    const Json& docJson;
    ModelEvalOptions options;
};

// A source made by evaluating a document takes the cut and uvs of the model (ModelBuild::uvSplit), when its document has a `uv` section.
Result<ModelBuild> evaluate_json(const Context& c, const Json& json, const ModelKnobValues& knobs,
                                 std::vector<std::string>* inputs, std::vector<ModelIssue>* issuesOut) {
    std::vector<ModelIssue> issues;
    auto d = parse_model_doc(json, c.rel, &issues, knobs.empty() ? nullptr : &knobs);
    if (!d.ok()) {
        if (issuesOut) *issuesOut = issues;
        return d.error();
    }
    // remembered: every bake asks again, and a source can be as dear as the model (an sdf, a boolean)
    auto built = model_eval_cache::evaluate(c.projectDir, c.rel, json, knobs, *d, c.base.uvSplit);
    if (!built.ok()) return built.error();
    if (inputs)
        for (const std::string& s : built->inputs) inputs->push_back(s);
    return built;
}

// The vertex count a source must have. With a `uv` section the meshes are compared before it: the counts after it are the model's.
std::size_t model_count(const Context& c) {
    return c.base.uvSplit ? c.base.uvSplit->vertices : c.base.data.vertex_count();
}
std::size_t source_count(const Context& c, const ModelBuild& source) {
    return c.base.uvSplit ? source.verticesBeforeUv : source.data.vertex_count();
}

// Which op of `ops` first changes the vertex count: the 0-based index, or SIZE_MAX when none does alone.
std::size_t first_op_changing_count(const Context& c, const Json& ops) {
    for (std::size_t k = 1; k <= ops.size(); ++k) {
        auto m = evaluate_json(c, wrapped_json(c.docJson, ops, k), c.knobs, nullptr, nullptr);
        if (m.ok() && source_count(c, *m) != model_count(c)) return k - 1;
    }
    return SIZE_MAX;
}

// The index of the op an issue of the wrapped document belongs to: the pointer is /nodes/0 then one /children/0 per inner op.
std::size_t op_of_pointer(const std::string& pointer, std::size_t ops) {
    std::size_t depth = 0, at = std::string("/nodes/0").size();
    if (pointer.rfind("/nodes/0", 0) != 0) return SIZE_MAX;
    const std::string child = "/children/0";
    while (pointer.compare(at, child.size(), child) == 0 && depth + 1 < ops) {
        at += child.size();
        ++depth;
    }
    return ops - 1 - depth;
}

// The source of morph `i`; of a `mesh` source only `data` is filled.
Result<ModelBuild> source_build(const Context& c, std::size_t i, const ModelMorph& m,
                                std::vector<std::string>& inputs) {
    const Json& v = m.from[m.kind];
    if (m.kind == "knobs") {
        ModelKnobValues k = c.knobs;
        std::vector<std::string> names;
        for (const ModelKnob& kn : c.doc.knobs) names.push_back(kn.name);
        for (auto it = v.begin(); it != v.end(); ++it) {
            if (!c.doc.knob(it.key()))
                return make_error(
                    c.rel + " " + at_of(i, "knobs") + "/" + it.key() + " (morph '" + m.name +
                        "'): the document has no knob '" + it.key() + "'",
                    (names.empty()
                         ? std::string("The document declares no knobs: add one with model.edit (op add_knob).")
                         : did_you_mean(it.key(), names) + " Knobs: " + join(names, ", ") + "."));
            k[it.key()] = it.value();
        }
        std::vector<ModelIssue> issues;
        auto mesh = evaluate_json(c, c.docJson, k, &inputs, &issues);
        if (!mesh.ok())
            return morph_error(c.rel, i, m,
                               issues.empty() ? mesh.error().message : issues[0].pointer + ": " + issues[0].message,
                               issues.empty() ? mesh.error().hint : issues[0].hint);
        return mesh;
    }
    if (m.kind == "ops") {
        // wrapped_json puts the model's own tree in `children` of each op: an op that carries `children` would lose them
        for (std::size_t k = 0; v.is_array() && k < v.size(); ++k)
            if (v[k].is_object() && v[k].contains("children"))
                return make_error(
                    c.rel + " " + at_of(i, "ops") + "/" + std::to_string(k) + "/children (morph '" + m.name +
                        "'): an op of `ops` takes the model as its children, so it cannot have `children` of its own.",
                    "Remove `children` from the op: `ops` are modifiers (bend, taper, twist...) that wrap the whole "
                    "model.");
        std::vector<ModelIssue> issues;
        auto mesh = evaluate_json(c, wrapped_json(c.docJson, v, v.size()), c.knobs, &inputs, &issues);
        if (!mesh.ok()) {
            if (!issues.empty()) {
                const std::size_t k = op_of_pointer(issues[0].pointer, v.size());
                return make_error(c.rel + " " + at_of(i, "ops") + (k == SIZE_MAX ? "" : "/" + std::to_string(k)) +
                                      " (morph '" + m.name + "'): " + issues[0].message,
                                  issues[0].hint);
            }
            return morph_error(c.rel, i, m, mesh.error().message, mesh.error().hint);
        }
        return mesh;
    }
    if (m.kind == "doc") {
        const std::string path = norm(v.get<std::string>());
        if (path.empty())
            return morph_error(c.rel, i, m, "'" + v.get<std::string>() + "' leaves the project",
                               "Use a project-relative path such as assets/models/x.model.json.");
        if (path == c.rel)
            return morph_error(
                c.rel, i, m, "the source is this same document: a morph cannot copy its own document",
                "Use `knobs` or `ops` to change this document, or point `doc` at another model document.");
        std::vector<ModelIssue> issues;
        const auto text = fs::read_text(path);
        const auto content = text ? parse_json(*text, path) : Result<Json>(text.error());
        auto other = content ? parse_model_doc(*content, path, &issues) : load_model_doc(path, &issues);
        if (!other.ok()) {
            const std::vector<std::string> all = list_model_documents(c.projectDir);
            return morph_error(c.rel, i, m, "cannot read '" + path + "': " + other.error().message,
                               other.error().hint.empty()
                                   ? did_you_mean(path, all) + " Model documents: " + join(all, ", ") + "."
                                   : other.error().hint);
        }
        auto built =
            model_eval_cache::evaluate(c.projectDir, path, content ? *content : Json(), {}, *other, c.base.uvSplit);
        if (!built.ok())
            return morph_error(c.rel, i, m, "'" + path + "' does not build: " + built.error().message,
                               built.error().hint);
        inputs.push_back(path);
        for (const std::string& s : built->inputs) inputs.push_back(s);
        return built;
    }
    if (m.kind == "mesh") {
        const std::string path = norm(v.get<std::string>());
        if (path.empty())
            return morph_error(c.rel, i, m, "'" + v.get<std::string>() + "' leaves the project",
                               "Use a project-relative path such as assets/models/x.glb.");
        auto g = read_gltf_mesh(path, c.options.importLimits);
        if (!g.ok()) return morph_error(c.rel, i, m, g.error().message, g.error().hint);
        inputs.push_back(path);
        ModelBuild read;
        read.data = std::move(g->data);
        return read;
    }
    return make_error("internal: unknown morph source kind '" + m.kind + "'");
}

std::string topology_hint(const Context& c, const ModelMorph& m, const Json* ops) {
    if (m.kind == "ops" && ops) {
        const std::size_t k = first_op_changing_count(c, *ops);
        if (k != SIZE_MAX)
            return "Operation " + std::to_string(k) + " (" + (*ops)[k].value("op", std::string("?")) +
                   ") changes the vertex count; only operations that move vertices (bend, twist, taper, noise...) work "
                   "in a morph.";
        return "Use operations that only move vertices (bend, twist, taper, noise...), never ones that subdivide, "
               "extrude or merge.";
    }
    if (m.kind == "knobs")
        return "Use knobs that only move vertices (sizes, positions, angles), not ones that change a segment, side or "
               "count.";
    if (m.kind == "doc")
        return "Make the other document from a copy of this one and change only what moves vertices; the ops that add "
               "or remove geometry "
               "break the match.";
    return "The file must have this model's vertices in the same order (export this model's .glb and move its "
           "vertices). A `mesh` source "
           "takes a single-part model baked with gameReady origin \"keep\": a multi-part .glb reads back as one copy "
           "of the shared "
           "vertices per part, and another origin moves every vertex; use `doc` or `knobs` for those.";
}

}  // namespace

void register_model_morph_generator(const std::string& name, ModelMorphGenerator generator) {
    Registry& r = registry();
    std::lock_guard<std::mutex> lock(r.mutex);
    r.generators[name] = std::move(generator);
}

std::vector<std::string> model_morph_generator_names() {
    Registry& r = registry();
    std::lock_guard<std::mutex> lock(r.mutex);
    std::vector<std::string> out;
    for (const auto& [k, v] : r.generators) out.push_back(k);
    return out;
}

std::vector<ModelMorphBudget> model_morph_budgets(std::size_t targets) {
    std::vector<ModelMorphBudget> out;
    for (render::GraphicsPreset p : {render::GraphicsPreset::Low, render::GraphicsPreset::Medium,
                                     render::GraphicsPreset::High, render::GraphicsPreset::Ultra}) {
        ModelMorphBudget b;
        b.preset = std::string(render::graphics_preset_name(p));
        b.maxActiveMorphTargets = render::graphics_preset_table(p).limits.maxActiveMorphTargets;
        b.fits = targets <= std::size_t(std::max(0, b.maxActiveMorphTargets));
        out.push_back(std::move(b));
    }
    return out;
}

Result<ModelMorphEvaluation> evaluate_model_morphs(const std::string& projectDir, const std::string& rel,
                                                   const ModelDoc& doc, const ModelBuild& base,
                                                   const ModelKnobValues& knobs, const Json* docJson) {
    ModelMorphEvaluation out;
    if (doc.morphs.empty()) return out;
    const std::size_t n = base.data.vertex_count();
    // the budget before anything is allocated: targets x vertices x (position, normal, tangent deltas), saturating, in 64 bits
    const std::uint64_t perTarget = std::uint64_t(n) * 36u;
    const std::uint64_t total =
        perTarget != 0 && doc.morphs.size() > UINT64_MAX / perTarget ? UINT64_MAX : perTarget * doc.morphs.size();
    if (total > kModelMorphMaxBytes)
        return make_error(
            rel + " /morphs: " + std::to_string(doc.morphs.size()) + " morph targets of a " + std::to_string(n) +
                "-vertex model would need about " + std::to_string(total >> 20) + " MiB of deltas, over the " +
                std::to_string(kModelMorphMaxBytes >> 20) + " MiB limit",
            "Remove targets (model.morph.remove) or morph a smaller model: split the face from the body.");
    std::optional<assets_detail::ProjectRootGuard> held;
    if (!assets_detail::tl_project_root_held) held.emplace(projectDir);

    Json json;
    if (docJson) {
        json = *docJson;
    } else {
        auto text = tooling_detail::read_file(assets_detail::project_file(projectDir, rel));
        auto parsed = text ? parse_json(*text, rel) : Result<Json>(make_error("cannot read '" + rel + "'"));
        if (!parsed.ok()) return make_error(rel + ": " + parsed.error().message, parsed.error().hint);
        json = std::move(*parsed);
    }
    const Context c{projectDir, rel, doc, base, knobs, json, model_project_eval_options(projectDir)};

    register_face_morph_generator();  // the `face` generator is the engine's own: always there
    std::vector<std::string> inputs;
    for (std::size_t i = 0; i < doc.morphs.size(); ++i) {
        const ModelMorph& m = doc.morphs[i];
        MeshMorphTarget target;
        if (m.kind == "generator") {
            const std::string name = m.from["generator"].get<std::string>();
            ModelMorphGenerator gen;
            {
                Registry& r = registry();
                std::lock_guard<std::mutex> lock(r.mutex);
                auto it = r.generators.find(name);
                if (it != r.generators.end()) gen = it->second;
            }
            if (!gen) {
                const std::vector<std::string> names = model_morph_generator_names();
                return morph_error(
                    rel, i, m, "there is no generator '" + name + "'",
                    names.empty()
                        ? "No generator is registered in this build; use another source (knobs, doc, mesh, ops)."
                        : did_you_mean(name, names) + " Generators: " + join(names, ", ") + ".");
            }
            auto made = gen({projectDir, doc, base, m.from, m.name});
            if (!made.ok()) return morph_error(rel, i, m, made.error().message, made.error().hint);
            target = std::move(*made);
        } else {
            auto source = source_build(c, i, m, inputs);
            if (!source.ok()) return source.error();
            // a `mesh` source is a finished file: its count is the one after the unwrap
            const bool cut = m.kind != "mesh";
            const std::size_t has = cut ? source_count(c, *source) : source->data.vertex_count();
            const std::size_t wants = cut ? model_count(c) : n;
            const Json* ops = m.kind == "ops" ? &m.from["ops"] : nullptr;
            if (has != wants || (!source->uvSplitRefused && source->data.vertex_count() != n)) {
                // the second case: only the vertex colours follow the `uv` section, and they can split vertices
                const bool after = has == wants;
                return morph_error(rel, i, m,
                                   "the source has " + std::to_string(after ? source->data.vertex_count() : has) +
                                       " vertices and the model " + std::to_string(after ? n : wants) +
                                       ": a morph target moves vertices, it cannot add or remove them",
                                   after ? "Before their `vertexColors` sections both have the same vertices: give the "
                                           "source the `vertexColors` of the model (`flat` and the coloured groups)."
                                         : topology_hint(c, m, ops));
            }
            if (source->uvSplitRefused)
                return morph_error(rel, i, m,
                                   "the source has the model's vertex count but its triangles are connected "
                                   "differently, or belong to other parts",
                                   topology_hint(c, m, ops));
            auto delta = compute_morph_delta(base.data, source->data);
            if (!delta.ok())
                return morph_error(rel, i, m, delta.error().message,
                                   (delta.error().hint.empty() ? std::string() : delta.error().hint + " ") +
                                       topology_hint(c, m, nullptr));
            target = std::move(*delta);
        }
        target.name = m.name;
        target.defaultWeight = m.defaultWeight;
        ModelMorphInfo info;
        info.name = m.name;
        info.kind = m.kind;
        info.defaultWeight = m.defaultWeight;
        double maxLen = 0;
        for (std::size_t v = 0; v + 2 < target.positions.size(); v += 3) {
            const double x = target.positions[v], y = target.positions[v + 1], z = target.positions[v + 2];
            if (x == 0 && y == 0 && z == 0) continue;
            ++info.movedVertices;
            maxLen = std::max(maxLen, std::sqrt(x * x + y * y + z * z));
        }
        info.maxDisplacement = std::round(maxLen * 1e4) / 1e4;
        info.movesNormals = !target.normals.empty();
        if (info.movedVertices == 0)
            return morph_error(
                rel, i, m, "the source is the same shape as the model: the target moves no vertex",
                "Change something that moves vertices (a knob value, an operation), or remove the morph.");
        out.morphs.targets.push_back(std::move(target));
        out.info.push_back(std::move(info));
    }
    std::sort(inputs.begin(), inputs.end());
    inputs.erase(std::unique(inputs.begin(), inputs.end()), inputs.end());
    out.inputs = std::move(inputs);
    if (auto v = validate_morphs(base.data, out.morphs); !v.ok())
        return make_error(rel + " /morphs: " + v.error().message, v.error().hint);
    return out;
}

}  // namespace fa
