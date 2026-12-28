// A node graph material evaluated on the CPU (fa/tooling/material_graph_eval.h). The GLSL the generator writes for each
// node is in material_graph_lib.cpp; what is computed here follows it, helper by helper. The graph is checked by
// parse_material first, then compiled into a flat list of steps over registers of four floats.
#include "fa/tooling/material_graph_eval.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <format>
#include <map>
#include <set>
#include <utility>

#include "assets_internal.h"
#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "fa/scene/model_texture.h"
#include "fa/tooling/material_graph.h"
#include "fa/tooling/project_fs.h"
#include "fa/tooling/shaders.h"
#include "util.h"

namespace fa {

namespace {

using Vec = std::array<float, 4>;

enum class Op : std::uint8_t {
    Const,
    Uv,
    VertexColor,
    Position,
    Normal,
    Texture,
    TextureNormal,
    Triplanar,
    Add,
    Sub,
    Mul,
    Div,
    Min,
    Max,
    Pow,
    Lerp,
    Clamp,
    Saturate,
    Smoothstep,
    Step,
    Abs,
    Fract,
    Sin,
    OneMinus,
    Dot,
    Length,
    Normalize,
    Split,
    Combine,
    ValueNoise,
    GradientNoise,
    Voronoi,
    Fbm,
    Dissolve,
    Flow,
    Fresnel,
};

// Every node type a fill evaluates. A type that is not here (and has no reason of its own in refusal()) is refused, so a
// node added to the library shows up in the test that walks it.
const std::map<std::string, Op, std::less<>>& ops() {
    static const std::map<std::string, Op, std::less<>> table = {
        {"const.float", Op::Const},
        {"const.vec2", Op::Const},
        {"const.vec3", Op::Const},
        {"const.vec4", Op::Const},
        {"const.color", Op::Const},
        {"param", Op::Const},
        {"uv", Op::Uv},
        {"vertex.color", Op::VertexColor},
        {"position.world", Op::Position},
        {"normal.world", Op::Normal},
        {"texture", Op::Texture},
        {"texture.normal", Op::TextureNormal},
        {"triplanar", Op::Triplanar},
        {"math.add", Op::Add},
        {"math.sub", Op::Sub},
        {"math.mul", Op::Mul},
        {"math.div", Op::Div},
        {"math.min", Op::Min},
        {"math.max", Op::Max},
        {"math.pow", Op::Pow},
        {"math.lerp", Op::Lerp},
        {"math.clamp", Op::Clamp},
        {"math.saturate", Op::Saturate},
        {"math.smoothstep", Op::Smoothstep},
        {"math.step", Op::Step},
        {"math.abs", Op::Abs},
        {"math.fract", Op::Fract},
        {"math.sin", Op::Sin},
        {"math.oneminus", Op::OneMinus},
        {"math.dot", Op::Dot},
        {"math.length", Op::Length},
        {"math.normalize", Op::Normalize},
        {"math.split", Op::Split},
        {"math.combine", Op::Combine},
        {"noise.value", Op::ValueNoise},
        {"noise.gradient", Op::GradientNoise},
        {"noise.voronoi", Op::Voronoi},
        {"noise.fbm", Op::Fbm},
        {"dissolve", Op::Dissolve},
        {"flow", Op::Flow},
        {"fresnel", Op::Fresnel},
    };
    return table;
}

// Why a node type can never be painted, "" when it can.
std::string refusal(const std::string& type) {
    if (type == "time") return "reads the game clock, and a painted texture does not change";
    if (type == "position.view") return "is measured from the camera, and a painted texture has none";
    if (type == "view.dir" || type == "parallax") return "depends on where the camera is, and a painted texture cannot";
    if (type.starts_with("sprite.")) return "reads a sprite, and a fill paints a mesh";
    if (type.starts_with("post.")) return "reads the picture of a post pass, and a fill paints a mesh";
    return {};
}

int node_cost(Op op) {
    switch (op) {
        case Op::Texture:
        case Op::ValueNoise: return 4;
        case Op::TextureNormal:
        case Op::GradientNoise: return 6;
        case Op::Triplanar:
        case Op::Voronoi: return 12;
        default: return 1;
    }
}

// A value an input reads: a register, or a constant when reg < 0. comps 1 widens to any size.
struct Source {
    int reg = -1;
    int comps = 1;
    Vec constant{};
};

struct Step {
    Op op = Op::Const;
    int out = 0;  // the register of the first output; the others follow it
    int outputs = 1;
    int width = 1;  // the size of the `gen` ports
    std::array<Source, 5> in;
    int texture = -1;
};

struct Picture {
    Image image;
    bool repeat = false;
    bool nearest = false;
};

// A node of a preview program: its step, the cost of one point of it and the nodes that feed it.
struct PreviewNode {
    int step = -1;          // in GraphEvalProgram::steps, -1: no picture
    std::string why;        // why it has none
    std::vector<int> from;  // indices into GraphEvalProgram::nodes
    int cost = 0;           // of its own step
    int reg = 0, comps = 1;
};

}  // namespace

struct GraphEvalProgram {
    std::vector<Step> steps;
    int registers = 0;
    std::vector<Picture> pictures;
    std::map<std::string, Source, std::less<>> outputs;  // albedo, alpha, emission, metallic, roughness
    std::vector<std::string> ignored;
    std::vector<std::string> files;
    // Of a GraphNodePreviews only.
    std::vector<PreviewNode> previewNodes;
    std::map<std::string, int, std::less<>> previewIndex;
};

namespace {

float fract(float v) { return v - std::floor(v); }
float finite_or_zero(float v) { return std::isfinite(v) ? v : 0.0f; }
float clamp01(float v) { return std::clamp(v, 0.0f, 1.0f); }
float mix(float a, float b, float t) { return a * (1.0f - t) + b * t; }

float smoothstep(float edge0, float edge1, float x) {
    if (edge0 == edge1) return x < edge0 ? 0.0f : 1.0f;
    const float t = clamp01((x - edge0) / (edge1 - edge0));
    return t * t * (3.0f - 2.0f * t);
}

// The helpers of material_graph_lib.cpp (gn_hash21, gn_hash22 and the noises over them).
float hash21(float x, float y) {
    float a = fract(x * 0.1031f), b = fract(y * 0.1031f), c = fract(x * 0.1031f);
    const float d = a * (b + 33.33f) + b * (c + 33.33f) + c * (a + 33.33f);
    a += d;
    b += d;
    c += d;
    return fract((a + b) * c);
}

std::array<float, 2> hash22(float x, float y) {
    float a = fract(x * 0.1031f), b = fract(y * 0.1030f), c = fract(x * 0.0973f);
    const float d = a * (b + 33.33f) + b * (c + 33.33f) + c * (a + 33.33f);
    a += d;
    b += d;
    c += d;
    return {fract((a + b) * c), fract((a + c) * b)};
}

float value_noise_2d(float x, float y) {
    const float cx = std::floor(x), cy = std::floor(y), fx = x - cx, fy = y - cy;
    const float ux = fx * fx * (3.0f - 2.0f * fx), uy = fy * fy * (3.0f - 2.0f * fy);
    const float a = hash21(cx, cy), b = hash21(cx + 1.0f, cy), d = hash21(cx, cy + 1.0f),
                e = hash21(cx + 1.0f, cy + 1.0f);
    return mix(mix(a, b, ux), mix(d, e, ux), uy);
}

float gradient_noise_2d(float x, float y) {
    const float cx = std::floor(x), cy = std::floor(y), fx = x - cx, fy = y - cy;
    const float ux = fx * fx * fx * (fx * (fx * 6.0f - 15.0f) + 10.0f);
    const float uy = fy * fy * fy * (fy * (fy * 6.0f - 15.0f) + 10.0f);
    const auto corner = [&](float ox, float oy) {
        const std::array<float, 2> h = hash22(cx + ox, cy + oy);
        return (h[0] * 2.0f - 1.0f) * (fx - ox) + (h[1] * 2.0f - 1.0f) * (fy - oy);
    };
    const float n =
        mix(mix(corner(0.0f, 0.0f), corner(1.0f, 0.0f), ux), mix(corner(0.0f, 1.0f), corner(1.0f, 1.0f), ux), uy);
    return clamp01(0.5f + 0.7071f * n);
}

std::array<float, 3> voronoi_2d(float x, float y) {
    const float cx = std::floor(x), cy = std::floor(y), fx = x - cx, fy = y - cy;
    float d1 = 8.0f, d2 = 8.0f, cell = 0.0f;
    for (int j = -1; j <= 1; ++j)
        for (int i = -1; i <= 1; ++i) {
            const float ox = float(i), oy = float(j);
            const std::array<float, 2> h = hash22(cx + ox, cy + oy);
            const float rx = ox + h[0] - fx, ry = oy + h[1] - fy;
            const float d = rx * rx + ry * ry;
            if (d < d1) {
                d2 = d1;
                d1 = d;
                cell = hash21(cx + ox + 17.0f, cy + oy + 17.0f);
            } else if (d < d2) {
                d2 = d;
            }
        }
    return {std::sqrt(d1), cell, std::sqrt(d2) - std::sqrt(d1)};
}

float fbm_2d(float x, float y, float octaves, float lacunarity, float gain) {
    float sum = 0.0f, amp = 0.5f, norm = 0.0f;
    const int count = int(std::clamp(octaves, 1.0f, 8.0f));
    for (int k = 0; k < count; ++k) {
        sum += amp * gradient_noise_2d(x, y);
        norm += amp;
        x = finite_or_zero(x * lacunarity + 17.3f);
        y = finite_or_zero(y * lacunarity + 9.1f);
        amp *= gain;
    }
    return norm != 0.0f ? sum / norm : 0.0f;
}

// Bilinear (or nearest) at level 0; (0, 0) is the top left.
Vec sample_picture(const Picture& p, float u, float v) {
    const int w = p.image.width, h = p.image.height;
    const auto reduce = [&](float t) {
        t = finite_or_zero(t);
        return p.repeat ? fract(t) : std::clamp(t, -1.0f, 2.0f);
    };
    const auto index = [&](int i, int n) { return p.repeat ? ((i % n) + n) % n : std::clamp(i, 0, n - 1); };
    const auto texel = [&](int x, int y) {
        const std::size_t at = (std::size_t(index(y, h)) * std::size_t(w) + std::size_t(index(x, w))) * 4;
        return Vec{float(p.image.rgba[at]) / 255.0f, float(p.image.rgba[at + 1]) / 255.0f,
                   float(p.image.rgba[at + 2]) / 255.0f, float(p.image.rgba[at + 3]) / 255.0f};
    };
    const float x = reduce(u) * float(w), y = reduce(v) * float(h);
    if (p.nearest) return texel(int(std::floor(x)), int(std::floor(y)));
    const float fx = x - 0.5f, fy = y - 0.5f;
    const int x0 = int(std::floor(fx)), y0 = int(std::floor(fy));
    const float tx = fx - float(x0), ty = fy - float(y0);
    const Vec a = texel(x0, y0), b = texel(x0 + 1, y0), c = texel(x0, y0 + 1), d = texel(x0 + 1, y0 + 1);
    Vec out{};
    for (std::size_t k = 0; k < 4; ++k) out[k] = mix(mix(a[k], b[k], tx), mix(c[k], d[k], tx), ty);
    return out;
}

Vec normalized3(const Vec& v) {
    const float len = std::sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]);
    return len > 0.0f && std::isfinite(len) ? Vec{v[0] / len, v[1] / len, v[2] / len, 0.0f} : Vec{};
}

