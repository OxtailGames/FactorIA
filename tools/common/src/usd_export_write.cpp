// The Document of scene.export_usd (usd_export.h) as .usda text. Numbers are written with the fewest digits that read
// back to the same value, so the same document gives the same bytes.
#include <cmath>
#include <format>
#include <initializer_list>
#include <set>

#include "fa/core/det_math.h"
#include "usd_export.h"

namespace fa::usdx {
namespace {

std::string num(float v) {
    if (!std::isfinite(v) || v == 0) return "0";
    return std::format("{}", v);
}
std::string num(double v) {
    if (!std::isfinite(v) || v == 0) return "0";
    return std::format("{}", v);
}
std::string num(std::uint32_t v) { return std::to_string(v); }

std::string quoted(const std::string& s) {
    std::string out = "\"";
    for (const char c : s) {
        if (c == '"' || c == '\\') {
            out += '\\';
            out += c;
        } else if (c == '\n') {
            out += "\\n";
        } else if (static_cast<unsigned char>(c) < 0x20) {
            out += ' ';
        } else {
            out += c;
        }
    }
    return out + "\"";
}

struct Writer {
    const Document& doc;
    const std::string& textures;
    std::string out;
    int depth = 0;

    void line(const std::string& text) {
        out.append(std::size_t(depth) * 4, ' ');
        out += text;
        out += '\n';
    }
    // `def <type> "<name>"` with its metadata, then the opening brace.
    void open(const std::string& type, const std::string& name, const std::vector<std::string>& metadata = {}) {
        const std::string head = "def " + type + " " + quoted(name);
        if (metadata.empty()) {
            line(head);
        } else {
            line(head + " (");
            ++depth;
            for (const std::string& m : metadata) line(m);
            --depth;
            line(")");
        }
        line("{");
        ++depth;
    }
    void close() {
        --depth;
        line("}");
    }

    static std::string vec(const float* v, int width) {
        if (width == 1) return num(v[0]);
        std::string s = "(";
        for (int i = 0; i < width; ++i) s += (i ? ", " : "") + num(v[i]);
        return s + ")";
    }
    static std::string vec(Vec3 v) { return "(" + num(v.x) + ", " + num(v.y) + ", " + num(v.z) + ")"; }
    static std::string quat(Quat q) {
        return "(" + num(q.w) + ", " + num(q.x) + ", " + num(q.y) + ", " + num(q.z) + ")";
    }
    static std::string matrix(const Mat4& m) {
        std::string s = "(";
        for (int row = 0; row < 4; ++row) s += (row ? ", " : "") + vec(m.m + row * 4, 4);
        return s + ")";
    }

    // `<head> = [a, b, ...]`, with an optional interpolation / elementSize block.
    template <class Item>
    void array(const std::string& head, std::size_t count, Item item,
               std::initializer_list<const char*> metadata = {}) {
        out.append(std::size_t(depth) * 4, ' ');
        out += head;
        out += " = [";
        for (std::size_t i = 0; i < count; ++i) {
            if (i) out += ", ";
            out += item(i);
        }
        out += ']';
        if (metadata.size() == 0) {
            out += '\n';
            return;
        }
        out += " (\n";
        ++depth;
        for (const char* m : metadata) line(m);
        --depth;
        line(")");
    }
    void floats(const std::string& head, const std::vector<float>& v, int width,
                std::initializer_list<const char*> metadata = {}) {
        array(
            head, v.size() / std::size_t(width),
            [&](std::size_t i) { return vec(v.data() + i * std::size_t(width), width); }, metadata);
    }
    void tokens(const std::string& head, const std::vector<std::string>& v) {
        array(head, v.size(), [&](std::size_t i) { return quoted(v[i]); });
    }

