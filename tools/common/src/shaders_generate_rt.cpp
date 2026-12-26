// The compute shader that runs a custom material's surface() where a ray hits it (docs/design/ARCHITECTURE_RT_SCENE.md,
// "Custom materials at a hit"): it reads the record the ray-tracing kernel wrote for a pixel (fa/render/rt_custom.h),
// builds the SurfaceInput and the standard Surface, calls the snippet's surface() and writes the surface back.
#include <cctype>

#include "fa/render/rt_custom.h"
#include "fa/tooling/bundle.h"
#include "shaders_internal.h"

namespace fa {

using shaders_detail::blank_comments;
using shaders_detail::EntryFunction;
using shaders_detail::ident_char;
using shaders_detail::TopFile;

namespace {

// The text of mesh_common.glsl's "@block fa_types": SurfaceInput, Surface and fa_tangent_normal, the same declarations
// the mesh shader of the material compiles with.
std::string surface_types() {
    const auto text = bundled_read("engine/render/shaders/mesh_common.glsl");
    if (!text) return {};
    const std::size_t at = text->find("@block fa_types");
    if (at == std::string::npos) return {};
    const std::size_t begin = text->find('\n', at), end = text->find("\n@end", at);
    if (begin == std::string::npos || end == std::string::npos || end <= begin) return {};
    return text->substr(begin + 1, end - begin);
}

// A compute shader has no screen neighbours: texture(s, uv[, bias]) takes its level from the ray cone. The calls are
// renamed by their number of arguments (sokol-shdc's GLSL has no variadic macros, and a sampler constructor cannot be
// passed to a function). Line numbers stay.
std::string rename_texture_calls(const std::string& src) {
    const std::string blank = blank_comments(src);
    std::string out;
    std::size_t done = 0;
    for (std::size_t at = blank.find("texture"); at != std::string::npos; at = blank.find("texture", at + 1)) {
        if ((at > 0 && (ident_char(blank[at - 1]) || blank[at - 1] == '.'))) continue;
        std::size_t p = at + 7;
        if (p < blank.size() && ident_char(blank[p])) continue;  // textureLod, texture2D
        while (p < blank.size() && std::isspace(static_cast<unsigned char>(blank[p]))) ++p;
        if (p >= blank.size() || blank[p] != '(') continue;
        int depth = 0, arguments = 1;
        for (; p < blank.size(); ++p) {
            const char c = blank[p];
            if (c == '(' || c == '[' || c == '{') ++depth;
            if (c == ')' || c == ']' || c == '}') --depth;
            if (depth == 0) break;
            if (depth == 1 && c == ',') ++arguments;
        }
        if (arguments != 2 && arguments != 3) continue;  // left to the compiler's own message
        out.append(src, done, at - done);
        out += arguments == 2 ? "fa_rt_tex2" : "fa_rt_tex3";
        done = at + 7;
    }
    out.append(src, done, std::string::npos);
    return out;
}

const char* swizzle(int offset, int components) {
    static const char* kAll[4][4] = {
        {".x", ".y", ".z", ".w"}, {".xy", ".yz", ".zw", ""}, {".xyz", ".yzw", "", ""}, {"", "", "", ""}};
    return kAll[components - 1][offset];
}

// The fixed text before the snippet: the record's decoding and the stand-ins of what a fragment stage has.
constexpr const char* kPreamble = R"(layout(binding=0) uniform fa_rt_frame {
    vec4 fa_time;
    vec4 fa_weather;
    vec4 fa_weather2;
    vec4 fa_camera_pos;
    vec4 fa_retro;
    ivec4 fa_rt_info;
};
struct fa_rt_word { uint v; };
struct fa_rt_row { vec4 v; };
layout(std430, binding=0) buffer fa_rt_hits_buf { fa_rt_word data[]; } fa_rt_hits;
layout(std430, binding=1) readonly buffer fa_rt_rows_buf { fa_rt_row data[]; } fa_rt_rows;
float fa_rt_lod_value;
bool fa_rt_discarded = false;
#define fa_mip_bias 0.0
vec3 fa_param_color(vec3 c) {
    vec3 v = max(c, vec3(0.0));
    vec3 lin = mix(pow((v + 0.055) / 1.055, vec3(2.4)), v / 12.92, step(v, vec3(0.04045)));
    return fa_retro.z > 0.5 ? lin : c;
}
float fa_rt_deriv(float v) { return exp2(fa_rt_lod_value); }
vec2 fa_rt_deriv(vec2 v) { return vec2(exp2(fa_rt_lod_value)); }
vec3 fa_rt_deriv(vec3 v) { return vec3(exp2(fa_rt_lod_value)); }
vec4 fa_rt_deriv(vec4 v) { return vec4(exp2(fa_rt_lod_value)); }
vec3 fa_rt_dir(uint word) {
    vec2 e = unpackSnorm2x16(word);
    vec3 n = vec3(e, 1.0 - abs(e.x) - abs(e.y));
    if (n.z < 0.0) n.xy = (1.0 - abs(n.yx)) * vec2(n.x >= 0.0 ? 1.0 : -1.0, n.y >= 0.0 ? 1.0 : -1.0);
    return normalize(n);
}
uint fa_rt_oct(vec3 n) {
    vec2 e = n.xy / max(abs(n.x) + abs(n.y) + abs(n.z), 1.0e-8);
    if (n.z < 0.0) e = (1.0 - abs(e.yx)) * vec2(e.x >= 0.0 ? 1.0 : -1.0, e.y >= 0.0 ? 1.0 : -1.0);
    return packSnorm2x16(e);
}
#define FA_RT_W(k) fa_rt_hits.data[fa_at + uint(k)].v
#define fa_rt_tex2(s, uv) textureLod(s, uv, fa_rt_lod_value + 0.5 * log2(float(textureSize(s, 0).x * textureSize(s, 0).y)))
#define fa_rt_tex3(s, uv, b) textureLod(s, uv, fa_rt_lod_value + 0.5 * log2(float(textureSize(s, 0).x * textureSize(s, 0).y)) + (b))
#define dFdx(v) fa_rt_deriv(v)
#define dFdy(v) fa_rt_deriv(v)
#define fwidth(v) fa_rt_deriv(v)
#define discard fa_rt_discarded = true
)";