// ---------------------------------------------------------------------------------------------------------------
// Compiling
// ---------------------------------------------------------------------------------------------------------------

struct NodeRef {
    const Json* json = nullptr;
    const GraphNodeType* type = nullptr;
    int index = 0;
    std::string id;
    std::vector<std::pair<int, int>> links;  // per input: {node, output} or {-1, 0}
    int reg = -1;
    std::vector<int> comps;  // per output
    int state = 0;           // 0 not visited, 1 in the order
};

struct Compiler {
    const std::string& material;
    const Json& graph;
    const MaterialDef& def;
    const std::map<std::string, Vec, std::less<>>& params;
    std::vector<NodeRef> nodes;
    std::vector<int> order;  // dependencies first
    int output = -1;
    bool preview = false;  // GraphNodePreviews: every node, at a fixed time and view

    Error fail_at(const NodeRef& n, const std::string& what, const std::string& hint) const {
        return make_error(
            std::format("{} /graph/nodes/{}: node \"{}\" ({}) {}.", material, n.index, n.id, n.type->type, what), hint);
    }

    void read() {
        std::map<std::string, int, std::less<>> byId;
        for (const Json& j : graph["nodes"]) {
            NodeRef n;
            n.json = &j;
            n.index = int(nodes.size());
            n.id = j.value("id", std::string());
            n.type = find_graph_node_type(j.value("type", std::string()), def.kind);
            if (!n.type) n.type = find_graph_node_type(j.value("type", std::string()));
            n.links.assign(n.type->inputs.size(), {-1, 0});
            if (n.type->type == kGraphOutputNode) output = n.index;
            byId[n.id] = n.index;
            nodes.push_back(std::move(n));
        }
        const auto links = graph.find("links");
        if (links == graph.end()) return;
        for (const Json& l : *links) {
            const auto end = [&](const char* key, bool isOutput) {
                const std::string text = l.value(key, std::string());
                const std::size_t dot = text.find('.');
                const int node = byId.at(text.substr(0, dot));
                const auto& ports =
                    isOutput ? nodes[std::size_t(node)].type->outputs : nodes[std::size_t(node)].type->inputs;
                int port = 0;
                while (port + 1 < int(ports.size()) && ports[std::size_t(port)].name != text.substr(dot + 1)) ++port;
                return std::pair<int, int>{node, port};
            };
            const auto from = end("from", true), to = end("to", false);
            nodes[std::size_t(to.first)].links[std::size_t(to.second)] = from;
        }
    }