    // `<head>.timeSamples = { code: value, ... }`
    template <class Item>
    void samples(const std::string& head, const std::vector<double>& times, Item item) {
        line(head + ".timeSamples = {");
        ++depth;
        for (std::size_t i = 0; i < times.size(); ++i) line(num(times[i]) + ": " + item(i) + ",");
        --depth;
        line("}");
    }

    std::string material_path(int index) const {
        return "</" + doc.root + "/_Materials/" + doc.materials[std::size_t(index)].name + ">";
    }

    // ---- materials ---------------------------------------------------------------------------------------------

    void texture(const std::string& name, int image, const char* space, const std::array<float, 4>& scale,
                 const std::array<float, 4>& bias, const std::string& st, const char* outputs) {
        open("Shader", name);
        line("uniform token info:id = \"UsdUVTexture\"");
        line("asset inputs:file = @" + textures + doc.images[std::size_t(image)].file + "@");
        line(std::string("token inputs:sourceColorSpace = \"") + space + "\"");
        line("float2 inputs:st.connect = " + st);
        line("token inputs:wrapS = \"repeat\"");
        line("token inputs:wrapT = \"repeat\"");
        line("float4 inputs:scale = " + vec(scale.data(), 4));
        line("float4 inputs:bias = " + vec(bias.data(), 4));
        for (const char* o = outputs; *o; ++o) {
            if (*o == 'c')
                line("float3 outputs:rgb");
            else
                line(std::string("float outputs:") + *o);
        }
        close();
    }

    void material(const Material& m) {
        const std::string base = "</" + doc.root + "/_Materials/" + m.name + "/";
        auto from = [&](const char* shader, const char* output) { return base + shader + ".outputs:" + output + ">"; };
        open("Material", m.name);
        line("token outputs:surface.connect = " + from("surface", "surface"));
        const bool textured =
            m.base >= 0 || m.metalRough >= 0 || m.normal >= 0 || m.occlusion >= 0 || m.emissiveMap >= 0;
        const bool scaled = m.uvScale[0] != 1 || m.uvScale[1] != 1;

        open("Shader", "surface");
        line("uniform token info:id = \"UsdPreviewSurface\"");
        if (m.base >= 0)
            line("color3f inputs:diffuseColor.connect = " + from("baseTexture", "rgb"));
        else
            line("color3f inputs:diffuseColor = " + vec(m.baseColor.data(), 3));
        if (m.alphaMode != 0) {
            if (m.base >= 0)
                line("float inputs:opacity.connect = " + from("baseTexture", "a"));
            else
                line("float inputs:opacity = " + num(m.baseColor[3]));
        }
        if (m.alphaMode == 1) line("float inputs:opacityThreshold = " + num(m.alphaCutoff));
        if (m.metalRough >= 0) {
            line("float inputs:metallic.connect = " + from("metalRoughTexture", "b"));
            line("float inputs:roughness.connect = " + from("metalRoughTexture", "g"));
        } else {
            line("float inputs:metallic = " + num(m.metallic));
            line("float inputs:roughness = " + num(m.roughness));
        }
        const bool sharedOcclusion = m.occlusion >= 0 && m.occlusion == m.metalRough;
        if (m.occlusion >= 0)
            line("float inputs:occlusion.connect = " +
                 from(sharedOcclusion ? "metalRoughTexture" : "occlusionTexture", "r"));
        if (m.normal >= 0) line("normal3f inputs:normal.connect = " + from("normalTexture", "rgb"));
        if (m.emissiveMap >= 0)
            line("color3f inputs:emissiveColor.connect = " + from("emissiveTexture", "rgb"));
        else if (m.emissive[0] != 0 || m.emissive[1] != 0 || m.emissive[2] != 0)
            line("color3f inputs:emissiveColor = " + vec(m.emissive.data(), 3));
        if (m.clearcoat > 0) {
            line("float inputs:clearcoat = " + num(m.clearcoat));
            line("float inputs:clearcoatRoughness = " + num(m.clearcoatRoughness));
        }
        if (m.ior != 1.5f) line("float inputs:ior = " + num(m.ior));
        line("token outputs:surface");
        close();

        if (textured) {
            open("Shader", "uv");
            line("uniform token info:id = \"UsdPrimvarReader_float2\"");
            line("string inputs:varname = \"st\"");
            line("float2 outputs:result");
            close();
            std::string st = from("uv", "result");
            if (scaled) {
                // The engine scales its top-left UVs; st starts at the bottom left.
                open("Shader", "tiling");
                line("uniform token info:id = \"UsdTransform2d\"");
                line("float2 inputs:in.connect = " + st);
                line("float2 inputs:scale = (" + num(m.uvScale[0]) + ", " + num(m.uvScale[1]) + ")");
                line("float2 inputs:translation = (0, " + num(1.0f - m.uvScale[1]) + ")");
                line("float2 outputs:result");
                close();
                st = from("tiling", "result");
            }
            const std::array<float, 4> none{0, 0, 0, 0};
            if (m.base >= 0) texture("baseTexture", m.base, "sRGB", m.baseColor, none, st, "ca");
            if (m.metalRough >= 0)
                texture("metalRoughTexture", m.metalRough, "raw", {1, m.roughness, m.metallic, 1}, none, st, "rgb");
            if (m.occlusion >= 0 && !sharedOcclusion)
                texture("occlusionTexture", m.occlusion, "raw", {1, 1, 1, 1}, none, st, "r");
            if (m.normal >= 0) {
                const float s = m.normalScale;
                texture("normalTexture", m.normal, "raw", {2 * s, 2 * s, 2, 1}, {-s, -s, -1, 0}, st, "c");
            }
            if (m.emissiveMap >= 0)
                texture("emissiveTexture", m.emissiveMap, "sRGB", {m.emissive[0], m.emissive[1], m.emissive[2], 1},
                        none, st, "c");
        }
        close();
    }