constexpr const char* kMainBegin = R"(void main() {
    // The pixels with a hit, listed after the records of the fa_rt_info.y pixels (rt_custom.h): ids, records, list, then
    // the arguments, whose fourth word is how many are listed.
    uint fa_list = gl_GlobalInvocationID.x;
    if (fa_list >= fa_rt_hits.data[uint(fa_rt_info.y) * 28u + 3u].v) return;
    uint fa_index = fa_rt_hits.data[uint(fa_rt_info.y) * 27u + fa_list].v;
    if (fa_index >= uint(fa_rt_info.y) || fa_rt_hits.data[fa_index].v != uint(fa_rt_info.x)) return;
    uint fa_at = uint(fa_rt_info.y) + fa_index * 26u;
    uint fa_meta = FA_RT_W(19);
    SurfaceInput fa_i;
    fa_i.world_pos = vec3(uintBitsToFloat(FA_RT_W(0)), uintBitsToFloat(FA_RT_W(1)), uintBitsToFloat(FA_RT_W(2)));
    fa_i.uv = vec2(uintBitsToFloat(FA_RT_W(3)), uintBitsToFloat(FA_RT_W(4)));
    fa_i.world_normal = fa_rt_dir(FA_RT_W(5));
    fa_i.world_tangent = vec4(fa_rt_dir(FA_RT_W(6)), (fa_meta & 67108864u) != 0u ? -1.0 : 1.0);
    fa_i.view_dir = fa_rt_dir(FA_RT_W(7));
    fa_i.front_facing = (fa_meta & 268435456u) != 0u;
    fa_i.vertex_color = unpackUnorm4x8(FA_RT_W(10));
    vec2 fa_rg = unpackHalf2x16(FA_RT_W(11));
    vec2 fa_ba = unpackHalf2x16(FA_RT_W(12));
    vec4 fa_mro = unpackUnorm4x8(FA_RT_W(13));
    Surface fa_s;
    fa_s.albedo = vec3(fa_rg, fa_ba.x);
    fa_s.alpha = fa_ba.y;
    fa_s.normal = fa_rt_dir(FA_RT_W(9));
    fa_s.metallic = fa_mro.x;
    fa_s.roughness = fa_mro.y;
    fa_s.occlusion = fa_mro.z;
    fa_s.emission = vec3(unpackHalf2x16(FA_RT_W(14)), unpackHalf2x16(FA_RT_W(15)).x);
    fa_s.clearcoat = 0.0;
    fa_s.clearcoat_roughness = 0.0;
    fa_s.sheen_color = vec3(0.0);
    fa_s.sheen_roughness = 0.0;
    fa_s.anisotropy = 0.0;
    fa_s.anisotropy_rotation = 0.0;
    fa_s.specular = 1.0;
    fa_s.ior = 1.5;
    fa_s.specular_color = vec3(1.0);
    fa_s.transmission = 0.0;
    fa_s.thickness = 0.0;
    fa_s.attenuation_color = vec3(1.0);
    fa_s.attenuation_distance = 0.0;
    fa_s.hair = 0.0;
    fa_s.hair_shift = 0.0;
    fa_s.hair_secondary_shift = 0.0;
    fa_s.hair_secondary_color = vec3(0.0);
    fa_s.hair_wrap = 0.0;
    fa_s.hair_flow = vec2(0.0);
    fa_rt_lod_value = uintBitsToFloat(FA_RT_W(16));
)";