    // The graph has no cycle (parse_material) and at most kGraphEvalMaxNodes nodes, so the recursion is bounded.
    void visit(int ni) {
        NodeRef& n = nodes[std::size_t(ni)];
        if (n.state) return;
        n.state = 1;
        for (const auto& [from, port] : n.links)
            if (from >= 0) visit(from);
        order.push_back(ni);
    }

    // The nodes that feed the fields of the output a fill keeps (and, for another kind of material, its colour).
    void find_used() {
        const NodeRef& out = nodes[std::size_t(output)];
        for (std::size_t p = 0; p < out.links.size(); ++p) {
            const std::string& name = out.type->inputs[p].name;
            if (name == "vertexOffset" || name == "normal" || name == "tangentNormal" || name == "occlusion") continue;
            if (out.links[p].first >= 0) visit(out.links[p].first);
        }
    }

    Result<void> check_nodes() const {
        for (int ni : order) {
            const NodeRef& n = nodes[std::size_t(ni)];
            if (const std::string why = refusal(n.type->type); !why.empty())
                return fail_at(n, why,
                               "A fill cannot paint it: take the node out of the path to the output, or feed "
                               "what it feeds with a constant, a noise or a texture.");
            if (!ops().contains(n.type->type))
                return fail_at(n, "cannot be painted by a fill", "Use other nodes on the way to the output.");
        }
        return {};
    }

    // The constant written in "inputs" for port `p`, or its default.
    static Source constant_of(const Json& v) {
        Source s;
        if (v.is_array()) {
            s.comps = int(std::min<std::size_t>(v.size(), 4));
            for (std::size_t k = 0; k < std::size_t(s.comps); ++k) s.constant[k] = finite_or_zero(v[k].get<float>());
        } else {
            s.constant[0] = finite_or_zero(v.get<float>());
        }
        return s;
    }