    // ---- prims -------------------------------------------------------------------------------------------------

    void transform(const Prim& p) {
        if (!p.local && p.times.empty()) return;
        const Trs rest = p.local ? *p.local : Trs{};
        line("double3 xformOp:translate = " + vec(rest.t));
        line("quatf xformOp:orient = " + quat(rest.r));
        line("float3 xformOp:scale = " + vec(rest.s));
        if (!p.times.empty()) {
            samples("double3 xformOp:translate", p.times, [&](std::size_t i) { return vec(p.samples[i].t); });
            samples("quatf xformOp:orient", p.times, [&](std::size_t i) { return quat(p.samples[i].r); });
            samples("float3 xformOp:scale", p.times, [&](std::size_t i) { return vec(p.samples[i].s); });
        }
        line("uniform token[] xformOpOrder = [\"xformOp:translate\", \"xformOp:orient\", \"xformOp:scale\"]");
    }

    void mesh(const Mesh& m, const std::string& path) {
        const Geometry& g = m.geometry;
        const std::size_t vertices = g.positions.size() / 3, faces = g.indices.size() / 3;
        line(std::string("uniform bool doubleSided = ") + (m.doubleSided ? "1" : "0"));
        line("uniform token subdivisionScheme = \"none\"");
        if (vertices > 0) {
            Vec3 lo{g.positions[0], g.positions[1], g.positions[2]}, hi = lo;
            for (std::size_t v = 0; v < vertices; ++v)
                for (int c = 0; c < 3; ++c) {
                    lo[c] = std::min(lo[c], g.positions[v * 3 + std::size_t(c)]);
                    hi[c] = std::max(hi[c], g.positions[v * 3 + std::size_t(c)]);
                }
            line("float3[] extent = [" + vec(lo) + ", " + vec(hi) + "]");
        }
        array("int[] faceVertexCounts", faces, [](std::size_t) { return std::string("3"); });
        array("int[] faceVertexIndices", g.indices.size(), [&](std::size_t i) { return num(g.indices[i]); });
        floats("point3f[] points", g.positions, 3);
        floats("normal3f[] normals", g.normals, 3, {"interpolation = \"vertex\""});
        auto uvs = [&](const char* head, const std::vector<float>& v) {
            if (v.empty()) return;
            array(head, v.size() / 2,
                  [&](std::size_t i) { return "(" + num(v[i * 2]) + ", " + num(1.0f - v[i * 2 + 1]) + ")"; },
                  {"interpolation = \"vertex\""});
        };
        uvs("texCoord2f[] primvars:st", g.uvs);
        uvs("texCoord2f[] primvars:st1", g.uvs1);
        if (!g.colors.empty()) {
            array("color3f[] primvars:displayColor", g.colors.size() / 4,
                  [&](std::size_t i) { return vec(g.colors.data() + i * 4, 3); }, {"interpolation = \"vertex\""});
            array("float[] primvars:displayOpacity", g.colors.size() / 4,
                  [&](std::size_t i) { return num(g.colors[i * 4 + 3]); }, {"interpolation = \"vertex\""});
        }
        if (m.subsets.size() == 1 && m.subsets[0].material >= 0)
            line("rel material:binding = " + material_path(m.subsets[0].material));

        if (!m.skeleton.empty()) {
            line("rel skel:skeleton = <" + m.skeleton + ">");
            const char* interpolation = m.rigid ? "interpolation = \"constant\"" : "interpolation = \"vertex\"";
            const std::string element = "elementSize = " + std::to_string(m.influences);
            array("int[] primvars:skel:jointIndices", m.joints.size(), [&](std::size_t i) { return num(m.joints[i]); },
                  {element.c_str(), interpolation});
            array("float[] primvars:skel:jointWeights", m.weights.size(),
                  [&](std::size_t i) { return num(m.weights[i]); }, {element.c_str(), interpolation});
            line("matrix4d primvars:skel:geomBindTransform = " + matrix(Mat4{}));
        }
        if (!m.animation.empty()) line("rel skel:animationSource = <" + m.animation + ">");
        if (!m.shapes.empty()) {
            std::vector<std::string> names;
            for (const BlendShape& s : m.shapes) names.push_back(s.name);
            tokens("uniform token[] skel:blendShapes", names);
            array("rel skel:blendShapeTargets", names.size(),
                  [&](std::size_t i) { return "<" + path + "/" + names[i] + ">"; });
        }

        if (m.subsets.size() > 1) {
            line("uniform token subsetFamily:materialBind:familyType = \"partition\"");
            // Its subsets and blend shapes are all children of the mesh: no two may share a name.
            std::set<std::string> taken;
            for (const BlendShape& s : m.shapes) taken.insert(s.name);
            for (std::size_t s = 0; s < m.subsets.size(); ++s) {
                const Subset& subset = m.subsets[s];
                std::string part = "part" + std::to_string(s);
                while (!taken.insert(part).second) part += '_';
                open("GeomSubset", part, {"prepend apiSchemas = [\"MaterialBindingAPI\"]"});
                line("uniform token elementType = \"face\"");
                line("uniform token familyName = \"materialBind\"");
                array("int[] indices", subset.count,
                      [&](std::size_t i) { return num(subset.start + std::uint32_t(i)); });
                if (subset.material >= 0) line("rel material:binding = " + material_path(subset.material));
                close();
            }
        }
        for (const BlendShape& s : m.shapes) {
            open("BlendShape", s.name);
            floats("uniform vector3f[] offsets", s.positions, 3);
            if (!s.normals.empty()) floats("uniform vector3f[] normalOffsets", s.normals, 3);
            close();
        }
    }

