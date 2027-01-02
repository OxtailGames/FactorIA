{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "06415c42ace7a45d29bb830e7dc4e9945580f0b30697ea73dff5c6ec4e43ca93",
  "slang": "metal_macos",
  "params": [
    "ambientFlat",
    "matcapColor",
    "outlineColor",
    "outlineWidth",
    "rimColor",
    "rimLift",
    "rimLighting",
    "rimPower",
    "shadeColor",
    "shadeFromBase",
    "shadingShift",
    "shadingToony"
  ],
  "textures": [
    "matcapTex",
    "rimTex",
    "shadeTex"
  ],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _181 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_181 >> 16) & 255), float((_181 >> 8) & 255), float(_181 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _72)\n{\n    float3 _229 = cross(model[1].xyz, model[2].xyz);\n    float _233 = (dot(model[0].xyz, _229) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_229 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _233, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _233), texcoord0 * _72.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _72, thread uint& gl_InstanceIndex)\n{\n    bool _81 = _72.fa_stereo.x > 0.5;\n    bool _91;\n    if (_81)\n    {\n        _91 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _91 = _81;\n    }\n    float4x4 _93;\n    if (_91)\n    {\n        _93 = _72.fa_view_proj_r;\n    }\n    else\n    {\n        _93 = _72.fa_view_proj;\n    }\n    return _93;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _72, thread uint& gl_InstanceIndex, constant fa_material_vs& _308)\n{\n    float _312 = fast::max(_308.outlineWidth, 0.0);\n    float _316 = length(v.world_normal);\n    if ((_312 <= 0.0) || (_316 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_316)) * _312);\n    return fa_view_proj_eye(_72, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _72)\n{\n    bool _110 = _72.fa_retro.x > 0.0;\n    bool _117;\n    if (_110)\n    {\n        _117 = p.w > 0.0;\n    }\n    else\n    {\n        _117 = _110;\n    }\n    if (_117)\n    {\n        float2 _130 = float2(_72.fa_retro.x * _72.fa_retro.y, _72.fa_retro.x) * 0.5;\n        float4 _131 = p;\n        float _134 = p.w;\n        float _145 = p.w;\n        float2 _146 = (floor(((_131.xy / float2(_134)) * _130) + float2(0.5)) / _130) * _145;\n        p.x = _146.x;\n        p.y = _146.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _72)\n{\n    float2 _158;\n    if (_72.fa_retro.z > 0.5)\n    {\n        _158 = uv * p.w;\n    }\n    else\n    {\n        _158 = uv;\n    }\n    return _158;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _72, thread uint& gl_InstanceIndex, constant fa_material_vs& _308, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _361 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _72);\n    float3 _565 = _361.world_pos;\n    fa_world_pos = _565;\n    fa_world_normal = _361.world_normal;\n    fa_world_tangent = _361.world_tangent;\n    fa_vertex_color = _361.color;\n    float4 clip = fa_view_proj_eye(_72, gl_InstanceIndex) * float4(_565, 1.0);\n    if (_72.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _361;\n        float4 param_7 = clip;\n        float3 param_8 = _565;\n        float4 _402 = fa_outline_hull(param_6, param_7, param_8, _72, gl_InstanceIndex, _308);\n        clip = _402;\n        fa_vertex_color = float4(_308.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _413 = fa_retro_snap(param_9, _72);\n    clip = _413;\n    float2 param_10 = _361.uv;\n    float4 param_11 = _413;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _72);\n    float inside = 1.0;\n    if (_72.fa_stereo.x > 0.5)\n    {\n        float _432 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _578 = clip;\n        inside = _578.w + (_432 * _578.x);\n        _578.x = (0.5 * _578.x) + ((0.5 * _432) * _578.w);\n        clip = _578;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _72 [[buffer(0)]], constant fa_material_vs& _308 [[buffer(4)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _72, gl_InstanceIndex, _308, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _606, thread float4& gl_FragCoord)\n{\n    float2 _7073;\n    if (_606.fa_retro_b.z > 0.5)\n    {\n        _7073 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7073 = uv;\n    }\n    return _7073;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1670 = _606.fa_cl_info.x < 0.0;\n    bool _1677;\n    if (!_1670)\n    {\n        _1677 = _606.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1677 = _1670;\n    }\n    bool _1685;\n    if (!_1677)\n    {\n        _1685 = _606.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1685 = _1677;\n    }\n    bool _1692;\n    if (!_1685)\n    {\n        _1692 = _606.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1692 = _1685;\n    }\n    bool _1699;\n    if (!_1692)\n    {\n        _1699 = _606.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1699 = _1692;\n    }\n    if (_1699)\n    {\n        return float4(0.0);\n    }\n    float4 _1709 = float4(world_pos, 1.0);\n    float _1715 = dot(_606.fa_cl_vpw, _1709);\n    if (!(_1715 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1737 = float2(dot(_606.fa_cl_vpx, _1709), dot(_606.fa_cl_vpy, _1709)) / float2(_1715);\n    int _1741 = int(_606.fa_cl_grid.x);\n    int _1745 = int(_606.fa_cl_grid.y);\n    int param = (int(_606.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_606.fa_cl_fwd.xyz, world_pos) + _606.fa_cl_fwd.w, _606.fa_cl_grid.w) / _606.fa_cl_grid.w) * _606.fa_cl_grid.z)), 0, int(_606.fa_cl_info.y) - 1) * _1745) + clamp(int(floor(((_1737.y * 0.5) + 0.5) * _606.fa_cl_grid.y)), 0, _1745 - 1)) * _1741)) + clamp(int(floor(((_1737.x * 0.5) + 0.5) * _606.fa_cl_grid.x)), 0, _1741 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1821 = fa_cluster_texel(param, _606, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1821.x), int(_1821.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6159 = dot(_606.fa_ct_fwd.xyz, world_pos) + _606.fa_ct_fwd.w;\n    float _6162 = fwidth(_6159);\n    bool _6165 = _606.fa_ct_b.y > 0.5;\n    bool _6172;\n    if (!_6165)\n    {\n        _6172 = _606.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _6172 = _6165;\n    }\n    if (_6172)\n    {\n        fa_rt_slope = fast::min(1.5 * _6162, 0.100000001490116119384765625 * _6159);\n    }\n    fa_cl_ndir = int(_606.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6187 = fa_cluster_lookup(param, _606, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _6187.x;\n    fa_cl_local = _6187.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _6641;\n    if (info.x < 0.0)\n    {\n        _6641 = (-1.0) - info.x;\n    }\n    else\n    {\n        _6641 = info.x;\n    }\n    int _6652 = int(_6641);\n    int param = _6652 + (level0 >> 1);\n    float4 _6659 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _6664;\n    if ((level0 & 1) == 0)\n    {\n        _6664 = _6659.xy;\n    }\n    else\n    {\n        _6664 = _6659.zw;\n    }\n    float2 _6683 = float2(max((int2(info.yz + float2(0.5)) >> int2(level0)), int2(1)));\n    float2 _6686 = fract(uv);\n    float2 _6700 = fast::min(floor((_6686 * _6683) * float2(0.0078125)), ceil(_6683 * float2(0.0078125)) - float2(1.0));\n    int _6716 = (int(_6664.x) + (int(_6700.y) * int(_6664.y))) + int(_6700.x);\n    int param_1 = (_6652 + 8) + (_6716 >> 2);\n    float4 _6724 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _6727 = _6716 & 3;\n    float _6731;\n    if (_6727 == 0)\n    {\n        _6731 = _6724.x;\n    }\n    else\n    {\n        float _6739;\n        if (_6727 == 1)\n        {\n            _6739 = _6724.y;\n        }\n        else\n        {\n            float _6747;\n            if (_6727 == 2)\n            {\n                _6747 = _6724.z;\n            }\n            else\n            {\n                _6747 = _6724.w;\n            }\n            _6739 = _6747;\n        }\n        _6731 = _6739;\n    }\n    float _6761 = fast::max(_6731 - 1.0, 0.0);\n    float _6766 = floor(_6761 * 0.000244140625);\n    float _6771 = _6761 - (_6766 * 4096.0);\n    float _6775 = floor(_6771 * 0.015625);\n    int _6785 = int(_6766);\n    float2 _6796 = float2(max((int2(info.yz + float2(0.5)) >> int2(_6785)), int2(1)));\n    return float4((((float2(_6771 - (_6775 * 64.0), _6775) * 136.0) + float2(4.0)) + fast::clamp((_6686 * _6796) - (fast::min(float2(int2(_6700 + float2(0.5)) >> int2(max((_6785 - level0), 0))), ceil(_6796 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _6796 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _6852 = dx * info.yz;\n    float2 _6857 = dy * info.yz;\n    float _6861 = dot(_6852, _6852);\n    float _6865 = dot(_6857, _6857);\n    float _6886 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _6895 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_6861, _6865), fast::max(_6861, _6865) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _6886);\n    float _6898 = floor(_6895);\n    weight = _6895 - _6898;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_6898);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_6898 + 1.0, _6886));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _6925 = dx * tap.zw;\n    float2 _6930 = dy * tap.zw;\n    float _6938 = fast::max(length(_6925), length(_6930)) * side;\n    float _6942;\n    if (_6938 > 4.0)\n    {\n        _6942 = 4.0 / _6938;\n    }\n    else\n    {\n        _6942 = 1.0;\n    }\n    return float4(_6925 * _6942, _6930 * _6942);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _6984 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _6990 = fast::min(_6984, float2(128.0) - _6984);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_6990.x, _6990.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _7057 = fa_linear_to_srgb(param);\n        c = _7057;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _7065 = fa_srgb_to_linear(param_1);\n            c = _7065;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _514;\n    if (bool(i.front_facing))\n    {\n        _514 = i.world_normal;\n    }\n    else\n    {\n        _514 = -i.world_normal;\n    }\n    float3 _538 = fast::normalize(i.world_tangent.xyz - (_514 * dot(_514, i.world_tangent.xyz)));\n    float3 _565 = fast::normalize(((_538 * m.x) + ((cross(_514, _538) * i.world_tangent.w) * m.y)) + (_514 * m.z));\n    float3 _568;\n    if (bool(i.front_facing))\n    {\n        _568 = _565;\n    }\n    else\n    {\n        _568 = -_565;\n    }\n    return _568;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _7201 = dfdx(i.uv);\n    float2 _7205 = dfdy(i.uv);\n    float4 base_t;\n    if (_606.fa_vt[0].z > 0.5)\n    {\n        float4 param = _606.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _7201;\n        float2 param_3 = _7205;\n        float param_4 = _606.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _7201;\n        float2 param_9 = _7205;\n        float4 param_10 = param_5;\n        float param_11 = _606.fa_vt[0].w;\n        float4 _7245 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _7201;\n        float2 param_13 = _7205;\n        float4 param_14 = param_6;\n        float param_15 = _606.fa_vt[0].w;\n        float4 _7256 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_7245.xy, _7245.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_7256.xy, _7256.zw)), float4(param_7));\n        if (_606.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _606.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_606.fa_env_horizon.w));\n    }\n    float param_19 = _606.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _7315 = fa_tex_fix(param_21, param_22);\n    float4 _11807 = base_t;\n    _11807.x = _7315.x;\n    _11807.y = _7315.y;\n    _11807.z = _7315.z;\n    base_t = _11807;\n    float4 _7329 = (_11807 * _606.fa_base_color) * i.vertex_color;\n    float3 _11530 = i.world_normal;\n    float2 _11553 = float2(0.0);\n    if (_606.fa_maps.z > 0.5)\n    {\n        float2 _7349 = dfdx(i.uv);\n        float2 _7353 = dfdy(i.uv);\n        float4 normal_t;\n        if (_606.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _606.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _7349;\n            float2 param_26 = _7353;\n            float param_27 = _606.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _7349;\n            float2 param_32 = _7353;\n            float4 param_33 = param_28;\n            float param_34 = _606.fa_vt[1].w;\n            float4 _7392 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _7349;\n            float2 param_36 = _7353;\n            float4 param_37 = param_29;\n            float param_38 = _606.fa_vt[1].w;\n            float4 _7403 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_7392.xy, _7392.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_7403.xy, _7403.zw)), float4(param_30));\n            if (_606.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _606.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_606.fa_env_horizon.w));\n        }\n        float param_42 = _606.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _7462 = fa_tex_fix(param_44, param_45);\n        float3 m = (_7462 * 2.0) - float3(1.0);\n        bool _7469 = _606.fa_layers_f.w > 0.5;\n        bool _7476;\n        if (_7469)\n        {\n            _7476 = _606.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _7476 = _7469;\n        }\n        if (_7476)\n        {\n            _11553 = m.xy;\n        }\n        else\n        {\n            float3 _7485 = m;\n            float2 _7487 = _7485.xy * _606.fa_maps.x;\n            float3 _11816 = _7485;\n            _11816.x = _7487.x;\n            _11816.y = _7487.y;\n            m = _11816;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _11816;\n            _11530 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _7501 = dfdx(i.uv);\n    float2 _7505 = dfdy(i.uv);\n    float4 mrt;\n    if (_606.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _606.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _7501;\n        float2 param_51 = _7505;\n        float param_52 = _606.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _7501;\n        float2 param_57 = _7505;\n        float4 param_58 = param_53;\n        float param_59 = _606.fa_vt[2].w;\n        float4 _7544 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _7501;\n        float2 param_61 = _7505;\n        float4 param_62 = param_54;\n        float param_63 = _606.fa_vt[2].w;\n        float4 _7555 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_7544.xy, _7544.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_7555.xy, _7555.zw)), float4(param_55));\n        if (_606.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _606.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_606.fa_env_horizon.w));\n    }\n    float param_67 = _606.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _7613 = fa_tex_fix(param_69, param_70);\n    float4 _11820 = mrt;\n    _11820.x = _7613.x;\n    _11820.y = _7613.y;\n    _11820.z = _7613.z;\n    mrt = _11820;\n    float2 _7637 = dfdx(i.uv);\n    float2 _7641 = dfdy(i.uv);\n    float4 occ_t;\n    if (_606.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _606.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _7637;\n        float2 param_74 = _7641;\n        float param_75 = _606.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _7637;\n        float2 param_80 = _7641;\n        float4 param_81 = param_76;\n        float param_82 = _606.fa_vt[3].w;\n        float4 _7680 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _7637;\n        float2 param_84 = _7641;\n        float4 param_85 = param_77;\n        float param_86 = _606.fa_vt[3].w;\n        float4 _7691 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_7680.xy, _7680.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_7691.xy, _7691.zw)), float4(param_78));\n        if (_606.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _606.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_606.fa_env_horizon.w));\n    }\n    float param_90 = _606.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _7750 = fa_tex_fix(param_92, param_93);\n    float2 _7762 = dfdx(i.uv);\n    float2 _7766 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_606.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _606.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _7762;\n        float2 param_97 = _7766;\n        float param_98 = _606.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _7762;\n        float2 param_103 = _7766;\n        float4 param_104 = param_99;\n        float param_105 = _606.fa_vt[4].w;\n        float4 _7805 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _7762;\n        float2 param_107 = _7766;\n        float4 param_108 = param_100;\n        float param_109 = _606.fa_vt[4].w;\n        float4 _7816 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_7805.xy, _7805.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_7816.xy, _7816.zw)), float4(param_101));\n        if (_606.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _606.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_606.fa_env_horizon.w));\n    }\n    if (_606.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _606.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _7886 = fa_tex_fix(param_115, param_116);\n    float _11535 = _606.fa_layers_a.x;\n    float _11536 = _606.fa_layers_a.y;\n    float _11539 = _606.fa_layers_a.z;\n    float _11538 = _606.fa_layers_b.w;\n    float _11541 = _606.fa_layers_c.x;\n    if (_606.fa_layers_c.z > 0.5)\n    {\n        if (mod(_606.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _11535 *= _7750.y;\n            _11536 *= _7750.z;\n            _11538 *= occ_t.w;\n        }\n        if (_606.fa_layers_c.z > 1.5)\n        {\n            _11539 *= mrt.x;\n            _11541 *= mrt.w;\n        }\n    }\n    return Surface{ _7329.xyz, _7329.w, _11530, fast::clamp(_606.fa_pbr.x * _7613.z, 0.0, 1.0), fast::clamp(_606.fa_pbr.y * _7613.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_606.fa_maps.y * (_7750.x - 1.0)), _606.fa_emissive.xyz + (_606.fa_model_emissive.xyz * _7886), _11535, _11536, _606.fa_layers_b.xyz, _11538, _11539, _606.fa_layers_a.w, _11541, _606.fa_layers_c.y, _606.fa_layers_d.xyz, _606.fa_tr_a.x, _606.fa_tr_a.y, _606.fa_tr_b.xyz, _606.fa_tr_a.z, _606.fa_layers_e.x, _606.fa_layers_e.y, _606.fa_layers_e.z, _606.fa_layers_f.xyz, _606.fa_layers_e.w, _11553 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s, thread float3& toonShade, thread float3& toonMatcap, thread float3& toonRim, constant fa_mesh_fs_params& _606, texture2d<float> shadeTex, sampler shadeTex_smp, texture2d<float> matcapTex, sampler matcapTex_smp, texture2d<float> rimTex, sampler rimTex_smp)\n{\n    float3 _6386 = fast::normalize(s.normal);\n    float3 _6399 = fast::normalize(float3(i.view_dir.z, 0.0, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = shadeTex.sample(shadeTex_smp, i.uv, bias(_606.fa_env_horizon.w)).xyz;\n    toonMatcap = matcapTex.sample(matcapTex_smp, ((float2(dot(_6399, _6386), -dot(cross(i.view_dir, _6399), _6386)) * 0.49500000476837158203125) + float2(0.5)), bias(_606.fa_env_horizon.w)).xyz;\n    toonRim = rimTex.sample(rimTex_smp, i.uv, bias(_606.fa_env_horizon.w)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_ground_page(thread const float4& g0, thread const int& base_levels, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = base_levels + (level0 >> 1);\n    float4 _9977 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _9982;\n    if ((level0 & 1) == 0)\n    {\n        _9982 = _9977.xy;\n    }\n    else\n    {\n        _9982 = _9977.zw;\n    }\n    float2 _10001 = float2(max((int2(g0.yz + float2(0.5)) >> int2(level0)), int2(1)));\n    float2 _10015 = fast::min(floor((uv * _10001) * float2(0.0078125)), ceil(_10001 * float2(0.0078125)) - float2(1.0));\n    int _10031 = (int(_9982.x) + (int(_10015.y) * int(_9982.y))) + int(_10015.x);\n    int param_1 = (base_levels + 8) + (_10031 >> 2);\n    float4 _10039 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _10042 = _10031 & 3;\n    float _10046;\n    if (_10042 == 0)\n    {\n        _10046 = _10039.x;\n    }\n    else\n    {\n        float _10054;\n        if (_10042 == 1)\n        {\n            _10054 = _10039.y;\n        }\n        else\n        {\n            float _10062;\n            if (_10042 == 2)\n            {\n                _10062 = _10039.z;\n            }\n            else\n            {\n                _10062 = _10039.w;\n            }\n            _10054 = _10062;\n        }\n        _10046 = _10054;\n    }\n    float _10076 = fast::max(_10046 - 1.0, 0.0);\n    float _10080 = floor(_10076 * 0.000244140625);\n    float _10085 = _10076 - (_10080 * 4096.0);\n    float _10089 = floor(_10085 * 0.015625);\n    int _10099 = int(_10080);\n    float2 _10110 = float2(max((int2(g0.yz + float2(0.5)) >> int2(_10099)), int2(1)));\n    return float4(((float2(_10085 - (_10089 * 64.0), _10089) * 136.0) + float2(4.0)) + fast::clamp((uv * _10110) - (fast::min(float2(int2(_10015 + float2(0.5)) >> int2(max((_10099 - level0), 0))), ceil(_10110 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.0), float2(131.0)), _10110);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ground_blend(thread const float3& world, thread Surface& s, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_smp, texture2d<float> fa_emissive_tex)\n{\n    int _10160 = int(_606.fa_retro_b.w + 0.5);\n    int param = _10160 - 1;\n    float4 _10165 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = _10160;\n    float4 _10170 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _10160 + 1;\n    float4 _10175 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = _10160 + 2;\n    float4 _10180 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    int param_4 = _10160 + 3;\n    float4 _10185 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _10160 + 4;\n    float4 _10190 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    float4 _10196 = float4(world, 1.0);\n    float _10203 = dot(_10170, _10196);\n    float3 _10210 = dfdx(world);\n    float3 _10213 = dfdy(world);\n    float2 _10218 = _10185.xy;\n    float2 _10221 = (float3(dot(_10165, _10196), _10203, dot(_10175, _10196)).xz * _10218) + float2(0.5);\n    bool _10225 = any(_10221 < float2(0.0));\n    bool _10232;\n    if (!_10225)\n    {\n        _10232 = any(_10221 > float2(1.0));\n    }\n    else\n    {\n        _10232 = _10225;\n    }\n    if (_10232)\n    {\n        return;\n    }\n    float3 _10238 = _10165.xyz;\n    float3 _10242 = _10175.xyz;\n    float2 _10250 = _10180.yz;\n    float2 _10251 = (float2(dot(_10238, _10210), dot(_10242, _10210)) * _10218) * _10250;\n    float2 _10267 = (float2(dot(_10238, _10213), dot(_10242, _10213)) * _10218) * _10250;\n    float _10271 = dot(_10251, _10251);\n    float _10275 = dot(_10267, _10267);\n    float4 param_6 = _10180;\n    int param_7 = int(_10180.x + 0.5);\n    float2 param_8 = _10221;\n    int param_9 = int(fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_10271, _10275), fast::max(_10271, _10275) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _10185.z - 1.0));\n    float4 _10308 = fa_ground_page(param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp);\n    float2 _10313 = _10308.xy - float2(0.5);\n    float2 _10316 = floor(_10313);\n    int2 _10317 = int2(_10316);\n    float2 _10328 = _10313 - _10316;\n    float4 _10335 = fa_emissive_tex.read(uint2(_10317), 0);\n    float4 _10343 = fa_emissive_tex.read(uint2((_10317 + int2(1, 0))), 0);\n    float4 _10351 = fa_emissive_tex.read(uint2((_10317 + int2(0, 1))), 0);\n    float4 _10359 = fa_emissive_tex.read(uint2((_10317 + int2(1))), 0);\n    int2 _10366 = _10317 + int2(int(_10180.w + 0.5), 0);\n    float4 _10368 = fa_emissive_tex.read(uint2(_10366), 0);\n    float4 _10378 = fa_emissive_tex.read(uint2((_10366 + int2(1, 0))), 0);\n    float4 _10388 = fa_emissive_tex.read(uint2((_10366 + int2(0, 1))), 0);\n    float4 _10398 = fa_emissive_tex.read(uint2((_10366 + int2(1))), 0);\n    float _10409 = ((_10335.w * 65280.0) + (_10368.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10418 = ((_10343.w * 65280.0) + (_10378.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10427 = ((_10351.w * 65280.0) + (_10388.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10436 = ((_10359.w * 65280.0) + (_10398.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10443 = _10328.x;\n    float _10451 = _10328.y;\n    float _10454 = _10190.y;\n    float _10469 = 1.0 - smoothstep(0.0, _606.fa_leaf_b.w, (_10203 - (_10190.x + (mix(mix(_10409, _10418, _10443), mix(_10427, _10436, _10443), _10451) * _10454))) * _10190.z);\n    if (_10469 <= 0.0)\n    {\n        return;\n    }\n    float4 _10480 = float4(_10443);\n    float4 _10490 = float4(_10451);\n    float4 _10491 = mix(mix(_10335, _10343, _10480), mix(_10351, _10359, _10480), _10490);\n    float4 _10508 = mix(mix(_10368, _10378, _10480), mix(_10388, _10398, _10480), _10490);\n    float2 _10518 = float2(1.0) / fast::max(_10218 * _10308.zw, float2(9.9999999747524270787835121154785e-07));\n    float2 _10556 = (_10508.xy * 2.0) - float2(1.0);\n    float3 _10576 = (fast::normalize(float3(-((mix(_10418 - _10409, _10436 - _10427, _10451) * _10454) / _10518.x), 1.0, -((mix(_10427 - _10409, _10436 - _10418, _10443) * _10454) / _10518.y))) * sqrt(fast::max(1.0 - dot(_10556, _10556), 0.0))) + float3(_10556.x, 0.0, _10556.y);\n    float3 _10601;\n    if (_10185.w > 0.5)\n    {\n        float3 param_10 = _10491.xyz;\n        float param_11 = 1.0;\n        float3 _10608 = fa_tex_fix(param_10, param_11);\n        _10601 = _10608;\n    }\n    else\n    {\n        _10601 = _10491.xyz;\n    }\n    float3 _10614 = float3(_10469);\n    s.albedo = mix(s.albedo, _10601, _10614);\n    s.normal = fast::normalize(mix(s.normal, fast::normalize(((_10238 * _10576.x) + (_10170.xyz * _10576.y)) + (_10242 * _10576.z)), _10614));\n    s.roughness = mix(s.roughness, _10508.z, _10469);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1894 = rect.zw - rect.xy;\n    float2 _1898 = _1894 * atlas;\n    float2 _1902 = ddx * _1898;\n    float2 _1906 = ddy * _1898;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1894)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1902, _1902), dot(_1906, _1906)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1939 = _606.fa_counts.y < 0.5;\n    bool _1946;\n    if (!_1939)\n    {\n        _1946 = _606.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1946 = _1939;\n    }\n    if (_1946)\n    {\n        return;\n    }\n    float3 _1952 = dfdx(world_pos);\n    float3 _1955 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1959 = fa_cluster_texel(param, _606, fa_light_tex, fa_shadow_smp);\n    int _1963 = int(_1959.w);\n    if (_1963 < 1)\n    {\n        return;\n    }\n    int _1973 = int(_606.fa_counts.y + 0.5);\n    int param_1 = _1973;\n    float4 _1977 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1980 = _1977.yz;\n    int _1984 = int(_1977.w);\n    int param_2 = _1973 + 1;\n    float4 _1989 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1990 = _1989.x;\n    int _1996 = int(_606.fa_counts.w + 0.5) - 1;\n    int _2000 = int(_1959.z);\n    float3 _2265;\n    for (int k = 0; k < _1963; k++)\n    {\n        int _2013 = _2000 + k;\n        int param_3 = _1984 + (_2013 >> 2);\n        int _2030 = (_1973 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2013 & 3]) * 7);\n        int param_4 = _2030 + 6;\n        float4 _2035 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2035.w + 0.5) >> _1996) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2030;\n        float4 _2050 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2030 + 1;\n        float4 _2055 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2030 + 2;\n        float4 _2060 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2063 = _2050.xyz;\n        float _2068 = dot(_2063, world_pos) + _2050.w;\n        float3 _2070 = _2055.xyz;\n        float _2075 = dot(_2070, world_pos) + _2055.w;\n        float3 _2077 = _2060.xyz;\n        float _2082 = dot(_2077, world_pos) + _2060.w;\n        bool _2087 = abs(_2068) > 0.5;\n        bool _2095;\n        if (!_2087)\n        {\n            _2095 = abs(_2075) > 0.5;\n        }\n        else\n        {\n            _2095 = _2087;\n        }\n        bool _2103;\n        if (!_2095)\n        {\n            _2103 = abs(_2082) > 0.5;\n        }\n        else\n        {\n            _2103 = _2095;\n        }\n        if (_2103)\n        {\n            continue;\n        }\n        float _2118 = fast::clamp(dot(geo_normal, fast::normalize(_2077)) * _2035.z, 0.0, 1.0);\n        if (_2118 <= 0.0)\n        {\n            continue;\n        }\n        float _2138 = (fast::clamp((0.5 - abs(_2082)) * 10.0, 0.0, 1.0) * _2118) * _2035.x;\n        float2 _2146 = float2(_2068 + 0.5, 0.5 - _2075);\n        float2 _2156 = float2(dot(_2063, _1952), dot(_2070, _1952));\n        float2 _2166 = float2(dot(_2063, _1955), dot(_2070, _1955));\n        int param_8 = _2030 + 5;\n        float4 _2171 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2030 + 3;\n        float4 _2176 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2030 + 4;\n        float4 _2181 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2171.xyz;\n        bool _2191 = _2176.z > _2176.x;\n        if (_2191)\n        {\n            float4 param_11 = _2176;\n            float2 param_12 = _2146;\n            float2 param_13 = _1980;\n            float2 param_14 = _2156;\n            float2 param_15 = _2166;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1990 > 0.5) && (_1990 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2217 = fa_dc_to_linear(param_16);\n                float4 _11631 = tx;\n                _11631.x = _2217.x;\n                _11631.y = _2217.y;\n                _11631.z = _2217.z;\n                tx = _11631;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2138 * tex_a) * _2171.w, 0.0, 1.0)));\n        if (_2181.z > _2181.x)\n        {\n            float4 param_17 = _2181;\n            float2 param_18 = _2146;\n            float2 param_19 = _1980;\n            float2 param_20 = _2156;\n            float2 param_21 = _2166;\n            float4 _2261 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1990 > 1.5)\n            {\n                float3 param_22 = _2261.xyz;\n                float3 _2271 = fa_dc_to_srgb(param_22);\n                _2265 = _2271;\n            }\n            else\n            {\n                _2265 = _2261.xyz;\n            }\n            float3 _2280 = (_2265 * 2.0) - float3(1.0);\n            float2 _2285 = _2280.xy * _2035.y;\n            float3 _2307 = (fast::normalize(_2063) * _2285.x) + (fast::normalize(_2070) * _2285.y);\n            float3 _2310 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2310, fast::normalize((_2310 * fast::max(_2280.z, 0.0500000007450580596923828125)) + (_2307 - (_2310 * dot(_2310, _2307)))), float3(fast::clamp(_2138 * (_2191 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _8220 = ix < org.x;\n    bool _8229;\n    if (!_8220)\n    {\n        _8229 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8229 = _8220;\n    }\n    bool _8237;\n    if (!_8229)\n    {\n        _8237 = iz < org.y;\n    }\n    else\n    {\n        _8237 = _8229;\n    }\n    bool _8246;\n    if (!_8237)\n    {\n        _8246 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8246 = _8237;\n    }\n    if (_8246)\n    {\n        return 0.0;\n    }\n    int _8256 = ((ix & 31) * 32) + (iz & 31);\n    int _8261 = base + (_8256 >> 2);\n    float4 _8272 = fa_light_tex.read(uint2(int2(_8261 & 1023, _8261 >> 10)), 0);\n    int _8275 = _8256 & 3;\n    float _8279;\n    if (_8275 == 0)\n    {\n        _8279 = _8272.x;\n    }\n    else\n    {\n        float _8287;\n        if (_8275 == 1)\n        {\n            _8287 = _8272.y;\n        }\n        else\n        {\n            float _8295;\n            if (_8275 == 2)\n            {\n                _8295 = _8272.z;\n            }\n            else\n            {\n                _8295 = _8272.w;\n            }\n            _8287 = _8295;\n        }\n        _8279 = _8287;\n    }\n    return float(y < (_8279 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_606.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _8325 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _8330 = _8325.xz - float2(0.5);\n    float2 _8333 = floor(_8330);\n    float2 _8337 = _8330 - _8333;\n    int _8341 = int(_8333.x);\n    int _8345 = int(_8333.y);\n    int _8349 = int(_606.fa_weather3.x);\n    int2 _8357 = int2(int(_606.fa_weather3.y), int(_606.fa_weather3.z));\n    int param = _8341;\n    int param_1 = _8345;\n    float _8365 = _8325.y;\n    float param_2 = _8365;\n    int param_3 = _8349;\n    int2 param_4 = _8357;\n    int _8373 = _8341 + 1;\n    int param_5 = _8373;\n    int param_6 = _8345;\n    float param_7 = _8365;\n    int param_8 = _8349;\n    int2 param_9 = _8357;\n    int _8387 = _8345 + 1;\n    int param_10 = _8341;\n    int param_11 = _8387;\n    float param_12 = _8365;\n    int param_13 = _8349;\n    int2 param_14 = _8357;\n    int param_15 = _8373;\n    int param_16 = _8387;\n    float param_17 = _8365;\n    int param_18 = _8349;\n    int2 param_19 = _8357;\n    float _8417 = _8337.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _8417), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _8417), _8337.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _606)\n{\n    return _606.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _8007 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _8017 = _8007 + float3(dot(_8007, _8007.yzx + float3(33.3300018310546875)));\n    return fract((_8017.x + _8017.y) * _8017.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _8031 = floor(p);\n    float2 _8034 = fract(p);\n    float2 _8042 = (_8034 * _8034) * (float2(3.0) - (_8034 * 2.0));\n    float2 _8047 = mod(_8031, float2(period));\n    float2 _8054 = mod(_8031 + float2(1.0), float2(period));\n    float2 param = _8047;\n    float2 param_1 = float2(_8054.x, _8047.y);\n    float _8066 = _8042.x;\n    float2 param_2 = float2(_8047.x, _8054.y);\n    float2 param_3 = _8054;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8066), mix(fa_hash21(param_2), fa_hash21(param_3), _8066), _8042.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _606)\n{\n    float _8109 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8109 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _8117 = xz * 3.0;\n    float2 _8123 = mod(floor(_8117), float2(3840.0));\n    float2 param = _8123 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _8141 = fract(_8117) - float2(0.5);\n    float2 param_1 = _8123 + float2(3.0);\n    float2 param_2 = _8123 + float2(29.0);\n    float2 _8159 = _8141 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _8123 + float2(17.0);\n    float _8171 = fract((_606.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _8174 = length(_8159);\n    float _8179 = _8174 - (_8171 * 0.3499999940395355224609375);\n    return (_8159 / float2(fast::max(_8174, 9.9999997473787516355514526367188e-05))) * ((sin(_8179 * 70.0) * (((1.0 - _8171) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8179)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_8141.x), abs(_8141.y))))) * _8109);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _8433 = fast::clamp(_606.fa_weather.x, 0.0, 1.0);\n    float wet = _8433;\n    float _8437 = fast::clamp(_606.fa_weather.y, 0.0, 1.0);\n    float snow = _8437;\n    float _8441 = fast::clamp(_606.fa_weather.w, 0.0, 1.0);\n    float pud = _8441;\n    if (((_8433 <= 0.0) && (_8437 <= 0.0)) && (_8441 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8459 = 1.0 - fa_shelter(param, _606, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _8461 = wet;\n    float _8462 = _8461 * _8459;\n    wet = _8462;\n    float _8464 = snow;\n    float _8465 = _8464 * _8459;\n    snow = _8465;\n    float _8467 = pud;\n    float _8468 = _8467 * _8459;\n    pud = _8468;\n    if (((_8462 <= 0.0) && (_8465 <= 0.0)) && (_8468 <= 0.0))\n    {\n        return;\n    }\n    float3 _8483 = s.normal;\n    float _8487 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_8483).y);\n    float _8490 = s.metallic;\n    float _8492 = 1.0 - fast::clamp(_8490, 0.0, 1.0);\n    float _8496 = 1.0 - _8487;\n    float _8497 = wet * _8496;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8497) * _8492));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _8497);\n    float _8520 = (0.300000011920928955078125 * _8497) * _8492;\n    if (_8520 > s.clearcoat)\n    {\n        s.clearcoat = _8520;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8533;\n    if (pud > 0.0)\n    {\n        _8533 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8533 = 0.0;\n    }\n    if (_8533 > 0.0)\n    {\n        float2 _8551 = fa_world_pos.xz + fa_weather_origin(_606);\n        float2 param_1 = _8551 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_8551 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8585 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8533) * _8496;\n        if (_8585 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_8585));\n            float _8600 = fast::clamp(_606.fa_weather2.x, 0.0, 1.0);\n            if (_8600 > 0.0)\n            {\n                float2 param_5 = _8551;\n                float param_6 = _8600;\n                float param_7 = fa_footprint;\n                float2 _8612 = fa_ripples(param_5, param_6, param_7, _606);\n                n += (float3(_8612.x, 0.0, _8612.y) * _8585);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8585));\n            s.metallic *= (1.0 - _8585);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8585);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8585);\n            s.clearcoat = fast::max(s.clearcoat, _8585);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_606.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_8487 * 0.949999988079071044921875));\n    s.metallic *= _8496;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8487);\n    s.clearcoat *= _8496;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _8701 = float(3 << rootLevel);\n    float span = _8701;\n    float3 _8707 = floor(rel / float3(_8701));\n    bool _8710 = any(_8707 < float3(0.0));\n    bool _8718;\n    if (!_8710)\n    {\n        _8718 = any(_8707 >= dims);\n    }\n    else\n    {\n        _8718 = _8710;\n    }\n    if (_8718)\n    {\n        return 0;\n    }\n    int _8738 = int((_8707.x + (dims.x * (_8707.y + (dims.y * _8707.z)))) + 0.5);\n    int param = base + (_8738 / 4);\n    int code = int(fa_light_texel(param, fa_light_tex, fa_shadow_smp)[_8738 & 3]);\n    float3 org = _8707 * span;\n    int _8756 = rootLevel + 2;\n    for (int k = 0; (k < _8756) && (code > 0); k++)\n    {\n        float _8769 = span;\n        float _8770 = _8769 * 0.5;\n        span = _8770;\n        float3 _8772 = org;\n        float3 _8777 = step(_8772 + float3(_8770), rel);\n        org = _8772 + (_8777 * _8770);\n        int _8795 = int(((_8777.x + (2.0 * _8777.y)) + (4.0 * _8777.z)) + 0.5);\n        int param_1 = (base + code) + (_8795 / 4);\n        code = int(fa_light_texel(param_1, fa_light_tex, fa_shadow_smp)[_8795 & 3]);\n    }\n    int _8812;\n    if (code < 0)\n    {\n        _8812 = -code;\n    }\n    else\n    {\n        _8812 = 0;\n    }\n    return _8812;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5569 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5572 = _5569.x;\n    float _5574 = _5569.z;\n    float2 e = float2(_5572, _5574);\n    if (_5569.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5574)) * ((_5572 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5572)) * ((_5574 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _8827 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _8835 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _8843 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _8847 = fast::max(_8827.w, 9.9999997473787516355514526367188e-05);\n    float3 _8855 = (fa_world_pos - _8827.xyz) / float3(_8847);\n    int _8862 = region + int(_8843.x + 0.5);\n    int param_3 = _8862;\n    float3 param_4 = _8855;\n    float3 param_5 = _8835.xyz;\n    int param_6 = int(_8835.w + 0.5);\n    int _8876 = fa_pv_find(param_3, param_4, param_5, param_6, fa_light_tex, fa_shadow_smp);\n    if (_8876 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _8891 = _8855 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _8895 = _8862 + _8876;\n    int param_7 = _8895;\n    float4 _8897 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    bool _8901 = _8897.x < 0.0;\n    int _8904;\n    if (_8901)\n    {\n        _8904 = min(int(_8897.y + 0.5), 8);\n    }\n    else\n    {\n        _8904 = 1;\n    }\n    float _8918 = 0.3257350027561187744140625 * n.y;\n    float _8922 = 0.3257350027561187744140625 * n.z;\n    float _8926 = 0.3257350027561187744140625 * n.x;\n    float _8933 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8940 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8949 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8956 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8969 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _8979 = 8 + int(_8843.w);\n    int _8991;\n    float _9148;\n    float _9161;\n    float _9175;\n    for (int i = 0; i < _8904; i++)\n    {\n        if (_8901)\n        {\n            int param_8 = (_8895 + 1) + (i / 4);\n            _8991 = int(fa_light_texel(param_8, fa_light_tex, fa_shadow_smp)[i & 3]);\n        }\n        else\n        {\n            _8991 = _8876;\n        }\n        float4 brick = _8897;\n        if (_8901)\n        {\n            int param_9 = _8862 + _8991;\n            brick = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        }\n        int _9024 = int(brick.x + 0.5);\n        int _9027 = _9024 & 15;\n        float _9031 = float(1 << _9027);\n        bool _9034 = !_8901;\n        bool _9040;\n        if (_9034)\n        {\n            _9040 = (_9024 & 16) != 0;\n        }\n        else\n        {\n            _9040 = _9034;\n        }\n        bool _9044 = (_9024 & 32) != 0;\n        float3 spot = _8855;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_8901)\n        {\n            float3 _9053 = spot;\n            float3 _9062 = fast::clamp(_9053, brick.yzw, brick.yzw + float3(3.0 * _9031));\n            float _9069 = 1.0 - (length(_9053 - _9062) / _9031);\n            within = _9069;\n            spot = _9062;\n            if (!(_9069 > 0.0))\n            {\n                continue;\n            }\n            float _9079 = 1.0 - within;\n            pull = within / fast::max(_9079 * _9079, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _8847 * _9031;\n            info.x = float(_9027);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _9106 = (spot - brick.yzw) / float3(_9031);\n        float3 _9109 = floor(_9106);\n        float3 _9111 = fast::clamp(_9109, float3(0.0), float3(2.0));\n        float3 _9116 = fast::clamp(_9106 - _9111, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _8979; k++)\n        {\n            float _9134 = float(k & 1);\n            float _9138 = float((k >> 1) & 1);\n            float _9142 = float((k >> 2) & 1);\n            if (_9134 > 0.5)\n            {\n                _9148 = _9116.x;\n            }\n            else\n            {\n                _9148 = 1.0 - _9116.x;\n            }\n            if (_9138 > 0.5)\n            {\n                _9161 = _9116.y;\n            }\n            else\n            {\n                _9161 = 1.0 - _9116.y;\n            }\n            if (_9142 > 0.5)\n            {\n                _9175 = _9116.z;\n            }\n            else\n            {\n                _9175 = 1.0 - _9116.z;\n            }\n            float w = (_9148 * _9161) * _9175;\n            float3 _9189 = _9111 + float3(_9134, _9138, _9142);\n            int _9202 = int(((_9189.x + (4.0 * _9189.y)) + (16.0 * _9189.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_8862 + _8991) + 1) + (_9202 / 4);\n                blocks = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            }\n            int _9222 = int(blocks[_9202 & 3]);\n            if (_9222 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_9222 < 0))\n            {\n                continue;\n            }\n            float2 _9250 = float2(float(_9222 % 102) * 10.0, 1024.0 + (float(_9222 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_9044)\n            {\n                float2 param_11 = _9250 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _9276 = ((_8891 - (brick.yzw + (_9189 * _9031))) * _8847) - moved;\n            float _9279 = length(_9276);\n            if (_9279 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _9288 = _9276 / float3(_9279);\n                float _9295 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_9288, n)) * 0.5);\n                w *= (_9295 * _9295);\n                if (!_9040)\n                {\n                    float3 param_12 = _9288;\n                    float2 param_13 = (_9250 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _9317 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _9324 = fast::min(_9279 / _8843.y, 1.0);\n                    float _9327 = _9317.x;\n                    if (_9324 > _9327)\n                    {\n                        float _9340 = fast::max(_9317.y - (_9327 * _9327), 0.0);\n                        float _9345 = _9324 - _9327;\n                        float _9354 = _9340 / fast::max(_9340 + (_9345 * _9345), 9.9999999600419720025001879548654e-13);\n                        w *= ((_9354 * _9354) * _9354);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _9250 + float2(0.5, 10.5);\n            float4 _9375 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _9250 + float2(1.5, 10.5);\n            float4 _9381 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _9250 + float2(2.5, 10.5);\n            float4 _9387 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _9250 + float2(3.5, 10.5);\n            float4 _9393 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _9250 + float2(4.5, 10.5);\n            float4 _9399 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _9250 + float2(5.5, 10.5);\n            float4 _9406 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _9250 + float2(6.5, 10.5);\n            here += ((((((((((_9375.xyz * 0.2820948064327239990234375) + (float3(_9375.w, _9381.xy) * _8918)) + (float3(_9381.zw, _9387.x) * _8922)) + (_9387.yzw * _8926)) + (_9393.xyz * _8933)) + (float3(_9393.w, _9399.xy) * _8940)) + (float3(_9399.zw, _9406.x) * _8949)) + (_9406.yzw * _8956)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _8969)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _9499 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_9499 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_9499 / total));\n        weights += _9499;\n        if (_9034 || (_9499 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9109, float3(1.0)), 2.0);\n        }\n        if (_8901 && (_9499 > strongest))\n        {\n            strongest = _9499;\n            spacing = _8847 * _9031;\n            info.x = float(_9027);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _8843.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _9573 = !moving;\n    bool _9580;\n    if (_9573)\n    {\n        _9580 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9580 = _9573;\n    }\n    if (_9580)\n    {\n        return;\n    }\n    float4 _9585 = slot;\n    float _9587 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9585;\n    spacing = _9587;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _9596 = left * layer.w;\n    bool _9599 = !(left > 0.001000000047497451305389404296875);\n    bool _9606;\n    if (!_9599)\n    {\n        _9606 = !(_9596 > 0.0);\n    }\n    else\n    {\n        _9606 = _9599;\n    }\n    if (_9606)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9596);\n    left -= _9596;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _9624 = int(_606.fa_pv.x + 0.5);\n    int _9629 = int(_606.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _9629) && (i < 8); i++)\n    {\n        int param = _9624;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _9672 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _9672;\n        if (!(_9672.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_9629 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_param_color(thread const float3& c, constant fa_mesh_fs_params& _606)\n{\n    float3 _580 = fast::max(c, float3(0.0));\n    return select(c, mix(powr((_580 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _580 * float3(0.077399380505084991455078125), step(_580, float3(0.040449999272823333740234375))), bool3(_606.fa_retro.z > 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_count(thread int& fa_cl_ndir, thread int& fa_cl_local)\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_no_light()\n{\n    return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, 0 };\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_606.fa_cl_info.x) + int(_606.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _606, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _606)\n{\n    return li * ((_606.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _6089;\n    if (fa_lm.z > 0.5)\n    {\n        _6089 = 0.0;\n    }\n    else\n    {\n        _6089 = (1.0 - fast::clamp(_606.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _6105 = _606.fa_gi_px.y > 0.5;\n    if ((_6089 >= 1.0) && (!_6105))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _606) + 3;\n    float4 _6120 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    bool _6135;\n    if (_6105)\n    {\n        _6135 = (int(_6120.y + 0.5) & (int(_606.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _6135 = _6105;\n    }\n    if (_6135)\n    {\n        return 0.0;\n    }\n    bool _6140 = _6089 < 1.0;\n    bool _6146;\n    if (_6140)\n    {\n        _6146 = _6120.w > 0.5;\n    }\n    else\n    {\n        _6146 = _6140;\n    }\n    return _6146 ? _6089 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _899 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _912 = (c - (ru * hx)) - p;\n        float3 _918 = ru * (2.0 * hx);\n        float _924 = fast::max(dot(_918, _918), 9.9999999392252902907785028219223e-09);\n        float _928 = dot(_912, _918);\n        float t = fast::clamp((-_928) / _924, 0.0, 1.0);\n        if (_899)\n        {\n            float _943 = dot(r, _918);\n            float _949 = _924 - (_943 * _943);\n            if (abs(_949) > (9.9999997473787516355514526367188e-06 * _924))\n            {\n                t = fast::clamp(((dot(r, _912) * _943) - _928) / _949, 0.0, 1.0);\n            }\n        }\n        return (p + _912) + (_918 * t);\n    }\n    float3 q = p;\n    float _981 = dot(r, axis);\n    bool _989;\n    if (_899)\n    {\n        _989 = abs(_981) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _989 = _899;\n    }\n    if (_989)\n    {\n        float _999 = dot(c - p, axis) / _981;\n        if (_999 > 0.0)\n        {\n            q = p + (r * _999);\n        }\n    }\n    float3 _1012 = q - c;\n    float2 xy = float2(dot(_1012, ru), dot(_1012, uu));\n    if (shape > 0.5)\n    {\n        float _1027 = length(xy);\n        if (_1027 > hx)\n        {\n            xy *= (hx / _1027);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _622 = abs(d);\n    float _624 = _622.x;\n    float _626 = _622.y;\n    bool _627 = _624 >= _626;\n    bool _635;\n    if (_627)\n    {\n        _635 = _624 >= _622.z;\n    }\n    else\n    {\n        _635 = _627;\n    }\n    int _636;\n    if (_635)\n    {\n        _636 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _649;\n        if (_626 >= _622.z)\n        {\n            _649 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _649 = (d.z > 0.0) ? 4 : 5;\n        }\n        _636 = _649;\n    }\n    return _636;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _819 = dot(d, right);\n    float _823 = dot(d, up);\n    float _834;\n    if (((_819 * _819) + (_823 * _823)) > 1.0000000133514319600180897396058e-10)\n    {\n        _834 = precise::atan2(_823, _819) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _834 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_834 - floor(_834)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1065 = fa_light_base(param, _606);\n    bool _1069 = _606.fa_ambient.w > 4.5;\n    int param_1 = _1065;\n    float4 _1073 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1065 + 1;\n    float4 _1078 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1081 = _1078.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1091 = _1069 && (_1081 > 2.5);\n    fa_light_is_area = _1091;\n    bool _1093 = _1081 < 0.5;\n    float3 l;\n    if (_1093)\n    {\n        l = fast::normalize(_1073.xyz);\n        if (_1069)\n        {\n            int param_3 = _1065 + 6;\n            float4 _1107 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1107.z > 0.5)\n            {\n                int param_4 = _1065 + 4;\n                float4 _1117 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1065 + 5;\n                float4 _1122 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1107.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1117.xyz) * _1117.w, (-dot(world_pos, _1122.xyz)) * _1122.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1152 = _1073.xyz;\n        float3 _1154 = _1152 - world_pos;\n        float3 to_light = _1154;\n        float _1157 = length(_1154);\n        float reach = _1157;\n        bool front = true;\n        if (_1091)\n        {\n            int param_8 = _1065 + 7;\n            reach = fast::max(_1157 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1065 + 4;\n            float4 _1181 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1065 + 5;\n            float4 _1186 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1065 + 6;\n            float4 _1191 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1192 = _1191.w;\n            int param_12 = _1065 + 2;\n            float3 _1199 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1201 = _1192 > 1.5;\n            bool _1209;\n            if (!_1201)\n            {\n                _1209 = dot(_1199, to_light) < 0.0;\n            }\n            else\n            {\n                _1209 = _1201;\n            }\n            front = _1209;\n            float3 r = float3(0.0);\n            bool _1215 = _606.fa_stereo_px.x > 0.0;\n            bool _1226;\n            if (_1215)\n            {\n                _1226 = gl_FragCoord.x >= _606.fa_stereo_px.x;\n            }\n            else\n            {\n                _1226 = _1215;\n            }\n            float4 _1227;\n            if (_1226)\n            {\n                _1227 = _606.fa_camera_pos_r;\n            }\n            else\n            {\n                _1227 = _606.fa_camera_pos;\n            }\n            float3 _1240 = _1227.xyz - world_pos;\n            bool _1244 = dot(n, n) > 0.5;\n            bool _1252;\n            if (_1244)\n            {\n                _1252 = dot(_1240, _1240) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1252 = _1244;\n            }\n            if (_1252)\n            {\n                r = reflect(-fast::normalize(_1240), fast::normalize(n));\n            }\n            float3 param_13 = _1152;\n            float3 param_14 = _1199;\n            float3 param_15 = _1181.xyz;\n            float3 param_16 = _1186.xyz;\n            float param_17 = _1181.w;\n            float param_18 = _1186.w;\n            float param_19 = _1192;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1288 = length(to_light);\n        dist = _1288;\n        l = to_light / float3(fast::max(_1288, 9.9999997473787516355514526367188e-05));\n        float _1302 = reach / fast::max(_1073.w, 0.001000000047497451305389404296875);\n        float _1308 = fast::clamp(1.0 - (_1302 * _1302), 0.0, 1.0);\n        float _1310;\n        if (front)\n        {\n            _1310 = _1308 * _1308;\n        }\n        else\n        {\n            _1310 = 0.0;\n        }\n        atten = _1310;\n        bool _1321 = _1081 < 2.5;\n        if ((_1081 > 1.5) && _1321)\n        {\n            int param_22 = _1065 + 2;\n            float4 _1329 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1339 = _1329.w;\n            int param_23 = _1065 + 3;\n            float4 _1344 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1345 = _1344.x;\n            float cos_inner = _1345;\n            if (_1345 > 1.5)\n            {\n                cos_inner = mix(_1339, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1339, cos_inner, dot(-l, fast::normalize(_1329.xyz)));\n        }\n        if (_1069 && (_1081 < 1.5))\n        {\n            int param_24 = _1065 + 6;\n            float4 _1369 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1369.z > 0.5)\n            {\n                float3 _1377 = -to_light;\n                int param_25 = _1065 + 4;\n                int param_26 = _1065 + 5;\n                float3 _1391 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1395 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1404 = float3(dot(_1377, _1391), dot(_1377, _1395), dot(_1377, cross(_1391, _1395)));\n                float3 param_27 = _1404;\n                int _1408 = fa_cube_face(param_27);\n                int param_28 = _1408;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1435 = float2(dot(_1404, cross(param_29, param_30)), dot(_1404, param_30)) / float2(fast::max(dot(_1404, param_29), 9.9999997473787516355514526367188e-05));\n                int _1439 = _1408 / 3;\n                float2 param_31 = _1369.xy + (float2(float(_1408 - (_1439 * 3)), float(_1439)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1435.x), 0.5 - (0.5 * _1435.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1065 + 7;\n            float4 _1469 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1469.z > 0.5)\n            {\n                int param_34 = _1065 + 2;\n                int param_35 = _1065 + 4;\n                int param_36 = _1065 + 5;\n                float2 param_37 = _1469.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1069 && _1321)\n            {\n                int param_42 = _1065 + 6;\n                float4 _1516 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1065 + 7;\n                float4 _1521 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1524 = _1516.z > 0.5;\n                bool _1531;\n                if (!_1524)\n                {\n                    _1531 = _1521.z > 0.5;\n                }\n                else\n                {\n                    _1531 = _1524;\n                }\n                if (_1531)\n                {\n                    int param_44 = _1065 + 2;\n                    float4 _1538 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1542 = fast::normalize(_1538.xyz);\n                    int param_45 = _1065 + 4;\n                    float4 _1547 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1065 + 5;\n                    float4 _1552 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1524)\n                    {\n                        float3 _1560 = -to_light;\n                        float _1567 = _1538.w;\n                        float _1583 = 0.5 / fast::max(dot(_1560, _1542) * (sqrt(fast::max(1.0 - (_1567 * _1567), 0.0)) / fast::max(_1567, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1516.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1560, _1547.xyz) * _1583), 0.5 - (dot(_1560, _1552.xyz) * _1583));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1521.z > 0.5)\n                    {\n                        float2 param_49 = _1521.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1542;\n                        float3 param_52 = _1547.xyz;\n                        float3 param_53 = _1552.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11477 = _1078.xyz * atten;\n    if (_1069)\n    {\n        _11477 *= fa_light_tint;\n    }\n    int _1652;\n    if (_1093)\n    {\n        _1652 = 0;\n    }\n    else\n    {\n        _1652 = ((_1081 > 1.5) && (_1081 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _11477, atten, 1.0, dist, _1652 };\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_unshadowed(thread const int& n, thread const SurfaceInput& i, thread float& fa_pv_cover, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    bool _6216 = n < 0;\n    bool _6223;\n    if (!_6216)\n    {\n        _6223 = n >= fa_light_count(fa_cl_ndir, fa_cl_local);\n    }\n    else\n    {\n        _6223 = _6216;\n    }\n    if (_6223)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _6231 = fa_cl_light(param, _606, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n    int param_1 = _6231;\n    float _6235 = fa_baked_keep(param_1, fa_pv_cover, _606, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_6235 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _6231;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _6251 = fa_light_sample_n(param_2, param_3, param_4, _606, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    return LightSample{ _6251.direction, _6251.color * _6235, _6251.attenuation * _6235, _6251.shadow, _6251._distance, _6251.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2401)\n{\n    float _2389;\n    if (i == 0)\n    {\n        _2389 = _2401.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2407;\n        if (i == 1)\n        {\n            _2407 = _2401.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2415;\n            if (i == 2)\n            {\n                _2415 = _2401.fa_shadow_split.z;\n            }\n            else\n            {\n                _2415 = _2401.fa_shadow_split.w;\n            }\n            _2407 = _2415;\n        }\n        _2389 = _2407;\n    }\n    return _2389;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2401)\n{\n    int param = (int(_2401.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2401)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _2858 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2401);\n    int _2861 = entry & 3;\n    float _2864;\n    if (_2861 == 0)\n    {\n        _2864 = _2858.x;\n    }\n    else\n    {\n        float _2872;\n        if (_2861 == 1)\n        {\n            _2872 = _2858.y;\n        }\n        else\n        {\n            float _2880;\n            if (_2861 == 2)\n            {\n                _2880 = _2858.z;\n            }\n            else\n            {\n                _2880 = _2858.w;\n            }\n            _2872 = _2880;\n        }\n        _2864 = _2872;\n    }\n    return _2864;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2401)\n{\n    float _2907 = 0.125 * exp2(float(level0));\n    float _2913 = exp2(float(got - level0));\n    float _2936 = _2907 * _2913;\n    return float4(_2401.fa_vsm_win[got].xy + (floor((page + floor(((_2401.fa_vsm_win[level0].xy - _2401.fa_vsm_win[got].xy) / float2(_2907)) + float2(0.5))) / float2(_2913)) * _2936), _2936, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2401)\n{\n    float _2955 = 0.125 * exp2(float(level0));\n    float2 _2964 = floor((at - _2401.fa_vsm_win[level0].xy) / float2(_2955));\n    float _2966 = _2964.x;\n    bool _2967 = _2966 < 0.0;\n    bool _2974;\n    if (!_2967)\n    {\n        _2974 = _2964.y < 0.0;\n    }\n    else\n    {\n        _2974 = _2967;\n    }\n    bool _2981;\n    if (!_2974)\n    {\n        _2981 = _2966 >= 64.0;\n    }\n    else\n    {\n        _2981 = _2974;\n    }\n    bool _2988;\n    if (!_2981)\n    {\n        _2988 = _2964.y >= 64.0;\n    }\n    else\n    {\n        _2988 = _2981;\n    }\n    if (_2988)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3004 = (int2(_2401.fa_vsm_win[level0].zw + float2(0.5)) + int2(_2964)) & int2(63);\n    int param = level0;\n    int param_1 = (_3004.y * 64) + _3004.x;\n    float _3016 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2401);\n    if (_3016 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3028 = (int(_3016 + 0.5) >> 14) & 15;\n    if (_3028 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3028;\n        float2 param_4 = _2964;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2401).xyz, _3016);\n    }\n    return float4(_2401.fa_vsm_win[level0].xy + (_2964 * _2955), _2955, _3016);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2401)\n{\n    int _3065 = int(found.w + 0.5);\n    int _3073 = (_3065 & 16383) - 1;\n    int _3079 = int(_2401.fa_vsm_az.w + 0.5);\n    float _3083 = found.z * 0.0078125;\n    float _3088;\n    if (_2401.fa_shadow_bias.y > 0.0)\n    {\n        _3088 = _2401.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3088 = found.z * 0.01171875;\n    }\n    float _3101 = _3088 * b.z;\n    int _3127 = _3073 / _3079;\n    float2 _3138 = float2(float(_3073 - (_3127 * _3079)), float(_3127)) * 136.0;\n    uv = ((_3138 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3101)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2401.fa_vsm_atlas.xy;\n    rect = float4((_3138 + float2(0.5)) / _2401.fa_vsm_atlas.xy, (_3138 + float2(135.5)) / _2401.fa_vsm_atlas.xy);\n    float _3172 = fast::max(_2401.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3177;\n    if (_2401.fa_shadow_bias.x > 0.0)\n    {\n        _3177 = _2401.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3177 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3101)) - _2401.fa_vsm_ax.w) * _2401.fa_vsm_ay.w, 0.0, 1.0) - ((_3177 * (1.0 + (0.5 * b.w))) / _3172), _3083, _3172, ((_3083 * fast::min(b.w, 3.0)) * 0.5) / _3172);\n    fa_vsm_fresh = float(_3065 >> 18);\n    return (_3065 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2401)\n{\n    float _2705 = fast::max(_2401.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2710 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2716 = sqrt(1.0 - (_2710 * _2710));\n    float _2724 = fast::min(_2716 / fast::max(_2710, 0.20000000298023223876953125), 4.0);\n    float _2729;\n    if (_2401.fa_shadow_bias.y > 0.0)\n    {\n        _2729 = _2401.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2729 = 1.5 * _2401.fa_shadow_info[ci].x;\n    }\n    float4 _2754 = _2401.fa_shadow_mat[ci] * float4(world + (n * (_2729 * _2716)), 1.0);\n    rect = _2401.fa_shadow_rect[ci];\n    uv = _2754.xy;\n    z = float4(0.0);\n    float _2762 = _2754.x;\n    bool _2765 = _2762 < rect.x;\n    bool _2774;\n    if (!_2765)\n    {\n        _2774 = _2762 > rect.z;\n    }\n    else\n    {\n        _2774 = _2765;\n    }\n    bool _2783;\n    if (!_2774)\n    {\n        _2783 = _2754.y < rect.y;\n    }\n    else\n    {\n        _2783 = _2774;\n    }\n    bool _2792;\n    if (!_2783)\n    {\n        _2792 = _2754.y > rect.w;\n    }\n    else\n    {\n        _2792 = _2783;\n    }\n    bool _2799;\n    if (!_2792)\n    {\n        _2799 = _2754.z > 1.0;\n    }\n    else\n    {\n        _2799 = _2792;\n    }\n    if (_2799)\n    {\n        return false;\n    }\n    float _2808;\n    if (_2401.fa_shadow_bias.x > 0.0)\n    {\n        _2808 = _2401.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2808 = 1.5 * _2401.fa_shadow_info[ci].x;\n    }\n    z = float4(_2754.z - ((_2808 * (1.0 + (0.5 * _2724))) / _2705), _2401.fa_shadow_info[ci].x, _2705, ((_2401.fa_shadow_info[ci].x * fast::min(_2724, 3.0)) * 0.5) / _2705);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2448 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2452;\n    if (conv.x < 0.5)\n    {\n        _2452 = _2448;\n    }\n    else\n    {\n        _2452 = (conv.y * conv.z) / (conv.z - (_2448 * (conv.z - conv.y)));\n    }\n    return _2452;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _606, thread float4& gl_FragCoord)\n{\n    float _2350;\n    if (gl_FragCoord.x >= _606.fa_stereo_px.x)\n    {\n        _2350 = _606.fa_stereo_px.x;\n    }\n    else\n    {\n        _2350 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2350, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _606, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2401, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2498 = fa_shadow_noise(_606, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2504 = float2(cos(_2498), sin(_2498));\n    float2 dir = _2504;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2513;\n        if (k < 0.0)\n        {\n            _2513 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2513 = k;\n        }\n        float _2536 = fast::clamp((_2513 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2554 = sqrt((float(i) + 0.5) * 0.0625) * _2536;\n            float2 param_3 = uv + (dir * (_2401.fa_shadow_bias.zw * _2554));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2568 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2568 < (zr - (_2554 * plane)))\n            {\n                sum += _2568;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2596 = sum / cnt;\n        float _2606;\n        if (k < 0.0)\n        {\n            _2606 = (-k) / fast::max(_2596, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2606 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2596, 0.0) * unit) * _2606) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2504;\n    }\n    float lit = 0.0;\n    int _2640 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2640; i_1++)\n    {\n        float _2659 = sqrt((float(i_1) + 0.5) / float(_2640)) * radius;\n        float2 param_7 = uv + (dir * (_2401.fa_shadow_bias.zw * _2659));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2659 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2640);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2401, texture2d<float> fa_shadow_tex)\n{\n    if (_606.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4161 = int(_2401.fa_shadow_cfg.x + 0.5);\n    if (_4161 < 1)\n    {\n        return 1.0;\n    }\n    bool _4170 = _2401.fa_shadow_lcfg.y > 0.5;\n    float _4180 = dot(world - _2401.fa_shadow_eye.xyz, _2401.fa_shadow_fwd.xyz);\n    float _4183;\n    if (_4170)\n    {\n        _4183 = _2401.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4161 - 1;\n        _4183 = fa_shadow_split_at(param, _2401);\n    }\n    if (_4180 > _4183)\n    {\n        return 1.0;\n    }\n    int _4205 = int(_2401.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4170)\n    {\n        int _4222 = int(_2401.fa_vsm_sel.w + 0.5);\n        float _4237 = log2(fast::max(((_2401.fa_vsm_sel.x * _4180) + _2401.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2401.fa_vsm_sel.z;\n        int _4242 = clamp(int(floor(_4237)), 0, _4222);\n        own = _4242;\n        if (((_2401.fa_shadow_cfg.y > 0.0) && (_4237 > 0.0)) && (_4242 < _4222))\n        {\n            t = fast::clamp((fract(_4237) - (1.0 - _2401.fa_shadow_cfg.y)) / _2401.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4267 = (_4205 == 2) && (own < _4222);\n        wide = _4267;\n        int _4269;\n        if (_4267)\n        {\n            _4269 = min((own + 2), _4222);\n        }\n        else\n        {\n            _4269 = own;\n        }\n        m = _4269;\n        end = _4222 + 1;\n        tries = _4222 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4285 = _4161 > 1;\n        bool _4292;\n        if (_4285)\n        {\n            _4292 = _4180 > _2401.fa_shadow_split.x;\n        }\n        else\n        {\n            _4292 = _4285;\n        }\n        if (_4292)\n        {\n            m = 1;\n        }\n        bool _4296 = _4161 > 2;\n        bool _4303;\n        if (_4296)\n        {\n            _4303 = _4180 > _2401.fa_shadow_split.y;\n        }\n        else\n        {\n            _4303 = _4296;\n        }\n        if (_4303)\n        {\n            m = 2;\n        }\n        bool _4307 = _4161 > 3;\n        bool _4314;\n        if (_4307)\n        {\n            _4314 = _4180 > _2401.fa_shadow_split.z;\n        }\n        else\n        {\n            _4314 = _4307;\n        }\n        if (_4314)\n        {\n            m = 3;\n        }\n        int _4318 = min(_4161, 4);\n        end = _4318;\n        tries = _4318;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4170)\n    {\n        pa = float4(dot(world, _2401.fa_vsm_ax.xyz), dot(world, _2401.fa_vsm_ay.xyz), dot(n, _2401.fa_vsm_ax.xyz), dot(n, _2401.fa_vsm_ay.xyz));\n        float _4354 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4360 = sqrt(1.0 - (_4354 * _4354));\n        pb = float4(dot(world, _2401.fa_vsm_az.xyz), dot(n, _2401.fa_vsm_az.xyz), _4360, fast::min(_4360 / fast::max(_4354, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4453;\n    int _4524;\n    float _4552;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4170)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4407 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2401);\n            float _4409 = _4407.w;\n            bool _4410 = _4409 >= 0.0;\n            has = _4410;\n            none = (_4409 > (-1.5)) && (!_4410);\n            if (_4410)\n            {\n                float4 param_3 = _4407;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4430 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2401);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4430;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4446 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2401);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4446;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4453 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4453 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4205;\n            float param_25 = _2401.fa_shadow_cfg.w;\n            float param_26 = _4453;\n            float _4495 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _606, fa_shadow_smp, gl_FragCoord, _2401, fa_shadow_tex);\n            v = _4495;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4524 = end;\n            }\n            else\n            {\n                _4524 = m + 1;\n            }\n            m = _4524;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4170)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2401.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4552 = fa_shadow_split_at(param_27, _2401);\n                }\n                else\n                {\n                    _4552 = _2401.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4571 = _2401.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2401) - _4552, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4180 - (fa_shadow_split_at(param_29, _2401) - _4571)) / _4571, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4170)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4170)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4620 = fast::max(_2401.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2401.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4180 - (_2401.fa_shadow_split.x - _4620)) / _4620, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4641;\n        if ((found + 1) < _4161)\n        {\n            _4641 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4641 = 1.0;\n        }\n        s = mix(s, _4641, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2401, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _4830 = _606.fa_ct_b.y > 0.5;\n    bool _4836;\n    if (_4830)\n    {\n        _4836 = _606.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4836 = _4830;\n    }\n    if (_4836)\n    {\n        float _4850 = dot(_606.fa_ct_fwd.xyz, fa_world_pos) + _606.fa_ct_fwd.w;\n        float4 _4858 = float4(fa_world_pos, 1.0);\n        float _4864 = dot(_606.fa_ct_vpw, _4858);\n        if (_4864 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _4883 = float2(dot(_606.fa_ct_vpx, _4858), dot(_606.fa_ct_vpy, _4858)) / float2(_4864);\n            float _4888 = (_4883.x * 0.5) + 0.5;\n            float _4892;\n            if (_606.fa_ct_a.y > 0.5)\n            {\n                _4892 = (_4883.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4892 = 0.5 - (_4883.y * 0.5);\n            }\n            bool _4908 = _4888 >= 0.0;\n            bool _4914;\n            if (_4908)\n            {\n                _4914 = _4888 < 1.0;\n            }\n            else\n            {\n                _4914 = _4908;\n            }\n            bool _4920;\n            if (_4914)\n            {\n                _4920 = _4892 >= 0.0;\n            }\n            else\n            {\n                _4920 = _4914;\n            }\n            bool _4926;\n            if (_4920)\n            {\n                _4926 = _4892 < 1.0;\n            }\n            else\n            {\n                _4926 = _4920;\n            }\n            if (_4926)\n            {\n                int2 _4942 = clamp(int2(float2(_4888, _4892) * _606.fa_ct_a.zw), int2(0), int2(_606.fa_ct_a.zw) - int2(1));\n                float4 _4950 = fa_screen_tex.read(uint2(_4942), 0);\n                bool _4953 = _4950.w > 0.5;\n                bool _4969;\n                if (_4953)\n                {\n                    _4969 = abs(_4850 - _4950.x) <= (((0.00200000009499490261077880859375 * _4850) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4969 = _4953;\n                }\n                if (_4969)\n                {\n                    rt_hit = true;\n                    rt_vis = _4950.y;\n                    if (_606.fa_ct_b.y > 1.5)\n                    {\n                        float4 _4989 = fa_screen_tex.read(uint2((_4942 + int2(int(_606.fa_ct_a.z), 0))), 0);\n                        float _4990 = _4989.x;\n                        if (_4990 < 16777214.0)\n                        {\n                            float param = _4990;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5003 = _606.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _5003)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5016 = fa_shadow_sun(param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _606, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2401, fa_shadow_tex);\n        sun = _5016;\n    }\n    if (rt_hit)\n    {\n        float _5021;\n        if (_5003)\n        {\n            _5021 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5021 = rt_vis;\n        }\n        return _5021;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _5039 = clamp(p, int2(0), size - int2(1));\n    float4 _5046 = fa_screen_tex.read(uint2(_5039), 0);\n    bool _5049 = _5046.w > 0.5;\n    bool _5059;\n    if (_5049)\n    {\n        _5059 = abs(d - _5046.x) <= tol;\n    }\n    else\n    {\n        _5059 = _5049;\n    }\n    if (_5059)\n    {\n        best = fast::min(best, mod(floor(_5046.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5039;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2401)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3236 = int(face.y + 0.5);\n    int _3247 = 32 >> _3236;\n    int _3250 = 32 >> ((want < _3236) ? _3236 : want);\n    int n = _3250;\n    float2 _3262 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3274 = int2(fast::clamp(floor(_3262 * float(_3250)), float2(0.0), float2(float(_3250 - 1))));\n    int2 page = _3274;\n    int _3292 = (((((_3247 * _3247) - (_3250 * _3250)) * 4) / 3) + (_3274.y * _3250)) + _3274.x;\n    int param = int(face.x + 0.5) + (_3292 >> 2);\n    float4 _3302 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3305 = _3292 & 3;\n    float _3309;\n    if (_3305 == 0)\n    {\n        _3309 = _3302.x;\n    }\n    else\n    {\n        float _3317;\n        if (_3305 == 1)\n        {\n            _3317 = _3302.y;\n        }\n        else\n        {\n            float _3325;\n            if (_3305 == 2)\n            {\n                _3325 = _3302.z;\n            }\n            else\n            {\n                _3325 = _3302.w;\n            }\n            _3317 = _3325;\n        }\n        _3309 = _3317;\n    }\n    if (_3309 < 0.5)\n    {\n        return -1;\n    }\n    int _3344 = int(_3309 + 0.5);\n    int _3348 = (_3344 >> 14) & 15;\n    int _3350 = 32 >> _3348;\n    n = _3350;\n    float _3353 = float(_3350);\n    page = int2(fast::clamp(floor(_3262 * _3353), float2(0.0), float2(float(_3350 - 1))));\n    int _3365 = (_3344 & 16383) - 1;\n    int _3370 = int(_2401.fa_vsm_az.w + 0.5);\n    float _3381 = ((2.0 * face.z) * q.z) / (_3353 * 128.0);\n    float _3386;\n    if (biases.y > 0.0)\n    {\n        _3386 = biases.y;\n    }\n    else\n    {\n        _3386 = 1.5 * _3381;\n    }\n    float3 _3400 = q + (dq * _3386);\n    float _3408 = _3400.z;\n    int _3428 = _3365 / _3370;\n    float2 _3438 = float2(float(_3365 - (_3428 * _3370)), float(_3428)) * 136.0;\n    uv = ((_3438 + float2(4.0)) + fast::clamp(((((_3400.xy / float2((2.0 * face.z) * fast::max(_3408, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2401.fa_vsm_atlas.xy;\n    rect = float4((_3438 + float2(0.5)) / _2401.fa_vsm_atlas.xy, (_3438 + float2(135.5)) / _2401.fa_vsm_atlas.xy);\n    float _3468;\n    if (biases.x > 0.0)\n    {\n        _3468 = biases.x;\n    }\n    else\n    {\n        _3468 = 1.5 * _3381;\n    }\n    z = float4(_3408 - (_3468 * (1.0 + (0.5 * biases.z))), _3381, (_3381 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3344 >> 18);\n    return _3348;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2401, texture2d<float> fa_shadow_tex)\n{\n    bool _3502 = _606.fa_pbr.z < 0.5;\n    bool _3509;\n    if (!_3502)\n    {\n        _3509 = _2401.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3509 = _3502;\n    }\n    if (_3509)\n    {\n        return 1.0;\n    }\n    int param = (int(_2401.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3522 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3523 = _3522.x;\n    if (_3523 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3532 = int(_3523 + 0.5);\n    int param_1 = _3532;\n    float4 _3536 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3532 + 1;\n    float4 _3541 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3544 = _3536.y;\n    if (_3544 > 0.0)\n    {\n        float _3561 = 1.0 - smoothstep(0.75 * _3544, _3544, length(world - _2401.fa_shadow_eye.xyz));\n        fade = _3561;\n        if (_3561 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3569 = _3536.x;\n    bool _3570 = _3569 > 2.5;\n    int face = 0;\n    bool _3574 = _3569 > 3.5;\n    bool _3586;\n    if (!_3574)\n    {\n        bool _3579 = !_3570;\n        bool _3585;\n        if (_3579)\n        {\n            _3585 = _3569 > 1.5;\n        }\n        else\n        {\n            _3585 = _3579;\n        }\n        _3586 = _3585;\n    }\n    else\n    {\n        _3586 = _3574;\n    }\n    if (_3586)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3600 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3606 = sqrt(1.0 - (_3600 * _3600));\n    int _3611 = int(_3536.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3570)\n    {\n        int param_4 = _3532 + 2;\n        float4 _3630 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3532 + 3) + face;\n        float4 _3637 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3637.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3648 = world - lpos;\n        float3 axis;\n        if (_3574)\n        {\n            int param_6 = face;\n            float3 param_7 = _3648;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3606;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3532 + 4;\n            float3 _3678 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3532 + 5;\n            float3 _3684 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3532 + 6;\n            float3 _3690 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3648, _3678), dot(_3648, _3684), dot(_3648, _3690));\n            float3 _3710 = float3(dot(n, _3678), dot(n, _3684), dot(n, _3690));\n            axis = _3710;\n            dq = _3710 * _3606;\n        }\n        planes = _3630.xy;\n        bool _3720 = q.z < _3630.x;\n        bool _3729;\n        if (!_3720)\n        {\n            _3729 = q.z > planes.y;\n        }\n        else\n        {\n            _3729 = _3720;\n        }\n        bool _3742;\n        if (!_3729)\n        {\n            _3742 = abs(q.x) > (_3630.w * q.z);\n        }\n        else\n        {\n            _3742 = _3729;\n        }\n        bool _3755;\n        if (!_3742)\n        {\n            _3755 = abs(q.y) > (_3630.w * q.z);\n        }\n        else\n        {\n            _3755 = _3742;\n        }\n        if (_3755)\n        {\n            return 1.0;\n        }\n        float _3762 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3541.xy, fast::min(sqrt(1.0 - (_3762 * _3762)) / fast::max(abs(dot(n, _3648)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3637.xy, _3630.w, 0.0);\n        int _3835 = clamp(int(floor(log2(fast::max(fast::max((_2401.fa_vsm_sel.x * dot(world - _2401.fa_shadow_eye.xyz, _2401.fa_shadow_fwd.xyz)) + _2401.fa_vsm_sel.y, 0.0) / fast::max(_3630.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3541.z)), int(_3637.z + 0.5), 5);\n        own = _3835;\n        bool _3840 = (_3611 == 2) && (_3835 < 5);\n        wide = _3840;\n        tries = _3840 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3849 = (_3532 + 2) + (face * 6);\n        int param_15 = _3849;\n        int param_16 = _3849 + 1;\n        int param_17 = _3849 + 3;\n        float4 _3863 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _3849 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _3849 + 5;\n        float4 _3872 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _3884 = _3872.x * fast::max(dot(_3863, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3901 = fast::clamp(dot(n, _3863.xyz), -1.0, 1.0);\n        float _3920 = fast::min(sqrt(1.0 - (_3901 * _3901)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_3863, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3923 = _3541.y;\n        float _3925;\n        if (_3923 > 0.0)\n        {\n            _3925 = _3923;\n        }\n        else\n        {\n            _3925 = 1.5 * _3884;\n        }\n        float4 _3945 = float4(world + (n * (_3925 * _3606)), 1.0);\n        float _3949 = dot(_3863, _3945);\n        if (_3949 < _3872.y)\n        {\n            return 1.0;\n        }\n        float2 _3966 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _3945), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _3945)) / float2(_3949);\n        uv = _3966;\n        bool _3971 = _3966.x < rect.x;\n        bool _3980;\n        if (!_3971)\n        {\n            _3980 = uv.x > rect.z;\n        }\n        else\n        {\n            _3980 = _3971;\n        }\n        bool _3989;\n        if (!_3980)\n        {\n            _3989 = uv.y < rect.y;\n        }\n        else\n        {\n            _3989 = _3980;\n        }\n        bool _3998;\n        if (!_3989)\n        {\n            _3998 = uv.y > rect.w;\n        }\n        else\n        {\n            _3998 = _3989;\n        }\n        if (_3998)\n        {\n            return 1.0;\n        }\n        float _4004 = _3541.x;\n        float _4006;\n        if (_4004 > 0.0)\n        {\n            _4006 = _4004;\n        }\n        else\n        {\n            _4006 = 1.5 * _3884;\n        }\n        z = float4(_3949 - (_4006 * (1.0 + (0.5 * _3920))), _3884, (_3884 * fast::min(_3920, 3.0)) * 0.5, 0.0);\n        planes = _3872.yz;\n    }\n    float s = -1.0;\n    int _4046;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4078;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3570)\n        {\n            if (wide)\n            {\n                _4046 = min((own + 2), 5);\n            }\n            else\n            {\n                _4046 = own;\n            }\n            int param_20 = _4046;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4067 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2401);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4067;\n            if (_4067 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4078 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4078 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3611;\n        float param_37 = _3536.w;\n        float param_38 = _4078;\n        float _4121 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _606, fa_shadow_smp, gl_FragCoord, _2401, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4121 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4121;\n        if (_3570)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4141;\n    if (s < 0.0)\n    {\n        _4141 = 1.0;\n    }\n    else\n    {\n        _4141 = mix(1.0, s, fade);\n    }\n    return _4141;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2401, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _5079 = _606.fa_ct_b.w > 0.5;\n    bool _5085;\n    if (_5079)\n    {\n        _5085 = _606.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5085 = _5079;\n    }\n    bool _5091;\n    if (_5085)\n    {\n        _5091 = _2401.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5091 = _5085;\n    }\n    if (_5091)\n    {\n        int param = (int(_2401.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5103 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5104 = _5103.z;\n        if (_5104 > 0.5)\n        {\n            traced = true;\n            float _5117 = dot(_606.fa_ct_fwd.xyz, world) + _606.fa_ct_fwd.w;\n            float _5123 = ((0.00200000009499490261077880859375 * _5117) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5129 = float4(world, 1.0);\n            float _5134 = dot(_606.fa_ct_vpw, _5129);\n            if (_5134 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5151 = float2(dot(_606.fa_ct_vpx, _5129), dot(_606.fa_ct_vpy, _5129)) / float2(_5134);\n                float _5156 = (_5151.x * 0.5) + 0.5;\n                float _5160;\n                if (_606.fa_ct_a.y > 0.5)\n                {\n                    _5160 = (_5151.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5160 = 0.5 - (_5151.y * 0.5);\n                }\n                bool _5176 = _5156 >= 0.0;\n                bool _5182;\n                if (_5176)\n                {\n                    _5182 = _5156 < 1.0;\n                }\n                else\n                {\n                    _5182 = _5176;\n                }\n                bool _5188;\n                if (_5182)\n                {\n                    _5188 = _5160 >= 0.0;\n                }\n                else\n                {\n                    _5188 = _5182;\n                }\n                bool _5194;\n                if (_5188)\n                {\n                    _5194 = _5160 < 1.0;\n                }\n                else\n                {\n                    _5194 = _5188;\n                }\n                if (_5194)\n                {\n                    int2 _5201 = int2(_606.fa_ct_a.zw);\n                    int2 _5212 = clamp(int2(float2(_5156, _5160) * _606.fa_ct_a.zw), int2(0), _5201 - int2(1));\n                    bool _5215 = _5104 < 1.5;\n                    float _5216;\n                    if (_5215)\n                    {\n                        _5216 = 1.0;\n                    }\n                    else\n                    {\n                        _5216 = (_5104 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5230 = fa_screen_tex.read(uint2(_5212), 0);\n                    bool _5233 = _5230.w > 0.5;\n                    bool _5243;\n                    if (_5233)\n                    {\n                        _5243 = abs(_5117 - _5230.x) <= _5123;\n                    }\n                    else\n                    {\n                        _5243 = _5233;\n                    }\n                    if (_5243)\n                    {\n                        best = mod(floor(_5230.z / _5216), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5212;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5212 + int2(-1);\n                        int2 param_2 = _5201;\n                        float param_3 = _5117;\n                        float param_4 = _5123;\n                        float param_5 = _5216;\n                        float param_6 = best;\n                        float _5268 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5268;\n                        int2 param_7 = _5212 + int2(0, -1);\n                        int2 param_8 = _5201;\n                        float param_9 = _5117;\n                        float param_10 = _5123;\n                        float param_11 = _5216;\n                        float param_12 = _5268;\n                        float _5283 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5283;\n                        int2 param_13 = _5212 + int2(1, -1);\n                        int2 param_14 = _5201;\n                        float param_15 = _5117;\n                        float param_16 = _5123;\n                        float param_17 = _5216;\n                        float param_18 = _5283;\n                        float _5298 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5298;\n                        int2 param_19 = _5212 + int2(-1, 0);\n                        int2 param_20 = _5201;\n                        float param_21 = _5117;\n                        float param_22 = _5123;\n                        float param_23 = _5216;\n                        float param_24 = _5298;\n                        float _5313 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5313;\n                        int2 param_25 = _5212 + int2(1, 0);\n                        int2 param_26 = _5201;\n                        float param_27 = _5117;\n                        float param_28 = _5123;\n                        float param_29 = _5216;\n                        float param_30 = _5313;\n                        float _5328 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5328;\n                        int2 param_31 = _5212 + int2(-1, 1);\n                        int2 param_32 = _5201;\n                        float param_33 = _5117;\n                        float param_34 = _5123;\n                        float param_35 = _5216;\n                        float param_36 = _5328;\n                        float _5343 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5343;\n                        int2 param_37 = _5212 + int2(0, 1);\n                        int2 param_38 = _5201;\n                        float param_39 = _5117;\n                        float param_40 = _5123;\n                        float param_41 = _5216;\n                        float param_42 = _5343;\n                        float _5358 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5358;\n                        int2 param_43 = _5212 + int2(1);\n                        int2 param_44 = _5201;\n                        float param_45 = _5117;\n                        float param_46 = _5123;\n                        float param_47 = _5216;\n                        float param_48 = _5358;\n                        float _5373 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5373;\n                    }\n                    if ((_606.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _5392 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_5201.x, 0))), 0);\n                        float _5396;\n                        if (_5215)\n                        {\n                            _5396 = _5392.y;\n                        }\n                        else\n                        {\n                            float _5404;\n                            if (_5104 < 2.5)\n                            {\n                                _5404 = _5392.z;\n                            }\n                            else\n                            {\n                                _5404 = _5392.w;\n                            }\n                            _5396 = _5404;\n                        }\n                        if (_5396 < 16777214.0)\n                        {\n                            float param_49 = _5396;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5423 = !traced;\n    bool _5430;\n    if (!_5423)\n    {\n        _5430 = _606.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5430 = _5423;\n    }\n    if (_5430)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5443 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _606, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2401, fa_shadow_tex);\n        m = _5443;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2401, texture2d<float> fa_screen_tex)\n{\n    bool _5815 = _606.fa_ct_a.x < 0.5;\n    bool _5822;\n    if (!_5815)\n    {\n        _5822 = _2401.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _5822 = _5815;\n    }\n    if (_5822)\n    {\n        return 1.0;\n    }\n    int param = (int(_2401.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _5835 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _5836 = _5835.y;\n    float len = _5836;\n    if (_5836 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5846 = _606.fa_stereo_px.x > 0.0;\n    bool _5854;\n    if (_5846)\n    {\n        _5854 = gl_FragCoord.x >= _606.fa_stereo_px.x;\n    }\n    else\n    {\n        _5854 = _5846;\n    }\n    float4 _5855;\n    if (_5854)\n    {\n        _5855 = _606.fa_camera_pos_r;\n    }\n    else\n    {\n        _5855 = _606.fa_camera_pos;\n    }\n    float _5866 = length(world - _5855.xyz);\n    float _5875 = 1.0 - smoothstep(0.5 * _606.fa_ct_b.x, _606.fa_ct_b.x, _5866);\n    if (_5875 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5881 = len;\n    float _5884 = fast::min(_5881, 0.89999997615814208984375 * dist);\n    len = _5884;\n    float _5890 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5866);\n    float _5895 = _5890 + (0.5 * _5884);\n    float3 _5901 = world + (gn * _5890);\n    float _5903 = fa_shadow_noise(_606, gl_FragCoord);\n    float occ = 0.0;\n    float _5964;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5918 = (float(k) + _5903) * 0.083333335816860198974609375;\n        float3 _5926 = _5901 + (l * (_5918 * len));\n        float4 _5932 = float4(_5926, 1.0);\n        float _5937 = dot(_606.fa_ct_vpw, _5932);\n        if (_5937 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _5955 = float2(dot(_606.fa_ct_vpx, _5932), dot(_606.fa_ct_vpy, _5932)) / float2(_5937);\n        float _5959 = _5955.x * 0.5;\n        float _5960 = _5959 + 0.5;\n        if (_606.fa_ct_a.y > 0.5)\n        {\n            _5964 = (_5955.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5964 = 0.5 - (_5955.y * 0.5);\n        }\n        bool _5980 = _5960 < 0.0;\n        bool _5987;\n        if (!_5980)\n        {\n            _5987 = _5960 >= 1.0;\n        }\n        else\n        {\n            _5987 = _5980;\n        }\n        bool _5994;\n        if (!_5987)\n        {\n            _5994 = _5964 < 0.0;\n        }\n        else\n        {\n            _5994 = _5987;\n        }\n        bool _6001;\n        if (!_5994)\n        {\n            _6001 = _5964 >= 1.0;\n        }\n        else\n        {\n            _6001 = _5994;\n        }\n        if (_6001)\n        {\n            break;\n        }\n        float4 _6025 = fa_screen_tex.read(uint2(clamp(int2(float2(_5960, _5964) * _606.fa_ct_a.zw), int2(0), int2(_606.fa_ct_a.zw) - int2(1))), 0);\n        if (_6025.w < 0.5)\n        {\n            continue;\n        }\n        float _6043 = (dot(_606.fa_ct_fwd.xyz, _5926) + _606.fa_ct_fwd.w) - _6025.x;\n        if ((_6043 > _5890) && (_6043 < _5895))\n        {\n            occ = fast::max(occ, (1.0 - (_5918 * _5918)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_5960, 0.5 - _5959), fast::min(_5964, 1.0 - _5964))));\n        }\n    }\n    return 1.0 - (occ * _5875);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_shadow(thread const int& n, thread const SurfaceInput& i, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2401, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    bool _6266 = n < 0;\n    bool _6273;\n    if (!_6266)\n    {\n        _6273 = n >= fa_light_count(fa_cl_ndir, fa_cl_local);\n    }\n    else\n    {\n        _6273 = _6266;\n    }\n    if (_6273)\n    {\n        return 1.0;\n    }\n    int param = n;\n    int _6280 = fa_cl_light(param, _606, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n    float dist = 1000000000.0;\n    float sh = 1.0;\n    float3 l;\n    if ((n == 0) && (fa_cl_ndir >= 1))\n    {\n        int param_1 = 0;\n        float3 _6295 = fast::normalize(fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz);\n        l = _6295;\n        float3 param_2 = i.world_normal;\n        float3 param_3 = _6295;\n        float _6301 = fa_shadow_factor(param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, _606, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2401, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        sh = _6301 * dot(fa_rt_tint, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));\n    }\n    else\n    {\n        if (_6280 < fa_cl_ndir)\n        {\n            int param_4 = _6280;\n            int param_5 = fa_light_base(param_4, _606);\n            l = fast::normalize(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp).xyz);\n        }\n        else\n        {\n            int param_6 = _6280;\n            int param_7 = fa_light_base(param_6, _606);\n            float3 _6330 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp).xyz;\n            float3 _6335 = _6330 - i.world_pos;\n            float _6337 = length(_6335);\n            dist = _6337;\n            float3 _6342 = _6335 / float3(fast::max(_6337, 9.9999997473787516355514526367188e-05));\n            l = _6342;\n            int param_8 = _6280;\n            float3 param_9 = _6330;\n            float3 param_10 = i.world_pos;\n            float3 param_11 = i.world_normal;\n            float3 param_12 = _6342;\n            float _6355 = fa_shadow_local_rt(param_8, param_9, param_10, param_11, param_12, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _606, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2401, fa_shadow_tex, fa_screen_tex);\n            sh = _6355 * dot(fa_rt_tint, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));\n        }\n    }\n    if (_606.fa_ct_a.x > 0.5)\n    {\n        int param_13 = _6280;\n        float3 param_14 = i.world_pos;\n        float3 param_15 = i.world_normal;\n        float3 param_16 = l;\n        float param_17 = dist;\n        sh *= fa_contact_shadow(param_13, param_14, param_15, param_16, param_17, _606, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2401, fa_screen_tex);\n    }\n    return sh;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _606, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_606.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5549 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5549;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _606)\n{\n    return 1.0 + (3.0 * fast::clamp(_606.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _606, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5665 = (1.0 - _606.fa_rpa_tile.w) - _606.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _5670 = _606.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_5665 > 0.0005000000237487256526947021484375)\n    {\n        if (_5670)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _606.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _606, fa_env_smp, fa_probe_atlas) * _5665;\n            }\n        }\n        else\n        {\n            amb = _606.fa_ambient.xyz * _5665;\n        }\n    }\n    bool _5721 = _606.fa_rpa_tile.w > 0.0;\n    if (_5721)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _606.fa_rpa_tile.xy;\n            float param_4 = _606.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _606, fa_env_smp, fa_probe_atlas) * _606.fa_rpa_tile.w);\n        }\n    }\n    bool _5752 = _606.fa_rpb_tile.w > 0.0;\n    if (_5752)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _606.fa_rpb_tile.xy;\n            float param_7 = _606.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _606, fa_env_smp, fa_probe_atlas) * _606.fa_rpb_tile.w);\n        }\n    }\n    if ((_5670 || _5721) || _5752)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_606);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lighting(thread const SurfaceInput& i, thread const Surface& s, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, thread float3& toonShade, thread float3& toonMatcap, thread float3& toonRim, constant fa_mesh_fs_params& _606, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2401, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, texture2d<float> fa_probe_atlas, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local, constant fa_material& _6459)\n{\n    float3 _6452 = fast::normalize(s.normal);\n    float3 param = _6459.shadeColor.xyz;\n    float3 _6473 = (fa_param_color(param, _606) * toonShade) * mix(float3(1.0), s.albedo, float3(_6459.shadeFromBase));\n    float _6478 = fast::clamp(_6459.shadingToony, 0.0, 0.999000012874603271484375);\n    float3 lit = float3(0.0);\n    float3 direct = float3(0.0);\n    int _6482 = fa_light_count(fa_cl_ndir, fa_cl_local);\n    float3 _6534;\n    for (int k = 0; k < _6482; k++)\n    {\n        int param_1 = k;\n        SurfaceInput param_2 = i;\n        LightSample _6497 = fa_light_unshadowed(param_1, param_2, fa_pv_cover, _606, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n        float _6513 = fast::clamp((((dot(_6452, _6497.direction) + _6459.shadingShift) + 1.0) - _6478) / (2.0 - (2.0 * _6478)), 0.0, 1.0);\n        float band = _6513;\n        if (_6513 > 0.0)\n        {\n            int param_3 = k;\n            SurfaceInput param_4 = i;\n            float _6522 = fa_light_shadow(param_3, param_4, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _606, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2401, fa_shadow_tex, fa_world_pos, fa_screen_tex, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n            band *= _6522;\n        }\n        direct += (_6497.color * band);\n        if (_6497.type == 0)\n        {\n            _6534 = mix(_6473, s.albedo, float3(band));\n        }\n        else\n        {\n            _6534 = s.albedo * band;\n        }\n        lit += (_6534 * _6497.color);\n    }\n    float3 param_5 = _6452;\n    float3 param_6 = float3(0.0, 1.0, 0.0);\n    float3 param_7 = float3(0.0, -1.0, 0.0);\n    float3 _6574 = mix(fa_ambient_light(param_5, _606, fa_env_smp, fa_probe_atlas), (fa_ambient_light(param_6, _606, fa_env_smp, fa_probe_atlas) + fa_ambient_light(param_7, _606, fa_env_smp, fa_probe_atlas)) * 0.5, float3(_6459.ambientFlat)) * s.occlusion;\n    float3 param_8 = _6459.matcapColor.xyz;\n    float3 param_9 = _6459.rimColor.xyz;\n    return (lit + (_6574 * s.albedo)) + (((fa_param_color(param_8, _606) * toonMatcap) + (fa_param_color(param_9, _606) * powr(fast::clamp((1.0 - dot(_6452, i.view_dir)) + _6459.rimLift, 0.0, 1.0), fast::max(_6459.rimPower, 0.001000000047497451305389404296875)))) * (toonRim * mix(float3(1.0), direct + _6574, float3(_6459.rimLighting))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2401)\n{\n    if (_2401.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2401.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4685 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4688;\n            if (_4685 == 0)\n            {\n                _4688 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4696;\n                if (_4685 == 1)\n                {\n                    _4696 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4704;\n                    if (_4685 == 2)\n                    {\n                        _4704 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4712;\n                        if (_4685 == 3)\n                        {\n                            _4712 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4712 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4685 == 4));\n                        }\n                        _4704 = _4712;\n                    }\n                    _4696 = _4704;\n                }\n                _4688 = _4696;\n            }\n            paint = mix(_4688, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4743 = int(_2401.fa_shadow_cfg.x + 0.5);\n    float _4753 = dot(world - _2401.fa_shadow_eye.xyz, _2401.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4756 = _4743 > 0;\n    bool _4765;\n    if (_4756)\n    {\n        int param = _4743 - 1;\n        _4765 = _4753 <= fa_shadow_split_at(param, _2401);\n    }\n    else\n    {\n        _4765 = _4756;\n    }\n    if (_4765)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4769 = _4743 > 1;\n        bool _4776;\n        if (_4769)\n        {\n            _4776 = _4753 > _2401.fa_shadow_split.x;\n        }\n        else\n        {\n            _4776 = _4769;\n        }\n        if (_4776)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4780 = _4743 > 2;\n        bool _4787;\n        if (_4780)\n        {\n            _4787 = _4753 > _2401.fa_shadow_split.y;\n        }\n        else\n        {\n            _4787 = _4780;\n        }\n        if (_4787)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4791 = _4743 > 3;\n        bool _4798;\n        if (_4791)\n        {\n            _4798 = _4753 > _2401.fa_shadow_split.z;\n        }\n        else\n        {\n            _4798 = _4791;\n        }\n        if (_4798)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _606)\n{\n    if (_606.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _9921 = int(fa_pv_info.x + 0.5);\n    float3 _9925;\n    if (_9921 == 0)\n    {\n        _9925 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _9932;\n        if (_9921 == 1)\n        {\n            _9932 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _9932 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_9921 == 2));\n        }\n        _9925 = _9932;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _9925 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _7089 = int2(frag) & int2(3);\n    int _7092 = _7089.x;\n    int _7095 = _7089.y;\n    int _7096 = _7095 & 1;\n    int _7109 = _7095 >> 1;\n    return (float((4 * ((2 * ((_7092 & 1) ^ _7096)) + _7096)) + ((2 * ((_7092 >> 1) ^ _7109)) + _7109)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _606, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _7131 = _606.fa_retro.z > 0.5;\n    if (_7131)\n    {\n        float3 param = c;\n        float3 _7136 = fa_linear_to_srgb(param);\n        c = _7136;\n    }\n    float _7141 = exp2(_606.fa_retro.x) - 1.0;\n    float _7146;\n    if (_606.fa_retro.y > 0.5)\n    {\n        float _7156;\n        if (gl_FragCoord.x >= _606.fa_stereo_px.x)\n        {\n            _7156 = _606.fa_stereo_px.x;\n        }\n        else\n        {\n            _7156 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_7156, 0.0);\n        _7146 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7146 = 0.5;\n    }\n    c = floor((c * _7141) + float3(_7146)) / float3(_7141);\n    if (_7131)\n    {\n        float3 param_2 = c;\n        float3 _7186 = fa_srgb_to_linear(param_2);\n        c = _7186;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _606 [[buffer(1)]], constant fa_material& _6459 [[buffer(5)]], constant fa_shadows& _2401 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> matcapTex [[texture(6)]], texture2d<float> rimTex [[texture(7)]], texture2d<float> shadeTex [[texture(8)]], texture2d<float> fa_probe_atlas [[texture(9)]], texture2d<float> fa_light_tex [[texture(10)]], texture2d<float> fa_light_atlas [[texture(11)]], texture2d<float> fa_decal_tex [[texture(12)]], texture2d<float> fa_screen_tex [[texture(13)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler matcapTex_smp [[sampler(2)]], sampler rimTex_smp [[sampler(3)]], sampler shadeTex_smp [[sampler(4)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_water_see = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _11207 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _11207 = -_11207;\n    }\n    float2 param = in.fa_uv;\n    float2 _10661 = fa_retro_uv(param, _606, gl_FragCoord);\n    float4 _11210 = in.fa_vertex_color;\n    bool _10669 = in.fa_vertex_color.w < (-0.5);\n    if (_10669)\n    {\n        _11210 = float4(1.0);\n    }\n    bool _10676 = _606.fa_stereo_px.x > 0.0;\n    bool _10684;\n    if (_10676)\n    {\n        _10684 = gl_FragCoord.x >= _606.fa_stereo_px.x;\n    }\n    else\n    {\n        _10684 = _10676;\n    }\n    float4 _10685;\n    if (_10684)\n    {\n        _10685 = _606.fa_camera_pos_r;\n    }\n    else\n    {\n        _10685 = _606.fa_camera_pos;\n    }\n    float3 _10697 = fast::normalize(_10685.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _606, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _11207, in.fa_world_tangent, _10661, _11210, _10697, short(gl_FrontFacing) };\n    Surface _10705 = fa_standard_surface(param_2, _606, fa_light_tex, fa_shadow_smp, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _11238 = _10705.albedo;\n    float _11239 = _10705.alpha;\n    float3 _11240 = _10705.normal;\n    float _11241 = _10705.metallic;\n    float _11242 = _10705.roughness;\n    float _11243 = _10705.occlusion;\n    float3 _11244 = _10705.emission;\n    float _11245 = _10705.clearcoat;\n    float _11246 = _10705.clearcoat_roughness;\n    float3 _11247 = _10705.sheen_color;\n    float _11248 = _10705.sheen_roughness;\n    float _11249 = _10705.anisotropy;\n    float _11250 = _10705.anisotropy_rotation;\n    float _11251 = _10705.specular;\n    float _11252 = _10705.ior;\n    float3 _11253 = _10705.specular_color;\n    float _11254 = _10705.transmission;\n    float _11255 = _10705.thickness;\n    float3 _11256 = _10705.attenuation_color;\n    float _11257 = _10705.attenuation_distance;\n    float _11258 = _10705.hair;\n    float _11259 = _10705.hair_shift;\n    float _11260 = _10705.hair_secondary_shift;\n    float3 _11261 = _10705.hair_secondary_color;\n    float _11262 = _10705.hair_wrap;\n    float2 _11263 = _10705.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _11207, in.fa_world_tangent, _10661, _11210, _10697, short(gl_FrontFacing) };\n    Surface param_4 = _10705;\n    surface(param_3, param_4, toonShade, toonMatcap, toonRim, _606, shadeTex, shadeTex_smp, matcapTex, matcapTex_smp, rimTex, rimTex_smp);\n    _11238 = param_4.albedo;\n    _11239 = param_4.alpha;\n    _11240 = param_4.normal;\n    _11241 = param_4.metallic;\n    _11242 = param_4.roughness;\n    _11243 = param_4.occlusion;\n    _11244 = param_4.emission;\n    _11245 = param_4.clearcoat;\n    _11246 = param_4.clearcoat_roughness;\n    _11247 = param_4.sheen_color;\n    _11248 = param_4.sheen_roughness;\n    _11249 = param_4.anisotropy;\n    _11250 = param_4.anisotropy_rotation;\n    _11251 = param_4.specular;\n    _11252 = param_4.ior;\n    _11253 = param_4.specular_color;\n    _11254 = param_4.transmission;\n    _11255 = param_4.thickness;\n    _11256 = param_4.attenuation_color;\n    _11257 = param_4.attenuation_distance;\n    _11258 = param_4.hair;\n    _11259 = param_4.hair_shift;\n    _11260 = param_4.hair_secondary_shift;\n    _11261 = param_4.hair_secondary_color;\n    _11262 = param_4.hair_wrap;\n    _11263 = param_4.hair_flow;\n    if (_606.fa_retro_b.w > 0.0)\n    {\n        float3 param_5 = in.fa_world_pos;\n        Surface param_6 = Surface{ _11238, _11239, _11240, _11241, _11242, _11243, _11244, _11245, _11246, _11247, _11248, _11249, _11250, _11251, _11252, _11253, _11254, _11255, _11256, _11257, _11258, _11259, _11260, _11261, _11262, _11263 };\n        fa_ground_blend(param_5, param_6, _606, fa_light_tex, fa_shadow_smp, fa_smp, fa_emissive_tex);\n        _11238 = param_6.albedo;\n        _11239 = param_6.alpha;\n        _11240 = param_6.normal;\n        _11241 = param_6.metallic;\n        _11242 = param_6.roughness;\n        _11243 = param_6.occlusion;\n        _11244 = param_6.emission;\n        _11245 = param_6.clearcoat;\n        _11246 = param_6.clearcoat_roughness;\n        _11247 = param_6.sheen_color;\n        _11248 = param_6.sheen_roughness;\n        _11249 = param_6.anisotropy;\n        _11250 = param_6.anisotropy_rotation;\n        _11251 = param_6.specular;\n        _11252 = param_6.ior;\n        _11253 = param_6.specular_color;\n        _11254 = param_6.transmission;\n        _11255 = param_6.thickness;\n        _11256 = param_6.attenuation_color;\n        _11257 = param_6.attenuation_distance;\n        _11258 = param_6.hair;\n        _11259 = param_6.hair_shift;\n        _11260 = param_6.hair_secondary_shift;\n        _11261 = param_6.hair_secondary_color;\n        _11262 = param_6.hair_wrap;\n        _11263 = param_6.hair_flow;\n    }\n    float3 param_7 = in.fa_world_pos;\n    float3 param_8 = _11207;\n    float3 param_9 = _11238;\n    float3 param_10 = _11240;\n    fa_apply_decals(param_7, param_8, param_9, param_10, _606, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _11238 = param_9;\n    _11240 = param_10;\n    if (_606.fa_emissive.w < 0.5)\n    {\n        Surface param_11 = Surface{ _11238, _11239, _11240, _11241, _11242, _11243, _11244, _11245, _11246, _11247, _11248, _11249, _11250, _11251, _11252, _11253, _11254, _11255, _11256, _11257, _11258, _11259, _11260, _11261, _11262, _11263 };\n        float3 param_12 = _11207;\n        fa_apply_weather(param_11, param_12, fa_footprint, _606, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _11238 = param_11.albedo;\n        _11239 = param_11.alpha;\n        _11240 = param_11.normal;\n        _11241 = param_11.metallic;\n        _11242 = param_11.roughness;\n        _11243 = param_11.occlusion;\n        _11244 = param_11.emission;\n        _11245 = param_11.clearcoat;\n        _11246 = param_11.clearcoat_roughness;\n        _11247 = param_11.sheen_color;\n        _11248 = param_11.sheen_roughness;\n        _11249 = param_11.anisotropy;\n        _11250 = param_11.anisotropy_rotation;\n        _11251 = param_11.specular;\n        _11252 = param_11.ior;\n        _11253 = param_11.specular_color;\n        _11254 = param_11.transmission;\n        _11255 = param_11.thickness;\n        _11256 = param_11.attenuation_color;\n        _11257 = param_11.attenuation_distance;\n        _11258 = param_11.hair;\n        _11259 = param_11.hair_shift;\n        _11260 = param_11.hair_secondary_shift;\n        _11261 = param_11.hair_secondary_color;\n        _11262 = param_11.hair_wrap;\n        _11263 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_10669)\n    {\n        float3 _10761;\n        if (_606.fa_retro.z > 0.5)\n        {\n            float3 param_13 = in.fa_vertex_color.xyz;\n            float3 _10767 = fa_srgb_to_linear(param_13);\n            _10761 = _10767;\n        }\n        else\n        {\n            _10761 = in.fa_vertex_color.xyz;\n        }\n        result = _10761;\n    }\n    else\n    {\n        if (_606.fa_emissive.w > 0.5)\n        {\n            result = _11238;\n        }\n        else\n        {\n            float3 _10786 = _11240;\n            float3 _10787 = fast::normalize(_10786);\n            bool _10793 = _606.fa_pv.y > 0.5;\n            bool _10799;\n            if (_10793)\n            {\n                _10799 = in.fa_lm.z <= 0.5;\n            }\n            else\n            {\n                _10799 = _10793;\n            }\n            if (_10799)\n            {\n                float3 param_14 = _10787;\n                float3 param_15 = _10697;\n                fa_pv_apply(param_14, param_15, fa_pv_light, fa_pv_cover, fa_pv_info, _606, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n            }\n            _11240 = _10787;\n            SurfaceInput param_16 = SurfaceInput{ in.fa_world_pos, _11207, in.fa_world_tangent, _10661, _11210, _10697, short(gl_FrontFacing) };\n            Surface param_17 = Surface{ _11238, _11239, _10787, _11241, _11242, _11243, _11244, _11245, _11246, _11247, _11248, _11249, _11250, _11251, _11252, _11253, _11254, _11255, _11256, _11257, _11258, _11259, _11260, _11261, _11262, _11263 };\n            float3 _10814 = lighting(param_16, param_17, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, toonShade, toonMatcap, toonRim, _606, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2401, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, fa_probe_atlas, in.fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local, _6459);\n            result = _10814;\n        }\n    }\n    if (!_10669)\n    {\n        result += _11244;\n    }\n    float3 param_18 = result;\n    float3 param_19 = in.fa_world_pos;\n    float3 _10829 = fa_shadow_debug(param_18, param_19, fa_vsm_level, fa_vsm_fresh, _2401);\n    result = _10829;\n    float3 param_20 = _10829;\n    result = fa_pv_debug(param_20, fa_pv_cover, fa_pv_info, _606);\n    bool _10835 = _606.fa_fog.w > 0.0;\n    bool _10842;\n    if (!_10835)\n    {\n        _10842 = _606.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _10842 = _10835;\n    }\n    if (_10842)\n    {\n        bool _10858;\n        if (_10676)\n        {\n            _10858 = gl_FragCoord.x >= _606.fa_stereo_px.x;\n        }\n        else\n        {\n            _10858 = _10676;\n        }\n        float4 _10859;\n        if (_10858)\n        {\n            _10859 = _606.fa_camera_pos_r;\n        }\n        else\n        {\n            _10859 = _606.fa_camera_pos;\n        }\n        float3 _10869 = in.fa_world_pos - _10859.xyz;\n        float _10875 = dot(_10869, _606.fa_fog_c.xyz);\n        bool _10879 = _606.fa_fog_c.w > 0.5;\n        float _10880;\n        if (_10879)\n        {\n            _10880 = _10875;\n        }\n        else\n        {\n            _10880 = length(_10869);\n        }\n        float _10892 = _10880 - _606.fa_fog_b.x;\n        if (_10892 > 0.0)\n        {\n            float _10901 = _606.fa_fog.w * _10892;\n            float tau = _10901 * _10901;\n            if (_606.fa_fog_b.y > 0.0)\n            {\n                float _10917;\n                if (_10879)\n                {\n                    _10917 = in.fa_world_pos.y - (_606.fa_fog_c.y * _10875);\n                }\n                else\n                {\n                    bool _10937;\n                    if (_10676)\n                    {\n                        _10937 = gl_FragCoord.x >= _606.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _10937 = _10676;\n                    }\n                    float4 _10938;\n                    if (_10937)\n                    {\n                        _10938 = _606.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _10938 = _606.fa_camera_pos;\n                    }\n                    _10917 = _10938.y;\n                }\n                float _10957 = mix(_10917, in.fa_world_pos.y, fast::clamp(_606.fa_fog_b.x / _10880, 0.0, 1.0));\n                float _10961 = in.fa_world_pos.y - _10957;\n                float _10966 = _10957 - _606.fa_fog_b.z;\n                float _10971 = in.fa_world_pos.y - _606.fa_fog_b.z;\n                bool _10974 = _10966 <= 0.0;\n                bool _10975 = !_10974;\n                bool _10981;\n                if (_10975)\n                {\n                    _10981 = _606.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10981 = _10974;\n                }\n                float _10982;\n                if (_10981)\n                {\n                    _10982 = _606.fa_fog_b.y;\n                }\n                else\n                {\n                    _10982 = _606.fa_fog_b.y * exp(-fast::min(_606.fa_fog_b.w * _10966, 80.0));\n                }\n                bool _11009;\n                if (_10975)\n                {\n                    _11009 = _606.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11009 = _10974;\n                }\n                float _11010;\n                if (_11009)\n                {\n                    _11010 = _606.fa_fog_b.y * _10966;\n                }\n                else\n                {\n                    _11010 = (_606.fa_fog_b.y * (1.0 - exp(-fast::min(_606.fa_fog_b.w * _10966, 80.0)))) / _606.fa_fog_b.w;\n                }\n                bool _11035 = _10971 <= 0.0;\n                bool _11042;\n                if (!_11035)\n                {\n                    _11042 = _606.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11042 = _11035;\n                }\n                float _11043;\n                if (_11042)\n                {\n                    _11043 = _606.fa_fog_b.y * _10971;\n                }\n                else\n                {\n                    _11043 = (_606.fa_fog_b.y * (1.0 - exp(-fast::min(_606.fa_fog_b.w * _10971, 80.0)))) / _606.fa_fog_b.w;\n                }\n                float _11070;\n                if (abs(_10961) < 0.001000000047497451305389404296875)\n                {\n                    _11070 = _10982;\n                }\n                else\n                {\n                    _11070 = (_11043 - _11010) / _10961;\n                }\n                tau += (_10892 * fast::max(_11070, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_606.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_10880 - _606.fa_retro_b.x) / fast::max(_606.fa_retro_b.y - _606.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _606.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    float _11118 = fa_tr_blend;\n    float _11122 = fast::max(_11118, fast::min(fa_water_see, 0.980000019073486328125));\n    fa_tr_blend = _11122;\n    if (_11122 > 0.0)\n    {\n        float _11128 = 1.0 - fa_tr_blend;\n        result /= float3(_11128);\n        _11239 *= _11128;\n    }\n    if (_606.fa_retro.x > 0.0)\n    {\n        float3 param_21 = result;\n        float3 _11145 = fa_retro_depth(param_21, _606, gl_FragCoord);\n        result = _11145;\n    }\n    out.fa_frag_color = float4(result, _11239);\n    return out;\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main0"
        },
        "fragment_func": {
          "entry_point": "main0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_67",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_277",
            "msl_buffer_n": 4
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_606",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2401",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6459",
            "msl_buffer_n": 5
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "fa_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 2
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 3
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 4
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 7
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 8
            }
          },
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 10
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 11
            }
          },
          {
            "texture": {
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 12
            }
          },
          {
            "texture": {
              "slot": 28,
              "stage": "fragment",
              "name": "fa_screen_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 13
            }
          }
        ],
        "samplers": [
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 1
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 10
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 3
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 0
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1
          }
        ]
      }
    },
    "mesh_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _214 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_214 >> 16) & 255), float((_214 >> 8) & 255), float(_214 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _427;\n    if (h <= (-3))\n    {\n        _427 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _427 = h;\n    }\n    return _427;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _441)\n{\n    int param = int(_441.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _441, thread uint& gl_VertexIndex)\n{\n    int _450 = fa_morph_header(fa_anim_header, _441);\n    if (_450 < 0)\n    {\n        return;\n    }\n    int param = _450;\n    float4 _459 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _465 = min(int(_459.x), 64);\n    int _469 = int(_459.y);\n    int _474 = max(int(_459.z), 1);\n    int _478 = int(_459.w);\n    int _481 = _478 & 1;\n    int _482 = 1 + _481;\n    int _486 = _482 + ((_478 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _469)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _525;\n    for (int i = 0; i < _465; i++)\n    {\n        int param_1 = (_450 + 1) + (i >> 1);\n        float4 _520 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _525 = _520.xy;\n        }\n        else\n        {\n            _525 = _520.zw;\n        }\n        int _543 = ((int(_525.x) * _469) + int(gl_VertexIndex)) * _486;\n        int param_2 = _543;\n        int param_3 = _474;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _525.y);\n        if (shading)\n        {\n            if (_481 != 0)\n            {\n                int param_4 = _543 + 1;\n                int param_5 = _474;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _525.y);\n            }\n            if ((_478 & 2) != 0)\n            {\n                int param_6 = _543 + _482;\n                int param_7 = _474;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _525.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _602 = tangent;\n    float3 _604 = _602.xyz + dt;\n    tangent.x = _604.x;\n    tangent.y = _604.y;\n    tangent.z = _604.z;\n    bool _618;\n    if (shading)\n    {\n        _618 = int(_441.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _618 = shading;\n    }\n    if (_618)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_478 & 2) != 0)\n        {\n            float4 _634 = tangent;\n            float4 _636 = tangent;\n            float4 _641 = tangent;\n            float3 _643 = _641.xyz * rsqrt(fast::max(dot(_634.xyz, _636.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _643.x;\n            tangent.y = _643.y;\n            tangent.z = _643.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _441, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _441, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _107)\n{\n    float3 _262 = cross(model[1].xyz, model[2].xyz);\n    float _266 = (dot(model[0].xyz, _262) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_262 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _266, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _266), texcoord0 * _107.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _107, thread uint& gl_InstanceIndex)\n{\n    bool _115 = _107.fa_stereo.x > 0.5;\n    bool _125;\n    if (_115)\n    {\n        _125 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _125 = _115;\n    }\n    float4x4 _127;\n    if (_125)\n    {\n        _127 = _107.fa_view_proj_r;\n    }\n    else\n    {\n        _127 = _107.fa_view_proj;\n    }\n    return _127;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _107, thread uint& gl_InstanceIndex, constant fa_material_vs& _341)\n{\n    float _345 = fast::max(_341.outlineWidth, 0.0);\n    float _349 = length(v.world_normal);\n    if ((_345 <= 0.0) || (_349 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_349)) * _345);\n    return fa_view_proj_eye(_107, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _107)\n{\n    bool _144 = _107.fa_retro.x > 0.0;\n    bool _151;\n    if (_144)\n    {\n        _151 = p.w > 0.0;\n    }\n    else\n    {\n        _151 = _144;\n    }\n    if (_151)\n    {\n        float2 _164 = float2(_107.fa_retro.x * _107.fa_retro.y, _107.fa_retro.x) * 0.5;\n        float4 _165 = p;\n        float _168 = p.w;\n        float _179 = p.w;\n        float2 _180 = (floor(((_165.xy / float2(_168)) * _164) + float2(0.5)) / _164) * _179;\n        p.x = _180.x;\n        p.y = _180.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _107)\n{\n    float2 _192;\n    if (_107.fa_retro.z > 0.5)\n    {\n        _192 = uv * p.w;\n    }\n    else\n    {\n        _192 = uv;\n    }\n    return _192;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _107, thread uint& gl_InstanceIndex, constant fa_material_vs& _341, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _675 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _107);\n    float3 _893 = _675.world_pos;\n    fa_world_pos = _893;\n    fa_world_normal = _675.world_normal;\n    fa_world_tangent = _675.world_tangent;\n    fa_vertex_color = _675.color;\n    float4 clip = fa_view_proj_eye(_107, gl_InstanceIndex) * float4(_893, 1.0);\n    if (_107.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _675;\n        float4 param_7 = clip;\n        float3 param_8 = _893;\n        float4 _716 = fa_outline_hull(param_6, param_7, param_8, _107, gl_InstanceIndex, _341);\n        clip = _716;\n        fa_vertex_color = float4(_341.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _727 = fa_retro_snap(param_9, _107);\n    clip = _727;\n    float2 param_10 = _675.uv;\n    float4 param_11 = _727;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _107);\n    float inside = 1.0;\n    if (_107.fa_stereo.x > 0.5)\n    {\n        float _746 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _914 = clip;\n        inside = _914.w + (_746 * _914.x);\n        _914.x = (0.5 * _914.x) + ((0.5 * _746) * _914.w);\n        clip = _914;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _107 [[buffer(0)]], constant fa_skin& _441 [[buffer(3)]], constant fa_material_vs& _341 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _441, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _107, gl_InstanceIndex, _341, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main0"
        },
        "fragment_func": {
          "entry_point": "main0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_103",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_311",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_414",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_606",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2401",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6459",
            "msl_buffer_n": 5
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "fa_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 2
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 3
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 4
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 7
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 8
            }
          },
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 10
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 11
            }
          },
          {
            "texture": {
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 12
            }
          },
          {
            "texture": {
              "slot": 28,
              "stage": "fragment",
              "name": "fa_screen_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 13
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 11
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 1
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 10
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 3
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 0
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11
          },
          {
            "slot": 1,
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 15,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "mesh_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _394 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _394) & 65535u);\n    return float((weights[i >> 1] >> _394) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _428)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_428.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _441 = int(_428.fa_skin_layout.x);\n    if (_441 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _458 = as_type<float>(weights[i]);\n            int _471 = base + ((int(joints[i]) + ((_458 < 0.0) ? 256 : 0)) * 3);\n            float _474 = abs(_458);\n            int param = _471;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _474);\n            int param_1 = _471 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _474);\n            int param_2 = _471 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _474);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _441)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _525 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_525 == 0.0)\n            {\n                break;\n            }\n            int _536 = base + (param_6 * 3);\n            total += _525;\n            int param_7 = _536;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _525);\n            int param_8 = _536 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _525);\n            int param_9 = _536 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _525);\n        }\n        if ((_441 < 8) && (total > 0.0))\n        {\n            float4 _574 = float4(total);\n            r0 /= _574;\n            r1 /= _574;\n            r2 /= _574;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _94)\n{\n    float3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _252 = (dot(model[0].xyz, _248) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _252, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _252), texcoord0 * _94.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _94, thread uint& gl_InstanceIndex)\n{\n    bool _101 = _94.fa_stereo.x > 0.5;\n    bool _111;\n    if (_101)\n    {\n        _111 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _94.fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _94.fa_view_proj;\n    }\n    return _113;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _94, thread uint& gl_InstanceIndex, constant fa_material_vs& _327)\n{\n    float _331 = fast::max(_327.outlineWidth, 0.0);\n    float _335 = length(v.world_normal);\n    if ((_331 <= 0.0) || (_335 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_335)) * _331);\n    return fa_view_proj_eye(_94, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _94)\n{\n    bool _130 = _94.fa_retro.x > 0.0;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_94.fa_retro.x * _94.fa_retro.y, _94.fa_retro.x) * 0.5;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / float2(_154)) * _150) + float2(0.5)) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _94)\n{\n    float2 _178;\n    if (_94.fa_retro.z > 0.5)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _94, thread uint& gl_InstanceIndex, constant fa_material_vs& _327, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _648 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _94);\n    float3 _861 = _648.world_pos;\n    fa_world_pos = _861;\n    fa_world_normal = _648.world_normal;\n    fa_world_tangent = _648.world_tangent;\n    fa_vertex_color = _648.color;\n    float4 clip = fa_view_proj_eye(_94, gl_InstanceIndex) * float4(_861, 1.0);\n    if (_94.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _648;\n        float4 param_7 = clip;\n        float3 param_8 = _861;\n        float4 _689 = fa_outline_hull(param_6, param_7, param_8, _94, gl_InstanceIndex, _327);\n        clip = _689;\n        fa_vertex_color = float4(_327.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _700 = fa_retro_snap(param_9, _94);\n    clip = _700;\n    float2 param_10 = _648.uv;\n    float4 param_11 = _700;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _94);\n    float inside = 1.0;\n    if (_94.fa_stereo.x > 0.5)\n    {\n        float _719 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _886 = clip;\n        inside = _886.w + (_719 * _886.x);\n        _886.x = (0.5 * _886.x) + ((0.5 * _719) * _886.w);\n        clip = _886;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _94 [[buffer(0)]], constant fa_skin& _428 [[buffer(3)]], constant fa_material_vs& _327 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _813 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _428);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _813;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _94, gl_InstanceIndex, _327, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main0"
        },
        "fragment_func": {
          "entry_point": "main0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 9,
            "type": "uvec4",
            "base_type": "UInt"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_89",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_296",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_400",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_606",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2401",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6459",
            "msl_buffer_n": 5
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "fa_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 2
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 3
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 4
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 7
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 8
            }
          },
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 10
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 11
            }
          },
          {
            "texture": {
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 12
            }
          },
          {
            "texture": {
              "slot": 28,
              "stage": "fragment",
              "name": "fa_screen_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 13
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 0
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 11
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 1
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 10
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 3
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 0
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "mesh_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _229 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_229 >> 16) & 255), float((_229 >> 8) & 255), float(_229 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _689;\n    if (h <= (-3))\n    {\n        _689 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _689 = h;\n    }\n    return _689;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _457)\n{\n    int param = int(_457.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _457, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _709 = fa_morph_header(fa_anim_header, _457);\n    if (_709 < 0)\n    {\n        return;\n    }\n    int param = _709;\n    float4 _718 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _724 = min(int(_718.x), 64);\n    int _728 = int(_718.y);\n    int _733 = max(int(_718.z), 1);\n    int _737 = int(_718.w);\n    int _740 = _737 & 1;\n    int _741 = 1 + _740;\n    int _745 = _741 + ((_737 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _728)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _784;\n    for (int i = 0; i < _724; i++)\n    {\n        int param_1 = (_709 + 1) + (i >> 1);\n        float4 _779 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _784 = _779.xy;\n        }\n        else\n        {\n            _784 = _779.zw;\n        }\n        int _802 = ((int(_784.x) * _728) + int(gl_VertexIndex)) * _745;\n        int param_2 = _802;\n        int param_3 = _733;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _784.y);\n        if (shading)\n        {\n            if (_740 != 0)\n            {\n                int param_4 = _802 + 1;\n                int param_5 = _733;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _784.y);\n            }\n            if ((_737 & 2) != 0)\n            {\n                int param_6 = _802 + _741;\n                int param_7 = _733;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _784.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _861 = tangent;\n    float3 _863 = _861.xyz + dt;\n    tangent.x = _863.x;\n    tangent.y = _863.y;\n    tangent.z = _863.z;\n    bool _877;\n    if (shading)\n    {\n        _877 = int(_457.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _877 = shading;\n    }\n    if (_877)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_737 & 2) != 0)\n        {\n            float4 _893 = tangent;\n            float4 _895 = tangent;\n            float4 _900 = tangent;\n            float3 _902 = _900.xyz * rsqrt(fast::max(dot(_893.xyz, _895.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _902.x;\n            tangent.y = _902.y;\n            tangent.z = _902.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _457, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _457, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _423 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _423) & 65535u);\n    return float((weights[i >> 1] >> _423) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _457)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_457.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _470 = int(_457.fa_skin_layout.x);\n    if (_470 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _487 = as_type<float>(weights[i]);\n            int _500 = base + ((int(joints[i]) + ((_487 < 0.0) ? 256 : 0)) * 3);\n            float _503 = abs(_487);\n            int param = _500;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _503);\n            int param_1 = _500 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _503);\n            int param_2 = _500 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _503);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _470)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _554 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_554 == 0.0)\n            {\n                break;\n            }\n            int _565 = base + (param_6 * 3);\n            total += _554;\n            int param_7 = _565;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _554);\n            int param_8 = _565 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _554);\n            int param_9 = _565 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _554);\n        }\n        if ((_470 < 8) && (total > 0.0))\n        {\n            float4 _603 = float4(total);\n            r0 /= _603;\n            r1 /= _603;\n            r2 /= _603;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _123)\n{\n    float3 _277 = cross(model[1].xyz, model[2].xyz);\n    float _281 = (dot(model[0].xyz, _277) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_277 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _281, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _281), texcoord0 * _123.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _123, thread uint& gl_InstanceIndex)\n{\n    bool _130 = _123.fa_stereo.x > 0.5;\n    bool _140;\n    if (_130)\n    {\n        _140 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _140 = _130;\n    }\n    float4x4 _142;\n    if (_140)\n    {\n        _142 = _123.fa_view_proj_r;\n    }\n    else\n    {\n        _142 = _123.fa_view_proj;\n    }\n    return _142;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _123, thread uint& gl_InstanceIndex, constant fa_material_vs& _356)\n{\n    float _360 = fast::max(_356.outlineWidth, 0.0);\n    float _364 = length(v.world_normal);\n    if ((_360 <= 0.0) || (_364 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_364)) * _360);\n    return fa_view_proj_eye(_123, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _123)\n{\n    bool _159 = _123.fa_retro.x > 0.0;\n    bool _166;\n    if (_159)\n    {\n        _166 = p.w > 0.0;\n    }\n    else\n    {\n        _166 = _159;\n    }\n    if (_166)\n    {\n        float2 _179 = float2(_123.fa_retro.x * _123.fa_retro.y, _123.fa_retro.x) * 0.5;\n        float4 _180 = p;\n        float _183 = p.w;\n        float _194 = p.w;\n        float2 _195 = (floor(((_180.xy / float2(_183)) * _179) + float2(0.5)) / _179) * _194;\n        p.x = _195.x;\n        p.y = _195.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _123)\n{\n    float2 _207;\n    if (_123.fa_retro.z > 0.5)\n    {\n        _207 = uv * p.w;\n    }\n    else\n    {\n        _207 = uv;\n    }\n    return _207;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _123, thread uint& gl_InstanceIndex, constant fa_material_vs& _356, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _934 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _123);\n    float3 _1165 = _934.world_pos;\n    fa_world_pos = _1165;\n    fa_world_normal = _934.world_normal;\n    fa_world_tangent = _934.world_tangent;\n    fa_vertex_color = _934.color;\n    float4 clip = fa_view_proj_eye(_123, gl_InstanceIndex) * float4(_1165, 1.0);\n    if (_123.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _934;\n        float4 param_7 = clip;\n        float3 param_8 = _1165;\n        float4 _975 = fa_outline_hull(param_6, param_7, param_8, _123, gl_InstanceIndex, _356);\n        clip = _975;\n        fa_vertex_color = float4(_356.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _986 = fa_retro_snap(param_9, _123);\n    clip = _986;\n    float2 param_10 = _934.uv;\n    float4 param_11 = _986;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _123);\n    float inside = 1.0;\n    if (_123.fa_stereo.x > 0.5)\n    {\n        float _1005 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1198 = clip;\n        inside = _1198.w + (_1005 * _1198.x);\n        _1198.x = (0.5 * _1198.x) + ((0.5 * _1005) * _1198.w);\n        clip = _1198;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _123 [[buffer(0)]], constant fa_skin& _457 [[buffer(3)]], constant fa_material_vs& _356 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _1042 = int(in.fa_inst_m0.w);\n    fa_anim_header = _1042;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _457, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _1042;\n    float4x4 _1122 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _457);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1122;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _123, gl_InstanceIndex, _356, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main0"
        },
        "fragment_func": {
          "entry_point": "main0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 9,
            "type": "uvec4",
            "base_type": "UInt"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_119",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_326",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_430",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_606",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2401",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6459",
            "msl_buffer_n": 5
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "fa_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 2
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 3
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 4
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 7
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 8
            }
          },
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 10
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 11
            }
          },
          {
            "texture": {
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 12
            }
          },
          {
            "texture": {
              "slot": 28,
              "stage": "fragment",
              "name": "fa_screen_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 13
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 11
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 1
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 10
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 3
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 0
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11
          },
          {
            "slot": 1,
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 15,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "prepass": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _196 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_196 >> 16) & 255), float((_196 >> 8) & 255), float(_196 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _88)\n{\n    return _88.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _88)\n{\n    float3 _250 = cross(model[1].xyz, model[2].xyz);\n    float _254 = (dot(model[0].xyz, _250) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_250 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _254, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _254), texcoord0 * _88.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _88, thread uint& gl_InstanceIndex)\n{\n    bool _97 = _88.fa_stereo.x > 0.5;\n    bool _107;\n    if (_97)\n    {\n        _107 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _107 = _97;\n    }\n    float4x4 _109;\n    if (_107)\n    {\n        _109 = _88.fa_view_proj_r;\n    }\n    else\n    {\n        _109 = _88.fa_view_proj;\n    }\n    return _109;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _88, thread uint& gl_InstanceIndex, constant fa_material_vs& _327)\n{\n    float _331 = fast::max(_327.outlineWidth, 0.0);\n    float _335 = length(v.world_normal);\n    if ((_331 <= 0.0) || (_335 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_335)) * _331);\n    return fa_view_proj_eye(_88, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _88)\n{\n    bool _125 = _88.fa_retro.x > 0.0;\n    bool _132;\n    if (_125)\n    {\n        _132 = p.w > 0.0;\n    }\n    else\n    {\n        _132 = _125;\n    }\n    if (_132)\n    {\n        float2 _145 = float2(_88.fa_retro.x * _88.fa_retro.y, _88.fa_retro.x) * 0.5;\n        float4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        float2 _161 = (floor(((_146.xy / float2(_149)) * _145) + float2(0.5)) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _88)\n{\n    float2 _173;\n    if (_88.fa_retro.z > 0.5)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _88, thread uint& gl_InstanceIndex, constant fa_material_vs& _327, constant fa_vel_params& _424, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _428;\n    if (has_prev)\n    {\n        _428 = _424.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _428 = has_prev;\n    }\n    fa_vtime = fa_time_now(_88);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _443 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _88);\n    float3 _716 = _443.world_pos;\n    float4 _453 = float4(_716, 1.0);\n    fa_world_pos = _716;\n    fa_world_normal = _443.world_normal;\n    fa_world_tangent = _443.world_tangent;\n    fa_vertex_color = _443.color;\n    float4 clip = fa_view_proj_eye(_88, gl_InstanceIndex) * _453;\n    float3 seen = _716;\n    if (_88.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _443;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _487 = fa_outline_hull(param_6, param_7, param_8, _88, gl_InstanceIndex, _327);\n        seen = param_8;\n        clip = _487;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _492 = fa_retro_snap(param_9, _88);\n    clip = _492;\n    float2 param_10 = _443.uv;\n    float4 param_11 = _492;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _88);\n    fa_pre_depth = -(_88.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_88.fa_light_vp[0].x, _88.fa_light_vp[1].x, _88.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_88.fa_light_vp[0].y, _88.fa_light_vp[1].y, _88.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_88.fa_light_vp[0].z, _88.fa_light_vp[1].z, _88.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_428)\n    {\n        float4 _556 = float4(position, 1.0);\n        fa_vel_cur = float3((_424.fa_vel_vp * _453).xyw);\n        fa_vel_prev = float3((_424.fa_vel_prev_vp * float4((_716 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _556).xyz) - (model * _556).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _88 [[buffer(0)]], constant fa_vel_params& _424 [[buffer(2)]], constant fa_material_vs& _327 [[buffer(4)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _88, gl_InstanceIndex, _327, _424, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _235, thread float4& gl_FragCoord)\n{\n    float2 _742;\n    if (_235.fa_retro_b.z > 0.5)\n    {\n        _742 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _742 = uv;\n    }\n    return _742;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _285;\n    if (info.x < 0.0)\n    {\n        _285 = (-1.0) - info.x;\n    }\n    else\n    {\n        _285 = info.x;\n    }\n    int _296 = int(_285);\n    int param = _296 + (level0 >> 1);\n    float4 _303 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _308;\n    if ((level0 & 1) == 0)\n    {\n        _308 = _303.xy;\n    }\n    else\n    {\n        _308 = _303.zw;\n    }\n    float2 _328 = float2(max((int2(info.yz + float2(0.5)) >> int2(level0)), int2(1)));\n    float2 _331 = fract(uv);\n    float2 _346 = fast::min(floor((_331 * _328) * float2(0.0078125)), ceil(_328 * float2(0.0078125)) - float2(1.0));\n    int _362 = (int(_308.x) + (int(_346.y) * int(_308.y))) + int(_346.x);\n    int param_1 = (_296 + 8) + (_362 >> 2);\n    float4 _371 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _374 = _362 & 3;\n    float _378;\n    if (_374 == 0)\n    {\n        _378 = _371.x;\n    }\n    else\n    {\n        float _386;\n        if (_374 == 1)\n        {\n            _386 = _371.y;\n        }\n        else\n        {\n            float _394;\n            if (_374 == 2)\n            {\n                _394 = _371.z;\n            }\n            else\n            {\n                _394 = _371.w;\n            }\n            _386 = _394;\n        }\n        _378 = _386;\n    }\n    float _408 = fast::max(_378 - 1.0, 0.0);\n    float _413 = floor(_408 * 0.000244140625);\n    float _418 = _408 - (_413 * 4096.0);\n    float _423 = floor(_418 * 0.015625);\n    int _433 = int(_413);\n    float2 _444 = float2(max((int2(info.yz + float2(0.5)) >> int2(_433)), int2(1)));\n    return float4((((float2(_418 - (_423 * 64.0), _423) * 136.0) + float2(4.0)) + fast::clamp((_331 * _444) - (fast::min(float2(int2(_346 + float2(0.5)) >> int2(max((_433 - level0), 0))), ceil(_444 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _444 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _504 = dx * info.yz;\n    float2 _509 = dy * info.yz;\n    float _513 = dot(_504, _504);\n    float _517 = dot(_509, _509);\n    float _539 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _549 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_513, _517), fast::max(_513, _517) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _539);\n    float _552 = floor(_549);\n    weight = _549 - _552;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_552);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_552 + 1.0, _539));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _579 = dx * tap.zw;\n    float2 _584 = dy * tap.zw;\n    float _592 = fast::max(length(_579), length(_584)) * side;\n    float _596;\n    if (_592 > 4.0)\n    {\n        _596 = 4.0 / _592;\n    }\n    else\n    {\n        _596 = 1.0;\n    }\n    return float4(_579 * _596, _584 * _596);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _638 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _644 = fast::min(_638, float2(128.0) - _638);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_644.x, _644.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _726 = fa_linear_to_srgb(param);\n        c = _726;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _734 = fa_srgb_to_linear(param_1);\n            c = _734;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _114;\n    if (bool(i.front_facing))\n    {\n        _114 = i.world_normal;\n    }\n    else\n    {\n        _114 = -i.world_normal;\n    }\n    float3 _138 = fast::normalize(i.world_tangent.xyz - (_114 * dot(_114, i.world_tangent.xyz)));\n    float3 _166 = fast::normalize(((_138 * m.x) + ((cross(_114, _138) * i.world_tangent.w) * m.y)) + (_114 * m.z));\n    float3 _169;\n    if (bool(i.front_facing))\n    {\n        _169 = _166;\n    }\n    else\n    {\n        _169 = -_166;\n    }\n    return _169;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _235, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _769 = dfdx(i.uv);\n    float2 _773 = dfdy(i.uv);\n    float4 base_t;\n    if (_235.fa_vt[0].z > 0.5)\n    {\n        float4 param = _235.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _769;\n        float2 param_3 = _773;\n        float param_4 = _235.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _769;\n        float2 param_9 = _773;\n        float4 param_10 = param_5;\n        float param_11 = _235.fa_vt[0].w;\n        float4 _814 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _769;\n        float2 param_13 = _773;\n        float4 param_14 = param_6;\n        float param_15 = _235.fa_vt[0].w;\n        float4 _825 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_814.xy, _814.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_825.xy, _825.zw)), float4(param_7));\n        if (_235.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _235.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_235.fa_env_horizon.w));\n    }\n    float param_19 = _235.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _884 = fa_tex_fix(param_21, param_22);\n    float4 _2044 = base_t;\n    _2044.x = _884.x;\n    _2044.y = _884.y;\n    _2044.z = _884.z;\n    base_t = _2044;\n    float4 _899 = (_2044 * _235.fa_base_color) * i.vertex_color;\n    float3 _1974 = i.world_normal;\n    float2 _1997 = float2(0.0);\n    if (_235.fa_maps.z > 0.5)\n    {\n        float2 _921 = dfdx(i.uv);\n        float2 _925 = dfdy(i.uv);\n        float4 normal_t;\n        if (_235.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _235.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _921;\n            float2 param_26 = _925;\n            float param_27 = _235.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _921;\n            float2 param_32 = _925;\n            float4 param_33 = param_28;\n            float param_34 = _235.fa_vt[1].w;\n            float4 _964 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _921;\n            float2 param_36 = _925;\n            float4 param_37 = param_29;\n            float param_38 = _235.fa_vt[1].w;\n            float4 _975 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_964.xy, _964.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_975.xy, _975.zw)), float4(param_30));\n            if (_235.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _235.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_235.fa_env_horizon.w));\n        }\n        float param_42 = _235.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _1034 = fa_tex_fix(param_44, param_45);\n        float3 m = (_1034 * 2.0) - float3(1.0);\n        bool _1041 = _235.fa_layers_f.w > 0.5;\n        bool _1048;\n        if (_1041)\n        {\n            _1048 = _235.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _1048 = _1041;\n        }\n        if (_1048)\n        {\n            _1997 = m.xy;\n        }\n        else\n        {\n            float3 _1057 = m;\n            float2 _1059 = _1057.xy * _235.fa_maps.x;\n            float3 _2053 = _1057;\n            _2053.x = _1059.x;\n            _2053.y = _1059.y;\n            m = _2053;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _2053;\n            _1974 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1073 = dfdx(i.uv);\n    float2 _1077 = dfdy(i.uv);\n    float4 mrt;\n    if (_235.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _235.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1073;\n        float2 param_51 = _1077;\n        float param_52 = _235.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _1073;\n        float2 param_57 = _1077;\n        float4 param_58 = param_53;\n        float param_59 = _235.fa_vt[2].w;\n        float4 _1116 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1073;\n        float2 param_61 = _1077;\n        float4 param_62 = param_54;\n        float param_63 = _235.fa_vt[2].w;\n        float4 _1127 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1116.xy, _1116.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1127.xy, _1127.zw)), float4(param_55));\n        if (_235.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _235.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_235.fa_env_horizon.w));\n    }\n    float param_67 = _235.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1185 = fa_tex_fix(param_69, param_70);\n    float4 _2057 = mrt;\n    _2057.x = _1185.x;\n    _2057.y = _1185.y;\n    _2057.z = _1185.z;\n    mrt = _2057;\n    float2 _1210 = dfdx(i.uv);\n    float2 _1214 = dfdy(i.uv);\n    float4 occ_t;\n    if (_235.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _235.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1210;\n        float2 param_74 = _1214;\n        float param_75 = _235.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1210;\n        float2 param_80 = _1214;\n        float4 param_81 = param_76;\n        float param_82 = _235.fa_vt[3].w;\n        float4 _1253 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1210;\n        float2 param_84 = _1214;\n        float4 param_85 = param_77;\n        float param_86 = _235.fa_vt[3].w;\n        float4 _1264 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1253.xy, _1253.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1264.xy, _1264.zw)), float4(param_78));\n        if (_235.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _235.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_235.fa_env_horizon.w));\n    }\n    float param_90 = _235.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1324 = fa_tex_fix(param_92, param_93);\n    float2 _1336 = dfdx(i.uv);\n    float2 _1340 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_235.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _235.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1336;\n        float2 param_97 = _1340;\n        float param_98 = _235.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1336;\n        float2 param_103 = _1340;\n        float4 param_104 = param_99;\n        float param_105 = _235.fa_vt[4].w;\n        float4 _1379 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1336;\n        float2 param_107 = _1340;\n        float4 param_108 = param_100;\n        float param_109 = _235.fa_vt[4].w;\n        float4 _1390 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1379.xy, _1379.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1390.xy, _1390.zw)), float4(param_101));\n        if (_235.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _235.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_235.fa_env_horizon.w));\n    }\n    if (_235.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _235.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1460 = fa_tex_fix(param_115, param_116);\n    float _1979 = _235.fa_layers_a.x;\n    float _1980 = _235.fa_layers_a.y;\n    float _1983 = _235.fa_layers_a.z;\n    float _1982 = _235.fa_layers_b.w;\n    float _1985 = _235.fa_layers_c.x;\n    if (_235.fa_layers_c.z > 0.5)\n    {\n        if (mod(_235.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1979 *= _1324.y;\n            _1980 *= _1324.z;\n            _1982 *= occ_t.w;\n        }\n        if (_235.fa_layers_c.z > 1.5)\n        {\n            _1983 *= mrt.x;\n            _1985 *= mrt.w;\n        }\n    }\n    return Surface{ _899.xyz, _899.w, _1974, fast::clamp(_235.fa_pbr.x * _1185.z, 0.0, 1.0), fast::clamp(_235.fa_pbr.y * _1185.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_235.fa_maps.y * (_1324.x - 1.0)), _235.fa_emissive.xyz + (_235.fa_model_emissive.xyz * _1460), _1979, _1980, _235.fa_layers_b.xyz, _1982, _1983, _235.fa_layers_a.w, _1985, _235.fa_layers_c.y, _235.fa_layers_d.xyz, _235.fa_tr_a.x, _235.fa_tr_a.y, _235.fa_tr_b.xyz, _235.fa_tr_a.z, _235.fa_layers_e.x, _235.fa_layers_e.y, _235.fa_layers_e.z, _235.fa_layers_f.xyz, _235.fa_layers_e.w, _1997 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s, thread float3& toonShade, thread float3& toonMatcap, thread float3& toonRim, texture2d<float> shadeTex, sampler shadeTex_smp, constant fa_mesh_fs_params& _235, texture2d<float> matcapTex, sampler matcapTex_smp, texture2d<float> rimTex, sampler rimTex_smp)\n{\n    float3 _182 = fast::normalize(s.normal);\n    float3 _197 = fast::normalize(float3(i.view_dir.z, 0.0, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = shadeTex.sample(shadeTex_smp, i.uv, bias(_235.fa_env_horizon.w)).xyz;\n    toonMatcap = matcapTex.sample(matcapTex_smp, ((float2(dot(_197, _182), -dot(cross(i.view_dir, _197), _182)) * 0.49500000476837158203125) + float2(0.5)), bias(_235.fa_env_horizon.w)).xyz;\n    toonRim = rimTex.sample(rimTex_smp, i.uv, bias(_235.fa_env_horizon.w)).xyz;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _235 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> matcapTex [[texture(5)]], texture2d<float> rimTex [[texture(6)]], texture2d<float> shadeTex [[texture(7)]], texture2d<float> fa_light_tex [[texture(8)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler matcapTex_smp [[sampler(2)]], sampler rimTex_smp [[sampler(3)]], sampler shadeTex_smp [[sampler(4)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_water_see = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1845 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1845 = -_1845;\n    }\n    float2 param = in.fa_uv;\n    float2 _1628 = fa_retro_uv(param, _235, gl_FragCoord);\n    bool _1636 = _235.fa_stereo_px.x > 0.0;\n    bool _1644;\n    if (_1636)\n    {\n        _1644 = gl_FragCoord.x >= _235.fa_stereo_px.x;\n    }\n    else\n    {\n        _1644 = _1636;\n    }\n    float4 _1645;\n    if (_1644)\n    {\n        _1645 = _235.fa_camera_pos_r;\n    }\n    else\n    {\n        _1645 = _235.fa_camera_pos;\n    }\n    float3 _1658 = fast::normalize(_1645.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1845, in.fa_world_tangent, _1628, in.fa_vertex_color, _1658, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1845, in.fa_world_tangent, _1628, in.fa_vertex_color, _1658, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _235, fa_light_tex, fa_shadow_smp, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, toonShade, toonMatcap, toonRim, shadeTex, shadeTex_smp, _235, matcapTex, matcapTex_smp, rimTex, rimTex_smp);\n    float3 _1673 = fast::normalize(param_3.normal);\n    float3 _1688 = fast::normalize(float3(dot(in.fa_pre_r0, _1673), dot(in.fa_pre_r1, _1673), dot(in.fa_pre_r2, _1673)));\n    float _1700 = _1688.z;\n    float2 e = _1688.xy / float2((abs(_1688.x) + abs(_1688.y)) + abs(_1700));\n    if (_1700 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1742 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1749;\n    if (_1742)\n    {\n        _1749 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1749 = _1742;\n    }\n    if (_1749)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main0"
        },
        "fragment_func": {
          "entry_point": "main0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 9,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_85",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_298",
            "msl_buffer_n": 4
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_397",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_235",
            "msl_buffer_n": 1
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 2
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 3
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 4
            }
          },
          {
            "texture": {
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 7
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 8
            }
          }
        ],
        "samplers": [
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 1
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 0
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _235 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_235 >> 16) & 255), float((_235 >> 8) & 255), float(_235 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _452;\n    if (h <= (-3))\n    {\n        _452 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _452 = h;\n    }\n    return _452;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _466)\n{\n    int param = int(_466.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _466, thread uint& gl_VertexIndex)\n{\n    int _475 = fa_morph_header(fa_anim_header, _466);\n    if (_475 < 0)\n    {\n        return;\n    }\n    int param = _475;\n    float4 _484 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _490 = min(int(_484.x), 64);\n    int _494 = int(_484.y);\n    int _499 = max(int(_484.z), 1);\n    int _503 = int(_484.w);\n    int _506 = _503 & 1;\n    int _507 = 1 + _506;\n    int _511 = _507 + ((_503 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _494)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _550;\n    for (int i = 0; i < _490; i++)\n    {\n        int param_1 = (_475 + 1) + (i >> 1);\n        float4 _545 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _550 = _545.xy;\n        }\n        else\n        {\n            _550 = _545.zw;\n        }\n        int _568 = ((int(_550.x) * _494) + int(gl_VertexIndex)) * _511;\n        int param_2 = _568;\n        int param_3 = _499;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _550.y);\n        if (shading)\n        {\n            if (_506 != 0)\n            {\n                int param_4 = _568 + 1;\n                int param_5 = _499;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _550.y);\n            }\n            if ((_503 & 2) != 0)\n            {\n                int param_6 = _568 + _507;\n                int param_7 = _499;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _550.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _627 = tangent;\n    float3 _629 = _627.xyz + dt;\n    tangent.x = _629.x;\n    tangent.y = _629.y;\n    tangent.z = _629.z;\n    bool _643;\n    if (shading)\n    {\n        _643 = int(_466.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _643 = shading;\n    }\n    if (_643)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_503 & 2) != 0)\n        {\n            float4 _659 = tangent;\n            float4 _661 = tangent;\n            float4 _666 = tangent;\n            float3 _668 = _666.xyz * rsqrt(fast::max(dot(_659.xyz, _661.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _668.x;\n            tangent.y = _668.y;\n            tangent.z = _668.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _466, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _466, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _129)\n{\n    return _129.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _129)\n{\n    float3 _289 = cross(model[1].xyz, model[2].xyz);\n    float _293 = (dot(model[0].xyz, _289) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_289 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _293, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _293), texcoord0 * _129.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _129, thread uint& gl_InstanceIndex)\n{\n    bool _137 = _129.fa_stereo.x > 0.5;\n    bool _147;\n    if (_137)\n    {\n        _147 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _147 = _137;\n    }\n    float4x4 _149;\n    if (_147)\n    {\n        _149 = _129.fa_view_proj_r;\n    }\n    else\n    {\n        _149 = _129.fa_view_proj;\n    }\n    return _149;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _129, thread uint& gl_InstanceIndex, constant fa_material_vs& _366)\n{\n    float _370 = fast::max(_366.outlineWidth, 0.0);\n    float _374 = length(v.world_normal);\n    if ((_370 <= 0.0) || (_374 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_374)) * _370);\n    return fa_view_proj_eye(_129, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _129)\n{\n    bool _165 = _129.fa_retro.x > 0.0;\n    bool _172;\n    if (_165)\n    {\n        _172 = p.w > 0.0;\n    }\n    else\n    {\n        _172 = _165;\n    }\n    if (_172)\n    {\n        float2 _185 = float2(_129.fa_retro.x * _129.fa_retro.y, _129.fa_retro.x) * 0.5;\n        float4 _186 = p;\n        float _189 = p.w;\n        float _200 = p.w;\n        float2 _201 = (floor(((_186.xy / float2(_189)) * _185) + float2(0.5)) / _185) * _200;\n        p.x = _201.x;\n        p.y = _201.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _129)\n{\n    float2 _213;\n    if (_129.fa_retro.z > 0.5)\n    {\n        _213 = uv * p.w;\n    }\n    else\n    {\n        _213 = uv;\n    }\n    return _213;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _695 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _700 = min(int(_695.x), 64);\n    int _704 = int(_695.y);\n    int _709 = max(int(_695.z), 1);\n    int _713 = int(_695.w);\n    int _721 = (1 + (_713 & 1)) + ((_713 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _704)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _752;\n    for (int i = 0; i < _700; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _747 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _752 = _747.xy;\n        }\n        else\n        {\n            _752 = _747.zw;\n        }\n        int param_2 = ((int(_752.x) * _704) + int(gl_VertexIndex)) * _721;\n        int param_3 = _709;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _752.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _466, thread uint& gl_VertexIndex)\n{\n    int _788 = int(_466.fa_skin_info.z);\n    int hp = _788;\n    int _791;\n    if (_788 == (-2))\n    {\n        _791 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _791 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _791;\n    if (_791 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _466);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _466, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _466, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _129, thread uint& gl_InstanceIndex, constant fa_material_vs& _366, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _466, thread uint& gl_VertexIndex, constant fa_vel_params& _903, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _907;\n    if (has_prev)\n    {\n        _907 = _903.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _907 = has_prev;\n    }\n    fa_vtime = fa_time_now(_129);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _922 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _129);\n    float3 _1213 = _922.world_pos;\n    float4 _932 = float4(_1213, 1.0);\n    fa_world_pos = _1213;\n    fa_world_normal = _922.world_normal;\n    fa_world_tangent = _922.world_tangent;\n    fa_vertex_color = _922.color;\n    float4 clip = fa_view_proj_eye(_129, gl_InstanceIndex) * _932;\n    float3 seen = _1213;\n    if (_129.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _922;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _966 = fa_outline_hull(param_6, param_7, param_8, _129, gl_InstanceIndex, _366);\n        seen = param_8;\n        clip = _966;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _971 = fa_retro_snap(param_9, _129);\n    clip = _971;\n    float2 param_10 = _922.uv;\n    float4 param_11 = _971;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _129);\n    fa_pre_depth = -(_129.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_129.fa_light_vp[0].x, _129.fa_light_vp[1].x, _129.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_129.fa_light_vp[0].y, _129.fa_light_vp[1].y, _129.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_129.fa_light_vp[0].z, _129.fa_light_vp[1].z, _129.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_907)\n    {\n        float4 _1034 = float4(position, 1.0);\n        fa_vel_cur = float3((_903.fa_vel_vp * _932).xyw);\n        fa_vel_prev = float3((_903.fa_vel_prev_vp * float4((_1213 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _466, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _1034).xyz) - (model * _1034).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _129 [[buffer(0)]], constant fa_vel_params& _903 [[buffer(2)]], constant fa_skin& _466 [[buffer(3)]], constant fa_material_vs& _366 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _466, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _129, gl_InstanceIndex, _366, fa_pal_tex, fa_pal_smp, fa_morph_tex, _466, gl_VertexIndex, _903, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main0"
        },
        "fragment_func": {
          "entry_point": "main0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 9,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_126",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_337",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_440",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_878",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_235",
            "msl_buffer_n": 1
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 2
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 3
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 4
            }
          },
          {
            "texture": {
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 7
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 8
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 11
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 1
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 0
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11
          },
          {
            "slot": 1,
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _223 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_223 >> 16) & 255), float((_223 >> 8) & 255), float(_223 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _421 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _421) & 65535u);\n    return float((weights[i >> 1] >> _421) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _455)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_455.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _467 = int(_455.fa_skin_layout.x);\n    if (_467 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _484 = as_type<float>(weights[i]);\n            int _497 = base + ((int(joints[i]) + ((_484 < 0.0) ? 256 : 0)) * 3);\n            float _500 = abs(_484);\n            int param = _497;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _500);\n            int param_1 = _497 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _500);\n            int param_2 = _497 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _500);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _467)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _551 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_551 == 0.0)\n            {\n                break;\n            }\n            int _562 = base + (param_6 * 3);\n            total += _551;\n            int param_7 = _562;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _551);\n            int param_8 = _562 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _551);\n            int param_9 = _562 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _551);\n        }\n        if ((_467 < 8) && (total > 0.0))\n        {\n            float4 _600 = float4(total);\n            r0 /= _600;\n            r1 /= _600;\n            r2 /= _600;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _118)\n{\n    return _118.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _118)\n{\n    float3 _277 = cross(model[1].xyz, model[2].xyz);\n    float _281 = (dot(model[0].xyz, _277) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_277 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _281, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _281), texcoord0 * _118.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _118, thread uint& gl_InstanceIndex)\n{\n    bool _125 = _118.fa_stereo.x > 0.5;\n    bool _135;\n    if (_125)\n    {\n        _135 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _135 = _125;\n    }\n    float4x4 _137;\n    if (_135)\n    {\n        _137 = _118.fa_view_proj_r;\n    }\n    else\n    {\n        _137 = _118.fa_view_proj;\n    }\n    return _137;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _118, thread uint& gl_InstanceIndex, constant fa_material_vs& _354)\n{\n    float _358 = fast::max(_354.outlineWidth, 0.0);\n    float _362 = length(v.world_normal);\n    if ((_358 <= 0.0) || (_362 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_362)) * _358);\n    return fa_view_proj_eye(_118, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _118)\n{\n    bool _153 = _118.fa_retro.x > 0.0;\n    bool _160;\n    if (_153)\n    {\n        _160 = p.w > 0.0;\n    }\n    else\n    {\n        _160 = _153;\n    }\n    if (_160)\n    {\n        float2 _173 = float2(_118.fa_retro.x * _118.fa_retro.y, _118.fa_retro.x) * 0.5;\n        float4 _174 = p;\n        float _177 = p.w;\n        float _188 = p.w;\n        float2 _189 = (floor(((_174.xy / float2(_177)) * _173) + float2(0.5)) / _173) * _188;\n        p.x = _189.x;\n        p.y = _189.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _118)\n{\n    float2 _201;\n    if (_118.fa_retro.z > 0.5)\n    {\n        _201 = uv * p.w;\n    }\n    else\n    {\n        _201 = uv;\n    }\n    return _201;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _455, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_455.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _685 = int(_455.fa_skin_layout.x);\n    if (_685 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _702 = as_type<float>(weights[i]);\n            int _714 = base + ((int(joints[i]) + ((_702 < 0.0) ? 256 : 0)) * 3);\n            float _717 = abs(_702);\n            int param = _714;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _717);\n            int param_1 = _714 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _717);\n            int param_2 = _714 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _717);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _685)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _768 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_768 == 0.0)\n            {\n                break;\n            }\n            int _779 = base + (param_6 * 3);\n            total += _768;\n            int param_7 = _779;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _768);\n            int param_8 = _779 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _768);\n            int param_9 = _779 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _768);\n        }\n        if ((_685 < 8) && (total > 0.0))\n        {\n            float4 _817 = float4(total);\n            r0 /= _817;\n            r1 /= _817;\n            r2 /= _817;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _455, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1138 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _455, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1138;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _118, thread uint& gl_InstanceIndex, constant fa_material_vs& _354, sampler fa_pal_smp, constant fa_skin& _455, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _935, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _939;\n    if (has_prev)\n    {\n        _939 = _935.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _939 = has_prev;\n    }\n    fa_vtime = fa_time_now(_118);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _954 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _118);\n    float3 _1249 = _954.world_pos;\n    float4 _964 = float4(_1249, 1.0);\n    fa_world_pos = _1249;\n    fa_world_normal = _954.world_normal;\n    fa_world_tangent = _954.world_tangent;\n    fa_vertex_color = _954.color;\n    float4 clip = fa_view_proj_eye(_118, gl_InstanceIndex) * _964;\n    float3 seen = _1249;\n    if (_118.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _954;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _998 = fa_outline_hull(param_6, param_7, param_8, _118, gl_InstanceIndex, _354);\n        seen = param_8;\n        clip = _998;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _1003 = fa_retro_snap(param_9, _118);\n    clip = _1003;\n    float2 param_10 = _954.uv;\n    float4 param_11 = _1003;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _118);\n    fa_pre_depth = -(_118.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_118.fa_light_vp[0].x, _118.fa_light_vp[1].x, _118.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_118.fa_light_vp[0].y, _118.fa_light_vp[1].y, _118.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_118.fa_light_vp[0].z, _118.fa_light_vp[1].z, _118.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_939)\n    {\n        float4 _1067 = float4(position, 1.0);\n        fa_vel_cur = float3((_935.fa_vel_vp * _964).xyw);\n        fa_vel_prev = float3((_935.fa_vel_prev_vp * float4((_1249 + (fa_prev_model(fa_pal_smp, _455, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1067).xyz) - (model * _1067).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _118 [[buffer(0)]], constant fa_vel_params& _935 [[buffer(2)]], constant fa_skin& _455 [[buffer(3)]], constant fa_material_vs& _354 [[buffer(4)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1198 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _455);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1198;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _118, gl_InstanceIndex, _354, fa_pal_smp, _455, fa_prev_pal_tex, _935, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main0"
        },
        "fragment_func": {
          "entry_point": "main0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 9,
            "type": "uvec4",
            "base_type": "UInt"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt"
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 13,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_115",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_325",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_429",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_909",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_235",
            "msl_buffer_n": 1
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 2
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 3
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 4
            }
          },
          {
            "texture": {
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 7
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 8
            }
          },
          {
            "texture": {
              "slot": 29,
              "stage": "vertex",
              "name": "fa_prev_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 11
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 1
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 0
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11
          },
          {
            "slot": 1,
            "stage": "vertex",
            "name": "fa_prev_pal_tex_fa_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 29,
            "sampler_slot": 11
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _258 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_258 >> 16) & 255), float((_258 >> 8) & 255), float(_258 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _938;\n    if (h <= (-3))\n    {\n        _938 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _938 = h;\n    }\n    return _938;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _490)\n{\n    int param = int(_490.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _490, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _958 = fa_morph_header(fa_anim_header, _490);\n    if (_958 < 0)\n    {\n        return;\n    }\n    int param = _958;\n    float4 _967 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _973 = min(int(_967.x), 64);\n    int _977 = int(_967.y);\n    int _982 = max(int(_967.z), 1);\n    int _986 = int(_967.w);\n    int _989 = _986 & 1;\n    int _990 = 1 + _989;\n    int _994 = _990 + ((_986 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _977)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _1033;\n    for (int i = 0; i < _973; i++)\n    {\n        int param_1 = (_958 + 1) + (i >> 1);\n        float4 _1028 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1033 = _1028.xy;\n        }\n        else\n        {\n            _1033 = _1028.zw;\n        }\n        int _1051 = ((int(_1033.x) * _977) + int(gl_VertexIndex)) * _994;\n        int param_2 = _1051;\n        int param_3 = _982;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1033.y);\n        if (shading)\n        {\n            if (_989 != 0)\n            {\n                int param_4 = _1051 + 1;\n                int param_5 = _982;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _1033.y);\n            }\n            if ((_986 & 2) != 0)\n            {\n                int param_6 = _1051 + _990;\n                int param_7 = _982;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _1033.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1110 = tangent;\n    float3 _1112 = _1110.xyz + dt;\n    tangent.x = _1112.x;\n    tangent.y = _1112.y;\n    tangent.z = _1112.z;\n    bool _1126;\n    if (shading)\n    {\n        _1126 = int(_490.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1126 = shading;\n    }\n    if (_1126)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_986 & 2) != 0)\n        {\n            float4 _1142 = tangent;\n            float4 _1144 = tangent;\n            float4 _1149 = tangent;\n            float3 _1151 = _1149.xyz * rsqrt(fast::max(dot(_1142.xyz, _1144.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1151.x;\n            tangent.y = _1151.y;\n            tangent.z = _1151.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _490, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _490, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _456 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _456) & 65535u);\n    return float((weights[i >> 1] >> _456) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _490)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_490.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _502 = int(_490.fa_skin_layout.x);\n    if (_502 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _519 = as_type<float>(weights[i]);\n            int _532 = base + ((int(joints[i]) + ((_519 < 0.0) ? 256 : 0)) * 3);\n            float _535 = abs(_519);\n            int param = _532;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _535);\n            int param_1 = _532 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _535);\n            int param_2 = _532 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _535);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _502)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _586 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_586 == 0.0)\n            {\n                break;\n            }\n            int _597 = base + (param_6 * 3);\n            total += _586;\n            int param_7 = _597;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _586);\n            int param_8 = _597 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _586);\n            int param_9 = _597 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _586);\n        }\n        if ((_502 < 8) && (total > 0.0))\n        {\n            float4 _635 = float4(total);\n            r0 /= _635;\n            r1 /= _635;\n            r2 /= _635;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _153)\n{\n    return _153.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _153)\n{\n    float3 _312 = cross(model[1].xyz, model[2].xyz);\n    float _316 = (dot(model[0].xyz, _312) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_312 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _316, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _316), texcoord0 * _153.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _153, thread uint& gl_InstanceIndex)\n{\n    bool _160 = _153.fa_stereo.x > 0.5;\n    bool _170;\n    if (_160)\n    {\n        _170 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _170 = _160;\n    }\n    float4x4 _172;\n    if (_170)\n    {\n        _172 = _153.fa_view_proj_r;\n    }\n    else\n    {\n        _172 = _153.fa_view_proj;\n    }\n    return _172;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _153, thread uint& gl_InstanceIndex, constant fa_material_vs& _389)\n{\n    float _393 = fast::max(_389.outlineWidth, 0.0);\n    float _397 = length(v.world_normal);\n    if ((_393 <= 0.0) || (_397 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_397)) * _393);\n    return fa_view_proj_eye(_153, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _153)\n{\n    bool _188 = _153.fa_retro.x > 0.0;\n    bool _195;\n    if (_188)\n    {\n        _195 = p.w > 0.0;\n    }\n    else\n    {\n        _195 = _188;\n    }\n    if (_195)\n    {\n        float2 _208 = float2(_153.fa_retro.x * _153.fa_retro.y, _153.fa_retro.x) * 0.5;\n        float4 _209 = p;\n        float _212 = p.w;\n        float _223 = p.w;\n        float2 _224 = (floor(((_209.xy / float2(_212)) * _208) + float2(0.5)) / _208) * _223;\n        p.x = _224.x;\n        p.y = _224.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _153)\n{\n    float2 _236;\n    if (_153.fa_retro.z > 0.5)\n    {\n        _236 = uv * p.w;\n    }\n    else\n    {\n        _236 = uv;\n    }\n    return _236;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _490, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_490.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _720 = int(_490.fa_skin_layout.x);\n    if (_720 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _737 = as_type<float>(weights[i]);\n            int _749 = base + ((int(joints[i]) + ((_737 < 0.0) ? 256 : 0)) * 3);\n            float _752 = abs(_737);\n            int param = _749;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _752);\n            int param_1 = _749 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _752);\n            int param_2 = _749 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _752);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _720)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _803 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_803 == 0.0)\n            {\n                break;\n            }\n            int _814 = base + (param_6 * 3);\n            total += _803;\n            int param_7 = _814;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _803);\n            int param_8 = _814 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _803);\n            int param_9 = _814 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _803);\n        }\n        if ((_720 < 8) && (total > 0.0))\n        {\n            float4 _852 = float4(total);\n            r0 /= _852;\n            r1 /= _852;\n            r2 /= _852;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1178 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1183 = min(int(_1178.x), 64);\n    int _1187 = int(_1178.y);\n    int _1192 = max(int(_1178.z), 1);\n    int _1196 = int(_1178.w);\n    int _1204 = (1 + (_1196 & 1)) + ((_1196 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1187)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1235;\n    for (int i = 0; i < _1183; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1230 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1235 = _1230.xy;\n        }\n        else\n        {\n            _1235 = _1230.zw;\n        }\n        int param_2 = ((int(_1235.x) * _1187) + int(gl_VertexIndex)) * _1204;\n        int param_3 = _1192;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1235.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _490, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1271 = int(_490.fa_skin_info.z);\n    int hp = _1271;\n    int _1274;\n    if (_1271 == (-2))\n    {\n        _1274 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1274 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _1274;\n    if (_1274 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _490);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _490, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1583 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _490, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1583) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _490, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _153, thread uint& gl_InstanceIndex, constant fa_material_vs& _389, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _490, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1381, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1385;\n    if (has_prev)\n    {\n        _1385 = _1381.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1385 = has_prev;\n    }\n    fa_vtime = fa_time_now(_153);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1400 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _153);\n    float3 _1715 = _1400.world_pos;\n    float4 _1410 = float4(_1715, 1.0);\n    fa_world_pos = _1715;\n    fa_world_normal = _1400.world_normal;\n    fa_world_tangent = _1400.world_tangent;\n    fa_vertex_color = _1400.color;\n    float4 clip = fa_view_proj_eye(_153, gl_InstanceIndex) * _1410;\n    float3 seen = _1715;\n    if (_153.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _1400;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _1444 = fa_outline_hull(param_6, param_7, param_8, _153, gl_InstanceIndex, _389);\n        seen = param_8;\n        clip = _1444;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _1449 = fa_retro_snap(param_9, _153);\n    clip = _1449;\n    float2 param_10 = _1400.uv;\n    float4 param_11 = _1449;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _153);\n    fa_pre_depth = -(_153.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_153.fa_light_vp[0].x, _153.fa_light_vp[1].x, _153.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_153.fa_light_vp[0].y, _153.fa_light_vp[1].y, _153.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_153.fa_light_vp[0].z, _153.fa_light_vp[1].z, _153.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1385)\n    {\n        float4 _1512 = float4(position, 1.0);\n        fa_vel_cur = float3((_1381.fa_vel_vp * _1410).xyw);\n        fa_vel_prev = float3((_1381.fa_vel_prev_vp * float4((_1715 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _490, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1512).xyz) - (model * _1512).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _153 [[buffer(0)]], constant fa_vel_params& _1381 [[buffer(2)]], constant fa_skin& _490 [[buffer(3)]], constant fa_material_vs& _389 [[buffer(4)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _1592 = int(in.fa_inst_m0.w);\n    fa_anim_header = _1592;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _490, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _1592;\n    float4x4 _1668 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _490);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1668;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _153, gl_InstanceIndex, _389, fa_pal_tex, fa_pal_smp, _490, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1381, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main0"
        },
        "fragment_func": {
          "entry_point": "main0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 9,
            "type": "uvec4",
            "base_type": "UInt"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt"
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 13,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_150",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_360",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_464",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1356",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_235",
            "msl_buffer_n": 1
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 2
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 3
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 4
            }
          },
          {
            "texture": {
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 7
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 8
            }
          },
          {
            "texture": {
              "slot": 29,
              "stage": "vertex",
              "name": "fa_prev_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 2
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 11
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 1
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 0
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11
          },
          {
            "slot": 1,
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11
          },
          {
            "slot": 2,
            "stage": "vertex",
            "name": "fa_prev_pal_tex_fa_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 29,
            "sampler_slot": 11
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          }
        ]
      },
      "fsFrom": "prepass"
    }
  },
  "outline": true
}
