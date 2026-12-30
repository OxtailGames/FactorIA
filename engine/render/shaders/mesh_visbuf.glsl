// shdc-slang: glsl430:metal_macos:metal_ios:metal_sim:hlsl5:spirv_vk
// shdc-prune: only the stages a program names are kept, see compile_shaders.sh
// The visibility buffer of the mesh clusters (docs/design/ARCHITECTURE_MESH_CLUSTERS.md, "The visibility buffer"). Metal on
// every backend that draws clusters; `auto` turns it on only where it was measured (Metal on macOS). Three steps:
//   vis     the clusters of the camera into one R32UI image: which material, which draw, which triangle.
//   tiles   a kernel lists, for each material, the 8 x 8 tiles of the image that hold pixels of it.
//   resolve for each material, its tiles: the surface of a pixel rebuilt from its triangle, then the material's own fragment
//           code (the `fs` of the engine's mesh program, built with FA_VIS_RESOLVE).
// An id is (slot + 1) << 26 | draw << 7 | triangle; 0 is a pixel without a cluster.
@module mesh_visbuf

@block fa_user
void surface(in SurfaceInput i, inout Surface s) {}
// The same fragment stage as the engine's mesh program (mesh.glsl).
#define FA_LM_BUILTIN
@end

@include mesh_common.glsl
@include mesh_cluster_data.glsl

@block fa_vis_vs_body
#define FA_MC_WIND
layout(binding=0) uniform fa_vis_camera {
    mat4 fa_vis_view_proj;
    vec4 fa_vis_time;    // x = seconds of game time
    vec4 fa_vis_wind_a;  // as fa_wind_a of fa_mesh_vs_params: the wind, and in w what this draw does with it
    vec4 fa_vis_wind_b;  // as fa_wind_b: the gusts
};
#define fa_time fa_vis_time
#define fa_wind_a fa_vis_wind_a
#define fa_wind_b fa_vis_wind_b
@include_block fa_wind_noise
@include_block fa_wind_globals
@include_block fa_wind_sway
@include_block fa_mc_vs
flat out uint fa_vis_id;
#ifdef FA_VIS_INDEXED
// A draw of compacted indices shades a vertex once for all its triangles, so the vertex stage cannot say which triangle a
// pixel is of: 1 + the word the draw's triangle ids start at (the fragment stage adds the primitive), 0 a draw without.
flat out uint fa_vis_base;
#endif
void main() {
    // fa_mc_b.w carries the slot + 1 here (the debug colour it also picks is not read).
    fa_mc_fetch_at(uint(gl_InstanceIndex), uint(gl_VertexIndex));
    mat4 model = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));
    vec3 world = (model * vec4(fa_mc_position, 1.0)).xyz + fa_wind_offset(model, fa_mc_position);
    gl_Position = fa_vis_view_proj * vec4(world, 1.0);
    fa_vis_id = (uint(fa_mc_b.w) << 26) | (uint(gl_InstanceIndex) << 7) | (uint(gl_VertexIndex) / 3u);
#ifdef FA_VIS_INDEXED
    fa_vis_base = 0u;
    if (uint(gl_VertexIndex) >= 384u) {
        fa_vis_id = uint(fa_mc_b.w) << 26;
        fa_vis_base = uint(fa_mc_mi.w) + 1u;
    }
#endif
}
@end

@vs vis_vs
@include_block fa_vis_vs_body
@end

@vs vis_idx_vs
#define FA_VIS_INDEXED
@include_block fa_vis_vs_body
@end

@fs vis_fs
flat in uint fa_vis_id;
layout(location=0) out uint fa_vis_out;
void main() { fa_vis_out = fa_vis_id; }
@end