    // What input `p` of a node reads. Registers 0, 1 and 2 hold the point's uv, position and normal.
    Result<Source> input(const NodeRef& n, std::size_t p) const {
        const GraphPort& port = n.type->inputs[p];
        const auto [from, out] = n.links[p];
        if (from >= 0) {
            const NodeRef& s = nodes[std::size_t(from)];
            Source src;
            src.reg = s.reg + out;
            src.comps = s.comps[std::size_t(out)];
            return src;
        }
        if (const auto in = n.json->find("inputs"); in != n.json->end())
            if (const auto v = in->find(port.name); v != in->end()) return constant_of(*v);
        if (port.defaultValue.is_string()) {
            const std::string what = port.defaultValue.get<std::string>();
            Source src;
            if (what == "$uv" || (preview && what == "$screen_uv"))
                src.reg = 0, src.comps = 2;
            else if (what == "$world_pos")
                src.reg = 1, src.comps = 3;
            else if (what == "$world_normal")
                src.reg = 2, src.comps = 3;
            else if (preview) {
                src.comps = what == "$view_dir" ? 3 : what == "$time" ? 1 : 4;
                if (what == "$view_dir")
                    src.constant = {0.0f, 0.0f, 1.0f, 0.0f};
                else if (what == "$vertex_color")
                    src.reg = 3;
                else if (what != "$time")
                    src.constant = {1.0f, 1.0f, 1.0f, 1.0f};
            } else
                return fail_at(
                    n,
                    std::format("reads {} through its input \"{}\", which a painted texture does not have",
                                what == "$time" ? "the game clock" : "the camera", port.name),
                    std::format("Set \"inputs\": {{\"{}\": ...}} to a constant, or link a value into it.", port.name));
            return src;
        }
        return port.defaultValue.is_null() ? Source{} : constant_of(port.defaultValue);
    }

    // Appends the step of node `ni`, and returns what it costs per point.
    Result<int> compile_node(GraphEvalProgram& prog, int ni, const GraphEvaluator::ImageSource& images,
                             std::map<std::string, int, std::less<>>& pictureOf) {
        NodeRef& n = nodes[std::size_t(ni)];
        Step step;
        const auto op = ops().find(n.type->type);
        if (op == ops().end()) return fail_at(n, "cannot be computed on the CPU", "");
        step.op = op->second;
        std::vector<Source> in;
        for (std::size_t p = 0; p < n.type->inputs.size(); ++p) {
            auto src = input(n, p);
            if (!src.ok()) return src.error();
            in.push_back(*src);
            if (n.type->inputs[p].type == "gen") step.width = std::max(step.width, src->comps);
        }
        for (std::size_t p = 0; p < in.size() && p < step.in.size(); ++p) step.in[p] = in[p];
        for (const GraphPort& out : n.type->outputs) {
            int comps = out.type == "float" ? 1 : out.type == "vec2" ? 2 : out.type == "vec3" ? 3 : 4;
            if (out.type == "gen") comps = step.width;
            n.comps.push_back(comps);
        }
        if (n.type->ref == "param") {
            const std::string name = n.json->value("param", std::string());
            Source value;
            const auto it = params.find(name);
            if (it == params.end())
                return fail_at(n, "reads the param \"" + name + "\", which the material does not have", "");
            value.constant = it->second;
            for (const MaterialParam& p : def.params)
                if (p.name == name) value.comps = p.type == "color" ? 4 : p.components();
            n.comps[0] = value.comps;
            step.in[0] = value;
        }
        if (n.type->ref == "texture") {
            const std::string name = n.json->value("texture", std::string());
            auto found = pictureOf.find(name);
            if (found == pictureOf.end()) {
                const MaterialTexture* tex = nullptr;
                for (const MaterialTexture& t : def.textures)
                    if (t.name == name) tex = &t;
                if (!tex || tex->defaultPath.empty())
                    return fail_at(n, "reads the texture \"" + name + "\", which has no \"default\" file",
                                   "A fill reads the material's own pictures: set textures." + name +
                                       ".default to a png of the project.");
                auto image = images(tex->defaultPath);
                if (!image.ok() || image->empty())
                    return fail_at(n,
                                   "reads the texture \"" + tex->defaultPath + "\", which cannot be read" +
                                       (image.ok() ? std::string() : ": " + image.error().message),
                                   "Put the file back, or set textures." + name + ".default to another picture.");
                Picture picture;
                picture.image = std::move(*image);
                picture.repeat = tex->sampler.ends_with("Repeat");
                picture.nearest = tex->sampler.starts_with("nearest");
                found = pictureOf.emplace(name, int(prog.pictures.size())).first;
                prog.pictures.push_back(std::move(picture));
                prog.files.push_back(tex->defaultPath);
            }
            step.texture = found->second;
        }
        int cost = node_cost(step.op);
        if (step.op == Op::Fbm) {
            const Source& octaves = step.in[2];
            const float count = octaves.reg < 0 ? std::clamp(octaves.constant[0], 1.0f, 8.0f) : 8.0f;
            cost = 5 * int(count);
        }
        n.reg = step.out = prog.registers;
        step.outputs = int(n.type->outputs.size());
        prog.registers += step.outputs;
        prog.steps.push_back(step);
        return cost;
    }

    Result<void> compile(GraphEvalProgram& prog, const GraphEvaluator::ImageSource& images) {
        prog.registers = 4;  // 0..3: uv, position, normal, vertex colour
        std::map<std::string, int, std::less<>> pictureOf;
        std::int64_t cost = 0;
        for (int ni : order) {
            const Result<int> one = compile_node(prog, ni, images, pictureOf);
            if (!one.ok()) return one.error();
            cost += *one;
        }
        if (cost > kGraphEvalMaxCost)
            return make_error(std::format("{}: the graph costs {} per point, more than the {} a fill paints.", material,
                                          cost, kGraphEvalMaxCost),
                              "Use fewer noise, voronoi, triplanar and texture nodes, or fewer fbm octaves; a picture "
                              "of the costly part (image documents) read with a `texture` node costs 4.");
        const NodeRef& out = nodes[std::size_t(output)];
        for (std::size_t p = 0; p < out.type->inputs.size(); ++p) {
            const std::string& name = out.type->inputs[p].name;
            const auto in = out.json->find("inputs");
            const bool set = out.links[p].first >= 0 || (in != out.json->end() && in->contains(name));
            if (!set) continue;
            if (name == "vertexOffset" || name == "normal" || name == "tangentNormal" || name == "occlusion") {
                prog.ignored.push_back(name);
                continue;
            }
            auto src = input(out, p);
            if (!src.ok()) return src.error();
            prog.outputs[name] = *src;
        }
        return {};
    }
};