    void skeleton(const Skeleton& s) {
        tokens("uniform token[] joints", s.joints);
        array("uniform matrix4d[] bindTransforms", s.bind.size(), [&](std::size_t i) { return matrix(s.bind[i]); });
        array("uniform matrix4d[] restTransforms", s.rest.size(), [&](std::size_t i) {
            const Trs& t = s.rest[i];
            const Quat q = normalize(t.r);
            const Vec3 x = q.rotate({1, 0, 0}) * t.s.x, y = q.rotate({0, 1, 0}) * t.s.y,
                       z = q.rotate({0, 0, 1}) * t.s.z;
            Mat4 m;
            for (int c = 0; c < 3; ++c) {
                m.m[c] = x[c];
                m.m[4 + c] = y[c];
                m.m[8 + c] = z[c];
                m.m[12 + c] = t.t[c];
            }
            return matrix(m);
        });
        if (!s.animation.empty()) line("rel skel:animationSource = <" + s.animation + ">");
    }

    void animation(const Animation& a) {
        auto row = [](std::size_t count, auto item) {
            std::string s = "[";
            for (std::size_t i = 0; i < count; ++i) s += (i ? ", " : "") + item(i);
            return s + "]";
        };
        if (!a.joints.empty()) {
            tokens("uniform token[] joints", a.joints);
            auto channel = [&](const char* head, auto value) {
                samples(head, a.times, [&](std::size_t t) {
                    return row(a.poses[t].size(), [&](std::size_t j) { return value(a.poses[t][j]); });
                });
            };
            channel("float3[] translations", [](const Trs& p) { return vec(p.t); });
            channel("quatf[] rotations", [](const Trs& p) { return quat(p.r); });
            channel("half3[] scales", [](const Trs& p) { return vec(p.s); });
        }
        if (!a.shapes.empty()) {
            tokens("uniform token[] blendShapes", a.shapes);
            auto weights = [&](std::size_t t) {
                return row(a.weights[t].size(), [&](std::size_t i) { return num(a.weights[t][i]); });
            };
            if (a.times.empty() && !a.weights.empty())
                line("float[] blendShapeWeights = " + weights(0));
            else
                samples("float[] blendShapeWeights", a.times, weights);
        }
    }