@fs vis_idx_fs
struct fa_vis_word { uint v; };
layout(binding=10) readonly buffer fa_vis_tri_buf { fa_vis_word w[]; } fa_vis_tri;
flat in uint fa_vis_id;
flat in uint fa_vis_base;
layout(location=0) out uint fa_vis_out;
void main() {
#ifdef SOKOL_MSL
    // gl_PrimitiveID needs MSL 2.2 on macOS, which the shader compiler does not make: the renderer gives this program a
    // fragment stage written by hand (renderer_visbuf.cpp). This one only declares what that one binds.
    fa_vis_out = fa_vis_id | fa_vis_tri.w[fa_vis_base].v;
#else
    fa_vis_out = fa_vis_base == 0u ? fa_vis_id : (fa_vis_id | fa_vis_tri.w[fa_vis_base - 1u + uint(gl_PrimitiveID)].v);
#endif
}
@end

// args: six words a slot (an indexed indirect draw of one quad; word 1 = the tiles; word 5 = they did not fit). list: `capacity` tiles a slot; a
// slot that wanted more has 0xffffffff in its first entry and draws every tile of the image, so no pixel is left out.
@cs tiles_cs
layout(local_size_x=64, local_size_y=1, local_size_z=1) in;
layout(binding=0) uniform fa_vt_params {
    ivec4 fa_vt_a;  // x = step (0 clear, 1 list, 2 close), y = slots, z = capacity of a slot, w = tiles across
    ivec4 fa_vt_b;  // x = tiles, y = width, z = height of the image
};
struct fa_vt_word { uint v; };
@image_sample_type fa_vt_ids uint
layout(binding=0) uniform utexture2D fa_vt_ids;
@sampler_type fa_vt_smp nonfiltering
layout(binding=0) uniform sampler fa_vt_smp;
layout(binding=1) buffer fa_vt_args_buf { fa_vt_word w[]; } fa_vt_args;
layout(binding=2) buffer fa_vt_list_buf { fa_vt_word w[]; } fa_vt_list;
void main() {
    uint at = gl_GlobalInvocationID.x;
    uint slots = uint(fa_vt_a.y);
    uint capacity = uint(fa_vt_a.z);
    if (fa_vt_a.x == 0) {
        if (at >= slots) return;
        fa_vt_args.w[at * 6u].v = 6u;
        for (uint k = 1u; k < 6u; ++k) fa_vt_args.w[at * 6u + k].v = 0u;
    } else if (fa_vt_a.x == 1) {
        if (at >= uint(fa_vt_b.x)) return;
        uint across = uint(fa_vt_a.w);
        ivec2 origin = ivec2(int(at % across), int(at / across)) * 8;
        uint mask = 0u;
        for (int y = 0; y < 8; ++y) {
            for (int x = 0; x < 8; ++x) {
                ivec2 p = origin + ivec2(x, y);
                if (p.x >= fa_vt_b.y || p.y >= fa_vt_b.z) continue;
                uint id = texelFetch(usampler2D(fa_vt_ids, fa_vt_smp), p, 0).x;
                if (id != 0u) mask |= 1u << ((id >> 26) - 1u);
            }
        }
        for (uint s = 0u; s < slots; ++s) {
            if ((mask & (1u << s)) == 0u) continue;
            uint place = atomicAdd(fa_vt_args.w[s * 6u + 1u].v, 1u);
            if (place < capacity) fa_vt_list.w[s * capacity + place].v = at;
        }
    } else {
        if (at >= slots || fa_vt_args.w[at * 6u + 1u].v <= capacity) return;
        fa_vt_args.w[at * 6u + 1u].v = uint(fa_vt_b.x);
        fa_vt_args.w[at * 6u + 5u].v = 1u;
        fa_vt_list.w[at * capacity].v = 0xffffffffu;
    }
}
@end