// The values of the material's params: the defaults, with `given` over them.
Result<std::map<std::string, Vec, std::less<>>> param_values(const std::string& material, const MaterialDef& def,
                                                             const Json& given) {
    std::map<std::string, Vec, std::less<>> out;
    std::vector<std::string> names;
    const auto read = [](const MaterialParam& p, const Json& v, Vec& value) {
        const std::size_t n = std::size_t(p.components());
        if (p.type == "color") {
            const auto c = model_parse_color(v);
            if (!c) return false;
            value = {c->x, c->y, c->z, c->w};
            return true;
        }
        if (n == 1) {
            if (!v.is_number() || !std::isfinite(v.get<double>())) return false;
            value[0] = finite_or_zero(float(v.get<double>()));
            return true;
        }
        if (!v.is_array() || v.size() != n) return false;
        for (std::size_t k = 0; k < n; ++k) {
            if (!v[k].is_number() || !std::isfinite(v[k].get<double>())) return false;
            value[k] = finite_or_zero(float(v[k].get<double>()));
        }
        return true;
    };
    for (const MaterialParam& p : def.params) {
        names.push_back(p.name);
        Vec value{};
        read(p, p.defaultValue, value);
        out[p.name] = value;
    }
    if (given.is_null()) return out;
    for (const auto& [name, v] : given.items()) {
        const MaterialParam* param = nullptr;
        for (const MaterialParam& p : def.params)
            if (p.name == name) param = &p;
        if (!param)
            return make_error(std::format("{} has no param \"{}\".", material, name),
                              names.empty() ? std::string("The material declares no params: remove `params`.")
                                            : did_you_mean(name, names) + " Its params: " + join(names, ", ") + ".");
        Vec value{};
        const bool ok = read(*param, v, value);
        bool inRange = true;
        if (ok && param->type != "color")
            for (std::size_t k = 0; k < std::size_t(param->components()); ++k)
                inRange = inRange && !(param->min && double(value[k]) < *param->min - 1e-6) &&
                          !(param->max && double(value[k]) > *param->max + 1e-6);
        if (!ok || !inRange)
            return make_error(
                std::format("{}: the param \"{}\" ({}) cannot be {}.", material, name, param->type, v.dump()),
                !ok ? std::string("Write a number for a float, [x, y] and the like for a vector, [r, g, b] or "
                                  "\"#rrggbb\" for a color.")
                    : std::format("Keep it inside the param's range ({} to {}).",
                                  param->min ? std::format("{}", *param->min) : std::string("any"),
                                  param->max ? std::format("{}", *param->max) : std::string("any")));
        out[name] = value;
    }
    return out;
}

Vec read_source(const Vec* r, const Source& s) {
    const Vec& v = s.reg < 0 ? s.constant : r[s.reg];
    return s.comps == 1 ? Vec{v[0], v[0], v[0], v[0]} : v;
}

// The registers 0 to 3: what a point is given.
void set_point(Vec* r, const GraphPoint& point) {
    r[0] = {finite_or_zero(point.uv.x), finite_or_zero(point.uv.y), 0.0f, 0.0f};
    r[1] = {finite_or_zero(point.position.x), finite_or_zero(point.position.y), finite_or_zero(point.position.z), 0.0f};
    r[2] = {finite_or_zero(point.normal.x), finite_or_zero(point.normal.y), finite_or_zero(point.normal.z), 0.0f};
    r[3] = {finite_or_zero(point.vertexColor.x), finite_or_zero(point.vertexColor.y),
            finite_or_zero(point.vertexColor.z), finite_or_zero(point.vertexColor.w)};
}