    void camera(const Camera& c) {
        // USD measures the aperture and the focal length in tenths of a scene unit.
        constexpr float kAperture = 15.2908f;
        const float high = c.orthographic ? c.size * 20.0f : kAperture;
        const float focal = c.orthographic ? 50.0f : kAperture / (2.0f * det::tan(c.fov * kPi / 360.0f));
        line("float2 clippingRange = (" + num(c.nearPlane) + ", " + num(c.farPlane) + ")");
        line("float focalLength = " + num(focal));
        line("float horizontalAperture = " + num(high * c.aspect));
        line("float verticalAperture = " + num(high));
        line(std::string("token projection = \"") + (c.orthographic ? "orthographic" : "perspective") + "\"");
    }

    void light(const Prim& p, const Light& l) {
        line("float inputs:intensity = " + num(l.intensity));
        const float color[3] = {l.color.r, l.color.g, l.color.b};
        line("color3f inputs:color = " + vec(color, 3));
        if (p.kind == PrimKind::SphereLight) {
            line("bool treatAsPoint = 1");
            line("float inputs:radius = 0.05");
        }
        if (l.angle > 0) {
            line("float inputs:shaping:cone:angle = " + num(l.angle));
            line("float inputs:shaping:cone:softness = " + num(l.softness));
        }
        if (p.kind == PrimKind::RectLight) {
            line("float inputs:width = " + num(l.width));
            line("float inputs:height = " + num(l.height));
        }
        if (p.kind == PrimKind::DiskLight) line("float inputs:radius = " + num(l.width * 0.5f));
        if (p.kind == PrimKind::CylinderLight) {
            line("float inputs:length = " + num(l.width));
            line("float inputs:radius = " + num(l.height * 0.5f));
        }
    }