constexpr const char* kMainEnd = R"(    surface(fa_i, fa_s);
    vec3 fa_n = dot(fa_s.normal, fa_s.normal) > 1.0e-12 ? normalize(fa_s.normal) : fa_i.world_normal;
    FA_RT_W(9) = fa_rt_oct(fa_n);
    FA_RT_W(11) = packHalf2x16(max(fa_s.albedo.rg, vec2(0.0)));
    FA_RT_W(12) = packHalf2x16(vec2(max(fa_s.albedo.b, 0.0), fa_s.alpha));
    FA_RT_W(13) = packUnorm4x8(clamp(vec4(fa_s.metallic, fa_s.roughness, fa_s.occlusion, 0.0), 0.0, 1.0));
    FA_RT_W(14) = packHalf2x16(clamp(fa_s.emission.rg, vec2(0.0), vec2(65000.0)));
    FA_RT_W(15) = packHalf2x16(vec2(clamp(fa_s.emission.b, 0.0, 65000.0), 0.0));
)";

}  // namespace

bool rt_surface_supported(const MaterialDef& material) {
    return material.kind == "mesh" && !material.full && material.buffers.empty();
}

GeneratedShader generate_rt_surface_shader(const MaterialDef& material, std::string_view snippetText) {
    GeneratedShader g;
    g.kind = "mesh";  // fa_types comes from the mesh template: its hash makes a twin stale
    if (!rt_surface_supported(material)) return g;
    const std::string src = shaders_detail::normalize_snippet(snippetText);
    const std::vector<EntryFunction> fns =
        shaders_detail::mesh_entry_functions(blank_comments(src), material.lighting == "custom");
    for (const EntryFunction& f : fns) g.hasSurface = g.hasSurface || f.isSurface;
    if (!g.hasSurface) return g;

    TopFile t{g};
    t.generated("@module fa_mat_rt\n@cs cs\nlayout(local_size_x=64, local_size_y=1, local_size_z=1) in;\n");
    t.generated(surface_types());
    t.generated(kPreamble);

    // The params are globals by their names, the textures the same pairs a mesh material declares.
    int sampler = 0;
    std::string decls;
    for (const MaterialTexture& tex : material.textures) {
        decls += "layout(binding=" + std::to_string(2 + sampler) + ") uniform texture2D " + tex.name +
                 ";\nlayout(binding=" + std::to_string(sampler) + ") uniform sampler " + tex.name + "_smp;\n";
        ++sampler;
    }
    std::string load = "    int fa_p = int(FA_RT_W(21));\n";
    int blockRows = 0;
    bool clip = false;
    for (const MaterialParam& p : material.params) {
        if (p.instanced) continue;
        const int n = p.components();
        decls += (n == 1 ? std::string("float") : "vec" + std::to_string(n)) + " " + p.name + ";\n";
        load += "    " + p.name + " = fa_rt_rows.data[fa_p + " + std::to_string(blockRows++) + "].v" + swizzle(0, n) +
                ";\n";
        clip = clip || (material.alphaMode == "clip" && p.name == "alphaCutoff" && n == 1);
    }
    const InstanceLayout layout = instance_layout(material.params);
    for (const InstanceSlot& s : layout.slots) {
        decls +=
            (s.components == 1 ? std::string("float") : "vec" + std::to_string(s.components)) + " " + s.name + ";\n";
        load += "    " + s.name + " = fa_rt_rows.data[fa_p + " + std::to_string(blockRows + s.vec4) + "].v" +
                swizzle(s.offset, s.components) + ";\n";
    }
    t.generated(decls);

    // The snippet without vertex() and light()/ambient()/lighting(): a hit is lit by the standard lighting.
    const std::string renamed = rename_texture_calls(src);
    const std::vector<EntryFunction> parts =
        shaders_detail::mesh_entry_functions(blank_comments(renamed), material.lighting == "custom");
    std::size_t pos = 0;
    for (const EntryFunction& f : parts) {
        t.snippet(renamed, pos, f.begin);
        if (f.isSurface) t.snippet(renamed, f.begin, f.end);
        pos = f.end;
    }
    t.snippet(renamed, pos, renamed.size());

    t.generated(kMainBegin);
    t.generated(load);
    t.generated(kMainEnd);
    // Transparent at this hit: the ray goes on behind it.
    if (clip) t.generated("    if (fa_s.alpha < alphaCutoff) fa_rt_discarded = true;\n");
    t.generated("    if (fa_rt_discarded) FA_RT_W(19) = fa_meta | 134217728u;\n}\n@end\n@program cs cs\n");
    g.programs = {"cs"};
    return g;
}

}  // namespace fa