@vs tile_vs
layout(binding=4) uniform fa_vr_grid {
    ivec4 fa_vr_t;       // x = the slot's first entry of the list, y = tiles across
    vec4 fa_vr_screen;   // xy = the image in pixels, z = 1 where row 0 of the image is NDC -1 (OpenGL)
};
struct fa_vt_word { uint v; };
layout(binding=10) readonly buffer fa_vr_tiles_buf { fa_vt_word w[]; } fa_vr_tiles;
void main() {
    uint first = uint(fa_vr_t.x);
    uint tile = fa_vr_tiles.w[first].v == 0xffffffffu ? uint(gl_InstanceIndex)
                                                       : fa_vr_tiles.w[first + uint(gl_InstanceIndex)].v;
    uint across = uint(fa_vr_t.y);
    uint v = uint(gl_VertexIndex);
    vec2 corner = vec2(v == 1u || v == 4u || v == 5u ? 1.0 : 0.0, v == 2u || v == 3u || v == 5u ? 1.0 : 0.0);
    vec2 px = (vec2(float(tile % across), float(tile / across)) + corner) * 8.0;
    vec2 ndc = px / fa_vr_screen.xy * 2.0 - 1.0;
    gl_Position = vec4(ndc.x, fa_vr_screen.z > 0.5 ? ndc.y : -ndc.y, 0.5, 1.0);
}
@end

@fs resolve_fs
#define FA_VIS_RESOLVE
#define FA_WIND_VERTEX
#define FA_MC_WIND
#define FA_FRONT_FACING fa_vis_front
// The buffers of the draw under other names: this stage reads them, the vertex stage of `vis` does too.
#define fa_mc_data_buf fa_vr_data_buf
#define fa_mc_list_buf fa_vr_list_buf
#define fa_mc_rows_buf fa_vr_rows_buf
#define fa_mc_ctrl_buf fa_vr_ctrl_buf
#define fa_mc_draw fa_vr_draw
@include_block fa_wind_globals
@include_block fa_mc_vs
layout(binding=3) uniform fa_vr_view {
    mat4 fa_vr_view_proj;
    vec4 fa_vr_size;   // xy = the image in pixels, zw = the batch's uvScale
    ivec4 fa_vr_s;     // x = slot + 1, y = 1 shows the tiles instead, z = 1 the batch's front faces wind the other way,
                       // w = 1 where row 0 of the image is NDC -1 (OpenGL)
    vec4 fa_vr_wind_a;  // as fa_vis_wind_a and fa_vis_wind_b of the raster: the corners are rebuilt where they were drawn
    vec4 fa_vr_wind_b;
    vec4 fa_vr_time;    // x = seconds of game time
};
@image_sample_type fa_vr_ids uint
layout(binding=15) uniform utexture2D fa_vr_ids;
@sampler_type fa_vr_smp nonfiltering
layout(binding=9) uniform sampler fa_vr_smp;
vec2 fa_vis_ddx_uv;
vec2 fa_vis_ddy_uv;
vec3 fa_vis_ddx_world;
vec3 fa_vis_ddy_world;
bool fa_vis_front = true;
#define fa_uv_scale fa_vr_size.zw

#define main fa_vis_main
@include_block fa_fs_main
#undef main
#define fa_wind_a fa_vr_wind_a
#define fa_wind_b fa_vr_wind_b
#define fa_time fa_vr_time
@include_block fa_wind_noise
@include_block fa_wind_sway

vec3 fa_inst_tint = vec3(1.0);
@include_block fa_tint
@include_block fa_vertex_data

vec2 fa_vis_ndc(vec2 frag) {
    vec2 ndc = frag / fa_vr_size.xy * 2.0 - 1.0;
    return vec2(ndc.x, fa_vr_s.w == 1 ? ndc.y : -ndc.y);
}

// The weights of the three corners at a point of the screen (NDC), corrected for perspective, from the clip positions
// (x, y, w): the edge functions taken about the point itself, so that a triangle of a pixel keeps its precision.
vec3 fa_vis_weights(vec3 c0, vec3 c1, vec3 c2, vec2 ndc, out float area) {
    vec2 a = c0.xy - ndc * c0.z, b = c1.xy - ndc * c1.z, c = c2.xy - ndc * c2.z;
    vec3 e = vec3(b.x * c.y - b.y * c.x, c.x * a.y - c.y * a.x, a.x * b.y - a.y * b.x);
    area = e.x + e.y + e.z;
    return e / area;
}