void run_step(const GraphEvalProgram& prog, const Step& s, Vec* r) {
    const auto get = [r](const Source& source) { return read_source(r, source); };
    std::array<Vec, 6> out{};
    const Vec a = get(s.in[0]), b = get(s.in[1]), c = get(s.in[2]), d = get(s.in[3]), e = get(s.in[4]);
    const auto each = [&](auto fn) {
        for (std::size_t k = 0; k < 4; ++k) out[0][k] = fn(a[k], b[k], c[k]);
    };
    switch (s.op) {
        case Op::Const:
            out[0] = a;
            out[1] = a;  // const.color: rgb
            break;
        case Op::Uv: each([](float uv, float tiling, float offset) { return uv * tiling + offset; }); break;
        case Op::VertexColor:
            out[0] = r[3];
            out[1] = r[3];
            out[2][0] = r[3][3];
            break;
        case Op::Position: out[0] = r[1]; break;
        case Op::Normal: out[0] = r[2]; break;
        case Op::Texture: {
            const Vec t = sample_picture(prog.pictures[std::size_t(s.texture)], a[0], a[1]);
            out[0] = t;
            out[1] = t;
            for (std::size_t k = 0; k < 4; ++k) out[2 + k][0] = t[k];
            break;
        }
        case Op::TextureNormal: {
            const Vec t = sample_picture(prog.pictures[std::size_t(s.texture)], a[0], a[1]);
            const float strength = b[0];
            out[0] = normalized3({(t[0] * 2.0f - 1.0f) * strength, (t[1] * 2.0f - 1.0f) * strength,
                                  std::max(t[2] * 2.0f - 1.0f, 0.0001f), 0.0f});
            break;
        }
        case Op::Triplanar: {
            const Picture& picture = prog.pictures[std::size_t(s.texture)];
            const Vec &position = a, &normal = b;
            const float scale = c[0], sharpness = std::max(d[0], 0.0001f);
            Vec w{};
            for (std::size_t k = 0; k < 3; ++k) w[k] = det::pow(std::fabs(normal[k]), sharpness);
            const float sum = w[0] + w[1] + w[2] + 0.00001f;
            const Vec x = sample_picture(picture, position[2] * scale, position[1] * scale);
            const Vec y = sample_picture(picture, position[0] * scale, position[2] * scale);
            const Vec z = sample_picture(picture, position[0] * scale, position[1] * scale);
            for (std::size_t k = 0; k < 4; ++k) out[0][k] = (x[k] * w[0] + y[k] * w[1] + z[k] * w[2]) / sum;
            out[1] = out[0];
            break;
        }
        case Op::Add: each([](float x, float y, float) { return x + y; }); break;
        case Op::Sub: each([](float x, float y, float) { return x - y; }); break;
        case Op::Mul: each([](float x, float y, float) { return x * y; }); break;
        case Op::Div: each([](float x, float y, float) { return x / y; }); break;
        case Op::Min: each([](float x, float y, float) { return std::min(x, y); }); break;
        case Op::Max: each([](float x, float y, float) { return std::max(x, y); }); break;
        case Op::Pow:
            // GLSL leaves a base below 0 undefined; it gives 0 here
            each([](float x, float y, float) { return x < 0.0f ? 0.0f : det::pow(x, y); });
            break;
        case Op::Lerp: each([](float x, float y, float t) { return mix(x, y, t); }); break;
        case Op::Clamp: each([](float x, float lo, float hi) { return std::min(std::max(x, lo), hi); }); break;
        case Op::Saturate: each([](float x, float, float) { return clamp01(x); }); break;
        case Op::Smoothstep: each([](float e0, float e1, float x) { return smoothstep(e0, e1, x); }); break;
        case Op::Step: each([](float edge, float x, float) { return x < edge ? 0.0f : 1.0f; }); break;
        case Op::Abs: each([](float x, float, float) { return std::fabs(x); }); break;
        case Op::Fract: each([](float x, float, float) { return finite_or_zero(fract(x)); }); break;
        case Op::Sin: each([](float x, float, float) { return std::fabs(x) < 1.0e6f ? det::sin(x) : 0.0f; }); break;
        case Op::OneMinus: each([](float x, float, float) { return 1.0f - x; }); break;
        case Op::Dot: {
            float sum = 0.0f;
            for (std::size_t k = 0; k < std::size_t(s.width); ++k) sum += a[k] * b[k];
            out[0][0] = sum;
            break;
        }
        case Op::Length: {
            float sum = 0.0f;
            for (std::size_t k = 0; k < std::size_t(s.width); ++k) sum += a[k] * a[k];
            out[0][0] = std::sqrt(sum);
            break;
        }
        case Op::Normalize: {
            float sum = 0.0f;
            for (std::size_t k = 0; k < std::size_t(s.width); ++k) sum += a[k] * a[k];
            const float len = std::sqrt(sum);
            for (std::size_t k = 0; k < std::size_t(s.width); ++k) out[0][k] = len > 0.0f ? a[k] / len : 0.0f;
            break;
        }
        case Op::Split:
            for (std::size_t k = 0; k < std::size_t(s.width); ++k) out[k][0] = a[k];
            break;
        case Op::Combine:
            out[0] = {a[0], b[0], 0.0f, 0.0f};
            out[1] = {a[0], b[0], c[0], 0.0f};
            out[2] = {a[0], b[0], c[0], d[0]};
            break;
        case Op::ValueNoise:
            out[0][0] = value_noise_2d(finite_or_zero(a[0] * b[0]), finite_or_zero(a[1] * b[0]));
            break;
        case Op::GradientNoise:
            out[0][0] = gradient_noise_2d(finite_or_zero(a[0] * b[0]), finite_or_zero(a[1] * b[0]));
            break;
        case Op::Voronoi: {
            const std::array<float, 3> v = voronoi_2d(finite_or_zero(a[0] * b[0]), finite_or_zero(a[1] * b[0]));
            for (std::size_t k = 0; k < 3; ++k) out[k][0] = v[k];
            break;
        }
        case Op::Fbm:
            out[0][0] = fbm_2d(finite_or_zero(a[0] * b[0]), finite_or_zero(a[1] * b[0]), c[0], d[0], e[0]);
            break;
        case Op::Dissolve: {
            const float noise = a[0], threshold = b[0], width = c[0];
            const float over = noise - threshold;
            const float kept = noise < threshold ? 0.0f : 1.0f;
            const float edge =
                threshold < 0.0001f || over < 0.0f ? 0.0f : 1.0f - smoothstep(0.0f, std::max(width, 0.0001f), over);
            out[0][0] = kept;
            out[1][0] = edge;
            for (std::size_t k = 0; k < 3; ++k) out[2][k] = d[k] * edge;
            break;
        }
        case Op::Flow: {
            const float phase = e[0] * d[0];
            const float first = finite_or_zero(fract(phase)), second = finite_or_zero(fract(phase + 0.5f));
            for (std::size_t k = 0; k < 2; ++k) {
                out[0][k] = a[k] - b[k] * c[0] * first;
                out[1][k] = a[k] - b[k] * c[0] * second;
            }
            out[2][0] = std::fabs(2.0f * first - 1.0f);
            break;
        }
        case Op::Fresnel: {
            const Vec n = normalized3(a), v = normalized3(b);
            const float facing = clamp01(n[0] * v[0] + n[1] * v[1] + n[2] * v[2]);
            out[0][0] = det::pow(1.0f - facing, std::max(c[0], 0.0001f));
            break;
        }
    }
    for (std::size_t k = 0; k < std::size_t(s.outputs); ++k)
        for (std::size_t j = 0; j < 4; ++j) r[std::size_t(s.out) + k][j] = finite_or_zero(out[k][j]);
}

}  // namespace