    void prim(const Prim& p, const std::string& parent) {
        static const char* const kTypes[] = {"Xform",         "SkelRoot",  "Mesh",         "Skeleton",
                                             "SkelAnimation", "Camera",    "DistantLight", "SphereLight",
                                             "RectLight",     "DiskLight", "CylinderLight"};
        const std::string path = parent + "/" + p.name;
        std::vector<std::string> metadata, schemas;
        if (!p.displayName.empty()) metadata.push_back("displayName = " + quoted(p.displayName));
        if (p.kind == PrimKind::Mesh) {
            const Mesh& m = doc.meshes[std::size_t(p.index)];
            if (m.subsets.size() == 1 && m.subsets[0].material >= 0) schemas.push_back("\"MaterialBindingAPI\"");
            if (!m.skeleton.empty() || !m.shapes.empty()) schemas.push_back("\"SkelBindingAPI\"");
        }
        if (p.kind == PrimKind::Skeleton) schemas.push_back("\"SkelBindingAPI\"");
        if (p.kind == PrimKind::SphereLight && doc.lights[std::size_t(p.index)].angle > 0)
            schemas.push_back("\"ShapingAPI\"");
        if (!schemas.empty()) {
            std::string list;
            for (const std::string& s : schemas) list += (list.empty() ? "" : ", ") + s;
            metadata.push_back("prepend apiSchemas = [" + list + "]");
        }
        open(kTypes[std::size_t(p.kind)], p.name, metadata);
        transform(p);
        if (!p.visible) line("token visibility = \"invisible\"");
        switch (p.kind) {
            case PrimKind::Mesh: mesh(doc.meshes[std::size_t(p.index)], path); break;
            case PrimKind::Skeleton: skeleton(doc.skeletons[std::size_t(p.index)]); break;
            case PrimKind::SkelAnimation: animation(doc.animations[std::size_t(p.index)]); break;
            case PrimKind::Camera: camera(doc.cameras[std::size_t(p.index)]); break;
            case PrimKind::DistantLight:
            case PrimKind::SphereLight:
            case PrimKind::RectLight:
            case PrimKind::DiskLight:
            case PrimKind::CylinderLight: light(p, doc.lights[std::size_t(p.index)]); break;
            default: break;
        }
        for (const Prim& child : p.children) prim(child, path);
        close();
    }
};

}  // namespace

std::string identifier(const std::string& name, const char* fallback) {
    std::string out;
    for (std::size_t i = 0; i < name.size() && out.size() < 64; ++i) {
        const unsigned char c = static_cast<unsigned char>(name[i]);
        if (c >= 0x80 && c < 0xc0) continue;  // the rest of a UTF-8 sequence: one '_' for the whole character
        const bool plain = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_';
        out += plain ? char(c) : '_';
    }
    if (out.empty()) return fallback;
    if (out[0] >= '0' && out[0] <= '9') out.insert(out.begin(), '_');
    return out;
}

std::string write_usda(const Document& document, const std::string& textureFolder) {
    Writer w{document, textureFolder, {}, 0};
    w.line("#usda 1.0");
    w.line("(");
    ++w.depth;
    w.line("defaultPrim = " + quoted(document.root));
    if (document.endTime > 0) {
        w.line("startTimeCode = 0");
        w.line("endTimeCode = " + num(document.endTime));
        w.line("framesPerSecond = " + num(kTimeCodesPerSecond));
        w.line("timeCodesPerSecond = " + num(kTimeCodesPerSecond));
    }
    w.line("metersPerUnit = 1");
    w.line("upAxis = \"Y\"");
    --w.depth;
    w.line(")");
    w.line("");
    w.open("Xform", document.root);
    if (!document.materials.empty()) {
        w.open("Scope", "_Materials");
        for (const Material& m : document.materials) w.material(m);
        w.close();
    }
    for (const Prim& p : document.prims) w.prim(p, "/" + document.root);
    w.close();
    return std::move(w.out);
}

}  // namespace fa::usdx