void main() {
    uint id = texelFetch(usampler2D(fa_vr_ids, fa_vr_smp), ivec2(gl_FragCoord.xy), 0).x;
    if ((id >> 26) != uint(fa_vr_s.x)) discard;
    if (fa_vr_s.y == 1) {
        // The material tiles: a colour a slot, the edge of a tile darker.
        float h = fract(float(fa_vr_s.x) * 0.618034);
        vec3 hue = clamp(abs(fract(vec3(h) + vec3(1.0, 0.6666667, 0.3333333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
        bool edge = (int(gl_FragCoord.x) % 8) == 0 || (int(gl_FragCoord.y) % 8) == 0;
        fa_frag_color = vec4(mix(vec3(1.0), hue, 0.75) * (edge ? 0.35 : 1.0), 1.0);
        return;
    }
    uint draw = (id >> 7) & 0x7ffffu;
    uint first = (id & 127u) * 3u;
    VertexData corner[3];
    vec3 clip[3];
    [[unroll]] for (uint k = 0u; k < 3u; ++k) {
        fa_mc_fetch_at(draw, first + k);
        mat4 model = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));
        fa_inst_tint = fa_decode_tint(fa_inst_m2.w);
        corner[k] = fa_vertex_data(model, fa_mc_position, fa_mc_normal, fa_mc_tangent, fa_mc_uv, fa_mc_color);
        vec4 c = fa_vr_view_proj * vec4(corner[k].world_pos, 1.0);
        clip[k] = vec3(c.x, c.y, c.w);
    }
    vec2 ndc = fa_vis_ndc(gl_FragCoord.xy);
    float area, other;
    vec3 l = fa_vis_weights(clip[0], clip[1], clip[2], ndc, area);
    // The next pixel along x and along y of gl_FragCoord (as dFdx and dFdy of the backend), on the plane of the triangle: the
    // derivatives of a quad that never leaves it.
    vec3 dx = fa_vis_weights(clip[0], clip[1], clip[2], fa_vis_ndc(gl_FragCoord.xy + vec2(1.0, 0.0)), other) - l;
    vec3 dy = fa_vis_weights(clip[0], clip[1], clip[2], fa_vis_ndc(gl_FragCoord.xy + vec2(0.0, 1.0)), other) - l;
    fa_vis_front = (area > 0.0) != (fa_vr_s.z == 1);
    mat3 world = mat3(corner[0].world_pos, corner[1].world_pos, corner[2].world_pos);
    mat3 normal = mat3(corner[0].world_normal, corner[1].world_normal, corner[2].world_normal);
    mat3x4 tangent = mat3x4(corner[0].world_tangent, corner[1].world_tangent, corner[2].world_tangent);
    mat3x2 uv = mat3x2(corner[0].uv, corner[1].uv, corner[2].uv);
    mat3x4 color = mat3x4(corner[0].color, corner[1].color, corner[2].color);
    fa_world_pos = world * l;
    fa_world_normal = normal * l;
    fa_world_tangent = tangent * l;
    fa_uv = uv * l;
    fa_vertex_color = color * l;
    fa_vis_ddx_world = world * dx;
    fa_vis_ddy_world = world * dy;
    float bias = exp2(fa_mip_bias);
    fa_vis_ddx_uv = (uv * dx) * bias;
    fa_vis_ddy_uv = (uv * dy) * bias;
    fa_vis_main();
}
@end

@program vis vis_vs vis_fs
@program vis_idx vis_idx_vs vis_idx_fs
@program tiles tiles_cs
@program resolve tile_vs resolve_fs