Result<GraphEvaluator> GraphEvaluator::load(const std::string& projectDir, const std::string& material,
                                            const Json& params, const ImageSource& images) {
    const auto normal = fs::normalize_checked(material);
    if (!normal.ok() || normal->empty())
        return make_error("\"" + material + "\" is not a path inside the project.",
                          "Name a material file such as \"materials/rust.material.json\".");
    const auto text = tooling_detail::read_file(assets_detail::project_file(projectDir, *normal));
    if (!text) {
        const std::vector<std::string> all = find_material_files(projectDir);
        return make_error("The material '" + material + "' is not in the project.",
                          all.empty() ? std::string("Make one with a \"graph\" (docs/SHADERS.md, \"Node graphs\").")
                                      : did_you_mean(material, all) + " Materials: " + join(all, ", ") + ".");
    }
    const auto doc = parse_json(*text, *normal);
    if (!doc.ok() || !doc->is_object())
        return make_error(*normal + ": " + (doc.ok() ? std::string("not an object") : doc.error().message),
                          "Fix the JSON of the material.");
    const auto graph = doc->find("graph");
    if (graph == doc->end() || !graph->is_object())
        return make_error(*normal + " has no node graph, and a fill paints a graph.",
                          "Add a \"graph\" to the material (docs/SHADERS.md, \"Node graphs\"), or project its picture "
                          "with the model material's `texture` instead.");
    const auto count = [&](const char* key) {
        const auto it = graph->find(key);
        return it != graph->end() && it->is_array() ? it->size() : std::size_t(0);
    };
    if (count("nodes") > kGraphEvalMaxNodes || count("links") > kGraphEvalMaxLinks)
        return make_error(std::format("{}: the graph has {} nodes and {} links; a fill reads at most {} and {}.",
                                      *normal, count("nodes"), count("links"), kGraphEvalMaxNodes, kGraphEvalMaxLinks),
                          "Paint a smaller graph, or bake a part of it into a picture first.");
    const MaterialParse parsed = parse_material(*doc, projectDir, *normal);
    for (const MaterialIssue& e : parsed.errors) {
        // the generated shader does not matter here: what is painted is the graph
        if (e.pointer == "/shader" || e.pointer == "/graphHash") continue;
        return make_error(std::format("{} {}: {}", *normal, e.pointer, e.message), e.hint);
    }

    auto values = param_values(*normal, parsed.material, params);
    if (!values.ok()) return values.error();
    Compiler c{*normal, *graph, parsed.material, *values, {}, {}, -1};
    c.read();
    c.find_used();
    if (auto ok = c.check_nodes(); !ok.ok()) return ok.error();
    if (parsed.material.kind != "mesh")
        return make_error(*normal + " is a material of kind \"" + parsed.material.kind +
                              "\", and a fill paints a mesh: it takes kind \"mesh\".",
                          "Make a mesh material with the same nodes.");
    auto program = std::make_shared<GraphEvalProgram>();
    program->files.push_back(*normal);
    if (auto ok = c.compile(*program, images); !ok.ok()) return ok.error();
    GraphEvaluator out;
    out.program_ = std::move(program);
    return out;
}

Result<GraphNodePreviews> GraphNodePreviews::load(const std::string& projectDir, const std::string& material,
                                                  const Json& document, const GraphEvaluator::ImageSource& images) {
    const bool object = document.is_object();
    const auto graph = object ? document.find("graph") : document.end();
    if (!object || graph == document.end() || !graph->is_object())
        return make_error(material + " has no node graph.", "Add a \"graph\" to the material.");
    const auto nodes = graph->find("nodes");
    if (nodes == graph->end() || !nodes->is_array() || nodes->size() > kGraphPreviewMaxNodes)
        return make_error(
            std::format("{}: node previews need a graph of at most {} nodes.", material, kGraphPreviewMaxNodes),
            "Split the graph.");
    const MaterialParse parsed = parse_material(document, projectDir, material);
    for (const MaterialIssue& e : parsed.errors) {
        if (e.pointer == "/shader" || e.pointer == "/graphHash") continue;
        return make_error(std::format("{} {}: {}", material, e.pointer, e.message), e.hint);
    }
    auto values = param_values(material, parsed.material, Json());
    if (!values.ok()) return values.error();
    Compiler c{material, *graph, parsed.material, *values, {}, {}, -1};
    c.preview = true;
    c.read();
    for (int ni = 0; ni < int(c.nodes.size()); ++ni) c.visit(ni);
    auto program = std::make_shared<GraphEvalProgram>();
    program->registers = 4;
    program->previewNodes.resize(c.nodes.size());
    std::map<std::string, int, std::less<>> pictureOf;
    for (const int ni : c.order) {
        NodeRef& n = c.nodes[std::size_t(ni)];
        PreviewNode& node = program->previewNodes[std::size_t(ni)];
        for (const auto& [from, port] : n.links) {
            if (from < 0) continue;
            node.from.push_back(from);
            if (program->previewNodes[std::size_t(from)].step < 0 && node.why.empty())
                node.why = "Fed by \"" + c.nodes[std::size_t(from)].id + "\", which has no picture.";
        }
        if (n.type->type == kGraphOutputNode) node.why = "The material's own preview shows the output.";
        if (node.why.empty()) {
            if (const std::string why = refusal(n.type->type); !why.empty())
                node.why = n.type->type == "time" ? std::string("Changes with time.") : "No picture: it " + why + ".";
        }
        if (node.why.empty() && n.type->outputs.empty()) node.why = "It has no output.";
        if (!node.why.empty()) continue;
        const Result<int> cost = c.compile_node(*program, ni, images, pictureOf);
        if (!cost.ok()) {
            node.why = cost.error().message;
            continue;
        }
        node.step = int(program->steps.size()) - 1;
        node.cost = *cost;
        node.reg = n.reg;
        node.comps = n.comps.empty() ? 1 : n.comps.front();
    }
    for (int ni = 0; ni < int(c.nodes.size()); ++ni) program->previewIndex[c.nodes[std::size_t(ni)].id] = ni;
    GraphNodePreviews out;
    out.program_ = std::move(program);
    return out;
}

namespace {

// The steps node `node` needs, in the order they run, and what one point of them costs.
std::vector<int> cone_of(const GraphEvalProgram& prog, int node, std::int64_t& cost) {
    std::vector<char> seen(prog.previewNodes.size(), 0);
    std::vector<int> open{node}, steps;
    seen[std::size_t(node)] = 1;
    cost = 0;
    while (!open.empty()) {
        const PreviewNode& n = prog.previewNodes[std::size_t(open.back())];
        open.pop_back();
        steps.push_back(n.step);
        cost += n.cost;
        for (const int from : n.from)
            if (!seen[std::size_t(from)]) {
                seen[std::size_t(from)] = 1;
                open.push_back(from);
            }
    }
    std::ranges::sort(steps);
    return steps;
}

}  // namespace

std::string GraphNodePreviews::why_not(std::string_view node) const {
    if (!program_) return "No picture.";
    const auto it = program_->previewIndex.find(node);
    if (it == program_->previewIndex.end()) return "No such node.";
    const PreviewNode& n = program_->previewNodes[std::size_t(it->second)];
    if (n.step < 0) return n.why.empty() ? std::string("No picture.") : n.why;
    std::int64_t cost = 0;
    cone_of(*program_, it->second, cost);
    if (cost > kGraphPreviewMaxCost) return "Too much feeds it for a picture.";
    return {};
}

Image GraphNodePreviews::render(std::string_view node, int side) const {
    if (side < 1 || side > 256 || !program_) return {};
    const auto it = program_->previewIndex.find(node);
    if (it == program_->previewIndex.end()) return {};
    const GraphEvalProgram& prog = *program_;
    const PreviewNode& n = prog.previewNodes[std::size_t(it->second)];
    if (n.step < 0) return {};
    std::int64_t cost = 0;
    const std::vector<int> steps = cone_of(prog, it->second, cost);
    if (cost > kGraphPreviewMaxCost) return {};
    Image out;
    out.width = out.height = side;
    out.rgba.resize(std::size_t(side) * std::size_t(side) * 4);
    std::vector<Vec> registers(std::size_t(prog.registers));
    Vec* const r = registers.data();
    const auto byte = [](float c) { return std::uint8_t(std::lround(clamp01(finite_or_zero(c)) * 255.0f)); };
    std::size_t at = 0;
    for (int y = 0; y < side; ++y)
        for (int x = 0; x < side; ++x) {
            GraphPoint point;
            point.uv = {(float(x) + 0.5f) / float(side), (float(y) + 0.5f) / float(side)};
            const float nx = point.uv.x * 2.0f - 1.0f, ny = 1.0f - point.uv.y * 2.0f;
            point.position = {nx * 0.5f, ny * 0.5f, 0.0f};
            const float nz = std::sqrt(std::max(0.05f, 1.0f - nx * nx - ny * ny));
            const float length = std::sqrt(nx * nx + ny * ny + nz * nz);
            point.normal = {nx / length, ny / length, nz / length};
            set_point(r, point);
            for (const int step : steps) run_step(prog, prog.steps[std::size_t(step)], r);
            const Vec v = r[n.reg];
            out.rgba[at++] = byte(v[0]);
            out.rgba[at++] = byte(n.comps == 1 ? v[0] : v[1]);
            out.rgba[at++] = byte(n.comps == 1 ? v[0] : n.comps == 2 ? 0.0f : v[2]);
            out.rgba[at++] = 255;
        }
    return out;
}

bool GraphEvaluator::sets(std::string_view output) const { return program_->outputs.contains(output); }
const std::vector<std::string>& GraphEvaluator::ignored() const { return program_->ignored; }
const std::vector<std::string>& GraphEvaluator::files() const { return program_->files; }

GraphSample GraphEvaluator::sample(const GraphPoint& point) const {
    const GraphEvalProgram& prog = *program_;
    thread_local std::vector<Vec> registers;
    registers.resize(std::size_t(prog.registers));
    Vec* const r = registers.data();
    set_point(r, point);
    for (const Step& s : prog.steps) run_step(prog, s, r);
    const auto get = [r](const Source& s) { return read_source(r, s); };
    GraphSample result;
    const auto value = [&](std::string_view name, Vec& v) {
        const auto it = prog.outputs.find(name);
        if (it == prog.outputs.end()) return false;
        v = get(it->second);
        for (float& x : v) x = finite_or_zero(x);
        return true;
    };
    Vec v{};
    if (value("albedo", v)) result.albedo = {v[0], v[1], v[2]};
    if (value("alpha", v)) result.alpha = v[0];
    if (value("emission", v)) result.emission = {v[0], v[1], v[2]};
    if (value("metallic", v)) result.metallic = v[0];
    if (value("roughness", v)) result.roughness = v[0];
    return result;
}

}  // namespace fa
